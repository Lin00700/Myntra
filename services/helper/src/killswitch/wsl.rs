fn coverage(
    version: [u32; 3],
    installed: bool,
    pinned: bool,
    firewall: bool,
    containers_off: bool,
) -> &'static str {
    if !installed
        || (firewall && version >= [2, 0, 0])
        || (pinned && containers_off && version >= [2, 5, 1])
    {
        "covered"
    } else {
        "outdated"
    }
}

#[cfg(target_os = "windows")]
pub use platform::{protect, release, status};

#[cfg(target_os = "windows")]
mod platform {
    use super::coverage;
    use std::ffi::OsString;
    use std::io;
    use std::os::windows::{ffi::OsStringExt, process::CommandExt};
    use std::path::PathBuf;
    use std::process::{Command, Stdio};
    use std::time::{SystemTime, UNIX_EPOCH};
    use windows_sys::Win32::System::SystemInformation::GetSystemDirectoryW;
    use winreg::{enums::*, RegKey};

    const POLICY: &str = r"SOFTWARE\Policies\WSL";
    const BACKUP: &str = r"SOFTWARE\Myntra\ConcordWSLGuard";
    const LEGACY: &str = r"SOFTWARE\Myntra\WSLGuard";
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
        let exe = PathBuf::from(OsString::from_wide(&buffer[..count]))
            .join(r"WindowsPowerShell\v1.0\powershell.exe");
        let output = Command::new(exe)
            .args([
                "-NoProfile",
                "-NonInteractive",
                "-Command",
                &format!("$ErrorActionPreference = 'Stop'; {script}"),
            ])
            .creation_flags(0x08000000)
            .stdin(Stdio::null())
            .output()?;
        if !output.status.success() {
            return Err(io::Error::other("WSL Hyper-V firewall command failed"));
        }
        Ok(String::from_utf8_lossy(&output.stdout).trim().to_owned())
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
        powershell(&read_creator("ActiveStore")).is_ok_and(|value| value == BLOCKED)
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
        if backup.get_value::<String, _>("FirewallOriginal").is_err() {
            let read = read_creator("PersistentStore");
            let state = powershell(&format!(
                r"
                $null = CimCmdlets\Get-CimInstance -Namespace root/standardcimv2 -ClassName MSFT_NetFirewallHyperVProfile;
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
            NetSecurity\Set-NetFirewallHyperVVMSetting -PolicyStore PersistentStore -Name '{CREATOR}' -Enabled True -DefaultOutboundAction Block;
            {read}"
        ))?;
        if state != BLOCKED {
            return Err(io::Error::other(
                "WSL Hyper-V outbound block did not take effect",
            ));
        }
        Ok(())
    }

    fn delete_value(key: &RegKey, name: &str) -> io::Result<()> {
        match key.delete_value(name) {
            Err(error) if error.kind() == io::ErrorKind::NotFound => Ok(()),
            result => result,
        }
    }

    fn pin(policy: &RegKey, backup: &RegKey, name: &str, value: u32) -> io::Result<bool> {
        if policy
            .get_value::<u32, _>(name)
            .is_ok_and(|current| current == value)
        {
            return Ok(false);
        }
        let marker = format!("{name}Saved");
        if backup.get_value::<u32, _>(&marker).is_err() {
            match policy.get_raw_value(name) {
                Ok(original) => backup.set_raw_value(name, &original)?,
                Err(error) if error.kind() == io::ErrorKind::NotFound => {
                    delete_value(backup, name)?
                }
                Err(error) => return Err(error),
            }
            backup.set_value(&marker, &1u32)?;
        }
        policy.set_value(name, &value)?;
        Ok(true)
    }

    fn restore(policy: &RegKey, backup: &RegKey, name: &str, value: u32) -> io::Result<()> {
        let marker = format!("{name}Saved");
        if backup.get_value::<u32, _>(&marker)? == 1
            && policy
                .get_value::<u32, _>(name)
                .is_ok_and(|current| current == value)
        {
            match backup.get_raw_value(name) {
                Ok(original) => policy.set_raw_value(name, &original)?,
                Err(error) if error.kind() == io::ErrorKind::NotFound => {
                    delete_value(policy, name)?
                }
                Err(error) => return Err(error),
            };
        }
        delete_value(backup, &marker)?;
        delete_value(backup, name)
    }

    pub fn protect() -> io::Result<()> {
        if !version().1 {
            return Ok(());
        }
        if read_key(LEGACY).is_ok() {
            return Err(io::Error::other(
                "release the legacy Myntra WSL guard first",
            ));
        }
        let (backup, _) = machine().create_subkey_with_flags(BACKUP, RIGHTS)?;
        let (policy, _) = machine().create_subkey_with_flags(POLICY, RIGHTS)?;
        let mut changed = false;
        for (name, value) in POLICIES[..3].iter().copied() {
            changed |= pin(&policy, &backup, name, value)?;
        }
        let (name, value) = POLICIES[3];
        if block_firewall(&backup).is_err() {
            changed |= pin(&policy, &backup, name, value)?;
        } else if backup.get_value::<u32, _>(format!("{name}Saved")).is_ok() {
            restore(&policy, &backup, name, value)?;
        }
        if changed {
            let seconds = SystemTime::now()
                .duration_since(UNIX_EPOCH)
                .map_err(io::Error::other)?
                .as_secs();
            backup.set_value("PinnedAt", &seconds)?;
        }
        Ok(())
    }

    pub fn status() -> Status {
        let (version, installed) = version();
        let policy = read_key(POLICY).ok();
        let matches = |&(name, value): &(&str, u32)| {
            policy.as_ref().is_some_and(|key| {
                key.get_value::<u32, _>(name)
                    .is_ok_and(|current| current == value)
            })
        };
        let firewall = installed && firewall_holds();
        let state = coverage(
            version,
            installed,
            POLICIES[..3].iter().all(matches),
            firewall,
            matches(&POLICIES[3]),
        );
        Status {
            coverage: state,
            pinned_at: read_key(BACKUP)
                .and_then(|key| key.get_value("PinnedAt"))
                .ok(),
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
            }
            Err(error) if error.kind() == io::ErrorKind::NotFound => {}
            Err(error) => return Err(error),
        }
        match machine().open_subkey_with_flags(POLICY, RIGHTS) {
            Ok(policy) => {
                for (name, value) in POLICIES {
                    match backup.get_value::<u32, _>(format!("{name}Saved")) {
                        Ok(_) => restore(&policy, &backup, name, value)?,
                        Err(error) if error.kind() == io::ErrorKind::NotFound => {}
                        Err(error) => return Err(error),
                    }
                }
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
    use super::coverage;

    #[test]
    fn coverage_requires_supported_and_verified_policy() {
        assert_eq!(coverage([0; 3], false, false, false, false), "covered");
        assert_eq!(coverage([2, 0, 0], true, false, true, false), "covered");
        assert_eq!(coverage([2, 5, 1], true, true, false, true), "covered");
        assert_eq!(coverage([2, 5, 1], true, true, false, false), "outdated");
        assert_eq!(coverage([2, 5, 0], true, true, false, true), "outdated");
        assert_eq!(coverage([0; 3], true, false, true, false), "outdated");
    }
}
