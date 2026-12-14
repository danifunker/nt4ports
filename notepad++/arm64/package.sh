#!/bin/sh
# Make the release zip of Notepad++ 3.3 for Windows XP on ARM64 from arm64/build.sh's build, laid out as the
# NT 4.0 zips: notepad++-3.3-xp-arm64.zip.
#   notepad++/arm64/package.sh /path/to/npp.3.3.src OUTDIR
# The configuration is Notepad++'s own (PowerEditor/src/*.xml), with its standard toolbar: XP's comctl32 has the
# 32-bit image lists NT 4.0's lacks (pint/config.xml).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
src=$(cd "${1:?usage: package.sh npp.3.3.src OUTDIR}" && pwd)
mkdir -p "${2:?usage: package.sh npp.3.3.src OUTDIR}"
out=$(cd "$2" && pwd)
v=notepad++-3.3-xp-arm64
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
crlf() { sed 's/\r$//; s/$/\r/' "$1" > "$2"; }
d=$tmp/$v
mkdir -p "$d"
cp "$src/PowerEditor/src/obj/notepad++.exe" "$src/scintilla/bin/SciLexer.dll" "$d/"
for x in config contextMenu langs shortcuts stylers toolbarIcons userDefineLang; do
    cp "$src/PowerEditor/src/$x.xml" "$d/"
done
printf '<?xml version="1.0"?>\r\n<!-- presence of this file keeps settings beside the program -->\r\n' > "$d/doLocalConf.xml"
crlf "$src/PowerEditor/license.txt" "$d/license.txt"
crlf "$src/scintilla/License.txt" "$d/Scintilla-License.txt"
cat > "$tmp/readme" <<'R'
Notepad++ 3.3 for Windows XP on ARM64 (PiXPSP1; unofficial port).
Keep notepad++.exe, SciLexer.dll and the .xml files together.
Licences: license.txt (GPL), Scintilla-License.txt. Source: github.com/danifunker/nt4ports,
notepad++ (patches/npp33-nt4.diff, then patches/npp33-arm64.diff; arm64/build.sh).
This build: ARM64, Microsoft C for ARM64 with the tools/apps64 kit of PiXPSP1 (XP's own
msvcrt.dll). Built, not yet run.
R
crlf "$tmp/readme" "$d/README-PORT.TXT"
(cd "$tmp" && rm -f "$out/$v.zip" && zip -qrX "$out/$v.zip" "$v")
ls -l "$out/$v.zip"
