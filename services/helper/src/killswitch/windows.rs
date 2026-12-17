use super::{
    guard_state, lan_within, parse_lan_prefixes, plan, wsl, Condition, Family, GuardState,
    GuardStatus, Mode, Rule, Settings,
};
use ipnet::IpNet;
use std::ffi::c_void;
use std::io;
use std::mem::zeroed;
use std::os::windows::ffi::OsStrExt;
use std::path::Path;
use std::ptr::{null, null_mut};
use windows_sys::core::GUID;
use windows_sys::Win32::Foundation::{
    LocalFree, FWP_E_ALREADY_EXISTS, FWP_E_PROVIDER_NOT_FOUND, FWP_E_SUBLAYER_NOT_FOUND, HANDLE,
};
use windows_sys::Win32::NetworkManagement::IpHelper::{
    ConvertInterfaceAliasToLuid, GetIfEntry2, MIB_IF_ROW2,
};
use windows_sys::Win32::NetworkManagement::WindowsFilteringPlatform::*;
use windows_sys::Win32::Security::Authorization::ConvertStringSecurityDescriptorToSecurityDescriptorW;
use winreg::{enums::*, RegKey};

const PROVIDER: GUID = GUID::from_u128(0x6d796e74_7261_0001_6b69_6c6c73776974);
const SUBLAYER: GUID = GUID::from_u128(0x6d796e74_7261_0002_6b69_6c6c73776974);
const PREFIX: &[u8] = b"Myntra Concord Guard v1:";
const PROP_VIRTUAL: u32 = 53;
const STANDARD_SERVICE: &str = r"SYSTEM\CurrentControlSet\Services\MyntraHelperService";
const STRICT_KEY: &str = r"SOFTWARE\Myntra\Strict";
const ALLOWANCE_VALUE: &str = "AllowDirectAt";

fn check(code: u32) -> io::Result<()> {
    if code == 0 {
        Ok(())
    } else {
        Err(io::Error::from_raw_os_error(code as i32))
    }
}

fn check_or(code: u32, expected: i32) -> io::Result<()> {
    if code as i32 == expected {
        Ok(())
    } else {
        check(code)
    }
}

fn wide(text: &str) -> Vec<u16> {
    text.encode_utf16().chain(Some(0)).collect()
}

fn same_guid(a: GUID, b: GUID) -> bool {
    a.data1 == b.data1 && a.data2 == b.data2 && a.data3 == b.data3 && a.data4 == b.data4
}

fn tun_luid(alias: &str) -> io::Result<u64> {
    if alias.is_empty() || alias.contains('\0') {
        return Err(io::Error::new(
            io::ErrorKind::InvalidInput,
            "invalid TUN interface alias",
        ));
    }
    // SAFETY: the alias is NUL terminated and the row owns all output storage.
    unsafe {
        let mut row: MIB_IF_ROW2 = zeroed();
        if ConvertInterfaceAliasToLuid(wide(alias).as_ptr(), &mut row.InterfaceLuid) != 0 {
            return Err(io::Error::new(
                io::ErrorKind::InvalidInput,
                "no adapter has the TUN interface alias",
            ));
        }
        check(GetIfEntry2(&mut row))?;
        if row.Type != PROP_VIRTUAL || row.OperStatus != 1 {
            return Err(io::Error::new(
                io::ErrorKind::InvalidInput,
                "interface is not an active virtual adapter",
            ));
        }
        Ok(row.InterfaceLuid.Value)
    }
}

struct Engine(HANDLE);
struct Enumeration(HANDLE, HANDLE);
struct WfpMemory(*mut c_void);
struct LocalMemory(*mut c_void);

impl Drop for Engine {
    fn drop(&mut self) {
        unsafe { FwpmEngineClose0(self.0) };
    }
}

impl Drop for Enumeration {
    fn drop(&mut self) {
        unsafe { FwpmFilterDestroyEnumHandle0(self.0, self.1) };
    }
}

impl Drop for WfpMemory {
    fn drop(&mut self) {
        unsafe { FwpmFreeMemory0(&mut self.0) };
    }
}

impl Drop for LocalMemory {
    fn drop(&mut self) {
        unsafe { LocalFree(self.0) };
    }
}

#[derive(Default)]
struct Installed {
    ids: Vec<u64>,
    settings: Option<Settings>,
    active: Option<u64>,
    paused: bool,
    foreign: bool,
}

impl Installed {
    fn settings(&self, strict_lan: Option<&[IpNet]>) -> Settings {
        let mut settings = self.settings.clone().unwrap_or_else(|| Settings {
            lan: strict_lan.unwrap_or_default().to_vec(),
        });
        if let Some(allowed) = strict_lan {
            settings.lan.retain(|prefix| lan_within(prefix, allowed));
        }
        settings
    }
}

#[derive(serde::Deserialize, serde::Serialize)]
enum Marker {
    Rule,
    Block(Settings),
    Tun(u64),
    Pause,
}

/// The standard edition marks its filters by name (`killswitch_windows.go`).
fn standard_marker(filter: &FWPM_FILTER0) -> Marker {
    let named = |text: &str| {
        let name = filter.displayData.name;
        // SAFETY: the name is NUL terminated, and the first mismatch ends the read.
        !name.is_null()
            && (wide(text).iter().enumerate()).all(|(at, unit)| unsafe { *name.add(at) } == *unit)
    };
    if named("Myntra: open") {
        return Marker::Pause;
    }
    if !named("Myntra: tun") || filter.numFilterConditions == 0 {
        return Marker::Rule;
    }
    // SAFETY: the engine allocated the conditions, and the type says which field is set.
    unsafe {
        let value = &(*filter.filterCondition).conditionValue;
        if value.r#type != FWP_UINT64 || value.Anonymous.uint64.is_null() {
            return Marker::Rule;
        }
        Marker::Tun(*value.Anonymous.uint64)
    }
}

fn standard_installed() -> bool {
    RegKey::predef(HKEY_LOCAL_MACHINE)
        .open_subkey(STANDARD_SERVICE)
        .is_ok()
}

impl Engine {
    fn open() -> io::Result<Self> {
        let mut handle = 0;
        // SAFETY: null session parameters select a local, non-dynamic session.
        check(unsafe { FwpmEngineOpen0(null(), u32::MAX, null(), null(), &mut handle) })?;
        Ok(Self(handle))
    }

    fn transaction<T>(&self, change: impl FnOnce() -> io::Result<T>) -> io::Result<T> {
        check(unsafe { FwpmTransactionBegin0(self.0, 0) })?;
        let result = change().and_then(|value| {
            check(unsafe { FwpmTransactionCommit0(self.0) })?;
            Ok(value)
        });
        if result.is_err() {
            unsafe { FwpmTransactionAbort0(self.0) };
        }
        result
    }

    fn read(&self) -> io::Result<Installed> {
        let mut handle = 0;
        check(unsafe { FwpmFilterCreateEnumHandle0(self.0, null(), &mut handle) })?;
        let enumeration = Enumeration(self.0, handle);
        let mut state = Installed::default();
        let (mut blocks, mut tun, mut pauses) = (0, 0, 0);
        loop {
            let mut entries = null_mut();
            let mut count = 0;
            check(unsafe {
                FwpmFilterEnum0(self.0, enumeration.1, 256, &mut entries, &mut count)
            })?;
            let _entries = WfpMemory(entries.cast());
            if count == 0 {
                break;
            }
            // SAFETY: the engine allocated count filter pointers; the allocation stays live.
            for &entry in unsafe { std::slice::from_raw_parts(entries, count as usize) } {
                let filter = unsafe { &*entry };
                if !same_guid(filter.subLayerKey, SUBLAYER) {
                    continue;
                }
                state.ids.push(filter.filterId);
                let blob = &filter.providerData;
                let data = if blob.size == 0 {
                    &[]
                } else {
                    unsafe { std::slice::from_raw_parts(blob.data, blob.size as usize) }
                };
                let marker = match data.strip_prefix(PREFIX) {
                    Some(marker) => serde_json::from_slice(marker)?,
                    None => {
                        state.foreign = true;
                        standard_marker(filter)
                    }
                };
                match marker {
                    Marker::Rule => {}
                    Marker::Block(settings) => {
                        state.settings = Some(settings);
                        blocks += 1;
                    }
                    Marker::Tun(luid) => {
                        state.active = Some(luid);
                        tun += 1;
                    }
                    Marker::Pause => pauses += 1,
                }
            }
        }
        if blocks != 2 {
            state.settings = None;
        }
        if tun != 2 {
            state.active = None;
        }
        state.paused = pauses != 0;
        Ok(state)
    }

    fn ensure_provider(&self) -> io::Result<()> {
        let mut provider_id = PROVIDER;
        let mut name = wide("Myntra Concord kill switch");
        let display = FWPM_DISPLAY_DATA0 {
            name: name.as_mut_ptr(),
            description: null_mut(),
        };
        let provider = FWPM_PROVIDER0 {
            providerKey: provider_id,
            displayData: display,
            flags: FWPM_PROVIDER_FLAG_PERSISTENT,
            providerData: FWP_BYTE_BLOB {
                size: 0,
                data: null_mut(),
            },
            serviceName: null_mut(),
        };
        check_or(
            unsafe { FwpmProviderAdd0(self.0, &provider, null_mut()) },
            FWP_E_ALREADY_EXISTS,
        )?;
        let sublayer = FWPM_SUBLAYER0 {
            subLayerKey: SUBLAYER,
            displayData: display,
            flags: FWPM_SUBLAYER_FLAG_PERSISTENT,
            providerKey: &mut provider_id,
            providerData: FWP_BYTE_BLOB {
                size: 0,
                data: null_mut(),
            },
            weight: u16::MAX,
        };
        check_or(
            unsafe { FwpmSubLayerAdd0(self.0, &sublayer, null_mut()) },
            FWP_E_ALREADY_EXISTS,
        )
    }

    fn install(
        &self,
        prior: Installed,
        settings: &Settings,
        mode: Mode,
        core: Option<&Path>,
    ) -> io::Result<()> {
        self.ensure_provider()?;
        let mut core_blob: *mut FWP_BYTE_BLOB = null_mut();
        let mut descriptor = null_mut();
        let mut length = 0;
        if let Some(core) = core {
            let executable: Vec<u16> = core.as_os_str().encode_wide().chain(Some(0)).collect();
            check(unsafe { FwpmGetAppIdFromFileName0(executable.as_ptr(), &mut core_blob) })?;
        }
        let _app = WfpMemory(core_blob.cast());
        if core.is_some()
            && unsafe {
                ConvertStringSecurityDescriptorToSecurityDescriptorW(
                    wide("O:SYD:(A;;CCRC;;;SY)").as_ptr(),
                    1,
                    &mut descriptor,
                    &mut length,
                )
            } == 0
        {
            return Err(io::Error::last_os_error());
        }
        let _descriptor = LocalMemory(descriptor);
        let mut user_blob = FWP_BYTE_BLOB {
            size: length,
            data: descriptor.cast(),
        };
        for rule in plan(mode, &settings.lan) {
            let marker = match rule.condition {
                Condition::Tun(luid) => Marker::Tun(luid),
                Condition::Any if !rule.permit => Marker::Block(settings.clone()),
                Condition::Any => Marker::Pause,
                _ => Marker::Rule,
            };
            let mut metadata = PREFIX.to_vec();
            serde_json::to_writer(&mut metadata, &marker)?;
            for layer in match rule.family {
                Family::V4 => &[FWPM_LAYER_ALE_AUTH_CONNECT_V4][..],
                Family::V6 => &[FWPM_LAYER_ALE_AUTH_CONNECT_V6][..],
                Family::Both => &[
                    FWPM_LAYER_ALE_AUTH_CONNECT_V4,
                    FWPM_LAYER_ALE_AUTH_CONNECT_V6,
                ][..],
            } {
                self.add_rule(&rule, *layer, core_blob, &mut user_blob, &mut metadata)?;
            }
        }
        self.remove_filters(prior.ids)
    }

    fn remove_filters(&self, ids: Vec<u64>) -> io::Result<()> {
        for id in ids {
            check(unsafe { FwpmFilterDeleteById0(self.0, id) })?;
        }
        Ok(())
    }

    fn add_rule(
        &self,
        rule: &Rule,
        layer: GUID,
        app: *mut FWP_BYTE_BLOB,
        user: &mut FWP_BYTE_BLOB,
        metadata: &mut [u8],
    ) -> io::Result<()> {
        let mut luid;
        let mut v4 = FWP_V4_ADDR_AND_MASK { addr: 0, mask: 0 };
        let mut v6 = FWP_V6_ADDR_AND_MASK {
            addr: [0; 16],
            prefixLength: 0,
        };
        let mut conditions = Vec::new();
        match rule.condition {
            Condition::Core => {
                conditions.push(condition(
                    FWPM_CONDITION_ALE_APP_ID,
                    FWP_BYTE_BLOB_TYPE,
                    FWP_CONDITION_VALUE0_0 { byteBlob: app },
                ));
                conditions.push(condition(
                    FWPM_CONDITION_ALE_USER_ID,
                    FWP_SECURITY_DESCRIPTOR_TYPE,
                    FWP_CONDITION_VALUE0_0 { sd: user },
                ));
            }
            Condition::Tun(value) => {
                luid = value;
                conditions.push(condition(
                    FWPM_CONDITION_IP_LOCAL_INTERFACE,
                    FWP_UINT64,
                    FWP_CONDITION_VALUE0_0 { uint64: &mut luid },
                ));
            }
            Condition::Loopback => {
                let mut flags = condition(
                    FWPM_CONDITION_FLAGS,
                    FWP_UINT32,
                    FWP_CONDITION_VALUE0_0 {
                        uint32: FWP_CONDITION_FLAG_IS_LOOPBACK,
                    },
                );
                flags.matchType = FWP_MATCH_FLAGS_ALL_SET;
                conditions.push(flags);
            }
            Condition::RemotePort(port) => {
                conditions.push(port_condition(FWPM_CONDITION_IP_REMOTE_PORT, port))
            }
            Condition::Dhcp(net) | Condition::Lan(net) => {
                if matches!(rule.condition, Condition::Dhcp(_)) {
                    let (local, remote) = if matches!(net, IpNet::V4(_)) {
                        (68, 67)
                    } else {
                        (546, 547)
                    };
                    conditions.push(protocol(17));
                    conditions.push(port_condition(FWPM_CONDITION_IP_LOCAL_PORT, local));
                    conditions.push(port_condition(FWPM_CONDITION_IP_REMOTE_PORT, remote));
                }
                let (ty, value) = match net {
                    IpNet::V4(net) => {
                        v4.addr = net.network().into();
                        v4.mask = net.netmask().into();
                        (
                            FWP_V4_ADDR_MASK,
                            FWP_CONDITION_VALUE0_0 {
                                v4AddrMask: &mut v4,
                            },
                        )
                    }
                    IpNet::V6(net) => {
                        v6.addr = net.network().octets();
                        v6.prefixLength = net.prefix_len();
                        (
                            FWP_V6_ADDR_MASK,
                            FWP_CONDITION_VALUE0_0 {
                                v6AddrMask: &mut v6,
                            },
                        )
                    }
                };
                conditions.push(condition(FWPM_CONDITION_IP_REMOTE_ADDRESS, ty, value));
            }
            Condition::Neighbor(kind) => {
                conditions.push(protocol(58));
                conditions.push(port_condition(FWPM_CONDITION_IP_LOCAL_PORT, kind));
            }
            Condition::Any => {}
        }
        let mut provider = PROVIDER;
        let mut name = wide("Myntra Concord kill switch");
        // SAFETY: unused WFP union/pointer fields are zeroed, and every populated
        // condition and its backing storage live through FwpmFilterAdd0.
        let mut filter: FWPM_FILTER0 = unsafe { zeroed() };
        filter.displayData.name = name.as_mut_ptr();
        filter.providerKey = &mut provider;
        filter.providerData = FWP_BYTE_BLOB {
            size: metadata.len() as u32,
            data: metadata.as_mut_ptr(),
        };
        filter.layerKey = layer;
        filter.subLayerKey = SUBLAYER;
        filter.flags = if rule.persistent {
            FWPM_FILTER_FLAG_PERSISTENT
        } else {
            0
        };
        filter.weight.r#type = FWP_UINT8;
        filter.weight.Anonymous.uint8 = rule.weight;
        filter.action.r#type = if rule.permit {
            FWP_ACTION_PERMIT
        } else {
            FWP_ACTION_BLOCK
        };
        filter.numFilterConditions = conditions.len() as u32;
        if !conditions.is_empty() {
            filter.filterCondition = conditions.as_mut_ptr();
        }
        check(unsafe { FwpmFilterAdd0(self.0, &filter, null_mut(), null_mut()) })
    }
}

fn condition(
    field: GUID,
    ty: FWP_DATA_TYPE,
    value: FWP_CONDITION_VALUE0_0,
) -> FWPM_FILTER_CONDITION0 {
    FWPM_FILTER_CONDITION0 {
        fieldKey: field,
        matchType: FWP_MATCH_EQUAL,
        conditionValue: FWP_CONDITION_VALUE0 {
            r#type: ty,
            Anonymous: value,
        },
    }
}

fn protocol(protocol: u8) -> FWPM_FILTER_CONDITION0 {
    condition(
        FWPM_CONDITION_IP_PROTOCOL,
        FWP_UINT8,
        FWP_CONDITION_VALUE0_0 { uint8: protocol },
    )
}

fn port_condition(field: GUID, port: u16) -> FWPM_FILTER_CONDITION0 {
    condition(field, FWP_UINT16, FWP_CONDITION_VALUE0_0 { uint16: port })
}

pub fn strict_lan() -> io::Result<Option<Vec<IpNet>>> {
    let key = match RegKey::predef(HKEY_LOCAL_MACHINE)
        .open_subkey_with_flags(STRICT_KEY, KEY_QUERY_VALUE | KEY_WOW64_64KEY)
    {
        Ok(key) => key,
        Err(error) if error.kind() == io::ErrorKind::NotFound => return Ok(None),
        Err(error) => return Err(error),
    };
    match key.get_value::<u32, _>("On") {
        Ok(0) => return Ok(None),
        Ok(_) => {}
        Err(error) if error.kind() == io::ErrorKind::NotFound => return Ok(None),
        Err(error) => return Err(error),
    }
    let lines: Vec<String> = match key.get_value("LAN") {
        Ok(lines) => lines,
        Err(error) if error.kind() == io::ErrorKind::NotFound => Vec::new(),
        Err(error) => return Err(error),
    };
    if lines == [""] {
        return Ok(Some(Vec::new()));
    }
    if lines.iter().any(|line| line.parse::<IpNet>().is_err()) {
        return Err(io::Error::new(
            io::ErrorKind::InvalidData,
            "invalid strict-mode LAN prefix",
        ));
    }
    parse_lan_prefixes(&lines)
        .map(Some)
        .map_err(|error| io::Error::new(io::ErrorKind::InvalidData, error))
}

fn write_strict(lan: &[IpNet]) -> io::Result<()> {
    let (key, _) = RegKey::predef(HKEY_LOCAL_MACHINE)
        .create_subkey_with_flags(STRICT_KEY, KEY_SET_VALUE | KEY_WOW64_64KEY)?;
    key.set_value(
        "LAN",
        &lan.iter().map(ToString::to_string).collect::<Vec<_>>(),
    )?;
    key.set_value("On", &1u32)
}

pub fn disable_strict() -> io::Result<()> {
    match RegKey::predef(HKEY_LOCAL_MACHINE).delete_subkey_with_flags(STRICT_KEY, KEY_WOW64_64KEY) {
        Err(error) if error.kind() != io::ErrorKind::NotFound => Err(error),
        _ => Ok(()),
    }
}

pub fn write_allowance(at: u64) -> io::Result<()> {
    RegKey::predef(HKEY_LOCAL_MACHINE)
        .open_subkey_with_flags(STRICT_KEY, KEY_SET_VALUE | KEY_WOW64_64KEY)?
        .set_value(ALLOWANCE_VALUE, &at)
}

pub fn take_allowance() -> io::Result<Option<u64>> {
    let key = RegKey::predef(HKEY_LOCAL_MACHINE).open_subkey_with_flags(
        STRICT_KEY,
        KEY_QUERY_VALUE | KEY_SET_VALUE | KEY_WOW64_64KEY,
    )?;
    match key.get_value(ALLOWANCE_VALUE) {
        Ok(at) => key.delete_value(ALLOWANCE_VALUE).map(|_| Some(at)),
        Err(error) if error.kind() == io::ErrorKind::NotFound => Ok(None),
        Err(error) => Err(error),
    }
}

pub fn engage(
    interface: &str,
    lan: Vec<IpNet>,
    strict: bool,
    core: &Path,
) -> io::Result<GuardStatus> {
    let mode = Mode::Engage(tun_luid(interface)?);
    let allowed = strict_lan()?;
    if allowed
        .as_ref()
        .is_some_and(|allowed| lan.iter().any(|prefix| !lan_within(prefix, allowed)))
    {
        return Err(strict_refusal());
    }
    let settings = Settings { lan };
    let engine = Engine::open()?;
    engine.transaction(|| {
        let prior = engine.read()?;
        engine.install(prior, &settings, mode, Some(core))
    })?;
    if strict && allowed.is_none() {
        write_strict(&settings.lan)?;
    }
    wsl::protect()?;
    status()
}

pub fn run_left_behind() -> io::Result<bool> {
    Ok(Engine::open()?.read()?.active.is_some())
}

pub fn hold(lan: Option<Vec<IpNet>>, _: &Path) -> io::Result<GuardStatus> {
    let allowed = strict_lan()?;
    let engine = Engine::open()?;
    engine.transaction(|| {
        let prior = engine.read()?;
        let settings = match lan {
            Some(lan) => Settings { lan },
            None => prior.settings(allowed.as_deref()),
        };
        engine.install(prior, &settings, Mode::Hold, None)
    })?;
    wsl::protect()?;
    status()
}

pub fn open_pause() -> io::Result<GuardStatus> {
    if strict_lan()?.is_some() {
        return Err(strict_refusal());
    }
    open(None)
}

pub fn open_strict() -> io::Result<GuardStatus> {
    open(strict_lan()?.as_deref())
}

fn open(strict: Option<&[IpNet]>) -> io::Result<GuardStatus> {
    let engine = Engine::open()?;
    engine.transaction(|| {
        let prior = engine.read()?;
        let settings = prior.settings(strict);
        engine.install(prior, &settings, Mode::Pause, None)
    })?;
    status()
}

pub fn release() -> io::Result<GuardStatus> {
    if strict_lan()?.is_some() {
        return Err(strict_refusal());
    }
    let engine = Engine::open()?;
    engine.transaction(|| {
        let prior = engine.read()?;
        wsl::release()?;
        if prior.ids.is_empty() {
            return Ok(());
        }
        engine.remove_filters(prior.ids)?;
        check_or(
            unsafe { FwpmSubLayerDeleteByKey0(engine.0, &SUBLAYER) },
            FWP_E_SUBLAYER_NOT_FOUND,
        )?;
        check_or(
            unsafe { FwpmProviderDeleteByKey0(engine.0, &PROVIDER) },
            FWP_E_PROVIDER_NOT_FOUND,
        )
    })?;
    status()
}

pub fn enable_strict(lan: Vec<IpNet>, core: &Path) -> io::Result<GuardStatus> {
    let allowed = strict_lan()?;
    let engine = Engine::open()?;
    let settings = engine.transaction(|| {
        let prior = engine.read()?;
        let settings = match allowed.as_deref() {
            Some(allowed) => prior.settings(Some(allowed)),
            None => Settings { lan },
        };
        reinstall(&engine, prior, &settings, core)?;
        Ok(settings)
    })?;
    if allowed.is_none() {
        write_strict(&settings.lan)?;
    }
    wsl::protect()?;
    status()
}

pub fn repair(core: &Path) -> io::Result<GuardStatus> {
    let allowed = strict_lan()?;
    let engine = Engine::open()?;
    let repaired = engine.transaction(|| {
        let prior = engine.read()?;
        if !prior.ids.is_empty() && prior.settings.is_none() {
            return Err(io::Error::other("cannot repair existing Myntra filters without Concord state; engage Concord to replace them"));
        }
        if prior.ids.is_empty() && allowed.is_none() {
            return Ok(false);
        }
        let settings = prior.settings(allowed.as_deref());
        reinstall(&engine, prior, &settings, core)?;
        Ok(true)
    })?;
    if repaired {
        wsl::protect()?;
    }
    status()
}

fn reinstall(
    engine: &Engine,
    prior: Installed,
    settings: &Settings,
    core: &Path,
) -> io::Result<()> {
    if let Some(luid) = prior.active.filter(|luid| interface_up(*luid)) {
        engine.install(prior, settings, Mode::Engage(luid), Some(core))
    } else {
        engine.install(prior, settings, Mode::Hold, None)
    }
}

fn strict_refusal() -> io::Error {
    io::Error::new(
        io::ErrorKind::PermissionDenied,
        "the Windows guard is in strict mode",
    )
}

fn interface_up(luid: u64) -> bool {
    // SAFETY: the row owns all of the output storage.
    unsafe {
        let mut row: MIB_IF_ROW2 = zeroed();
        row.InterfaceLuid.Value = luid;
        GetIfEntry2(&mut row) == 0 && row.OperStatus == 1 && row.Type == PROP_VIRTUAL
    }
}

pub fn status() -> io::Result<GuardStatus> {
    let installed = Engine::open()?.read()?;
    let allowed = strict_lan()?;
    let strict = allowed.is_some();
    if installed.ids.is_empty() {
        return Ok(GuardStatus {
            strict,
            lan: allowed.unwrap_or_default(),
            state: if strict {
                GuardState::Exposed
            } else {
                GuardState::Off
            },
            ..GuardStatus::default()
        });
    }
    let wsl = wsl::status();
    let active = installed.active.is_some_and(interface_up);
    let foreign = installed.foreign && standard_installed();
    Ok(GuardStatus {
        foreign,
        state: if installed.settings.is_some() || foreign {
            guard_state(true, active, installed.paused, Some(wsl.coverage))
        } else {
            GuardState::Exposed
        },
        paused: installed.paused,
        wsl: Some(wsl.coverage),
        wsl_pinned_at: wsl.pinned_at,
        strict,
        lan: installed.settings(allowed.as_deref()).lan,
        installed: true,
        message: wsl.message,
        ..GuardStatus::default()
    })
}
