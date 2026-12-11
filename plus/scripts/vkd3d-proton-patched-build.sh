#!/bin/bash
# Builds vkd3d-proton from source with the two RADV patches from the Bad3r/larp fork (2026-12-10), for gta6 a (plus13a)
# only. We never use Bad3r's prebuilt DLLs: the patches are read (patches/vkd3d-proton/, 68 lines) and built here.
#   vkd3d-proton-wave32.patch: VKD3D_FORCE_WAVE32=1 caps WaveLaneCountMax at 32 and forces the minimum subgroup size
#     (inert unless that variable is set); also bumps the shader interface key, so old pipeline caches are not reused.
#   dxil-spirv-typed-uav-coherence.patch: typed buffers in shaders that need UAV coherence across group barriers are
#     treated as read-write, so reads are not reordered across the barrier (stale reads: face/skinning artifacts).
# Base: vkd3d-proton 16ff748b (v3.2), the build GE-Proton11-17 ships (play.log: pipeline blobs build=16ff748bd71a866),
# so the patches are the only difference from what gta6 1/2 run. (Bad3r's DLLs were 71cae091, 16 commits older.)
# Network only for the clone and meson (pip venv); the build runs in a bubblewrap sandbox without network.
# Output: ~/Games/larp/vkd3d-proton-build/inst/x64/{d3d12,d3d12core}.dll. larp-plus13a-build.sh copies them into the
# package's bin/ beside larp.exe (Wine loads native DLLs from the exe's folder first): nothing goes into GE-Proton or
# the prefix ~/.local/share/larp.
set -eo pipefail
P="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
W="$HOME/Games/larp/vkd3d-proton-build"; COMMIT=16ff748bd71a8662ac993fdf66f79370357608c4
mkdir -p "$W"
[ -d "$W/src/.git" ] || git clone -q https://github.com/HansKristian-Work/vkd3d-proton.git "$W/src"
[ -x "$W/venv/bin/meson" ] || { python3 -m venv "$W/venv" && "$W/venv/bin/pip" -q install meson; }
cd "$W/src"
git -C subprojects/dxil-spirv checkout -q . 2>/dev/null || true
git checkout -q -f "$COMMIT"
git submodule update -q --init --recursive
git apply "$P/patches/vkd3d-proton/vkd3d-proton-wave32.patch"
git -C subprojects/dxil-spirv apply "$P/patches/vkd3d-proton/dxil-spirv-typed-uav-coherence.patch"
rm -rf "$W/build-x64" "$W/inst"
bwrap --ro-bind / / --dev /dev --proc /proc --tmpfs /tmp --tmpfs /run --bind "$W" "$W" --unshare-net --unshare-pid \
  --die-with-parent --chdir "$W/src" --setenv PATH "$W/venv/bin:/usr/bin" bash -c \
  'meson setup --cross-file build-win64.txt --buildtype release --strip --prefix "$PWD/../inst" --bindir x64 --libdir x64 ../build-x64 >../setup.log 2>&1 && ninja -C ../build-x64 install >../build.log 2>&1'
ls -l "$W/inst/x64/d3d12.dll" "$W/inst/x64/d3d12core.dll"
