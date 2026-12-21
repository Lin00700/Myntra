#!/usr/bin/env bash
# Installs myntra-concord from the signed flat apt repository <repo-dir> in a
# fresh <image> container, the way a user's apt would, then checks what the
# package put on the system, that every binary it ships loads with that
# release's libraries and that its own sources entry parses, and finally
# purges it and checks nothing is left behind.
#
# Usage: tool/concord_deb_check.sh <image> <repo-dir> <public-key.asc> <channel> <version>
set -euo pipefail

if [[ $# -ne 5 ]]; then
  echo "usage: $0 <image> <repo-dir> <public-key.asc> <channel> <version>" >&2
  exit 64
fi
image=$1
repo=$(realpath "$2")
key=$(realpath "$3")
channel=$4
version=$5
case "$channel" in
  stable | pre) ;;
  *)
    echo "channel must be stable or pre, not $channel" >&2
    exit 64
    ;;
esac

check=$(mktemp)
trap 'rm -f "$check"' EXIT
chmod 0644 "$check"
cat > "$check" <<'SCRIPT'
set -euo pipefail
export LC_ALL=C
root=/usr/libexec/myntra-concord
pages=https://link2theworld.github.io/Myntra/deb

# Docker bind-mounts /etc/resolv.conf, which the postinst of the
# systemd-resolved dependency replaces with a symlink.
cp /etc/resolv.conf /tmp/resolv.conf
if umount /etc/resolv.conf 2>/dev/null; then
  cp /tmp/resolv.conf /etc/resolv.conf
fi

cat > /etc/apt/sources.list.d/myntra-test.sources <<EOF
Types: deb
URIs: file:/repo/
Suites: ./
Signed-By: /keys/test.asc
EOF
apt-get update
apt-cache policy myntra-concord
apt-get install -y --no-install-recommends myntra-concord
rm /etc/apt/sources.list.d/myntra-test.sources

installed=$(dpkg-query -W -f='${db:Status-Abbrev} ${Version}' myntra-concord)
if [ "$installed" != "ii  $VERSION" ]; then
  echo "expected myntra-concord $VERSION installed, found: $installed"
  exit 1
fi
for path in \
  "$root/myntra-concord" \
  "$root/concord" \
  "$root/MyntraConcordHelper" \
  "$root/geodata/cn_domain.mrs" \
  "$root/geodata/cn_ip.mrs" \
  /usr/share/applications/io.github.link2theworld.myntra.concord.desktop \
  /usr/share/icons/hicolor/256x256/apps/myntra-concord.png \
  /usr/share/keyrings/myntra-concord.asc \
  /etc/apt/sources.list.d/myntra-concord.sources; do
  if [ ! -f "$path" ]; then
    echo "missing $path"
    exit 1
  fi
done
test "$(readlink -f /usr/bin/myntra-concord)" = "$root/myntra-concord"
for executable in myntra-concord concord MyntraConcordHelper; do
  test -x "$root/$executable"
done

elf=$(printf '\177ELF')
unloadable=0
while IFS= read -r -d '' file; do
  [ "$(head -c 4 "$file" | tr -d '\0')" = "$elf" ] || continue
  libraries=$(ldd "$file" 2>&1 || true)
  if grep -q 'not found' <<< "$libraries"; then
    echo "$file does not load here:"
    echo "$libraries"
    unloadable=1
  fi
done < <(find "$root" -type f -print0)
test "$unloadable" = 0

uris=$(apt-get update --print-uris)
echo "$uris"
grep -Fq "$pages/stable/" <<< "$uris"
if [ "$CHANNEL" = pre ]; then
  grep -Fq "$pages/pre/" <<< "$uris"
elif grep -Fq "$pages/pre/" <<< "$uris"; then
  echo "a stable package must leave the prerelease repository disabled"
  exit 1
fi

apt-get purge -y myntra-concord
for path in "$root" /usr/bin/myntra-concord \
  /usr/share/applications/io.github.link2theworld.myntra.concord.desktop \
  /usr/share/keyrings/myntra-concord.asc \
  /etc/apt/sources.list.d/myntra-concord.sources; do
  if [ -e "$path" ] || [ -L "$path" ]; then
    echo "purge left $path behind"
    exit 1
  fi
done
echo "myntra-concord installed, loaded and purged cleanly"
SCRIPT

echo "::group::Install, check and purge myntra-concord on $image"
docker run --rm --privileged \
  -v "$repo:/repo:ro" \
  -v "$key:/keys/test.asc:ro" \
  -v "$check:/check.sh:ro" \
  -e DEBIAN_FRONTEND=noninteractive \
  -e CHANNEL="$channel" \
  -e VERSION="$version" \
  "$image" bash /check.sh
echo "::endgroup::"
