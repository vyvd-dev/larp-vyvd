#!/bin/bash
# gta6 1: the plus10 build (2026-12-09). plus10 = plus9 + #4196 (alias pool host copies share memory on cards under
# 16 GiB under Wine; LARP_ALIAS_SHARE=0 undoes) + #4460 (command allocators let go after 120 s under Wine: RADV card
# memory growth ~5 GB/h; LARP_ALLOCATOR_RETIRE=0 undoes). #3767 #2207 #3324 were already in plus9.
# plus9 moved to gta6 2, plus8's package deleted (branch kept). Details: research/2026-12-09-plus10.md.
# Source: ~/Games/larp/src-plus6, branch plus10. Package: ~/Games/larp/plus10-build/Larp, laid on v1.2.4-linux.
git -C "$HOME/Games/larp/src-plus6" checkout -q plus10 || exit 1
env SRC="$HOME/Games/larp/src-plus6" OUT="$HOME/Games/larp/plus10-build" PULL=0 \
  REL="$HOME/Games/larp/v1.2.4-linux/extracted/Larp" \
  LABEL="v1.2.4-linux + 40 PRs + VRAM fix + #1871 FOV + tile race fix + #3251 #3256 #2219 + perf #3740 #3569 #3570 #3571 #3462 + F10 frame rate #3480 #3563 + #4196 alias share 16 GiB on Wine + #4460 allocator retire (plus10)" "$(dirname "$(readlink -f "$0")")/larp-build.sh" || exit 1
# The release run.sh sets LARP_FRAME_RATE=60 when unset, which fixes the F10 cap: leave it unset.
sed -i 's|^export LARP_FRAME_RATE="${LARP_FRAME_RATE:-60}"$|if [[ -n "${LARP_FRAME_RATE:-}" ]]; then export LARP_FRAME_RATE; fi   # unset: the F10 Frame-rate cap rules (gta6 patch; run.sh is set -e)|' \
  "$HOME/Games/larp/plus10-build/Larp/linux/run.sh"
grep -q "gta6 patch" "$HOME/Games/larp/plus10-build/Larp/linux/run.sh" || { echo "run.sh frame-rate patch did not apply"; exit 1; }
