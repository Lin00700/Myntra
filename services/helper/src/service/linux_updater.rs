use crate::service::update::{ReleaseVersion, UpdateError, UpdateKind, RELAUNCH_WINDOW};
use serde::{Deserialize, Serialize};
use std::time::{SystemTime, UNIX_EPOCH};

pub const RPM_PACKAGE_NAME: &str = "myntra-concord";
#[cfg(target_arch = "aarch64")]
pub const RPM_EXPECTED_ARCH: &str = "aarch64";
#[cfg(not(target_arch = "aarch64"))]
pub const RPM_EXPECTED_ARCH: &str = "x86_64";
pub const DEB_PACKAGE_NAME: &str = "myntra-concord";
#[cfg(target_arch = "aarch64")]
pub const DEB_EXPECTED_ARCH: &str = "arm64";
#[cfg(not(target_arch = "aarch64"))]
pub const DEB_EXPECTED_ARCH: &str = "amd64";
/// dpkg keeps the file list of each package it installed. The app checks the
/// same file, `concordDpkgFileList` in lib/common/app_update.dart, so it
/// downloads the package this Helper installs; a test below keeps the two equal.
pub const DPKG_FILE_LIST: &str = "/var/lib/dpkg/info/myntra-concord.list";
pub const DPKG_QUERY_FORMAT: &str = "${db:Status-Abbrev}\t${Version}\n";
/// needrestart would restart units still running the replaced Helper, this
/// update's own among them.
pub const APT_ENVIRONMENT: [(&str, &str); 3] = [
    ("DEBIAN_FRONTEND", "noninteractive"),
    ("LC_ALL", "C"),
    ("NEEDRESTART_SUSPEND", "1"),
];
pub const UPDATE_STORE_DIR: &str = "/var/lib/myntra-concord/updates";
pub const UPDATER_UNIT_NAME: &str = "myntra-concord-updater";
pub const APP_LAUNCHER_PATH: &str = "/usr/bin/myntra-concord";

/// Pinned RSA-4096 RPM signing public key (`linux/packaging/rpm/myntra-concord-rpm.asc`).
pub const RPM_GPG_PUBLIC_KEY: &str = "\
-----BEGIN PGP PUBLIC KEY BLOCK-----

mQINBGso5m8BEADb9yspMYClMyIMcUFI29woQz/dDhYznzfJ5L7Ox/cANgozidwB
c5TRmXsnIx9+y2rGWyRw5VvTNTE9BGjyXDILrW1RWMZ2QWUCV3scSbZ2Qj0ClyqR
3sWhbxvQbxRraWJKaaayfW/3N0maMwrp7BYcdFsBcfo73rhdRfOgCQdxpXFkKYSc
iK//KF86rANXlvwmMSsmUFWynYtCchGBClJLGJAcZXkxRnDI0Kes1xAE9d7TI8+3
kTMjz/997/IDv5fg1zn3gRdF8zKbASm4wD+8fQkmkhBwL9tzvD/ZHYTcewU1aeUd
518qHow//QS600SQOCnCoSgmju1e0HicU26k4aj/lgeze5nnpYQlWwmH3zw7OkaW
cSGkc4pD+vVpMdgyyHz9z1B70j6RUJ6WJNrkkd7lm0T+vOl1vAwbi6d2+qAtGnEG
a0eR5XQwdJ0tghdcfsp1tvRZijb2ynUZbiivhlb4bsL4w13fU2yWh3iY7PiaNgoX
7wboBOk5eFE6rhTgi1AdExMzOtWF9JETsESOCJ8l0joDxUtebrpwswi1c0U+eTRP
w04v7hFhSJ3h7uEI0Ehg4fqGUgo2cRqWCOe6/803eJLon1U/cNT0dv03mhDUZxVj
B9NwTSbDyyqfFlfZDdfXOEvTzxiyqosJ2FlE9RXe10NLf81dCS6gLJ1kRQARAQAB
tBpNeW50cmEgQ29uY29yZCBycG0gc2lnbmluZ4kCbQQTAQgAVxYhBOIpxwSruQ4i
ZNtVgwqldBbt8EDPBQJrKOZvGxSAAAAAAAQADm1hbnUyLDIuNSsxLjEyLDAsMwIb
AwULCQgHAgIiAgYVCgkICwIEFgIDAQIeBwIXgAAKCRAKpXQW7fBAz26OEACdasoY
rFzlArAsKSPjz9y/NUGk5oo+Qyf3Hv5fDcaFgIU8PPf963X7GkL8+UXL0KweG8+n
5adcY+zCib0aAEb/SoC0as86Td1AJhvSiA9nfHps8sXRHdN3VyCka0vdfHLkJ0nc
+2mtncfpG1Ns5yLt+TEUv13NkW9USpfXllwPDqUBfGmZ6dPawqo8kxvVdiymGS0B
CNTIZpN924TY2AqUeFRiWCwOLUCoHsaA+AFCsEaLt+XBYTx+sMSMHZl+ORv1YYnQ
b2SK7gh9nAscwdByIRL2TzDjVpsQlLATbkD926Aj4K8WLCYWTn9sZf72zi0mZS09
n4YLEW6rFOXFda+tuevl9Exr8WYLIDvgRs8pTkk+gQgQzUhoBmk1xHq4lSG4qEEF
Fj8ABlPhcAYhsREVEZhot72XTHbQscn4xcqwhVuCwX4/CVWWqaHkbxD2GWjpQBox
3nC12EvZMKuRaTTfyLNrAKyHLiBRea6u+FSd9KokWUJG3zI0JHA9j2u/k7s8v3m+
2aIfVo6UnizDYzKZ21eVRV0yOdXegpZ0S5krwGhT426naqYAV2zjxthXaKCHnALu
ZEFdCIV7H1KBCtGWWXo1Q3d5CpO9Pkn1JR1F5j4z/hHqnzKm640xo1eVIxQgocJU
ionJpT7EdTEqt6J8amYorXakFc3ec2b+yiPJ3g==
=aXk7
-----END PGP PUBLIC KEY BLOCK-----
";

const ALLOWED_SESSION_ENV: [&str; 25] = [
    "DISPLAY",
    "WAYLAND_DISPLAY",
    "XDG_RUNTIME_DIR",
    "DBUS_SESSION_BUS_ADDRESS",
    "XDG_SESSION_TYPE",
    "XDG_CURRENT_DESKTOP",
    "XDG_SESSION_DESKTOP",
    "XDG_DATA_DIRS",
    "XDG_CONFIG_DIRS",
    "XDG_CONFIG_HOME",
    "XDG_DATA_HOME",
    "XDG_CACHE_HOME",
    "XAUTHORITY",
    "HOME",
    "USER",
    "LOGNAME",
    "PATH",
    "LANG",
    "LANGUAGE",
    "DESKTOP_SESSION",
    "GDMSESSION",
    "GTK_THEME",
    "QT_QPA_PLATFORM",
    "GTK_IM_MODULE",
    "XMODIFIERS",
];

const MAX_ENV_VALUE_BYTES: usize = 4096;

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LinuxRelaunch {
    pub owner_uid: u32,
    pub owner_gid: u32,
    pub created_at: u64,
    pub env: Vec<(String, String)>,
}

impl LinuxRelaunch {
    pub fn now(owner_uid: u32, owner_gid: u32, env: Vec<(String, String)>) -> Self {
        Self {
            owner_uid,
            owner_gid,
            created_at: unix_seconds(SystemTime::now()),
            env,
        }
    }

    pub fn is_fresh(&self, now: SystemTime) -> bool {
        unix_seconds(now).saturating_sub(self.created_at) <= RELAUNCH_WINDOW.as_secs()
    }
}

fn unix_seconds(time: SystemTime) -> u64 {
    time.duration_since(UNIX_EPOCH)
        .map(|duration| duration.as_secs())
        .unwrap_or(0)
}

pub fn rpm_version_to_release(raw: &str) -> Option<ReleaseVersion> {
    let trimmed = raw.trim();
    if trimmed.is_empty() || trimmed.contains('\n') {
        return None;
    }
    ReleaseVersion::parse(&trimmed.replace('~', "-"))
}

/// The package's version with `~` for `-`; an epoch or a Debian revision
/// means a package this project did not build.
pub fn deb_version_to_release(raw: &str) -> Option<ReleaseVersion> {
    let trimmed = raw.trim();
    if trimmed.is_empty() || trimmed.contains([':', '-']) || trimmed.contains(char::is_whitespace) {
        return None;
    }
    ReleaseVersion::parse(&trimmed.replace('~', "-"))
}

/// Only a package dpkg holds as installed, with no error flag, has a version.
pub fn dpkg_installed_version(output: &str) -> Option<ReleaseVersion> {
    let mut lines = output.lines().filter(|line| !line.trim().is_empty());
    let (status, version) = lines.next()?.split_once('\t')?;
    if lines.next().is_some() || status.trim_end() != "ii" {
        return None;
    }
    deb_version_to_release(version)
}

pub fn parse_update_kind(value: &str) -> Option<UpdateKind> {
    match value {
        "upgrade" => Some(UpdateKind::Upgrade),
        "rollback" => Some(UpdateKind::Rollback),
        _ => None,
    }
}

pub fn update_kind_arg(kind: UpdateKind) -> &'static str {
    match kind {
        UpdateKind::Upgrade => "upgrade",
        UpdateKind::Rollback => "rollback",
    }
}

pub fn dnf_arguments(kind: UpdateKind, rpm_path: &str) -> Vec<String> {
    let action = match kind {
        UpdateKind::Upgrade => "upgrade",
        UpdateKind::Rollback => "downgrade",
    };
    vec![
        action.to_string(),
        "-y".to_string(),
        "--disablerepo=*".to_string(),
        rpm_path.to_string(),
    ]
}

/// Like dnf's `--disablerepo=*`, apt reads no package source: otherwise the
/// same version in the repository the deb configures would be fetched in
/// place of the verified file. Nor does it save that sourceless view over the
/// system's package caches.
pub fn apt_get_arguments(kind: UpdateKind, deb_path: &str, lock_wait_secs: u64) -> Vec<String> {
    let mut args: Vec<String> = ["install", "-y", "--no-install-recommends", "--no-remove"]
        .map(str::to_string)
        .to_vec();
    if kind == UpdateKind::Rollback {
        args.push("--allow-downgrades".to_string());
    }
    for option in [
        "Dir::Etc::sourcelist=/dev/null".to_string(),
        "Dir::Etc::sourceparts=/dev/null".to_string(),
        "Dir::Cache::pkgcache=".to_string(),
        "Dir::Cache::srcpkgcache=".to_string(),
        "Dpkg::Options::=--force-confdef".to_string(),
        "Dpkg::Options::=--force-confold".to_string(),
        format!("DPkg::Lock::Timeout={lock_wait_secs}"),
    ] {
        args.push("-o".to_string());
        args.push(option);
    }
    args.push(deb_path.to_string());
    args
}

/// `DPkg::Lock::Timeout` waits only on the dpkg locks; the lock on the
/// download directory, held while apt fetches upgrades, fails at once.
pub fn is_apt_lock_failure(stderr: &str) -> bool {
    stderr.lines().any(|line| {
        line.starts_with("E: ")
            && [
                "Could not get lock",
                "Unable to lock",
                "Unable to acquire the dpkg",
            ]
            .iter()
            .any(|marker| line.contains(marker))
    })
}

pub fn systemd_run_arguments(
    helper_exe: &str,
    version: &ReleaseVersion,
    kind: UpdateKind,
    wait_pid: u32,
) -> Vec<String> {
    vec![
        format!("--unit={UPDATER_UNIT_NAME}"),
        "--collect".to_string(),
        "--no-block".to_string(),
        "-p".to_string(),
        "KillMode=process".to_string(),
        "--".to_string(),
        helper_exe.to_string(),
        "apply-update".to_string(),
        version.to_string(),
        update_kind_arg(kind).to_string(),
        wait_pid.to_string(),
    ]
}

pub fn systemd_run_user_relaunch_arguments(
    launcher: &str,
    env: &[(String, String)],
) -> Vec<String> {
    let mut args = vec![
        "--user".to_string(),
        "--collect".to_string(),
        "--no-block".to_string(),
    ];
    for (key, value) in env {
        args.push(format!("--setenv={key}={value}"));
    }
    args.push("--".to_string());
    args.push(launcher.to_string());
    args
}

pub fn systemd_run_system_relaunch_arguments(
    uid: u32,
    gid: u32,
    launcher: &str,
    env: &[(String, String)],
) -> Vec<String> {
    let mut args = vec![
        format!("--uid={uid}"),
        format!("--gid={gid}"),
        "--collect".to_string(),
        "--no-block".to_string(),
    ];
    for (key, value) in env {
        args.push(format!("--setenv={key}={value}"));
    }
    args.push("--".to_string());
    args.push(launcher.to_string());
    args
}

/// `rpm -K` can still exit 0 on unsigned packages with `digests OK`, so both
/// `digests` and `signatures` must be confirmed with no failure markers.
pub fn is_rpm_signature_ok(output: &str) -> bool {
    let mut lines = output
        .lines()
        .map(str::trim)
        .filter(|line| !line.is_empty());
    let Some(line) = lines.next() else {
        return false;
    };
    if lines.next().is_some() {
        return false;
    }
    let Some((_, verdict)) = line.rsplit_once(':') else {
        return false;
    };
    let tokens: Vec<&str> = verdict.split_whitespace().collect();
    tokens.contains(&"digests")
        && tokens.contains(&"signatures")
        && tokens.last() == Some(&"OK")
        && !tokens.contains(&"NOT")
        && !tokens.contains(&"MISSING")
        && !tokens.contains(&"NOKEY")
}

pub fn verify_rpm_metadata(
    output: &str,
    expected_version: &ReleaseVersion,
    expected_arch: &str,
) -> Result<(), UpdateError> {
    let lines: Vec<&str> = output.lines().map(str::trim).collect();
    if lines.len() != 3 {
        return Err(UpdateError::NotVerified(
            "RPM header query did not return name, architecture and version".to_string(),
        ));
    }
    if lines[0] != RPM_PACKAGE_NAME {
        return Err(UpdateError::NotVerified(format!(
            "RPM package name {} is not {RPM_PACKAGE_NAME}",
            lines[0]
        )));
    }
    if lines[1] != expected_arch {
        return Err(UpdateError::NotVerified(format!(
            "RPM architecture {} is not {expected_arch}",
            lines[1]
        )));
    }
    match rpm_version_to_release(lines[2]) {
        Some(actual) if actual == *expected_version => Ok(()),
        Some(actual) => Err(UpdateError::NotVerified(format!(
            "RPM version {actual} does not match requested {expected_version}"
        ))),
        None => Err(UpdateError::NotVerified(format!(
            "RPM version {} is not a valid release version",
            lines[2]
        ))),
    }
}

/// `dpkg-deb --field` prints each of several fields as `Name: value`.
pub fn verify_deb_metadata(
    output: &str,
    expected_version: &ReleaseVersion,
    expected_arch: &str,
) -> Result<(), UpdateError> {
    let (mut package, mut arch, mut version) = (None, None, None);
    for line in output.lines().filter(|line| !line.trim().is_empty()) {
        let (slot, value) = match line.split_once(':') {
            Some(("Package", value)) => (&mut package, value),
            Some(("Architecture", value)) => (&mut arch, value),
            Some(("Version", value)) => (&mut version, value),
            _ => {
                return Err(UpdateError::NotVerified(format!(
                    "deb control query returned {line:?}"
                )))
            }
        };
        if slot.replace(value.trim()).is_some() {
            return Err(UpdateError::NotVerified(
                "deb control query repeated a field".to_string(),
            ));
        }
    }
    let (Some(package), Some(arch), Some(version)) = (package, arch, version) else {
        return Err(UpdateError::NotVerified(
            "deb control query did not return name, architecture and version".to_string(),
        ));
    };
    if package != DEB_PACKAGE_NAME {
        return Err(UpdateError::NotVerified(format!(
            "deb package name {package} is not {DEB_PACKAGE_NAME}"
        )));
    }
    if arch != expected_arch {
        return Err(UpdateError::NotVerified(format!(
            "deb architecture {arch} is not {expected_arch}"
        )));
    }
    match deb_version_to_release(version) {
        Some(actual) if actual == *expected_version => Ok(()),
        Some(actual) => Err(UpdateError::NotVerified(format!(
            "deb version {actual} does not match requested {expected_version}"
        ))),
        None => Err(UpdateError::NotVerified(format!(
            "deb version {version} is not a valid release version"
        ))),
    }
}

pub fn parse_proc_status_uids(status: &str) -> Option<(u32, u32)> {
    let line = status.lines().find_map(|line| line.strip_prefix("Uid:"))?;
    let mut fields = line.split_whitespace();
    let real = fields.next()?.parse().ok()?;
    let effective = fields.next()?.parse().ok()?;
    Some((real, effective))
}

pub fn is_proc_alive_status(status: &str) -> bool {
    status
        .lines()
        .find_map(|line| line.strip_prefix("State:"))
        .and_then(|value| value.trim().chars().next())
        .is_some_and(|state| !matches!(state, 'Z' | 'X' | 'x'))
}

fn is_allowed_env_key(key: &str) -> bool {
    ALLOWED_SESSION_ENV.contains(&key)
        || key.strip_prefix("LC_").is_some_and(|suffix| {
            !suffix.is_empty()
                && suffix
                    .bytes()
                    .all(|byte| byte.is_ascii_uppercase() || byte.is_ascii_digit() || byte == b'_')
        })
}

pub fn filter_session_environ(raw: &[u8]) -> Vec<(String, String)> {
    let mut filtered = Vec::new();
    for entry in raw.split(|byte| *byte == 0) {
        if entry.is_empty() {
            continue;
        }
        let Ok(text) = std::str::from_utf8(entry) else {
            continue;
        };
        let Some((key, value)) = text.split_once('=') else {
            continue;
        };
        if !is_allowed_env_key(key) || value.len() > MAX_ENV_VALUE_BYTES || value.contains('\0') {
            continue;
        }
        if !filtered.iter().any(|(existing, _)| existing == key) {
            filtered.push((key.to_string(), value.to_string()));
        }
    }
    filtered
}

#[cfg(all(target_os = "linux", concord_edition))]
pub use platform::{apply_update, LinuxUpdateHost};

#[cfg(all(target_os = "linux", concord_edition))]
mod platform {
    use super::*;
    use crate::service::hub::log_message;
    use crate::service::linux::is_app_program;
    use crate::service::update::{
        InstallerFormat, UpdateHost, UpdateLaunch, UpdateStore, VerifiedInstaller,
        UPDATE_SIGNING_PUBLIC_KEY,
    };
    use anyhow::{bail, Context, Result};
    use std::ffi::CString;
    use std::fs::{self, File, OpenOptions};
    use std::io::{self, Error, ErrorKind, Write};
    use std::os::fd::{AsRawFd, FromRawFd, OwnedFd};
    use std::os::unix::ffi::OsStrExt;
    use std::os::unix::fs::{MetadataExt, OpenOptionsExt, PermissionsExt};
    use std::os::unix::process::CommandExt;
    use std::path::{Path, PathBuf};
    use std::process::{Command, ExitStatus, Output, Stdio};
    use std::sync::atomic::{AtomicU64, Ordering};
    use std::thread;
    use std::time::{Duration, Instant};

    const LINUX_RELAUNCH_FILE: &str = "relaunch-linux.json";
    const APP_EXIT_WAIT: Duration = Duration::from_secs(30);
    const APP_EXIT_POLL: Duration = Duration::from_millis(200);
    /// Unattended upgrades on Ubuntu often hold the dpkg locks for minutes.
    const APT_LOCK_WAIT: Duration = Duration::from_secs(600);
    const APT_LOCK_RETRY: Duration = Duration::from_secs(15);
    static VERIFY_SEQUENCE: AtomicU64 = AtomicU64::new(0);

    struct TempVerifyDir(PathBuf);

    impl TempVerifyDir {
        fn create(base: &Path) -> io::Result<Self> {
            let dir = base.join(format!(
                ".verify-{}-{}",
                std::process::id(),
                VERIFY_SEQUENCE.fetch_add(1, Ordering::Relaxed)
            ));
            fs::create_dir(&dir)?;
            fs::set_permissions(&dir, fs::Permissions::from_mode(0o700))?;
            Ok(Self(dir))
        }
    }

    impl Drop for TempVerifyDir {
        fn drop(&mut self) {
            let _ = fs::remove_dir_all(&self.0);
        }
    }

    fn rpm_binary() -> &'static str {
        for candidate in ["/usr/bin/rpm", "/bin/rpm"] {
            if Path::new(candidate).is_file() {
                return candidate;
            }
        }
        "rpm"
    }

    fn dnf_binary() -> &'static str {
        for candidate in ["/usr/bin/dnf", "/usr/bin/dnf5", "/usr/bin/dnf4"] {
            if Path::new(candidate).is_file() {
                return candidate;
            }
        }
        "dnf"
    }

    fn systemd_run_binary() -> &'static str {
        for candidate in ["/usr/bin/systemd-run", "/bin/systemd-run"] {
            if Path::new(candidate).is_file() {
                return candidate;
            }
        }
        "systemd-run"
    }

    fn system_binary(name: &'static str) -> PathBuf {
        ["/usr/bin", "/bin"]
            .iter()
            .map(|dir| Path::new(dir).join(name))
            .find(|path| path.is_file())
            .unwrap_or_else(|| PathBuf::from(name))
    }

    fn installed_format() -> InstallerFormat {
        if Path::new(DPKG_FILE_LIST).is_file() {
            InstallerFormat::Deb
        } else {
            InstallerFormat::Rpm
        }
    }

    fn read_installed_deb_version() -> Option<ReleaseVersion> {
        let output = Command::new(system_binary("dpkg-query"))
            .arg("--show")
            .arg(format!("--showformat={DPKG_QUERY_FORMAT}"))
            .arg(DEB_PACKAGE_NAME)
            .env("LC_ALL", "C")
            .stdin(Stdio::null())
            .stdout(Stdio::piped())
            .stderr(Stdio::null())
            .output()
            .ok()?;
        if !output.status.success() {
            return None;
        }
        dpkg_installed_version(&String::from_utf8_lossy(&output.stdout))
    }

    fn read_installed_rpm_version() -> Option<ReleaseVersion> {
        let output = Command::new(rpm_binary())
            .args(["-q", "--qf", "%{VERSION}\n", RPM_PACKAGE_NAME])
            .env("LC_ALL", "C")
            .stdin(Stdio::null())
            .stdout(Stdio::piped())
            .stderr(Stdio::null())
            .output()
            .ok()?;
        if !output.status.success() {
            return None;
        }
        rpm_version_to_release(&String::from_utf8_lossy(&output.stdout))
    }

    fn ensure_root_dir(path: &Path, mode: u32) -> io::Result<()> {
        let parent = path
            .parent()
            .ok_or_else(|| Error::new(ErrorKind::InvalidInput, "store has no parent"))?;
        let resolved_parent = parent.canonicalize()?;
        for ancestor in resolved_parent.ancestors() {
            let meta = fs::symlink_metadata(ancestor)?;
            if !meta.is_dir() || meta.uid() != 0 || meta.mode() & 0o022 != 0 {
                return Err(Error::new(
                    ErrorKind::PermissionDenied,
                    format!("{} is not a root-only directory", ancestor.display()),
                ));
            }
        }
        if resolved_parent != parent {
            return Err(Error::new(
                ErrorKind::PermissionDenied,
                "update store parent is not at its installed path",
            ));
        }
        match fs::symlink_metadata(path) {
            Ok(meta) => {
                if !meta.is_dir() || meta.file_type().is_symlink() || meta.uid() != 0 {
                    return Err(Error::new(
                        ErrorKind::PermissionDenied,
                        format!("{} is not a root-owned directory", path.display()),
                    ));
                }
                if meta.mode() & 0o777 != mode {
                    fs::set_permissions(path, fs::Permissions::from_mode(mode))?;
                }
                Ok(())
            }
            Err(error) if error.kind() == ErrorKind::NotFound => {
                fs::create_dir(path)?;
                fs::set_permissions(path, fs::Permissions::from_mode(mode))
            }
            Err(error) => Err(error),
        }
    }

    fn secure_store(format: InstallerFormat) -> io::Result<UpdateStore> {
        let state = Path::new("/var/lib/myntra-concord");
        ensure_root_dir(state, 0o755)?;
        let root = PathBuf::from(UPDATE_STORE_DIR);
        ensure_root_dir(&root, 0o700)?;
        Ok(UpdateStore::with_key(root, UPDATE_SIGNING_PUBLIC_KEY).installing(format))
    }

    fn write_pubkey_file(dir: &Path, pubkey: &str) -> io::Result<PathBuf> {
        let path = dir.join("pubkey.asc");
        let mut file = OpenOptions::new()
            .write(true)
            .create_new(true)
            .mode(0o600)
            .open(&path)?;
        file.write_all(pubkey.as_bytes())?;
        file.sync_all()?;
        Ok(path)
    }

    pub(super) fn verify_rpm_package(
        store_root: &Path,
        rpm_path: &Path,
        expected_version: &ReleaseVersion,
        pubkey: &str,
    ) -> Result<(), UpdateError> {
        let temp = TempVerifyDir::create(store_root)
            .map_err(|error| UpdateError::Failed(format!("create temp rpmdb: {error}")))?;
        let rpmdb = temp.0.join("rpmdb");
        fs::create_dir(&rpmdb)
            .and_then(|_| fs::set_permissions(&rpmdb, fs::Permissions::from_mode(0o700)))
            .map_err(|error| UpdateError::Failed(format!("prepare temp rpmdb: {error}")))?;
        let pubkey_path = write_pubkey_file(&temp.0, pubkey)
            .map_err(|error| UpdateError::Failed(format!("write temp pubkey: {error}")))?;

        let import = Command::new(rpm_binary())
            .arg("--dbpath")
            .arg(&rpmdb)
            .arg("--import")
            .arg(&pubkey_path)
            .env("LC_ALL", "C")
            .stdin(Stdio::null())
            .stdout(Stdio::piped())
            .stderr(Stdio::piped())
            .output()
            .map_err(|error| UpdateError::Failed(format!("run rpm --import: {error}")))?;
        if !import.status.success() {
            return Err(UpdateError::Failed(format!(
                "rpm --import failed: {}",
                String::from_utf8_lossy(&import.stderr).trim()
            )));
        }

        let check = Command::new(rpm_binary())
            .arg("--dbpath")
            .arg(&rpmdb)
            .arg("-K")
            .arg(rpm_path)
            .env("LC_ALL", "C")
            .stdin(Stdio::null())
            .stdout(Stdio::piped())
            .stderr(Stdio::piped())
            .output()
            .map_err(|error| UpdateError::Failed(format!("run rpm -K: {error}")))?;
        let stdout = String::from_utf8_lossy(&check.stdout);
        if !check.status.success() || !is_rpm_signature_ok(&stdout) {
            return Err(UpdateError::NotVerified(format!(
                "RPM GPG signature check failed: {}",
                stdout.trim()
            )));
        }

        let query = Command::new(rpm_binary())
            .arg("--dbpath")
            .arg(&rpmdb)
            .args(["-qp", "--qf", "%{NAME}\n%{ARCH}\n%{VERSION}\n"])
            .arg(rpm_path)
            .env("LC_ALL", "C")
            .stdin(Stdio::null())
            .stdout(Stdio::piped())
            .stderr(Stdio::piped())
            .output()
            .map_err(|error| UpdateError::Failed(format!("run rpm -qp: {error}")))?;
        if !query.status.success() {
            return Err(UpdateError::NotVerified(format!(
                "RPM header query failed: {}",
                String::from_utf8_lossy(&query.stderr).trim()
            )));
        }
        verify_rpm_metadata(
            &String::from_utf8_lossy(&query.stdout),
            expected_version,
            RPM_EXPECTED_ARCH,
        )
    }

    pub(super) fn verify_deb_package(
        deb_path: &Path,
        expected_version: &ReleaseVersion,
    ) -> Result<(), UpdateError> {
        let query = Command::new(system_binary("dpkg-deb"))
            .arg("--field")
            .arg(deb_path)
            .args(["Package", "Architecture", "Version"])
            .env("LC_ALL", "C")
            .stdin(Stdio::null())
            .stdout(Stdio::piped())
            .stderr(Stdio::piped())
            .output()
            .map_err(|error| UpdateError::Failed(format!("run dpkg-deb --field: {error}")))?;
        if !query.status.success() {
            return Err(UpdateError::NotVerified(format!(
                "deb control query failed: {}",
                String::from_utf8_lossy(&query.stderr).trim()
            )));
        }
        verify_deb_metadata(
            &String::from_utf8_lossy(&query.stdout),
            expected_version,
            DEB_EXPECTED_ARCH,
        )
    }

    fn verify_package(
        store_root: &Path,
        installer: &VerifiedInstaller,
        version: &ReleaseVersion,
    ) -> Result<(), UpdateError> {
        match installer.format {
            InstallerFormat::Rpm => {
                verify_rpm_package(store_root, &installer.path, version, RPM_GPG_PUBLIC_KEY)
            }
            InstallerFormat::Deb => verify_deb_package(&installer.path, version),
            InstallerFormat::WindowsSetup => Err(UpdateError::NotVerified(
                "a Windows installer is not a Linux package".to_string(),
            )),
        }
    }

    pub(super) fn write_linux_relaunch(
        store_root: &Path,
        relaunch: &LinuxRelaunch,
    ) -> io::Result<()> {
        let path = store_root.join(LINUX_RELAUNCH_FILE);
        let temp = path.with_extension(format!("{}.tmp", std::process::id()));
        let bytes = serde_json::to_vec(relaunch).map_err(Error::other)?;
        let mut file = OpenOptions::new()
            .write(true)
            .create_new(true)
            .mode(0o600)
            .open(&temp)?;
        let result = file
            .write_all(&bytes)
            .and_then(|_| file.sync_all())
            .and_then(|_| fs::rename(&temp, &path));
        if result.is_err() {
            let _ = fs::remove_file(&temp);
        }
        result
    }

    pub(super) fn clear_linux_relaunch(store_root: &Path) {
        let _ = fs::remove_file(store_root.join(LINUX_RELAUNCH_FILE));
    }

    pub(super) fn take_linux_relaunch(store_root: &Path) -> Option<LinuxRelaunch> {
        let path = store_root.join(LINUX_RELAUNCH_FILE);
        let bytes = fs::read(&path).ok()?;
        let _ = fs::remove_file(&path);
        serde_json::from_slice(&bytes).ok()
    }

    fn owner_can_traverse(meta: &fs::Metadata, owner_uid: u32, owner_gid: u32) -> bool {
        (meta.uid() == owner_uid && meta.mode() & 0o100 != 0)
            || (meta.gid() == owner_gid && meta.mode() & 0o010 != 0)
            || (meta.mode() & 0o001 != 0)
    }

    pub(super) fn open_owned_regular_file(
        path: &Path,
        owner_uid: u32,
        owner_gid: u32,
    ) -> io::Result<File> {
        let (Some(parent), Some(file_name)) = (path.parent(), path.file_name()) else {
            return Err(Error::new(
                ErrorKind::InvalidInput,
                "update path has no parent or file name",
            ));
        };
        let folder = fs::canonicalize(parent)?;
        for ancestor in folder.ancestors() {
            let meta = fs::symlink_metadata(ancestor)?;
            if !meta.is_dir() || !owner_can_traverse(&meta, owner_uid, owner_gid) {
                return Err(Error::new(
                    ErrorKind::PermissionDenied,
                    "update directory is not traversable by the Helper owner",
                ));
            }
        }
        let c_folder = CString::new(folder.as_os_str().as_bytes())
            .map_err(|_| Error::new(ErrorKind::InvalidInput, "update directory contains NUL"))?;
        let dir_raw = unsafe {
            libc::open(
                c_folder.as_ptr(),
                libc::O_RDONLY | libc::O_DIRECTORY | libc::O_CLOEXEC,
            )
        };
        if dir_raw < 0 {
            return Err(Error::last_os_error());
        }
        let dir_fd = unsafe { OwnedFd::from_raw_fd(dir_raw) };
        let mut dir_stat: libc::stat = unsafe { std::mem::zeroed() };
        if unsafe { libc::fstat(dir_fd.as_raw_fd(), &mut dir_stat) } != 0 {
            return Err(Error::last_os_error());
        }
        let dir_ok = dir_stat.st_uid == owner_uid
            || (dir_stat.st_uid == 0 && (dir_stat.st_mode & 0o1000 != 0));
        if !dir_ok {
            return Err(Error::new(
                ErrorKind::PermissionDenied,
                "update directory is not owned by the Helper owner",
            ));
        }
        let c_name = CString::new(file_name.as_bytes())
            .map_err(|_| Error::new(ErrorKind::InvalidInput, "update file name contains NUL"))?;
        let file_raw = unsafe {
            libc::openat(
                dir_fd.as_raw_fd(),
                c_name.as_ptr(),
                libc::O_RDONLY | libc::O_NOFOLLOW | libc::O_NONBLOCK | libc::O_CLOEXEC,
            )
        };
        if file_raw < 0 {
            return Err(Error::last_os_error());
        }
        let file = unsafe { File::from_raw_fd(file_raw) };
        let meta = file.metadata()?;
        if !meta.is_file()
            || meta.uid() != owner_uid
            || meta.nlink() != 1
            || meta.mode() & 0o400 == 0
        {
            return Err(Error::new(
                ErrorKind::PermissionDenied,
                "update file must be a readable regular file owned by the Helper owner without extra hard links",
            ));
        }
        Ok(file)
    }

    pub struct LinuxUpdateHost {
        owner_uid: u32,
        owner_gid: u32,
        app_dir: PathBuf,
    }

    impl LinuxUpdateHost {
        pub fn new(owner_uid: u32, owner_gid: u32, app_dir: PathBuf) -> Self {
            Self {
                owner_uid,
                owner_gid,
                app_dir,
            }
        }

        pub(super) fn verify_caller(&self, pid: u32) -> io::Result<()> {
            let status = fs::read_to_string(format!("/proc/{pid}/status"))?;
            let (real_uid, effective_uid) = parse_proc_status_uids(&status)
                .ok_or_else(|| Error::new(ErrorKind::PermissionDenied, "process has no UID"))?;
            if real_uid != self.owner_uid || effective_uid != self.owner_uid {
                return Err(Error::new(
                    ErrorKind::PermissionDenied,
                    "the process runs as another account",
                ));
            }
            let exe = fs::read_link(format!("/proc/{pid}/exe"))?;
            if !is_app_program(&exe, &self.app_dir) {
                return Err(Error::new(
                    ErrorKind::PermissionDenied,
                    "the process is not the installed app",
                ));
            }
            Ok(())
        }
    }

    impl UpdateHost for LinuxUpdateHost {
        fn installed_version(&self) -> Option<ReleaseVersion> {
            match installed_format() {
                InstallerFormat::Deb => read_installed_deb_version(),
                _ => read_installed_rpm_version(),
            }
        }

        fn store(&self) -> io::Result<UpdateStore> {
            secure_store(installed_format())
        }

        fn existing_store(&self) -> Option<UpdateStore> {
            let root = PathBuf::from(UPDATE_STORE_DIR);
            root.is_dir().then(|| {
                UpdateStore::with_key(root, UPDATE_SIGNING_PUBLIC_KEY)
                    .installing(installed_format())
            })
        }

        fn requester_session(&self, pid: u32) -> io::Result<u32> {
            self.verify_caller(pid)?;
            Ok(self.owner_uid)
        }

        fn open_as(&self, pid: u32, path: &Path) -> io::Result<File> {
            self.verify_caller(pid)?;
            open_owned_regular_file(path, self.owner_uid, self.owner_gid)
        }

        fn verify_installer(
            &self,
            installer: &VerifiedInstaller,
            version: &ReleaseVersion,
        ) -> Result<(), UpdateError> {
            verify_package(Path::new(UPDATE_STORE_DIR), installer, version)
        }

        fn launch(&self, _installer: &VerifiedInstaller, _arguments: &[String]) -> io::Result<u32> {
            Err(Error::new(
                ErrorKind::Unsupported,
                "Linux updates launch through launch_update",
            ))
        }

        fn launch_update(&self, request: &UpdateLaunch<'_>) -> io::Result<u32> {
            let helper_exe = std::env::current_exe()?;
            let helper_str = helper_exe
                .to_str()
                .ok_or_else(|| Error::other("helper path is not UTF-8"))?;
            let store_root = request.store.root();
            if request.relaunch {
                let raw_env =
                    fs::read(format!("/proc/{}/environ", request.app_pid)).unwrap_or_default();
                let env = filter_session_environ(&raw_env);
                write_linux_relaunch(
                    store_root,
                    &LinuxRelaunch::now(self.owner_uid, self.owner_gid, env),
                )?;
            } else {
                clear_linux_relaunch(store_root);
            }
            let _ = Command::new("systemctl")
                .args(["reset-failed", &format!("{UPDATER_UNIT_NAME}.service")])
                .stdout(Stdio::null())
                .stderr(Stdio::null())
                .status();
            let args =
                systemd_run_arguments(helper_str, request.version, request.kind, request.app_pid);
            let output = Command::new(systemd_run_binary())
                .args(&args)
                .stdin(Stdio::null())
                .stdout(Stdio::null())
                .stderr(Stdio::piped())
                .output();
            match output {
                Ok(out) if out.status.success() => Ok(std::process::id()),
                Ok(out) => {
                    clear_linux_relaunch(store_root);
                    Err(Error::other(format!(
                        "systemd-run failed: {}",
                        String::from_utf8_lossy(&out.stderr).trim()
                    )))
                }
                Err(error) => {
                    clear_linux_relaunch(store_root);
                    Err(error)
                }
            }
        }

        fn log(&self, message: String) {
            log_message(message);
        }
    }

    fn append_install_log(path: &Path, line: &str) {
        if let Ok(mut file) = OpenOptions::new()
            .create(true)
            .append(true)
            .mode(0o600)
            .open(path)
        {
            let _ = writeln!(file, "{line}");
        }
    }

    fn append_command_output(path: &Path, output: &Output) {
        for stream in [&output.stdout, &output.stderr] {
            let text = String::from_utf8_lossy(stream);
            if !text.trim().is_empty() {
                append_install_log(path, text.trim());
            }
        }
    }

    fn wait_for_app_exit(wait_pid: u32) {
        let status_path = PathBuf::from(format!("/proc/{wait_pid}/status"));
        let deadline = Instant::now() + APP_EXIT_WAIT;
        while Instant::now() < deadline {
            match fs::read_to_string(&status_path) {
                Ok(status) if is_proc_alive_status(&status) => thread::sleep(APP_EXIT_POLL),
                _ => break,
            }
        }
    }

    fn import_system_pubkey(store_root: &Path) -> Result<()> {
        let temp = TempVerifyDir::create(store_root).context("create pubkey staging dir")?;
        let pubkey_path =
            write_pubkey_file(&temp.0, RPM_GPG_PUBLIC_KEY).context("write RPM GPG public key")?;
        let output = Command::new(rpm_binary())
            .arg("--import")
            .arg(&pubkey_path)
            .env("LC_ALL", "C")
            .stdin(Stdio::null())
            .stdout(Stdio::null())
            .stderr(Stdio::piped())
            .output()
            .context("run rpm --import")?;
        if !output.status.success() {
            bail!(
                "rpm --import failed: {}",
                String::from_utf8_lossy(&output.stderr).trim()
            );
        }
        Ok(())
    }

    fn drop_to_owner(command: &mut Command, uid: u32, gid: u32, new_session: bool) {
        unsafe {
            command.pre_exec(move || {
                if libc::setgroups(0, std::ptr::null()) != 0
                    || libc::setresgid(gid, gid, gid) != 0
                    || libc::setresuid(uid, uid, uid) != 0
                {
                    return Err(Error::last_os_error());
                }
                if new_session {
                    let _ = libc::setsid();
                }
                Ok(())
            });
        }
    }

    fn spawn_relaunch(relaunch: &LinuxRelaunch) -> Result<()> {
        if relaunch.owner_uid == 0 || relaunch.owner_gid == 0 {
            bail!("refusing to relaunch app as root");
        }
        let launcher = if Path::new(APP_LAUNCHER_PATH).exists() {
            PathBuf::from(APP_LAUNCHER_PATH)
        } else {
            std::env::current_exe()
                .context("resolve helper executable")?
                .with_file_name("myntra-concord")
        };
        let launcher_str = launcher.to_str().context("launcher path is not UTF-8")?;

        let user_args = systemd_run_user_relaunch_arguments(launcher_str, &relaunch.env);
        let mut user_cmd = Command::new(systemd_run_binary());
        user_cmd
            .args(&user_args)
            .env_clear()
            .envs(relaunch.env.iter().map(|(k, v)| (k, v)))
            .stdin(Stdio::null())
            .stdout(Stdio::null())
            .stderr(Stdio::null());
        drop_to_owner(&mut user_cmd, relaunch.owner_uid, relaunch.owner_gid, false);
        if user_cmd.status().is_ok_and(|status| status.success()) {
            return Ok(());
        }

        let system_args = systemd_run_system_relaunch_arguments(
            relaunch.owner_uid,
            relaunch.owner_gid,
            launcher_str,
            &relaunch.env,
        );
        if Command::new(systemd_run_binary())
            .args(&system_args)
            .stdin(Stdio::null())
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .status()
            .is_ok_and(|status| status.success())
        {
            return Ok(());
        }

        let mut direct = Command::new(&launcher);
        direct
            .env_clear()
            .envs(relaunch.env.iter().map(|(k, v)| (k, v)))
            .stdin(Stdio::null())
            .stdout(Stdio::null())
            .stderr(Stdio::null());
        drop_to_owner(&mut direct, relaunch.owner_uid, relaunch.owner_gid, true);
        direct
            .spawn()
            .with_context(|| format!("relaunch {}", launcher.display()))?;
        Ok(())
    }

    fn run_dnf(rpm_path: &Path, kind: UpdateKind, log_path: &Path) -> Result<ExitStatus> {
        let rpm_str = rpm_path.to_str().context("staged RPM path is not UTF-8")?;
        let output = Command::new(dnf_binary())
            .args(dnf_arguments(kind, rpm_str))
            .env("LC_ALL", "C")
            .stdin(Stdio::null())
            .stdout(Stdio::piped())
            .stderr(Stdio::piped())
            .output()
            .context("run dnf transaction")?;
        append_command_output(log_path, &output);
        Ok(output.status)
    }

    fn run_apt_get(deb_path: &Path, kind: UpdateKind, log_path: &Path) -> Result<ExitStatus> {
        let deb_str = deb_path.to_str().context("staged deb path is not UTF-8")?;
        let deadline = Instant::now() + APT_LOCK_WAIT;
        loop {
            let lock_wait = deadline.saturating_duration_since(Instant::now());
            let output = Command::new(system_binary("apt-get"))
                .args(apt_get_arguments(kind, deb_str, lock_wait.as_secs()))
                .envs(APT_ENVIRONMENT)
                .stdin(Stdio::null())
                .stdout(Stdio::piped())
                .stderr(Stdio::piped())
                .output()
                .context("run apt-get install")?;
            append_command_output(log_path, &output);
            if output.status.success()
                || !is_apt_lock_failure(&String::from_utf8_lossy(&output.stderr))
                || Instant::now() + APT_LOCK_RETRY > deadline
            {
                return Ok(output.status);
            }
            append_install_log(
                log_path,
                "Another package manager holds the apt locks; trying again",
            );
            thread::sleep(APT_LOCK_RETRY);
        }
    }

    pub fn apply_update(version: ReleaseVersion, kind: UpdateKind, wait_pid: u32) -> Result<()> {
        let store = secure_store(installed_format()).context("open Linux update store")?;
        let log_path = store.install_log();
        append_install_log(
            &log_path,
            &format!(
                "Starting Linux {} to {version} (waiting for PID {wait_pid})",
                update_kind_arg(kind)
            ),
        );
        let installer = store
            .verified_installer(&version)
            .map_err(|error| anyhow::anyhow!("{}", error.message()))?;
        verify_package(store.root(), &installer, &version)
            .map_err(|error| anyhow::anyhow!("{}", error.message()))?;

        wait_for_app_exit(wait_pid);
        let (tool, status) = match installer.format {
            InstallerFormat::Rpm => {
                import_system_pubkey(store.root())?;
                ("dnf", run_dnf(&installer.path, kind, &log_path)?)
            }
            InstallerFormat::Deb => ("apt-get", run_apt_get(&installer.path, kind, &log_path)?),
            InstallerFormat::WindowsSetup => bail!("a Windows installer is not a Linux package"),
        };
        if !status.success() {
            clear_linux_relaunch(store.root());
            let _ = store.take_relaunch();
            append_install_log(&log_path, &format!("{tool} exited with {status}"));
            bail!("{tool} failed with {status}");
        }
        append_install_log(&log_path, &format!("Finished Linux update to {version}"));

        let _ = store.take_relaunch();
        if let Some(relaunch) = take_linux_relaunch(store.root()) {
            if relaunch.is_fresh(SystemTime::now()) {
                if let Err(error) = spawn_relaunch(&relaunch) {
                    append_install_log(&log_path, &format!("Relaunch failed: {error:#}"));
                }
            }
        }
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::path::Path;
    use std::time::Duration;

    fn ver(text: &str) -> ReleaseVersion {
        ReleaseVersion::parse(text).unwrap()
    }

    #[test]
    fn converts_rpm_tilde_versions_back_to_release_versions() {
        assert_eq!(rpm_version_to_release("0.9.5\n"), Some(ver("0.9.5")));
        assert_eq!(
            rpm_version_to_release("0.9.5~pre.1\n"),
            Some(ver("0.9.5-pre.1"))
        );
        assert_eq!(
            rpm_version_to_release("0.9.5~pre.1.2"),
            Some(ver("0.9.5-pre.1.2"))
        );
        assert_eq!(rpm_version_to_release(""), None);
        assert_eq!(rpm_version_to_release("0.9.5\n0.9.6\n"), None);
        assert_eq!(rpm_version_to_release("not-a-version"), None);
    }

    #[test]
    fn rpm_signature_verdict_requires_both_digests_and_signatures_ok() {
        assert!(is_rpm_signature_ok(
            "/var/lib/myntra-concord/updates/0.9.5/Myntra-Concord-0.9.5-linux-amd64.rpm: digests signatures OK\n"
        ));
        for rejected in [
            "",
            "/tmp/pkg.rpm: digests OK\n",
            "/tmp/pkg.rpm: digests SIGNATURES NOT OK\n",
            "/tmp/pkg.rpm: DIGESTS signatures NOT OK\n",
            "/tmp/pkg.rpm: digests signatures NOT OK (MISSING KEYS: GPG#edf040cf)\n",
            "/tmp/pkg.rpm: (SHA1) DSA sha1 md5 (GPG) NOT OK (MISSING KEYS: GPG#edf040cf)\n",
            "line1: digests signatures OK\nline2: digests signatures OK\n",
        ] {
            assert!(!is_rpm_signature_ok(rejected), "{rejected:?}");
        }
    }

    #[test]
    fn rpm_metadata_requires_exact_package_arch_and_version() {
        let wrong_arch = if RPM_EXPECTED_ARCH == "x86_64" {
            "aarch64"
        } else {
            "x86_64"
        };
        assert!(verify_rpm_metadata(
            &format!("{RPM_PACKAGE_NAME}\n{RPM_EXPECTED_ARCH}\n0.9.5~pre.1\n"),
            &ver("0.9.5-pre.1"),
            RPM_EXPECTED_ARCH
        )
        .is_ok());
        assert!(verify_rpm_metadata(
            &format!("other-pkg\n{RPM_EXPECTED_ARCH}\n0.9.5\n"),
            &ver("0.9.5"),
            RPM_EXPECTED_ARCH
        )
        .is_err());
        assert!(verify_rpm_metadata(
            &format!("{RPM_PACKAGE_NAME}\n{wrong_arch}\n0.9.5\n"),
            &ver("0.9.5"),
            RPM_EXPECTED_ARCH
        )
        .is_err());
        assert!(verify_rpm_metadata(
            &format!("{RPM_PACKAGE_NAME}\n{RPM_EXPECTED_ARCH}\n0.9.4\n"),
            &ver("0.9.5"),
            RPM_EXPECTED_ARCH
        )
        .is_err());
        assert!(verify_rpm_metadata(
            &format!("{RPM_PACKAGE_NAME}\n{RPM_EXPECTED_ARCH}\n"),
            &ver("0.9.5"),
            RPM_EXPECTED_ARCH
        )
        .is_err());
    }

    #[test]
    fn converts_deb_tilde_versions_back_to_release_versions() {
        assert_eq!(deb_version_to_release("3.5.0\n"), Some(ver("3.5.0")));
        assert_eq!(
            deb_version_to_release("3.5.0~pre.1"),
            Some(ver("3.5.0-pre.1"))
        );
        assert_eq!(
            deb_version_to_release("3.5.0~pre.1.2"),
            Some(ver("3.5.0-pre.1.2"))
        );
        for rejected in [
            "",
            "1:3.5.0",
            "3.5.0-1",
            "3.5.0~pre.1-1",
            "0:3.5.0~pre.1",
            "3.5.0\n3.5.1",
            "3.5 .0",
            "3.5.0+1",
            "not-a-version",
        ] {
            assert_eq!(deb_version_to_release(rejected), None, "{rejected:?}");
        }
    }

    #[test]
    fn reads_the_version_only_of_a_deb_dpkg_fully_installed() {
        let line = DPKG_QUERY_FORMAT
            .replace("${db:Status-Abbrev}", "ii ")
            .replace("${Version}", "3.5.0~pre.1");
        assert_eq!(dpkg_installed_version(&line), Some(ver("3.5.0-pre.1")));
        assert_eq!(dpkg_installed_version("ii\t3.5.0"), Some(ver("3.5.0")));
        for rejected in [
            "",
            "ii 3.5.0\n",
            "rc \t3.5.0\n",
            "hi \t3.5.0\n",
            "iU \t3.5.0\n",
            "iF \t3.5.0\n",
            "iiR\t3.5.0\n",
            "ii \t1:3.5.0\n",
            "ii \t3.5.0-1\n",
            "ii \t3.5.0\nii \t3.5.1\n",
        ] {
            assert_eq!(dpkg_installed_version(rejected), None, "{rejected:?}");
        }
    }

    #[test]
    fn deb_metadata_requires_exact_package_arch_and_version() {
        let wrong_arch = if DEB_EXPECTED_ARCH == "amd64" {
            "arm64"
        } else {
            "amd64"
        };
        let fields = |package: &str, arch: &str, version: &str| {
            format!("Package: {package}\nArchitecture: {arch}\nVersion: {version}\n")
        };
        let target = ver("3.5.0-pre.1");
        assert!(verify_deb_metadata(
            &fields(DEB_PACKAGE_NAME, DEB_EXPECTED_ARCH, "3.5.0~pre.1"),
            &target,
            DEB_EXPECTED_ARCH
        )
        .is_ok());
        assert!(verify_deb_metadata(
            &format!(
                "Version: 3.5.0~pre.1\nPackage: {DEB_PACKAGE_NAME}\nArchitecture: {DEB_EXPECTED_ARCH}\n"
            ),
            &target,
            DEB_EXPECTED_ARCH
        )
        .is_ok());
        for rejected in [
            fields("other-pkg", DEB_EXPECTED_ARCH, "3.5.0~pre.1"),
            fields(DEB_PACKAGE_NAME, wrong_arch, "3.5.0~pre.1"),
            fields(DEB_PACKAGE_NAME, "all", "3.5.0~pre.1"),
            fields(DEB_PACKAGE_NAME, DEB_EXPECTED_ARCH, "3.5.0"),
            fields(DEB_PACKAGE_NAME, DEB_EXPECTED_ARCH, "1:3.5.0~pre.1"),
            fields(DEB_PACKAGE_NAME, DEB_EXPECTED_ARCH, "3.5.0~pre.1-1"),
            format!("Package: {DEB_PACKAGE_NAME}\nArchitecture: {DEB_EXPECTED_ARCH}\n"),
            format!(
                "{}Version: 3.5.0~pre.1\n",
                fields(DEB_PACKAGE_NAME, DEB_EXPECTED_ARCH, "3.5.0~pre.1")
            ),
            format!(
                "{}Depends: libc6\n",
                fields(DEB_PACKAGE_NAME, DEB_EXPECTED_ARCH, "3.5.0~pre.1")
            ),
            format!(
                "{} 3.5.0~pre.2\n",
                fields(DEB_PACKAGE_NAME, DEB_EXPECTED_ARCH, "3.5.0~pre.1")
            ),
            format!("{DEB_PACKAGE_NAME}\n{DEB_EXPECTED_ARCH}\n3.5.0~pre.1\n"),
            String::new(),
        ] {
            assert!(
                matches!(
                    verify_deb_metadata(&rejected, &target, DEB_EXPECTED_ARCH),
                    Err(UpdateError::NotVerified(_))
                ),
                "{rejected:?}"
            );
        }
    }

    #[test]
    fn apt_get_installs_offline_keeps_config_and_downgrades_only_to_roll_back() {
        assert_eq!(
            apt_get_arguments(
                UpdateKind::Upgrade,
                "/var/lib/myntra-concord/updates/3.5.0/pkg.deb",
                600
            ),
            vec![
                "install",
                "-y",
                "--no-install-recommends",
                "--no-remove",
                "-o",
                "Dir::Etc::sourcelist=/dev/null",
                "-o",
                "Dir::Etc::sourceparts=/dev/null",
                "-o",
                "Dir::Cache::pkgcache=",
                "-o",
                "Dir::Cache::srcpkgcache=",
                "-o",
                "Dpkg::Options::=--force-confdef",
                "-o",
                "Dpkg::Options::=--force-confold",
                "-o",
                "DPkg::Lock::Timeout=600",
                "/var/lib/myntra-concord/updates/3.5.0/pkg.deb",
            ]
        );
        assert_eq!(
            apt_get_arguments(
                UpdateKind::Rollback,
                "/var/lib/myntra-concord/updates/3.4.0/pkg.deb",
                42
            ),
            vec![
                "install",
                "-y",
                "--no-install-recommends",
                "--no-remove",
                "--allow-downgrades",
                "-o",
                "Dir::Etc::sourcelist=/dev/null",
                "-o",
                "Dir::Etc::sourceparts=/dev/null",
                "-o",
                "Dir::Cache::pkgcache=",
                "-o",
                "Dir::Cache::srcpkgcache=",
                "-o",
                "Dpkg::Options::=--force-confdef",
                "-o",
                "Dpkg::Options::=--force-confold",
                "-o",
                "DPkg::Lock::Timeout=42",
                "/var/lib/myntra-concord/updates/3.4.0/pkg.deb",
            ]
        );
        assert!(APT_ENVIRONMENT.contains(&("DEBIAN_FRONTEND", "noninteractive")));
        assert!(APT_ENVIRONMENT.contains(&("LC_ALL", "C")));
        assert!(!APT_ENVIRONMENT.iter().any(|(key, _)| *key == "PATH"));
        assert_eq!(DPKG_FILE_LIST, "/var/lib/dpkg/info/myntra-concord.list");
    }

    #[test]
    fn retries_apt_only_when_another_package_manager_holds_a_lock() {
        for locked in [
            "E: Could not get lock /var/cache/apt/archives/lock. It is held by process 1234 (apt-get)\nE: Unable to lock directory /var/cache/apt/archives/\n",
            "E: Could not get lock /var/lib/dpkg/lock-frontend. It is held by process 99 (unattended-upgr)\nN: Be aware that removing the lock file is not a solution and may break your system.\nE: Unable to acquire the dpkg frontend lock (/var/lib/dpkg/lock-frontend), is another process using it?\n",
            "E: Unable to lock the administration directory (/var/lib/dpkg/), is another process using it?\n",
        ] {
            assert!(is_apt_lock_failure(locked), "{locked:?}");
        }
        for failed in [
            "",
            "N: Download is performed unsandboxed as root as file '/var/lib/myntra-concord/updates/3.5.0/pkg.deb' couldn't be accessed by user '_apt'. - pkgAcquire::Run (13: Permission denied)\n",
            "E: Packages were downgraded and -y was used without --allow-downgrades.\n",
            "E: Unable to correct problems, you have held broken packages.\n",
            "W: Could not get lock is not an error line\n",
        ] {
            assert!(!is_apt_lock_failure(failed), "{failed:?}");
        }
    }

    #[test]
    fn the_app_checks_the_dpkg_file_list_the_helper_checks() {
        let dart = include_str!("../../../../lib/common/app_update.dart");

        assert!(dart.contains(&format!("const concordDpkgFileList = '{DPKG_FILE_LIST}';")));
    }

    #[test]
    fn parses_proc_status_uids_and_alive_state() {
        let status =
            "Name:\tmyntra-concord\nState:\tS (sleeping)\nUid:\t1000\t1000\t1000\t1000\nGid:\t1000\t1000\t1000\t1000\n";
        assert_eq!(parse_proc_status_uids(status), Some((1000, 1000)));
        assert!(is_proc_alive_status(status));
        assert!(!is_proc_alive_status("State:\tZ (zombie)\n"));
        assert!(!is_proc_alive_status("State:\tX (dead)\n"));
        assert!(!is_proc_alive_status("Name:\tfoo\n"));
        let setuid = "Uid:\t1000\t0\t0\t0\n";
        assert_eq!(parse_proc_status_uids(setuid), Some((1000, 0)));
        assert_eq!(parse_proc_status_uids("Name:\tfoo\n"), None);
    }

    #[test]
    fn session_environ_filter_keeps_only_safe_desktop_variables() {
        let raw = b"DISPLAY=:0\0WAYLAND_DISPLAY=wayland-0\0LD_PRELOAD=/tmp/evil.so\0XDG_RUNTIME_DIR=/run/user/1000\0DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus\0LC_ALL=en_US.UTF-8\0LC_bad=1\0BASH_ENV=/tmp/pwn\0HOME=/home/user\0";
        let kept = filter_session_environ(raw);
        assert_eq!(
            kept,
            vec![
                ("DISPLAY".to_string(), ":0".to_string()),
                ("WAYLAND_DISPLAY".to_string(), "wayland-0".to_string()),
                ("XDG_RUNTIME_DIR".to_string(), "/run/user/1000".to_string()),
                (
                    "DBUS_SESSION_BUS_ADDRESS".to_string(),
                    "unix:path=/run/user/1000/bus".to_string()
                ),
                ("LC_ALL".to_string(), "en_US.UTF-8".to_string()),
                ("HOME".to_string(), "/home/user".to_string()),
            ]
        );
    }

    #[test]
    fn dnf_and_systemd_run_commands_match_offline_detached_contract() {
        assert_eq!(UPDATE_STORE_DIR, "/var/lib/myntra-concord/updates");
        assert_eq!(APP_LAUNCHER_PATH, "/usr/bin/myntra-concord");
        assert_eq!(
            dnf_arguments(
                UpdateKind::Upgrade,
                "/var/lib/myntra-concord/updates/0.9.5/pkg.rpm"
            ),
            vec![
                "upgrade",
                "-y",
                "--disablerepo=*",
                "/var/lib/myntra-concord/updates/0.9.5/pkg.rpm"
            ]
        );
        assert_eq!(
            dnf_arguments(
                UpdateKind::Rollback,
                "/var/lib/myntra-concord/updates/0.9.4/pkg.rpm"
            ),
            vec![
                "downgrade",
                "-y",
                "--disablerepo=*",
                "/var/lib/myntra-concord/updates/0.9.4/pkg.rpm"
            ]
        );
        assert_eq!(
            systemd_run_arguments(
                "/usr/libexec/myntra-concord/MyntraConcordHelper",
                &ver("0.9.5-pre.1"),
                UpdateKind::Upgrade,
                4242
            ),
            vec![
                "--unit=myntra-concord-updater",
                "--collect",
                "--no-block",
                "-p",
                "KillMode=process",
                "--",
                "/usr/libexec/myntra-concord/MyntraConcordHelper",
                "apply-update",
                "0.9.5-pre.1",
                "upgrade",
                "4242",
            ]
        );
        let env = vec![("DISPLAY".to_string(), ":0".to_string())];
        assert_eq!(
            systemd_run_user_relaunch_arguments(APP_LAUNCHER_PATH, &env),
            vec![
                "--user",
                "--collect",
                "--no-block",
                "--setenv=DISPLAY=:0",
                "--",
                "/usr/bin/myntra-concord",
            ]
        );
        assert_eq!(
            systemd_run_system_relaunch_arguments(1000, 1000, APP_LAUNCHER_PATH, &env),
            vec![
                "--uid=1000",
                "--gid=1000",
                "--collect",
                "--no-block",
                "--setenv=DISPLAY=:0",
                "--",
                "/usr/bin/myntra-concord",
            ]
        );
        assert_eq!(parse_update_kind("upgrade"), Some(UpdateKind::Upgrade));
        assert_eq!(parse_update_kind("rollback"), Some(UpdateKind::Rollback));
        assert_eq!(parse_update_kind("downgrade"), None);
    }

    #[test]
    fn linux_relaunch_record_expires_after_window() {
        let relaunch = LinuxRelaunch::now(1000, 1000, vec![]);
        assert!(relaunch.is_fresh(SystemTime::now()));
        assert!(!relaunch.is_fresh(SystemTime::now() + RELAUNCH_WINDOW + Duration::from_secs(5)));
    }

    #[test]
    fn embedded_rpm_gpg_public_key_matches_repo_key_when_present() {
        assert!(RPM_GPG_PUBLIC_KEY.starts_with("-----BEGIN PGP PUBLIC KEY BLOCK-----\n\n"));
        assert!(RPM_GPG_PUBLIC_KEY.ends_with("=aXk7\n-----END PGP PUBLIC KEY BLOCK-----\n"));
        let repo_key = Path::new(env!("CARGO_MANIFEST_DIR"))
            .join("../../linux/packaging/rpm/myntra-concord-rpm.asc");
        if repo_key.is_file() {
            let disk = std::fs::read_to_string(&repo_key)
                .unwrap()
                .replace("\r\n", "\n");
            assert_eq!(disk, RPM_GPG_PUBLIC_KEY);
        }
    }

    #[cfg(all(target_os = "linux", concord_edition))]
    mod linux_platform_tests {
        use super::super::platform::{
            open_owned_regular_file, take_linux_relaunch, verify_deb_package, verify_rpm_package,
            write_linux_relaunch, LinuxUpdateHost,
        };
        use super::*;
        use std::fs;
        use std::io::Read;
        use std::os::unix::fs::{symlink, PermissionsExt};
        use std::path::PathBuf;
        use std::process::{Command, Stdio};

        fn tool_available(name: &str) -> bool {
            Command::new(name)
                .arg("--version")
                .stdin(Stdio::null())
                .stdout(Stdio::null())
                .stderr(Stdio::null())
                .status()
                .is_ok_and(|status| status.success())
        }

        fn gen_gpg_key(gnupg_home: &Path, name: &str) -> String {
            let batch = format!(
                "%echo Generating test key\n\
                 Key-Type: RSA\n\
                 Key-Length: 2048\n\
                 Name-Real: {name}\n\
                 Name-Email: {name}@example.invalid\n\
                 Expire-Date: 0\n\
                 %no-protection\n\
                 %commit\n"
            );
            let batch_path = gnupg_home.join(format!("{name}.batch"));
            fs::write(&batch_path, batch).unwrap();
            let status = Command::new("gpg")
                .env("GNUPGHOME", gnupg_home)
                .args(["--batch", "--gen-key"])
                .arg(&batch_path)
                .stdin(Stdio::null())
                .stdout(Stdio::null())
                .stderr(Stdio::null())
                .status()
                .unwrap();
            assert!(status.success(), "gpg --gen-key failed for {name}");
            let output = Command::new("gpg")
                .env("GNUPGHOME", gnupg_home)
                .args(["--armor", "--export", name])
                .output()
                .unwrap();
            assert!(output.status.success());
            String::from_utf8(output.stdout).unwrap()
        }

        #[test]
        fn verify_rpm_package_checks_signature_key_tampering_and_metadata() {
            if !["rpm", "rpmbuild", "rpmsign", "gpg"]
                .into_iter()
                .all(tool_available)
            {
                return;
            }
            let temp = TempDir::new("rpm-e2e");
            let gnupg_home = temp.0.join("gnupg");
            fs::create_dir(&gnupg_home).unwrap();
            fs::set_permissions(&gnupg_home, fs::Permissions::from_mode(0o700)).unwrap();

            let key_file = temp.0.join("embedded.asc");
            fs::write(&key_file, RPM_GPG_PUBLIC_KEY).unwrap();
            let shown = Command::new("gpg")
                .env("GNUPGHOME", &gnupg_home)
                .args(["--show-keys", "--with-colons"])
                .arg(&key_file)
                .output()
                .unwrap();
            assert!(shown.status.success());
            let shown_text = String::from_utf8_lossy(&shown.stdout);
            assert!(shown_text.contains("E229C704ABB90E2264DB55830AA57416EDF040CF"));
            assert!(shown_text.contains("Myntra Concord rpm signing"));

            let pub_a = gen_gpg_key(&gnupg_home, "concord-test-a");
            let pub_b = gen_gpg_key(&gnupg_home, "concord-test-b");

            let topdir = temp.0.join("rpmbuild");
            for sub in ["BUILD", "BUILDROOT", "RPMS", "SOURCES", "SPECS", "SRPMS"] {
                fs::create_dir_all(topdir.join(sub)).unwrap();
            }
            let spec_path = topdir.join("SPECS/myntra-concord.spec");
            fs::write(
                &spec_path,
                format!(
                    "Name: {RPM_PACKAGE_NAME}\n\
                     Version: 0.9.5~pre.1\n\
                     Release: 1\n\
                     Summary: Test Concord RPM\n\
                     License: GPLv3\n\
                     %description\n\
                     Test package.\n\
                     %install\n\
                     mkdir -p %{{buildroot}}/usr/bin\n\
                     printf '#!/bin/sh\\n' > %{{buildroot}}/usr/bin/myntra-concord\n\
                     chmod 0755 %{{buildroot}}/usr/bin/myntra-concord\n\
                     %files\n\
                     /usr/bin/myntra-concord\n"
                ),
            )
            .unwrap();
            let build = Command::new("rpmbuild")
                .args(["-bb", "--define"])
                .arg(format!("_topdir {}", topdir.display()))
                .arg(&spec_path)
                .output()
                .unwrap();
            assert!(
                build.status.success(),
                "rpmbuild failed: {}",
                String::from_utf8_lossy(&build.stderr)
            );
            let rpm_path = topdir.join("RPMS").join(RPM_EXPECTED_ARCH).join(format!(
                "{RPM_PACKAGE_NAME}-0.9.5~pre.1-1.{RPM_EXPECTED_ARCH}.rpm"
            ));
            assert!(
                rpm_path.is_file(),
                "missing built RPM at {}",
                rpm_path.display()
            );

            let store_root = temp.0.join("store");
            fs::create_dir(&store_root).unwrap();
            let target = ver("0.9.5-pre.1");

            assert!(matches!(
                verify_rpm_package(&store_root, &rpm_path, &target, &pub_a),
                Err(UpdateError::NotVerified(_))
            ));

            let sign = Command::new("rpmsign")
                .env("GNUPGHOME", &gnupg_home)
                .args(["--define", "_gpg_name concord-test-a", "--addsign"])
                .arg(&rpm_path)
                .output()
                .unwrap();
            assert!(
                sign.status.success(),
                "rpmsign failed: {}",
                String::from_utf8_lossy(&sign.stderr)
            );

            verify_rpm_package(&store_root, &rpm_path, &target, &pub_a).unwrap();
            assert!(matches!(
                verify_rpm_package(&store_root, &rpm_path, &target, &pub_b),
                Err(UpdateError::NotVerified(_))
            ));
            assert!(matches!(
                verify_rpm_package(&store_root, &rpm_path, &ver("0.9.5"), &pub_a),
                Err(UpdateError::NotVerified(_))
            ));

            let tampered = temp.0.join("tampered.rpm");
            let mut bytes = fs::read(&rpm_path).unwrap();
            let last = bytes.last_mut().unwrap();
            *last ^= 0xff;
            fs::write(&tampered, bytes).unwrap();
            assert!(matches!(
                verify_rpm_package(&store_root, &tampered, &target, &pub_a),
                Err(UpdateError::NotVerified(_))
            ));
        }

        #[test]
        fn verify_deb_package_checks_name_architecture_and_version() {
            if !tool_available("dpkg-deb") {
                return;
            }
            let temp = TempDir::new("deb-e2e");
            let build = |name: &str, package: &str, arch: &str, version: &str| {
                let root = temp.0.join(name);
                let control = root.join("DEBIAN");
                fs::create_dir_all(&control).unwrap();
                fs::set_permissions(&control, fs::Permissions::from_mode(0o755)).unwrap();
                fs::create_dir_all(root.join("usr/bin")).unwrap();
                fs::write(root.join("usr/bin/myntra-concord"), "#!/bin/sh\n").unwrap();
                fs::write(
                    control.join("control"),
                    format!(
                        "Package: {package}\n\
                         Version: {version}\n\
                         Architecture: {arch}\n\
                         Maintainer: Test <test@example.invalid>\n\
                         Description: Test Concord deb\n"
                    ),
                )
                .unwrap();
                let deb = temp.0.join(format!("{name}.deb"));
                let output = Command::new("dpkg-deb")
                    .arg("--build")
                    .arg(&root)
                    .arg(&deb)
                    .output()
                    .unwrap();
                assert!(
                    output.status.success(),
                    "dpkg-deb --build failed: {}",
                    String::from_utf8_lossy(&output.stderr)
                );
                deb
            };
            let wrong_arch = if DEB_EXPECTED_ARCH == "amd64" {
                "arm64"
            } else {
                "amd64"
            };
            let target = ver("0.9.5-pre.1");

            let good = build("good", DEB_PACKAGE_NAME, DEB_EXPECTED_ARCH, "0.9.5~pre.1");
            verify_deb_package(&good, &target).unwrap();
            assert!(matches!(
                verify_deb_package(&good, &ver("0.9.5")),
                Err(UpdateError::NotVerified(_))
            ));
            for (name, package, arch, version) in [
                ("other", "other-pkg", DEB_EXPECTED_ARCH, "0.9.5~pre.1"),
                ("arch", DEB_PACKAGE_NAME, wrong_arch, "0.9.5~pre.1"),
                (
                    "epoch",
                    DEB_PACKAGE_NAME,
                    DEB_EXPECTED_ARCH,
                    "1:0.9.5~pre.1",
                ),
                (
                    "revision",
                    DEB_PACKAGE_NAME,
                    DEB_EXPECTED_ARCH,
                    "0.9.5~pre.1-1",
                ),
            ] {
                let deb = build(name, package, arch, version);
                assert!(
                    matches!(
                        verify_deb_package(&deb, &target),
                        Err(UpdateError::NotVerified(_))
                    ),
                    "{name}"
                );
            }

            let garbage = temp.0.join("garbage.deb");
            fs::write(&garbage, b"!<arch>\nnot a package").unwrap();
            assert!(matches!(
                verify_deb_package(&garbage, &target),
                Err(UpdateError::NotVerified(_))
            ));
        }

        #[test]
        fn dpkg_query_prints_status_and_version_as_parsed() {
            if !tool_available("dpkg-query") {
                return;
            }
            let output = Command::new("dpkg-query")
                .arg("--show")
                .arg(format!("--showformat={DPKG_QUERY_FORMAT}"))
                .arg("dpkg")
                .env("LC_ALL", "C")
                .output()
                .unwrap();
            if !output.status.success() {
                return;
            }
            let text = String::from_utf8(output.stdout).unwrap();
            assert_eq!(text.lines().count(), 1, "{text:?}");
            let (status, version) = text.trim_end_matches('\n').split_once('\t').unwrap();
            assert_eq!(status.trim_end(), "ii");
            assert!(!version.is_empty());
        }

        struct TempDir(PathBuf);

        impl TempDir {
            fn new(name: &str) -> Self {
                static SEQ: std::sync::atomic::AtomicU64 = std::sync::atomic::AtomicU64::new(0);
                let path = std::env::temp_dir().join(format!(
                    "myntra-linux-updater-{name}-{}-{}",
                    std::process::id(),
                    SEQ.fetch_add(1, std::sync::atomic::Ordering::Relaxed)
                ));
                let _ = fs::remove_dir_all(&path);
                fs::create_dir_all(&path).unwrap();
                fs::set_permissions(&path, fs::Permissions::from_mode(0o700)).unwrap();
                Self(path)
            }
        }

        impl Drop for TempDir {
            fn drop(&mut self) {
                let _ = fs::remove_dir_all(&self.0);
            }
        }

        #[test]
        fn open_owned_regular_file_enforces_owner_regular_no_links() {
            let temp = TempDir::new("open-owned");
            let uid = unsafe { libc::getuid() };
            let gid = unsafe { libc::getgid() };

            let regular = temp.0.join("pkg.rpm");
            fs::write(&regular, b"rpm-bytes").unwrap();
            let mut opened = open_owned_regular_file(&regular, uid, gid).unwrap();
            let mut contents = Vec::new();
            opened.read_to_end(&mut contents).unwrap();
            assert_eq!(contents, b"rpm-bytes");

            let link = temp.0.join("link.rpm");
            symlink(&regular, &link).unwrap();
            assert!(open_owned_regular_file(&link, uid, gid).is_err());

            let hard = temp.0.join("hard.rpm");
            fs::hard_link(&regular, &hard).unwrap();
            assert!(open_owned_regular_file(&regular, uid, gid).is_err());
            assert!(open_owned_regular_file(&hard, uid, gid).is_err());
            fs::remove_file(&hard).unwrap();

            assert!(open_owned_regular_file(&regular, uid.saturating_add(1), gid).is_err());
        }

        #[test]
        fn linux_relaunch_file_round_trips_with_private_permissions() {
            let temp = TempDir::new("relaunch-io");
            let record =
                LinuxRelaunch::now(1000, 1000, vec![("DISPLAY".to_string(), ":0".to_string())]);
            write_linux_relaunch(&temp.0, &record).unwrap();
            let mode = fs::metadata(temp.0.join("relaunch-linux.json"))
                .unwrap()
                .permissions()
                .mode()
                & 0o777;
            assert_eq!(mode, 0o600);
            assert_eq!(take_linux_relaunch(&temp.0), Some(record));
            assert_eq!(take_linux_relaunch(&temp.0), None);
        }

        #[test]
        fn verify_caller_rejects_wrong_account_and_non_app_binary() {
            let pid = std::process::id();
            let uid = unsafe { libc::getuid() };
            let gid = unsafe { libc::getgid() };
            let host = LinuxUpdateHost::new(uid, gid, PathBuf::from("/usr/libexec/myntra-concord"));
            assert!(host.verify_caller(pid).is_err());

            let wrong_uid = LinuxUpdateHost::new(
                uid.saturating_add(1),
                gid,
                PathBuf::from("/usr/libexec/myntra-concord"),
            );
            assert!(wrong_uid.verify_caller(pid).is_err());
        }
    }
}
