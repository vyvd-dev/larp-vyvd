#!/bin/bash
# gta6 1: the plus7 build (2026-12-08, the player's "last pass before a good chunk of gameplay").
#   plus6 (v1.2.4-linux + 40 PRs + larp-amd 88c323f VRAM fix)
#   + v1.2.5 (the reviewed Cache: NONE stability fixes, merged)
#   + main's fixes the v1.2.4 line lacked (12 commits; #3196 hand-ported)
#   + 12 open PRs: #3438 #3251 #3372 #3330 #3328 #3256 #3326 #3291 #3236 #3170 #3426, #3362 hand-ported
# Source: ~/Games/larp/src-plus6, branch plus7 (`git log plus6-v1.2.4-linux..plus7`). Package:
# ~/Games/larp/plus7-build/Larp, laid on the v1.2.4-linux release. Picks and skips:
# research/2026-12-08-plus7-last-pass.md.
git -C "$HOME/Games/larp/src-plus6" checkout -q plus7 || exit 1
exec env SRC="$HOME/Games/larp/src-plus6" OUT="$HOME/Games/larp/plus7-build" PULL=0 \
  REL="$HOME/Games/larp/v1.2.4-linux/extracted/Larp" \
  LABEL="v1.2.4-linux + v1.2.5 + main + 53 PRs (plus7)" "$(dirname "$(readlink -f "$0")")/larp-build.sh"
