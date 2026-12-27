#!/usr/bin/env bash
# Points the manifest at a CrustyFin release: ./update.sh 1.2.3
set -euo pipefail
version=$1
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Not a version: $version" >&2; exit 1; }
manifest=$(dirname "$0")/bucket/crustyfin.json
sums=$(curl -fsSL "https://github.com/denindavis01/CrustyFin/releases/download/v$version/SHA256SUMS.txt")
hash=$(awk '$2 == "CrustyFin-windows-x86_64.zip" { print $1 }' <<< "$sums")
[[ $hash =~ ^[0-9a-f]{64}$ ]] || { echo "No checksum for the Windows zip of $version" >&2; exit 1; }
sed -i -E \
  -e "s|(\"version\": \")[^\"]*|\1$version|" \
  -e "s|(\"url\": \".*/download/v)[0-9.]+/|\1$version/|" \
  -e "s|(\"hash\": \")[0-9a-f]{64}|\1$hash|" "$manifest"
