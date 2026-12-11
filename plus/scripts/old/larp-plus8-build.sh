#!/bin/bash
# gta6 1: the plus8 build (2026-12-08 evening). the player found gta6 6 (plus6) ran better than plus7 (gta6 1 then: metal
# shimmer, lower fps), so plus8 = plus6 (v1.2.4-linux + 40 PRs + larp-amd 88c323f VRAM fix) + PR #1871 (first-person
# and vehicle FOV in F10, 70-120 Hor+; conflicts with #2563's density sliders resolved). plus7 stays as gta6 2.
# Source: ~/Games/larp/src-plus6, branch plus8. Package: ~/Games/larp/plus8-build/Larp, laid on v1.2.4-linux.
git -C "$HOME/Games/larp/src-plus6" checkout -q plus8 || exit 1
exec env SRC="$HOME/Games/larp/src-plus6" OUT="$HOME/Games/larp/plus8-build" PULL=0 \
  REL="$HOME/Games/larp/v1.2.4-linux/extracted/Larp" \
  LABEL="v1.2.4-linux + 40 PRs + VRAM fix + #1871 FOV (plus8)" "$(dirname "$(readlink -f "$0")")/larp-build.sh"
