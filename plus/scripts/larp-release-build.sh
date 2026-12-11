#!/bin/bash
# Public release of the fork (github.com/vyvd-dev/larp-vyvd): builds the amd-linux branch from the fork worktree into
# its own package (gta6's packages are untouched), applies the same run.sh patches as the gta6 builds, strips logs and
# local backups, checks no home path or user name is left, and zips it. Added 2026-12-12.
#   TAG=amd-plus14 scripts/larp-release-build.sh   -> ~/Games/larp/release-build/larp-vyvd-amd-plus14-linux.zip
set -o pipefail
TAG="${TAG:?set TAG, e.g. amd-plus14}"
SRC="${SRC:-$HOME/Games/larp/fork-plus14}"; OUT="${OUT:-$HOME/Games/larp/release-build}"
[ "$(git -C "$SRC" rev-parse "$TAG^{commit}")" = "$(git -C "$SRC" rev-parse HEAD)" ] || { echo "$SRC is not at $TAG"; exit 1; }
env SRC_MOUNT=/tmp/larp-src FAST=1 SRC="$SRC" OUT="$OUT" PULL=0 REL="$HOME/Games/larp/v1.2.4-linux/extracted/Larp" LABEL="larp-vyvd $TAG" \
  "$(dirname "$(readlink -f "$0")")/larp-build.sh" || exit 1
L="$OUT/Larp/linux"
cp "$SRC/linux/run.sh" "$SRC/linux/common.sh" "$L/"
sed -i 's|^      export LARP_UPSCALER_SCALE="${LARP_UPSCALER_SCALE:-balanced}"$|      # larp-vyvd: an empty LARP_UPSCALER_SCALE leaves the mode to F10\n      export LARP_UPSCALER_SCALE="${LARP_UPSCALER_SCALE-balanced}"|' "$L/run.sh"
sed -i 's|^      export LARP_UPSCALER="${LARP_UPSCALER:-fsr}"$|      export LARP_UPSCALER="${LARP_UPSCALER-fsr}"   # larp-vyvd: an empty LARP_UPSCALER leaves the upscaler to F10|' "$L/run.sh"
sed -i 's|^export LARP_FRAME_RATE="${LARP_FRAME_RATE:-60}"$|if [[ -n "${LARP_FRAME_RATE:-}" ]]; then export LARP_FRAME_RATE; fi   # larp-vyvd: unset, the F10 frame-rate cap rules|' "$L/run.sh"
for p in 'LARP_UPSCALER_SCALE-balanced' 'LARP_UPSCALER-fsr' 'larp-vyvd: unset'; do grep -q "$p" "$L/run.sh" || { echo "run.sh patch missing: $p"; exit 1; }; done
find "$OUT/Larp" -name "*.log" -delete
# Personal-data check: no home path, user name or host name anywhere in the package, binaries included.
if grep -ra -l -i -E "/home/$USER|$USER|$(hostname)" "$OUT/Larp"; then echo "personal string found (files above): not zipped"; exit 1; fi
Z="$OUT/larp-vyvd-$TAG-linux.zip"; rm -f "$Z"
(cd "$OUT" && zip -qr -X "$Z" Larp) && sha256sum "$Z" | tee "$Z.sha256"
