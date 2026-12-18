# 自行构建 iOS 版 Myntra

[English](README.md)

Myntra 不发布 iOS 安装包。按照 App Store 审核指南 5.4，只有以机构身份注册的开发者才能上架 VPN 应用，个人无法上架
Myntra。请自己构建，并用自己的 Apple 开发者证书签名。

## 准备

- 一台装有 Xcode 16 或更新版本的 Mac，以及一台 iOS 15 或更新版本的 iPhone 或 iPad。模拟器能运行界面，但连不上：iOS
  只在真机上运行包隧道（packet tunnel）。
- 付费的 [Apple Developer Program](https://developer.apple.com/programs/) 会员。免费的个人团队（Personal Team）签不了
  隧道需要的 Network Extension 能力。
- [Flutter](https://docs.flutter.dev/get-started/install) 3.50、[Go](https://go.dev/dl/) 1.27，以及通过 rustup
  安装的 [Rust](https://rustup.rs/) 和 iOS 目标：

  ```bash
  rustup target add aarch64-apple-ios aarch64-apple-ios-sim
  ```

## 用自己的团队签名

1. 选一个别人没用过的 Bundle ID，比如 `com.yourname.myntra`。
2. 新建 `ios/Signing.local.xcconfig`（git 会忽略它），写上这个 ID 和你的 Team ID（在
   [Membership details](https://developer.apple.com/account#MembershipDetailsCard) 里）：

   ```
   MYNTRA_BUNDLE_ID = com.yourname.myntra
   DEVELOPMENT_TEAM = ABCDE12345
   ```

3. Xcode 的自动签名会注册应用 `<Bundle ID>`、隧道 `<Bundle ID>.PacketTunnel`，以及两者共用的 App Group
   `group.<Bundle ID>`。如果没有自动注册，就到 [Identifiers](https://developer.apple.com/account/resources/identifiers/list)
   手动添加：两个 App ID 都勾上 App Groups 和 Network Extensions，再建好这个 App Group。

## 构建和安装

```bash
git clone --recursive https://github.com/Link2theWorld/Myntra.git
cd Myntra
flutter pub get
flutter run --release          # 安装到连着的 iPhone 或 iPad
```

想留一份安装包，就运行 `flutter build ipa --export-method development`，或者用 Xcode 打开 `ios/Runner.xcworkspace`，
选「Product → Archive」。iOS 16 及以上，首次打开前要在「设置 → 隐私与安全性 → 开发者模式」里打开开发者模式。Myntra
第一次连接时，iOS 会询问是否允许它添加 VPN 配置。

第一次构建还会用 gomobile 编译 Go 核心，要几分钟；之后只有 `core/` 有改动时，`ios/scripts/build_core.sh` 才会重新编译。
脚本会在 `PATH`、Homebrew 和 `/usr/local/go` 里找 Go。

开发版在描述文件过期前都能用，付费会员是一年。iOS 上 Myntra 不能自动更新：拉取新代码重新构建即可。

## iOS 版的不同之处

- 连接时，核心跑在包隧道扩展里，读取应用存到 App Group 的配置和设置；断开时，应用运行自己的一份核心。
- iOS 不给应用防火墙，所以没有断网保护（kill switch）和严格模式。连接时流量走隧道，断开时直连。
- 所有应用都走隧道：iOS 只有受管设备才支持分应用 VPN，所以没有访问控制和绕过选项，也没有按 Wi-Fi 自动连接。
- 包隧道内存超过约 50 MB 会被 iOS 结束。规则集特别大或代理集合很多时可能碰到这个上限。
- iOS 不允许应用安装根证书。要用 HTTPS MITM，需要自己安装 CA 描述文件，并在「设置 → 通用 → 关于本机 → 证书信任设置」里
  打开完全信任。
