# Building Myntra for iOS

[简体中文](README_zh_CN.md)

Myntra publishes no iOS build. Under App Store Review Guideline 5.4 only developers enrolled as an organization may offer
a VPN app, so Myntra cannot be listed by an individual. Build it yourself and sign it with your own Apple developer
certificate.

## What you need

- A Mac with Xcode 16 or later, and an iPhone or iPad on iOS 15 or later. The simulator runs the app but cannot connect:
  iOS runs packet tunnels only on a device.
- A paid [Apple Developer Program](https://developer.apple.com/programs/) membership. A free Personal Team cannot sign
  the Network Extension capability the tunnel needs.
- [Flutter](https://docs.flutter.dev/get-started/install) 3.50, [Go](https://go.dev/dl/) 1.27 and
  [Rust](https://rustup.rs/) through rustup, with the iOS targets:

  ```bash
  rustup target add aarch64-apple-ios aarch64-apple-ios-sim
  ```

## Sign with your own team

1. Pick a bundle ID no other developer uses, such as `com.yourname.myntra`.
2. Create `ios/Signing.local.xcconfig`, which git ignores, with that ID and your Team ID from
   [Membership details](https://developer.apple.com/account#MembershipDetailsCard):

   ```
   MYNTRA_BUNDLE_ID = com.yourname.myntra
   DEVELOPMENT_TEAM = ABCDE12345
   ```

3. Xcode's automatic signing registers the app `<bundle ID>`, its tunnel `<bundle ID>.PacketTunnel` and the App Group
   `group.<bundle ID>` the two share. If it does not, add them under
   [Identifiers](https://developer.apple.com/account/resources/identifiers/list): both App IDs with the App Groups and
   Network Extensions capabilities, and the App Group itself.

## Build and install

```bash
git clone --recursive https://github.com/Link2theWorld/Myntra.git
cd Myntra
flutter pub get
flutter run --release          # installs on the connected iPhone or iPad
```

To keep an installable copy, run `flutter build ipa --export-method development`, or open `ios/Runner.xcworkspace` in
Xcode and use **Product → Archive**. On iOS 16 and later, turn on **Settings → Privacy & Security → Developer Mode**
before the first launch. The first time Myntra connects, iOS asks to allow it to add VPN configurations.

The first build also compiles the Go core with gomobile, which takes a few minutes; `ios/scripts/build_core.sh` builds
it again only when `core/` changes. The script finds Go on `PATH`, in Homebrew or in `/usr/local/go`.

A development build runs until its provisioning profile expires, a year on a paid membership. Myntra cannot update
itself on iOS: pull and build again for a new version.

## How iOS differs

- While connected, the core runs in the packet tunnel extension and reads the profile and settings the app saved to the
  App Group. While disconnected, the app runs its own copy of the core.
- iOS gives apps no firewall, so there is no kill switch or strict mode. Traffic leaves through the tunnel while it is
  connected and directly while it is not.
- Every app goes through the tunnel: iOS has per-app VPN only on managed devices, so access control and bypass are not
  offered. Wi-Fi based auto-connect is not offered either.
- iOS ends a packet tunnel that uses more than about 50 MB of memory. Very large rule sets or many proxy providers can
  hit that limit.
- No app can install a root certificate on iOS. HTTPS MITM needs you to install the CA profile and turn on full trust
  for it under **Settings → General → About → Certificate Trust Settings**.
