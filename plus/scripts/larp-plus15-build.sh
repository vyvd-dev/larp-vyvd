#!/bin/bash
# gta6 1: the plus15 build (2026-12-12). plus15 = plus14 + the frame-pacer panic fix (ef8acdaf) + 16 open upstream PRs
# from the 2026-12-12 OpenJev check (#5914 #6110 #6194 #6164 #6124 #6050 #6120 #5924 #6188 #5980 #6203, hand-merged
# #5996 #5930 #6031 #5918 #6026). plus14 moved to gta6 2. Details: research/2026-12-12-plus15.md.
# plus14's notes still apply (run.sh patches, OptiScaler below).
# Source: ~/Games/larp/src-plus6, branch plus15. Package: ~/Games/larp/plus15-build/Larp, laid on v1.2.4-linux.
git -C "$HOME/Games/larp/src-plus6" checkout -q plus15 || exit 1
env FAST=1 SRC="$HOME/Games/larp/src-plus6" OUT="$HOME/Games/larp/plus15-build" PULL=0 \
  REL="$HOME/Games/larp/v1.2.4-linux/extracted/Larp" \
  LABEL="v1.2.4-linux + 40 PRs + VRAM fix + #1871 FOV + tile race fix + #3251 #3256 #2219 + perf #3740 #3569 #3570 #3571 #3462 + F10 frame rate #3480 #3563 + #4196 alias share 16 GiB on Wine + #4460 allocator retire + #3416 #3700 #716 #3535 #3426 #2259 #447 #3205 + #3045 #3785 #2673 #4195 #3859 #2784 + #4633 #5248 + 2026-12-11 picks + 2026-12-12 picks (plus15)" "$(dirname "$(readlink -f "$0")")/larp-build.sh" || exit 1
# The release run.sh sets LARP_FRAME_RATE=60 when unset, which fixes the F10 cap: leave it unset.
sed -i 's|^export LARP_FRAME_RATE="${LARP_FRAME_RATE:-60}"$|if [[ -n "${LARP_FRAME_RATE:-}" ]]; then export LARP_FRAME_RATE; fi   # unset: the F10 Frame-rate cap rules (gta6 patch; run.sh is set -e)|' \
  "$HOME/Games/larp/plus15-build/Larp/linux/run.sh"
grep -q "gta6 patch" "$HOME/Games/larp/plus15-build/Larp/linux/run.sh" || { echo "run.sh frame-rate patch did not apply"; exit 1; }
# #3205 changes linux/run.sh and common.sh, but the package's linux/ is the release's: take ours from the source and
# put back the 2026-12-07 hand patch (an empty LARP_UPSCALER_SCALE leaves the mode to F10) before the frame-rate patch.
L="$HOME/Games/larp/plus15-build/Larp/linux"
cp "$HOME/Games/larp/src-plus6/linux/run.sh" "$HOME/Games/larp/src-plus6/linux/common.sh" "$L/"
sed -i 's|^      export LARP_UPSCALER_SCALE="${LARP_UPSCALER_SCALE:-balanced}"$|      # patched 2026-12-07: ":-" became "-", so an empty LARP_UPSCALER_SCALE leaves the mode to F10\n      export LARP_UPSCALER_SCALE="${LARP_UPSCALER_SCALE-balanced}"|' "$L/run.sh"
grep -q 'LARP_UPSCALER_SCALE-balanced' "$L/run.sh" || { echo "run.sh upscaler patch did not apply"; exit 1; }
sed -i 's|^      export LARP_UPSCALER="${LARP_UPSCALER:-fsr}"$|      export LARP_UPSCALER="${LARP_UPSCALER-fsr}"   # gta6 patch 2026-12-10: empty LARP_UPSCALER leaves the upscaler to F10|' "$L/run.sh"
grep -q 'LARP_UPSCALER-fsr' "$L/run.sh" || { echo "run.sh upscaler-choice patch did not apply"; exit 1; }
sed -i 's|^export LARP_FRAME_RATE="${LARP_FRAME_RATE:-60}"$|if [[ -n "${LARP_FRAME_RATE:-}" ]]; then export LARP_FRAME_RATE; fi   # unset: the F10 Frame-rate cap rules (gta6 patch; run.sh is set -e)|' "$L/run.sh"
grep -q "gta6 patch" "$L/run.sh" || { echo "run.sh frame-rate patch did not apply"; exit 1; }
grep -q larp_prefix_set_win11 "$L/run.sh" "$L/common.sh" || { echo "#3205 not in the package"; exit 1; }
# OptiScaler (upscaling only, gta6 1): the package is made fresh each build, so put its files back from plus13's bin.
S="$HOME/Games/larp/plus13-build/Larp/bin"; D="$HOME/Games/larp/plus15-build/Larp/bin"
(cd "$S" && cp -a amd_fidelityfx_*.dll dlssg_to_fsr3_amd_is_better.dll dxgi.dll fakenvapi.dll fakenvapi.ini libxell.dll libxess*.dll OptiScaler.ini optiscaler-files "$D/") || { echo "OptiScaler files not copied"; exit 1; }
