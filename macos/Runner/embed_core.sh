#!/bin/sh
set -eu

target="${FLUTTER_TARGET:-}"
case "${target##*/}" in
  main_concord.dart)
    if [ "${INFOPLIST_FILE:-}" != Runner/ConcordInfo.plist ]; then
      echo 'error: Use a macOS Concord build target' >&2
      exit 1
    fi
    name=concord
    other=MyntraCore
    case "$CONFIGURATION" in
      Debug)
        core="$SRCROOT/../concord/target/debug/$name"
        helper="$SRCROOT/../build/concord-helper/debug/helper"
        ;;
      Release)
        core="${MYNTRA_CONCORD_EXE:?Set the Concord release executable}"
        helper="${MYNTRA_CONCORD_HELPER:?Set the Concord Helper executable}"
        ;;
      *) exit 1 ;;
    esac
    ;;
  *)
    if [ "${INFOPLIST_FILE:-}" = Runner/ConcordInfo.plist ]; then
      echo 'error: The macOS Concord app requires main_concord.dart' >&2
      exit 1
    fi
    name=MyntraCore
    other=concord
    core="$SRCROOT/../libclash/macos/$name"
    ;;
esac

embed() {
  if [ ! -x "$1" ]; then
    echo "error: $1 is missing or not executable" >&2
    exit 1
  fi
  slices="$(lipo -archs "$1")"
  for arch in $ARCHS; do
    case " $slices " in
      *" $arch "*) ;;
      *) echo "error: $1 has no $arch slice (has: $slices)" >&2; exit 1 ;;
    esac
  done
  install -m 755 "$1" "$directory/$2"
  if [ "${CODE_SIGNING_ALLOWED:-YES}" != NO ] && [ -n "${EXPANDED_CODE_SIGN_IDENTITY:-}" ]; then
    codesign --force --sign "$EXPANDED_CODE_SIGN_IDENTITY" "$directory/$2"
  fi
}

directory="$TARGET_BUILD_DIR/$EXECUTABLE_FOLDER_PATH"
rm -f "$directory/$other"
embed "$core" "$name"
geodata="$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH/geodata"
rm -rf "$geodata"
if [ "$name" = concord ]; then
  embed "$helper" MyntraConcordHelper
  mkdir -p "$geodata"
  install -m 644 "$SRCROOT/../core/geodata/"cn_*.mrs "$geodata"
fi
