#!/usr/bin/env bash
# PiBGInfo for Windows XP on ARM64 (PiXPSP1): one compile with the kit of that port.
#   PIXPSP1=/path/to/PiXPSP1 arm64/build.sh [OUTDIR]     -> OUTDIR/pibginfo.exe, pibginfo.ini (default: arm64/out)
set -euo pipefail
H=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
A64=${PIXPSP1:?set PIXPSP1 to a checkout of PiXPSP1}/tools/apps64/a64.sh
O=${1:-$H/arm64/out}; mkdir -p "$O"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp "$H/pibginfo.c" "$T/"
(cd "$T" && "$A64" "cl -nologo -W3 -O1 pibginfo.c -link -subsystem:windows kernel32.lib user32.lib gdi32.lib advapi32.lib wsock32.lib > build.log 2>&1 || { cat build.log; exit 1; }")
[ -s "$T/pibginfo.exe" ] || { cat "$T/build.log" 2>/dev/null; echo "pibginfo: not built"; exit 1; }
cp "$T/pibginfo.exe" "$O/pibginfo.exe"; cp "$H/PiBGInfo.ini" "$O/pibginfo.ini"
ls -l "$O/pibginfo.exe"
