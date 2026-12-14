#!/bin/sh
# Build np2_gdi (Neko Project II, GDI and waveOut) for Windows XP on ARM64 (PiXPSP1's ARM64 port) with PiXPSP1's
# kit, tools/apps64.   build.sh /path/to/np2_gdi     Output: obj-arm64/np2.exe in that folder.
# The file list is upstream's Visual C++ 4 MIPS project (ntsdk/csrc.txt), as for PINT; pint/include gives the
# resource script its afxres.h. PIXPSP1: the PiXPSP1 checkout (default ~/repos/PiXPSP1).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
fz=$(cd "${1:?usage: build.sh np2_gdi}" && pwd)
a64=${PIXPSP1:-$HOME/repos/PiXPSP1}/tools/apps64/a64.sh
cp "$here/../ntsdk/csrc.txt" "$fz/.a64-csrc.txt"
rm -rf "$fz/.a64-inc"; cp -R "$here/../pint/include" "$fz/.a64-inc"
cd "$fz" && "$a64" '
set -e
rm -rf obj-arm64; mkdir obj-arm64
I="-Idialog -Icommon -Ii286c -Imem -Iio -Icbus -Ibios -Ilio -Ivram -Isound -Isound/vermouth"
I="$I -Isound/getsnd -Ifdd -Ifont -Igeneric -Itrap -Iwin9xc -Iwin9xc/dialog -I."
for f in $(cat .a64-csrc.txt); do
    n=$(echo $f | sed "s,/,_,g; s,\.[^.]*\$,,")
    echo "$f -Foobj-arm64/$n.obj"
done > obj-arm64/list
# One cl per file (its own -Fo), several at a time.
xargs -P4 -L1 sh -c "cl -nologo -c -O2 -W1 -EHs-c- -GR- -DWIN32 -DNDEBUG -D_WINDOWS $I \$0 \$1 >obj-arm64/\$(basename \$0).log 2>&1 || { cat obj-arm64/\$(basename \$0).log; echo COMPILE FAILED \$0; exit 255; }" < obj-arm64/list
cd win9xc
rc -l 0x411 -d NDEBUG -i ../.a64-inc -fo../obj-arm64/np2.res np2.rc
cd ..
link -nologo -subsystem:windows -OUT:obj-arm64/np2.exe obj-arm64/*.obj obj-arm64/np2.res \
    kernel32.lib user32.lib gdi32.lib winspool.lib comdlg32.lib advapi32.lib shell32.lib \
    ole32.lib winmm.lib comctl32.lib
rm -rf .a64-csrc.txt .a64-inc
'
