#!/usr/bin/env bash
# Writes and signs the indexes of a flat apt repository: the .deb files in
# <dir>, listed in Packages and covered by Release, InRelease and Release.gpg.
# An empty <dir> becomes an empty but valid repository, so a sources entry for
# a channel that has published nothing yet still updates cleanly.
#
# Usage: tool/concord_apt_repo.sh <dir> <channel> <gpg-key>
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "usage: $0 <dir> <channel> <gpg-key>" >&2
  exit 64
fi
dir=$1
channel=$2
key=$3

mkdir -p "$dir"
cd "$dir"
rm -f Packages Packages.gz Release InRelease Release.gpg
apt-ftparchive packages . > Packages
gzip -9 -n -k Packages
apt-ftparchive \
  -o APT::FTPArchive::Release::Origin='Myntra Concord' \
  -o APT::FTPArchive::Release::Label='Myntra Concord' \
  -o APT::FTPArchive::Release::Suite="$channel" \
  -o APT::FTPArchive::Release::Architectures=amd64 \
  -o APT::FTPArchive::Release::Description="Myntra Concord ($channel)" \
  release . > Release.new
mv Release.new Release
gpg --batch --yes --local-user "$key" --digest-algo SHA512 \
  --clearsign --output InRelease Release
gpg --batch --yes --local-user "$key" --digest-algo SHA512 \
  --armor --detach-sign --output Release.gpg Release
