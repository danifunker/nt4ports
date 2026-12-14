#!/bin/sh
# Make the release zip of 7-Zip 9.20 for Windows XP on ARM64 from arm64/build.sh's build, laid out as the NT 4.0
# zips (7zip-9.20-nt4-CPU.zip): 7zip-9.20-xp-arm64.zip.
#   7zip/arm64/package.sh /path/to/7z920 OUTDIR
set -eu
here=$(cd "$(dirname "$0")" && pwd)
src=$(cd "${1:?usage: package.sh 7z920 OUTDIR}" && pwd)
mkdir -p "${2:?usage: package.sh 7z920 OUTDIR}"
out=$(cd "$2" && pwd)
v=7zip-9.20-xp-arm64
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
crlf() { sed 's/\r$//; s/$/\r/' "$1" > "$2"; }
d=$tmp/$v; b=$src/CPP/7zip
mkdir -p "$d/Formats"
cp "$b/UI/Console/ARM64/7z.exe" "$b/UI/FileManager/ARM64/7zFM.exe" "$b/UI/GUI/ARM64/7zG.exe" \
   "$b/Bundles/Alone/ARM64/7za.exe" "$b/Bundles/Format7zF/ARM64/7z.dll" "$b/UI/Explorer/ARM64/7-zip.dll" \
   "$b/Bundles/SFXWin/ARM64/7z.sfx" "$b/Bundles/SFXCon/ARM64/7zCon.sfx" "$d/"
cp "$b/Archive/Rar5/ARM64/Rar5.dll" "$d/Formats/"
crlf "$here/../rar5/LICENSE" "$d/Formats/LICENSE-RAR5.TXT"
crlf "$src/DOC/License.txt" "$d/License.txt"
crlf "$src/DOC/copying.txt" "$d/copying.txt"
crlf "$src/DOC/unRarLicense.txt" "$d/unRarLicense.txt"
cat > "$tmp/readme" <<'R'
7-Zip 9.20 for Windows XP on ARM64 (PiXPSP1; unofficial port, not from Igor Pavlov).
Keep 7zFM.exe, 7zG.exe, 7z.exe and 7z.dll together, with the Formats folder.
7zFM.exe is the file manager; 7z.exe the command line. 7za.exe stands alone
but doesn't load Formats\Rar5.dll. 7-zip.dll is the Explorer menu: it must be
registered, and hasn't been tested.
Formats\Rar5.dll adds RAR5 extraction, based on libarchive's reader. Encrypted
files, multi-volume sets and links report Unsupported Method.
Licences: License.txt, copying.txt, unRarLicense.txt, Formats\LICENSE-RAR5.TXT.
Source and changes: github.com/danifunker/nt4ports, 7zip (patches, arm64/build.sh).

This build: ARM64, Microsoft C for ARM64 with the tools/apps64 kit of PiXPSP1 (XP's own
msvcrt.dll). Built, not yet run.
R
crlf "$tmp/readme" "$d/README-PORT.TXT"
(cd "$tmp" && rm -f "$out/$v.zip" && zip -qrX "$out/$v.zip" "$v")
ls -l "$out/$v.zip"
