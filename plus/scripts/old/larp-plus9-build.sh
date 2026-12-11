#!/bin/bash
# gta6 1: the plus9 build (2026-12-09). plus9 = plus8 + larp-amd be97eb58 (graphics queue waits for copy-queue writes
# before tile mappings: RX 9070 XT page faults, larp-amd issue 698; LARP_TILES_AFTER_COPIES=0 off) + #3251 (SSR 4x4
# squares; changes shaders) + #3256 (no host device during shader replacement) + #2219 (pipeline cache race).
# 2026-12-09 later: + #3740 (2 shader compilers once in play), #3569 (targeted barriers), #3570 (submit CPU work),
# #3571 (upload heap churn), #3462 (buffer pooling); plus9-v1 tag = before them.
# 2026-12-09: frame rate set in game (F10 Frame-rate cap: 30 40 60 120 240 uncap): #3480 (uncap) + #3563 (a change
# applies at once); linux/run.sh no longer forces LARP_FRAME_RATE=60 (patched below after the package is laid).
# plus8 moved to gta6 2. Details: research/2026-12-09-plus9.md.
# Source: ~/Games/larp/src-plus6, branch plus9. Package: ~/Games/larp/plus9-build/Larp, laid on v1.2.4-linux.
git -C "$HOME/Games/larp/src-plus6" checkout -q plus9 || exit 1
env SRC="$HOME/Games/larp/src-plus6" OUT="$HOME/Games/larp/plus9-build" PULL=0 \
  REL="$HOME/Games/larp/v1.2.4-linux/extracted/Larp" \
  LABEL="v1.2.4-linux + 40 PRs + VRAM fix + #1871 FOV + tile race fix + #3251 #3256 #2219 + perf #3740 #3569 #3570 #3571 #3462 + F10 frame rate #3480 #3563 (plus9)" "$(dirname "$(readlink -f "$0")")/larp-build.sh" || exit 1
# The release run.sh sets LARP_FRAME_RATE=60 when unset, which fixes the F10 cap: leave it unset.
sed -i 's|^export LARP_FRAME_RATE="${LARP_FRAME_RATE:-60}"$|if [[ -n "${LARP_FRAME_RATE:-}" ]]; then export LARP_FRAME_RATE; fi   # unset: the F10 Frame-rate cap rules (gta6 patch; run.sh is set -e)|' \
  "$HOME/Games/larp/plus9-build/Larp/linux/run.sh"
grep -q "gta6 patch" "$HOME/Games/larp/plus9-build/Larp/linux/run.sh" || { echo "run.sh frame-rate patch did not apply"; exit 1; }
