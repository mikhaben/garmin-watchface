#!/usr/bin/env bash
set -euo pipefail

prg="${1:?usage: install_mtp.sh <file.prg> <name>}"
name="${2:?usage: install_mtp.sh <file.prg> <name>}"
app="$(printf %s "${name:0:1}" | tr "[:lower:]" "[:upper:]")${name:1}"
tools_dir="$(cd "$(dirname "$0")" && pwd)"
helper="$tools_dir/../bin/mtp-put"

manual() {
  echo "Copy it by hand instead: open OpenMTP (brew install --cask openmtp), quit Garmin Express, and drag"
  echo "  $(cd "$(dirname "$prg")" && pwd)/$(basename "$prg")"
  echo "into GARMIN/Apps/ on the watch as ${app}.prg, then unplug the watch."
  exit 1
}

if ! brew --prefix libmtp >/dev/null 2>&1; then
  echo "libmtp not installed (brew install libmtp)."
  manual
fi

if [ ! -x "$helper" ] || [ "$tools_dir/mtp_put.c" -nt "$helper" ]; then
  libmtp="$(brew --prefix libmtp)"
  mkdir -p "$(dirname "$helper")"
  cc -O2 -I"$libmtp/include" -L"$libmtp/lib" -lmtp -o "$helper" "$tools_dir/mtp_put.c"
fi

if pgrep -x "Garmin Express" >/dev/null; then
  echo "Garmin Express is running and holds the USB connection; quit it and run make install again."
  exit 1
fi

if "$helper" "$prg" GARMIN/Apps "${app}.prg"; then
  echo "Installed. Unplug the watch, then pick ${app} under MENU > Watch Face."
else
  echo "Copy failed: is the watch plugged in, unlocked and set to MTP?"
  manual
fi
