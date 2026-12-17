use crate::edition::APP_EXECUTABLE;
use crate::service::hub::log_message;
use crate::service::owner::same_sid;
use crate::service::peer::{process_sid, sid_to_string, token_sid, Handle};
use crate::service::update::{
    ReleaseVersion, UpdateHost, UpdateStore, VerifiedInstaller, RELEASE_VERSION_KEY,
    RELEASE_VERSION_VALUE,
};

use std::ffi::c_void;
use std::fs::{self, File, Metadata, OpenOptions};
use std::io::{Error, ErrorKind, Result as IoResult};
use std::os::windows::fs::{MetadataExt, OpenOptionsExt};
use std::os::windows::process::CommandExt;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::ptr::{null, null_mut};
use std::time::{Duration, SystemTime};
use windows_sys::Win32::Foundation::{
    LocalFree, BOOL, ERROR_ACCESS_DENIED, ERROR_ALREADY_EXISTS, ERROR_SUCCESS, HANDLE, PSID,
};
use windows_sys::Win32::Security::Authorization::{
    ConvertStringSecurityDescriptorToSecurityDescriptorW, GetNamedSecurityInfoW,
    SetNamedSecurityInfoW, SDDL_REVISION_1, SE_FILE_OBJECT,
};
use windows_sys::Win32::Security::{
    DuplicateTokenEx, GetSecurityDescriptorDacl, RevertToSelf, SecurityImpersonation,
    TokenImpersonation, ACL, DACL_SECURITY_INFORMATION, OWNER_SECURITY_INFORMATION,
    PROTECTED_DACL_SECURITY_INFORMATION, PSECURITY_DESCRIPTOR, SECURITY_ATTRIBUTES,
    TOKEN_DUPLICATE, TOKEN_IMPERSONATE, TOKEN_QUERY,
};
use windows_sys::Win32::Storage::FileSystem::{
    CreateDirectoryW, FILE_ATTRIBUTE_REPARSE_POINT, FILE_SHARE_READ,
};
use windows_sys::Win32::System::Environment::{CreateEnvironmentBlock, DestroyEnvironmentBlock};
use windows_sys::Win32::System::Registry::{RegGetValueW, HKEY_LOCAL_MACHINE, RRF_RT_REG_SZ};
use windows_sys::Win32::System::RemoteDesktop::{ProcessIdToSessionId, WTSQueryUserToken};
use windows_sys::Win32::System::Threading::{
    CreateProcessAsUserW, OpenProcess, OpenProcessToken, SetThreadToken, WaitForSingleObject,
    CREATE_BREAKAWAY_FROM_JOB, CREATE_NEW_PROCESS_GROUP, CREATE_UNICODE_ENVIRONMENT,
    DETACHED_PROCESS, PROCESS_INFORMATION, PROCESS_QUERY_LIMITED_INFORMATION, PROCESS_SYNCHRONIZE,
    STARTUPINFOW,
};

/// Not inherited from `%ProgramData%`, where any user may create folders.
const STORE_SDDL: &str = "O:SYG:SYD:P(A;OICI;FA;;;SY)(A;OICI;FA;;;BA)";
const TRUSTED_OWNERS: [&str; 2] = ["S-1-5-18", "S-1-5-32-544"];
const INSTALLER_WAIT: Duration = Duration::from_secs(5 * 60);

fn wide(value: &str) -> Vec<u16> {
    value.encode_utf16().chain(std::iter::once(0)).collect()
}

fn wide_path(path: &Path) -> Vec<u16> {
    wide(&path.to_string_lossy())
}

fn read_release_version() -> Option<ReleaseVersion> {
    let key = wide(RELEASE_VERSION_KEY);
    let value = wide(RELEASE_VERSION_VALUE);
    let mut buffer = [0u16; 128];
    let mut size = std::mem::size_of_val(&buffer) as u32;
    // SAFETY: the buffers outlive the call, which writes at most `size` bytes.
    let status = unsafe {
        RegGetValueW(
            HKEY_LOCAL_MACHINE,
            key.as_ptr(),
            value.as_ptr(),
            RRF_RT_REG_SZ,
            null_mut(),
            buffer.as_mut_ptr() as *mut c_void,
            &mut size,
        )
    };
    if status != ERROR_SUCCESS {
        return None;
    }
    let length = buffer.iter().position(|unit| *unit == 0).unwrap_or(0);
    ReleaseVersion::parse(&String::from_utf16_lossy(&buffer[..length]))
}

fn store_root() -> IoResult<PathBuf> {
    let base = std::env::var_os("ProgramData")
        .map(PathBuf::from)
        .filter(|path| path.is_absolute())
        .ok_or_else(|| Error::other("ProgramData is not set"))?;
    Ok(base.join("Myntra").join("Update"))
}

pub(super) struct SecurityDescriptor(PSECURITY_DESCRIPTOR);

impl SecurityDescriptor {
    pub(super) fn parse(sddl: &str) -> IoResult<Self> {
        let sddl = wide(sddl);
        let mut descriptor: PSECURITY_DESCRIPTOR = null_mut();
        // SAFETY: the descriptor is freed by Drop.
        let parsed = unsafe {
            ConvertStringSecurityDescriptorToSecurityDescriptorW(
                sddl.as_ptr(),
                SDDL_REVISION_1,
                &mut descriptor,
                null_mut(),
            )
        };
        if parsed == 0 {
            return Err(Error::last_os_error());
        }
        Ok(Self(descriptor))
    }

    pub(super) fn create_directory(&self, path: &Path) -> IoResult<()> {
        let attributes = SECURITY_ATTRIBUTES {
            nLength: std::mem::size_of::<SECURITY_ATTRIBUTES>() as u32,
            lpSecurityDescriptor: self.0,
            bInheritHandle: 0,
        };
        let path = wide_path(path);
        // SAFETY: the path and attributes outlive the call.
        if unsafe { CreateDirectoryW(path.as_ptr(), &attributes) } == 0 {
            return Err(Error::last_os_error());
        }
        Ok(())
    }

    fn apply_dacl(&self, path: &Path) -> IoResult<()> {
        let mut present: BOOL = 0;
        let mut defaulted: BOOL = 0;
        let mut dacl: *mut ACL = null_mut();
        // SAFETY: the DACL points into the descriptor, which outlives both calls.
        unsafe {
            if GetSecurityDescriptorDacl(self.0, &mut present, &mut dacl, &mut defaulted) == 0 {
                return Err(Error::last_os_error());
            }
            let path = wide_path(path);
            let status = SetNamedSecurityInfoW(
                path.as_ptr(),
                SE_FILE_OBJECT,
                DACL_SECURITY_INFORMATION | PROTECTED_DACL_SECURITY_INFORMATION,
                null_mut(),
                null_mut(),
                dacl,
                null(),
            );
            if status != ERROR_SUCCESS {
                return Err(Error::from_raw_os_error(status as i32));
            }
        }
        Ok(())
    }
}

impl Drop for SecurityDescriptor {
    fn drop(&mut self) {
        unsafe {
            LocalFree(self.0 as _);
        }
    }
}

fn owner_of(path: &Path) -> IoResult<String> {
    let path = wide_path(path);
    let mut owner: PSID = null_mut();
    let mut descriptor: PSECURITY_DESCRIPTOR = null_mut();
    // SAFETY: the owner points into the descriptor, freed after it is read.
    unsafe {
        let status = GetNamedSecurityInfoW(
            path.as_ptr(),
            SE_FILE_OBJECT,
            OWNER_SECURITY_INFORMATION,
            &mut owner,
            null_mut(),
            null_mut(),
            null_mut(),
            &mut descriptor,
        );
        if status != ERROR_SUCCESS {
            return Err(Error::from_raw_os_error(status as i32));
        }
        let sid = sid_to_string(owner);
        LocalFree(descriptor as _);
        sid
    }
}

fn is_reparse_point(metadata: &Metadata) -> bool {
    metadata.file_attributes() & FILE_ATTRIBUTE_REPARSE_POINT != 0
}

/// A user can create `%ProgramData%\Myntra` before the Helper does, and would
/// own it; anything not owned by SYSTEM or administrators, or a link, goes.
fn ensure_protected_directory(path: &Path, descriptor: &SecurityDescriptor) -> IoResult<()> {
    for _ in 0..3 {
        match fs::symlink_metadata(path) {
            Ok(metadata) => {
                let reparse = is_reparse_point(&metadata);
                let trusted = metadata.is_dir()
                    && !reparse
                    && owner_of(path).is_ok_and(|owner| {
                        TRUSTED_OWNERS
                            .iter()
                            .any(|trusted| same_sid(&owner, trusted))
                    });
                if trusted {
                    return descriptor.apply_dacl(path);
                }
                log_message(format!(
                    "Helper removes {}, which another account could change",
                    path.display()
                ));
                if reparse && metadata.is_dir() {
                    fs::remove_dir(path)?;
                } else if metadata.is_dir() {
                    fs::remove_dir_all(path)?;
                } else {
                    fs::remove_file(path)?;
                }
            }
            Err(error) if error.kind() == ErrorKind::NotFound => {}
            Err(error) => return Err(error),
        }
        match descriptor.create_directory(path) {
            Ok(()) => return Ok(()),
            Err(error) if error.raw_os_error() == Some(ERROR_ALREADY_EXISTS as i32) => continue,
            Err(error) => return Err(error),
        }
    }
    Err(Error::other(format!("{} keeps changing", path.display())))
}

fn secure_store() -> IoResult<UpdateStore> {
    let root = store_root()?;
    let parent = root
        .parent()
        .ok_or_else(|| Error::other("the update store has no parent"))?;
    let descriptor = SecurityDescriptor::parse(STORE_SDDL)?;
    ensure_protected_directory(parent, &descriptor)?;
    ensure_protected_directory(&root, &descriptor)?;
    Ok(UpdateStore::new(root))
}

/// Opens files with the caller's own access, so a path it names cannot reach
/// anything only SYSTEM may read.
struct Impersonation;

impl Impersonation {
    fn of_process(pid: u32) -> IoResult<Self> {
        // SAFETY: Drop reverts the thread token before the thread serves anything else.
        unsafe {
            let process = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, 0, pid);
            if process == 0 {
                return Err(Error::last_os_error());
            }
            let process = Handle(process);
            let mut token: HANDLE = 0;
            if OpenProcessToken(process.0, TOKEN_DUPLICATE | TOKEN_QUERY, &mut token) == 0 {
                return Err(Error::last_os_error());
            }
            let token = Handle(token);
            let mut duplicate: HANDLE = 0;
            if DuplicateTokenEx(
                token.0,
                TOKEN_IMPERSONATE | TOKEN_QUERY,
                null(),
                SecurityImpersonation,
                TokenImpersonation,
                &mut duplicate,
            ) == 0
            {
                return Err(Error::last_os_error());
            }
            let duplicate = Handle(duplicate);
            if SetThreadToken(null(), duplicate.0) == 0 {
                return Err(Error::last_os_error());
            }
        }
        Ok(Self)
    }
}

impl Drop for Impersonation {
    fn drop(&mut self) {
        unsafe {
            RevertToSelf();
        }
    }
}

pub struct WindowsUpdateHost {
    owner_sid: String,
}

impl WindowsUpdateHost {
    pub fn new(owner_sid: String) -> Self {
        Self { owner_sid }
    }
}

impl UpdateHost for WindowsUpdateHost {
    fn installed_version(&self) -> Option<ReleaseVersion> {
        read_release_version()
    }

    fn store(&self) -> IoResult<UpdateStore> {
        secure_store()
    }

    fn existing_store(&self) -> Option<UpdateStore> {
        let root = store_root().ok()?;
        root.is_dir().then(|| UpdateStore::new(root))
    }

    fn requester_session(&self, pid: u32) -> IoResult<u32> {
        if !same_sid(&process_sid(pid)?, &self.owner_sid) {
            return Err(Error::new(
                ErrorKind::PermissionDenied,
                "the process runs as another account",
            ));
        }
        let mut session = 0;
        if unsafe { ProcessIdToSessionId(pid, &mut session) } == 0 {
            return Err(Error::last_os_error());
        }
        Ok(session)
    }

    fn open_as(&self, pid: u32, path: &Path) -> IoResult<File> {
        let _impersonation = Impersonation::of_process(pid)?;
        OpenOptions::new()
            .read(true)
            .share_mode(FILE_SHARE_READ)
            .open(path)
    }

    /// A job that refuses breakaway answers access denied.
    fn launch(&self, installer: &VerifiedInstaller, arguments: &[String]) -> IoResult<u32> {
        let spawn = |flags: u32| {
            let mut command = Command::new(&installer.path);
            if let Some(directory) = installer.path.parent() {
                command.current_dir(directory);
            }
            command
                .args(arguments)
                .stdin(Stdio::null())
                .stdout(Stdio::null())
                .stderr(Stdio::null())
                .creation_flags(flags)
                .spawn()
        };
        let detached = DETACHED_PROCESS | CREATE_NEW_PROCESS_GROUP;
        let child = match spawn(detached | CREATE_BREAKAWAY_FROM_JOB) {
            Err(error) if error.raw_os_error() == Some(ERROR_ACCESS_DENIED as i32) => {
                spawn(detached)
            }
            other => other,
        }?;
        Ok(child.id())
    }

    fn log(&self, message: String) {
        log_message(message);
    }
}

fn wait_for_exit(pid: u32, timeout: Duration) {
    // SAFETY: the handle is owned by a Handle; a pid that is gone opens nothing.
    unsafe {
        let process = OpenProcess(PROCESS_SYNCHRONIZE, 0, pid);
        if process == 0 {
            return;
        }
        let process = Handle(process);
        WaitForSingleObject(process.0, timeout.as_millis() as u32);
    }
}

struct EnvironmentBlock(*mut c_void);

impl Drop for EnvironmentBlock {
    fn drop(&mut self) {
        unsafe {
            DestroyEnvironmentBlock(self.0);
        }
    }
}

/// The app goes back into the desktop of the session that asked for the
/// update, as that session's user and only if that user owns the Helper.
fn launch_in_session(session_id: u32, owner_sid: &str, app: &Path) -> IoResult<()> {
    // SAFETY: the wide strings outlive CreateProcessAsUserW.
    unsafe {
        let mut token: HANDLE = 0;
        if WTSQueryUserToken(session_id, &mut token) == 0 {
            return Err(Error::last_os_error());
        }
        let token = Handle(token);
        if !same_sid(&token_sid(token.0)?, owner_sid) {
            return Err(Error::new(
                ErrorKind::PermissionDenied,
                "the session belongs to another account",
            ));
        }
        let mut environment: *mut c_void = null_mut();
        if CreateEnvironmentBlock(&mut environment, token.0, 0) == 0 {
            return Err(Error::last_os_error());
        }
        let environment = EnvironmentBlock(environment);
        let application = wide_path(app);
        let mut command_line = wide(&format!("\"{}\"", app.display()));
        let directory = app.parent().map(wide_path);
        let mut desktop = wide("winsta0\\default");
        let mut startup: STARTUPINFOW = std::mem::zeroed();
        startup.cb = std::mem::size_of::<STARTUPINFOW>() as u32;
        startup.lpDesktop = desktop.as_mut_ptr();
        let mut process: PROCESS_INFORMATION = std::mem::zeroed();
        if CreateProcessAsUserW(
            token.0,
            application.as_ptr(),
            command_line.as_mut_ptr(),
            null(),
            null(),
            0,
            CREATE_UNICODE_ENVIRONMENT | CREATE_NEW_PROCESS_GROUP,
            environment.0,
            directory
                .as_ref()
                .map_or(null(), |directory| directory.as_ptr()),
            &startup,
            &mut process,
        ) == 0
        {
            return Err(Error::last_os_error());
        }
        drop(Handle(process.hThread));
        drop(Handle(process.hProcess));
    }
    Ok(())
}

/// The SYSTEM installer cannot start the app in the user's desktop.
pub fn relaunch_after_update(owner_sid: &str) {
    let Ok(root) = store_root() else {
        return;
    };
    if !root.is_dir() {
        return;
    }
    let store = match secure_store() {
        Ok(store) => store,
        Err(error) => {
            log_message(format!("Helper cannot read the update store: {error}"));
            return;
        }
    };
    let Some(relaunch) = store.take_relaunch() else {
        return;
    };
    if !relaunch.is_fresh(SystemTime::now()) {
        log_message("Helper leaves a stale update relaunch alone".to_string());
        return;
    }
    wait_for_exit(relaunch.installer_pid, INSTALLER_WAIT);
    let app = match std::env::current_exe() {
        Ok(helper) => helper.with_file_name(APP_EXECUTABLE),
        Err(error) => {
            log_message(format!("Helper cannot find the app to reopen: {error}"));
            return;
        }
    };
    match launch_in_session(relaunch.session_id, owner_sid, &app) {
        Ok(()) => log_message("Helper reopened the app after the update".to_string()),
        Err(error) => log_message(format!(
            "Helper could not reopen the app after the update: {error}"
        )),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_store_descriptor_parses() {
        assert!(SecurityDescriptor::parse(STORE_SDDL).is_ok());
    }

    #[test]
    fn reads_the_owner_of_a_folder() {
        let owner = owner_of(&std::env::temp_dir()).unwrap();

        assert!(owner.starts_with("S-1-5-"), "{owner}");
    }

    #[test]
    fn opens_a_file_with_the_access_of_a_process() {
        let path = std::env::temp_dir().join(format!("myntra-open-as-{}", std::process::id()));
        fs::write(&path, b"release").unwrap();
        let host = WindowsUpdateHost::new(process_sid(std::process::id()).unwrap());

        let opened = host.open_as(std::process::id(), &path).is_ok();

        assert!(opened);
        assert!(host.requester_session(std::process::id()).is_ok());
        fs::remove_file(path).unwrap();
    }

    #[test]
    fn refuses_a_process_of_another_account() {
        let host = WindowsUpdateHost::new("S-1-5-21-1-2-3-1001".to_string());

        assert!(host.requester_session(std::process::id()).is_err());
    }
}
