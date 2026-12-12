#!/bin/bash
# Build larp from the newest commit of larpcity/larp `main` and lay it out as a runnable package.
#   1. git pull ~/Games/larp/git-main (network, outside the sandbox)
#   2. crates (network) and an offline release build in the sandbox of scripts/cross-build.sh,
#      shaders compiled by Microsoft's Linux dxc (build-cache/dxc, v1.10.2611)
#   3. package ~/Games/larp/git-build/Larp = the release package (its linux/ scripts, bin/fsr, dlss,
#      D3D12, runtime DLLs) with bin/larp.exe and bin/shader-replace from this build.
# main has no linux/ folder: the scripts come from the newest Linux release (REL below).
# Other sources: SRC=<checkout> OUT=<package folder> PULL=0 LABEL=<name> (the FG-fix build: scripts/larp-fgfix-build.sh).
# FAST=1 (2026-12-11, from skuza-oss/vodka's release build): fat LTO, one codegen unit, -C target-cpu=x86-64-v3
# (AVX2: the PC's Ryzen 7 5800X has it; an exe built so will not start on a CPU without AVX2). Slower build.
# Log: ~/Games/larp/git-build/build.log. Run: (or git-build/Larp/linux/run.sh).
set -o pipefail
P="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
B="$P/scripts/cross-build.sh"; S="${SRC:-$HOME/Games/larp/git-main}"; D="$P/build-cache/dxc"
REL="${REL:-$HOME/Games/larp/v1.2.3-linux.1/extracted/Larp}"
OUT="${OUT:-$HOME/Games/larp/git-build}"; W="$S/target/x86_64-pc-windows-msvc/release"
mkdir -p "$OUT"
[ "${PULL:-1}" = 1 ] && { git -C "$S" pull --ff-only -q || exit 1; }
echo "commit: $(git -C "$S" log -1 --format='%h %cI %s')"
NET=1 "$B" "$S" cargo fetch --locked || exit 1
# Paths baked into the exe (panic messages) are remapped, so it carries no home folder or user name (2026-12-12).
REMAP="--remap-path-prefix=$HOME=/build"   # one prefix without spaces (RUSTFLAGS splits on spaces; the project path has some)
FASTENV=(CARGO_TARGET_X86_64_PC_WINDOWS_MSVC_RUSTFLAGS="$REMAP")
[ "${FAST:-0}" = 1 ] && FASTENV=(CARGO_PROFILE_RELEASE_LTO=fat CARGO_PROFILE_RELEASE_CODEGEN_UNITS=1
  CARGO_TARGET_X86_64_PC_WINDOWS_MSVC_RUSTFLAGS="-C target-cpu=x86-64-v3 $REMAP")
"$B" "$S" env DXC="$D/bin/dxc" LD_LIBRARY_PATH="$D/lib" "${FASTENV[@]}" \
    cargo xwin build --release --locked --offline -p larp --target x86_64-pc-windows-msvc \
    2>&1 | tee "$OUT/build.log" | tail -3 || exit 1
[ -f "$W/larp.exe" ] || { echo "no larp.exe at $W"; exit 1; }
SR="$(find "$S/target" -maxdepth 4 -type d -name shader-replace | head -1)"
[ -n "$SR" ] || { echo "no shader-replace folder under $S/target"; exit 1; }
# fresh package each build: reflink copy of the release, then this build's exe and shaders
rm -rf "$OUT/Larp.new"; cp -a --reflink=auto "$REL" "$OUT/Larp.new"
cp "$W/larp.exe" "$OUT/Larp.new/bin/larp.exe"
# Debug symbols of this exe, kept beside the package (not in it) so a crash address in crashes.log can be named:
#   llvm-symbolizer --obj=$OUT/Larp/bin/larp.exe 0x140XXXXXX  (pdb found via $OUT/larp.pdb copy next to the exe)
cp "$W/larp.pdb" "$OUT/larp.pdb" 2>/dev/null || echo "no larp.pdb at $W"
rm -rf "$OUT/Larp.new/bin/shader-replace"; cp -a "$SR" "$OUT/Larp.new/bin/shader-replace"
{ git -C "$S" log -1 --format="larp ${LABEL:-main} %H (%cI)"; echo "built $(date -u -Iseconds)"; } > "$OUT/Larp.new/BUILD.txt"
rm -rf "$OUT/Larp"; mv "$OUT/Larp.new" "$OUT/Larp"
echo "package: $OUT/Larp ($(cat "$OUT/Larp/BUILD.txt"))"
