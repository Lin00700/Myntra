use ipnet::IpNet;
use serde::{Deserialize, Serialize};
use std::io;
use std::net::IpAddr;
use std::path::Path;

#[cfg(any(target_os = "macos", test))]
mod macos;
#[cfg(target_os = "windows")]
mod windows;
#[cfg(any(target_os = "windows", test))]
mod wsl;

#[cfg(target_os = "macos")]
use macos as platform;
#[cfg(target_os = "windows")]
use windows as platform;

#[cfg(not(any(target_os = "windows", target_os = "macos")))]
mod platform {
    use super::*;

    fn unsupported() -> io::Result<GuardStatus> {
        Err(io::Error::new(
            io::ErrorKind::Unsupported,
            "the desktop guard is not available on this platform",
        ))
    }

    pub(super) fn engage(_: &str, _: Vec<IpNet>, _: bool, _: &Path) -> io::Result<GuardStatus> {
        unsupported()
    }
    pub(super) fn hold(_: bool) -> io::Result<GuardStatus> {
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
    pub(super) fn set_strict(_: bool, _: &Path) -> io::Result<GuardStatus> {
        unsupported()
    }
    pub(super) fn repair(_: &Path) -> io::Result<GuardStatus> {
        unsupported()
    }
}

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
) -> io::Result<GuardStatus> {
    let lan = parse_lan_prefixes(lan)
        .map_err(|error| io::Error::new(io::ErrorKind::InvalidInput, error))?;
    dispatch(|| platform::engage(interface, lan, strict, core))
}

#[allow(dead_code)]
pub fn hold(strict: bool) -> io::Result<GuardStatus> {
    dispatch(|| platform::hold(strict))
}

pub fn open_pause() -> io::Result<GuardStatus> {
    dispatch(platform::open_pause)
}

pub fn release() -> io::Result<GuardStatus> {
    dispatch(platform::release)
}

pub fn status() -> io::Result<GuardStatus> {
    dispatch(platform::status)
}

pub fn set_strict(enabled: bool, core: &Path) -> io::Result<GuardStatus> {
    dispatch(|| platform::set_strict(enabled, core))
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
    pub message: String,
    pub paused: bool,
    pub wsl: Option<&'static str>,
    pub wsl_pinned_at: Option<u64>,
    pub strict: bool,
    pub installed: bool,
    pub lan: Vec<IpNet>,
}

#[cfg(any(target_os = "windows", test))]
#[derive(Clone, Debug, Default, Deserialize, Eq, PartialEq, Serialize)]
struct Settings {
    lan: Vec<IpNet>,
}

#[cfg(any(target_os = "windows", test))]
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
fn guard_state(installed: bool, active: bool, paused: bool, wsl: Option<&str>) -> GuardState {
    match (installed, active, paused, wsl) {
        (false, _, _, _) => GuardState::Off,
        (true, _, true, _) | (true, _, _, Some("outdated")) => GuardState::Exposed,
        (true, true, false, _) => GuardState::Protected,
        (true, false, false, _) => GuardState::Blocked,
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
    fn state_reports_paused_and_uncovered_traffic_as_exposed() {
        assert_eq!(guard_state(false, false, false, None), GuardState::Off);
        assert_eq!(
            guard_state(true, true, false, Some("covered")),
            GuardState::Protected
        );
        assert_eq!(
            guard_state(true, false, false, Some("covered")),
            GuardState::Blocked
        );
        assert_eq!(
            guard_state(true, false, true, Some("covered")),
            GuardState::Exposed
        );
        assert_eq!(
            guard_state(true, true, false, Some("outdated")),
            GuardState::Exposed
        );
    }

    #[test]
    fn serializes_the_guard_protocol() {
        assert_eq!(
            serde_json::to_value(GuardStatus {
                state: GuardState::Blocked,
                message: String::new(),
                paused: false,
                wsl: Some("covered"),
                wsl_pinned_at: Some(42),
                strict: true,
                installed: true,
                lan: vec!["192.168.1.0/24".parse().unwrap()],
            })
            .unwrap(),
            serde_json::json!({
                "state": "blocked", "message": "", "paused": false, "wsl": "covered",
                "wsl_pinned_at": 42, "strict": true, "installed": true, "lan": ["192.168.1.0/24"],
            })
        );
    }
}
