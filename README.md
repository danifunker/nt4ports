# nt4ports

Ports of applications to Windows NT 4.0 on non-x86 CPUs: Alpha, MIPS, PowerPC and ARM
([PINT](https://github.com/tenox7/PINT), NT 4.0 on the Raspberry Pi).

These are unofficial ports, not from the original authors. Each folder is under that
project's own licence. Most hold patches and new files, not a copy of the upstream source;
`filezilla` has its source, unchanged in the commit that added it.

| App | Alpha | ARM (PINT) | MIPS | PowerPC | ARM64 (XP, PiXPSP1) |
|---|---|---|---|---|---|
| [7-Zip 9.20](7zip/) | Built and tested | Built, tested in QEMU | Built | Built and tested | Built |
| [Notepad++ 3.3](notepad++/) | Built and tested | Built, tested in QEMU | Built | Built and tested | Built |
| [UnixBench](unixbench/) | Built, tested on the MiSTer core | Built, tested in QEMU | Built | Built, tested on the MiSTer core | Built (byte-unixbench) |
| [FileZilla 2.2.32](filezilla/) | Built | Built, tested in QEMU | Built | Built, tested in QEMU | Built |
| [Neko Project II (np2_gdi)](np2_gdi/) | Built | Built, tested in QEMU | Built | Built, tested in QEMU | Built |
| [ScummVM 0.6.1](scummvm/) | Built | Built, tested in QEMU | Built | Built, tested in QEMU | — |
| [ScummVM 1.2.1](scummvm-1.2/) | Built, tested on the MiSTer core | — | — | — | — |
| [ScummVM 2.9.1](scummvm-2.9/) | — | Built, tested in QEMU | — | — | Built |

[PiBGInfo](pibginfo/) is not a port: a small program of the
[PiXPSP1](https://github.com/danifunker/PiXPSP1) port (Windows XP on the Raspberry Pi) that writes what the
machine is on the desktop wallpaper; one C file for any NT, built there for 32-bit ARM and ARM64.

Every app but ScummVM 1.2.1 and 2.9.1 builds for Alpha, MIPS and PowerPC on Linux with
[tenox7/ntsdk](https://github.com/tenox7/ntsdk), with no NT machine: `7zip/ntsdk`,
`notepad++/ntsdk`, `unixbench/portable/build-ntsdk.sh`, `filezilla/nt4/build.sh`,
`np2_gdi/ntsdk` and `scummvm/ntsdk`. ARM
uses the PINT SDK, as ntsdk has no ARM target; notes for building on PINT are in
[pint/](pint/).

ARM64 is Windows XP SP1 on ARM64, the 64-bit port of PiXPSP1 (the Raspberry
Pi 4 and QEMU virt): native PE32+ programs against XP's own msvcrt.dll (and mfc42.dll for
FileZilla), built on Linux with PiXPSP1's `tools/apps64` kit by `7zip/arm64`, `notepad++/arm64`,
`filezilla/nt4/build-arm64.sh`, `np2_gdi/arm64` and `scummvm-2.9/arm64`. Their package scripts make the
release zips `*-xp-arm64.zip` beside the NT 4.0 ones. The 64-bit fixes these programs needed are patches
(`7zip`, `notepad++`, `np2_gdi`) or `_WIN64` branches that leave the NT 4.0 builds as they were. Built, not
yet run.

ScummVM comes three times: 0.6.1 for all four CPUs, patched for Visual C++ 4.1; 1.2.1, the
first with Sierra's SCI games, for Alpha only, patched for the Visual C++ 6.0 of the Alpha
CD (too much for 4.1); and 2.9.1 for ARM only, which needs the modern compiler of the PINT
SDK. 1.2.1 was tested on the AlphaStation 200 FPGA core on a MiSTer.
