#!/bin/bash
# gta6 a: the plus13a build (2026-12-10). plus13a = plus13 + the parts of the Bad3r/larp fork worth having on AMD/Linux:
#   - vkd3d-proton 3.2 (GE-Proton11-17's own commit) + Bad3r's two RADV patches, built from source by
#     scripts/vkd3d-proton-patched-build.sh, put in this package's bin/ beside larp.exe (game-only; GE-Proton and the
#     prefix are untouched). Typed-UAV coherence fix always on; VKD3D_FORCE_WAVE32=1 is inert unless set.
#   - 5 small fork commits: tint lookup freeze fix (retail build, byte-checked), rpcrt4.dll allowed, frame-save row
#     read fix, stalled-thread stacks at the first stall report, once-warnings for unset view tables / root views.
# Details and the skip list: research/2026-12-10-bad3r-fork.md. plus13's, plus12's and plus11's notes still apply
# (run.sh patches below, same as larp-plus12-build.sh / larp-plus13-build.sh).
# Source: worktree ~/Games/larp/wt-bad3r, branch plus13a (never the main worktree). Package: ~/Games/larp/plus13a-build/Larp.
# Shares build-cache/ with the other builds: do not run while another larp build runs.
SRC="$HOME/Games/larp/wt-bad3r"; OUT="$HOME/Games/larp/plus13a-build"; VK="$HOME/Games/larp/vkd3d-proton-build/inst/x64"
[ -f "$VK/d3d12.dll" ] && [ -f "$VK/d3d12core.dll" ] || { echo "no patched vkd3d-proton: run scripts/vkd3d-proton-patched-build.sh"; exit 1; }
git -C "$SRC" checkout -q plus13a || exit 1
env SRC="$SRC" OUT="$OUT" PULL=0 \
  REL="$HOME/Games/larp/v1.2.4-linux/extracted/Larp" \
  LABEL="v1.2.4-linux + 40 PRs + VRAM fix + #1871 FOV + tile race fix + #3251 #3256 #2219 + perf #3740 #3569 #3570 #3571 #3462 + F10 frame rate #3480 #3563 + #4196 alias share 16 GiB on Wine + #4460 allocator retire + #3416 #3700 #716 #3535 #3426 #2259 #447 #3205 + #3045 #3785 #2673 #4195 #3859 #2784 + #4633 #5248 + Bad3r fork: patched vkd3d-proton 3.2, tint freeze fix, 4 small (plus13a)" "$(dirname "$(readlink -f "$0")")/larp-build.sh" || exit 1
# The release run.sh sets LARP_FRAME_RATE=60 when unset, which fixes the F10 cap: leave it unset.
sed -i 's|^export LARP_FRAME_RATE="${LARP_FRAME_RATE:-60}"$|if [[ -n "${LARP_FRAME_RATE:-}" ]]; then export LARP_FRAME_RATE; fi   # unset: the F10 Frame-rate cap rules (gta6 patch; run.sh is set -e)|' \
  "$OUT/Larp/linux/run.sh"
grep -q "gta6 patch" "$OUT/Larp/linux/run.sh" || { echo "run.sh frame-rate patch did not apply"; exit 1; }
# #3205 changes linux/run.sh and common.sh, but the package's linux/ is the release's: take ours from the source and
# put back the 2026-12-07 hand patch (an empty LARP_UPSCALER_SCALE leaves the mode to F10) before the frame-rate patch.
L="$OUT/Larp/linux"
cp "$SRC/linux/run.sh" "$SRC/linux/common.sh" "$L/"
sed -i 's|^      export LARP_UPSCALER_SCALE="${LARP_UPSCALER_SCALE:-balanced}"$|      # patched 2026-12-07 for the player: ":-" became "-", so an empty LARP_UPSCALER_SCALE leaves the mode to F10\n      export LARP_UPSCALER_SCALE="${LARP_UPSCALER_SCALE-balanced}"|' "$L/run.sh"
grep -q 'LARP_UPSCALER_SCALE-balanced' "$L/run.sh" || { echo "run.sh upscaler patch did not apply"; exit 1; }
sed -i 's|^      export LARP_UPSCALER="${LARP_UPSCALER:-fsr}"$|      export LARP_UPSCALER="${LARP_UPSCALER-fsr}"   # gta6 patch 2026-12-10: empty LARP_UPSCALER leaves the upscaler to F10|' "$L/run.sh"
grep -q 'LARP_UPSCALER-fsr' "$L/run.sh" || { echo "run.sh upscaler-choice patch did not apply"; exit 1; }
sed -i 's|^export LARP_FRAME_RATE="${LARP_FRAME_RATE:-60}"$|if [[ -n "${LARP_FRAME_RATE:-}" ]]; then export LARP_FRAME_RATE; fi   # unset: the F10 Frame-rate cap rules (gta6 patch; run.sh is set -e)|' "$L/run.sh"
grep -q "gta6 patch" "$L/run.sh" || { echo "run.sh frame-rate patch did not apply"; exit 1; }
grep -q larp_prefix_set_win11 "$L/run.sh" "$L/common.sh" || { echo "#3205 not in the package"; exit 1; }
# The patched vkd3d-proton, for this package only: Proton's d3d12/d3d12core overrides are native-first, and Wine looks in
# the exe's folder (bin/) before system32, so these load instead of the prefix's copies. Remove them from bin/ to run
# plus13a on Proton's own vkd3d-proton.
cp "$VK/d3d12.dll" "$VK/d3d12core.dll" "$OUT/Larp/bin/"
{ echo "bin/d3d12.dll, bin/d3d12core.dll: vkd3d-proton $(git -C "$HOME/Games/larp/vkd3d-proton-build/src" rev-parse --short=12 HEAD) + patches/vkd3d-proton (built $(date -r "$VK/d3d12core.dll" -Iseconds))"
  (cd "$OUT/Larp/bin" && sha256sum d3d12.dll d3d12core.dll); } >> "$OUT/Larp/BUILD.txt"
cat "$OUT/Larp/BUILD.txt"
