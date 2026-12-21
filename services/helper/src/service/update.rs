use base64::engine::general_purpose::STANDARD as BASE64;
use base64::Engine;
use ed25519_dalek::{Signature, VerifyingKey};
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::cmp::Ordering;
use std::fmt;
use std::fs::{self, File, OpenOptions};
use std::io::{self, Read, Write};
#[cfg(windows)]
use std::os::windows::fs::OpenOptionsExt;
use std::path::{Component, Path, PathBuf, Prefix};
use std::time::{Duration, SystemTime, UNIX_EPOCH};
#[cfg(windows)]
use windows_sys::Win32::Storage::FileSystem::FILE_SHARE_READ;

/// `updateSigningPublicKey` in lib/common/release_signature.dart; a test below
/// keeps the two equal.
pub const UPDATE_SIGNING_PUBLIC_KEY: &str = "dfpGI7tdP1xuhdwyzHCH70IoSmcky1XgCYMoQ79Ggu0=";
#[cfg(not(concord_edition))]
const RELEASE_FILE_PREFIX: &str = "Myntra";
#[cfg(concord_edition)]
const RELEASE_FILE_PREFIX: &str = "Myntra-Concord";
/// Written by windows/packaging/exe/inno_setup.iss, where only administrators
/// can write, so a caller cannot claim an older install to get a downgrade.
pub const RELEASE_VERSION_KEY: &str = r"SOFTWARE\Link2theWorld\Myntra";
pub const RELEASE_VERSION_VALUE: &str = "ReleaseVersion";
#[cfg(target_arch = "aarch64")]
const RELEASE_ARCH: &str = "arm64";
#[cfg(not(target_arch = "aarch64"))]
const RELEASE_ARCH: &str = "amd64";
const INCOMING_DIRECTORY: &str = ".incoming";
const RELAUNCH_FILE: &str = "relaunch.json";
const INSTALL_LOG_FILE: &str = "install.log";
const MAX_INSTALLER_BYTES: u64 = 512 << 20;
const MAX_CHECKSUMS_BYTES: u64 = 64 << 10;
const MAX_SIGNATURE_BYTES: u64 = 1024;
const MAX_SOURCE_LENGTH: usize = 1024;
pub const RELAUNCH_WINDOW: Duration = Duration::from_secs(30 * 60);
/// Releases before this one lack protections a silent rollback must not undo:
/// the Helper admitting only Myntra.exe, the Core only its app, admin-gated
/// pause, and the WFP permit limited to SYSTEM and administrators. The app
/// holds it as `rollbackFloor` in lib/common/auto_update.dart; a test below
/// keeps the two equal.
#[cfg(any(not(concord_edition), test))]
const ROLLBACK_FLOOR: &str = "0.9.9";

/// A release file version: a tag without its `v`, with a rebuild's `+M`
/// already turned into `.M` as the release file names carry it.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ReleaseVersion {
    core: [u64; 3],
    prerelease: Vec<String>,
    text: String,
}

impl ReleaseVersion {
    pub fn parse(text: &str) -> Option<Self> {
        let (core, prerelease) = match text.split_once('-') {
            Some((core, prerelease)) => (core, Some(prerelease)),
            None => (text, None),
        };
        let numbers: Vec<&str> = core.split('.').collect();
        if numbers.len() != 3 {
            return None;
        }
        let mut parsed = [0u64; 3];
        for (slot, number) in parsed.iter_mut().zip(&numbers) {
            if number.is_empty() || !number.bytes().all(|byte| byte.is_ascii_digit()) {
                return None;
            }
            *slot = number.parse().ok()?;
        }
        let prerelease = match prerelease {
            None => Vec::new(),
            Some(identifiers) => {
                let identifiers: Vec<String> = identifiers.split('.').map(str::to_string).collect();
                let valid = identifiers.iter().all(|identifier| {
                    !identifier.is_empty()
                        && identifier
                            .bytes()
                            .all(|byte| byte.is_ascii_alphanumeric() || byte == b'-')
                });
                if !valid {
                    return None;
                }
                identifiers
            }
        };
        Some(Self {
            core: parsed,
            prerelease,
            text: text.to_string(),
        })
    }
}

fn compare_identifier(a: &str, b: &str) -> Ordering {
    let numeric = |value: &str| value.bytes().all(|byte| byte.is_ascii_digit());
    match (numeric(a), numeric(b)) {
        (true, true) => {
            let (a, b) = (a.trim_start_matches('0'), b.trim_start_matches('0'));
            a.len().cmp(&b.len()).then_with(|| a.cmp(b))
        }
        (true, false) => Ordering::Less,
        (false, true) => Ordering::Greater,
        (false, false) => a.cmp(b),
    }
}

/// Mirrors `ReleaseVersion.comparePrecedence` in lib/common/release_version.dart.
impl Ord for ReleaseVersion {
    fn cmp(&self, other: &Self) -> Ordering {
        self.core.cmp(&other.core).then_with(|| {
            match (self.prerelease.is_empty(), other.prerelease.is_empty()) {
                (true, true) => Ordering::Equal,
                (true, false) => Ordering::Greater,
                (false, true) => Ordering::Less,
                (false, false) => self
                    .prerelease
                    .iter()
                    .zip(&other.prerelease)
                    .map(|(a, b)| compare_identifier(a, b))
                    .find(|order| order.is_ne())
                    .unwrap_or_else(|| self.prerelease.len().cmp(&other.prerelease.len())),
            }
        })
    }
}

impl PartialOrd for ReleaseVersion {
    fn partial_cmp(&self, other: &Self) -> Option<Ordering> {
        Some(self.cmp(other))
    }
}

impl fmt::Display for ReleaseVersion {
    fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        formatter.write_str(&self.text)
    }
}

/// The package a release publishes for the Helper to install.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[cfg_attr(windows, allow(dead_code))]
pub enum InstallerFormat {
    WindowsSetup,
    Rpm,
    Deb,
}

impl InstallerFormat {
    #[cfg(all(concord_edition, target_os = "linux"))]
    pub const NATIVE: Self = Self::Rpm;
    #[cfg(not(all(concord_edition, target_os = "linux")))]
    pub const NATIVE: Self = Self::WindowsSetup;

    fn file_name(self, version: &ReleaseVersion) -> String {
        match self {
            Self::WindowsSetup => {
                format!("{RELEASE_FILE_PREFIX}-{version}-windows-{RELEASE_ARCH}-setup.exe")
            }
            Self::Rpm => format!("{RELEASE_FILE_PREFIX}-{version}-linux-{RELEASE_ARCH}.rpm"),
            Self::Deb => format!("{RELEASE_FILE_PREFIX}-{version}-linux-{RELEASE_ARCH}.deb"),
        }
    }
}

/// The names `releaseAssetName` and `releaseSignatureName` give in
/// lib/common/release_asset.dart and release_signature.dart.
pub struct ReleaseFiles {
    pub installer: String,
    pub checksums: String,
    pub signature: String,
}

impl ReleaseFiles {
    pub fn of(version: &ReleaseVersion, installer: InstallerFormat) -> Self {
        let checksums = format!("{RELEASE_FILE_PREFIX}-{version}-SHA256SUMS");
        Self {
            installer: installer.file_name(version),
            signature: format!("{checksums}.sig"),
            checksums,
        }
    }

    fn names(&self) -> [(&str, u64); 3] {
        [
            (&self.checksums, MAX_CHECKSUMS_BYTES),
            (&self.signature, MAX_SIGNATURE_BYTES),
            (&self.installer, MAX_INSTALLER_BYTES),
        ]
    }
}

/// `releaseChecksum` in lib/common/release_asset.dart: one sha256sum line.
pub fn checksum_entry(sums: &str, name: &str) -> Option<String> {
    sums.lines().find_map(|line| {
        let line = line.trim();
        let (digest, rest) = (line.get(..64)?, line.get(64..)?);
        let file = rest.strip_prefix(' ')?;
        let file = file.strip_prefix(' ').or_else(|| file.strip_prefix('*'))?;
        (digest.bytes().all(|byte| byte.is_ascii_hexdigit()) && file == name)
            .then(|| digest.to_ascii_lowercase())
    })
}

pub fn verify_checksums_signature(sums: &[u8], signature: &str, public_key: &str) -> bool {
    let (Ok(signature), Ok(key)) = (
        BASE64.decode(signature.trim()),
        BASE64.decode(public_key.trim()),
    ) else {
        return false;
    };
    let (Ok(signature), Ok(key)) = (
        <[u8; 64]>::try_from(signature.as_slice()),
        <[u8; 32]>::try_from(key.as_slice()),
    ) else {
        return false;
    };
    let Ok(key) = VerifyingKey::from_bytes(&key) else {
        return false;
    };
    key.verify_strict(sums, &Signature::from_bytes(&signature))
        .is_ok()
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum UpdateKind {
    Upgrade,
    Rollback,
}

#[derive(Debug, PartialEq, Eq)]
pub enum UpdateError {
    InvalidRequest(String),
    Unavailable(String),
    VersionRejected(String),
    NotVerified(String),
    Failed(String),
}

impl UpdateError {
    pub fn code(&self) -> &'static str {
        match self {
            Self::InvalidRequest(_) => "invalidRequest",
            Self::Unavailable(_) => "updateUnavailable",
            Self::VersionRejected(_) => "versionRejected",
            Self::NotVerified(_) => "updateNotVerified",
            Self::Failed(_) => "updateFailed",
        }
    }

    pub fn message(&self) -> &str {
        match self {
            Self::InvalidRequest(message)
            | Self::Unavailable(message)
            | Self::VersionRejected(message)
            | Self::NotVerified(message)
            | Self::Failed(message) => message,
        }
    }
}

fn failed(context: &str) -> impl Fn(io::Error) -> UpdateError + '_ {
    move |error| UpdateError::Failed(format!("{context}: {error}"))
}

#[cfg(not(concord_edition))]
fn may_roll_back_to(version: &ReleaseVersion) -> bool {
    ReleaseVersion::parse(ROLLBACK_FLOOR).is_some_and(|floor| *version >= floor)
}

#[cfg(concord_edition)]
fn may_roll_back_to(_version: &ReleaseVersion) -> bool {
    true
}

/// Only a newer release, or the kept one at or above [ROLLBACK_FLOOR], may run:
/// the Helper must not be a way to install an arbitrary older signed release.
pub fn decide(
    target: &ReleaseVersion,
    installed: &ReleaseVersion,
    previous: Option<&ReleaseVersion>,
) -> Result<UpdateKind, UpdateError> {
    if target > installed {
        return Ok(UpdateKind::Upgrade);
    }
    if target != installed && previous == Some(target) {
        if !may_roll_back_to(target) {
            #[cfg(not(concord_edition))]
            return Err(UpdateError::VersionRejected(format!(
                "{target} is older than {ROLLBACK_FLOOR}, the oldest release to roll back to"
            )));
            #[cfg(concord_edition)]
            return Err(UpdateError::VersionRejected(format!(
                "{target} is not an allowed rollback release"
            )));
        }
        return Ok(UpdateKind::Rollback);
    }
    Err(UpdateError::VersionRejected(format!(
        "{target} is neither newer than {installed} nor the version kept before it"
    )))
}

/// A local directory as the app names it; UNC, device and relative paths
/// would have the SYSTEM account reach somewhere the app itself does not.
pub fn source_directory(source: &str) -> Option<PathBuf> {
    let path = Path::new(source);
    if source.len() > MAX_SOURCE_LENGTH || source.contains('\0') || !path.is_absolute() {
        return None;
    }
    for component in path.components() {
        match component {
            Component::Prefix(prefix) if !matches!(prefix.kind(), Prefix::Disk(_)) => return None,
            Component::CurDir | Component::ParentDir => return None,
            Component::Normal(part) if part.to_string_lossy().contains(':') => return None,
            _ => {}
        }
    }
    Some(path.to_path_buf())
}

pub fn installer_arguments(app_pid: u32, log: &Path) -> Vec<String> {
    vec![
        "/VERYSILENT".to_string(),
        "/SUPPRESSMSGBOXES".to_string(),
        "/NORESTART".to_string(),
        "/SP-".to_string(),
        format!("/updatefrom={app_pid}"),
        "/relaunch=helper".to_string(),
        format!("/LOG={}", log.display()),
    ]
}

pub struct VerifiedInstaller {
    pub path: PathBuf,
    #[cfg_attr(windows, allow(dead_code))]
    pub format: InstallerFormat,
    _handle: File,
}

fn open_shared_read(path: &Path) -> io::Result<File> {
    let mut options = OpenOptions::new();
    options.read(true);
    #[cfg(windows)]
    options.share_mode(FILE_SHARE_READ);
    options.open(path)
}

fn read_limited(path: &Path, limit: u64) -> Result<Vec<u8>, UpdateError> {
    let mut bytes = Vec::new();
    File::open(path)
        .and_then(|file| file.take(limit + 1).read_to_end(&mut bytes))
        .map_err(|error| UpdateError::NotVerified(format!("read {}: {error}", path.display())))?;
    if bytes.len() as u64 > limit {
        return Err(UpdateError::NotVerified(format!(
            "{} is larger than a release file can be",
            path.display()
        )));
    }
    Ok(bytes)
}

fn sha256_of(file: &mut File) -> io::Result<String> {
    let mut hasher = Sha256::new();
    let mut buffer = vec![0; 64 << 10];
    loop {
        let read = file.read(&mut buffer)?;
        if read == 0 {
            return Ok(format!("{:x}", hasher.finalize()));
        }
        hasher.update(&buffer[..read]);
    }
}

/// The installer stays open without write or delete sharing, so what was
/// hashed is what runs.
fn verify_release(
    directory: &Path,
    version: &ReleaseVersion,
    format: InstallerFormat,
    public_key: &str,
) -> Result<VerifiedInstaller, UpdateError> {
    let files = ReleaseFiles::of(version, format);
    let sums = read_limited(&directory.join(&files.checksums), MAX_CHECKSUMS_BYTES)?;
    let signature = read_limited(&directory.join(&files.signature), MAX_SIGNATURE_BYTES)?;
    let signature = String::from_utf8_lossy(&signature);
    if !verify_checksums_signature(&sums, &signature, public_key) {
        return Err(UpdateError::NotVerified(format!(
            "{} is not signed by the release key",
            files.checksums
        )));
    }
    let expected =
        checksum_entry(&String::from_utf8_lossy(&sums), &files.installer).ok_or_else(|| {
            UpdateError::NotVerified(format!(
                "{} does not list {}",
                files.checksums, files.installer
            ))
        })?;
    let path = directory.join(&files.installer);
    let mut handle = open_shared_read(&path)
        .map_err(|error| UpdateError::NotVerified(format!("open {}: {error}", files.installer)))?;
    let actual = sha256_of(&mut handle).map_err(failed("hash the installer"))?;
    if actual != expected {
        return Err(UpdateError::NotVerified(format!(
            "{} does not match its signed checksum",
            files.installer
        )));
    }
    Ok(VerifiedInstaller {
        path,
        format,
        _handle: handle,
    })
}

fn copy_limited(source: &mut File, target: &Path, limit: u64) -> Result<(), UpdateError> {
    let mut output = OpenOptions::new()
        .write(true)
        .create_new(true)
        .open(target)
        .map_err(failed("create a file in the update store"))?;
    let copied = io::copy(&mut source.take(limit + 1), &mut output)
        .map_err(failed("copy a release file"))?;
    if copied > limit {
        return Err(UpdateError::NotVerified(format!(
            "{} is larger than a release file can be",
            target.display()
        )));
    }
    output.flush().map_err(failed("write a release file"))
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct Relaunch {
    pub session_id: u32,
    pub installer_pid: u32,
    pub created_at: u64,
}

impl Relaunch {
    pub fn now(session_id: u32, installer_pid: u32) -> Self {
        Self {
            session_id,
            installer_pid,
            created_at: unix_seconds(SystemTime::now()),
        }
    }

    #[cfg_attr(not(feature = "windows-service"), allow(dead_code))]
    pub fn is_fresh(&self, now: SystemTime) -> bool {
        unix_seconds(now).saturating_sub(self.created_at) <= RELAUNCH_WINDOW.as_secs()
    }
}

fn unix_seconds(time: SystemTime) -> u64 {
    time.duration_since(UNIX_EPOCH)
        .map(|duration| duration.as_secs())
        .unwrap_or(0)
}

/// A directory only SYSTEM and administrators can write on Windows, holding
/// one verified release per version directory.
pub struct UpdateStore {
    root: PathBuf,
    public_key: String,
    installer: InstallerFormat,
}

impl UpdateStore {
    #[cfg_attr(not(feature = "windows-service"), allow(dead_code))]
    pub fn new(root: PathBuf) -> Self {
        Self::with_key(root, UPDATE_SIGNING_PUBLIC_KEY)
    }

    pub fn with_key(root: PathBuf, public_key: &str) -> Self {
        Self {
            root,
            public_key: public_key.to_string(),
            installer: InstallerFormat::NATIVE,
        }
    }

    #[cfg_attr(not(all(target_os = "linux", concord_edition)), allow(dead_code))]
    pub fn installing(self, installer: InstallerFormat) -> Self {
        Self { installer, ..self }
    }

    fn version_directory(&self, version: &ReleaseVersion) -> PathBuf {
        self.root.join(version.to_string())
    }

    #[cfg_attr(not(all(target_os = "linux", concord_edition)), allow(dead_code))]
    pub fn root(&self) -> &Path {
        &self.root
    }

    pub fn install_log(&self) -> PathBuf {
        self.root.join(INSTALL_LOG_FILE)
    }

    pub fn holds(&self, version: &ReleaseVersion) -> bool {
        let directory = self.version_directory(version);
        ReleaseFiles::of(version, self.installer)
            .names()
            .iter()
            .all(|(name, _)| directory.join(name).is_file())
    }

    pub fn retained(&self) -> Vec<ReleaseVersion> {
        let Ok(entries) = fs::read_dir(&self.root) else {
            return Vec::new();
        };
        let mut versions: Vec<ReleaseVersion> = entries
            .filter_map(Result::ok)
            .filter(|entry| entry.file_type().is_ok_and(|kind| kind.is_dir()))
            .filter_map(|entry| ReleaseVersion::parse(&entry.file_name().to_string_lossy()))
            .filter(|version| self.holds(version))
            .collect();
        versions.sort();
        versions
    }

    /// The older release kept beside the installed one: the only one a
    /// rollback may return to.
    pub fn previous(&self, installed: &ReleaseVersion) -> Option<ReleaseVersion> {
        self.retained()
            .into_iter()
            .filter(|version| version < installed)
            .max()
    }

    /// Copies the release files out of [source] through [open], so the
    /// copies are what get checked and, later, run.
    pub fn ingest(
        &self,
        source: &Path,
        version: &ReleaseVersion,
        open: &dyn Fn(&Path) -> io::Result<File>,
        verify: &dyn Fn(&VerifiedInstaller) -> Result<(), UpdateError>,
    ) -> Result<(), UpdateError> {
        let incoming = self.root.join(INCOMING_DIRECTORY);
        if incoming.exists() {
            fs::remove_dir_all(&incoming).map_err(failed("clear the incoming update"))?;
        }
        fs::create_dir(&incoming).map_err(failed("create the incoming update"))?;
        let result = self.ingest_into(&incoming, source, version, open, verify);
        if result.is_err() {
            let _ = fs::remove_dir_all(&incoming);
        }
        result
    }

    fn ingest_into(
        &self,
        incoming: &Path,
        source: &Path,
        version: &ReleaseVersion,
        open: &dyn Fn(&Path) -> io::Result<File>,
        verify: &dyn Fn(&VerifiedInstaller) -> Result<(), UpdateError>,
    ) -> Result<(), UpdateError> {
        for (name, limit) in ReleaseFiles::of(version, self.installer).names() {
            let mut file = open(&source.join(name)).map_err(|error| {
                UpdateError::NotVerified(format!("open {name} from the app: {error}"))
            })?;
            copy_limited(&mut file, &incoming.join(name), limit)?;
        }
        let verified = verify_release(incoming, version, self.installer, &self.public_key)?;
        verify(&verified)?;
        drop(verified);
        let target = self.version_directory(version);
        if target.exists() {
            fs::remove_dir_all(&target).map_err(failed("replace the kept release"))?;
        }
        fs::rename(incoming, &target).map_err(failed("keep the verified release"))
    }

    pub fn verified_installer(
        &self,
        version: &ReleaseVersion,
    ) -> Result<VerifiedInstaller, UpdateError> {
        verify_release(
            &self.version_directory(version),
            version,
            self.installer,
            &self.public_key,
        )
    }

    pub fn prune(&self, keep: &[&ReleaseVersion]) {
        let Ok(entries) = fs::read_dir(&self.root) else {
            return;
        };
        for entry in entries.filter_map(Result::ok) {
            let name = entry.file_name().to_string_lossy().into_owned();
            let stale = name == INCOMING_DIRECTORY
                || ReleaseVersion::parse(&name)
                    .is_some_and(|version| !keep.iter().any(|kept| **kept == version));
            if stale {
                let _ = fs::remove_dir_all(entry.path());
            }
        }
    }

    pub fn write_relaunch(&self, relaunch: &Relaunch) -> io::Result<()> {
        let bytes = serde_json::to_vec(relaunch).map_err(io::Error::other)?;
        fs::write(self.root.join(RELAUNCH_FILE), bytes)
    }

    #[cfg_attr(not(feature = "windows-service"), allow(dead_code))]
    pub fn take_relaunch(&self) -> Option<Relaunch> {
        let path = self.root.join(RELAUNCH_FILE);
        let bytes = fs::read(&path).ok()?;
        let _ = fs::remove_file(&path);
        serde_json::from_slice(&bytes).ok()
    }
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct UpdateParams {
    pub version: String,
    #[serde(default)]
    pub source: Option<String>,
    pub pid: u32,
    /// False when the app installs as the user quits it.
    #[serde(default = "reopens")]
    pub relaunch: bool,
}

fn reopens() -> bool {
    true
}

#[derive(Debug, Serialize, PartialEq, Eq)]
#[serde(rename_all = "camelCase")]
pub struct UpdateResponse {
    pub version: String,
    pub kind: UpdateKind,
}

#[derive(Debug, Serialize, PartialEq, Eq)]
#[serde(rename_all = "camelCase")]
pub struct UpdateStatus {
    pub installed: Option<String>,
    pub previous: Option<String>,
    pub installed_retained: bool,
}

#[cfg_attr(not(all(target_os = "linux", concord_edition)), allow(dead_code))]
pub struct UpdateLaunch<'a> {
    pub version: &'a ReleaseVersion,
    pub kind: UpdateKind,
    pub installer: &'a VerifiedInstaller,
    pub arguments: &'a [String],
    pub app_pid: u32,
    pub relaunch: bool,
    pub store: &'a UpdateStore,
}

/// What the update flow needs from the host OS, so the flow itself runs and is
/// tested on any host.
pub trait UpdateHost: Send + Sync {
    fn installed_version(&self) -> Option<ReleaseVersion>;

    fn store(&self) -> io::Result<UpdateStore>;

    fn existing_store(&self) -> Option<UpdateStore>;

    /// The session of [pid], which must run as the Helper's owner.
    fn requester_session(&self, pid: u32) -> io::Result<u32>;

    /// Opens [path] with the access of [pid], never with the Helper's own.
    fn open_as(&self, pid: u32, path: &Path) -> io::Result<File>;

    fn verify_installer(
        &self,
        _installer: &VerifiedInstaller,
        _version: &ReleaseVersion,
    ) -> Result<(), UpdateError> {
        Ok(())
    }

    fn launch(&self, installer: &VerifiedInstaller, arguments: &[String]) -> io::Result<u32>;

    fn launch_update(&self, request: &UpdateLaunch<'_>) -> io::Result<u32> {
        self.launch(request.installer, request.arguments)
    }

    fn log(&self, message: String);
}

pub fn update_status(host: &dyn UpdateHost) -> UpdateStatus {
    let installed = host.installed_version();
    let store = host.existing_store();
    let previous = match (&installed, &store) {
        (Some(installed), Some(store)) => store.previous(installed).filter(may_roll_back_to),
        _ => None,
    };
    UpdateStatus {
        installed_retained: match (&installed, &store) {
            (Some(installed), Some(store)) => store.holds(installed),
            _ => false,
        },
        installed: installed.map(|version| version.to_string()),
        previous: previous.map(|version| version.to_string()),
    }
}

pub fn run_update(
    host: &dyn UpdateHost,
    params: UpdateParams,
) -> Result<UpdateResponse, UpdateError> {
    let target = ReleaseVersion::parse(&params.version)
        .ok_or_else(|| UpdateError::InvalidRequest("invalid release version".to_string()))?;
    let source = match params.source.as_deref() {
        Some(source) => Some(
            source_directory(source)
                .ok_or_else(|| UpdateError::InvalidRequest("invalid update source".to_string()))?,
        ),
        None => None,
    };
    if params.pid == 0 {
        return Err(UpdateError::InvalidRequest(
            "invalid app process".to_string(),
        ));
    }
    let installed = host
        .installed_version()
        .ok_or_else(|| UpdateError::Unavailable("no installed release is recorded".to_string()))?;
    let store = host.store().map_err(|error| {
        UpdateError::Unavailable(format!("the update store is unusable: {error}"))
    })?;
    let kind = decide(&target, &installed, store.previous(&installed).as_ref())?;
    let session = host.requester_session(params.pid).map_err(|error| {
        UpdateError::InvalidRequest(format!("the app process is not the owner's: {error}"))
    })?;
    let open = |path: &Path| host.open_as(params.pid, path);
    match (&source, kind) {
        (Some(source), UpdateKind::Upgrade) => {
            store.ingest(source, &target, &open, &|installer| {
                host.verify_installer(installer, &target)
            })?;
            if may_roll_back_to(&installed) && !store.holds(&installed) {
                if let Err(error) = store.ingest(source, &installed, &open, &|installer| {
                    host.verify_installer(installer, &installed)
                }) {
                    host.log(format!(
                        "Helper keeps no release to roll back to: {}",
                        error.message()
                    ));
                }
            }
        }
        (None, UpdateKind::Upgrade) if !store.holds(&target) => {
            return Err(UpdateError::InvalidRequest(
                "an update needs the folder its files were downloaded to".to_string(),
            ));
        }
        _ => {}
    }
    store.prune(&[&installed, &target]);
    let installer = store.verified_installer(&target)?;
    host.verify_installer(&installer, &target)?;
    let arguments = installer_arguments(params.pid, &store.install_log());
    let launch_request = UpdateLaunch {
        version: &target,
        kind,
        installer: &installer,
        arguments: &arguments,
        app_pid: params.pid,
        relaunch: params.relaunch,
        store: &store,
    };
    let installer_pid = host
        .launch_update(&launch_request)
        .map_err(failed("start the installer"))?;
    if !params.relaunch {
        store.take_relaunch();
    } else if let Err(error) = store.write_relaunch(&Relaunch::now(session, installer_pid)) {
        host.log(format!(
            "Helper cannot reopen the app after the update: {error}"
        ));
    }
    Ok(UpdateResponse {
        version: target.to_string(),
        kind,
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::edition::APP_EXECUTABLE;
    use ed25519_dalek::{Signer, SigningKey};
    use std::sync::Mutex;

    fn version(text: &str) -> ReleaseVersion {
        ReleaseVersion::parse(text).unwrap_or_else(|| panic!("{text} parses"))
    }

    const SEED: [u8; 32] = [7; 32];

    fn test_key() -> String {
        BASE64.encode(SigningKey::from_bytes(&SEED).verifying_key().to_bytes())
    }

    fn sign(bytes: &[u8]) -> String {
        format!(
            "{}\n",
            BASE64.encode(SigningKey::from_bytes(&SEED).sign(bytes).to_bytes())
        )
    }

    fn sha256_hex(bytes: &[u8]) -> String {
        format!("{:x}", Sha256::digest(bytes))
    }

    struct Release {
        installer: Vec<u8>,
        sums: Vec<u8>,
        signature: String,
    }

    fn release(version: &ReleaseVersion, payload: &[u8]) -> Release {
        release_as(version, payload, InstallerFormat::NATIVE)
    }

    fn release_as(version: &ReleaseVersion, payload: &[u8], format: InstallerFormat) -> Release {
        let files = ReleaseFiles::of(version, format);
        let sums = format!(
            "{}  {}\n{}  Myntra-{version}-macos-arm64.dmg\n",
            sha256_hex(payload),
            files.installer,
            sha256_hex(b"dmg"),
        )
        .into_bytes();
        Release {
            installer: payload.to_vec(),
            signature: sign(&sums),
            sums,
        }
    }

    fn write_release(directory: &Path, version: &ReleaseVersion, release: &Release) {
        write_release_as(directory, version, release, InstallerFormat::NATIVE);
    }

    fn write_release_as(
        directory: &Path,
        version: &ReleaseVersion,
        release: &Release,
        format: InstallerFormat,
    ) {
        fs::create_dir_all(directory).unwrap();
        let files = ReleaseFiles::of(version, format);
        fs::write(directory.join(&files.installer), &release.installer).unwrap();
        fs::write(directory.join(&files.checksums), &release.sums).unwrap();
        fs::write(directory.join(&files.signature), &release.signature).unwrap();
    }

    struct TempDir(PathBuf);

    impl TempDir {
        fn new(name: &str) -> Self {
            let path = std::env::temp_dir().join(format!(
                "myntra-helper-update-{name}-{}-{:?}",
                std::process::id(),
                std::thread::current().id()
            ));
            let _ = fs::remove_dir_all(&path);
            fs::create_dir_all(&path).unwrap();
            Self(path)
        }
    }

    impl Drop for TempDir {
        fn drop(&mut self) {
            let _ = fs::remove_dir_all(&self.0);
        }
    }

    struct FakeHost {
        installed: Option<ReleaseVersion>,
        root: PathBuf,
        launched: Mutex<Vec<(PathBuf, Vec<u8>, Vec<String>)>>,
        logs: Mutex<Vec<String>>,
        owner_pid: u32,
        reject_installer: bool,
        format: InstallerFormat,
        verified: Mutex<Vec<InstallerFormat>>,
    }

    impl FakeHost {
        fn new(root: &Path, installed: Option<&str>) -> Self {
            Self {
                installed: installed.map(version),
                root: root.to_path_buf(),
                launched: Mutex::new(Vec::new()),
                logs: Mutex::new(Vec::new()),
                owner_pid: 4242,
                reject_installer: false,
                format: InstallerFormat::NATIVE,
                verified: Mutex::new(Vec::new()),
            }
        }

        fn launched(&self) -> Vec<(PathBuf, Vec<u8>, Vec<String>)> {
            self.launched.lock().unwrap().clone()
        }
    }

    impl UpdateHost for FakeHost {
        fn installed_version(&self) -> Option<ReleaseVersion> {
            self.installed.clone()
        }

        fn store(&self) -> io::Result<UpdateStore> {
            fs::create_dir_all(&self.root)?;
            Ok(UpdateStore::with_key(self.root.clone(), &test_key()).installing(self.format))
        }

        fn existing_store(&self) -> Option<UpdateStore> {
            self.root.is_dir().then(|| {
                UpdateStore::with_key(self.root.clone(), &test_key()).installing(self.format)
            })
        }

        fn requester_session(&self, pid: u32) -> io::Result<u32> {
            if pid == self.owner_pid {
                Ok(3)
            } else {
                Err(io::Error::other("another account"))
            }
        }

        fn open_as(&self, _pid: u32, path: &Path) -> io::Result<File> {
            File::open(path)
        }

        fn verify_installer(
            &self,
            installer: &VerifiedInstaller,
            _version: &ReleaseVersion,
        ) -> Result<(), UpdateError> {
            self.verified.lock().unwrap().push(installer.format);
            if self.reject_installer {
                Err(UpdateError::NotVerified(
                    "installer signature rejected by host".to_string(),
                ))
            } else {
                Ok(())
            }
        }

        fn launch(&self, installer: &VerifiedInstaller, arguments: &[String]) -> io::Result<u32> {
            let bytes = fs::read(&installer.path)?;
            self.launched
                .lock()
                .unwrap()
                .push((installer.path.clone(), bytes, arguments.to_vec()));
            Ok(777)
        }

        fn log(&self, message: String) {
            self.logs.lock().unwrap().push(message);
        }
    }

    fn params(target: &str, source: Option<&Path>) -> UpdateParams {
        UpdateParams {
            version: target.to_string(),
            source: source.map(|path| path.to_string_lossy().into_owned()),
            pid: 4242,
            relaunch: true,
        }
    }

    #[test]
    fn the_helper_trusts_the_key_the_app_ships() {
        let dart = include_str!("../../../../lib/common/release_signature.dart");

        assert!(dart.contains(&format!(
            "const updateSigningPublicKey = '{UPDATE_SIGNING_PUBLIC_KEY}';"
        )));
    }

    #[test]
    fn the_helper_holds_the_rollback_floor_the_app_holds() {
        let dart = include_str!("../../../../lib/common/auto_update.dart");

        assert!(dart.contains(&format!(
            "const rollbackFloor = ReleaseVersion({});",
            ROLLBACK_FLOOR.replace('.', ", ")
        )));
    }

    #[test]
    fn reads_what_the_installer_writes_and_reopens_what_it_installs() {
        let script = include_str!("../../../../windows/packaging/exe/inno_setup.iss");
        let config = include_str!("../../../../windows/packaging/exe/make_config.yaml");

        assert!(script.contains(&format!(
            "Root: HKLM; Subkey: \"{RELEASE_VERSION_KEY}\"; ValueType: string; ValueName: \"{RELEASE_VERSION_VALUE}\""
        )));
        #[cfg(not(concord_edition))]
        assert!(config.contains(&format!("executable_name: {APP_EXECUTABLE}")));
        #[cfg(concord_edition)]
        assert!(!config.contains(APP_EXECUTABLE));
    }

    #[test]
    fn orders_versions_as_the_app_does() {
        let ordered = [
            "0.9.8",
            "0.9.9-nightly.20261201.abcdef0",
            "0.9.9-pre.1",
            "0.9.9-pre.1.2",
            "0.9.9-pre.2",
            "0.9.9-pre.10",
            "0.9.9",
            "0.9.10",
            "1.0.0",
        ];
        for pair in ordered.windows(2) {
            assert!(
                version(pair[0]) < version(pair[1]),
                "{} < {}",
                pair[0],
                pair[1]
            );
        }
        assert_eq!(version("0.9.9").cmp(&version("0.9.9")), Ordering::Equal);
    }

    #[test]
    fn refuses_text_that_is_not_a_release_version() {
        for text in [
            "",
            "v0.9.9",
            "0.9",
            "0.9.9.1",
            "0.9.x",
            "0.9.9-",
            "0.9.9-pre..1",
            "0.9.9+1",
            "0.9.9-pre/1",
            "..\\0.9.9",
        ] {
            assert!(ReleaseVersion::parse(text).is_none(), "{text:?}");
        }
    }

    #[test]
    fn names_the_files_the_release_publishes() {
        let files = ReleaseFiles::of(&version("0.9.9-pre.1.2"), InstallerFormat::NATIVE);

        #[cfg(not(concord_edition))]
        {
            assert_eq!(
                files.installer,
                format!("Myntra-0.9.9-pre.1.2-windows-{RELEASE_ARCH}-setup.exe")
            );
            assert_eq!(files.checksums, "Myntra-0.9.9-pre.1.2-SHA256SUMS");
            assert_eq!(files.signature, "Myntra-0.9.9-pre.1.2-SHA256SUMS.sig");
        }
        #[cfg(all(concord_edition, target_os = "linux"))]
        {
            assert_eq!(
                files.installer,
                format!("Myntra-Concord-0.9.9-pre.1.2-linux-{RELEASE_ARCH}.rpm")
            );
            assert_eq!(files.checksums, "Myntra-Concord-0.9.9-pre.1.2-SHA256SUMS");
            assert_eq!(
                files.signature,
                "Myntra-Concord-0.9.9-pre.1.2-SHA256SUMS.sig"
            );
        }
        #[cfg(all(concord_edition, not(target_os = "linux")))]
        {
            assert_eq!(
                files.installer,
                format!("Myntra-Concord-0.9.9-pre.1.2-windows-{RELEASE_ARCH}-setup.exe")
            );
            assert_eq!(files.checksums, "Myntra-Concord-0.9.9-pre.1.2-SHA256SUMS");
            assert_eq!(
                files.signature,
                "Myntra-Concord-0.9.9-pre.1.2-SHA256SUMS.sig"
            );
        }
        let deb = ReleaseFiles::of(&version("0.9.9-pre.1.2"), InstallerFormat::Deb);
        assert_eq!(
            deb.installer,
            format!("{RELEASE_FILE_PREFIX}-0.9.9-pre.1.2-linux-{RELEASE_ARCH}.deb")
        );
        assert_eq!(deb.checksums, files.checksums);
        assert_eq!(deb.signature, files.signature);
        assert_eq!(
            ReleaseFiles::of(&version("0.9.9"), InstallerFormat::Rpm).installer,
            format!("{RELEASE_FILE_PREFIX}-0.9.9-linux-{RELEASE_ARCH}.rpm")
        );
    }

    #[test]
    fn reads_the_exact_entry_of_a_checksum_file() {
        let digest = "A".repeat(64);
        let sums = format!(
            "{digest}  Myntra-1.0.0-windows-amd64-setup.exe.bak\r\n{}  Myntra-1.0.0-windows-amd64-setup.exe\r\n",
            "b".repeat(64)
        );

        assert_eq!(
            checksum_entry(&sums, "Myntra-1.0.0-windows-amd64-setup.exe"),
            Some("b".repeat(64))
        );
        assert_eq!(
            checksum_entry(&format!("{digest} *x.exe"), "x.exe"),
            Some("a".repeat(64))
        );
        assert_eq!(
            checksum_entry(&sums, "Myntra-1.0.0-windows-amd64-setup"),
            None
        );
        assert_eq!(
            checksum_entry(&format!("{}  x.exe", "z".repeat(64)), "x.exe"),
            None
        );
    }

    #[test]
    fn verifies_only_the_release_key_over_the_exact_bytes() {
        let sums = b"abc  file\n";
        let signature = sign(sums);

        assert!(verify_checksums_signature(sums, &signature, &test_key()));
        assert!(!verify_checksums_signature(
            b"abd  file\n",
            &signature,
            &test_key()
        ));
        assert!(!verify_checksums_signature(
            sums,
            &signature,
            UPDATE_SIGNING_PUBLIC_KEY
        ));
        assert!(!verify_checksums_signature(sums, "not base64", &test_key()));
        assert!(!verify_checksums_signature(
            sums,
            &BASE64.encode([0u8; 63]),
            &test_key()
        ));
    }

    #[test]
    fn allows_a_newer_release_or_the_kept_one_and_nothing_else() {
        let installed = version("1.0.0");
        let kept = version("0.9.10");

        assert_eq!(
            decide(&version("1.0.1"), &installed, Some(&kept)),
            Ok(UpdateKind::Upgrade)
        );
        assert_eq!(
            decide(&kept, &installed, Some(&kept)),
            Ok(UpdateKind::Rollback)
        );
        for refused in ["0.9.9", "1.0.0", "1.0.0-pre.3"] {
            assert!(
                matches!(
                    decide(&version(refused), &installed, Some(&kept)),
                    Err(UpdateError::VersionRejected(_))
                ),
                "{refused}"
            );
        }
        assert!(decide(&kept, &installed, None).is_err());
    }

    #[cfg(not(concord_edition))]
    #[test]
    fn rolls_back_to_no_release_older_than_the_floor() {
        let installed = version("1.0.0");

        for older in ["0.9.8", "0.9.9-pre.3"] {
            let kept = version(older);
            assert!(
                matches!(
                    decide(&kept, &installed, Some(&kept)),
                    Err(UpdateError::VersionRejected(_))
                ),
                "{older}"
            );
        }
        for allowed in ["0.9.9", "0.9.10"] {
            let kept = version(allowed);
            assert_eq!(
                decide(&kept, &installed, Some(&kept)),
                Ok(UpdateKind::Rollback),
                "{allowed}"
            );
        }
        assert_eq!(
            decide(&version("0.9.8"), &version("0.9.7"), None),
            Ok(UpdateKind::Upgrade)
        );
    }

    #[cfg(concord_edition)]
    #[test]
    fn concord_allows_rollback_to_any_kept_previous_release() {
        let installed = version("0.9.5");
        let kept = version("0.9.4-pre.1");

        assert_eq!(
            decide(&kept, &installed, Some(&kept)),
            Ok(UpdateKind::Rollback)
        );
        assert!(matches!(
            decide(&version("0.9.3"), &installed, Some(&kept)),
            Err(UpdateError::VersionRejected(_))
        ));
    }

    #[test]
    fn accepts_only_a_local_absolute_source() {
        let temp = std::env::temp_dir();
        assert!(source_directory(&temp.to_string_lossy()).is_some());
        assert!(source_directory("relative\\update").is_none());
        assert!(source_directory(&temp.join("..").to_string_lossy()).is_none());
        assert!(source_directory(&format!("{}\0", temp.display())).is_none());
        #[cfg(windows)]
        for refused in [
            r"\\server\share\update",
            r"\\?\C:\update",
            r"\\.\pipe\update",
            r"C:\update\file.exe:stream",
            r"C:update",
        ] {
            assert!(source_directory(refused).is_none(), "{refused}");
        }
    }

    #[test]
    fn installs_a_newer_signed_release_and_keeps_the_installed_one() {
        let temp = TempDir::new("upgrade");
        let source = temp.0.join("source");
        let store = temp.0.join("store");
        let (old, new) = (version("1.0.0"), version("1.0.1"));
        write_release(&source, &new, &release(&new, b"new installer"));
        write_release(&source, &old, &release(&old, b"old installer"));
        let host = FakeHost::new(&store, Some("1.0.0"));

        let response = run_update(&host, params("1.0.1", Some(&source))).unwrap();

        assert_eq!(response.kind, UpdateKind::Upgrade);
        let launched = host.launched();
        assert_eq!(launched.len(), 1);
        let (path, bytes, arguments) = &launched[0];
        assert!(
            path.starts_with(&store),
            "runs the copy, not the app's file"
        );
        assert_eq!(bytes, b"new installer");
        assert!(arguments.contains(&"/updatefrom=4242".to_string()));
        assert!(arguments.contains(&"/relaunch=helper".to_string()));
        let kept = UpdateStore::with_key(store.clone(), &test_key());
        assert_eq!(kept.retained(), vec![old.clone(), new.clone()]);
        assert_eq!(kept.previous(&new), Some(old));
        assert_eq!(
            kept.take_relaunch()
                .map(|relaunch| (relaunch.session_id, relaunch.installer_pid)),
            Some((3, 777))
        );
    }

    #[test]
    fn a_store_for_debs_keeps_and_runs_only_the_deb_of_each_release() {
        let temp = TempDir::new("deb");
        let source = temp.0.join("source");
        let store = temp.0.join("store");
        let (old, new) = (version("1.0.0"), version("1.0.1"));
        write_release_as(
            &source,
            &new,
            &release_as(&new, b"new deb", InstallerFormat::Deb),
            InstallerFormat::Deb,
        );
        write_release_as(
            &source,
            &old,
            &release_as(&old, b"old deb", InstallerFormat::Deb),
            InstallerFormat::Deb,
        );
        let mut host = FakeHost::new(&store, Some("1.0.0"));
        host.format = InstallerFormat::Deb;

        run_update(&host, params("1.0.1", Some(&source))).unwrap();

        let launched = host.launched();
        assert_eq!(launched.len(), 1);
        assert_eq!(
            launched[0].0,
            store
                .join("1.0.1")
                .join(ReleaseFiles::of(&new, InstallerFormat::Deb).installer)
        );
        assert_eq!(launched[0].1, b"new deb");
        assert_eq!(
            *host.verified.lock().unwrap(),
            vec![InstallerFormat::Deb; 3],
            "the release, the kept one and the release again"
        );
        let debs =
            UpdateStore::with_key(store.clone(), &test_key()).installing(InstallerFormat::Deb);
        assert_eq!(debs.retained(), vec![old.clone(), new.clone()]);
        assert_eq!(
            debs.verified_installer(&old).unwrap().format,
            InstallerFormat::Deb
        );
        let rpms = UpdateStore::with_key(store, &test_key()).installing(InstallerFormat::Rpm);
        assert!(rpms.retained().is_empty());
        assert!(matches!(
            rpms.verified_installer(&new),
            Err(UpdateError::NotVerified(_))
        ));
    }

    #[test]
    fn a_store_for_debs_refuses_an_rpm_only_release() {
        let temp = TempDir::new("deb-wants-deb");
        let source = temp.0.join("source");
        let new = version("1.0.1");
        write_release_as(
            &source,
            &new,
            &release_as(&new, b"new rpm", InstallerFormat::Rpm),
            InstallerFormat::Rpm,
        );
        let mut host = FakeHost::new(&temp.0.join("store"), Some("1.0.0"));
        host.format = InstallerFormat::Deb;

        let error = run_update(&host, params("1.0.1", Some(&source))).unwrap_err();

        assert!(matches!(error, UpdateError::NotVerified(_)), "{error:?}");
        assert!(host.launched().is_empty());
        assert!(!temp.0.join("store").join("1.0.1").exists());
    }

    #[test]
    fn an_update_as_the_app_quits_leaves_it_closed() {
        let temp = TempDir::new("quit");
        let source = temp.0.join("source");
        let store = temp.0.join("store");
        let new = version("1.0.1");
        write_release(&source, &new, &release(&new, b"new installer"));
        let host = FakeHost::new(&store, Some("1.0.0"));
        let request = UpdateParams {
            relaunch: false,
            ..params("1.0.1", Some(&source))
        };

        run_update(&host, request).unwrap();

        assert_eq!(host.launched().len(), 1);
        let kept = UpdateStore::with_key(store, &test_key());
        assert!(kept.take_relaunch().is_none());
    }

    #[test]
    fn refuses_files_the_release_key_did_not_sign() {
        let temp = TempDir::new("unsigned");
        let source = temp.0.join("source");
        let new = version("1.0.1");
        let mut forged = release(&new, b"new installer");
        forged.signature = format!("{}\n", BASE64.encode([1u8; 64]));
        write_release(&source, &new, &forged);
        let host = FakeHost::new(&temp.0.join("store"), Some("1.0.0"));

        let error = run_update(&host, params("1.0.1", Some(&source))).unwrap_err();

        assert!(matches!(error, UpdateError::NotVerified(_)), "{error:?}");
        assert!(host.launched().is_empty());
        assert!(!temp.0.join("store").join("1.0.1").exists());
    }

    #[test]
    fn refuses_an_installer_that_differs_from_its_signed_checksum() {
        let temp = TempDir::new("swapped");
        let source = temp.0.join("source");
        let new = version("1.0.1");
        let mut swapped = release(&new, b"new installer");
        swapped.installer = b"something else".to_vec();
        write_release(&source, &new, &swapped);
        let host = FakeHost::new(&temp.0.join("store"), Some("1.0.0"));

        let error = run_update(&host, params("1.0.1", Some(&source))).unwrap_err();

        assert!(matches!(error, UpdateError::NotVerified(_)), "{error:?}");
        assert!(host.launched().is_empty());
    }

    #[test]
    fn checks_the_kept_copy_again_before_it_runs() {
        let temp = TempDir::new("recheck");
        let store_root = temp.0.join("store");
        let (old, new) = (version("1.0.0"), version("1.0.1"));
        write_release(
            &store_root.join("1.0.0"),
            &old,
            &release(&old, b"old installer"),
        );
        let host = FakeHost::new(&store_root, Some("1.0.1"));
        fs::write(
            store_root
                .join("1.0.0")
                .join(ReleaseFiles::of(&old, InstallerFormat::NATIVE).installer),
            b"tampered",
        )
        .unwrap();

        let error = run_update(&host, params("1.0.0", None)).unwrap_err();

        assert!(matches!(error, UpdateError::NotVerified(_)), "{error:?}");
        assert!(host.launched().is_empty());
        let _ = new;
    }

    #[test]
    fn rolls_back_only_to_the_kept_release() {
        let temp = TempDir::new("rollback");
        let store_root = temp.0.join("store");
        let (old, new) = (version("1.0.0"), version("1.0.1"));
        write_release(
            &store_root.join("1.0.0"),
            &old,
            &release(&old, b"old installer"),
        );
        write_release(
            &store_root.join("1.0.1"),
            &new,
            &release(&new, b"new installer"),
        );
        let host = FakeHost::new(&store_root, Some("1.0.1"));

        let refused = run_update(&host, params("0.9.9", None)).unwrap_err();
        let response = run_update(&host, params("1.0.0", None)).unwrap();

        assert!(
            matches!(refused, UpdateError::VersionRejected(_)),
            "{refused:?}"
        );
        assert_eq!(response.kind, UpdateKind::Rollback);
        assert_eq!(host.launched()[0].1, b"old installer");
        assert_eq!(update_status(&host).previous.as_deref(), Some("1.0.0"));
    }

    #[cfg(not(concord_edition))]
    #[test]
    fn neither_offers_nor_runs_a_kept_release_older_than_the_floor() {
        let temp = TempDir::new("below-floor");
        let store_root = temp.0.join("store");
        let old = version("0.9.8");
        write_release(
            &store_root.join("0.9.8"),
            &old,
            &release(&old, b"old installer"),
        );
        let host = FakeHost::new(&store_root, Some("0.9.9"));

        let error = run_update(&host, params("0.9.8", None)).unwrap_err();

        assert!(
            matches!(error, UpdateError::VersionRejected(_)),
            "{error:?}"
        );
        assert!(host.launched().is_empty());
        let kept = UpdateStore::with_key(store_root, &test_key());
        assert_eq!(kept.previous(&version("0.9.9")), Some(old));
        assert!(update_status(&host).previous.is_none());
    }

    #[test]
    fn an_older_release_the_app_hands_over_is_never_kept_or_run() {
        let temp = TempDir::new("downgrade");
        let source = temp.0.join("source");
        let older = version("0.9.9");
        write_release(&source, &older, &release(&older, b"older installer"));
        let host = FakeHost::new(&temp.0.join("store"), Some("1.0.0"));

        let error = run_update(&host, params("0.9.9", Some(&source))).unwrap_err();

        assert!(
            matches!(error, UpdateError::VersionRejected(_)),
            "{error:?}"
        );
        assert!(host.launched().is_empty());
        assert!(update_status(&host).previous.is_none());
    }

    #[test]
    fn updates_without_a_kept_release_when_the_installed_one_cannot_be_had() {
        let temp = TempDir::new("no-previous");
        let source = temp.0.join("source");
        let new = version("1.0.1");
        write_release(&source, &new, &release(&new, b"new installer"));
        let host = FakeHost::new(&temp.0.join("store"), Some("1.0.0"));

        run_update(&host, params("1.0.1", Some(&source))).unwrap();

        assert_eq!(host.launched().len(), 1);
        assert_eq!(host.logs.lock().unwrap().len(), 1);
        assert!(update_status(&host).previous.is_none());
    }

    #[cfg(not(concord_edition))]
    #[test]
    fn upgrades_from_a_release_older_than_the_floor_without_keeping_it() {
        let temp = TempDir::new("from-below-floor");
        let source = temp.0.join("source");
        let store = temp.0.join("store");
        let (old, new) = (version("0.9.8"), version("0.9.9"));
        write_release(&source, &new, &release(&new, b"new installer"));
        write_release(&source, &old, &release(&old, b"old installer"));
        let host = FakeHost::new(&store, Some("0.9.8"));

        let response = run_update(&host, params("0.9.9", Some(&source))).unwrap();

        assert_eq!(response.kind, UpdateKind::Upgrade);
        assert_eq!(host.launched().len(), 1);
        let kept = UpdateStore::with_key(store, &test_key());
        assert_eq!(kept.retained(), vec![new]);
    }

    #[test]
    fn keeps_two_releases_at_most() {
        let temp = TempDir::new("prune");
        let source = temp.0.join("source");
        let store_root = temp.0.join("store");
        let (oldest, old, new) = (version("0.9.0"), version("1.0.0"), version("1.0.1"));
        write_release(
            &store_root.join("0.9.0"),
            &oldest,
            &release(&oldest, b"oldest"),
        );
        write_release(&store_root.join("1.0.0"), &old, &release(&old, b"old"));
        write_release(&source, &new, &release(&new, b"new"));
        let host = FakeHost::new(&store_root, Some("1.0.0"));

        run_update(&host, params("1.0.1", Some(&source))).unwrap();

        let kept = UpdateStore::with_key(store_root, &test_key());
        assert_eq!(kept.retained(), vec![old, new]);
    }

    #[test]
    fn refuses_requests_it_cannot_tie_to_an_installed_release_or_the_owner() {
        let temp = TempDir::new("refusals");
        let source = temp.0.join("source");
        let new = version("1.0.1");
        write_release(&source, &new, &release(&new, b"new installer"));

        let unrecorded = FakeHost::new(&temp.0.join("a"), None);
        assert!(matches!(
            run_update(&unrecorded, params("1.0.1", Some(&source))),
            Err(UpdateError::Unavailable(_))
        ));

        let host = FakeHost::new(&temp.0.join("b"), Some("1.0.0"));
        let mut stranger = params("1.0.1", Some(&source));
        stranger.pid = 1;
        assert!(matches!(
            run_update(&host, stranger),
            Err(UpdateError::InvalidRequest(_))
        ));
        assert!(matches!(
            run_update(&host, params("v1.0.1", Some(&source))),
            Err(UpdateError::InvalidRequest(_))
        ));
        assert!(matches!(
            run_update(&host, params("1.0.1", None)),
            Err(UpdateError::InvalidRequest(_))
        ));
        assert!(host.launched().is_empty());
    }

    #[test]
    fn the_update_request_takes_no_path_or_argument_of_its_own() {
        let parsed: Result<UpdateParams, _> =
            serde_json::from_str(r#"{"version":"1.0.1","pid":4242,"installer":"C:\\evil.exe"}"#);
        assert!(parsed.is_err());
        let parsed: Result<UpdateParams, _> =
            serde_json::from_str(r#"{"version":"1.0.1","pid":4242,"arguments":["/DIR=x"]}"#);
        assert!(parsed.is_err());
    }

    #[test]
    fn a_relaunch_goes_stale() {
        let relaunch = Relaunch::now(1, 2);

        assert!(relaunch.is_fresh(SystemTime::now()));
        assert!(!relaunch.is_fresh(SystemTime::now() + RELAUNCH_WINDOW + Duration::from_secs(5)));
    }

    #[test]
    fn refuses_upgrade_when_host_installer_verification_fails() {
        let temp = TempDir::new("host-verify-upgrade");
        let source = temp.0.join("source");
        let store = temp.0.join("store");
        let new = version("1.0.1");
        write_release(&source, &new, &release(&new, b"new installer"));
        let mut host = FakeHost::new(&store, Some("1.0.0"));
        host.reject_installer = true;

        let error = run_update(&host, params("1.0.1", Some(&source))).unwrap_err();

        assert!(matches!(error, UpdateError::NotVerified(_)), "{error:?}");
        assert!(host.launched().is_empty());
        assert!(!store.join("1.0.1").exists());
    }

    #[test]
    fn refuses_rollback_when_host_installer_verification_fails() {
        let temp = TempDir::new("host-verify-rollback");
        let store_root = temp.0.join("store");
        let old = version("1.0.0");
        write_release(
            &store_root.join("1.0.0"),
            &old,
            &release(&old, b"old installer"),
        );
        let mut host = FakeHost::new(&store_root, Some("1.0.1"));
        host.reject_installer = true;

        let error = run_update(&host, params("1.0.0", None)).unwrap_err();

        assert!(matches!(error, UpdateError::NotVerified(_)), "{error:?}");
        assert!(host.launched().is_empty());
    }
}
