#!/bin/bash
# gta6 1: the plus11 build (2026-12-09). plus11 = plus10 + the subagent review's top 8 (research/2026-12-09-shortlist-review.md):
# #3416 range allocator lock (long-session crash), #3700 texture heap refusal without walking free pieces, #716 indirect
# dispatches split in four (stale 16x16 tiles), #3535 LARP_KILLS_GO_ON (opt-in, foliage outlines), #3426 faster cold
# shader lowering, #2259 COPY_SOURCE barrier (black phone photos), #447 Wine alignment / null RTV / copy barrier
# (4 KiB placement kept on; LARP_WINE_NO_4K=1 = the PR's off), #3205 larp.exe told it is Windows 11 (FSR 4 FG).
# plus10 moved to gta6 2, plus9's package deleted (branch kept). Details: research/2026-12-09-plus11.md.
# Source: ~/Games/larp/src-plus6, branch plus11. Package: ~/Games/larp/plus11-build/Larp, laid on v1.2.4-linux.
git -C "$HOME/Games/larp/src-plus6" checkout -q plus11 || exit 1
env SRC="$HOME/Games/larp/src-plus6" OUT="$HOME/Games/larp/plus11-build" PULL=0 \
  REL="$HOME/Games/larp/v1.2.4-linux/extracted/Larp" \
  LABEL="v1.2.4-linux + 40 PRs + VRAM fix + #1871 FOV + tile race fix + #3251 #3256 #2219 + perf #3740 #3569 #3570 #3571 #3462 + F10 frame rate #3480 #3563 + #4196 alias share 16 GiB on Wine + #4460 allocator retire + #3416 #3700 #716 #3535 #3426 #2259 #447 #3205 (plus11)" "$(dirname "$(readlink -f "$0")")/larp-build.sh" || exit 1
# The release run.sh sets LARP_FRAME_RATE=60 when unset, which fixes the F10 cap: leave it unset.
sed -i 's|^export LARP_FRAME_RATE="${LARP_FRAME_RATE:-60}"$|if [[ -n "${LARP_FRAME_RATE:-}" ]]; then export LARP_FRAME_RATE; fi   # unset: the F10 Frame-rate cap rules (gta6 patch; run.sh is set -e)|' \
  "$HOME/Games/larp/plus11-build/Larp/linux/run.sh"
grep -q "gta6 patch" "$HOME/Games/larp/plus11-build/Larp/linux/run.sh" || { echo "run.sh frame-rate patch did not apply"; exit 1; }
# #3205 changes linux/run.sh and common.sh, but the package's linux/ is the release's: take ours from the source and
# put back the 2026-12-07 hand patch (an empty LARP_UPSCALER_SCALE leaves the mode to F10) before the frame-rate patch.
L="$HOME/Games/larp/plus11-build/Larp/linux"
cp "$HOME/Games/larp/src-plus6/linux/run.sh" "$HOME/Games/larp/src-plus6/linux/common.sh" "$L/"
sed -i 's|^      export LARP_UPSCALER_SCALE="${LARP_UPSCALER_SCALE:-balanced}"$|      # patched 2026-12-07 for the player: ":-" became "-", so an empty LARP_UPSCALER_SCALE leaves the mode to F10\n      export LARP_UPSCALER_SCALE="${LARP_UPSCALER_SCALE-balanced}"|' "$L/run.sh"
grep -q 'LARP_UPSCALER_SCALE-balanced' "$L/run.sh" || { echo "run.sh upscaler patch did not apply"; exit 1; }
sed -i 's|^      export LARP_UPSCALER="${LARP_UPSCALER:-fsr}"$|      export LARP_UPSCALER="${LARP_UPSCALER-fsr}"   # gta6 patch 2026-12-10: empty LARP_UPSCALER leaves the upscaler to F10|' "$L/run.sh"
grep -q 'LARP_UPSCALER-fsr' "$L/run.sh" || { echo "run.sh upscaler-choice patch did not apply"; exit 1; }
sed -i 's|^export LARP_FRAME_RATE="${LARP_FRAME_RATE:-60}"$|if [[ -n "${LARP_FRAME_RATE:-}" ]]; then export LARP_FRAME_RATE; fi   # unset: the F10 Frame-rate cap rules (gta6 patch; run.sh is set -e)|' "$L/run.sh"
grep -q "gta6 patch" "$L/run.sh" || { echo "run.sh frame-rate patch did not apply"; exit 1; }
grep -q larp_prefix_set_win11 "$L/run.sh" "$L/common.sh" || { echo "#3205 not in the package"; exit 1; }
