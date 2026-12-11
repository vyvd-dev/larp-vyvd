#!/bin/bash
# The FG-fix build (scripts/larp-fgfix-build.sh: v1.2.3-linux + PR #2318) plus six open upstream PRs (2026-12-08):
#   #2708 DualSense output reports resent when they fail (stuck rumble / stiff triggers)
#   #1864 staged descriptor slots nulled before their memory is freed (GPU page-fault crash class, #1761)
#   #2257 wave32 lane number on 64-lane RADV waves (banded, flickering glass)
#   #2187 freed buffer slots held, t255 loads guarded (stability)
#   #2018 LARP_MIP_BIAS (opt-in sharper textures while upscaling)    #2563 F10 draw distance / crowd / traffic sliders
# Source: ~/Games/larp/src-fgfix2 (worktree of git-main, branch fgfix2-v1.2.3-linux). Package: ~/Games/larp/fgfix2-build/Larp.
# Run: gta6 5. Review list: research/2026-12-08-open-prs.md.
exec env SRC="$HOME/Games/larp/src-fgfix2" OUT="$HOME/Games/larp/fgfix2-build" PULL=0 \
  LABEL="v1.2.3-linux+PR2318+2708+1864+2257+2187+2018+2563" "$(dirname "$(readlink -f "$0")")/larp-build.sh"
