#!/bin/sh
# Build Notepad++ 3.3 for Windows XP on ARM64 (PiXPSP1's ARM64 port) with PiXPSP1's kit, tools/apps64.
# Usage: notepad++/arm64/build.sh /path/to/npp.3.3.src   (a copy that has the patch applied)
# PIXPSP1: the PiXPSP1 checkout (default ~/repos/PiXPSP1). As pint/build.sh, with these differences: the C run-time
# is msvcrt.dll (no -MT); compat/ without its BaseTsd.h, which is NT 4.0's (32-bit pointers: XP's own is the one
# for a 64-bit CPU); XP as the target version; NPP_NT4_HEADERS off (XP's comctl32 has 32-bit image lists).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
src=$(cd "$1" && pwd)
a64=${PIXPSP1:-$HOME/repos/PiXPSP1}/tools/apps64/a64.sh
rm -rf "$src/compat"; cp -R "$here/../compat" "$src/compat"; rm -f "$src/compat/BaseTsd.h"
cp "$here/../pint/scifiles.txt" "$here/../pint/nppfiles.txt" "$src/"
cd "$src" && "$a64" '
set -e
S=$(pwd)
cd $S/scintilla/win32
mkdir -p ../bin obj
cl -nologo -c -TP -O1 -EHsc -GR- -W1 -DSCI_LEXER -DNDEBUG -DWIN32=100 \
   -I../../compat -I../include -I../src -Foobj/ \
   $(cat $S/scifiles.txt) ../../compat/npp_rt.cpp
rc -foobj/ScintRes.res ScintRes.rc
link -nologo -DLL -DEF:Scintilla.def -OUT:../bin/SciLexer.dll obj/*.obj \
     obj/ScintRes.res kernel32.lib user32.lib gdi32.lib imm32.lib ole32.lib uuid.lib
cd $S/PowerEditor/src
mkdir -p obj
I="-I../../compat -I../../scintilla/include -I../include -I. -IWinControls/AboutDlg
   -IWinControls -IWinControls/ImageListSet -IWinControls/OpenSaveFileDialog
   -IWinControls/SplitterContainer -IWinControls/StaticDialog -IWinControls/TabBar
   -IWinControls/ToolBar -IMISC/Process -IScitillaComponent -IMISC -IMISC/SysMsg
   -IWinControls/StatusBar -IWinControls/StaticDialog/RunDlg -ITinyXml
   -IWinControls/ColourPicker -IMISC/RegExt -IWinControls/TrayIcon -IWinControls/shortcut
   -IWinControls/Grid -IWinControls/ContextMenu -IMISC/PluginsManager"
cl -nologo -c -O2 -EHsc -GR- -W1 -DWIN32=100 -DNDEBUG \
   -D_WINDOWS -FInpp_nt4compat.h $I -Foobj/ \
   $(cat $S/nppfiles.txt) ../../compat/npp_ministl.cpp ../../compat/npp_rt.cpp
rc -d __GNUC__ -d NDEBUG -I. -I../../scintilla/include -IWinControls \
   -IWinControls/ColourPicker -IScitillaComponent -IMISC/RegExt \
   -IWinControls/StaticDialog/RunDlg -IWinControls/shortcut -IWinControls/Grid \
   -IWinControls/StaticDialog -IWinControls/TabBar -foobj/Notepad_plus.res npp_nt4.rc
link -nologo -subsystem:windows -OUT:obj/notepad++.exe obj/*.obj obj/Notepad_plus.res \
     comctl32.lib shell32.lib user32.lib gdi32.lib comdlg32.lib advapi32.lib ole32.lib \
     kernel32.lib'
