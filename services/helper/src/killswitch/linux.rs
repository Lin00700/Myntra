use ipnet::IpNet;
use std::fmt::Write;
use std::net::Ipv4Addr;
use std::path::Path;

pub(crate) const TABLE_NAME: &str = "myntra_killswitch";
#[cfg(any(target_os = "linux", test))]
#[cfg_attr(all(target_os = "linux", not(concord_edition)), allow(dead_code))]
pub(crate) const BOOT_GUARD_SERVICE: &str = "myntra-concord-bootguard";
#[cfg(any(target_os = "linux", test))]
#[cfg_attr(all(target_os = "linux", not(concord_edition)), allow(dead_code))]
pub(crate) const BOOT_GUARD_UNIT: &str = "/etc/systemd/system/myntra-concord-bootguard.service";
#[cfg(any(target_os = "linux", test))]
#[cfg_attr(all(target_os = "linux", not(concord_edition)), allow(dead_code))]
pub(crate) const BOOT_RULES_DIR: &str = "/etc/myntra-concord";
pub(crate) const BOOT_RULES: &str = "/etc/myntra-concord/boot-guard.nft";
#[cfg(any(target_os = "linux", test))]
#[cfg_attr(all(target_os = "linux", not(concord_edition)), allow(dead_code))]
pub(crate) const STATE_DIR: &str = "/var/lib/myntra-concord";
#[cfg(any(target_os = "linux", test))]
#[cfg_attr(all(target_os = "linux", not(concord_edition)), allow(dead_code))]
pub(crate) const RUNTIME_DIR: &str = "/run/myntra-concord";
#[cfg(any(target_os = "linux", test))]
#[cfg_attr(all(target_os = "linux", not(concord_edition)), allow(dead_code))]
pub(crate) const DEFAULT_TUN: &str = "myntra0";

const STRICT: &str = "/var/lib/myntra-concord/strict";
const OPENED_COMMENT: &str = "myntra-opened";
const BLOCK_COMMENT: &str = "myntra-block";
const FORWARD_BLOCK_COMMENT: &str = "myntra-forward-block";
const CORE_COMMENT: &str = "myntra-core";
const DNS_BLOCK_COMMENT: &str = "myntra-dns-block";
const LAN_COMMENT: &str = "myntra-lan";
const SSH_LAN_COMMENT: &str = "myntra-ssh-lan";
const SSH_BLOCK_COMMENT: &str = "myntra-ssh-block";
const TUN_COMMENT_PREFIX: &str = "myntra-tun:";
const DEFAULT_TUN_DNS: Ipv4Addr = Ipv4Addr::new(198, 18, 0, 2);
const ALT_TUN_DNS: Ipv4Addr = Ipv4Addr::new(198, 18, 0, 1);

/// Above systemd/podman subgid ranges (`0x70000000`) and below `i32::MAX`.
const CORE_GID_BASE: u32 = 1_950_000_000;
const CORE_GID_SPAN: u32 = 100_000_000;

const DHCP_V4: [&str; 4] = [
    "255.255.255.255/32",
    "10.0.0.0/8",
    "172.16.0.0/12",
    "192.168.0.0/16",
];
const DHCP_V6: [&str; 2] = ["ff02::1:2/128", "fe80::/10"];

pub(super) fn valid_tun(name: &str) -> bool {
    name.strip_prefix("myntra").is_some_and(|suffix| {
        !suffix.is_empty() && name.len() < 16 && suffix.bytes().all(|byte| byte.is_ascii_digit())
    })
}

pub(super) fn render_nft_rules(
    tun_interface: Option<&str>,
    lan: &[IpNet],
    core_gid: Option<u32>,
    ssh: &[u16],
) -> String {
    let tun = tun_interface.filter(|name| valid_tun(name));
    let mut rules = String::new();
    writeln!(rules, "add table inet {TABLE_NAME}").unwrap();
    writeln!(rules, "flush table inet {TABLE_NAME}").unwrap();
    writeln!(rules, "table inet {TABLE_NAME} {{").unwrap();
    writeln!(rules, "    chain output {{").unwrap();
    writeln!(
        rules,
        "        type filter hook output priority 0; policy drop;"
    )
    .unwrap();
    writeln!(rules, "        oifname \"lo\" accept").unwrap();
    if let Some(tun) = tun {
        writeln!(
            rules,
            "        oifname \"{tun}\" accept comment \"{TUN_COMMENT_PREFIX}{tun}\""
        )
        .unwrap();
    }
    rules.push_str(&ssh_rules(lan, ssh));
    if let Some(gid) = core_gid.filter(|gid| *gid != 0) {
        writeln!(
            rules,
            "        meta skgid {gid} meta l4proto tcp accept comment \"{CORE_COMMENT}\""
        )
        .unwrap();
        writeln!(
            rules,
            "        meta skgid {gid} meta l4proto udp accept comment \"{CORE_COMMENT}\""
        )
        .unwrap();
    }
    for server in DHCP_V4 {
        writeln!(
            rules,
            "        ip daddr {server} udp sport 68 udp dport 67 accept"
        )
        .unwrap();
    }
    for server in DHCP_V6 {
        writeln!(
            rules,
            "        ip6 daddr {server} udp sport 546 udp dport 547 accept"
        )
        .unwrap();
    }
    writeln!(
        rules,
        "        icmpv6 type {{ nd-router-solicit, nd-neighbor-solicit, nd-neighbor-advert }} accept"
    )
    .unwrap();
    writeln!(
        rules,
        "        tcp dport 53 reject comment \"{DNS_BLOCK_COMMENT}\""
    )
    .unwrap();
    writeln!(
        rules,
        "        udp dport 53 reject comment \"{DNS_BLOCK_COMMENT}\""
    )
    .unwrap();
    for prefix in lan {
        writeln!(
            rules,
            "        {} daddr {prefix} accept comment \"{LAN_COMMENT}\"",
            family(prefix)
        )
        .unwrap();
    }
    writeln!(rules, "        reject comment \"{BLOCK_COMMENT}\"").unwrap();
    writeln!(rules, "    }}").unwrap();
    writeln!(rules, "    chain forward {{").unwrap();
    writeln!(
        rules,
        "        type filter hook forward priority 0; policy drop;"
    )
    .unwrap();
    writeln!(rules, "        drop comment \"{FORWARD_BLOCK_COMMENT}\"").unwrap();
    writeln!(rules, "    }}").unwrap();
    writeln!(rules, "}}").unwrap();
    rules
}

fn family(prefix: &IpNet) -> &'static str {
    match prefix {
        IpNet::V4(_) => "ip",
        IpNet::V6(_) => "ip6",
    }
}

/// SSH would show the server this machine's own address, so in strict mode it
/// keeps to the tunnel and the allowed LAN even where the rules after it let the
/// Core's group, or everything, out.
fn ssh_rules(lan: &[IpNet], ports: &[u16]) -> String {
    if ports.is_empty() {
        return String::new();
    }
    let ports = ports
        .iter()
        .map(u16::to_string)
        .collect::<Vec<_>>()
        .join(", ");
    let mut rules = String::new();
    for prefix in lan {
        writeln!(
            rules,
            "        {} daddr {prefix} tcp dport {{ {ports} }} accept comment \"{SSH_LAN_COMMENT}\"",
            family(prefix)
        )
        .unwrap();
    }
    writeln!(
        rules,
        "        tcp dport {{ {ports} }} reject comment \"{SSH_BLOCK_COMMENT}\""
    )
    .unwrap();
    rules
}

pub(super) fn render_opened_nft_rules(lan: &[IpNet], ssh: &[u16]) -> String {
    format!(
        "add table inet {TABLE_NAME}\n\
         flush table inet {TABLE_NAME}\n\
         table inet {TABLE_NAME} {{\n\
         \x20\x20\x20\x20chain output {{\n\
         \x20\x20\x20\x20\x20\x20\x20\x20type filter hook output priority 0; policy accept;\n\
         \x20\x20\x20\x20\x20\x20\x20\x20oifname \"lo\" accept comment \"{OPENED_COMMENT}\"\n\
         {ssh}\
         \x20\x20\x20\x20}}\n\
         \x20\x20\x20\x20chain forward {{\n\
         \x20\x20\x20\x20\x20\x20\x20\x20type filter hook forward priority 0; policy accept;\n\
         \x20\x20\x20\x20}}\n\
         }}\n",
        ssh = ssh_rules(lan, ssh),
    )
}

fn quoted_unit_argument(value: &str) -> String {
    let mut quoted = String::from("\"");
    for character in value.chars() {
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

fn escape_unit_value(value: &str) -> String {
    value.replace('%', "%%")
}

/// Boot rules live under `/etc/myntra-concord` (`etc_t`) so Fedora's confined
/// `iptables_t` domain for `/usr/sbin/nft` can read them under SELinux enforcing.
pub(super) fn render_boot_guard_unit(nft_path: &str, core_path: &str) -> String {
    format!(
        "[Unit]\n\
         Description=Myntra Concord Boot Kill Switch\n\
         DefaultDependencies=no\n\
         After=local-fs.target\n\
         Before=network-pre.target\n\
         Wants=network-pre.target\n\
         ConditionPathExists=|{STRICT}\n\
         ConditionPathExists=|{core}\n\
         \n\
         [Service]\n\
         Type=oneshot\n\
         RemainAfterExit=yes\n\
         ExecStart={nft} -f {BOOT_RULES}\n\
         \n\
         [Install]\n\
         WantedBy=network-pre.target\n",
        core = escape_unit_value(core_path),
        nft = quoted_unit_argument(nft_path),
    )
}

pub(super) fn is_blocking(table: &str) -> bool {
    chain_body(table, "output").is_some_and(|body| {
        body.contains("policy drop;")
            && body.contains(&format!("comment \"{DNS_BLOCK_COMMENT}\""))
            && body.contains(&format!("comment \"{BLOCK_COMMENT}\""))
    }) && chain_body(table, "forward").is_some_and(|body| {
        body.contains("policy drop;")
            && body.contains(&format!("comment \"{FORWARD_BLOCK_COMMENT}\""))
    })
}

pub(super) fn is_opened(table: &str) -> bool {
    !is_blocking(table) && table.contains(&format!("comment \"{OPENED_COMMENT}\""))
}

pub(super) fn tun_in_table(table: &str) -> Option<&str> {
    let output = chain_body(table, "output")?;
    let marker = format!("comment \"{TUN_COMMENT_PREFIX}");
    output.lines().find_map(|line| {
        let (_, rest) = line.split_once(&marker)?;
        let (name, _) = rest.split_once('"')?;
        valid_tun(name).then_some(name)
    })
}

pub(super) fn has_ssh_rule(table: &str) -> bool {
    chain_body(table, "output")
        .is_some_and(|body| body.contains(&format!("comment \"{SSH_BLOCK_COMMENT}\"")))
}

pub(super) fn has_core_rule(table: &str) -> bool {
    chain_body(table, "output")
        .is_some_and(|body| body.contains(&format!("comment \"{CORE_COMMENT}\"")))
}

fn chain_body<'a>(table: &'a str, chain: &str) -> Option<&'a str> {
    let header = format!("chain {chain}");
    let start = table.find(&header)?;
    let rest = &table[start + header.len()..];
    let open = rest.find('{')?;
    let body_start = start + header.len() + open + 1;
    let mut depth = 1usize;
    for (offset, byte) in table[body_start..].bytes().enumerate() {
        match byte {
            b'{' => depth += 1,
            b'}' => {
                depth -= 1;
                if depth == 0 {
                    return Some(&table[body_start..body_start + offset]);
                }
            }
            _ => {}
        }
    }
    None
}

pub(super) fn parse_nft_lan(rules: &str) -> Vec<String> {
    let marker = format!("comment \"{LAN_COMMENT}\"");
    rules
        .lines()
        .filter(|line| line.contains(&marker))
        .filter_map(|line| {
            let trimmed = line.trim();
            let rest = trimmed
                .strip_prefix("ip daddr ")
                .or_else(|| trimmed.strip_prefix("ip6 daddr "))?;
            rest.split_whitespace().next().map(str::to_owned)
        })
        .collect()
}

pub(super) fn event_affects_guard(line: &str) -> bool {
    let trimmed = line.trim();
    if trimmed.is_empty() {
        return false;
    }
    if trimmed.contains("flush ruleset") {
        return true;
    }
    trimmed.contains(TABLE_NAME)
        && (trimmed.starts_with("delete ") || trimmed.starts_with("flush "))
}

pub(super) fn table_matches_desired(
    table: Option<&str>,
    expected_tun: Option<&str>,
    expected_core_gid: Option<u32>,
    expected_ssh: bool,
) -> bool {
    let Some(table) = table else {
        return false;
    };
    if !is_blocking(table) || has_ssh_rule(table) != expected_ssh {
        return false;
    }
    if tun_in_table(table) != expected_tun {
        return false;
    }
    match expected_core_gid {
        Some(gid) => {
            has_core_rule(table)
                && chain_body(table, "output")
                    .is_some_and(|body| body.contains(&format!("meta skgid {gid}")))
        }
        None => !has_core_rule(table),
    }
}

pub(super) fn should_restore_after_change(
    boot_or_strict_present: bool,
    foreign_owner: bool,
) -> bool {
    boot_or_strict_present && !foreign_owner
}

pub(super) fn other_edition(core: &Path) -> bool {
    core.file_name() != Some(env!("CORE_NAME").as_ref())
}

pub(super) fn tun_dns_address(local: Option<(Ipv4Addr, u8)>) -> Ipv4Addr {
    let Some((addr, prefix_len)) = local else {
        return DEFAULT_TUN_DNS;
    };
    if prefix_len <= 30 {
        let mask = if prefix_len == 0 {
            0u32
        } else {
            !0u32 << (32 - prefix_len)
        };
        let ip = u32::from(addr);
        let network = ip & mask;
        let first = network.saturating_add(1);
        let second = network.saturating_add(2);
        return Ipv4Addr::from(if ip == first { second } else { first });
    }
    if addr == DEFAULT_TUN_DNS {
        ALT_TUN_DNS
    } else {
        DEFAULT_TUN_DNS
    }
}

pub(super) fn pick_unused_gid(seed: u32, group_contents: &str, subgid_contents: &str) -> u32 {
    let mut used = Vec::new();
    for line in group_contents.lines() {
        if let Some(gid) = line
            .split(':')
            .nth(2)
            .and_then(|field| field.trim().parse::<u32>().ok())
        {
            used.push((gid, gid));
        }
    }
    for line in subgid_contents.lines() {
        let mut fields = line.split(':');
        let _name = fields.next();
        let start = fields
            .next()
            .and_then(|field| field.trim().parse::<u32>().ok());
        let count = fields
            .next()
            .and_then(|field| field.trim().parse::<u32>().ok());
        if let (Some(start), Some(count)) = (start, count) {
            if count > 0 {
                used.push((start, start.saturating_add(count - 1)));
            }
        }
    }
    let start_offset = seed % CORE_GID_SPAN;
    for step in 0..CORE_GID_SPAN {
        let candidate = CORE_GID_BASE + ((start_offset + step) % CORE_GID_SPAN);
        if !used
            .iter()
            .any(|&(lo, hi)| candidate >= lo && candidate <= hi)
        {
            return candidate;
        }
    }
    CORE_GID_BASE + start_offset
}

#[cfg(target_os = "linux")]
#[cfg_attr(not(concord_edition), allow(dead_code))]
pub(crate) use platform::start_watchdog;
#[cfg(all(target_os = "linux", concord_edition))]
pub(crate) use platform::{core_bypass_gid, revert_dns_all, stop_watchdog, write_root};
#[cfg(target_os = "linux")]
pub(super) use platform::{
    disable_strict, enable_strict, engage, hold, open_pause, open_strict, release, repair,
    run_left_behind, status, strict_lan, take_allowance, write_allowance,
};

#[cfg(target_os = "linux")]
#[cfg_attr(not(concord_edition), allow(dead_code))]
mod platform {
    use super::*;
    use crate::killswitch::{
        guarded_ssh_ports, parse_lan_prefixes, GuardState, GuardStatus, DEFAULT_SSH_PORTS, GUARD,
    };
    use crate::service::hub::log_message;
    use once_cell::sync::OnceCell;
    use std::ffi::CString;
    use std::fs::{self, File, OpenOptions};
    use std::io::{self, BufRead, BufReader, Read, Write};
    use std::os::unix::fs::{MetadataExt, OpenOptionsExt, PermissionsExt};
    use std::path::PathBuf;
    use std::process::{Child, Command, Stdio};
    use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
    use std::sync::Mutex;
    use std::thread;
    use std::time::Duration;

    const ALLOWANCE: &str = "/var/lib/myntra-concord/allow-direct";
    const SSH_PORTS: &str = "/var/lib/myntra-concord/ssh-ports";
    const OWNER_RECORD: &str = "/var/lib/myntra-concord/owner";
    const DNS_STATE: &str = "/var/lib/myntra-concord/dns-interface";
    const PAUSED_MARKER: &str = "/run/myntra-concord/paused";
    const BOOT_GUARD_WANTS: &str =
        "/etc/systemd/system/network-pre.target.wants/myntra-concord-bootguard.service";
    const WATCHDOG_POLL_INTERVAL: Duration = Duration::from_secs(2);
    const MONITOR_RESTART_DELAY: Duration = Duration::from_millis(200);

    static FILE_SEQUENCE: AtomicU64 = AtomicU64::new(0);
    static CORE_BYPASS_GID: OnceCell<u32> = OnceCell::new();
    static DESIRED: Mutex<DesiredState> = Mutex::new(DesiredState::Unknown);
    static WATCHDOG_STARTED: AtomicBool = AtomicBool::new(false);
    static WATCHDOG_STOP: AtomicBool = AtomicBool::new(false);
    static MONITOR_CHILD: Mutex<Option<Child>> = Mutex::new(None);

    #[derive(Clone, Debug, PartialEq, Eq)]
    enum DesiredState {
        Unknown,
        Inactive,
        Blocking {
            tun: Option<String>,
            lan: Vec<IpNet>,
            core_gid: Option<u32>,
            core: PathBuf,
            ssh: Vec<u16>,
        },
    }

    pub(crate) fn core_bypass_gid() -> u32 {
        *CORE_BYPASS_GID.get_or_init(|| {
            let seed = random_u32();
            let groups = fs::read_to_string("/etc/group").unwrap_or_default();
            let subgids = fs::read_to_string("/etc/subgid").unwrap_or_default();
            pick_unused_gid(seed, &groups, &subgids)
        })
    }

    fn random_u32() -> u32 {
        let mut bytes = [0u8; 4];
        if File::open("/dev/urandom")
            .and_then(|mut file| file.read_exact(&mut bytes))
            .is_ok()
        {
            return u32::from_ne_bytes(bytes);
        }
        let nanos = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .map_or(0, |elapsed| elapsed.subsec_nanos());
        std::process::id().wrapping_mul(2_654_435_761) ^ nanos
    }

    fn nft_binary() -> &'static str {
        for candidate in ["/usr/sbin/nft", "/sbin/nft"] {
            if Path::new(candidate).is_file() {
                return candidate;
            }
        }
        "nft"
    }

    fn nft_boot_path() -> &'static str {
        for candidate in ["/usr/sbin/nft", "/sbin/nft"] {
            if Path::new(candidate).is_file() {
                return candidate;
            }
        }
        "/usr/sbin/nft"
    }

    fn resolvectl_binary() -> Option<&'static str> {
        for candidate in ["/usr/bin/resolvectl", "/bin/resolvectl"] {
            if Path::new(candidate).is_file() {
                return Some(candidate);
            }
        }
        None
    }

    fn nft(input: &str, args: &[&str]) -> io::Result<String> {
        let mut child = Command::new(nft_binary())
            .args(args)
            .env("LC_ALL", "C")
            .stdin(if input.is_empty() {
                Stdio::null()
            } else {
                Stdio::piped()
            })
            .stdout(Stdio::piped())
            .stderr(Stdio::piped())
            .spawn()?;
        let write = child
            .stdin
            .take()
            .map(|mut pipe| pipe.write_all(input.as_bytes()));
        let output = child.wait_with_output()?;
        let stderr = String::from_utf8_lossy(&output.stderr);
        if !output.status.success() {
            return Err(io::Error::other(format!(
                "nft {}: {}: {}",
                args.join(" "),
                output.status,
                stderr.trim()
            )));
        }
        write.transpose()?;
        Ok(String::from_utf8_lossy(&output.stdout).into_owned())
    }

    fn current_table() -> io::Result<Option<String>> {
        let output = Command::new(nft_binary())
            .args(["-n", "list", "table", "inet", TABLE_NAME])
            .env("LC_ALL", "C")
            .stdin(Stdio::null())
            .stdout(Stdio::piped())
            .stderr(Stdio::piped())
            .output()?;
        if output.status.success() {
            return Ok(Some(String::from_utf8_lossy(&output.stdout).into_owned()));
        }
        let stderr = String::from_utf8_lossy(&output.stderr);
        if stderr.contains("No such file or directory") {
            return Ok(None);
        }
        Err(io::Error::other(format!(
            "nft list table inet {TABLE_NAME}: {}: {}",
            output.status,
            stderr.trim()
        )))
    }

    fn delete_table() -> io::Result<()> {
        let output = Command::new(nft_binary())
            .args(["delete", "table", "inet", TABLE_NAME])
            .env("LC_ALL", "C")
            .stdin(Stdio::null())
            .stdout(Stdio::null())
            .stderr(Stdio::piped())
            .output()?;
        if output.status.success() {
            return Ok(());
        }
        let stderr = String::from_utf8_lossy(&output.stderr);
        if stderr.contains("No such file or directory") {
            return Ok(());
        }
        Err(io::Error::other(format!(
            "nft delete table inet {TABLE_NAME}: {}: {}",
            output.status,
            stderr.trim()
        )))
    }

    fn apply_nft(rules: &str) -> io::Result<()> {
        nft(rules, &["-f", "-"]).map(drop)
    }

    fn trusted_directory_mode(uid: u32, mode: u32) -> bool {
        uid == 0 && mode & 0o022 == 0
    }

    fn root_directory(path: &Path) -> io::Result<PathBuf> {
        let resolved = path.canonicalize()?;
        for dir in resolved.ancestors() {
            let meta = fs::symlink_metadata(dir)?;
            if !meta.is_dir() || !trusted_directory_mode(meta.uid(), meta.mode()) {
                return Err(io::Error::new(
                    io::ErrorKind::PermissionDenied,
                    format!("{} is not a root-only directory", dir.display()),
                ));
            }
        }
        Ok(resolved)
    }

    fn trusted_path(path: &str, create_parent: bool) -> io::Result<PathBuf> {
        let path = Path::new(path);
        let parent = path
            .parent()
            .ok_or_else(|| io::Error::new(io::ErrorKind::InvalidInput, "path has no parent"))?;
        let directory = match root_directory(parent) {
            Err(error) if create_parent && error.kind() == io::ErrorKind::NotFound => {
                let grandparent = parent.parent().ok_or_else(|| {
                    io::Error::new(io::ErrorKind::InvalidInput, "parent has no parent")
                })?;
                let trusted_parent = root_directory(grandparent)?;
                let target = trusted_parent.join(parent.file_name().unwrap());
                match fs::create_dir(&target) {
                    Err(error) if error.kind() == io::ErrorKind::AlreadyExists => {}
                    result => result?,
                }
                fs::set_permissions(&target, fs::Permissions::from_mode(0o755))?;
                root_directory(&target)?
            }
            result => result?,
        };
        if directory != parent {
            return Err(io::Error::new(
                io::ErrorKind::PermissionDenied,
                "guard directory is not at its installed path",
            ));
        }
        Ok(directory.join(path.file_name().unwrap()))
    }

    pub(crate) fn read_root(path: &str) -> io::Result<Option<String>> {
        let mut file = match trusted_path(path, false).and_then(|path| {
            OpenOptions::new()
                .read(true)
                .custom_flags(libc::O_NOFOLLOW | libc::O_NONBLOCK)
                .open(path)
        }) {
            Ok(file) => file,
            Err(error) if error.kind() == io::ErrorKind::NotFound => return Ok(None),
            Err(error) => return Err(error),
        };
        let meta = file.metadata()?;
        if !meta.is_file() || meta.uid() != 0 || meta.mode() & 0o022 != 0 {
            return Err(io::Error::new(
                io::ErrorKind::PermissionDenied,
                format!("{path} is not a root-owned file"),
            ));
        }
        let mut content = String::new();
        file.read_to_string(&mut content)?;
        Ok(Some(content))
    }

    /// Creates the temp file in the target directory so SELinux labels inherit.
    pub(crate) fn write_root(path: &str, content: impl AsRef<[u8]>, mode: u32) -> io::Result<()> {
        let path = trusted_path(path, true)?;
        let temp = path.with_extension(format!(
            "{}.{}.tmp",
            std::process::id(),
            FILE_SEQUENCE.fetch_add(1, Ordering::Relaxed)
        ));
        let mut file = OpenOptions::new()
            .write(true)
            .create_new(true)
            .mode(mode)
            .open(&temp)?;
        let result = file
            .write_all(content.as_ref())
            .and_then(|_| file.sync_all())
            .and_then(|_| fs::set_permissions(&temp, fs::Permissions::from_mode(mode)))
            .and_then(|_| fs::rename(&temp, &path));
        if result.is_err() {
            let _ = fs::remove_file(&temp);
        }
        result?;
        File::open(path.parent().unwrap())?.sync_all()
    }

    pub(crate) fn remove_root(path: &str) -> io::Result<()> {
        match trusted_path(path, false).and_then(fs::remove_file) {
            Err(error) if error.kind() == io::ErrorKind::NotFound => Ok(()),
            result => result,
        }
    }

    fn run_systemctl(args: &[&str]) -> io::Result<()> {
        let output = Command::new("systemctl")
            .args(args)
            .stdout(Stdio::null())
            .stderr(Stdio::piped())
            .output()?;
        if !output.status.success() {
            let stderr = String::from_utf8_lossy(&output.stderr);
            return Err(io::Error::other(format!(
                "systemctl {}: {}: {}",
                args.join(" "),
                output.status,
                stderr.trim()
            )));
        }
        Ok(())
    }

    fn silence_systemctl(args: &[&str]) {
        let _ = Command::new("systemctl")
            .args(args)
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .status();
    }

    fn tun_ipv4(name: &str) -> Option<(Ipv4Addr, u8)> {
        let mut addrs: *mut libc::ifaddrs = std::ptr::null_mut();
        // SAFETY: `getifaddrs` allocates a linked list freed by `freeifaddrs` below.
        if unsafe { libc::getifaddrs(&mut addrs) } != 0 {
            return None;
        }
        let mut found = None;
        let mut cursor = addrs;
        while !cursor.is_null() {
            let entry = unsafe { &*cursor };
            if !entry.ifa_name.is_null() && !entry.ifa_addr.is_null() {
                let if_name = unsafe { std::ffi::CStr::from_ptr(entry.ifa_name) };
                if if_name.to_str().ok() == Some(name)
                    && i32::from(unsafe { (*entry.ifa_addr).sa_family }) == libc::AF_INET
                {
                    let sockaddr = unsafe { &*(entry.ifa_addr as *const libc::sockaddr_in) };
                    let ip = Ipv4Addr::from(u32::from_be(sockaddr.sin_addr.s_addr));
                    let prefix_len = if !entry.ifa_netmask.is_null() {
                        let mask = unsafe { &*(entry.ifa_netmask as *const libc::sockaddr_in) };
                        u32::from_be(mask.sin_addr.s_addr).leading_ones() as u8
                    } else {
                        32
                    };
                    found = Some((ip, prefix_len));
                    break;
                }
            }
            cursor = entry.ifa_next;
        }
        unsafe { libc::freeifaddrs(addrs) };
        found
    }

    fn configure_dns(interface: &str) {
        let Some(resolvectl) = resolvectl_binary() else {
            return;
        };
        let dns_ip = tun_dns_address(tun_ipv4(interface)).to_string();
        let dns_ok = Command::new(resolvectl)
            .args(["dns", interface, &dns_ip])
            .stdout(Stdio::null())
            .stderr(Stdio::piped())
            .output();
        match dns_ok {
            Ok(out) if out.status.success() => {}
            Ok(out) => {
                log_message(format!(
                    "Helper could not set resolved DNS on {interface}: {}",
                    String::from_utf8_lossy(&out.stderr).trim()
                ));
                return;
            }
            Err(error) => {
                log_message(format!("Helper could not run resolvectl: {error}"));
                return;
            }
        }
        if let Ok(out) = Command::new(resolvectl)
            .args(["domain", interface, "~."])
            .stdout(Stdio::null())
            .stderr(Stdio::piped())
            .output()
        {
            if !out.status.success() {
                log_message(format!(
                    "Helper could not set resolved routing domain on {interface}: {}",
                    String::from_utf8_lossy(&out.stderr).trim()
                ));
            }
        }
        let _ = Command::new(resolvectl)
            .args(["default-route", interface, "yes"])
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .status();
        let _ = Command::new(resolvectl)
            .args(["flush-caches"])
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .status();
        let _ = write_root(DNS_STATE, format!("{interface}\n"), 0o644);
    }

    pub(crate) fn revert_dns_all() {
        let recorded = read_root(DNS_STATE)
            .ok()
            .flatten()
            .map(|value| value.trim().to_owned())
            .filter(|name| valid_tun(name));
        let _ = remove_root(DNS_STATE);
        let Some(resolvectl) = resolvectl_binary() else {
            return;
        };
        let mut reverted = false;
        if let Some(interface) = recorded.as_deref() {
            let _ = Command::new(resolvectl)
                .args(["revert", interface])
                .stdout(Stdio::null())
                .stderr(Stdio::null())
                .status();
            reverted = true;
        }
        if recorded.as_deref() != Some(DEFAULT_TUN) {
            let _ = Command::new(resolvectl)
                .args(["revert", DEFAULT_TUN])
                .stdout(Stdio::null())
                .stderr(Stdio::null())
                .status();
            reverted = true;
        }
        if reverted {
            let _ = Command::new(resolvectl)
                .args(["flush-caches"])
                .stdout(Stdio::null())
                .stderr(Stdio::null())
                .status();
        }
    }

    fn tun_up(name: &str) -> bool {
        if !valid_tun(name) {
            return false;
        }
        let Ok(c_name) = CString::new(name) else {
            return false;
        };
        if unsafe { libc::if_nametoindex(c_name.as_ptr()) } == 0 {
            return false;
        }
        let sys_dir = format!("/sys/class/net/{name}");
        if !Path::new(&sys_dir).exists() {
            return true;
        }
        if !Path::new(&format!("{sys_dir}/tun_flags")).exists() {
            return false;
        }
        fs::read_to_string(format!("{sys_dir}/flags"))
            .ok()
            .and_then(|value| u32::from_str_radix(value.trim().trim_start_matches("0x"), 16).ok())
            .is_none_or(|flags| flags & (libc::IFF_UP as u32) != 0)
    }

    fn install_boot(core: &Path, lan: &[IpNet]) -> io::Result<()> {
        let core_str = core
            .to_str()
            .filter(|_| core.is_absolute())
            .filter(|path| !path.chars().any(char::is_control))
            .ok_or_else(|| {
                io::Error::new(
                    io::ErrorKind::InvalidInput,
                    "the boot guard requires an absolute UTF-8 Core path",
                )
            })?;
        write_root(BOOT_RULES, render_nft_rules(None, lan, None, &[]), 0o644)?;
        write_root(OWNER_RECORD, format!("{core_str}\n"), 0o644)?;
        let unit = render_boot_guard_unit(nft_boot_path(), core_str);
        let unchanged = read_root(BOOT_GUARD_UNIT)?.as_deref() == Some(unit.as_str());
        let enabled = fs::symlink_metadata(BOOT_GUARD_WANTS).is_ok();
        if !unchanged || !enabled {
            write_root(BOOT_GUARD_UNIT, unit, 0o644)?;
            run_systemctl(&["daemon-reload"])?;
            run_systemctl(&["enable", BOOT_GUARD_SERVICE])?;
        }
        Ok(())
    }

    fn remove_boot() -> io::Result<()> {
        silence_systemctl(&["disable", "--now", BOOT_GUARD_SERVICE]);
        let had_unit = read_root(BOOT_GUARD_UNIT)?.is_some();
        remove_root(BOOT_GUARD_UNIT)?;
        if had_unit {
            silence_systemctl(&["daemon-reload"]);
        }
        remove_root(BOOT_RULES)?;
        remove_root(OWNER_RECORD)
    }

    fn local_lan(items: Vec<String>) -> io::Result<Vec<IpNet>> {
        parse_lan_prefixes(&items)
            .map_err(|error| io::Error::new(io::ErrorKind::InvalidData, error))
    }

    fn boot_lan() -> io::Result<Vec<IpNet>> {
        local_lan(
            read_root(BOOT_RULES)?
                .as_deref()
                .map(parse_nft_lan)
                .unwrap_or_default(),
        )
    }

    pub(in crate::killswitch) fn strict_lan() -> io::Result<Option<Vec<IpNet>>> {
        read_root(STRICT)?
            .map(|file| local_lan(file.split_whitespace().map(str::to_owned).collect()))
            .transpose()
    }

    /// An opened block has no run to name the ports, so the last run's are kept.
    fn remember_ssh_ports(ports: &[u16]) -> io::Result<()> {
        let content = ports
            .iter()
            .map(|port| format!("{port}\n"))
            .collect::<String>();
        if read_root(SSH_PORTS)?.as_deref() == Some(content.as_str()) {
            return Ok(());
        }
        write_root(SSH_PORTS, content, 0o644)
    }

    fn stored_ssh_ports() -> io::Result<Vec<u16>> {
        Ok(match read_root(SSH_PORTS)? {
            Some(content) => guarded_ssh_ports(
                &content
                    .split_whitespace()
                    .filter_map(|port| port.parse().ok())
                    .collect::<Vec<_>>(),
            ),
            None => DEFAULT_SSH_PORTS.to_vec(),
        })
    }

    fn write_strict(lan: &[IpNet]) -> io::Result<()> {
        let entries = lan
            .iter()
            .map(|prefix| format!("{prefix}\n"))
            .collect::<String>();
        write_root(STRICT, entries, 0o644)
    }

    fn set_desired(state: DesiredState) {
        *DESIRED
            .lock()
            .unwrap_or_else(std::sync::PoisonError::into_inner) = state;
    }

    fn read_desired() -> DesiredState {
        DESIRED
            .lock()
            .unwrap_or_else(std::sync::PoisonError::into_inner)
            .clone()
    }

    fn refused() -> io::Error {
        io::Error::new(
            io::ErrorKind::PermissionDenied,
            "the Linux guard is in strict mode",
        )
    }

    pub(in crate::killswitch) fn run_left_behind() -> io::Result<bool> {
        Ok(current_table()?
            .as_deref()
            .is_some_and(|table| tun_in_table(table).is_some() || has_core_rule(table)))
    }

    pub(in crate::killswitch) fn engage(
        interface: &str,
        lan: Vec<IpNet>,
        strict: bool,
        core: &Path,
        ssh: &[u16],
    ) -> io::Result<GuardStatus> {
        if !tun_up(interface) {
            return Err(io::Error::new(
                io::ErrorKind::InvalidInput,
                "expected an existing myntra TUN interface",
            ));
        }
        let strict_before = strict_lan()?.is_some();
        remember_ssh_ports(ssh)?;
        let ssh = if strict || strict_before {
            ssh.to_vec()
        } else {
            Vec::new()
        };
        let gid = core_bypass_gid();
        let _ = remove_root(PAUSED_MARKER);
        apply_nft(&render_nft_rules(Some(interface), &lan, Some(gid), &ssh))?;
        configure_dns(interface);
        install_boot(core, &lan)?;
        if strict && !strict_before {
            write_strict(&lan)?;
        }
        set_desired(DesiredState::Blocking {
            tun: Some(interface.to_owned()),
            lan,
            core_gid: Some(gid),
            core: core.to_path_buf(),
            ssh,
        });
        status()
    }

    pub(in crate::killswitch) fn hold(
        lan: Option<Vec<IpNet>>,
        core: &Path,
    ) -> io::Result<GuardStatus> {
        let lan = match lan {
            Some(lan) => lan,
            None => boot_lan()?,
        };
        let _ = remove_root(PAUSED_MARKER);
        revert_dns_all();
        apply_nft(&render_nft_rules(None, &lan, None, &[]))?;
        install_boot(core, &lan)?;
        set_desired(DesiredState::Blocking {
            tun: None,
            lan,
            core_gid: None,
            core: core.to_path_buf(),
            ssh: Vec::new(),
        });
        status()
    }

    pub(in crate::killswitch) fn open_pause() -> io::Result<GuardStatus> {
        if strict_lan()?.is_some() {
            return Err(refused());
        }
        set_desired(DesiredState::Inactive);
        revert_dns_all();
        if installed(&current_table()?)? {
            let _ = write_root(PAUSED_MARKER, "1\n", 0o644);
            apply_nft(&render_opened_nft_rules(&[], &[]))?;
        }
        status()
    }

    pub(in crate::killswitch) fn open_strict() -> io::Result<GuardStatus> {
        let opened =
            render_opened_nft_rules(&strict_lan()?.unwrap_or_default(), &stored_ssh_ports()?);
        set_desired(DesiredState::Inactive);
        revert_dns_all();
        let _ = remove_root(PAUSED_MARKER);
        apply_nft(&opened)?;
        status()
    }

    pub(in crate::killswitch) fn disable_strict() -> io::Result<()> {
        remove_root(STRICT)?;
        remove_root(ALLOWANCE)
    }

    pub(in crate::killswitch) fn write_allowance(at: u64) -> io::Result<()> {
        write_root(ALLOWANCE, format!("{at}\n"), 0o644)
    }

    pub(in crate::killswitch) fn take_allowance() -> io::Result<Option<u64>> {
        let at = read_root(ALLOWANCE)?.and_then(|content| content.trim().parse().ok());
        remove_root(ALLOWANCE)?;
        Ok(at)
    }

    pub(in crate::killswitch) fn release() -> io::Result<GuardStatus> {
        if strict_lan()?.is_some() {
            return Err(refused());
        }
        set_desired(DesiredState::Inactive);
        revert_dns_all();
        let _ = remove_root(PAUSED_MARKER);
        // Remove boot markers before deleting the table so a running daemon's
        // nft monitor recognizes a release and does not re-apply the block.
        remove_boot()?;
        remove_root(SSH_PORTS)?;
        delete_table()?;
        status()
    }

    fn foreign() -> io::Result<bool> {
        Ok(read_root(OWNER_RECORD)?
            .as_deref()
            .map(str::trim)
            .filter(|path| !path.is_empty())
            .map(PathBuf::from)
            .is_some_and(|core| other_edition(&core) && core.exists()))
    }

    fn installed(table: &Option<String>) -> io::Result<bool> {
        let active_table = table
            .as_deref()
            .is_some_and(|text| is_blocking(text) || is_opened(text));
        Ok(active_table
            || read_root(BOOT_GUARD_UNIT)?.is_some()
            || read_root(BOOT_RULES)?.is_some())
    }

    pub(in crate::killswitch) fn status() -> io::Result<GuardStatus> {
        let table = current_table()?;
        let strict = strict_lan()?.is_some();
        let installed = installed(&table)?;
        let blocking = table.as_deref().is_some_and(is_blocking);
        let opened = table.as_deref().is_some_and(is_opened);
        let paused_marker = !strict && read_root(PAUSED_MARKER)?.is_some();
        let paused = installed && !blocking && (opened || paused_marker);
        let active = table.as_deref().and_then(tun_in_table).is_some_and(tun_up);
        let state = if !installed && !strict {
            GuardState::Off
        } else if !blocking {
            GuardState::Exposed
        } else if active {
            GuardState::Protected
        } else {
            GuardState::Blocked
        };
        Ok(GuardStatus {
            state,
            strict,
            installed,
            foreign: foreign()?,
            paused,
            lan: boot_lan()?,
            ..GuardStatus::default()
        })
    }

    pub(in crate::killswitch) fn enable_strict(
        lan: Vec<IpNet>,
        core: &Path,
    ) -> io::Result<GuardStatus> {
        if strict_lan()?.is_some() {
            return status();
        }
        let table = current_table()?;
        let interface = table
            .as_deref()
            .and_then(tun_in_table)
            .filter(|name| tun_up(name))
            .map(str::to_owned);
        let gid = interface.as_ref().map(|_| core_bypass_gid());
        let ssh = stored_ssh_ports()?;
        let _ = remove_root(PAUSED_MARKER);
        apply_nft(&render_nft_rules(interface.as_deref(), &lan, gid, &ssh))?;
        if let Some(tun) = interface.as_deref() {
            configure_dns(tun);
        }
        install_boot(core, &lan)?;
        write_strict(&lan)?;
        set_desired(DesiredState::Blocking {
            tun: interface,
            lan,
            core_gid: gid,
            core: core.to_path_buf(),
            ssh,
        });
        status()
    }

    pub(in crate::killswitch) fn repair(core: &Path) -> io::Result<GuardStatus> {
        let table = current_table()?;
        let strict = strict_lan()?;
        if !installed(&table)? && strict.is_none() {
            return status();
        }
        let ssh = match strict {
            Some(_) => stored_ssh_ports()?,
            None => Vec::new(),
        };
        let lan = if read_root(BOOT_RULES)?.is_some() {
            boot_lan()?
        } else {
            strict.unwrap_or_default()
        };
        let interface = table
            .as_deref()
            .and_then(tun_in_table)
            .filter(|name| tun_up(name))
            .map(str::to_owned);
        let gid = interface.as_ref().map(|_| core_bypass_gid());
        let _ = remove_root(PAUSED_MARKER);
        apply_nft(&render_nft_rules(interface.as_deref(), &lan, gid, &ssh))?;
        if let Some(tun) = interface.as_deref() {
            configure_dns(tun);
        } else {
            revert_dns_all();
        }
        install_boot(core, &lan)?;
        set_desired(DesiredState::Blocking {
            tun: interface,
            lan,
            core_gid: gid,
            core: core.to_path_buf(),
            ssh,
        });
        status()
    }

    fn seed_desired_from_disk(core: &Path) {
        let _guard = GUARD
            .lock()
            .unwrap_or_else(std::sync::PoisonError::into_inner);
        if read_desired() != DesiredState::Unknown {
            return;
        }
        if foreign().unwrap_or(false) {
            set_desired(DesiredState::Inactive);
            return;
        }
        let table = current_table().ok().flatten();
        let strict = strict_lan().ok().flatten();
        let boot_present = read_root(BOOT_GUARD_UNIT).ok().flatten().is_some()
            || read_root(BOOT_RULES).ok().flatten().is_some();
        let paused_marker = strict.is_none() && read_root(PAUSED_MARKER).ok().flatten().is_some();
        if table.as_deref().is_some_and(is_opened) || paused_marker {
            set_desired(DesiredState::Inactive);
            return;
        }
        if !boot_present && strict.is_none() {
            set_desired(DesiredState::Inactive);
            return;
        }
        let ssh = match strict {
            Some(_) => stored_ssh_ports().unwrap_or_else(|_| DEFAULT_SSH_PORTS.to_vec()),
            None => Vec::new(),
        };
        let lan = boot_lan().unwrap_or_else(|_| strict.unwrap_or_default());
        set_desired(DesiredState::Blocking {
            tun: None,
            lan,
            core_gid: None,
            core: core.to_path_buf(),
            ssh,
        });
    }

    fn verify_and_restore() {
        let _guard = GUARD
            .lock()
            .unwrap_or_else(std::sync::PoisonError::into_inner);
        let DesiredState::Blocking {
            tun,
            lan,
            core_gid,
            core,
            ssh,
        } = read_desired()
        else {
            return;
        };
        let boot_or_strict_present = read_root(BOOT_GUARD_UNIT).ok().flatten().is_some()
            || read_root(BOOT_RULES).ok().flatten().is_some()
            || strict_lan().ok().flatten().is_some();
        if !should_restore_after_change(boot_or_strict_present, foreign().unwrap_or(false)) {
            set_desired(DesiredState::Inactive);
            return;
        }
        let live_tun = tun.filter(|name| tun_up(name));
        let live_gid = live_tun.as_ref().and(core_gid);
        let current = match current_table() {
            Ok(table) => table,
            Err(error) => {
                log_message(format!("Helper could not inspect nftables table: {error}"));
                return;
            }
        };
        if table_matches_desired(
            current.as_deref(),
            live_tun.as_deref(),
            live_gid,
            !ssh.is_empty(),
        ) {
            return;
        }
        let rules = render_nft_rules(live_tun.as_deref(), &lan, live_gid, &ssh);
        match apply_nft(&rules) {
            Ok(()) => {
                if let Some(tun_name) = live_tun.as_deref() {
                    configure_dns(tun_name);
                }
                set_desired(DesiredState::Blocking {
                    tun: live_tun,
                    lan,
                    core_gid: live_gid,
                    core,
                    ssh,
                });
                log_message(
                    "Helper restored the nftables kill switch after an external firewall change"
                        .to_string(),
                );
            }
            Err(error) => {
                log_message(format!(
                    "Helper could not restore the nftables kill switch: {error}"
                ));
            }
        }
    }

    pub(crate) fn start_watchdog(core: PathBuf) {
        seed_desired_from_disk(&core);
        verify_and_restore();
        if WATCHDOG_STARTED.swap(true, Ordering::AcqRel) {
            return;
        }
        WATCHDOG_STOP.store(false, Ordering::Release);

        thread::spawn(|| {
            while !WATCHDOG_STOP.load(Ordering::Acquire) {
                let child = Command::new(nft_binary())
                    .args(["monitor"])
                    .env("LC_ALL", "C")
                    .stdin(Stdio::null())
                    .stdout(Stdio::piped())
                    .stderr(Stdio::null())
                    .spawn();
                let mut child = match child {
                    Ok(child) => child,
                    Err(_) => {
                        thread::sleep(WATCHDOG_POLL_INTERVAL);
                        continue;
                    }
                };
                let Some(stdout) = child.stdout.take() else {
                    let _ = child.kill();
                    let _ = child.wait();
                    thread::sleep(MONITOR_RESTART_DELAY);
                    continue;
                };
                {
                    let mut slot = MONITOR_CHILD
                        .lock()
                        .unwrap_or_else(std::sync::PoisonError::into_inner);
                    *slot = Some(child);
                }
                let reader = BufReader::new(stdout);
                for line in reader.lines() {
                    if WATCHDOG_STOP.load(Ordering::Acquire) {
                        break;
                    }
                    match line {
                        Ok(text) if event_affects_guard(&text) => verify_and_restore(),
                        Ok(_) => {}
                        Err(_) => break,
                    }
                }
                {
                    let mut slot = MONITOR_CHILD
                        .lock()
                        .unwrap_or_else(std::sync::PoisonError::into_inner);
                    if let Some(mut old) = slot.take() {
                        let _ = old.kill();
                        let _ = old.wait();
                    }
                }
                if !WATCHDOG_STOP.load(Ordering::Acquire) {
                    verify_and_restore();
                    thread::sleep(MONITOR_RESTART_DELAY);
                }
            }
        });

        thread::spawn(|| {
            while !WATCHDOG_STOP.load(Ordering::Acquire) {
                thread::sleep(WATCHDOG_POLL_INTERVAL);
                if WATCHDOG_STOP.load(Ordering::Acquire) {
                    break;
                }
                verify_and_restore();
            }
        });
    }

    pub(crate) fn stop_watchdog() {
        WATCHDOG_STOP.store(true, Ordering::Release);
        let mut slot = MONITOR_CHILD
            .lock()
            .unwrap_or_else(std::sync::PoisonError::into_inner);
        if let Some(mut child) = slot.take() {
            let _ = child.kill();
            let _ = child.wait();
        }
    }

    #[cfg(test)]
    mod platform_tests {
        use super::*;

        #[test]
        fn only_root_owned_non_writable_directories_are_trusted() {
            assert!(trusted_directory_mode(0, 0o755));
            assert!(trusted_directory_mode(0, 0o700));
            assert!(!trusted_directory_mode(0, 0o775));
            assert!(!trusted_directory_mode(0, 0o757));
            assert!(!trusted_directory_mode(1000, 0o755));
        }

        #[test]
        fn core_bypass_gid_stays_in_reserved_unused_band() {
            let gid = core_bypass_gid();
            assert!(gid >= CORE_GID_BASE && gid < CORE_GID_BASE + CORE_GID_SPAN);
            assert_eq!(core_bypass_gid(), gid);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn running_rules_cover_ipv4_ipv6_output_and_forward_in_order() {
        let rules = render_nft_rules(Some("myntra0"), &[], Some(1_950_000_042), &[]);
        assert!(rules
            .starts_with("add table inet myntra_killswitch\nflush table inet myntra_killswitch\n"));
        assert!(rules.contains("type filter hook output priority 0; policy drop;"));
        assert!(rules.contains("type filter hook forward priority 0; policy drop;"));
        assert!(rules.contains("oifname \"lo\" accept"));
        assert!(rules.contains("oifname \"myntra0\" accept comment \"myntra-tun:myntra0\""));
        assert!(
            rules.contains("meta skgid 1950000042 meta l4proto tcp accept comment \"myntra-core\"")
        );
        assert!(
            rules.contains("meta skgid 1950000042 meta l4proto udp accept comment \"myntra-core\"")
        );
        assert!(!rules.contains("skuid 0"));
        assert!(rules.contains("ip daddr 255.255.255.255/32 udp sport 68 udp dport 67 accept"));
        assert!(rules.contains("ip6 daddr ff02::1:2/128 udp sport 546 udp dport 547 accept"));
        assert!(rules.contains(
            "icmpv6 type { nd-router-solicit, nd-neighbor-solicit, nd-neighbor-advert } accept"
        ));
        assert!(rules.contains("tcp dport 53 reject comment \"myntra-dns-block\""));
        assert!(rules.contains("udp dport 53 reject comment \"myntra-dns-block\""));
        assert!(rules.contains("reject comment \"myntra-block\""));
        assert!(rules.contains("drop comment \"myntra-forward-block\""));
        assert!(!rules.contains("ct state"));
        assert!(is_blocking(&rules));
        assert!(!is_opened(&rules));
        assert_eq!(tun_in_table(&rules), Some("myntra0"));
        assert!(has_core_rule(&rules));
    }

    #[test]
    fn hold_rules_drop_tun_core_and_forward_and_place_dns_block_before_lan() {
        let lan = [
            "192.168.3.0/24".parse().unwrap(),
            "fd00::1/128".parse().unwrap(),
        ];
        let rules = render_nft_rules(None, &lan, None, &[]);
        assert!(!rules.contains("myntra-tun:"));
        assert!(!rules.contains("meta skgid"));
        assert!(!rules.contains("myntra-tun-forward:"));
        let dns_pos = rules.find("udp dport 53 reject").unwrap();
        let lan_v4_pos = rules
            .find("ip daddr 192.168.3.0/24 accept comment \"myntra-lan\"")
            .unwrap();
        let lan_v6_pos = rules
            .find("ip6 daddr fd00::1/128 accept comment \"myntra-lan\"")
            .unwrap();
        let block_pos = rules.find("reject comment \"myntra-block\"").unwrap();
        assert!(dns_pos < lan_v4_pos && lan_v4_pos < lan_v6_pos && lan_v6_pos < block_pos);
        assert!(is_blocking(&rules));
        assert_eq!(tun_in_table(&rules), None);
        assert!(!has_core_rule(&rules));
        assert_eq!(parse_nft_lan(&rules), vec!["192.168.3.0/24", "fd00::1/128"]);
    }

    #[test]
    fn tun_validation_rejects_injection_oversized_and_physical_names() {
        assert!(valid_tun("myntra0"));
        assert!(valid_tun("myntra12"));
        for bad in [
            "",
            "myntra",
            "MyntraConcordHelper",
            "eth0",
            "lo",
            "utun0",
            "myntra0\" accept",
            "myntra0\naccept",
            "myntra1234567890",
        ] {
            assert!(!valid_tun(bad), "{bad}");
        }
        let baseline = render_nft_rules(None, &[], None, &[]);
        assert_eq!(
            render_nft_rules(Some("myntra0\"\n accept"), &[], Some(0), &[]),
            baseline
        );
    }

    #[test]
    fn opened_rules_allow_traffic_and_mark_deliberate_pause() {
        let opened = render_opened_nft_rules(&[], &[]);
        assert!(is_opened(&opened));
        assert!(!is_blocking(&opened));
        assert!(opened.contains("policy accept;"));
        assert!(!opened.contains("policy drop;"));
        assert_eq!(tun_in_table(&opened), None);
        assert!(!has_core_rule(&opened));
    }

    #[test]
    fn strict_ssh_keeps_to_the_tunnel_and_the_lan_before_the_core_is_let_out() {
        let lan = [
            "192.168.3.0/24".parse().unwrap(),
            "fd00::1/128".parse().unwrap(),
        ];
        let rules = render_nft_rules(Some("myntra0"), &lan, Some(1_950_000_042), &[22, 7608]);
        let output = chain_body(&rules, "output").unwrap();
        let order = [
            "oifname \"myntra0\" accept",
            "ip daddr 192.168.3.0/24 tcp dport { 22, 7608 } accept comment \"myntra-ssh-lan\"",
            "ip6 daddr fd00::1/128 tcp dport { 22, 7608 } accept comment \"myntra-ssh-lan\"",
            "tcp dport { 22, 7608 } reject comment \"myntra-ssh-block\"",
            "meta skgid 1950000042 meta l4proto tcp accept",
        ]
        .map(|rule| output.find(rule).unwrap());
        assert!(order.windows(2).all(|pair| pair[0] < pair[1]));
        assert!(has_ssh_rule(&rules));
        assert!(is_blocking(&rules));
        assert_eq!(parse_nft_lan(&rules), vec!["192.168.3.0/24", "fd00::1/128"]);
        let unguarded = render_nft_rules(Some("myntra0"), &lan, Some(1_950_000_042), &[]);
        assert!(!unguarded.contains("myntra-ssh"));
        assert!(!has_ssh_rule(&unguarded));
        assert!(table_matches_desired(
            Some(&rules),
            Some("myntra0"),
            Some(1_950_000_042),
            true
        ));
        assert!(!table_matches_desired(
            Some(&unguarded),
            Some("myntra0"),
            Some(1_950_000_042),
            true
        ));
    }

    #[test]
    fn an_opened_strict_block_still_holds_ssh() {
        let lan = ["192.168.3.0/24".parse().unwrap()];
        let opened = render_opened_nft_rules(&lan, &[22]);
        let output = chain_body(&opened, "output").unwrap();
        assert!(output.contains("policy accept;"));
        assert!(output.contains(
            "ip daddr 192.168.3.0/24 tcp dport { 22 } accept comment \"myntra-ssh-lan\""
        ));
        assert!(output.contains("tcp dport { 22 } reject comment \"myntra-ssh-block\""));
        assert!(is_opened(&opened));
        assert!(!is_blocking(&opened));
        assert!(parse_nft_lan(&opened).is_empty());
        assert!(!render_opened_nft_rules(&lan, &[]).contains("myntra-ssh"));
    }

    #[test]
    fn blocking_requires_both_output_and_forward_drop_chains() {
        let output_only = "table inet myntra_killswitch {\n    chain output {\n        type filter hook output priority 0; policy drop;\n        tcp dport 53 reject comment \"myntra-dns-block\"\n        reject comment \"myntra-block\"\n    }\n}\n";
        assert!(!is_blocking(output_only));
        assert!(!is_opened(output_only));
        let missing_dns = "table inet myntra_killswitch {\n    chain output {\n        type filter hook output priority 0; policy drop;\n        reject comment \"myntra-block\"\n    }\n    chain forward {\n        type filter hook forward priority 0; policy drop;\n        drop comment \"myntra-forward-block\"\n    }\n}\n";
        assert!(!is_blocking(missing_dns));
    }

    #[test]
    fn linux_killswitch_paths_match_fedora_selinux_contract() {
        assert_eq!(TABLE_NAME, "myntra_killswitch");
        assert_eq!(BOOT_GUARD_SERVICE, "myntra-concord-bootguard");
        assert_eq!(
            BOOT_GUARD_UNIT,
            "/etc/systemd/system/myntra-concord-bootguard.service"
        );
        assert_eq!(BOOT_RULES_DIR, "/etc/myntra-concord");
        assert_eq!(BOOT_RULES, "/etc/myntra-concord/boot-guard.nft");
        assert_eq!(STATE_DIR, "/var/lib/myntra-concord");
        assert_eq!(RUNTIME_DIR, "/run/myntra-concord");
        assert_eq!(DEFAULT_TUN, "myntra0");
    }

    #[test]
    fn boot_guard_unit_orders_before_network_pre_and_guards_both_paths() {
        let unit = render_boot_guard_unit("/usr/sbin/nft", "/usr/libexec/myntra-concord/concord");
        assert!(unit.contains("DefaultDependencies=no\n"));
        assert!(unit.contains("After=local-fs.target\n"));
        assert!(unit.contains("Before=network-pre.target\n"));
        assert!(unit.contains("Wants=network-pre.target\n"));
        assert!(unit.contains("ConditionPathExists=|/var/lib/myntra-concord/strict\n"));
        assert!(unit.contains("ConditionPathExists=|/usr/libexec/myntra-concord/concord\n"));
        assert!(
            unit.contains("ExecStart=\"/usr/sbin/nft\" -f /etc/myntra-concord/boot-guard.nft\n")
        );
        assert!(unit.contains("WantedBy=network-pre.target\n"));
        let escaped = render_boot_guard_unit("/usr/sbin/nft", "/opt/100%/concord");
        assert!(escaped.contains("ConditionPathExists=|/opt/100%%/concord\n"));
    }

    #[test]
    fn reload_detector_flags_only_guard_destructive_events() {
        for destructive in [
            "flush ruleset",
            "delete table inet myntra_killswitch",
            "flush table inet myntra_killswitch",
            "delete chain inet myntra_killswitch output",
            "delete rule inet myntra_killswitch forward handle 7",
        ] {
            assert!(event_affects_guard(destructive), "{destructive}");
        }
        for benign in [
            "",
            "add table inet myntra_killswitch",
            "add rule inet myntra_killswitch output oifname \"lo\" accept",
            "delete table inet firewalld",
            "add chain inet docker forward",
        ] {
            assert!(!event_affects_guard(benign), "{benign}");
        }
    }

    #[test]
    fn desired_table_matcher_detects_drift_and_tampering() {
        let engaged = render_nft_rules(Some("myntra0"), &[], Some(1_950_000_042), &[]);
        let held = render_nft_rules(None, &[], None, &[]);
        let opened = render_opened_nft_rules(&[], &[]);

        assert!(table_matches_desired(
            Some(&engaged),
            Some("myntra0"),
            Some(1_950_000_042),
            false
        ));
        assert!(!table_matches_desired(
            Some(&engaged),
            Some("myntra0"),
            Some(1_950_000_099),
            false
        ));
        assert!(!table_matches_desired(Some(&engaged), None, None, false));
        assert!(table_matches_desired(Some(&held), None, None, false));
        assert!(!table_matches_desired(Some(&opened), None, None, false));
        assert!(!table_matches_desired(None, None, None, false));
    }

    #[test]
    fn parses_canonical_numeric_nft_list_output() {
        let listed = "\
table inet myntra_killswitch {
\tchain output {
\t\ttype filter hook output priority 0; policy drop;
\t\toifname \"lo\" accept
\t\toifname \"myntra0\" accept comment \"myntra-tun:myntra0\"
\t\tmeta skgid 1950000042 meta l4proto 6 accept comment \"myntra-core\"
\t\tmeta skgid 1950000042 meta l4proto 17 accept comment \"myntra-core\"
\t\ticmpv6 type { 133, 135, 136 } accept
\t\ttcp dport 53 reject comment \"myntra-dns-block\"
\t\tudp dport 53 reject comment \"myntra-dns-block\"
\t\tip daddr 192.168.1.0/24 accept comment \"myntra-lan\"
\t\tip6 daddr fd00::1 accept comment \"myntra-lan\"
\t\treject comment \"myntra-block\"
\t}

\tchain forward {
\t\ttype filter hook forward priority 0; policy drop;
\t\tdrop comment \"myntra-forward-block\"
\t}
}
";
        assert!(is_blocking(listed));
        assert!(!is_opened(listed));
        assert_eq!(tun_in_table(listed), Some("myntra0"));
        assert!(has_core_rule(listed));
        assert!(table_matches_desired(
            Some(listed),
            Some("myntra0"),
            Some(1_950_000_042),
            false
        ));
        assert_eq!(parse_nft_lan(listed), vec!["192.168.1.0/24", "fd00::1"]);
    }

    #[test]
    fn unused_gid_picker_avoids_system_groups_and_subgid_ranges() {
        let groups = "root:x:0:\nmyntra:x:1950000010:\n";
        let subgids = "alice:1950000011:5\n";
        assert_eq!(pick_unused_gid(10, groups, subgids), 1_950_000_016);
        assert_eq!(pick_unused_gid(5, groups, subgids), 1_950_000_005);
    }

    #[test]
    fn tun_dns_address_picks_non_local_peer_inside_subnet() {
        assert_eq!(
            tun_dns_address(Some((Ipv4Addr::new(198, 18, 0, 1), 30))),
            Ipv4Addr::new(198, 18, 0, 2)
        );
        assert_eq!(
            tun_dns_address(Some((Ipv4Addr::new(172, 19, 0, 1), 30))),
            Ipv4Addr::new(172, 19, 0, 2)
        );
        assert_eq!(
            tun_dns_address(Some((Ipv4Addr::new(198, 18, 0, 2), 30))),
            Ipv4Addr::new(198, 18, 0, 1)
        );
        assert_eq!(tun_dns_address(None), Ipv4Addr::new(198, 18, 0, 2));
        assert_eq!(
            tun_dns_address(Some((Ipv4Addr::new(198, 18, 0, 2), 32))),
            Ipv4Addr::new(198, 18, 0, 1)
        );
    }

    #[test]
    fn watchdog_restores_only_when_guard_is_still_installed_and_owned() {
        assert!(should_restore_after_change(true, false));
        assert!(!should_restore_after_change(false, false));
        assert!(!should_restore_after_change(true, true));
        assert!(!should_restore_after_change(false, true));
    }

    #[test]
    fn edition_ownership_compares_core_binary_name() {
        let ours = Path::new(concat!("/usr/libexec/myntra-concord/", env!("CORE_NAME")));
        assert!(!other_edition(ours));
        assert!(other_edition(Path::new("/opt/FlClash/other-core")));
    }
}
