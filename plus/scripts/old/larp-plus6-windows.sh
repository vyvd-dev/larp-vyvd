#!/bin/bash
# Windows package of gta6 1 (plus8): an official v1.2.4 Windows release (series-x.cmd, configure.cmd, launch.ps1, ...)
# with larp.exe and shader-replace from ~/Games/larp/plus8-build/Larp (run scripts/larp-plus8-build.sh first).
#   VENDOR=amd    (default) on the v1.2.4-amd release    -> ~/Games/larp/plus6-windows/
#   VENDOR=nvidia           on the v1.2.4 release (NVIDIA) -> ~/Games/larp/plus6-windows-nvidia/
# Both get the same exe: it checks the GPU at start and turns the AMD workarounds on only for an AMD card.
# The zip also goes to the project's distro/ folder.
set -e
P="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
B=~/Games/larp/plus8-build/Larp
case "${VENDOR:-amd}" in
  amd)    O=~/Games/larp/plus6-windows;        W=~/Games/larp/v1.2.4-amd-windows; TAG=v1.2.4-amd
          Z=larp-v1.2.4-amd-windows-amd-FULL.zip; NAME="Windows AMD"; ZIP=larp-v1.2.4-amd-plus40PRs-windows.zip ;;
  nvidia) O=~/Games/larp/plus6-windows-nvidia; W=~/Games/larp/v1.2.4-windows;     TAG=v1.2.4
          Z=larp-v1.2.4-windows-FULL.zip; NAME="Windows NVIDIA"; ZIP=larp-v1.2.4-nvidia-plus40PRs-windows.zip ;;
  *) echo "VENDOR is amd or nvidia"; exit 1 ;;
esac
[ -d $W/extracted/Larp ] || { mkdir -p $W && cd $W && curl -sLO https://github.com/larpcity/larp/releases/download/$TAG/$Z && unzip -q $Z -d extracted; }
rm -rf $O; mkdir -p $O; cp -a --reflink=auto $W/extracted/Larp $O/Larp
cp $B/bin/larp.exe $O/Larp/bin/larp.exe; rm -rf $O/Larp/bin/shader-replace; cp -a $B/bin/shader-replace $O/Larp/bin/
{ echo "LarpCity $TAG - $NAME, local build: v1.2.4-linux + 40 open PRs + VRAM fix + #1871 FOV (plus8, see PRS.txt)"; cat $B/BUILD.txt; echo
  tail -n +2 $W/extracted/Larp/BUILD.txt | sed 's/^/release base: /'; } > $O/Larp/BUILD.txt
git -C ~/Games/larp/src-plus6 log --reverse --format="%s" v1.2.4-linux..plus8 > $O/Larp/PRS.txt
cd $O && rm -f $ZIP && zip -qr $ZIP Larp && mkdir -p "$P/distro" && cp $ZIP "$P/distro/" && echo "$P/distro/$ZIP"
