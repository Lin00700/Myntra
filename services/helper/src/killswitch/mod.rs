use ipnet::IpNet;
use serde::{Deserialize, Serialize};
use std::io;
use std::net::IpAddr;
use std::path::Path;

#[cfg(any(target_os = "linux", test))]
pub(crate) mod linux;
#[cfg(any(target_os = "macos", test))]
mod macos;
#[cfg(target_os = "windows")]
mod windows;
#[cfg(any(target_os = "windows", test))]
mod wsl;

#[cfg(target_os = "linux")]
use linux as platform;
#[cfg(target_os = "linux")]
#[cfg_attr(not(concord_edition), allow(dead_code))]
pub(crate) use linux::start_watchdog;
#[cfg(all(target_os = "linux", concord_edition))]
pub(crate) use linux::{core_bypass_gid, revert_dns_all, stop_watchdog, write_root};
#[cfg(target_os = "macos")]
use macos as platform;
#[cfg(target_os = "macos")]
pub(crate) use macos::{read_root, remove_root, write_root};
#[cfg(target_os = "windows")]
use windows as platform;

#[cfg(not(any(target_os = "windows", target_os = "macos", target_os = "linux")))]
mod platform {
    use super::*;

    fn unsupported() -> io::Result<GuardStatus> {
        Err(io::Error::new(
            io::ErrorKind::Unsupported,
            "the desktop guard is not available on this platform",
        ))
    }

    pub(super) fn engage(
        _: &str,
        _: Vec<IpNet>,
        _: bool,
        _: &Path,
        _: &[u16],
    ) -> io::Result<GuardStatus> {
        unsupported()
    }
    pub(super) fn hold(_: Option<Vec<IpNet>>, _: &Path) -> io::Result<GuardStatus> {
        unsupported()
    }
    pub(super) fn open_pause() -> io::Result<GuardStatus> {
        unsupported()
    }
    pub(super) fn release() -> io::Result<GuardStatus> {
        unsupported()
    }
    pub(super) fn status() -> io::Result<GuardStatus> {
        unsupported()
    }
    pub(super) fn enable_strict(_: Vec<IpNet>, _: &Path) -> io::Result<GuardStatus> {
        unsupported()
    }
    pub(super) fn repair(_: &Path) -> io::Result<GuardStatus> {
        unsupported()
    }
    pub(super) fn run_left_behind() -> io::Result<bool> {
        unsupported().map(|_| false)
    }
    pub(super) fn strict_lan() -> io::Result<Option<Vec<IpNet>>> {
        unsupported().map(|_| None)
    }
    pub(super) fn disable_strict() -> io::Result<()> {
        unsupported().map(drop)
    }
    pub(super) fn open_strict() -> io::Result<GuardStatus> {
        unsupported()
    }
    pub(super) fn write_allowance(_: u64) -> io::Result<()> {
        unsupported().map(drop)
    }
    pub(super) fn take_allowance() -> io::Result<Option<u64>> {
        unsupported().map(|_| None)
    }
}

const ALLOWANCE_LIFETIME: u64 = 60;
const DEFAULT_SSH_PORTS: [u16; 1] = [22];
const MAX_SSH_PORTS: usize = 32;
const ALLOWANCE_SKEW: u64 = 5;

static GUARD: std::sync::Mutex<()> = std::sync::Mutex::new(());

fn dispatch(operation: impl FnOnce() -> io::Result<GuardStatus>) -> io::Result<GuardStatus> {
    let _guard = GUARD
        .lock()
        .unwrap_or_else(std::sync::PoisonError::into_inner);
    operation()
}

pub fn engage(
    interface: &str,
    lan: &[String],
    strict: bool,
    core: &Path,
    ssh_ports: Option<&[u32]>,
) -> io::Result<GuardStatus> {
    let lan = requested_lan(lan)?;
    let ssh = ssh_ports.map_or_else(|| DEFAULT_SSH_PORTS.to_vec(), guarded_ssh_ports);
    dispatch(|| {
        let (lan, refused) = within_strict(lan, platform::strict_lan()?.as_deref());
        let status = platform::engage(interface, lan, strict, core, &ssh)?;
        Ok(GuardStatus { refused, ..status })
    })
}

pub fn hold(lan: &[String], core: &Path) -> io::Result<GuardStatus> {
    let lan = requested_lan(lan)?;
    dispatch(|| {
        let (lan, refused) = within_strict(lan, platform::strict_lan()?.as_deref());
        let status = platform::hold(Some(lan), core)?;
        Ok(GuardStatus { refused, ..status })
    })
}

/// Changes nothing: a run takes its LAN rules from the app, so what strict mode
/// refuses has to be known before there is one.
pub fn check_lan(lan: &[String]) -> io::Result<GuardStatus> {
    let lan = requested_lan(lan)?;
    dispatch(|| {
        let (_, refused) = within_strict(lan, platform::strict_lan()?.as_deref());
        let status = platform::status()?;
        Ok(GuardStatus { refused, ..status })
    })
}

fn requested_lan(lan: &[String]) -> io::Result<Vec<IpNet>> {
    parse_lan_prefixes(lan).map_err(|error| io::Error::new(io::ErrorKind::InvalidInput, error))
}

/// A run's block outlives its Core, and on macOS what let that Core out lets
/// every other root process out too.
pub fn hold_without_core(core: &Path) -> io::Result<GuardStatus> {
    dispatch(|| {
        let status = platform::status()?;
        if !status.installed || status.paused || status.foreign {
            return Ok(status);
        }
        platform::hold(None, core)
    })
}

pub fn open_pause() -> io::Result<GuardStatus> {
    dispatch(platform::open_pause)
}

/// A Helper that crashed took its Core along without closing the block.
pub fn hold_left_behind(core: &Path) -> io::Result<()> {
    dispatch(|| {
        let status = platform::status()?;
        if status.foreign || !platform::run_left_behind()? {
            return Ok(status);
        }
        platform::hold(None, core)
    })
    .map(drop)
}

/// Takes strict mode along, so only an administrator may run it.
#[cfg_attr(all(target_os = "linux", not(concord_edition)), allow(dead_code))]
pub fn release() -> io::Result<()> {
    dispatch(|| {
        platform::disable_strict()?;
        platform::release()
    })
    .map(drop)
}

#[cfg_attr(all(target_os = "linux", not(concord_edition)), allow(dead_code))]
pub fn disable_strict() -> io::Result<()> {
    dispatch(|| platform::disable_strict().map(|_| GuardStatus::default())).map(drop)
}

/// Lets the app open a strict block once within the next minute.
#[cfg_attr(all(target_os = "linux", not(concord_edition)), allow(dead_code))]
pub fn allow_direct() -> io::Result<()> {
    dispatch(|| {
        if platform::strict_lan()?.is_none() {
            return Err(refusal("strict mode is off"));
        }
        platform::write_allowance(unix_now())?;
        Ok(GuardStatus::default())
    })
    .map(drop)
}

pub fn open_allowed() -> io::Result<GuardStatus> {
    dispatch(|| {
        if platform::strict_lan()?.is_none() {
            return Err(refusal("strict mode is off"));
        }
        match platform::take_allowance()? {
            Some(at) if allowance_fresh(at, unix_now()) => platform::open_strict(),
            _ => Err(refusal(
                "no administrator allowed direct access in the last minute",
            )),
        }
    })
}

/// What the app runs this program for once an administrator has approved it.
#[cfg_attr(all(target_os = "linux", not(concord_edition)), allow(dead_code))]
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum AdminAction {
    Release,
    AllowDirect,
    StrictOff,
}

#[cfg_attr(all(target_os = "linux", not(concord_edition)), allow(dead_code))]
impl AdminAction {
    pub fn parse(flag: &std::ffi::OsStr) -> Option<Self> {
        match flag.to_str()? {
            "--release-kill-switch" => Some(Self::Release),
            "--allow-direct" => Some(Self::AllowDirect),
            "--strict-off" => Some(Self::StrictOff),
            _ => None,
        }
    }

    pub fn run(self) -> io::Result<()> {
        match self {
            Self::Release => release(),
            Self::AllowDirect => allow_direct(),
            Self::StrictOff => disable_strict(),
        }
    }
}

fn refusal(message: &str) -> io::Error {
    io::Error::new(io::ErrorKind::PermissionDenied, message)
}

fn unix_now() -> u64 {
    std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map_or(0, |elapsed| elapsed.as_secs())
}

fn allowance_fresh(at: u64, now: u64) -> bool {
    at <= now + ALLOWANCE_SKEW && now <= at.saturating_add(ALLOWANCE_LIFETIME)
}

/// Strict mode keeps to the local networks it was turned on with; the rest
/// goes back to the app, which drops it.
fn within_strict(lan: Vec<IpNet>, allowed: Option<&[IpNet]>) -> (Vec<IpNet>, Vec<IpNet>) {
    match allowed {
        Some(allowed) => lan
            .into_iter()
            .partition(|prefix| lan_within(prefix, allowed)),
        None => (lan, Vec::new()),
    }
}

pub fn status() -> io::Result<GuardStatus> {
    dispatch(platform::status)
}

/// The list is the most this machine's strict mode may ever reach.
pub fn enable_strict(lan: &[String], core: &Path) -> io::Result<GuardStatus> {
    let lan = requested_lan(lan)?;
    dispatch(|| platform::enable_strict(lan, core))
}

pub fn repair(core: &Path) -> io::Result<GuardStatus> {
    dispatch(|| platform::repair(core))
}

const LOCAL_PREFIXES: [&str; 9] = [
    "10.0.0.0/8",
    "172.16.0.0/12",
    "192.168.0.0/16",
    "169.254.0.0/16",
    "224.0.0.0/4",
    "255.255.255.255/32",
    "fe80::/10",
    "fc00::/7",
    "ff00::/8",
];

/// The Core reaches its nodes and names as root through these, so they stay open.
pub(crate) fn guarded_ssh_ports(ports: &[u32]) -> Vec<u16> {
    let mut ports: Vec<u16> = ports
        .iter()
        .filter_map(|&port| u16::try_from(port).ok())
        .filter(|port| !matches!(port, 0 | 53 | 80 | 443))
        .collect();
    ports.sort_unstable();
    ports.dedup();
    ports.truncate(MAX_SSH_PORTS);
    ports
}

pub fn parse_lan_prefixes(entries: &[String]) -> Result<Vec<IpNet>, String> {
    let local: Vec<IpNet> = LOCAL_PREFIXES
        .iter()
        .map(|prefix| prefix.parse().unwrap())
        .collect();
    let mut lan = Vec::new();
    for entry in entries {
        let entry = entry.trim();
        let prefix = if entry.contains('/') {
            entry
                .parse::<IpNet>()
                .map_err(|_| format!("invalid LAN prefix: {entry}"))?
                .trunc()
        } else {
            IpNet::from(
                entry
                    .parse::<IpAddr>()
                    .map_err(|_| format!("invalid LAN address: {entry}"))?
                    .to_canonical(),
            )
        };
        if !local.iter().any(|range| range.contains(&prefix)) {
            return Err(format!("not a local network: {prefix}"));
        }
        if !lan.contains(&prefix) {
            lan.push(prefix);
        }
    }
    Ok(lan)
}

#[derive(Clone, Copy, Debug, Default, Deserialize, Eq, PartialEq, Serialize)]
#[serde(rename_all = "lowercase")]
pub enum GuardState {
    #[default]
    Off,
    Protected,
    Blocked,
    Exposed,
}

#[derive(Debug, Default, Eq, PartialEq, Serialize)]
pub struct GuardStatus {
    pub state: GuardState,
    pub paused: bool,
    /// What WSL 2 guests get; `state` is the host's alone, as the app shows both.
    pub wsl: Option<&'static str>,
    pub wsl_pinned_at: Option<u64>,
    pub strict: bool,
    pub installed: bool,
    /// The other edition set this block, and is still there to lift it.
    pub foreign: bool,
    pub lan: Vec<IpNet>,
    pub refused: Vec<IpNet>,
}

#[cfg(any(target_os = "windows", test))]
#[derive(Clone, Debug, Default, Deserialize, Eq, PartialEq, Serialize)]
struct Settings {
    lan: Vec<IpNet>,
}

fn lan_within(prefix: &IpNet, allowed: &[IpNet]) -> bool {
    IpNet::aggregate(&allowed.to_vec())
        .iter()
        .any(|range| range.contains(prefix))
}

#[cfg(any(target_os = "windows", test))]
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
enum Mode {
    Hold,
    Engage(u64),
    Pause,
}

#[cfg(any(target_os = "windows", test))]
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Condition {
    Core,
    Tun(u64),
    Loopback,
    RemotePort(u16),
    Dhcp(IpNet),
    Neighbor(u16),
    Lan(IpNet),
    Any,
}

#[cfg(any(target_os = "windows", test))]
#[derive(Debug, PartialEq, Eq)]
enum Family {
    V4,
    V6,
    Both,
}

#[cfg(any(target_os = "windows", test))]
#[derive(Debug)]
struct Rule {
    condition: Condition,
    family: Family,
    weight: u8,
    permit: bool,
    persistent: bool,
}

#[cfg(any(target_os = "windows", test))]
fn plan(mode: Mode, lan: &[IpNet]) -> Vec<Rule> {
    use Condition::*;
    use Family::*;
    let mut rules = Vec::new();
    let mut add = |condition, family, weight, permit, persistent| {
        rules.push(Rule {
            condition,
            family,
            weight,
            permit,
            persistent,
        });
    };
    if let Mode::Engage(luid) = mode {
        add(Core, Both, 13, true, false);
        add(Tun(luid), Both, 15, true, false);
    }
    if mode == Mode::Pause {
        add(Any, Both, 15, true, false);
    }
    add(Loopback, Both, 13, true, true);
    add(RemotePort(53), Both, 14, false, true);
    for prefix in [
        LOCAL_PREFIXES[5],
        LOCAL_PREFIXES[0],
        LOCAL_PREFIXES[1],
        LOCAL_PREFIXES[2],
        "ff02::1:2/128",
        LOCAL_PREFIXES[6],
    ] {
        let net = prefix.parse().unwrap();
        add(Dhcp(net), family(net), 12, true, true);
    }
    for kind in [133, 135, 136] {
        add(Neighbor(kind), V6, 12, true, true);
    }
    for &net in lan {
        add(Lan(net), family(net), 12, true, true);
    }
    add(Any, Both, 0, false, true);
    rules
}

#[cfg(any(target_os = "windows", test))]
fn family(prefix: IpNet) -> Family {
    match prefix {
        IpNet::V4(_) => Family::V4,
        IpNet::V6(_) => Family::V6,
    }
}

#[cfg(any(target_os = "windows", test))]
fn guard_state(active: bool, paused: bool) -> GuardState {
    match (active, paused) {
        (_, true) => GuardState::Exposed,
        (true, false) => GuardState::Protected,
        (false, false) => GuardState::Blocked,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn old_filter_settings_decode_only_lan_not_administrative_strict_mode() {
        let settings: Settings = serde_json::from_value(serde_json::json!({
            "strict": true, "lan": ["192.168.1.0/24"], "strict_lan": ["192.168.0.0/16"],
        }))
        .unwrap();
        assert_eq!(
            serde_json::to_value(settings).unwrap(),
            serde_json::json!({"lan": ["192.168.1.0/24"]})
        );
    }

    #[test]
    fn ssh_ports_from_the_app_keep_the_cores_own_ports_open() {
        assert_eq!(
            guarded_ssh_ports(&[7608, 22, 443, 0, 53, 80, 22, 70_000]),
            [22, 7608]
        );
        assert!(guarded_ssh_ports(&[]).is_empty());
        let many: Vec<u32> = (1000..1100).collect();
        assert_eq!(guarded_ssh_ports(&many).len(), MAX_SSH_PORTS);
    }

    #[test]
    fn strict_allowance_accepts_only_subsets() {
        let allowed = ["192.168.1.0/24".parse().unwrap()];
        assert!(lan_within(&"192.168.1.7/32".parse().unwrap(), &allowed));
        assert!(!lan_within(&"192.168.0.0/16".parse().unwrap(), &allowed));
        assert!(!lan_within(&allowed[0], &[]));
    }

    #[test]
    fn strict_allowance_combines_adjacent_prefixes_without_filling_gaps() {
        let requested = "192.168.1.0/24".parse().unwrap();
        let adjacent = [
            "192.168.1.128/25".parse().unwrap(),
            "192.168.1.0/25".parse().unwrap(),
        ];
        assert!(lan_within(&requested, &adjacent));
        assert!(!lan_within(&requested, &adjacent[..1]));
        assert!(!lan_within(
            &requested,
            &[
                "192.168.1.0/25".parse().unwrap(),
                "192.168.1.128/26".parse().unwrap()
            ]
        ));
        assert!(lan_within(
            &"fd00::/64".parse().unwrap(),
            &[
                "fd00::/65".parse().unwrap(),
                "fd00::8000:0:0:0/65".parse().unwrap()
            ]
        ));
    }

    #[test]
    fn strict_mode_hands_back_the_networks_it_does_not_cover() {
        let allowed: IpNet = "192.168.1.0/24".parse().unwrap();
        let inside: IpNet = "192.168.1.7/32".parse().unwrap();
        let outside: IpNet = "10.0.0.0/8".parse().unwrap();

        assert_eq!(
            within_strict(vec![inside, outside], Some(&[allowed])),
            (vec![inside], vec![outside])
        );
        assert_eq!(
            within_strict(vec![inside, outside], None),
            (vec![inside, outside], vec![])
        );
    }

    #[test]
    fn an_allowance_lasts_a_minute() {
        assert!(allowance_fresh(1_000, 1_000));
        assert!(allowance_fresh(1_000, 1_060));
        assert!(allowance_fresh(1_005, 1_000));
        assert!(!allowance_fresh(1_000, 1_061));
        assert!(!allowance_fresh(1_006, 1_000));
    }

    #[test]
    fn lan_accepts_only_subsets_of_local_networks() {
        let entries = LOCAL_PREFIXES.map(String::from);
        assert_eq!(parse_lan_prefixes(&entries).unwrap().len(), entries.len());
        let entries = [" 172.16.1.1/24 ", "172.16.1.0/24", "::ffff:192.168.1.7"].map(String::from);
        assert_eq!(
            parse_lan_prefixes(&entries).unwrap(),
            [
                "172.16.1.0/24".parse().unwrap(),
                "192.168.1.7/32".parse().unwrap()
            ]
        );
        for invalid in [
            "8.8.8.8",
            "::/0",
            "0.0.0.0/0",
            "10.0.0.0/7",
            "fe80::/8",
            "fe80::1%ethernet",
            "",
        ] {
            assert!(parse_lan_prefixes(&[invalid.into()]).is_err(), "{invalid}");
        }
    }

    #[test]
    fn only_blocks_and_local_services_survive_restart() {
        for mode in [Mode::Hold, Mode::Engage(42), Mode::Pause] {
            let rules = plan(mode, &[]);
            assert_eq!(
                rules.iter().filter(|rule| !rule.persistent).count(),
                match mode {
                    Mode::Hold => 0,
                    Mode::Pause => 1,
                    Mode::Engage(_) => 2,
                }
            );
            assert!(rules.iter().any(|rule| rule.weight == 14
                && !rule.permit
                && rule.condition == Condition::RemotePort(53)));
            assert!(rules.iter().any(|rule| rule.weight == 0
                && !rule.permit
                && rule.persistent
                && rule.condition == Condition::Any));
            assert!(rules.iter().any(
                |rule| rule.condition == Condition::Neighbor(135) && rule.family == Family::V6
            ));
        }
    }

    #[test]
    fn state_tells_a_run_from_a_bare_block_and_a_pause() {
        assert_eq!(guard_state(true, false), GuardState::Protected);
        assert_eq!(guard_state(false, false), GuardState::Blocked);
        assert_eq!(guard_state(false, true), GuardState::Exposed);
        assert_eq!(guard_state(true, true), GuardState::Exposed);
    }

    #[test]
    fn serializes_the_guard_protocol() {
        assert_eq!(
            serde_json::to_value(GuardStatus {
                state: GuardState::Blocked,
                paused: false,
                wsl: Some("covered"),
                wsl_pinned_at: Some(42),
                strict: true,
                installed: true,
                foreign: true,
                lan: vec!["192.168.1.0/24".parse().unwrap()],
                refused: vec!["10.0.0.0/8".parse().unwrap()],
            })
            .unwrap(),
            serde_json::json!({
                "state": "blocked", "paused": false, "wsl": "covered",
                "wsl_pinned_at": 42, "strict": true, "installed": true, "foreign": true,
                "lan": ["192.168.1.0/24"],
                "refused": ["10.0.0.0/8"],
            })
        );
    }
}
