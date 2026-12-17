use crate::edition::SERVICE_NAME;
#[cfg(not(concord_edition))]
use crate::service::hub::register_update_host;
use crate::service::image_access::{ensure_only_trusted_writers, places, Grant, Security};
use crate::service::owner::{owner_sid_arguments, service_command, ServiceCommand};
use crate::service::peer::{process_sid, serve_until, sid_to_string};
#[cfg(not(concord_edition))]
use crate::service::updater::{relaunch_after_update, WindowsUpdateHost};

use anyhow::{bail, Context, Result};
use once_cell::sync::OnceCell;
use std::ffi::{c_void, OsStr, OsString};
use std::fs;
use std::io::Error;
use std::os::windows::ffi::OsStrExt;
use std::os::windows::fs::MetadataExt;
use std::path::Path;
use std::ptr::null_mut;
use std::thread::sleep;
use std::time::{Duration, Instant};

use tokio::runtime::Runtime;
use tokio::sync::watch;

use windows_service::{
    define_windows_service,
    service::{
        Service, ServiceAccess, ServiceAction, ServiceActionType, ServiceControl,
        ServiceControlAccept, ServiceErrorControl, ServiceExitCode, ServiceFailureActions,
        ServiceFailureResetPeriod, ServiceInfo, ServiceStartType, ServiceState, ServiceStatus,
        ServiceType,
    },
    service_control_handler::{self, ServiceControlHandlerResult},
    service_dispatcher,
    service_manager::{ServiceManager, ServiceManagerAccess},
};
use windows_sys::Win32::Foundation::{LocalFree, ERROR_SUCCESS, PSID};
use windows_sys::Win32::Security::Authorization::{GetNamedSecurityInfoW, SE_FILE_OBJECT};
use windows_sys::Win32::Security::{
    GetAce, ACCESS_ALLOWED_ACE, ACE_HEADER, ACL, DACL_SECURITY_INFORMATION, INHERIT_ONLY_ACE,
    OWNER_SECURITY_INFORMATION, PSECURITY_DESCRIPTOR,
};
use windows_sys::Win32::Storage::FileSystem::FILE_ATTRIBUTE_REPARSE_POINT;

const SERVICE_TYPE: ServiceType = ServiceType::OWN_PROCESS;
const SERVICE_OPERATION_TIMEOUT: Duration = Duration::from_secs(10);
const SERVICE_POLL_INTERVAL: Duration = Duration::from_millis(100);
const SERVICE_RESTART_DELAY: Duration = Duration::from_secs(5);
const SERVICE_FAILURE_RESET_PERIOD: Duration = Duration::from_secs(24 * 60 * 60);

const ERROR_SERVICE_ALREADY_RUNNING: i32 = 1056;
const ERROR_SERVICE_DOES_NOT_EXIST: i32 = 1060;
const ERROR_SERVICE_CANNOT_ACCEPT_CTRL: i32 = 1061;
const ERROR_SERVICE_NOT_ACTIVE: i32 = 1062;
const ERROR_SERVICE_MARKED_FOR_DELETE: i32 = 1072;

const ACCESS_ALLOWED_ACE_TYPE: u8 = 0;
const ACCESS_DENIED_ACE_TYPE: u8 = 1;
const ACCESS_DENIED_OBJECT_ACE_TYPE: u8 = 6;
const ACCESS_ALLOWED_CALLBACK_ACE_TYPE: u8 = 9;
const ACCESS_DENIED_CALLBACK_ACE_TYPE: u8 = 10;
const ACCESS_DENIED_CALLBACK_OBJECT_ACE_TYPE: u8 = 12;

static OWNER_SID: OnceCell<String> = OnceCell::new();

pub fn main() -> Result<()> {
    match service_command(std::env::args_os().skip(1))? {
        ServiceCommand::Run { owner_sid } => start_service(owner_sid).map_err(Into::into),
        ServiceCommand::Install { owner_pid } => install_service(owner_pid),
        ServiceCommand::Reinstall { owner_sid } => register_service(owner_sid),
        ServiceCommand::Uninstall => uninstall_service(),
        ServiceCommand::Administer(action) => Ok(action.run()?),
    }
}

fn start_service(owner_sid: String) -> windows_service::Result<()> {
    let _ = OWNER_SID.set(owner_sid);
    service_dispatcher::start(SERVICE_NAME, ffi_service_main)
}

define_windows_service!(ffi_service_main, service_main);

fn service_main(_arguments: Vec<OsString>) {
    let _ = run_windows_service();
}

fn run_windows_service() -> Result<()> {
    let owner_sid = OWNER_SID
        .get()
        .cloned()
        .context("the helper service has no owner")?;
    let (shutdown_tx, mut shutdown_rx) = watch::channel(false);
    let status_handle = service_control_handler::register(
        SERVICE_NAME,
        move |event| -> ServiceControlHandlerResult {
            match event {
                ServiceControl::Interrogate => ServiceControlHandlerResult::NoError,
                ServiceControl::Stop => {
                    let _ = shutdown_tx.send(true);
                    ServiceControlHandlerResult::NoError
                }
                _ => ServiceControlHandlerResult::NotImplemented,
            }
        },
    )
    .context("register helper service control handler")?;

    status_handle
        .set_service_status(service_status(
            ServiceState::StartPending,
            ServiceControlAccept::empty(),
            1,
            SERVICE_OPERATION_TIMEOUT,
            0,
        ))
        .context("report helper service startup")?;

    let runtime = match Runtime::new() {
        Ok(runtime) => runtime,
        Err(error) => {
            let _ = status_handle.set_service_status(service_status(
                ServiceState::Stopped,
                ServiceControlAccept::empty(),
                0,
                Duration::default(),
                1,
            ));
            return Err(error).context("create helper runtime");
        }
    };

    #[cfg(not(concord_edition))]
    register_update_host(Box::new(WindowsUpdateHost::new(owner_sid.clone())));
    #[cfg(not(concord_edition))]
    let relaunch_owner = owner_sid.clone();
    let shutdown_status_handle = status_handle;
    let running_status_handle = status_handle;
    let service_result = runtime.block_on(serve_until(
        owner_sid,
        async move {
            if !*shutdown_rx.borrow() {
                let _ = shutdown_rx.changed().await;
            }
            let _ = shutdown_status_handle.set_service_status(service_status(
                ServiceState::StopPending,
                ServiceControlAccept::empty(),
                1,
                SERVICE_OPERATION_TIMEOUT,
                0,
            ));
        },
        move || {
            running_status_handle
                .set_service_status(service_status(
                    ServiceState::Running,
                    ServiceControlAccept::STOP,
                    0,
                    Duration::default(),
                    0,
                ))
                .context("report helper service running")?;
            // The installer that re-registered this Helper waits for it to
            // run, so the app is reopened only once that installer is done.
            #[cfg(not(concord_edition))]
            std::thread::spawn(move || relaunch_after_update(&relaunch_owner));
            Ok(())
        },
    ));
    let exit_code = u32::from(service_result.is_err());
    let status_result = status_handle.set_service_status(service_status(
        ServiceState::Stopped,
        ServiceControlAccept::empty(),
        0,
        Duration::default(),
        exit_code,
    ));

    service_result.context("run helper service")?;
    status_result.context("report helper service stopped")?;
    Ok(())
}

fn install_service(owner_pid: u32) -> Result<()> {
    let owner_sid = process_sid(owner_pid)
        .with_context(|| format!("read the account of process {owner_pid}"))?;
    register_service(owner_sid)
}

fn register_service(owner_sid: String) -> Result<()> {
    let executable_path = std::env::current_exe().context("resolve helper executable path")?;
    ensure_only_trusted_can_swap(&executable_path, &owner_sid)?;
    let manager = ServiceManager::local_computer(
        None::<&str>,
        ServiceManagerAccess::CONNECT | ServiceManagerAccess::CREATE_SERVICE,
    )
    .context("open Windows service manager")?;
    remove_existing_service(&manager)?;

    let service_info = ServiceInfo {
        name: OsString::from(SERVICE_NAME),
        display_name: OsString::from(SERVICE_NAME),
        service_type: SERVICE_TYPE,
        start_type: ServiceStartType::AutoStart,
        error_control: ServiceErrorControl::Normal,
        executable_path,
        launch_arguments: owner_sid_arguments(&owner_sid),
        dependencies: Vec::new(),
        account_name: None,
        account_password: None,
    };
    let service = manager
        .create_service(
            &service_info,
            ServiceAccess::QUERY_STATUS | ServiceAccess::START | ServiceAccess::CHANGE_CONFIG,
        )
        .context("create helper service")?;
    service
        .update_failure_actions(crash_recovery())
        .context("configure helper service recovery")?;
    if let Err(error) = service.start::<&OsStr>(&[]) {
        if !has_error_code(&error, ERROR_SERVICE_ALREADY_RUNNING) {
            return Err(error).context("start helper service");
        }
    }
    wait_for_running(&service)
}

/// The service manager starts this file as SYSTEM at every boot. A link is
/// refused because its target's access list says nothing about who may
/// repoint it.
fn ensure_only_trusted_can_swap(image: &Path, owner_sid: &str) -> Result<()> {
    for (place, path) in places(image) {
        let metadata =
            fs::symlink_metadata(path).with_context(|| format!("inspect {}", path.display()))?;
        if metadata.file_attributes() & FILE_ATTRIBUTE_REPARSE_POINT != 0 {
            bail!(
                "{} is a link; run the Helper from the folder itself",
                path.display()
            );
        }
        let security = read_security(path)
            .with_context(|| format!("read who may change {}", path.display()))?;
        ensure_only_trusted_writers(place, &security, owner_sid).with_context(|| {
            format!(
                "another account could replace the Helper through {}; install Myntra to \
                 Program Files, or keep it in a folder only administrators and its user can change",
                path.display()
            )
        })?;
    }
    Ok(())
}

fn read_security(path: &Path) -> Result<Security> {
    let name: Vec<u16> = path
        .as_os_str()
        .encode_wide()
        .chain(std::iter::once(0))
        .collect();
    let mut owner: PSID = null_mut();
    let mut dacl: *mut ACL = null_mut();
    let mut descriptor: PSECURITY_DESCRIPTOR = null_mut();
    // SAFETY: the owner and the DACL point into the descriptor, which is freed
    // only after both are read.
    unsafe {
        let status = GetNamedSecurityInfoW(
            name.as_ptr(),
            SE_FILE_OBJECT,
            OWNER_SECURITY_INFORMATION | DACL_SECURITY_INFORMATION,
            &mut owner,
            null_mut(),
            &mut dacl,
            null_mut(),
            &mut descriptor,
        );
        if status != ERROR_SUCCESS {
            return Err(Error::from_raw_os_error(status as i32).into());
        }
        let security = security_from(owner, dacl);
        LocalFree(descriptor as _);
        security
    }
}

/// Only allow entries let anyone in; an entry of a type not read here is
/// refused rather than guessed at.
unsafe fn security_from(owner: PSID, dacl: *const ACL) -> Result<Security> {
    let owner = sid_to_string(owner)?;
    if dacl.is_null() {
        return Ok(Security {
            owner,
            grants: None,
        });
    }
    let mut grants = Vec::new();
    for index in 0..u32::from((*dacl).AceCount) {
        let mut entry: *mut c_void = null_mut();
        if GetAce(dacl, index, &mut entry) == 0 {
            return Err(Error::last_os_error().into());
        }
        let header = *(entry as *const ACE_HEADER);
        match header.AceType {
            ACCESS_ALLOWED_ACE_TYPE | ACCESS_ALLOWED_CALLBACK_ACE_TYPE => {
                let allowed = entry as *const ACCESS_ALLOWED_ACE;
                grants.push(Grant {
                    sid: sid_to_string(std::ptr::addr_of!((*allowed).SidStart) as PSID)?,
                    mask: (*allowed).Mask,
                    inherit_only: u32::from(header.AceFlags) & INHERIT_ONLY_ACE != 0,
                });
            }
            ACCESS_DENIED_ACE_TYPE
            | ACCESS_DENIED_OBJECT_ACE_TYPE
            | ACCESS_DENIED_CALLBACK_ACE_TYPE
            | ACCESS_DENIED_CALLBACK_OBJECT_ACE_TYPE => {}
            other => bail!("its access list holds an entry of type {other}"),
        }
    }
    Ok(Security {
        owner,
        grants: Some(grants),
    })
}

/// The SCM side of the Linux unit's `Restart=on-failure`; a clean stop stays stopped.
fn crash_recovery() -> ServiceFailureActions {
    let restart = ServiceAction {
        action_type: ServiceActionType::Restart,
        delay: SERVICE_RESTART_DELAY,
    };
    ServiceFailureActions {
        reset_period: ServiceFailureResetPeriod::After(SERVICE_FAILURE_RESET_PERIOD),
        reboot_msg: None,
        command: None,
        actions: Some(vec![restart.clone(), restart.clone(), restart]),
    }
}

fn uninstall_service() -> Result<()> {
    let manager = ServiceManager::local_computer(None::<&str>, ServiceManagerAccess::CONNECT)
        .context("open Windows service manager")?;
    remove_existing_service(&manager)
}

fn remove_existing_service(manager: &ServiceManager) -> Result<()> {
    let access = ServiceAccess::QUERY_STATUS | ServiceAccess::STOP | ServiceAccess::DELETE;
    let service = match manager.open_service(SERVICE_NAME, access) {
        Ok(service) => service,
        Err(error) if has_error_code(&error, ERROR_SERVICE_DOES_NOT_EXIST) => return Ok(()),
        Err(error) if has_error_code(&error, ERROR_SERVICE_MARKED_FOR_DELETE) => {
            return wait_for_deletion(manager)
        }
        Err(error) => return Err(error).context("open existing helper service"),
    };

    stop_service(&service)?;
    if let Err(error) = service.delete() {
        if !has_error_code(&error, ERROR_SERVICE_MARKED_FOR_DELETE)
            && !has_error_code(&error, ERROR_SERVICE_DOES_NOT_EXIST)
        {
            return Err(error).context("delete helper service");
        }
    }
    drop(service);
    wait_for_deletion(manager)
}

fn stop_service(service: &Service) -> Result<()> {
    let started_at = Instant::now();
    loop {
        let state = service
            .query_status()
            .context("query helper service before stopping")?
            .current_state;
        if state == ServiceState::Stopped {
            return Ok(());
        }
        if state != ServiceState::StopPending {
            if let Err(error) = service.stop() {
                if has_error_code(&error, ERROR_SERVICE_NOT_ACTIVE) {
                    return Ok(());
                }
                if !has_error_code(&error, ERROR_SERVICE_CANNOT_ACCEPT_CTRL) {
                    return Err(error).context("stop helper service");
                }
            }
        }
        if started_at.elapsed() >= SERVICE_OPERATION_TIMEOUT {
            bail!("timed out waiting for helper service to stop from {state:?}");
        }
        sleep(SERVICE_POLL_INTERVAL);
    }
}

fn wait_for_deletion(manager: &ServiceManager) -> Result<()> {
    let started_at = Instant::now();
    loop {
        match manager.open_service(SERVICE_NAME, ServiceAccess::QUERY_STATUS) {
            Err(error) if has_error_code(&error, ERROR_SERVICE_DOES_NOT_EXIST) => return Ok(()),
            Err(error) if !has_error_code(&error, ERROR_SERVICE_MARKED_FOR_DELETE) => {
                return Err(error).context("check helper service deletion")
            }
            Ok(service) => drop(service),
            Err(_) => {}
        }
        if started_at.elapsed() >= SERVICE_OPERATION_TIMEOUT {
            bail!("timed out waiting for helper service deletion");
        }
        sleep(SERVICE_POLL_INTERVAL);
    }
}

fn wait_for_running(service: &Service) -> Result<()> {
    let started_at = Instant::now();
    loop {
        let state = service
            .query_status()
            .context("query helper service after starting")?
            .current_state;
        match state {
            ServiceState::Running => return Ok(()),
            ServiceState::Stopped => bail!("helper service stopped during startup"),
            _ => {}
        }
        if started_at.elapsed() >= SERVICE_OPERATION_TIMEOUT {
            bail!("timed out waiting for helper service to run from {state:?}");
        }
        sleep(SERVICE_POLL_INTERVAL);
    }
}

fn has_error_code(error: &windows_service::Error, code: i32) -> bool {
    matches!(error, windows_service::Error::Winapi(error) if error.raw_os_error() == Some(code))
}

fn service_status(
    current_state: ServiceState,
    controls_accepted: ServiceControlAccept,
    checkpoint: u32,
    wait_hint: Duration,
    exit_code: u32,
) -> ServiceStatus {
    ServiceStatus {
        service_type: SERVICE_TYPE,
        current_state,
        controls_accepted,
        exit_code: ServiceExitCode::Win32(exit_code),
        checkpoint,
        wait_hint,
        process_id: None,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::service::image_access::Place;
    use crate::service::updater::SecurityDescriptor;
    use std::path::PathBuf;

    fn own_sid() -> String {
        process_sid(std::process::id()).unwrap()
    }

    fn only_trusted() -> String {
        format!(
            "D:P(A;OICI;FA;;;SY)(A;OICI;FA;;;BA)(A;OICI;FA;;;{})(A;OICI;0x1200a9;;;BU)",
            own_sid()
        )
    }

    fn scratch(name: &str) -> PathBuf {
        let path = std::env::temp_dir().join(format!("myntra-{name}-{}", std::process::id()));
        let _ = fs::remove_dir_all(&path);
        path
    }

    fn folder_with(sddl: &str, name: &str) -> PathBuf {
        let path = scratch(name);
        SecurityDescriptor::parse(sddl)
            .unwrap()
            .create_directory(&path)
            .unwrap();
        path
    }

    fn grant(sid: &str, mask: u32, inherit_only: bool) -> Grant {
        Grant {
            sid: sid.to_string(),
            mask,
            inherit_only,
        }
    }

    #[test]
    fn reads_the_allow_entries_of_an_access_list() {
        let path = folder_with(
            "D:P(A;OICI;FA;;;SY)(D;;FA;;;S-1-5-21-1-2-3-1001)(A;OICIIO;GA;;;CO)(A;;0x1200a9;;;BU)",
            "read-security",
        );

        let security = read_security(&path);

        fs::remove_dir(&path).unwrap();
        let grants = security.unwrap().grants.unwrap();
        assert!(
            grants.contains(&grant("S-1-5-18", 0x001f_01ff, false)),
            "{grants:?}"
        );
        assert!(
            grants.contains(&grant("S-1-3-0", 0x1000_0000, true)),
            "{grants:?}"
        );
        assert!(
            grants.contains(&grant("S-1-5-32-545", 0x0012_00a9, false)),
            "{grants:?}"
        );
        assert!(
            grants
                .iter()
                .all(|grant| grant.sid != "S-1-5-21-1-2-3-1001"),
            "{grants:?}"
        );
    }

    #[test]
    fn refuses_a_folder_every_account_may_change() {
        let path = folder_with(
            "D:P(A;OICI;FA;;;SY)(A;OICI;FA;;;BA)(A;OICI;FA;;;WD)",
            "open-folder",
        );

        let security = read_security(&path);

        fs::remove_dir(&path).unwrap();
        let error =
            ensure_only_trusted_writers(Place::Folder, &security.unwrap(), &own_sid()).unwrap_err();
        assert!(error.to_string().contains("S-1-1-0"), "{error}");
    }

    #[test]
    fn accepts_a_folder_only_administrators_and_its_user_may_change() {
        let path = folder_with(&only_trusted(), "trusted-folder");

        let security = read_security(&path);

        fs::remove_dir(&path).unwrap();
        ensure_only_trusted_writers(Place::Folder, &security.unwrap(), &own_sid()).unwrap();
    }

    #[test]
    fn a_program_of_windows_itself_could_run_as_a_service() {
        let system_root = PathBuf::from(std::env::var_os("SystemRoot").unwrap());

        ensure_only_trusted_can_swap(&system_root.join("System32").join("cmd.exe"), &own_sid())
            .unwrap();
    }

    #[test]
    fn refuses_a_helper_reached_through_a_link() {
        let target = folder_with(&only_trusted(), "link-target");
        fs::write(target.join("MyntraHelperService.exe"), b"helper").unwrap();
        let link = scratch("link");
        std::os::windows::fs::symlink_dir(&target, &link).unwrap();

        let result =
            ensure_only_trusted_can_swap(&link.join("MyntraHelperService.exe"), &own_sid());

        fs::remove_dir(&link).unwrap();
        fs::remove_dir_all(&target).unwrap();
        let error = result.unwrap_err();
        assert!(error.to_string().contains("is a link"), "{error:#}");
    }
}
