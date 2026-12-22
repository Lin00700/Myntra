<div align="center">

<img src="assets/images/icon.png" alt="Myntra — Leak-Proof NaiveProxy Client for Windows, macOS, Linux and iOS" width="88">

# Myntra — Leak-Proof NaiveProxy Client

***Every packet through the veil, or none at all.***

**A leak-proof NaiveProxy client for Windows, macOS, Linux (deb- and rpm-based) and iOS (build it yourself); see [Supported systems](#supported-systems).** While connected, forced TUN strict routing and an OS-level WFP/pf/nftables firewall kill switch ensure every connection leaves through the tunnel or not at all—so neither a misbehaving app nor an AI agent can expose your real IP. [Limitations](#limitations) lists what it does not cover.

**Use in mainland China and any fraud or abuse are prohibited.** See [Prohibited use](#prohibited-use).

[![Latest Release](https://img.shields.io/github/v/release/Link2theWorld/Myntra?style=flat-square&color=7C6AF6)](https://github.com/Link2theWorld/Myntra/releases/latest)
[![License](https://img.shields.io/github/license/Link2theWorld/Myntra?style=flat-square)](LICENSE)
[![Platforms](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux%20%7C%20iOS-555?style=flat-square)](#supported-systems)
[![Core](https://img.shields.io/badge/core-Concord-555?style=flat-square)](https://github.com/concord-net/concord)
[![GitHub Stars](https://img.shields.io/github/stars/Link2theWorld/Myntra?style=flat-square&color=E55A8E)](https://github.com/Link2theWorld/Myntra/stargazers)

**English** · [简体中文](README_zh_CN.md)

[Why Myntra](#why-myntra) · [Quick start](#quick-start) · [Features](#features) · [Leak Protection](#how-the-leak-protection-works) · [Compare](#how-myntra-compares) · [FAQ](#faq) · [Download](#download) · [Mintyx Server](https://github.com/Link2theWorld/mintyx)

</div>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="snapshots/myntra-home-dark.png">
    <img alt="Myntra home screen: a world map with the route from this computer through Tokyo and Singapore to London, above the connect button, exit IP, speed, routing and strict mode switches, and a row of server flags" src="snapshots/myntra-home.png" width="80%">
  </picture>
</p>

## Why Myntra

A system proxy only covers the programs that choose to honor it, and an ordinary TUN client still lets traffic slip
past its rules: an app that binds the physical network adapter, a resolver that asks the ISP's DNS server, IPv6, or a
WebRTC/STUN request over UDP. Any one of them reveals the machine's real IP address.

Myntra is built for machines where you cannot vouch for every process, such as those running AI coding agents,
scripts and other automated tools. It locks the network down rather than asking programs to cooperate: what does not
go through the tunnel is blocked by the operating system's firewall.

## Quick start

You can start with no server and never type a command. The server comes from
[Mintyx](https://github.com/Link2theWorld/mintyx), by the same author, whose deployer pairs it straight into Myntra on
this computer.

1. **Rent a VPS abroad.** Pick 64-bit Debian 12 or Ubuntu 24.04; any other 64-bit Linux with systemd works too. Note
   the IP address, SSH port (usually 22) and root password your provider gives you.
2. **Install Myntra first and open it once.** See [Download](#download). On first launch, approve the administrator
   prompt: it installs the kill switch. Myntra has to be there before you deploy, so the deployer can add the server
   to it.
3. **Run the Mintyx deployer on the same computer.** Download and open `mintyx-deploy` as
   [Mintyx's quick start](https://github.com/Link2theWorld/mintyx#quick-start) describes, enter the IP, port and
   password, and click **Connect**. Leave **Choose a client** on Myntra, pick the server's region and click
   **Deploy**. A few minutes later the page reads **Added to Myntra on this computer**: the server and its line are in
   Myntra. The panel's admin password is shown only this once, so save it.
4. **Connect.** Back in Myntra, click the big round button on the home page. When the route on the map starts to flow,
   the lock on it is closed and the exit IP is your server's, you are done.

From then on, manage the server in **Profiles › Servers**, for example to see whether it is healthy or to add a
visitor for a family member's device. You do not need the deployer again.

The deployer sets up one VLESS + REALITY line. It needs no domain or certificate and carries UDP itself, which is
enough for most people. For NaiveProxy, have a domain that points at the server (not behind a CDN proxy such as
Cloudflare's) and enter it under **Domain (optional)** when you deploy. The deployer then also makes a NaiveProxy line
and a Hysteria2 line on the same domain to carry UDP, and adds both to Myntra. The panel gets their certificate from
Let's Encrypt and renews it before it expires, so you need no certificate files. If your provider's console has a
security group, allow TCP 80 there along with the two ports the deployer's result page names.

For a server you deployed before (its panel must be Mintyx v0.8.0 or later), open **Profiles › Servers › Lines**, click
**Add line**, and add a NaiveProxy line and a Hysteria2 line on the same domain, each with **Certificate** set to **Get
automatically**. Tap the banner that appears once a line is made to use it on this computer.

### Troubleshooting

- **The deployer says Myntra is not installed, or pairing timed out.** Install and open Myntra, then click
  **Try pairing again** on the deployer's page.
- **Websites will not load once connected.** If your provider's console has a "security group" or "firewall", allow
  the TCP port the deployer's page names there too.
- **Printers, NAS or screen casting stopped working.** The LAN is blocked by default; add those devices to the LAN
  allowlist in Settings › General, as [Features](#features) explains.
- **Chinese websites will not open in Global mode.** The server has **Block traffic to mainland China** on, as servers
  deployed with earlier versions of Mintyx do by default. To reach Chinese websites through the server without
  revealing your real IP, open that server's **Manage › Panel settings** and turn it off under **Traffic rules**; if
  traffic passes through a relay, turn it off on every Mintyx server along the way. **China direct** opens them too,
  but those sites then see your real IP, including when an AI agent on this computer visits them.
- **A server reads Needs pairing again.** Open the deployer, connect to that server with the address and SSH port
  Myntra shows, leave the client on Myntra, tick **Re-pair only** and click **Deploy**. The panel keeps its accounts,
  lines and visitors; it is only paired with Myntra again.

## Features

- **NaiveProxy client.** Connects to a NaiveProxy server over HTTPS (HTTP/2) or QUIC, using Chromium's network stack
  through [cronet-go](https://github.com/SagerNet/cronet-go), so the traffic looks like a browser's.
- **Kill switch at the firewall.** Windows Filtering Platform on Windows, pf on macOS, and nftables on Linux
  (Myntra Concord) block everything outside the TUN (including forwarded container and VM traffic on Linux). The block
  holds from boot until Myntra takes over and stays in place if the core crashes. Disconnecting or
  quitting lifts it until the next restart; pausing protection lifts it entirely and asks for an administrator.
  Only a pause goes unflagged: disconnected, or with a core that has no administrator rights, the home page and the
  tray icon show a red warning. Strict mode, on the home page and in Settings › General, keeps the block whenever Myntra is not connected; then only an administrator can
  let traffic out directly or turn strict mode off.
- **Local network blocked by default.** The router's admin page, NAS, printers and screen casting are blocked too.
  Add the devices you use to the LAN allowlist in Settings › General. Finding screen casting targets, AirPlay devices
  and printers also needs 224.0.0.251 and 239.255.255.250, and AirDrop needs fe80::/10.
- **WSL 2 covered on Windows.** A machine policy pins WSL 2 to VirtioProxy networking, so Linux programs connect
  through Windows and meet the same block (ping does not work inside WSL), and the Hyper-V firewall holds back WSL
  guests that still come up in NAT. Myntra warns when the installed WSL is too old for either; run `wsl --update`.
- **TUN always on, strict route forced.** There is no system-proxy-only mode to fall back to.
- **IPv6 blocked.** No IPv6 path exists for traffic to escape by.
- **DNS resolved on the server side.** Lookups go into the tunnel; TCP connections hand the domain to the server, and
  plain DNS on port 53 outside the tunnel is blocked.
- **No WebRTC leak.** NaiveProxy cannot carry UDP, so Myntra sends UDP (QUIC, WebRTC, games) through a Hysteria2,
  TUIC or Hysteria node on the same server, sharing one exit IP. Without such a node, UDP is refused, never sent
  directly.
- **Two routing modes behind one switch.** Global (the default) sends everything to the server; China direct lets
  mainland-China destinations, and the overseas Tencent servers WeChat uses abroad, go straight out and sends the rest
  to the server. If Chinese websites will not open in Global mode, your server is probably blocking them (many servers
  block `geosite:cn`, as servers from earlier versions of Mintyx do by default); turn that block off on the server, as
  [Troubleshooting](#troubleshooting) shows. Use Global on a computer that runs AI agents.
- **A home page you read at a glance.** A world map draws the route from this computer to the exit. A chained proxy
  (`dialer-proxy`) shows every hop, and the route flows while connected. Below it, one big button connects and
  disconnects, beside the exit IP, the speed, and the switches for routing and strict mode. Each server is a flag: press
  one to move there or to change its protocol. Add a server by pasting a share link.
- **My Fingerprint (Windows and macOS).** See what sites and programs can read from this computer and whether it fits
  the exit. One button sets the system time zone, language and region to those of the exit, or of a persona you pick.
  The browser check opens a page served by this computer; it reads what the browser reports and never changes it.
- **Your own servers, managed in Myntra.** Servers deployed and paired with [Mintyx](https://github.com/Link2theWorld/mintyx)
  appear in Profiles › Servers. The overview says whether a server is fine and what needs fixing, and its lines,
  visitors, exits and routing, apps, attack records and logs are managed there too, with no browser. On a wide
  window each server is a desktop like macOS, where each function and each of the server's apps opens in its own
  window and Activity Monitor charts CPU, memory, disk and network use; on Mintyx v0.9.1 or later the desktop also
  opens terminals and starts installed software from its icon. On a Mac, sign in to panels with a login key and
  Touch ID; backups can carry the server pairings, sealed with a backup password, and a restore can bring back the
  servers alone.

## How the leak protection works

| Path a program might try | What Myntra does |
| --- | --- |
| Ignoring the system proxy | All traffic is captured by the TUN, which strict routing keeps in charge. |
| Binding the physical adapter or opening raw sockets | The firewall blocks every packet that does not leave through the TUN. |
| Asking the ISP's DNS server | Port 53 outside the tunnel is blocked. The TUN answers with fake IPs and the real lookup happens on the server, or over DNS-over-HTTPS inside the tunnel. |
| IPv6 | Rejected. |
| WebRTC, STUN and other UDP | Carried by the paired UDP node on the same server, or refused. |
| The core crashing | The firewall rules outlive the core, so the machine stays offline instead of exposed. |

What may still leave outside the tunnel: loopback, DHCP and neighbour discovery, the devices on your LAN allowlist,
and the core's own connections, to your server and the few listed under [Limitations](#limitations).

## How Myntra compares

| Capability | Myntra | Standard Clash clients | Typical commercial VPN |
| --- | --- | --- | --- |
| **Bypass-proof firewall kill switch** | OS-level WFP (Windows), pf (macOS) &amp; nftables (Linux), survives core crash &amp; boot | Usually TUN routing only; apps can bind physical NIC | App-managed, varies by vendor |
| **NaiveProxy (Chromium stack)** | Built-in via `cronet-go` (HTTP/2 &amp; QUIC) | Usually not built in | Rarely supported |
| **UDP / WebRTC protection** | Paired same-host Hysteria2 / TUIC node, or hard-refused | Depends on proxy &amp; user rules | VPN tunnel only |
| **WSL 2 coverage (Windows)** | VirtioProxy policy + Hyper-V firewall guard | Often leaks over NAT | Often requires manual config |
| **LAN isolation** | Blocked by default with explicit allowlist | Exposed by default | Varies |
| **Companion self-hosted panel** | [Mintyx](https://github.com/Link2theWorld/mintyx)'s deployer sets up and pairs the server in one click; manage it in Myntra | Manual subscription | Closed infrastructure |

## Supported links

Add servers by pasting share links in the add sheet, or import a subscription from the Profiles page.

```text
naive+https://user:password@example.com:443#Tokyo
naive+quic://user:password@example.com:443#Tokyo
hysteria2://password@example.com:443#Tokyo-UDP
```

Hysteria2 (`hy2://`, `hysteria2://`), TUIC, VLESS, VMess, Trojan, Shadowsocks, AnyTLS and SOCKS links work too.
Give the NaiveProxy node and its UDP node the same server address and Myntra pairs them automatically.

## FAQ

### How do I stop an AI agent from leaking my real IP?

Run the agent on a computer where Myntra is connected, under a standard user account. Claude Code, Codex, Cursor or a
script can ignore proxy settings, bind the physical adapter or open its own UDP sockets, and the firewall still drops
every packet that does not leave through the tunnel. Keep routing on Global: in China direct mode, the agent's
connections to mainland-China sites go straight out too.

### Does Myntra stop DNS, IPv6 and WebRTC leaks?

Yes. Plain DNS outside the tunnel is blocked and lookups happen on the server, IPv6 is rejected, and WebRTC/STUN goes
through the paired UDP node on the same server or is refused. [How the leak protection works](#how-the-leak-protection-works)
has the details.

### What happens if the connection drops or the core crashes?

The machine stays offline. The kill switch lives in Windows Filtering Platform, pf, or nftables, not in the app, so it
outlives the core and holds from boot until Myntra takes over.

### My computer is offline after removing Myntra

Removing Myntra with strict mode on, or without its uninstaller/package manager (such as deleting the Windows portable
zip or manually deleting files on Linux), leaves its block in place, so nothing but the LAN gets through. Download the
repair tool on another device and run it on this one, or run the Linux emergency repair command:

- **Windows**: download [MyntraRepair-windows-amd64.exe](https://github.com/Link2theWorld/Myntra/releases/download/v2.4.0/MyntraRepair-windows-amd64.exe)
  ([arm64](https://github.com/Link2theWorld/Myntra/releases/download/v2.4.0/MyntraRepair-windows-arm64.exe) on an ARM
  PC), run it and choose Yes at the administrator prompt. If "Windows protected your PC" appears, choose More info,
  then Run anyway.
- **macOS**: download [MyntraRepair-macos.zip](https://github.com/Link2theWorld/Myntra/releases/download/v2.4.0/MyntraRepair-macos.zip),
  unzip it, double-click `MyntraRepair.command` and enter your login password. If macOS will not open it, open
  Terminal, type `sudo sh ` with a trailing space, drag `MyntraRepair.command` into the window, press Return and enter
  your password.
- **Linux (Myntra Concord)**: if the package is still installed, run:

  ```bash
  sudo /usr/libexec/myntra-concord/MyntraConcordHelper --repair
  ```

  If the files were manually deleted, run this emergency repair one-liner to disable the systemd units, remove the
  `inet myntra_killswitch` nftables table, revert `systemd-resolved` DNS, and clear leftover state:

  ```bash
  sudo sh -c 'systemctl disable --now myntra-concord-helper.service myntra-concord-bootguard.service 2>/dev/null; rm -f /etc/systemd/system/myntra-concord-helper.service /etc/systemd/system/myntra-concord-bootguard.service; systemctl daemon-reload 2>/dev/null; nft delete table inet myntra_killswitch 2>/dev/null; resolvectl revert myntra0 2>/dev/null; rm -rf /etc/myntra-concord /var/lib/myntra-concord /run/myntra-concord; true'
  ```

It lifts the block and turns strict mode off. On Windows it also removes a Helper service whose program is gone and
gives WSL back its network settings; on macOS, once the app is gone, it deletes the copy of the core that runs as root.
While Myntra is still installed, turning strict mode off in its settings is all it takes. The source is in
[`core/cmd/repair`](core/cmd/repair).

### Is Myntra a VPN? Do I need my own server?

It is a proxy client that captures all traffic in a TUN, so it covers the whole computer the way a VPN with a kill
switch does. It brings no servers, so you need one of your own. The easiest way is to deploy one with
[Mintyx](https://github.com/Link2theWorld/mintyx), as [Quick start](#quick-start) shows. For NaiveProxy, add a
Hysteria2 or TUIC node on the same host to carry UDP.

### How is Myntra different from other Clash clients?

Myntra is built to keep traffic inside the tunnel. It has no system-proxy mode: TUN and strict routing stay on, the
firewall blocks traffic that escapes the tunnel, and LAN access is blocked by default. NaiveProxy is built in.

## Prohibited use

Myntra is built for one person protecting their privacy on their own computer. The following uses are prohibited:

- Any use in mainland China.
- Mass account registration, account farming or stockpiling, or running account pools.
- Buying, selling, renting or sharing accounts, or reselling or relaying API access.
- Evading a service's bans or anti-abuse measures, including returning with a new account or IP after a ban.
- Fake traffic, fake orders, promotion abuse, credential stuffing, abusive scraping and other automated abuse.
- Fraud, gambling, money laundering, spreading illegal content, and anything else that breaks the law where you are.

The project gives these uses no help of any kind. Issues, pull requests and questions about them are closed without
reply. Myntra will not take features built for scale or many accounts: multiple instances, a separate exit per
process, IP rotation or a command-line version are all declined. Anyone who uses Myntra this way bears the full legal
responsibility; the project and its developers have nothing to do with it.

## Download

### Supported systems

| System | Supported versions | How to install | Updates |
| --- | --- | --- | --- |
| Windows | Windows 10 and later, x64 and ARM64 | Installer or portable zip | x64 keeps updating; ARM64 stays on 3.5.0 |
| macOS | macOS 12 and later, Apple silicon and Intel | DMG | Apple silicon keeps updating; Intel stays on 3.5.0 |
| Linux (deb-based) | Debian 13, Ubuntu 26.04, x86_64 | `.deb` with its own apt repository | Stays on 3.5.0 |
| Linux (rpm-based) | Fedora, x86_64 | `.rpm` with its own dnf repository | Stays on 3.5.0 |
| iOS | iOS 15 and later, iPhone and iPad | No download: build and sign it on a Mac with your own Apple developer account, as [ios/README.md](ios/README.md) explains | Rebuild from source yourself |

iOS gives apps no firewall, so the iOS app has no kill switch and no strict mode; see [Limitations](#limitations).

### Get a release

Get the latest build from [GitHub Releases](https://github.com/Link2theWorld/Myntra/releases/latest).

| Platform | File |
| --- | --- |
| Windows 10 and later, x64 | `Myntra-<version>-windows-amd64-setup.exe`, or the `-portable.zip` |
| macOS 12 and later, Apple silicon | `Myntra-<version>-macos-arm64.dmg` |

The platforms below stay on Myntra Concord 3.5.0 and get no later releases; download them from the
[3.5.0 release page](https://github.com/Link2theWorld/Myntra/releases/tag/concord-v3.5.0). Their in-app updates and the Linux package repositories stay on 3.5.0 too.

| Platform | File |
| --- | --- |
| Windows 10 and later, ARM64 | `Myntra-Concord-3.5.0-windows-arm64-setup.exe`, or the `-portable.zip` |
| macOS 12 and later, Intel | `Myntra-Concord-3.5.0-macos-amd64.dmg` |
| Linux (Fedora, x86_64) | `Myntra-Concord-3.5.0-linux-amd64.rpm` |
| Linux (Debian 13 or Ubuntu 26.04, x86_64) | `Myntra-Concord-3.5.0-linux-amd64.deb` |

Prefer the Windows installer: [Limitations](#limitations) explains what the portable zip gives up. Every release
carries a `SHA256SUMS` file and its signature.

- **macOS:** open the dmg, drag Myntra into Applications and open it from there. Opened straight from the dmg, it
  cannot turn on the kill switch.
- **Windows:** the installer has no Microsoft code signature, so Windows may say "Windows protected your PC". Click
  **More info**, then **Run anyway**.
- **Linux (Fedora, Myntra Concord):** release `.rpm` packages and `dnf` repository metadata are GPG-signed with the
  **Myntra Concord rpm signing** key (fingerprint `E229C704ABB90E2264DB55830AA57416EDF040CF`, public key in
  [`linux/packaging/rpm/myntra-concord-rpm.asc`](linux/packaging/rpm/myntra-concord-rpm.asc) and published at
  `https://link2theworld.github.io/Myntra/rpm/myntra-concord-rpm.asc`), and covered by
  `Myntra-Concord-<version>-SHA256SUMS` and `SHA256SUMS.sig`. Import the key and install the `.rpm` with `dnf`:

  ```bash
  sudo rpm --import https://link2theworld.github.io/Myntra/rpm/myntra-concord-rpm.asc
  sudo dnf install ./Myntra-Concord-<version>-linux-amd64.rpm
  ```

  Installing the package configures `/etc/yum.repos.d/myntra-concord.repo` (`rpm/stable/` and `rpm/pre/` on GitHub
  Pages, with `gpgcheck=1` and `repo_gpgcheck=1`), so future updates arrive via `sudo dnf upgrade`, GNOME Software, or
  Myntra Concord's Helper-assisted in-app updater. On first launch, approve the administrator (polkit) prompt to
  register the Helper service and nftables kill switch. To uninstall cleanly (removing the systemd units,
  `inet myntra_killswitch` table, and `resolvectl` DNS rules):

  ```bash
  sudo dnf remove myntra-concord
  ```

- **Linux (Debian 13, Ubuntu 26.04, Myntra Concord):** only these two releases are supported. Install the downloaded
  `.deb` with `apt`:

  ```bash
  sudo apt install ./Myntra-Concord-<version>-linux-amd64.deb
  ```

  Installing the package adds `/etc/apt/sources.list.d/myntra-concord.sources` and the public key
  `/usr/share/keyrings/myntra-concord.asc` for the `deb/stable/` and `deb/pre/` repositories on GitHub Pages, signed with
  the same **Myntra Concord rpm signing** key (fingerprint `E229C704ABB90E2264DB55830AA57416EDF040CF`), so future updates
  arrive via `sudo apt update && sudo apt upgrade`, the system's software updater, or Myntra Concord's Helper-assisted
  in-app updater. The `.deb` file itself carries no GPG signature: check a download against
  `Myntra-Concord-<version>-SHA256SUMS` and `SHA256SUMS.sig`. The package depends on `systemd-resolved`, which Ubuntu
  already runs; Debian 13 does not install it by default, so `apt` adds it and it takes over `/etc/resolv.conf`. On first
  launch, approve the administrator (polkit) prompt to register the Helper service and nftables kill switch. To
  uninstall cleanly, also removing the repository configuration:

  ```bash
  sudo apt purge myntra-concord
  ```

- **iOS:** there is no download, because the App Store lists VPN apps only from organizations. To use Myntra on an
  iPhone or iPad, build and sign it yourself with a Mac and a paid Apple developer account, as
  [ios/README.md](ios/README.md) explains. The iOS app has no kill switch; see [Limitations](#limitations).

## Build from source

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50, [Go](https://go.dev/dl/) 1.27 and
[Rust](https://rustup.rs/) installed through rustup. Each platform builds on its own host.

```bash
git clone --recursive https://github.com/Link2theWorld/Myntra.git
cd Myntra
flutter pub get
dart tool/package.dart                    # installer and portable zip on Windows, dmg on macOS
dart tool/package.dart --targets=zip      # Windows portable zip only, no Inno Setup needed
```

Packages land in `dist/`. The Go core, the NaiveProxy library and the Rust helper are compiled as part of the Flutter
build. The Windows installer needs [Inno Setup](https://jrsoftware.org/isinfo.php) 6; macOS needs Xcode and Node.js.

There is no iOS download: the App Store lists VPN apps only from organizations. [ios/README.md](ios/README.md) explains
how to build the iOS app and sign it with your own Apple developer account.

## Limitations

- The firewall rules need administrator rights to install, and a process with the same rights can remove them. Run
  agents and untrusted tools as a standard user.
- On macOS the pf rules let connections owned by root pass, because the core runs as root. A program running as root
  can therefore bypass the kill switch.
- On macOS the kill switch needs an administrator account and the app in Applications, not run from its disk image.
- The core takes commands only from the Myntra app installed beside it, or on macOS the app its administrator copy
  was installed from, which it recognises by its file, so that check is only as strong as the permissions on the app's
  files. The Windows portable zip, a folder you can write to, and
  the macOS app, which updates itself in place, leave those files to you. On Windows those files include the helper,
  a service Windows starts as SYSTEM at every boot, so any program running as you, even as a standard user, can gain
  SYSTEM rights through them. The helper refuses to become that service from a folder other accounts can change too,
  such as a folder made at the root of a drive, so TUN cannot be authorized from there. Install to Program Files when
  that matters, and do not run the portable zip on the same
  computer: approving its administrator prompt switches the helper service to the copy in the zip's folder. Even in
  Program Files, the check sees which program is asking, not what code runs inside it, so a program running as you can
  still run its own code inside Myntra and command the core, which has administrator rights, from there. On macOS no
  install location makes the check hold against a program running as you.
- iOS gives apps no firewall, so the iOS app has no kill switch and no strict mode: traffic goes through the tunnel
  while connected and straight out while disconnected. [The iOS notes](ios/README.md#how-ios-differs) list the other
  differences.
- In China direct mode, mainland-China destinations see your real IP by design. Use Global mode when that matters.
- Without strict mode, disconnecting, quitting, or starting Myntra without auto-connect lets traffic out directly until
  the next restart, with no administrator prompt. A program that can click Myntra's own buttons can do the same.
- Strict mode, on Windows installs, macOS, and Linux (Myntra Concord), closes that. While it is on, nothing goes out until Myntra connects, not
  the core's own connections either, so subscriptions, updates and speed tests wait for a connection. Letting traffic
  out directly asks for an administrator and lasts until Myntra connects or starts again, or the computer restarts.
  Turning strict mode on asks for nobody, so a program can turn it on and leave the machine offline. The Windows
  prompt names only MyntraCore: decline an administrator prompt you did not start yourself.
- Servers, profiles and the LAN allowlist are yours to edit, so an agent running as you can edit them too: it can add
  a server it controls, which then sees your real IP, or allow your router, which tells any program your public IP
  over UPnP or NAT-PMP. Strict mode keeps the LAN allowlist to the networks it was turned on with.
- Connections accepted from outside, and their replies, are not blocked. Health checks of a group's `DIRECT` members,
  and geodata downloads the core makes before the tunnel is up, go out directly.
- **Linux packaging scope:** Linux stays on **Myntra Concord** 3.5.0 and gets no later releases. It ships for `x86_64` only: a GPG-signed `.rpm`
  for Fedora (`Myntra-Concord-<version>-linux-amd64.rpm`, signing fingerprint `E229C704ABB90E2264DB55830AA57416EDF040CF`)
  and a `.deb` for Debian 13 and Ubuntu 26.04 only (`Myntra-Concord-<version>-linux-amd64.deb`); AppImage and `arm64`
  packages are not provided. AppImage is excluded because its FUSE mount sets
  `nosuid` and lives in a user-writable archive, so it cannot safely install or run the privileged Helper.
- **Linux firewall reload window:** operations that flush or replace the kernel's nftables ruleset
  (`firewall-cmd --reload`, `systemctl restart nftables`, or `nft flush ruleset`) temporarily clear Myntra's
  `inet myntra_killswitch` table. The Helper monitors for table removal and automatically re-applies the rules, but a
  brief race window exists between the flush and re-application during which packets could leave directly if the tunnel
  is down. Any process with root privileges can also alter or delete the nftables table.
- **GNOME without AppIndicator:** on GNOME desktops without an AppIndicator/StatusNotifier shell extension, such as Fedora
  Workstation and Debian 13 (Ubuntu ships one), the system tray icon is not visible. Closing the window hides it to the
  background; re-launch **Myntra Concord** from the application launcher (or run `myntra-concord`) to bring the window
  back.
- **Linux updates:** RPM installs with the privileged Helper active support in-app updates and rollbacks: the Helper
  verifies both `SHA256SUMS`/`.sig` and the pinned RPM GPG signature (`E229C704ABB90E2264DB55830AA57416EDF040CF`) before
  applying the local `.rpm` through `dnf` (working even while the kill switch is active). Updates are also published to
  the signed GitHub Pages `dnf` repository configured by `/etc/yum.repos.d/myntra-concord.repo` (`rpm/stable/` and
  `rpm/pre/`). For `.deb` installs, the Helper verifies `SHA256SUMS`/`.sig` and the package's name, architecture and
  version, then installs the local `.deb` with `apt-get` (also while the kill switch is active, waiting while Ubuntu's
  unattended upgrades hold the package lock); `apt upgrade` updates from `deb/stable/` and `deb/pre/` as well. Without an
  active Helper, the updater falls back to opening the release download page. With Linux kept on 3.5.0, none of these
  paths has a newer version to install until Linux releases resume.
- **Linux uninstall and manual deletion:** removing the package with `sudo dnf remove myntra-concord` or `sudo apt purge myntra-concord` lifts the kill
  switch, removes the `myntra-concord-helper.service` and `myntra-concord-bootguard.service` units, deletes the
  `inet myntra_killswitch` table, and reverts `resolvectl` DNS on `myntra0`. If files are deleted manually while strict
  mode is on, use the Linux emergency repair command in the [FAQ](#my-computer-is-offline-after-removing-myntra) to
  restore network access.
- Windows Sandbox, Hyper-V VMs on the Default Switch and bridged VMware or VirtualBox guests are not covered.
- The Windows uninstaller removes the helper service, lifts the block, turns strict mode off, and, where it can, gives
  WSL back the policies and Hyper-V firewall settings it had before Myntra, except those an administrator has changed
  since. Removing Myntra without it, the only way to remove the portable zip, leaves all of these in place; to undo
  them, run as an administrator `MyntraHelperService.exe uninstall`, then `MyntraCore.exe --release-kill-switch`,
  which turns strict mode off too, and then `MyntraCore.exe --remove-wsl-guard`. Downgrading to a version without the
  WSL guard leaves the WSL policies and firewall settings, which the older version cannot undo: run, as an
  administrator, `MyntraCore.exe --remove-wsl-guard` from a version that has the guard, its portable zip for example.
  On macOS, turn strict mode off before deleting the app, or run its `MyntraCore --release-kill-switch` with `sudo`.
  Deleting the app leaves the copy of the core that runs as root in `/Library/Application Support/Myntra/Core`, and a
  program an administrator account puts where the app was can command that copy, so delete it with the app:
  `sudo rm -rf "/Library/Application Support/Myntra/Core"`. If the app is already gone and the machine is offline,
  the repair tool in the FAQ does all of this on either system.

## Acknowledgements

Thanks to the [FlClash](https://github.com/chen08209/FlClash) contributors for the original GPL-3.0 code, to
[Concord](https://github.com/concord-net/concord) for the desktop proxy core, and to
[mihomo](https://github.com/MetaCubeX/mihomo) for the core of the iOS app and earlier desktop versions.
NaiveProxy support comes from [NaiveProxy](https://github.com/klzgrad/naiveproxy) and
[cronet-go](https://github.com/SagerNet/cronet-go).

## License

Myntra is released under the [GPL-3.0 license](LICENSE).

## 联系 · Contact

问题和建议请提 [Issue](https://github.com/Link2theWorld/Myntra/issues)，也欢迎 Pull Request；其他事情请发邮件到 [i@fand.dev](mailto:i@fand.dev)。

Questions and suggestions: open an [issue](https://github.com/Link2theWorld/Myntra/issues); pull requests are welcome. Anything else: [i@fand.dev](mailto:i@fand.dev).
