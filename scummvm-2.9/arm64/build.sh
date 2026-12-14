#!/bin/sh
# Build ScummVM 2.9.1 for Windows XP on ARM64 (PiXPSP1's ARM64 port) with PiXPSP1's kit, tools/apps64, with
# SDL 1.2.15 and zlib, on Linux:
#   build.sh /path/to/scummvm-2.9.1 /path/to/SDL-1.2.15
# As pint/build.sh (the same patch, engines, create_project, SDL configuration and zlib), with: XP's headers and
# msvcrt.dll in place of the PINT SDK's; pint/include without what XP's headers or the kit have (stdint.h,
# inttypes.h, intrin.h, winresrc.h) and with its windows.h wrapper on XP's windows.h. Output: obj-arm64/scummvm.exe.
# ENGINES, JOBS as there. PIXPSP1: the PiXPSP1 checkout (default ~/repos/PiXPSP1); APPS64: its kit's directory.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
top=$(cd "$here/../.." && pwd)
usage="usage: build.sh scummvm-2.9.1 SDL-1.2.15"
fz=$(cd "${1:?$usage}" && pwd)
sdl=$(cd "${2:?$usage}" && pwd)
a64=${PIXPSP1:-$HOME/repos/PiXPSP1}/tools/apps64/a64.sh
kit=${APPS64:-/run/media/dani/BigDisk/pixp-apps64}/kit
# The engines create_project accepts with no external library but zlib, except four too big
# or slow for a Raspberry Pi under NT 4.0: Blade Runner, Ultima, mTropolis and Director.
engines=${ENGINES:-scumm,scumm_7_8,he,access,adl,agi,agos,agos2,bbvs,cge,cge2,chewy,cine,\
composer,cruise,dgds,draci,drascula,dreamweb,efh,gnap,gob,griffon,groovie,hopkins,hugo,\
illusions,kingdom,kyra,lol,eob,lab,lure,made,mads,mm,mm1,xeen,mohawk,riven,myst,mortevielle,\
neverhood,parallaction,pegasus,pink,plumbers,prince,private,queen,saga,ihnm,sci,sci32,\
sherlock,sky,startrek,supernova,sword1,sword2,teenagent,tinsel,toltecs,tony,toon,touche,\
trecision,tsage,tucker,twine,voyeur}
jobs=${JOBS:-4}
o=$fz/obj-arm64
rm -rf "$o"; mkdir -p "$o/proj" "$o/tools"
# ScummVM's project generator, for the source list, the defines and the engine tables.
(cd "$fz/devtools/create_project" && g++ -O1 -o "$o/tools/create_project" \
    create_project.cpp cmake.cpp codeblocks.cpp msvc.cpp msbuild.cpp xcode.cpp)
off=""
# No external libraries but zlib, and none of the features NT 4.0 or PINT can't have
# (OpenGL, the system dialogs of Vista, text to speech, cloud and network, language
# detection of Windows 2000) or that need data files not included (translations, MT-32).
for f in mad fribidi ogg vorbis flac png mpeg2 theoradec freetype2 jpeg fluidsynth libcurl \
         sdlnet hqscalers edgescalers 3d imgui mt32emu lua tinygl opengl opengl_game_classic \
         opengl_game_shaders taskbar cloud enet translation dialogs langdetect tts nasm; do
    off="$off --disable-$f"
done
(cd "$o/proj" && "$o/tools/create_project" "$fz" --msvc --msvc-version 17 --sdl1 \
    --use-windows-ansi --disable-all-engines --enable-engine="$engines" $off > create_project.log)
defs=$(sed -n 's/.*<PreprocessorDefinitions>\([^<]*\)<.*/\1/p' "$o/proj/ScummVM_Globalx86.props" |
    head -1 | tr ';' '\n' | grep -v '^%' | sed 's/^/-D/' | tr '\n' ' ')
for p in "$o"/proj/*.vcxproj; do
    sed -n 's/.*<ClCompile Include="\([^"]*\)".*/\1/p' "$p"
done | sed 's,\\,/,g; s,^'"$fz"'/,,' > "$o/svm.txt"
echo "$defs" > "$o/defines.txt"
echo "$(wc -l < "$o/svm.txt") ScummVM sources; $defs"

cp "$top/scummvm/sdl/SDL_config.h" "$sdl/include/SDL_config.h"
cp "$top/scummvm/sdl/csrc.txt" "$o/sdl.txt"
rm -rf "$o/zlib" "$o/inc"; cp -R "$top/filezilla/zlib" "$o/zlib"
cp -R "$here/../pint/include" "$o/inc"; rm -f "$o/inc/stdint.h" "$o/inc/inttypes.h" "$o/inc/intrin.h" "$o/inc/winresrc.h"
cp "$here/../pint/src/pint_crt.cpp" "$o/pint_crt.cpp"
# (windows.h: PINT's wrapper, on XP's windows.h of the kit in place of the SDK's, without its stand-ins for
# Internet Explorer 5's shlobj.h, which XP's own shlobj.h has: they would break it)
w=$(printf 'Z:%s/inc/windows.h' "$kit" | tr / '\\')
W="$w" awk '/^#include <Z:.*windows\.h>/ { print "#include <" ENVIRON["W"] ">"; next } /^\/\* shlobj\.h'"'"'s/ { skip = 1 } /^#endif \/\* RC_INVOKED/ { skip = 0 } !skip { print }' "$here/../pint/include/windows.h" > "$o/inc/windows.h"
grep -qF "$w" "$o/inc/windows.h"
cat > "$o/cc.sh" <<'CC'
# cc.sh FLAGS NAME SOURCE: compile SOURCE to $O/obj/NAME.obj with the flags in variable FLAGS.
eval "flags=\$$1"
cl $flags "$3" -Fo$O/obj/$2.obj > $O/log/$2.log 2>&1 ||
    { cat $O/log/$2.log; echo "COMPILE FAILED $3"; exit 255; }
CC

cd "$fz" && "$a64" '
set -e
o='"$o"' jobs='"$jobs"' sdl='"$sdl"'
D="-DWIN32 -D_WINDOWS -DNDEBUG -DRELEASE_BUILD '"$defs"'"
F="-nologo -c -W1 -GS- -Zc:sizedDealloc- -Zc:threadSafeInit- -Zc:tlsGuards-"
# ScummVM uses no exceptions: without them, MSVC 14 needs fewer helpers from the runtime.
X="$F -O2 -EHs-c- -GR -Zc:__cplusplus -utf-8 -std:c++17 -FIpint_svm.h"
I="-I$o/inc -I$o/proj -I. -Iengines -I$sdl/include -I$o/zlib"
# pint_crt.cpp without pint_svm.h, unoptimised (pint/build.sh says why).
CF="$F -O2 -I$o/inc -I$sdl/include"; CRT="$F -EHs-c- -Od -Oi-"; SVM="$X $I $D"; O=$o
export CF CRT SVM O
{
    for f in $(cat $o/sdl.txt); do echo "CF sdl_$(echo $f | tr / _ | sed "s/\.c\$//") $sdl/$f"; done
    for f in $o/zlib/*.c; do echo "CF zlib_$(basename $f .c) $f"; done
    echo "CRT pint_crt $o/pint_crt.cpp"
    for f in $(cat $o/svm.txt); do echo "SVM $(echo $f | tr / _ | sed "s/\.cpp\$//") $f"; done
} > $o/list
mkdir -p $o/obj $o/log
xargs -P$jobs -L1 sh $o/cc.sh < $o/list
rc -nologo -i $o/inc -i $o/proj -i . $D -fo $o/scummvm.res dists/scummvm.rc
# (a response file is not converted by the Wine wrapper: its paths as Windows paths)
{ ls $o/obj/*.obj; echo $o/scummvm.res; } | sed "s#^#Z:#; s#/#\\\\#g" > $o/link.rsp
link -nologo -subsystem:windows -OUT:$o/scummvm.exe @$o/link.rsp \
    kernel32.lib user32.lib gdi32.lib winmm.lib advapi32.lib shell32.lib ole32.lib imm32.lib \
    version.lib setupapi.lib > $o/link.log 2>&1 || { tail -60 $o/link.log; exit 1; }
'
ls -l "$o/scummvm.exe"
