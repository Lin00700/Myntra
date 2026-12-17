fn coverage(
    version: [u32; 3],
    installed: bool,
    firewall: bool,
    virtio_policy_covers_guests: bool,
) -> &'static str {
    if !installed
        || (firewall && version >= [2, 0, 0])
        || (version >= [2, 5, 1] && virtio_policy_covers_guests)
    {
        "covered"
    } else {
        "outdated"
    }
}

fn vm_started_under_policy(policy_at: Option<u64>, vm_started: u64) -> bool {
    policy_at.is_some_and(|time| vm_started > time)
}

fn should_restore(current: Option<u32>, pinned: u32, managed: bool) -> bool {
    managed && current == Some(pinned)
}

#[cfg(target_os = "windows")]
pub use platform::{protect, release, status};

#[cfg(target_os = "windows")]
mod platform {
    use super::{coverage, should_restore, vm_started_under_policy};
    use base64::{engine::general_purpose::STANDARD, Engine};
    use std::ffi::OsString;
    use std::io;
    use std::mem::{size_of, zeroed};
    use std::os::windows::{ffi::OsStringExt, io::AsRawHandle, process::CommandExt};
    use std::path::{Path, PathBuf};
    use std::process::{Command, Stdio};
    use std::time::{SystemTime, UNIX_EPOCH};
    use windows_sys::Win32::Foundation::{
        CloseHandle, ERROR_NO_MORE_FILES, FILETIME, HANDLE, INVALID_HANDLE_VALUE, WAIT_FAILED,
        WAIT_OBJECT_0, WAIT_TIMEOUT,
    };
    use windows_sys::Win32::System::Diagnostics::ToolHelp::{
        CreateToolhelp32Snapshot, Process32FirstW, Process32NextW, PROCESSENTRY32W,
        TH32CS_SNAPPROCESS,
    };
    use windows_sys::Win32::System::SystemInformation::GetSystemDirectoryW;
    use windows_sys::Win32::System::Threading::{
        GetProcessTimes, OpenProcess, WaitForSingleObject, PROCESS_QUERY_LIMITED_INFORMATION,
    };
    use winreg::{enums::*, RegKey};

    const POLICY: &str = r"SOFTWARE\Policies\WSL";
    const BACKUP: &str = r"SOFTWARE\Myntra\WSLGuard";
    const MSI: &str = r"SOFTWARE\Microsoft\Windows\CurrentVersion\Lxss\MSI";
    const MPS: &str = r"SYSTEM\CurrentControlSet\Services\MpsSvc\Parameters";
    const POLICIES: [(&str, u32); 4] = [
        ("AllowNetworkingModeUserSetting", 0),
        ("DefaultNetworkingMode", 4),
        ("AllowFirewallUserSetting", 0),
        ("AllowWSLContainer", 0),
    ];
    const CREATOR: &str = "{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}";
    const BLOCKED: &str = "True,Block";
    const FIREWALL_CAPABILITY: &str = "$null = CimCmdlets\\Get-CimInstance -Namespace root/standardcimv2 -ClassName MSFT_NetFirewallHyperVProfile;";
    const POLICIES_SAVED: &str = "PoliciesSaved";
    const CONTAINERS_OFF: &str = "ContainersOff";
    const FIREWALL_BLOCKED: &str = "FirewallBlocked";
    const CONCORD_APPLIED: &str = "ConcordApplied";
    const CONCORD_POLICIES_AT: &str = "ConcordPoliciesAt";
    const RIGHTS: u32 = KEY_READ | KEY_WRITE | KEY_WOW64_64KEY;

    pub struct Status {
        pub coverage: &'static str,
        pub pinned_at: Option<u64>,
        pub message: String,
    }

    fn machine() -> RegKey {
        RegKey::predef(HKEY_LOCAL_MACHINE)
    }

    fn read_key(path: &str) -> io::Result<RegKey> {
        machine().open_subkey_with_flags(path, KEY_READ | KEY_WOW64_64KEY)
    }

    fn version() -> ([u32; 3], bool) {
        if let Ok(msi) = read_key(MSI) {
            let text: String = msi.get_value("Version").unwrap_or_default();
            let mut version = [0; 3];
            for (slot, part) in version.iter_mut().zip(text.trim().split('.')) {
                *slot = part.parse().unwrap_or(0);
            }
            return (version, true);
        }
        (
            [0; 3],
            ["WSLService", "LxssManager"].iter().any(|service| {
                read_key(&format!(r"SYSTEM\CurrentControlSet\Services\{service}")).is_ok()
            }),
        )
    }

    fn powershell(script: &str) -> io::Result<String> {
        let mut buffer = [0u16; 32768];
        let count =
            unsafe { GetSystemDirectoryW(buffer.as_mut_ptr(), buffer.len() as u32) } as usize;
        if count == 0 || count >= buffer.len() {
            return Err(io::Error::other(
                "unable to resolve Windows system directory",
            ));
        }
        let system = PathBuf::from(OsString::from_wide(&buffer[..count]));
        let mut child = powershell_command(&system, script)?.spawn()?;
        // SAFETY: the child owns this process handle until it is reaped below.
        match unsafe { WaitForSingleObject(child.as_raw_handle() as isize, 60_000) } {
            WAIT_OBJECT_0 => {}
            result => {
                let error = match result {
                    WAIT_TIMEOUT => io::Error::new(
                        io::ErrorKind::TimedOut,
                        "WSL Hyper-V firewall command timed out",
                    ),
                    WAIT_FAILED => io::Error::last_os_error(),
                    _ => io::Error::other("unable to wait for WSL Hyper-V firewall command"),
                };
                let _ = child.kill();
                let _ = child.wait();
                return Err(error);
            }
        }
        let output = child.wait_with_output()?;
        if !output.status.success() {
            return Err(io::Error::other("WSL Hyper-V firewall command failed"));
        }
        Ok(String::from_utf8_lossy(&output.stdout).trim().to_owned())
    }

    fn powershell_command(system: &Path, script: &str) -> io::Result<Command> {
        let root = system
            .parent()
            .ok_or_else(|| io::Error::other("unable to resolve Windows root"))?;
        let powershell = system.join(r"WindowsPowerShell\v1.0");
        let modules = powershell.join("Modules");
        let script = format!(
            "$env:PSModulePath = '{}'; $ProgressPreference = 'SilentlyContinue'; $ErrorActionPreference = 'Stop'; {script}",
            modules.display()
        );
        let encoded = STANDARD.encode(
            script
                .encode_utf16()
                .flat_map(u16::to_le_bytes)
                .collect::<Vec<_>>(),
        );
        let mut command = Command::new(powershell.join("powershell.exe"));
        command
            .env_clear()
            .env("SystemRoot", root)
            .env("windir", root)
            .env("PSModulePath", &modules)
            .current_dir(system)
            .args(["-NoProfile", "-NonInteractive", "-EncodedCommand", &encoded])
            .creation_flags(0x08000000)
            .stdin(Stdio::null())
            .stdout(Stdio::piped())
            .stderr(Stdio::null());
        Ok(command)
    }

    fn read_creator(store: &str) -> String {
        format!(
            r#"$s = NetSecurity\Get-NetFirewallHyperVVMSetting -PolicyStore {store} -Name '{CREATOR}'; "$($s.Enabled),$($s.DefaultOutboundAction)""#
        )
    }

    fn firewall_holds() -> bool {
        if read_key(MPS)
            .and_then(|key| key.get_value::<u32, _>("HyperVFirewallDisable"))
            .is_ok_and(|value| value == 1)
        {
            return false;
        }
        let read = read_creator("ActiveStore");
        powershell(&format!("{FIREWALL_CAPABILITY} {read}")).is_ok_and(|value| value == BLOCKED)
    }

    struct Handle(HANDLE);

    impl Drop for Handle {
        fn drop(&mut self) {
            unsafe { CloseHandle(self.0) };
        }
    }

    fn vm_started_at(pid: u32) -> Option<u64> {
        // SAFETY: the process handle is checked and each timestamp has its own storage.
        unsafe {
            let process = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, 0, pid);
            if process == 0 {
                return None;
            }
            let process = Handle(process);
            let mut timestamps: [FILETIME; 4] = zeroed();
            let [created, exited, kernel, user] = &mut timestamps;
            if GetProcessTimes(process.0, created, exited, kernel, user) == 0 {
                return None;
            }
            let ticks =
                (u64::from(created.dwHighDateTime) << 32) | u64::from(created.dwLowDateTime);
            ticks
                .checked_sub(116_444_736_000_000_000)
                .map(|time| time / 10_000_000)
        }
    }

    fn no_unverified_vm(policy_at: Option<u64>) -> bool {
        // SAFETY: the snapshot handle is checked and the entry is initialized as required.
        unsafe {
            let snapshot = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
            if snapshot == INVALID_HANDLE_VALUE {
                return false;
            }
            let snapshot = Handle(snapshot);
            let mut entry: PROCESSENTRY32W = zeroed();
            entry.dwSize = size_of::<PROCESSENTRY32W>() as u32;
            if Process32FirstW(snapshot.0, &mut entry) == 0 {
                return false;
            }
            loop {
                let len = entry
                    .szExeFile
                    .iter()
                    .position(|&unit| unit == 0)
                    .unwrap_or(entry.szExeFile.len());
                let image = String::from_utf16_lossy(&entry.szExeFile[..len]).to_ascii_lowercase();
                let image = image.strip_suffix(".exe").unwrap_or(&image);
                if matches!(image, "vmmemwsl" | "vmmem")
                    && !vm_started_at(entry.th32ProcessID)
                        .is_some_and(|start| vm_started_under_policy(policy_at, start))
                {
                    return false;
                }
                if Process32NextW(snapshot.0, &mut entry) == 0 {
                    return io::Error::last_os_error().raw_os_error()
                        == Some(ERROR_NO_MORE_FILES as i32);
                }
            }
        }
    }

    fn firewall_values(state: &str) -> io::Result<(&str, &str)> {
        match state.split_once(',') {
            Some((
                enabled @ ("True" | "False" | "NotConfigured"),
                outbound @ ("Block" | "Allow" | "NotConfigured"),
            )) => Ok((enabled, outbound)),
            _ => Err(io::Error::other(
                "unrecognized WSL Hyper-V firewall settings",
            )),
        }
    }

    fn block_firewall(backup: &RegKey) -> io::Result<()> {
        if read_key(MPS)
            .and_then(|key| key.get_value::<u32, _>("HyperVFirewallDisable"))
            .is_ok_and(|value| value == 1)
        {
            return Err(io::Error::other("Hyper-V firewall disabled"));
        }
        if has_value(backup, FIREWALL_BLOCKED)? && firewall_holds() {
            return Ok(());
        }
        delete_value(backup, FIREWALL_BLOCKED)?;
        if !has_value(backup, "FirewallOriginal")? {
            let read = read_creator("PersistentStore");
            let state = powershell(&format!(
                r"
                {FIREWALL_CAPABILITY}
                try {{ $null = NetSecurity\Get-NetFirewallHyperVVMCreator -VMCreatorId '{CREATOR}' }}
                catch {{ $null = CimCmdlets\Invoke-CimMethod -Namespace root/standardcimv2 -ClassName MSFT_NetFirewallHyperVVMCreator -MethodName RegisterHyperVVMCreator -Arguments @{{ VMCreatorId = '{CREATOR}'; FriendlyName = 'WSL' }} }};
                {read}"
            ))?;
            firewall_values(&state)?;
            backup.set_value("FirewallOriginal", &state)?;
        }
        let read = read_creator("ActiveStore");
        let state = powershell(&format!(
            r"
            {FIREWALL_CAPABILITY}
            NetSecurity\Set-NetFirewallHyperVVMSetting -PolicyStore PersistentStore -Name '{CREATOR}' -Enabled True -DefaultOutboundAction Block;
            {read}"
        ))?;
        if state != BLOCKED {
            return Err(io::Error::other(
                "WSL Hyper-V outbound block did not take effect",
            ));
        }
        backup.set_value(FIREWALL_BLOCKED, &1u32)
    }

    fn delete_value(key: &RegKey, name: &str) -> io::Result<()> {
        match key.delete_value(name) {
            Err(error) if error.kind() == io::ErrorKind::NotFound => Ok(()),
            result => result,
        }
    }

    fn has_value(key: &RegKey, name: &str) -> io::Result<bool> {
        match key.get_raw_value(name) {
            Ok(_) => Ok(true),
            Err(error) if error.kind() == io::ErrorKind::NotFound => Ok(false),
            Err(error) => Err(error),
        }
    }

    fn save_policies(backup: &RegKey, policy: &RegKey) -> io::Result<()> {
        if has_value(backup, POLICIES_SAVED)? {
            return Ok(());
        }
        for (name, _) in POLICIES {
            if let Ok(value) = policy.get_value::<u32, _>(name) {
                backup.set_value(name, &value)?;
            }
        }
        backup.set_value(POLICIES_SAVED, &1u32)
    }

    fn pin(policy: &RegKey, name: &str, value: u32) -> io::Result<bool> {
        if policy
            .get_value::<u32, _>(name)
            .is_ok_and(|current| current == value)
        {
            return Ok(false);
        }
        policy.set_value(name, &value)?;
        Ok(true)
    }

    fn restore(
        policy: &RegKey,
        backup: &RegKey,
        name: &str,
        value: u32,
        managed: bool,
    ) -> io::Result<()> {
        if should_restore(policy.get_value::<u32, _>(name).ok(), value, managed) {
            match backup.get_value::<u32, _>(name) {
                Ok(original) => policy.set_value(name, &original)?,
                Err(error) if error.kind() == io::ErrorKind::NotFound => {
                    delete_value(policy, name)?
                }
                Err(error) => return Err(error),
            };
        }
        Ok(())
    }

    fn virtio_policy_active(policy: &RegKey) -> bool {
        POLICIES.iter().all(|(name, value)| {
            policy
                .get_value::<u32, _>(name)
                .is_ok_and(|current| current == *value)
        })
    }

    fn unix_now() -> io::Result<u64> {
        Ok(SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .map_err(io::Error::other)?
            .as_secs())
    }

    pub fn protect() -> io::Result<()> {
        if !version().1 {
            return Ok(());
        }
        let (backup, _) = machine().create_subkey_with_flags(BACKUP, RIGHTS)?;
        let (policy, _) = machine().create_subkey_with_flags(POLICY, RIGHTS)?;
        save_policies(&backup, &policy)?;
        backup.set_value(CONCORD_APPLIED, &1u32)?;
        if !virtio_policy_active(&policy) {
            delete_value(&backup, CONCORD_POLICIES_AT)?;
        }
        let mut changed = false;
        for (name, value) in POLICIES[..3].iter().copied() {
            changed |= pin(&policy, name, value)?;
        }
        if changed {
            backup.set_value("PinnedAt", &unix_now()?)?;
        }
        let (name, value) = POLICIES[3];
        if block_firewall(&backup).is_err() {
            if !should_restore(policy.get_value::<u32, _>(name).ok(), value, true) {
                backup.set_value(CONTAINERS_OFF, &1u32)?;
                pin(&policy, name, value)?;
            }
        } else if has_value(&backup, CONTAINERS_OFF)? {
            delete_value(&backup, CONCORD_POLICIES_AT)?;
            restore(&policy, &backup, name, value, true)?;
            delete_value(&backup, CONTAINERS_OFF)?;
        }
        if virtio_policy_active(&policy) && !has_value(&backup, CONCORD_POLICIES_AT)? {
            backup.set_value(CONCORD_POLICIES_AT, &unix_now()?)?;
        }
        Ok(())
    }

    pub fn status() -> Status {
        let (version, installed) = version();
        let firewall = installed && firewall_holds();
        let backup = read_key(BACKUP).ok();
        let virtio = installed
            && !firewall
            && version >= [2, 5, 1]
            && read_key(POLICY).is_ok_and(|policy| virtio_policy_active(&policy))
            && no_unverified_vm(
                backup
                    .as_ref()
                    .and_then(|key| key.get_value(CONCORD_POLICIES_AT).ok()),
            );
        let state = coverage(version, installed, firewall, virtio);
        Status {
            coverage: state,
            pinned_at: backup.and_then(|key| key.get_value("PinnedAt").ok()),
            message: if state == "outdated" {
                "WSL traffic is not confirmed blocked".into()
            } else {
                String::new()
            },
        }
    }

    pub fn release() -> io::Result<()> {
        let backup = match machine().open_subkey_with_flags(BACKUP, RIGHTS) {
            Ok(key) => key,
            Err(error) if error.kind() == io::ErrorKind::NotFound => return Ok(()),
            Err(error) => return Err(error),
        };
        if !has_value(&backup, CONCORD_APPLIED)? {
            return Ok(());
        }
        match backup.get_value::<String, _>("FirewallOriginal") {
            Ok(original) => {
                let (enabled, outbound) = firewall_values(&original)?;
                let current = powershell(&read_creator("PersistentStore"))?;
                let (current_enabled, current_outbound) = firewall_values(&current)?;
                let mut undo = String::new();
                if current_enabled == "True" && enabled != "True" {
                    undo.push_str(&format!(" -Enabled {enabled}"));
                }
                if current_outbound == "Block" && outbound != "Block" {
                    undo.push_str(&format!(" -DefaultOutboundAction {outbound}"));
                }
                if !undo.is_empty() {
                    powershell(&format!(
                        r"NetSecurity\Set-NetFirewallHyperVVMSetting -PolicyStore PersistentStore -Name '{CREATOR}'{undo}"
                    ))?;
                }
                delete_value(&backup, "FirewallOriginal")?;
                delete_value(&backup, FIREWALL_BLOCKED)?;
            }
            Err(error) if error.kind() == io::ErrorKind::NotFound => {}
            Err(error) => return Err(error),
        }
        match machine().open_subkey_with_flags(POLICY, RIGHTS) {
            Ok(policy) => {
                let saved = has_value(&backup, POLICIES_SAVED)?;
                for (name, value) in POLICIES[..3].iter().copied() {
                    restore(&policy, &backup, name, value, saved)?;
                }
                let (name, value) = POLICIES[3];
                restore(
                    &policy,
                    &backup,
                    name,
                    value,
                    saved && has_value(&backup, CONTAINERS_OFF)?,
                )?;
            }
            Err(error) if error.kind() == io::ErrorKind::NotFound => {}
            Err(error) => return Err(error),
        }
        drop(backup);
        machine().delete_subkey_with_flags(BACKUP, KEY_WOW64_64KEY)
    }
}

#[cfg(test)]
mod tests {
    use super::{coverage, should_restore, vm_started_under_policy};

    #[test]
    fn coverage_requires_supported_and_verified_policy() {
        assert_eq!(coverage([0; 3], false, false, false), "covered");
        assert_eq!(coverage([2, 0, 0], true, true, false), "covered");
        assert_eq!(coverage([2, 5, 1], true, false, false), "outdated");
        assert_eq!(coverage([2, 5, 1], true, false, true), "covered");
        assert_eq!(coverage([2, 5, 0], true, false, false), "outdated");
        assert_eq!(coverage([2, 5, 0], true, false, true), "outdated");
        assert_eq!(coverage([0; 3], true, true, false), "outdated");
    }

    #[test]
    fn an_active_vm_must_have_started_after_policy_was_verified() {
        assert!(!vm_started_under_policy(None, 101));
        assert!(!vm_started_under_policy(Some(100), 99));
        assert!(!vm_started_under_policy(Some(100), 100));
        assert!(vm_started_under_policy(Some(100), 101));
    }

    #[test]
    fn only_undo_managed_policies_still_at_the_guard_value() {
        assert!(should_restore(Some(4), 4, true));
        assert!(!should_restore(Some(4), 4, false));
        assert!(!should_restore(Some(0), 4, true));
        assert!(!should_restore(None, 4, true));
    }
}
