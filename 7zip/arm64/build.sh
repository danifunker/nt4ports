#!/bin/sh
# Build 7-Zip 9.20 for Windows XP on ARM64 (PiXPSP1's ARM64 port) with PiXPSP1's kit, tools/apps64.
# Usage: 7zip/arm64/build.sh /path/to/7z920   (a copy with patches/7zip-9.20-nt4.diff and
#        patches/7zip-9.20-arm64.diff applied). PIXPSP1: the PiXPSP1 checkout (default ~/repos/PiXPSP1).
# Each component's result is in its ARM64 folder, as nmake CPU=ARM64 leaves it. Not MY_STATIC_LINK: the C
# run-time is msvcrt.dll of XP, which every XP has (-MD).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
src=$(cd "$1" && pwd)
a64=${PIXPSP1:-$HOME/repos/PiXPSP1}/tools/apps64/a64.sh
mkdir -p "$src/CPP/7zip/Archive/Rar5"
cp "$here"/../rar5/* "$src/CPP/7zip/Archive/Rar5/"
cd "$src" && "$a64" '
set -e
for d in Bundles/Format7zF UI/Console UI/FileManager UI/GUI UI/Explorer \
         Bundles/Alone Bundles/SFXCon Bundles/SFXWin Archive/Rar5; do
    (cd CPP/7zip/$d && nmake -nologo CPU=ARM64)
done'
