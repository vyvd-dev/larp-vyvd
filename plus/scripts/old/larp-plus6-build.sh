#!/bin/bash
# gta6 6: v1.2.4-linux + every open upstream PR that helps this PC (checked 2026-12-08).
# Source: ~/Games/larp/src-plus6 (clone of git-main, branch plus6-v1.2.4-linux; `git log v1.2.4-linux..` lists
# each PR). Package: ~/Games/larp/plus6-build/Larp, laid on the v1.2.4-linux release (~/Games/larp/v1.2.4-linux).
# PR list and what was skipped: research/2026-12-08-v1.2.4-and-new-prs.md.
git -C "$HOME/Games/larp/src-plus6" checkout -q plus6-v1.2.4-linux || exit 1
exec env SRC="$HOME/Games/larp/src-plus6" OUT="$HOME/Games/larp/plus6-build" PULL=0 \
  REL="$HOME/Games/larp/v1.2.4-linux/extracted/Larp" \
  LABEL="v1.2.4-linux+40 PRs + larp-amd 88c323f (plus6)" "$(dirname "$(readlink -f "$0")")/larp-build.sh"
