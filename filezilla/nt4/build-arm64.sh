#!/bin/sh
# Build FileZilla 2.2.32 for Windows XP on ARM64 (PiXPSP1's ARM64 port), on Linux, with PiXPSP1's kit
# (tools/apps64): nt4/Makefile with CPU=arm64, against XP's own MFC (mfc42.dll, the port builds it) and
# msvcrt.dll, so no Visual C++ 6.0 CD and no MFC build are needed.
#
#   filezilla/nt4/build-arm64.sh [OUTDIR]          (OUTDIR: default filezilla/out/arm64; it must be under
#                                                    filezilla or the kit's APPS64 directory, which the
#                                                    container mounts writable)
#
# PIXPSP1: the PiXPSP1 checkout (default ~/repos/PiXPSP1). JOBS: make -j (default 4).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
fz=$(cd "$here/.." && pwd)
out=${1:-$fz/out/arm64}
mkdir -p "$out"; out=$(cd "$out" && pwd)
a64=${PIXPSP1:-$HOME/repos/PiXPSP1}/tools/apps64/a64.sh
cd "$fz" && "$a64" 'export CL="$CL -I$KIT/inc/mfc42"
make -f '"$fz"'/nt4/Makefile CPU=arm64 FZ='"$fz"' O='"$out"' -j'"${JOBS:-4}"' "RCFLAGS=-i$KIT/inc/mfc42"'
ls -l "$out"/*.exe
