<div align="center">

<img src="assets/images/icon.png" alt="Myntra — 防 IP 泄露的 NaiveProxy 桌面客户端图标" width="88">

# Myntra

***万流归途。***

**防 IP 泄露的代理软件（NaiveProxy 客户端），支持 Windows、macOS、Linux（deb 系和 rpm 系）和 iOS（需要自己编译），见[支持的系统](#支持的系统)。** 强制全局隧道与操作系统级防火墙断网保护——连接期间，所有流量要么走隧道，要么不出去，不守规矩的程序和 AI 助手都没法绕开它暴露你的真实 IP。它管不到的情况见[局限](#局限)。

**禁止在中国大陆使用，禁止用于任何黑灰产。** 详见[禁止用途](#禁止用途)。

[![Latest Release](https://img.shields.io/github/v/release/Link2theWorld/Myntra?style=flat-square&color=7C6AF6)](https://github.com/Link2theWorld/Myntra/releases/latest)
[![License](https://img.shields.io/github/license/Link2theWorld/Myntra?style=flat-square)](LICENSE)
[![Platforms](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux%20%7C%20iOS-555?style=flat-square)](#支持的系统)
[![Core](https://img.shields.io/badge/core-Concord-555?style=flat-square)](https://github.com/concord-net/concord)
[![GitHub Stars](https://img.shields.io/github/stars/Link2theWorld/Myntra?style=flat-square&color=E55A8E)](https://github.com/Link2theWorld/Myntra/stargazers)

[English](README.md) · **简体中文**

[为什么做 Myntra](#为什么做-myntra) · [快速开始](#快速开始) · [功能](#功能) · [防泄露原理](#防泄露是怎么做到的) · [与其他客户端对比](#与其他客户端有何不同) · [常见问题](#常见问题) · [下载](#下载) · [Mintyx 服务端](https://github.com/Link2theWorld/mintyx)

</div>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="snapshots/myntra-home-dark.png">
    <img alt="Myntra 首页：世界地图上从本机经东京、新加坡到伦敦的线路，下面是连接按钮、出口 IP、网速、分流和严格模式开关，以及一排服务器国旗" src="snapshots/myntra-home.png" width="80%">
  </picture>
</p>

## 为什么做 Myntra

系统代理只对愿意遵守它的程序生效。普通的 TUN 客户端也会漏：程序直接绑定物理网卡、解析器去问运营商的 DNS、
走 IPv6，或者用 UDP 发 WebRTC / STUN 请求，任何一条都能暴露本机的真实 IP。

Myntra 面向那些没法逐个信任进程的机器，比如跑着 AI 编程 Agent、脚本和各种自动化工具的电脑。它不指望程序配合，
而是直接锁住网络：不经隧道的流量，由操作系统防火墙拦下。

## 快速开始

还没有服务器也能从零开始，全程不用敲命令。服务器用同一作者的 [Mintyx](https://github.com/Link2theWorld/mintyx)
部署，它会把服务器直接配对到这台电脑上的 Myntra。

1. **买一台海外 VPS。** 系统选 64 位的 Debian 12 或 Ubuntu 24.04，其他使用 systemd 的 64 位 Linux 也可以。
   买好后记下服务商给的 IP、SSH 端口（通常是 22）和 root 密码。
2. **先装好 Myntra，打开一次。** 安装方法见[下载](#下载)。第一次打开时按系统提示完成管理员授权，这一步是在装断网保护。
   先装 Myntra 再部署，部署器才能把服务器直接加进来。
3. **在同一台电脑上运行 Mintyx 部署器。** 按 [Mintyx 的说明](https://github.com/Link2theWorld/mintyx/blob/main/README.zh-CN.md#开始用)
   下载并打开 `mintyx-deploy`，填入 IP、端口和密码，点「连接」。「选择客户端」保持默认的 Myntra，选好服务器所在地区，
   点「开始部署」。几分钟后页面显示「已添加到本机 Myntra」，服务器和它的线路就都在 Myntra 里了。
   页面上的面板管理员密码只显示这一次，请先存好。
4. **连接。** 回到 Myntra 首页，点中间的圆形大按钮。地图上的线路动起来、线上的锁合上，出口 IP 是服务器的 IP，
   就可以用了。

以后在「订阅」→「服务器」里管理这台服务器，比如看它是否正常、给家人的设备加访客，不用再打开部署器。

部署器建的是一条 VLESS + REALITY 线路，不需要域名和证书，UDP 也由它自己承载，大多数人用它就够了。
想用 NaiveProxy 的话，准备一个解析到这台服务器的域名（不要开 Cloudflare 一类的 CDN 代理），部署时填进部署器的
「域名（可选）」。部署器会再建一条 NaiveProxy 线路和一条同域名的 Hysteria2 线路承载 UDP，一起加进 Myntra；证书由面板向
Let's Encrypt 自动申请，到期前自动续签，不用自己准备证书文件。云服务商的控制台里如果有安全组，要放行 TCP 80
和部署器结果页上写的两个端口。

已经部署过的服务器（面板要是 Mintyx v0.8.0 或更新的版本），在「订阅」→「服务器」→「线路」里点「新建线路」，
建一条 NaiveProxy 线路和一条同域名的 Hysteria2 线路，「证书」都选「自动申请」。建好后点一下出现的提示，
就能在这台电脑上使用这条线路。

### 遇到问题

- **部署器说这台电脑上没有安装 Myntra，或者配对超时。** 装好 Myntra 并打开它，再点部署器页面上的「重试配对」。
- **连接后打不开网页。** 服务商控制台里如果有「安全组」或「防火墙」，要在那里放行部署器页面上写的 TCP 端口。
- **打印机、NAS、投屏用不了。** 局域网默认被拦，到「设置」→「常规」的局域网白名单里添加这些设备，见[功能](#功能)。
- **全局模式下国内网站打不开。** 服务器开着「拦截发往中国大陆的流量」，早先用 Mintyx 部署的服务器默认就开着。
  想让国内网站也走服务器、不暴露真实 IP，就在这台服务器的「管理」→「面板设置」里，关掉「流量规则」下的这一项。
  流量经过中转时，路上每台 Mintyx 服务器都要关。切到「国内直连」也能打开，但国内网站会看到你的真实 IP，
  电脑上的 AI Agent 访问它们时也一样。
- **服务器显示「需要重新配对」。** 打开部署器，用 Myntra 里显示的地址和 SSH 端口连上这台服务器，客户端选 Myntra，
  勾上「只重新配对」，再点「开始部署」。面板的账号、线路和访客都不会被改动，只会重新配对到 Myntra。

## 功能

- **NaiveProxy 客户端。** 通过 HTTPS（HTTP/2）或 QUIC 连接 NaiveProxy 服务端，底层是经
  [cronet-go](https://github.com/SagerNet/cronet-go) 调用的 Chromium 网络栈，流量特征和浏览器一致。
- **防火墙级断网保护（Kill Switch）。** Windows 用 WFP，macOS 用 pf，Linux（Myntra Concord）用
  nftables，拦截 TUN 之外的一切流量（在 Linux 上同时拦截容器和虚拟机的转发流量）。从开机起一直拦到
  Myntra 接手，核心崩溃时拦截照样生效。断开连接或退出会放行到下次重启；暂停保护会彻底撤掉拦截，需要管理员授权。
  除了暂停保护，断开连接或核心没有管理员权限时，首页和托盘图标都会显示红色警告。
  在首页或「设置」→「常规」打开严格模式后，只要 Myntra 没连接就一直拦着，这时只有管理员能放行直连或关掉严格模式。
- **局域网默认也拦。** 路由器后台、NAS、打印机、投屏都会被拦下。要用的设备在「设置」→「常规」的局域网白名单里添加。
  要搜到投屏、AirPlay 设备和打印机，还得加 224.0.0.251 和 239.255.255.250，AirDrop 要加 fe80::/10。
- **Windows 上的 WSL 2 也受保护。** 用机器策略把 WSL 2 固定为 VirtioProxy 联网，Linux 程序的连接由 Windows 代发，
  受同样的拦截（WSL 里 ping 不通）；仍以 NAT 启动的 WSL 虚拟机由 Hyper-V 防火墙拦下。装的 WSL 太旧、两样都管不住时，
  Myntra 会提示，运行 `wsl --update` 更新即可。
- **强制 TUN 模式和严格路由。** 没有只开系统代理的退路。
- **禁用 IPv6。** 不给流量留 IPv6 这条出口。
- **DNS 在服务端解析。** 查询进隧道；TCP 连接把域名交给服务端解析，隧道外的 53 端口 DNS 一律拦截。
- **WebRTC 不泄露。** NaiveProxy 不支持 UDP，Myntra 会把 UDP（QUIC、WebRTC、游戏）交给同一台服务器上的
  Hysteria2、TUIC 或 Hysteria 节点，出口 IP 一致。没有这样的节点时，UDP 直接拒绝，绝不直连。
- **一个开关切两种分流。** 全局（默认）全部走服务器；国内直连让中国大陆的目标（包括微信在海外连的腾讯服务器）直接访问，
  其余走服务器。全局模式下国内网站打不开，多半是服务器拦截了国内网站（很多服务端会拦 `geosite:cn`，
  早先部署的 Mintyx 也默认拦），在服务器上关掉这项拦截即可，见[遇到问题](#遇到问题)。跑 AI Agent 的电脑请用全局模式。
- **一眼看懂的首页。** 世界地图画出流量从这台电脑到出口的线路。链式代理（`dialer-proxy`）的每一跳都画出来，连上后线路会流动。
  下面一个大按钮负责连接和断开，旁边是出口 IP、网速、分流开关和严格模式开关。每台服务器是一面国旗，点一下就换过去，
  也能换协议。粘贴分享链接就能添加服务器。
- **我的指纹（Windows、macOS）。** 看看网站和程序能从这台电脑读到什么，和出口对不对得上。一键把系统的时区、语言和地区
  改成出口所在地的，或者改成你选的角色的。浏览器检测用的页面由本机提供，只读取，不改动浏览器报出去的内容。
- **在 Myntra 里管理自己的服务器。** 用 [Mintyx](https://github.com/Link2theWorld/mintyx) 部署并配对的服务器出现在
  「订阅」→「服务器」里。概览告诉你服务器是否正常、哪里要修，线路、访客、出口和分流、应用、攻击记录和日志也都在这里管，
  不用另开浏览器。窗口够宽时，每台服务器是一张像 macOS 的桌面，各项功能和服务器上的应用各开一个窗口，活动监视器画出
  CPU、内存、磁盘和网络的用量；服务器是 Mintyx v0.9.1 或更新的版本时，还能在桌面上开终端，点图标打开装好的软件。
  Mac 上可以改用登录钥匙和 Touch ID 登录面板；备份可以带上服务器配对，用备份密码加密，恢复时也可以只恢复服务器。

## 防泄露是怎么做到的

| 程序可能尝试的路径 | Myntra 的处理 |
| --- | --- |
| 无视系统代理 | 所有流量都被 TUN 接管，严格路由保证 TUN 说了算。 |
| 绑定物理网卡或开原始套接字 | 不从 TUN 出去的包都被防火墙拦下。 |
| 去问运营商的 DNS | 隧道外的 53 端口被拦截。TUN 用 fake-ip 应答，真正的解析在服务端完成，或经隧道内的 DoH 完成。 |
| IPv6 | 拒绝。 |
| WebRTC、STUN 等 UDP | 交给同一服务器上配对的 UDP 节点，否则拒绝。 |
| 核心崩溃 | 防火墙规则比核心活得久，机器保持断网，不会裸奔。 |

仍允许在隧道外通行的只有：本机回环、DHCP 和邻居发现、局域网白名单里的设备，以及核心自己的连接（连服务器的，
和[局限](#局限)里列出的几种）。

## 支持的链接

在添加服务器的面板里粘贴分享链接，或者在「订阅」页导入订阅。

```text
naive+https://user:password@example.com:443#东京
naive+quic://user:password@example.com:443#东京
hysteria2://password@example.com:443#东京-UDP
```

Hysteria2（`hy2://`、`hysteria2://`）、TUIC、VLESS、VMess、Trojan、Shadowsocks、AnyTLS 和 SOCKS 链接也都能用。
NaiveProxy 节点和它的 UDP 节点填同一个服务器地址，Myntra 会自动配对。

## 常见问题

### 怎么防止 AI Agent 泄露我的真实 IP？

在连着 Myntra 的电脑上、用标准用户账户运行 Agent。Claude Code、Codex、Cursor 或者脚本就算无视代理设置、绑定物理网卡、
自己开 UDP 套接字，不走隧道的包照样被防火墙丢掉。分流要用全局模式：国内直连模式下，Agent 访问中国大陆的网站时也是直连。

### Myntra 能防 DNS 泄露、IPv6 泄露和 WebRTC 泄露吗？

能。隧道外的明文 DNS 被拦截，解析在服务端完成；IPv6 直接拒绝；WebRTC / STUN 走同一服务器上配对的 UDP 节点，
没有就拒绝。细节见[防泄露是怎么做到的](#防泄露是怎么做到的)。

### 断线或者核心崩溃了会怎样？

机器保持断网。断网保护做在 Windows 筛选平台（WFP）、pf 或 nftables 里，不在 App 里，所以核心崩了它还在，从开机一直守到
Myntra 接手。

### 删了 Myntra 之后电脑上不了网怎么办？

开着严格模式就删了 Myntra，或者没有通过卸载程序 / 包管理器直接删了文件（Windows 便携版只能这么删，或 Linux 上手动删除了文件），断网拦截会留在电脑上，
只剩局域网能用。Windows 和 macOS 用另一台设备下载修复工具拷过去运行，Linux 直接在终端运行应急修复命令：

- **Windows**：下载 [MyntraRepair-windows-amd64.exe](https://github.com/Link2theWorld/Myntra/releases/download/v2.4.0/MyntraRepair-windows-amd64.exe)
  （ARM 电脑用 [arm64 版](https://github.com/Link2theWorld/Myntra/releases/download/v2.4.0/MyntraRepair-windows-arm64.exe)），
  双击运行，在管理员提示里点“是”。弹出“Windows 已保护你的电脑”的话，点“更多信息”→“仍要运行”。
- **macOS**：下载 [MyntraRepair-macos.zip](https://github.com/Link2theWorld/Myntra/releases/download/v2.4.0/MyntraRepair-macos.zip)，
  解压后双击 `MyntraRepair.command`，输入开机密码。系统说打不开的话，打开“终端”，输入 `sudo sh `（末尾有空格），把
  `MyntraRepair.command` 拖进窗口，按回车，再输入开机密码。
- **Linux（Myntra Concord）**：软件还装着时运行：

  ```bash
  sudo /usr/libexec/myntra-concord/MyntraConcordHelper --repair
  ```

  如果文件已经被手动删掉，运行下面这条一行应急修复命令，停用并删除 systemd 服务、清除 `inet myntra_killswitch`
  nftables 表、还原 `systemd-resolved` DNS 并清理残留状态：

  ```bash
  sudo sh -c 'systemctl disable --now myntra-concord-helper.service myntra-concord-bootguard.service 2>/dev/null; rm -f /etc/systemd/system/myntra-concord-helper.service /etc/systemd/system/myntra-concord-bootguard.service; systemctl daemon-reload 2>/dev/null; nft delete table inet myntra_killswitch 2>/dev/null; resolvectl revert myntra0 2>/dev/null; rm -rf /etc/myntra-concord /var/lib/myntra-concord /run/myntra-concord; true'
  ```

它会撤掉拦截、关掉严格模式；在 Windows 上还会删掉程序已经不在的 Helper 服务、还原 WSL 的网络设置，在 macOS 上应用
已经删掉时，还会删掉留下的、以 root 运行的核心副本。Myntra 还装着的话，在它的设置里关掉严格模式就行，用不着修复
工具。源码在 [`core/cmd/repair`](core/cmd/repair)。

### Myntra 是 VPN 吗？需要自己的服务器吗？

它是代理客户端，用 TUN 接管全部流量，效果上相当于带断网保护的全局 VPN。它不提供服务器，需要你自己有一台。
最省事的办法是用 [Mintyx](https://github.com/Link2theWorld/mintyx) 部署，见[快速开始](#快速开始)。用 NaiveProxy 的话，
最好在同一台机器上再开一个 Hysteria2 或 TUIC 节点承载 UDP。

### Myntra 和其他 Clash 客户端有什么不同？

Myntra 专注于把流量留在隧道内。它不提供系统代理模式：TUN 和严格路由始终开启，防火墙拦截绕过隧道的流量，
默认禁止访问局域网，并内置 NaiveProxy 支持。

## 与其他客户端有何不同

| 防护维度 | Myntra | 普通 Clash 客户端 | 常见商业 VPN |
| --- | --- | --- | --- |
| **防火墙级断网保护** | Windows WFP / macOS pf / Linux nftables，核心崩溃或开机前仍生效 | 通常仅靠 TUN 路由，程序绑物理网卡可绕过 | 随厂商实现不一 |
| **NaiveProxy（Chromium 栈）** | 内置 `cronet-go`（HTTP/2 &amp; QUIC） | 通常不内置 | 极少支持 |
| **WebRTC / UDP 防泄露** | 同服务器 Hysteria2 / TUIC 配对承载，无节点则直接拒绝 | 依赖规则与协议配置 | 仅走 VPN 通道 |
| **Windows WSL 2 防护** | 固定 VirtioProxy 策略 + Hyper-V 防火墙拦截 | NAT 模式下容易泄露 | 常需手工配置 |
| **局域网隔离** | 默认拦截，按需加入白名单 | 默认放行 | 实现不一 |
| **配套自建服务端** | [Mintyx](https://github.com/Link2theWorld/mintyx) 部署器一键部署并自动配对，在 Myntra 里管理 | 手动导入订阅 | 封闭服务器 |

## 禁止用途

Myntra 只为个人在自己的电脑上保护隐私而做。以下用途一律禁止：

- 在中国大陆使用。
- 批量注册、养号、囤号，或运营号池。
- 买卖、出租、共享账号，或者转售、中转 API。
- 规避服务商的封禁或风控，包括被封之后换号、换 IP 继续使用。
- 刷量、刷单、薅羊毛、撞库、恶意爬取等自动化滥用。
- 诈骗、赌博、洗钱、传播违法信息，以及其他违反当地法律的活动。

对这些用途，本项目不提供任何帮助。相关的 Issue、Pull Request 和咨询一律直接关闭，不作回复。Myntra 也不会为批量和多账号做任何功能：多开、按进程分配不同出口、IP 轮换、命令行版，这类需求一概不接受。把 Myntra 用于上述用途的人，自行承担全部法律责任，与本项目和开发者无关。

## 下载

### 支持的系统

| 系统 | 支持的版本 | 怎么装 | 更新 |
| --- | --- | --- | --- |
| Windows | Windows 10 及以上，x64 和 ARM64 | 安装包或便携版 | x64 持续更新；ARM64 停在 3.5.0 |
| macOS | macOS 12 及以上，Apple 芯片和 Intel | dmg | Apple 芯片持续更新；Intel 停在 3.5.0 |
| Linux（deb 系） | Debian 13、Ubuntu 26.04，x86_64 | `.deb`，自带 apt 软件源 | 停在 3.5.0 |
| Linux（rpm 系） | Fedora，x86_64 | `.rpm`，自带 dnf 软件源 | 停在 3.5.0 |
| iOS | iOS 15 及以上，iPhone 和 iPad | 不提供安装包，用 Mac 和自己的 Apple 开发者账号编译签名，见 [ios/README_zh_CN.md](ios/README_zh_CN.md) | 自己从源码重新编译 |

iOS 系统不给应用防火墙，所以 iOS 版没有断网保护和严格模式，见[局限](#局限)。

### 下载安装包

到 [GitHub Releases](https://github.com/Link2theWorld/Myntra/releases/latest) 下载最新版本。

| 平台 | 文件 |
| --- | --- |
| Windows 10 及以上，x64 | `Myntra-<版本>-windows-amd64-setup.exe`，或 `-portable.zip` 便携版 |
| macOS 12 及以上，Apple 芯片 | `Myntra-<版本>-macos-arm64.dmg` |

下面这些平台停在 Myntra Concord 3.5.0，之后的版本不再提供，请到 [3.5.0 的发布页](https://github.com/Link2theWorld/Myntra/releases/tag/concord-v3.5.0) 下载。
它们的应用内更新和 Linux 软件源也停在 3.5.0。

| 平台 | 文件 |
| --- | --- |
| Windows 10 及以上，ARM64 | `Myntra-Concord-3.5.0-windows-arm64-setup.exe`，或 `-portable.zip` 便携版 |
| macOS 12 及以上，Intel | `Myntra-Concord-3.5.0-macos-amd64.dmg` |
| Linux（Fedora，x86_64） | `Myntra-Concord-3.5.0-linux-amd64.rpm` |
| Linux（Debian 13 或 Ubuntu 26.04，x86_64） | `Myntra-Concord-3.5.0-linux-amd64.deb` |

Windows 优先用安装包，便携版少了哪些保护见[局限](#局限)。每个版本都附带 `SHA256SUMS` 文件和它的签名。

- **macOS：** 打开 dmg，把 Myntra 拖进「应用程序」，再从「应用程序」里打开。直接在 dmg 里打开的话，断网保护不会生效。
- **Windows：** 安装包没有微软的代码签名，系统可能提示「Windows 已保护你的电脑」。点「更多信息」，再点「仍要运行」。
- **Linux（Fedora，Myntra Concord）：** 正式发布的 `.rpm` 包与 `dnf` 软件源元数据均使用 **Myntra Concord rpm signing**
  GPG 密钥签名（指纹 `E229C704ABB90E2264DB55830AA57416EDF040CF`，公钥位于仓库
  [`linux/packaging/rpm/myntra-concord-rpm.asc`](linux/packaging/rpm/myntra-concord-rpm.asc) 与
  `https://link2theworld.github.io/Myntra/rpm/myntra-concord-rpm.asc`），同时附带
  `Myntra-Concord-<版本>-SHA256SUMS` 和 `SHA256SUMS.sig`。导入公钥并用 `dnf` 安装：

  ```bash
  sudo rpm --import https://link2theworld.github.io/Myntra/rpm/myntra-concord-rpm.asc
  sudo dnf install ./Myntra-Concord-<版本>-linux-amd64.rpm
  ```

  安装后会自动写入 `/etc/yum.repos.d/myntra-concord.repo`（指向 GitHub Pages 上的签名软件源 `rpm/stable/` 与
  `rpm/pre/`，启用 `gpgcheck=1` 和 `repo_gpgcheck=1`），之后可通过 `sudo dnf upgrade`、GNOME 软件中心或
  Myntra Concord 的 Helper 应用内更新自动升级。首次启动时按 polkit 提示完成管理员授权，以注册 Helper 服务并启用
  nftables 断网保护。干净卸载（自动撤掉断网保护、移除 systemd 单元、删除 `inet myntra_killswitch` 表并还原
  `resolvectl` DNS）：

  ```bash
  sudo dnf remove myntra-concord
  ```

- **Linux（Debian 13、Ubuntu 26.04，Myntra Concord）：** 只支持这两个版本。用 `apt` 安装下载的 `.deb`：

  ```bash
  sudo apt install ./Myntra-Concord-<版本>-linux-amd64.deb
  ```

  安装后会自动写入 `/etc/apt/sources.list.d/myntra-concord.sources` 和公钥 `/usr/share/keyrings/myntra-concord.asc`，
  指向 GitHub Pages 上的软件源 `deb/stable/` 与 `deb/pre/`。软件源用上面同一把 **Myntra Concord rpm signing** 密钥签名
  （指纹 `E229C704ABB90E2264DB55830AA57416EDF040CF`），之后可通过 `sudo apt update && sudo apt upgrade`、系统的软件更新器或
  Myntra Concord 的 Helper 应用内更新升级。`.deb` 文件本身不带 GPG 签名，下载后可以用 `Myntra-Concord-<版本>-SHA256SUMS`
  和 `SHA256SUMS.sig` 核对。依赖里有 `systemd-resolved`：Ubuntu 默认就装着；Debian 13 默认没有，安装时会一并装上，
  它会接管 `/etc/resolv.conf`。首次启动时按 polkit 提示完成管理员授权，以注册 Helper 服务并启用 nftables 断网保护。
  干净卸载（撤掉断网保护和 Helper 服务，同时删掉软件源配置）：

  ```bash
  sudo apt purge myntra-concord
  ```

- **iOS：** 不提供安装包，App Store 只允许机构上架 VPN 应用。要在 iPhone 或 iPad 上用，需要一台 Mac 和付费的 Apple
  开发者账号，自己构建、签名，步骤见 [ios/README_zh_CN.md](ios/README_zh_CN.md)。iOS 版没有断网保护，见[局限](#局限)。

## 从源码构建

需要 [Flutter](https://docs.flutter.dev/get-started/install) 3.50、[Go](https://go.dev/dl/) 1.27，以及通过 rustup
安装的 [Rust](https://rustup.rs/)。每个平台都在对应系统上构建。

```bash
git clone --recursive https://github.com/Link2theWorld/Myntra.git
cd Myntra
flutter pub get
dart tool/package.dart                    # Windows 出安装包和便携版，macOS 出 dmg
dart tool/package.dart --targets=zip      # 只出 Windows 便携版，不需要 Inno Setup
```

产物在 `dist/` 目录。Go 核心、NaiveProxy 库和 Rust Helper 会在 Flutter 构建时一起编译。Windows 安装包需要
[Inno Setup](https://jrsoftware.org/isinfo.php) 6；macOS 需要 Xcode 和 Node.js。

iOS 版不提供下载：App Store 只允许机构上架 VPN 应用。[ios/README_zh_CN.md](ios/README_zh_CN.md) 说明了怎样自己构建
iOS 版，并用自己的 Apple 开发者账号签名。

## 局限

- 安装防火墙规则需要管理员权限，拥有同样权限的进程也能删掉它们。请用普通用户身份运行 Agent 和不可信的工具。
- macOS 上的 pf 规则会放行 root 拥有的连接，因为核心以 root 运行。所以以 root 运行的程序能绕过断网保护。
- macOS 上的断网保护需要管理员账户，而且应用要放在「应用程序」里运行，不能直接从安装包镜像里打开。
- 核心只听装在它旁边的 Myntra 应用的指令（macOS 上是安装它那份管理员副本的应用），靠文件认出这个应用，所以这道检查只和应用文件的权限一样牢。Windows 便携版
  zip、装在你自己能写的目录，以及会原地自我更新的 macOS 应用，这些文件你自己就能改。Windows 上这些文件还包括
  Helper，它是每次开机都以 SYSTEM 身份启动的服务，所以以你的身份运行的程序，哪怕是普通用户，也能借这些文件拿到
  SYSTEM 权限。其他账户也能改动的目录（比如在磁盘根目录下新建的文件夹），Helper 不会从那里注册成服务，所以在那里
  无法授权 TUN。在意这点的话，Windows 上请装到 Program Files，并且别在同一台电脑上运行便携版：批准它的管理员提示后，
  Helper 服务就会改用便携版目录里的那一份。即便装在 Program Files，这道检查也只认得发指令的是哪个程序，认不出程序里
  跑的是谁的代码，所以以你的身份运行的程序仍然可以把自己的代码放进 Myntra 里运行，再从那里指挥拥有管理员权限的核心。
  macOS 上不管装在哪里，这道检查都挡不住以你的身份运行的程序。
- iOS 不给应用防火墙，所以 iOS 版没有断网保护和严格模式：连接时流量走隧道，断开时直连。其他不同之处见
  [iOS 版的说明](ios/README_zh_CN.md#ios-版的不同之处)。
- 国内直连模式下，中国大陆的目标会看到你的真实 IP，这是这个模式本来的设计。介意的话请用全局模式。
- 不开严格模式时，断开连接、退出，或者没开自动连接时启动 Myntra，流量都会直接连出，直到下次重启，而且不需要
  管理员授权。能点 Myntra 自己按钮的程序也能这么做。
- 严格模式（Windows 安装版、macOS 和 Linux / Myntra Concord）堵住了这一点。开着时，Myntra 连上之前什么都出不去，核心自己的连接也一样，
  所以订阅、更新和测速都要等连上。放行直连要管理员批准，一直到 Myntra 再次连接或启动、或电脑重启为止。打开严格
  模式不用任何人批准，所以别的程序也能把它打开，让电脑断网。Windows 的管理员提示只写 MyntraCore：不是你自己
  发起的管理员提示，一律拒绝。
- 服务器、配置和局域网白名单你能改，以你的身份运行的 Agent 也能改：它可以加一台自己控制的服务器，那台服务器就能看到
  你的真实 IP；也可以放行路由器，任何程序就都能经 UPnP 或 NAT-PMP 向路由器查到你的公网 IP。严格模式下，局域网白名单
  只能留在打开严格模式时的范围之内。
- 从外面连进来并被接受的连接及其回包不拦。策略组里 `DIRECT` 成员的健康检查，以及隧道建立前核心下载 geodata，
  都会直接连出。
- **Linux 安装包范围：** Linux 停在 **Myntra Concord** 3.5.0，之后不再出新版本。只有 `x86_64` 包：给 Fedora 的 GPG 签名 `.rpm`
  （`Myntra-Concord-<版本>-linux-amd64.rpm`，签名指纹 `E229C704ABB90E2264DB55830AA57416EDF040CF`），和给 Debian 13、
  Ubuntu 26.04 的 `.deb`（`Myntra-Concord-<版本>-linux-amd64.deb`，只支持这两个版本），不提供 AppImage 或 `arm64` 包。排除 AppImage 是因为其 FUSE 挂载带 `nosuid` 且位于用户可写文件内，无法安全安装或运行特权 Helper。
- **Linux 防火墙重载恢复窗口：** 会清空或替换内核 nftables 规则集的操作（如 `firewall-cmd --reload`、
  `systemctl restart nftables` 或 `nft flush ruleset`）会暂时清掉 Myntra 的 `inet myntra_killswitch` 表。Helper 会监测
  规则表移除并自动重新下发，但在清空与重新生效之间存在不可避免的短暂时间窗口——此时如果隧道未连接，数据包可能直连漏出。
  此外，任何具备 root 权限的进程也都可以修改或删除该 nftables 表。
- **未装 AppIndicator 扩展的 GNOME 桌面：** 在默认未安装 AppIndicator / StatusNotifier 扩展的 GNOME 桌面上（如 Fedora
  Workstation 和 Debian 13；Ubuntu 自带这个扩展），系统托盘图标不会显示。关闭窗口后应用会留在后台，再次从应用启动器打开 **Myntra Concord**（或运行 `myntra-concord`）
  即可把窗口唤回前台。
- **Linux 更新方式：** 通过 `.rpm` 安装且特权 Helper 就绪时，应用内更新和回滚会先同时校验 `SHA256SUMS`/`.sig` 与
  固定的 RPM GPG 签名（`E229C704ABB90E2264DB55830AA57416EDF040CF`），再经由 Helper 调用 `dnf` 安装本地 `.rpm`（断网保护
  生效期间同样可用）；也可以直接通过 `/etc/yum.repos.d/myntra-concord.repo` 配置的 GitHub Pages 签名软件源（`rpm/stable/`、
  `rpm/pre/`）用 `dnf upgrade` 或 GNOME 软件中心升级。通过 `.deb` 安装时，Helper 先校验 `SHA256SUMS`/`.sig`，再核对包名、
  架构和版本，然后调用 `apt-get` 安装本地 `.deb`（断网保护生效期间同样可用；Ubuntu 的自动更新占着软件包锁时会等它
  结束）；也可以用 `apt upgrade` 从 `deb/stable/`、`deb/pre/` 升级。Helper 不可用时，应用内更新会回退为打开 GitHub 发布下载页。
  Linux 停在 3.5.0 期间，这几种方式都没有更新的版本可装，等 Linux 恢复出新版后才会用上。
- **Linux 卸载与手动删文件恢复：** 用 `sudo dnf remove myntra-concord` 或 `sudo apt purge myntra-concord` 正常卸载会自动撤掉断网保护、删除
  `myntra-concord-helper.service` 与 `myntra-concord-bootguard.service`、`inet myntra_killswitch` 表并还原 `myntra0`
  上的 `resolvectl` DNS。如果开着严格模式却手动删掉了文件，请按[常见问题](#删了-myntra-之后电脑上不了网怎么办)里的 Linux
  应急修复命令恢复网络。
- Windows 沙盒、接在默认交换机上的 Hyper-V 虚拟机、桥接模式的 VMware 或 VirtualBox 虚拟机不在保护范围内。
- Windows 卸载程序会删掉 Helper 服务、撤掉拦截、关掉严格模式，并尽量把 WSL 策略和 WSL 的 Hyper-V 防火墙设置恢复成
  Myntra 改动之前的样子，管理员之后改过的除外。不经卸载程序直接删掉 Myntra（便携版只能这样删），这些都会留下，
  用管理员身份依次运行 `MyntraHelperService.exe uninstall`、`MyntraCore.exe --release-kill-switch`（它会一并
  关掉严格模式）和 `MyntraCore.exe --remove-wsl-guard` 即可撤销。降级到没有 WSL 防护的版本，WSL 策略和防火墙设置
  会留下，而旧版本撤销不了，要用管理员身份运行带 WSL 防护的版本里的 `MyntraCore.exe --remove-wsl-guard`，
  比如它便携版里的那个。macOS 上请先关掉严格模式再删应用，或者用 `sudo` 运行应用里的
  `MyntraCore --release-kill-switch`。删掉应用后，`/Library/Application Support/Myntra/Core` 里以 root 运行的
  核心副本会留下，管理员账户下的程序只要放到应用原来的位置就能指挥它，所以删应用时要一并用
  `sudo rm -rf "/Library/Application Support/Myntra/Core"` 删掉它。已经删了、电脑上不了网的，用常见问题里的修复工具，
  两个系统上的这些它都会一并做完。

## 致谢

感谢 [FlClash](https://github.com/chen08209/FlClash) 贡献者提供以 GPL-3.0 发布的原始代码，
感谢 [Concord](https://github.com/concord-net/concord) 提供电脑版的代理内核，
以及 [mihomo](https://github.com/MetaCubeX/mihomo) 提供 iOS 版和早期电脑版的内核。
NaiveProxy 支持来自 [NaiveProxy](https://github.com/klzgrad/naiveproxy) 和
[cronet-go](https://github.com/SagerNet/cronet-go)。

## 许可证

Myntra 以 [GPL-3.0 许可证](LICENSE) 发布。
