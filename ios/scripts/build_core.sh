#!/bin/bash
# Builds the Go Core with gomobile into Frameworks/$PLATFORM_NAME/Mobile.framework,
# a static framework the app and its packet tunnel both link. Xcode runs it
# from the Core target; it skips the build while nothing it reads has changed.

set -euo pipefail

ios_dir="$(cd "$(dirname "$0")/.." && pwd)"
root="$(dirname "$ios_dir")"
core="$root/core"
out="$ios_dir/Frameworks/${PLATFORM_NAME:?Xcode sets PLATFORM_NAME}"

case "$PLATFORM_NAME" in
iphoneos)
  targets=ios/arm64
  ;;
iphonesimulator)
  targets=""
  for arch in ${ARCHS:-arm64}; do
    case "$arch" in
    arm64) targets="$targets,iossimulator/arm64" ;;
    x86_64) targets="$targets,iossimulator/amd64" ;;
    esac
  done
  targets="${targets#,}"
  ;;
*)
  echo "error: Myntra builds no Core for $PLATFORM_NAME" >&2
  exit 1
  ;;
esac

go="${GO:-}"
if [ -z "$go" ]; then
  for candidate in "$(command -v go || true)" /opt/homebrew/bin/go /usr/local/go/bin/go /usr/local/bin/go; do
    if [ -n "$candidate" ] && [ -x "$candidate" ]; then
      go="$candidate"
      break
    fi
  done
fi
if [ -z "$go" ]; then
  echo "error: building the Core needs Go; install it, or set GO to its path" >&2
  exit 1
fi

config() {
  sed -n "s/^$1: *//p" "$root/build_config.yaml" | tr -d '"'
}

# Xcode's environment targets iOS, which would break building the host tools.
run() {
  (cd "$core" && env -i HOME="$HOME" PATH="$work/bin:$(dirname "$go"):/usr/bin:/bin:/usr/sbin:/sbin" \
    ${DEVELOPER_DIR:+DEVELOPER_DIR="$DEVELOPER_DIR"} \
    ${GOPROXY:+GOPROXY="$GOPROXY"} \
    ${GOFLAGS:+GOFLAGS="$GOFLAGS"} \
    "$@")
}

stamp="$out/.built"
signature="$targets $("$go" env GOVERSION) $(config tags) $(config go_ldflags) $(config core_version)"
if [ -d "$out/Mobile.framework" ] && [ "$(cat "$stamp" 2>/dev/null)" = "$signature" ] &&
  [ -z "$(find "$core" \( -name '*.go' -o -name go.mod -o -name go.sum \) -newer "$stamp" -print -quit)" ]; then
  exit 0
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/bin"
run "$go" build -o "$work/bin/" golang.org/x/mobile/cmd/gomobile golang.org/x/mobile/cmd/gobind

ldflags="$(config go_ldflags)"
version="$(config core_version)"
if [ -n "$version" ]; then
  ldflags="$ldflags -X=github.com/metacubex/mihomo/constant.Version=$version"
fi
# gomobile links the Core as the main package of a module it generates, so
# the GODEBUG defaults core/go.mod sets would not reach it on their own.
godebug="$(run "$go" list -f '{{.DefaultGODEBUG}}' ./cmd/core)"

run "$work/bin/gomobile" bind \
  -trimpath \
  -target="$targets" \
  -iosversion="${IPHONEOS_DEPLOYMENT_TARGET:-15.0}" \
  -tags="$(config tags)" \
  -ldflags="$ldflags -X=runtime.godebugDefault=$godebug" \
  -o "$work/Mobile.xcframework" \
  ./mobile

framework="$(find "$work/Mobile.xcframework" -mindepth 2 -maxdepth 2 -name Mobile.framework | head -n 1)"
rm -rf "$out"
mkdir -p "$out"
cp -R "$framework" "$out/"
echo "$signature" >"$stamp"
