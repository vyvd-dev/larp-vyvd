#!/bin/bash
# larp v1.2.3-linux (the source of the v1.2.3-linux.1 release's larp.exe) plus upstream PR #2318
# (fix(fsrfg): FSR frame generation on older FidelityFX runtimes + HDR10): the Linux SDK 2.4.0 DLLs register
# frame generation as 4.0.1 and refuse larp's 4.0.2 request (FidelityFX error 6). Same fix as StormicK/larp-amd-linux.
# Source: ~/Games/larp/src-fgfix (git worktree of git-main, branch fgfix-v1.2.3-linux, 3 cherry-picked commits).
# Package: ~/Games/larp/fgfix-build/Larp. Run: gta6 4.
exec env SRC="$HOME/Games/larp/src-fgfix" OUT="$HOME/Games/larp/fgfix-build" PULL=0 LABEL="v1.2.3-linux+PR2318" \
  "$(dirname "$(readlink -f "$0")")/larp-build.sh"
