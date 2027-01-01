#!/bin/bash
# Keep the newest versions of each package in a directory, delete the rest.
#
# Usage: prune-packages.sh <directory> <versions to keep> <list file>
#
# Works on .rpm and .deb files. Name, version and architecture are read from
# the package itself, not from the file name. The path of each deleted file is
# added to the list file, so that the caller can delete it from storage too.
set -euo pipefail

dir="${1:?directory}"
keep="${2:?versions to keep}"
list="${3:?list file}"

[[ "$keep" =~ ^[1-9][0-9]*$ ]] || { echo "versions to keep must be 1 or more: $keep" >&2; exit 1; }
touch "$list"
[ -d "$dir" ] || exit 0

describe() {
  case "$1" in
    *.rpm) rpm -qp --nosignature --qf '%{NAME}.%{ARCH}\t%{VERSION}-%{RELEASE}' "$1" ;;
    *.deb) dpkg-deb --show --showformat='${Package}.${Architecture}\t${Version}' "$1" ;;
  esac
}

# A file that cannot be read stops the run: it must not be taken for an old one.
index=$(mktemp)
trap 'rm -f "$index"' EXIT
for file in "$dir"/*.rpm "$dir"/*.deb; do
  [ -f "$file" ] || continue
  info=$(describe "$file")
  printf '%s\t%s\n' "$info" "$file" >> "$index"
done

# Newest version first within each package; count the different versions.
sort -t$'\t' -k1,1 -k2,2Vr "$index" | awk -F'\t' -v keep="$keep" '
  $1 != name { name = $1; version = ""; n = 0 }
  $2 != version { version = $2; n++ }
  n > keep { print $3 }
' | while IFS= read -r old; do
  echo "  Removing old: $old"
  rm -f -- "$old"
  printf '%s\n' "$old" >> "$list"
done
