#!/usr/bin/env bash
# Copies of the installers under names without the version number, so that
#   https://github.com/haystack-imaging/thermal-calibration-tool/releases/latest/download/<name>
# always gives the newest release (haystackimaging.eu links its download buttons there).
#
#   stable_names.sh copy DIR    next to each versioned installer in DIR, write the unversioned copy
#   stable_names.sh check URL   check that URL/<name> answers for every name (URL = .../releases/latest/download)
#
# The six names below are a promise to the website: change them only together with its links.
set -euo pipefail

NAMES=(
  "thermal-calibration-tool_x64-setup.exe"      # Windows, setup program
  "thermal-calibration-tool_x64_en-US.msi"      # Windows, installer package
  "thermal-calibration-tool_universal.dmg"      # macOS, Apple silicon and Intel
  "thermal-calibration-tool_amd64.AppImage"     # Linux, any distribution
  "thermal-calibration-tool_amd64.deb"          # Linux, Debian and Ubuntu
  "thermal-calibration-tool.x86_64.rpm"         # Linux, Fedora and openSUSE
)

# the versioned name ends like the stable one: thermal-calibration-tool_0.3.1_x64-setup.exe,
# thermal-calibration-tool-0.3.1-1.x86_64.rpm
suffix() { case "$1" in *.rpm) echo ".x86_64.rpm" ;; *) echo "_${1#thermal-calibration-tool_}" ;; esac; }

case "${1:-}" in
  copy)
    dir="$2"
    for name in "${NAMES[@]}"; do
      matches=()
      for f in "$dir"/*"$(suffix "$name")"; do
        [ -e "$f" ] && [ "$(basename "$f")" != "$name" ] && matches+=("$f")
      done
      [ "${#matches[@]}" -eq 1 ] || { echo "expected one versioned file for $name, found ${#matches[@]}" >&2; exit 1; }
      cp "${matches[0]}" "$dir/$name"
      echo "$(basename "${matches[0]}") -> $name"
    done
    ;;
  check)
    for name in "${NAMES[@]}"; do
      curl -fsIL -o /dev/null "$2/$name" || { echo "not reachable: $2/$name" >&2; exit 1; }
      echo "ok  $2/$name"
    done
    ;;
  *) sed -n 2,9p "$0"; exit 2 ;;
esac
