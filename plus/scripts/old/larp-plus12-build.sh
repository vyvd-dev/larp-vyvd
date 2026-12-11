#!/bin/bash
# gta6 1: the plus12 build (2026-12-09). plus12 = plus11 + #3045 (last 3 detile commits), #3785 (water tile shader:
# LDS barriers; that one shader rebuilds), #2673 (async non-lasting pipelines after world load, opt-in
# LARP_ASYNC_PIPELINES=1), #4195 (WS_POPUP for borderless fullscreen under Wine/KWin), #3859 (heap feed in 8 shards,
# bytes outside the lock; LARP_OPT_FEED_UNLOCKED=0 undoes), #2784 (no fixed kept-mips ceiling: the card's budget only;
# LARP_KEPT_MIPS_MB=512 restores the old cap). plus11 moved to gta6 2, plus10's package deleted (branch kept).
# Details: research/2026-12-09-plus12.md. plus11's notes (linux/ scripts, #447) still apply: see larp-plus11-build.sh.
# Source: ~/Games/larp/src-plus6, branch plus12. Package: ~/Games/larp/plus12-build/Larp, laid on v1.2.4-linux.
git -C "$HOME/Games/larp/src-plus6" checkout -q plus12 || exit 1
env SRC="$HOME/Games/larp/src-plus6" OUT="$HOME/Games/larp/plus12-build" PULL=0 \
  REL="$HOME/Games/larp/v1.2.4-linux/extracted/Larp" \
  LABEL="v1.2.4-linux + 40 PRs + VRAM fix + #1871 FOV + tile race fix + #3251 #3256 #2219 + perf #3740 #3569 #3570 #3571 #3462 + F10 frame rate #3480 #3563 + #4196 alias share 16 GiB on Wine + #4460 allocator retire + #3416 #3700 #716 #3535 #3426 #2259 #447 #3205 + #3045 #3785 #2673 #4195 #3859 #2784 (plus12)" "$(dirname "$(readlink -f "$0")")/larp-build.sh" || exit 1
# The release run.sh sets LARP_FRAME_RATE=60 when unset, which fixes the F10 cap: leave it unset.
sed -i 's|^export LARP_FRAME_RATE="${LARP_FRAME_RATE:-60}"$|if [[ -n "${LARP_FRAME_RATE:-}" ]]; then export LARP_FRAME_RATE; fi   # unset: the F10 Frame-rate cap rules (gta6 patch; run.sh is set -e)|' \
  "$HOME/Games/larp/plus12-build/Larp/linux/run.sh"
grep -q "gta6 patch" "$HOME/Games/larp/plus12-build/Larp/linux/run.sh" || { echo "run.sh frame-rate patch did not apply"; exit 1; }
# #3205 changes linux/run.sh and common.sh, but the package's linux/ is the release's: take ours from the source and
# put back the 2026-12-07 hand patch (an empty LARP_UPSCALER_SCALE leaves the mode to F10) before the frame-rate patch.
L="$HOME/Games/larp/plus12-build/Larp/linux"
cp "$HOME/Games/larp/src-plus6/linux/run.sh" "$HOME/Games/larp/src-plus6/linux/common.sh" "$L/"
sed -i 's|^      export LARP_UPSCALER_SCALE="${LARP_UPSCALER_SCALE:-balanced}"$|      # patched 2026-12-07 for the player: ":-" became "-", so an empty LARP_UPSCALER_SCALE leaves the mode to F10\n      export LARP_UPSCALER_SCALE="${LARP_UPSCALER_SCALE-balanced}"|' "$L/run.sh"
grep -q 'LARP_UPSCALER_SCALE-balanced' "$L/run.sh" || { echo "run.sh upscaler patch did not apply"; exit 1; }
sed -i 's|^      export LARP_UPSCALER="${LARP_UPSCALER:-fsr}"$|      export LARP_UPSCALER="${LARP_UPSCALER-fsr}"   # gta6 patch 2026-12-10: empty LARP_UPSCALER leaves the upscaler to F10|' "$L/run.sh"
grep -q 'LARP_UPSCALER-fsr' "$L/run.sh" || { echo "run.sh upscaler-choice patch did not apply"; exit 1; }
sed -i 's|^export LARP_FRAME_RATE="${LARP_FRAME_RATE:-60}"$|if [[ -n "${LARP_FRAME_RATE:-}" ]]; then export LARP_FRAME_RATE; fi   # unset: the F10 Frame-rate cap rules (gta6 patch; run.sh is set -e)|' "$L/run.sh"
grep -q "gta6 patch" "$L/run.sh" || { echo "run.sh frame-rate patch did not apply"; exit 1; }
grep -q larp_prefix_set_win11 "$L/run.sh" "$L/common.sh" || { echo "#3205 not in the package"; exit 1; }
