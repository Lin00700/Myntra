#[cfg(concord_edition)]
use crate::edition::{
    LINUX_APP_EXECUTABLES as APP_EXECUTABLES, LINUX_STATE_DIR_NAME as STATE_DIR_NAME,
    SERVICE_NAME as HELPER_BINARY_NAME,
};
use crate::edition::{
    LINUX_OWNER_GID_ENV as OWNER_GID_ENV, LINUX_OWNER_UID_ENV as OWNER_UID_ENV,
    LINUX_RUNTIME_DIR_NAME as RUNTIME_DIR_NAME, LINUX_SERVICE_NAME as SERVICE_NAME,
    LINUX_SOCKET_MODE as SOCKET_MODE, LINUX_SOCKET_PATH as SOCKET_PATH,
    LINUX_UNIT_PATH as UNIT_PATH,
};
#[cfg(concord_edition)]
use crate::killswitch::linux::{
    BOOT_GUARD_SERVICE, BOOT_GUARD_UNIT, BOOT_RULES_DIR, RUNTIME_DIR, STATE_DIR,
};
#[cfg(concord_edition)]
use crate::killswitch::{revert_dns_all, stop_watchdog, write_root, AdminAction};
use crate::service::hub::{
    ensure_core_sha256_configured, release_managed_core_on_shutdown, routes,
};
#[cfg(concord_edition)]
use crate::service::hub::{register_update_host, serve_guard};
#[cfg(concord_edition)]
use crate::service::linux_updater::{
    apply_update, parse_update_kind, LinuxUpdateHost, UPDATE_STORE_DIR,
};
use crate::service::unix::AuthorizedIncoming;
#[cfg(concord_edition)]
use crate::service::update::{ReleaseVersion, UpdateKind};

use anyhow::{bail, Context, Result};
#[cfg(concord_edition)]
use once_cell::sync::OnceCell;
use std::ffi::{OsStr, OsString};
use std::fs;
use std::io::{Error, ErrorKind};
#[cfg(not(concord_edition))]
use std::os::unix::fs::FileTypeExt;
use std::os::unix::fs::{MetadataExt, PermissionsExt};
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
#[cfg(concord_edition)]
use tokio::net::UnixStream;
use tokio::runtime::Runtime;
use tokio::signal::unix::{signal, SignalKind};

const OWNER_UID_FLAG: &str = "--owner-uid";

#[cfg(concord_edition)]
static APP_DIR: OnceCell<PathBuf> = OnceCell::new();

#[derive(Debug, PartialEq, Eq)]
enum ServiceCommand {
    Run,
    Install {
        owner_uid: Option<u32>,
    },
    Uninstall,
    #[cfg(concord_edition)]
    Administer(AdminAction),
    #[cfg(concord_edition)]
    Repair,
    #[cfg(concord_edition)]
    ApplyUpdate {
        version: ReleaseVersion,
        kind: UpdateKind,
        wait_pid: u32,
    },
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
struct Owner {
    uid: u32,
    gid: u32,
}

pub fn main() -> Result<()> {
    let command = service_command(std::env::args_os().skip(1))?;
    #[cfg(concord_edition)]
    if unsafe { libc::getuid() != 0 || libc::geteuid() != 0 } {
        bail!("the helper needs an administrator");
    }
    match command {
        ServiceCommand::Run => run_service(),
        ServiceCommand::Install { owner_uid } => install_service(owner_uid),
        ServiceCommand::Uninstall => uninstall_service(),
        #[cfg(concord_edition)]
        ServiceCommand::Administer(action) => Ok(action.run()?),
        #[cfg(concord_edition)]
        ServiceCommand::Repair => repair_service(),
        #[cfg(concord_edition)]
        ServiceCommand::ApplyUpdate {
            version,
            kind,
            wait_pid,
        } => apply_update(version, kind, wait_pid),
    }
}

fn service_command(args: impl IntoIterator<Item = OsString>) -> Result<ServiceCommand> {
    let args: Vec<OsString> = args.into_iter().collect();
    let args: Vec<&OsStr> = args.iter().map(OsString::as_os_str).collect();
    match args.as_slice() {
        [] => Ok(ServiceCommand::Run),
        [command] if *command == OsStr::new("install") => {
            Ok(ServiceCommand::Install { owner_uid: None })
        }
        [command, flag, uid]
            if *command == OsStr::new("install") && *flag == OsStr::new(OWNER_UID_FLAG) =>
        {
            let value = uid
                .to_str()
                .with_context(|| format!("{OWNER_UID_FLAG} is not UTF-8"))?;
            Ok(ServiceCommand::Install {
                owner_uid: Some(
                    parse_owner_id(value)
                        .with_context(|| format!("{OWNER_UID_FLAG} is not a usable ID"))?,
                ),
            })
        }
        [command] if *command == OsStr::new("uninstall") => Ok(ServiceCommand::Uninstall),
        #[cfg(concord_edition)]
        [command, version, kind, wait_pid] if *command == OsStr::new("apply-update") => {
            let version = version
                .to_str()
                .and_then(ReleaseVersion::parse)
                .context("apply-update requires a valid release version")?;
            let kind = kind
                .to_str()
                .and_then(parse_update_kind)
                .context("apply-update kind must be upgrade or rollback")?;
            let wait_pid = wait_pid
                .to_str()
                .and_then(|value| value.parse::<u32>().ok())
                .filter(|pid| *pid != 0)
                .context("apply-update requires a non-zero process ID")?;
            Ok(ServiceCommand::ApplyUpdate {
                version,
                kind,
                wait_pid,
            })
        }
        #[cfg(concord_edition)]
        [flag] if *flag == OsStr::new("--repair") => Ok(ServiceCommand::Repair),
        #[cfg(concord_edition)]
        [flag] if AdminAction::parse(flag).is_some() => Ok(ServiceCommand::Administer(
            AdminAction::parse(flag).expect("matched above"),
        )),
        [value] => bail!("unknown helper command: {}", value.to_string_lossy()),
        _ => bail!("helper accepts at most one command"),
    }
}

pub(super) fn core_owner() -> Result<(u32, u32), Error> {
    let owner = owner_from_env().map_err(Error::other)?;
    Ok((owner.uid, owner.gid))
}

#[cfg(not(concord_edition))]
pub(super) fn owner_socket_address(address: &str) -> Result<String, Error> {
    let owner = owner_from_env().map_err(Error::other)?;
    private_socket(Path::new(address), owner.uid)?
        .into_os_string()
        .into_string()
        .map_err(|_| Error::other("Core address is not UTF-8"))
}

/// Dialling the folder's real path leaves no link to repoint; a shared folder
/// above is safe only when sticky, as nobody else may then move what is in it.
#[cfg(not(concord_edition))]
fn private_socket(address: &Path, owner_uid: u32) -> Result<PathBuf, Error> {
    let (Some(folder), Some(name)) = (address.parent(), address.file_name()) else {
        return Err(Error::other("Core address names no socket"));
    };
    let folder = fs::canonicalize(folder)?;
    for (depth, path) in folder.ancestors().enumerate() {
        let metadata = fs::symlink_metadata(path)?;
        let trusted = metadata.uid() == owner_uid || (depth > 0 && metadata.uid() == 0);
        let shared = metadata.mode() & 0o022 != 0;
        let sticky = metadata.mode() & 0o1000 != 0;
        if !metadata.is_dir() || !trusted || (shared && (depth == 0 || !sticky)) {
            return Err(Error::other(format!(
                "another account could swap the Core socket through {}",
                path.display()
            )));
        }
    }
    let socket = folder.join(name);
    let metadata = fs::symlink_metadata(&socket)?;
    if !metadata.file_type().is_socket() || metadata.uid() != owner_uid {
        return Err(Error::other(
            "Core address is not a socket owned by the Helper owner",
        ));
    }
    Ok(socket)
}

fn owner_from_env() -> Result<Owner> {
    Ok(Owner {
        uid: read_id_env(OWNER_UID_ENV)?,
        gid: read_id_env(OWNER_GID_ENV)?,
    })
}

fn read_id_env(name: &str) -> Result<u32> {
    let value = std::env::var(name).with_context(|| format!("{name} is not set"))?;
    parse_owner_id(&value).with_context(|| format!("{name} is not a usable ID"))
}

/// Root owns the Core already; an owner of 0 would mean the service is running
/// for nobody and would hand the Core the credentials it is trying to avoid.
fn parse_owner_id(value: &str) -> Result<u32> {
    let id: u32 = value.trim().parse().context("expected an unsigned ID")?;
    if id == 0 {
        bail!("expected a non-root ID");
    }
    Ok(id)
}

fn resolve_owner(explicit_uid: Option<u32>) -> Result<Owner> {
    let uid = match explicit_uid {
        Some(uid) => uid,
        None => invoking_uid()?,
    };
    let gid = primary_group(uid)?;
    Ok(Owner { uid, gid })
}

/// pkexec and sudo both name the user who asked for the elevation; without one
/// there is nobody to grant the socket to, so installation has no owner.
fn invoking_uid() -> Result<u32> {
    let uid = ["PKEXEC_UID", "SUDO_UID"]
        .into_iter()
        .find_map(|name| std::env::var(name).ok())
        .context("neither PKEXEC_UID nor SUDO_UID is set; run the installer through pkexec")?;
    parse_owner_id(&uid).context("the invoking user ID is not usable")
}

fn primary_group(uid: u32) -> Result<u32> {
    let entry = unsafe { libc::getpwuid(uid) };
    if !entry.is_null() {
        let gid = unsafe { (*entry).pw_gid };
        if gid == 0 {
            bail!("the invoking group is not usable");
        }
        return Ok(gid);
    }
    let output = Command::new("id")
        .args(["-g", &uid.to_string()])
        .output()
        .context("query the invoking user")?;
    if !output.status.success() {
        bail!("id -g {uid} failed with {}", output.status);
    }
    let value = String::from_utf8(output.stdout)
        .context("id returned invalid UTF-8")?
        .trim()
        .to_string();
    if value.is_empty() {
        bail!("id -g {uid} returned nothing");
    }
    parse_owner_id(&value).context("the invoking group is not usable")
}

/// systemd splits `ExecStart=` on whitespace and expands `%` specifiers, so the
/// path travels double-quoted with its quotes, backslashes and `%` escaped.
fn quoted_unit_argument(path: &Path) -> String {
    let mut quoted = String::from("\"");
    for character in path.to_string_lossy().chars() {
        match character {
            '"' | '\\' => {
                quoted.push('\\');
                quoted.push(character);
            }
            '%' => quoted.push_str("%%"),
            _ => quoted.push(character),
        }
    }
    quoted.push('"');
    quoted
}

#[cfg(not(concord_edition))]
fn unit_contents(executable: &Path, owner: Owner) -> String {
    format!(
        "[Unit]\n\
         Description=FlClash Helper starts the FlClash Core with the privileges TUN mode needs.\n\
         After=nftables.service iptables.service\n\
         StartLimitIntervalSec=60\n\
         StartLimitBurst=5\n\
         \n\
         [Service]\n\
         Type=simple\n\
         ExecStart={executable}\n\
         Group={gid}\n\
         Environment={OWNER_UID_ENV}={uid}\n\
         Environment={OWNER_GID_ENV}={gid}\n\
         RuntimeDirectory={RUNTIME_DIR_NAME}\n\
         RuntimeDirectoryMode=0755\n\
         Restart=on-failure\n\
         RestartSec=5\n\
         \n\
         [Install]\n\
         WantedBy=multi-user.target\n",
        executable = quoted_unit_argument(executable),
        uid = owner.uid,
        gid = owner.gid,
    )
}

#[cfg(concord_edition)]
fn unit_contents(executable: &Path, owner: Owner) -> String {
    format!(
        "[Unit]\n\
         Description=Myntra Concord Helper starts the Concord Core and maintains the nftables kill switch.\n\
         After=nftables.service firewalld.service systemd-resolved.service\n\
         StartLimitIntervalSec=60\n\
         StartLimitBurst=5\n\
         \n\
         [Service]\n\
         Type=simple\n\
         ExecStart={executable}\n\
         Environment={OWNER_UID_ENV}={uid}\n\
         Environment={OWNER_GID_ENV}={gid}\n\
         RuntimeDirectory={RUNTIME_DIR_NAME}\n\
         RuntimeDirectoryMode=0755\n\
         StateDirectory={STATE_DIR_NAME}\n\
         StateDirectoryMode=0755\n\
         Restart=on-failure\n\
         RestartSec=5\n\
         \n\
         [Install]\n\
         WantedBy=multi-user.target\n",
        executable = quoted_unit_argument(executable),
        uid = owner.uid,
        gid = owner.gid,
    )
}

/// The unit runs this binary as root at every boot, so one the invoking user
/// could overwrite would turn a single polkit approval into standing root.
fn ensure_root_owned(executable: &Path) -> Result<()> {
    let directory = executable
        .parent()
        .context("helper executable has no parent directory")?;
    #[cfg(concord_edition)]
    let paths: Vec<&Path> = std::iter::once(executable)
        .chain(directory.ancestors())
        .collect();
    #[cfg(not(concord_edition))]
    let paths = [executable, directory];
    for path in paths {
        let metadata =
            fs::symlink_metadata(path).with_context(|| format!("inspect {}", path.display()))?;
        if metadata.file_type().is_symlink() || metadata.uid() != 0 || metadata.mode() & 0o022 != 0
        {
            bail!(
                "{} must be owned by root and not writable by group or others to run as a service; \
                 install the package instead of running an unpacked bundle",
                path.display()
            );
        }
    }
    Ok(())
}

fn installed_owner_uid(unit: &str) -> Option<u32> {
    let prefix = format!("Environment={OWNER_UID_ENV}=");
    unit.lines()
        .find_map(|line| line.strip_prefix(prefix.as_str()))
        .and_then(|value| value.trim().parse().ok())
}

fn ensure_unit_is_free_for(owner: Owner) -> Result<()> {
    let existing = match fs::read_to_string(UNIT_PATH) {
        Ok(contents) => contents,
        Err(error) if error.kind() == ErrorKind::NotFound => return Ok(()),
        Err(error) => return Err(error).with_context(|| format!("read {UNIT_PATH}")),
    };
    #[cfg(concord_edition)]
    let binary = HELPER_BINARY_NAME;
    #[cfg(not(concord_edition))]
    let binary = "FlClashHelperService";
    match installed_owner_uid(&existing) {
        Some(uid) if uid != owner.uid => bail!(
            "the Helper is already installed for UID {uid}; \
             run `{binary} uninstall` as that user first"
        ),
        _ => Ok(()),
    }
}

fn install_service(explicit_owner_uid: Option<u32>) -> Result<()> {
    #[cfg(concord_edition)]
    unsafe {
        libc::umask(0o022);
    }
    let executable = std::env::current_exe().context("resolve helper executable path")?;
    ensure_root_owned(&executable)?;
    let owner = resolve_owner(explicit_owner_uid)?;
    ensure_unit_is_free_for(owner)?;

    let contents = unit_contents(&executable, owner);
    #[cfg(concord_edition)]
    write_root(UNIT_PATH, contents, 0o644).with_context(|| format!("write {UNIT_PATH}"))?;
    #[cfg(not(concord_edition))]
    {
        fs::write(UNIT_PATH, contents).with_context(|| format!("write {UNIT_PATH}"))?;
        fs::set_permissions(UNIT_PATH, fs::Permissions::from_mode(0o644))
            .with_context(|| format!("secure {UNIT_PATH}"))?;
    }

    run_systemctl(&["daemon-reload"])?;
    run_systemctl(&["enable", SERVICE_NAME])?;
    run_systemctl(&["restart", SERVICE_NAME])
}

fn remove_if_present(path: &str) -> Result<bool> {
    match fs::remove_file(path) {
        Ok(()) => Ok(true),
        Err(error) if error.kind() == ErrorKind::NotFound => Ok(false),
        Err(error) => Err(error).with_context(|| format!("remove {path}")),
    }
}

fn uninstall_service() -> Result<()> {
    silence_systemctl(&["disable", "--now", SERVICE_NAME]);
    #[cfg(concord_edition)]
    silence_systemctl(&["disable", "--now", BOOT_GUARD_SERVICE]);
    let removed = remove_if_present(UNIT_PATH)?;
    #[cfg(concord_edition)]
    let removed = {
        let removed_boot = remove_if_present(BOOT_GUARD_UNIT)?;
        let _ = remove_if_present(SOCKET_PATH);
        let _ = fs::remove_dir_all(UPDATE_STORE_DIR);
        removed || removed_boot
    };
    if !removed {
        return Ok(());
    }
    run_systemctl(&["daemon-reload"])
}

#[cfg(concord_edition)]
fn repair_service() -> Result<()> {
    let release_result = crate::killswitch::release();
    revert_dns_all();
    silence_systemctl(&["disable", "--now", SERVICE_NAME]);
    silence_systemctl(&["disable", "--now", BOOT_GUARD_SERVICE]);
    let _ = remove_if_present(UNIT_PATH);
    let _ = remove_if_present(BOOT_GUARD_UNIT);
    silence_systemctl(&["daemon-reload"]);
    for directory in [BOOT_RULES_DIR, STATE_DIR, RUNTIME_DIR] {
        match fs::remove_dir_all(directory) {
            Ok(()) => {}
            Err(error) if error.kind() == ErrorKind::NotFound => {}
            Err(error) => return Err(error).with_context(|| format!("remove {directory}")),
        }
    }
    release_result.context("release kill switch during repair")
}

/// A package removal runs this twice, so the second `disable` reporting a unit
/// that is already gone is expected rather than something to print.
fn silence_systemctl(arguments: &[&str]) {
    let _ = Command::new("systemctl")
        .args(arguments)
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .status();
}

fn run_systemctl(arguments: &[&str]) -> Result<()> {
    let status = Command::new("systemctl")
        .args(arguments)
        .status()
        .with_context(|| format!("run systemctl {}", arguments.join(" ")))?;
    if !status.success() {
        bail!("systemctl {} failed with {status}", arguments.join(" "));
    }
    Ok(())
}

#[cfg(concord_edition)]
fn from_the_app(stream: &UnixStream) -> bool {
    APP_DIR
        .get()
        .is_some_and(|dir| peer_program(stream).is_ok_and(|program| is_app_program(&program, dir)))
}

#[cfg(concord_edition)]
pub(super) fn is_app_program(program: &Path, dir: &Path) -> bool {
    APP_EXECUTABLES
        .iter()
        .map(|name| dir.join(name))
        .any(|app| app == program || fs::canonicalize(&app).is_ok_and(|app| app == program))
}

#[cfg(concord_edition)]
fn peer_program(stream: &UnixStream) -> Result<PathBuf, Error> {
    let pid = stream
        .peer_cred()?
        .pid()
        .filter(|pid| *pid > 0)
        .ok_or_else(|| Error::other("peer connection has no process ID"))?;
    fs::read_link(format!("/proc/{pid}/exe"))
}

fn run_service() -> Result<()> {
    #[cfg(concord_edition)]
    unsafe {
        libc::umask(0o022);
    }
    ensure_core_sha256_configured()?;
    let owner = owner_from_env()?;
    #[cfg(concord_edition)]
    {
        let helper = std::env::current_exe().context("resolve helper executable path")?;
        if let Some(dir) = helper.parent() {
            let _ = APP_DIR.set(dir.to_owned());
            register_update_host(Box::new(LinuxUpdateHost::new(
                owner.uid,
                owner.gid,
                dir.to_owned(),
            )));
        }
        if let Some(socket_dir) = Path::new(SOCKET_PATH).parent() {
            if !socket_dir.exists() {
                fs::create_dir(socket_dir)
                    .with_context(|| format!("create {}", socket_dir.display()))?;
                fs::set_permissions(socket_dir, fs::Permissions::from_mode(0o755))
                    .with_context(|| format!("secure {}", socket_dir.display()))?;
            }
        }
    }
    let runtime = Runtime::new().context("create helper runtime")?;
    runtime.block_on(async move {
        let mut terminate = signal(SignalKind::terminate()).context("listen for SIGTERM")?;
        let mut interrupt = signal(SignalKind::interrupt()).context("listen for SIGINT")?;
        let shutdown = async move {
            tokio::select! {
                _ = terminate.recv() => {}
                _ = interrupt.recv() => {}
            }
        };
        #[cfg(concord_edition)]
        let admit: fn(&UnixStream) -> bool = from_the_app;
        #[cfg(not(concord_edition))]
        let admit: fn(&tokio::net::UnixStream) -> bool = |_| true;
        let incoming =
            AuthorizedIncoming::bind(Path::new(SOCKET_PATH), SOCKET_MODE, owner.uid, admit)?;
        #[cfg(concord_edition)]
        {
            std::os::unix::fs::chown(SOCKET_PATH, Some(owner.uid), None)
                .with_context(|| format!("hand over {SOCKET_PATH}"))?;
            serve_guard();
        }
        warp::serve(routes())
            .serve_incoming_with_graceful_shutdown(incoming, shutdown)
            .await;
        #[cfg(concord_edition)]
        stop_watchdog();
        release_managed_core_on_shutdown();
        #[cfg(concord_edition)]
        let _ = fs::remove_file(SOCKET_PATH);
        Ok(())
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parses_service_commands() {
        assert_eq!(service_command([]).unwrap(), ServiceCommand::Run);
        assert_eq!(
            service_command([OsString::from("install")]).unwrap(),
            ServiceCommand::Install { owner_uid: None }
        );
        assert_eq!(
            service_command([
                OsString::from("install"),
                OsString::from("--owner-uid"),
                OsString::from("1000"),
            ])
            .unwrap(),
            ServiceCommand::Install {
                owner_uid: Some(1000)
            }
        );
        assert_eq!(
            service_command([OsString::from("uninstall")]).unwrap(),
            ServiceCommand::Uninstall
        );
    }

    #[cfg(concord_edition)]
    #[test]
    fn parses_concord_admin_and_repair_commands() {
        assert_eq!(
            service_command([OsString::from("--release-kill-switch")]).unwrap(),
            ServiceCommand::Administer(AdminAction::Release)
        );
        assert_eq!(
            service_command([OsString::from("--allow-direct")]).unwrap(),
            ServiceCommand::Administer(AdminAction::AllowDirect)
        );
        assert_eq!(
            service_command([OsString::from("--strict-off")]).unwrap(),
            ServiceCommand::Administer(AdminAction::StrictOff)
        );
        assert_eq!(
            service_command([OsString::from("--repair")]).unwrap(),
            ServiceCommand::Repair
        );
        assert_eq!(
            service_command([
                OsString::from("apply-update"),
                OsString::from("0.9.5-pre.1"),
                OsString::from("upgrade"),
                OsString::from("4242"),
            ])
            .unwrap(),
            ServiceCommand::ApplyUpdate {
                version: ReleaseVersion::parse("0.9.5-pre.1").unwrap(),
                kind: UpdateKind::Upgrade,
                wait_pid: 4242,
            }
        );
        assert_eq!(
            service_command([
                OsString::from("apply-update"),
                OsString::from("0.9.4"),
                OsString::from("rollback"),
                OsString::from("99"),
            ])
            .unwrap(),
            ServiceCommand::ApplyUpdate {
                version: ReleaseVersion::parse("0.9.4").unwrap(),
                kind: UpdateKind::Rollback,
                wait_pid: 99,
            }
        );
        assert!(service_command([
            OsString::from("apply-update"),
            OsString::from("0.9.5"),
            OsString::from("downgrade"),
            OsString::from("4242"),
        ])
        .is_err());
        assert!(service_command([
            OsString::from("apply-update"),
            OsString::from("0.9.5"),
            OsString::from("upgrade"),
            OsString::from("0"),
        ])
        .is_err());
    }

    #[test]
    fn rejects_unknown_or_extra_service_commands() {
        assert!(service_command([OsString::from("unknown")]).is_err());
        assert!(service_command([OsString::from("install"), OsString::from("extra")]).is_err());
        assert!(service_command([
            OsString::from("install"),
            OsString::from("--owner-uid"),
            OsString::from("0"),
        ])
        .is_err());
        assert!(service_command([
            OsString::from("install"),
            OsString::from("--owner-uid"),
            OsString::from("root"),
        ])
        .is_err());
    }

    #[test]
    fn rejects_owner_ids_that_cannot_own_a_core() {
        assert_eq!(parse_owner_id(" 1000\n").unwrap(), 1000);
        assert!(parse_owner_id("0").is_err());
        assert!(parse_owner_id("-1").is_err());
        assert!(parse_owner_id("nobody").is_err());
    }

    #[cfg(not(concord_edition))]
    #[test]
    fn unit_names_the_owner_and_the_helper_it_starts() {
        let unit = unit_contents(
            Path::new("/opt/FlClash/FlClashHelperService"),
            Owner {
                uid: 1000,
                gid: 1001,
            },
        );

        assert!(unit.contains("ExecStart=\"/opt/FlClash/FlClashHelperService\"\n"));
        assert!(unit.contains("Group=1001\n"));
        assert!(unit.contains("Environment=FLCLASH_HELPER_OWNER_UID=1000\n"));
        assert!(unit.contains("Environment=FLCLASH_HELPER_OWNER_GID=1001\n"));
        assert!(unit.contains("RuntimeDirectory=flclash\n"));
        assert!(unit.contains("Restart=on-failure\n"));
        assert!(unit.contains("StartLimitBurst=5\n"));
        assert!(!unit.contains("network-online.target"));
    }

    #[cfg(concord_edition)]
    #[test]
    fn concord_unit_uses_selinux_safe_directories_and_order() {
        let unit = unit_contents(
            Path::new("/usr/libexec/myntra-concord/MyntraConcordHelper"),
            Owner {
                uid: 1000,
                gid: 1001,
            },
        );

        assert!(
            unit.contains("After=nftables.service firewalld.service systemd-resolved.service\n")
        );
        assert!(unit.contains("ExecStart=\"/usr/libexec/myntra-concord/MyntraConcordHelper\"\n"));
        assert!(!unit.contains("\nGroup="));
        assert!(unit.contains("Environment=MYNTRA_CONCORD_HELPER_OWNER_UID=1000\n"));
        assert!(unit.contains("Environment=MYNTRA_CONCORD_HELPER_OWNER_GID=1001\n"));
        assert!(unit.contains("RuntimeDirectory=myntra-concord\n"));
        assert!(unit.contains("StateDirectory=myntra-concord\n"));
        assert!(unit.contains("Restart=on-failure\n"));
        assert!(unit.contains("WantedBy=multi-user.target\n"));
        assert!(!unit.contains("network-online.target"));
    }

    #[test]
    fn unit_argument_survives_whitespace_and_specifiers() {
        assert_eq!(
            quoted_unit_argument(Path::new("/home/u/My Apps/100%/a\"b\\c")),
            r#""/home/u/My Apps/100%%/a\"b\\c""#
        );
    }

    #[test]
    fn reads_the_owner_back_out_of_an_installed_unit() {
        let unit = unit_contents(
            Path::new("/usr/libexec/myntra-concord/MyntraConcordHelper"),
            Owner {
                uid: 1000,
                gid: 1001,
            },
        );

        assert_eq!(installed_owner_uid(&unit), Some(1000));
        assert_eq!(installed_owner_uid("[Unit]\n"), None);
    }

    #[cfg(concord_edition)]
    #[tokio::test]
    async fn peer_program_resolves_the_running_executable() {
        let (stream, _other) = UnixStream::pair().unwrap();
        let own = fs::canonicalize(std::env::current_exe().unwrap()).unwrap();
        assert_eq!(peer_program(&stream).unwrap(), own);
        assert!(!from_the_app(&stream));
    }

    #[cfg(concord_edition)]
    #[test]
    fn only_the_concord_app_beside_the_helper_is_admitted() {
        let dir = Path::new("/usr/libexec/myntra-concord");
        for name in APP_EXECUTABLES {
            assert!(is_app_program(&dir.join(name), dir));
        }
        assert!(!is_app_program(&dir.join("concord"), dir));
        assert!(!is_app_program(&dir.join("MyntraConcordHelper"), dir));
        assert!(!is_app_program(Path::new("/tmp/myntra-concord"), dir));
    }

    #[cfg(not(concord_edition))]
    mod standard_socket_tests {
        use super::*;

        const SOCKET_NAME: &str = "MyntraSocket_0123456789abcdef0123456789abcdef.sock";

        fn own_uid() -> u32 {
            unsafe { libc::getuid() }
        }

        fn folder_with_mode(name: &str, mode: u32) -> PathBuf {
            folder_in(Path::new("/tmp"), name, mode)
        }

        fn folder_in(parent: &Path, name: &str, mode: u32) -> PathBuf {
            let path = parent.join(format!("myntra-{name}-{}", std::process::id()));
            let _ = fs::remove_dir_all(&path);
            fs::create_dir(&path).unwrap();
            fs::set_permissions(&path, fs::Permissions::from_mode(mode)).unwrap();
            path
        }

        fn socket_check_in(folder: &Path) -> Result<PathBuf, Error> {
            let address = folder.join(SOCKET_NAME);
            let _ = fs::remove_file(&address);
            let _listener = std::os::unix::net::UnixListener::bind(&address).unwrap();
            let result = private_socket(&address, own_uid());
            fs::remove_file(&address).unwrap();
            result
        }

        #[test]
        fn accepts_a_socket_in_a_folder_only_the_owner_can_change() {
            let folder = folder_with_mode("private-socket", 0o700);
            let real = fs::canonicalize(&folder).unwrap().join(SOCKET_NAME);

            let result = socket_check_in(&folder);

            fs::remove_dir(&folder).unwrap();
            assert_eq!(result.unwrap(), real);
        }

        #[test]
        fn dials_the_real_path_of_a_linked_private_folder() {
            let folder = folder_with_mode("linked-socket", 0o700);
            let link = Path::new("/tmp").join(format!("myntra-socket-link-{}", std::process::id()));
            let _ = fs::remove_file(&link);
            std::os::unix::fs::symlink(&folder, &link).unwrap();
            let real = fs::canonicalize(&folder).unwrap().join(SOCKET_NAME);

            let result = socket_check_in(&link);

            fs::remove_file(&link).unwrap();
            fs::remove_dir(&folder).unwrap();
            assert_eq!(result.unwrap(), real);
        }

        #[test]
        fn refuses_a_socket_below_a_folder_other_accounts_can_change() {
            let shared = folder_with_mode("shared-above", 0o777);
            let folder = folder_in(&shared, "private", 0o700);

            let result = socket_check_in(&folder);

            fs::remove_dir_all(&shared).unwrap();
            assert!(result.is_err());
        }

        #[test]
        fn refuses_a_socket_in_a_folder_other_accounts_can_change() {
            let folder = folder_with_mode("shared-socket", 0o777);

            let result = socket_check_in(&folder);

            fs::remove_dir(&folder).unwrap();
            assert!(result.is_err());
        }

        #[test]
        fn refuses_a_socket_directly_in_tmp() {
            assert!(socket_check_in(Path::new("/tmp")).is_err());
        }

        #[test]
        fn refuses_a_file_that_is_not_a_socket() {
            let folder = folder_with_mode("plain-file", 0o700);
            let address = folder.join(SOCKET_NAME);
            fs::write(&address, b"").unwrap();

            let result = private_socket(&address, own_uid());

            fs::remove_dir_all(&folder).unwrap();
            assert!(result.is_err());
        }
    }
}
