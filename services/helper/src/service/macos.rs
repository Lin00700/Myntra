use crate::killswitch::{read_root, remove_root, write_root, AdminAction};
use crate::service::hub::{
    ensure_core_sha256_configured, release_managed_core_on_shutdown, routes, serve_guard,
};
use crate::service::unix::AuthorizedIncoming;

use anyhow::{bail, Context, Result};
use once_cell::sync::OnceCell;
use std::ffi::{OsStr, OsString};
use std::fs;
use std::io;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::thread::sleep;
use std::time::{Duration, Instant};
use tokio::runtime::Runtime;
use tokio::signal::unix::{signal, SignalKind};

const LABEL: &str = "io.github.link2theworld.myntra.concord.helper";
const APP_BUNDLE: &str = "io.github.link2theworld.myntra.concord";
const DAEMON: &str = "/Library/LaunchDaemons/io.github.link2theworld.myntra.concord.helper.plist";
/// `macOSConcordHelper` in lib/common/constant.dart.
const HELPER: &str = "/Library/Application Support/Myntra Concord/MyntraConcordHelper";
pub(crate) const CORE: &str = concat!(
    "/Library/Application Support/Myntra Concord/",
    env!("CORE_NAME")
);
const SOURCE: &str = "/Library/Application Support/Myntra Concord/source";
/// `macOSConcordHelperSocket` in lib/common/constant.dart.
const SOCKET: &str = "/var/run/myntra-concord-helper.sock";
const SOCKET_MODE: u32 = 0o600;
const OWNER_FLAG: &str = "--owner-uid";
const BOOTSTRAP_TIMEOUT: Duration = Duration::from_secs(10);
const BOOTSTRAP_INTERVAL: Duration = Duration::from_millis(250);

static OWNER: OnceCell<(u32, u32)> = OnceCell::new();

#[derive(Debug, PartialEq, Eq)]
enum ServiceCommand {
    Run { owner: u32 },
    Install { owner: u32 },
    Uninstall,
    Administer(AdminAction),
}

pub fn main() -> Result<()> {
    let command = service_command(std::env::args_os().skip(1))?;
    // A setuid copy would have root's effective ID without an administrator.
    // SAFETY: neither call takes arguments or can fail.
    if unsafe { libc::getuid() != 0 || libc::geteuid() != 0 } {
        bail!("the helper needs an administrator");
    }
    match command {
        ServiceCommand::Run { owner } => run(owner),
        ServiceCommand::Install { owner } => install(owner),
        ServiceCommand::Uninstall => uninstall(),
        ServiceCommand::Administer(action) => Ok(action.run()?),
    }
}

fn service_command(args: impl IntoIterator<Item = OsString>) -> Result<ServiceCommand> {
    let args: Vec<OsString> = args.into_iter().collect();
    let args: Vec<&OsStr> = args.iter().map(OsString::as_os_str).collect();
    match args.as_slice() {
        [flag, uid] if *flag == OWNER_FLAG => Ok(ServiceCommand::Run {
            owner: owner_uid(uid)?,
        }),
        [command, flag, uid] if *command == "install" && *flag == OWNER_FLAG => {
            Ok(ServiceCommand::Install {
                owner: owner_uid(uid)?,
            })
        }
        [command] if *command == "uninstall" => Ok(ServiceCommand::Uninstall),
        [flag] => AdminAction::parse(flag)
            .map(ServiceCommand::Administer)
            .with_context(|| format!("unknown helper command: {}", flag.to_string_lossy())),
        _ => bail!("the helper takes install, uninstall or {OWNER_FLAG} <uid>"),
    }
}

/// Root would leave the Core nobody to hand its files back to.
fn owner_uid(value: &OsStr) -> Result<u32> {
    value
        .to_str()
        .and_then(|value| value.parse().ok())
        .filter(|uid| *uid != 0)
        .with_context(|| format!("{OWNER_FLAG} is not a user ID"))
}

fn primary_group(uid: u32) -> Result<u32> {
    // SAFETY: only this thread reads the entry, before anything else runs.
    unsafe {
        let entry = libc::getpwuid(uid);
        if entry.is_null() {
            bail!("no account has the user ID {uid}");
        }
        Ok((*entry).pw_gid)
    }
}

pub(super) fn core_owner() -> Option<(u32, u32)> {
    OWNER.get().copied()
}

/// The Core inside the app this copy was installed from.
pub(super) fn bundled_core() -> io::Result<PathBuf> {
    read_root(SOURCE)?
        .map(PathBuf::from)
        .filter(|path| path.is_absolute())
        .ok_or_else(|| io::Error::other("the helper has no record of its app"))
}

fn run(owner: u32) -> Result<()> {
    ensure_core_sha256_configured()?;
    if !bundled_core()?.exists() {
        return Ok(());
    }
    let _ = OWNER.set((owner, primary_group(owner)?));
    let runtime = Runtime::new().context("create helper runtime")?;
    runtime.block_on(async move {
        let mut terminate = signal(SignalKind::terminate()).context("listen for SIGTERM")?;
        let incoming = AuthorizedIncoming::bind(Path::new(SOCKET), SOCKET_MODE, owner)?;
        std::os::unix::fs::chown(SOCKET, Some(owner), None)
            .with_context(|| format!("hand over {SOCKET}"))?;
        serve_guard();
        warp::serve(routes())
            .serve_incoming_with_graceful_shutdown(incoming, async move {
                terminate.recv().await;
            })
            .await;
        release_managed_core_on_shutdown();
        let _ = fs::remove_file(SOCKET);
        Ok(())
    })
}

/// launchd runs these at every boot, so root keeps its own copies where no
/// other account can replace them.
fn install(owner: u32) -> Result<()> {
    primary_group(owner)?;
    // SAFETY: umask cannot fail.
    unsafe { libc::umask(0o022) };
    let helper = std::env::current_exe().context("resolve helper executable path")?;
    let core = helper.with_file_name(env!("CORE_NAME"));
    let source = core
        .to_str()
        .filter(|path| !path.chars().any(char::is_control))
        .context("the app path is not plain UTF-8")?;
    let image = fs::read(&helper).with_context(|| format!("read {}", helper.display()))?;
    let core_image = fs::read(&core).with_context(|| format!("read {}", core.display()))?;
    stop();
    write_root(HELPER, image, 0o755).context("install the helper")?;
    write_root(CORE, core_image, 0o755).context("install the Core")?;
    write_root(SOURCE, source, 0o644).context("record the app")?;
    write_root(DAEMON, daemon_plist(owner), 0o644).context("register the helper")?;
    start()
}

fn uninstall() -> Result<()> {
    stop();
    for path in [DAEMON, HELPER, CORE, SOURCE] {
        remove_root(path).with_context(|| format!("remove {path}"))?;
    }
    Ok(())
}

fn launchctl(args: &[&str]) -> bool {
    Command::new("/bin/launchctl")
        .args(args)
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .status()
        .is_ok_and(|status| status.success())
}

fn stop() {
    launchctl(&["bootout", &format!("system/{LABEL}")]);
}

/// launchd refuses a label until the job it replaces has exited.
fn start() -> Result<()> {
    launchctl(&["enable", &format!("system/{LABEL}")]);
    let deadline = Instant::now() + BOOTSTRAP_TIMEOUT;
    while !launchctl(&["bootstrap", "system", DAEMON]) {
        if Instant::now() >= deadline {
            bail!("launchd did not start the helper");
        }
        sleep(BOOTSTRAP_INTERVAL);
    }
    Ok(())
}

fn daemon_plist(owner: u32) -> String {
    format!(
        r#"<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>{LABEL}</string>
  <key>AssociatedBundleIdentifiers</key>
  <string>{APP_BUNDLE}</string>
  <key>ProgramArguments</key>
  <array>
    <string>{HELPER}</string>
    <string>{OWNER_FLAG}</string>
    <string>{owner}</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <dict>
    <key>SuccessfulExit</key>
    <false/>
  </dict>
  <key>ProcessType</key>
  <string>Interactive</string>
</dict>
</plist>
"#
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    fn parse(args: &[&str]) -> Result<ServiceCommand> {
        service_command(args.iter().map(OsString::from))
    }

    #[test]
    fn parses_the_service_commands() {
        assert_eq!(
            parse(&["--owner-uid", "501"]).unwrap(),
            ServiceCommand::Run { owner: 501 }
        );
        assert_eq!(
            parse(&["install", "--owner-uid", "501"]).unwrap(),
            ServiceCommand::Install { owner: 501 }
        );
        assert_eq!(parse(&["uninstall"]).unwrap(), ServiceCommand::Uninstall);
        assert_eq!(
            parse(&["--strict-off"]).unwrap(),
            ServiceCommand::Administer(AdminAction::StrictOff)
        );
    }

    #[test]
    fn refuses_a_service_without_a_real_owner() {
        for args in [
            &[][..],
            &["--owner-uid"],
            &["--owner-uid", "0"],
            &["--owner-uid", "-1"],
            &["install"],
            &["install", "--owner-uid", "root"],
            &["uninstall", "now"],
            &["--guard-service"],
        ] {
            assert!(parse(args).is_err(), "{args:?}");
        }
    }

    #[test]
    fn launchd_starts_the_installed_copy_for_its_owner() {
        let plist = daemon_plist(501);
        assert!(plist.contains(&format!(
            "<string>{HELPER}</string>\n    <string>--owner-uid</string>\n    <string>501</string>"
        )));
        assert!(plist.contains("<key>SuccessfulExit</key>\n    <false/>"));
        assert!(DAEMON.ends_with(&format!("/{LABEL}.plist")));
    }

    #[test]
    fn the_app_looks_where_the_helper_installs() {
        let constants = include_str!("../../../../lib/common/constant.dart");
        for path in [HELPER, SOCKET] {
            assert!(constants.contains(&format!("'{path}'")), "{path}");
        }
    }
}
