#!/bin/bash
# Build a Windows exe from Rust source with cargo-xwin, in a bubblewrap sandbox:
# / read-only, real home hidden; only <source dir> and build-cache/ writable (crates in
# build-cache/cargo, a reflink copy of the cargo-xwin Windows SDK in build-cache/xwin);
# the Rust toolchain read-only. No network unless NET=1 (for fetching crates or SDKs only).
# Usage: cross-build.sh <source dir: under GTA 6 translation, or an absolute path> command [args...]
#   NET=1 scripts/cross-build.sh whiplash-amd cargo fetch --locked
P="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
case "$1" in /*) SRC="$1";; *) SRC="$P/$1";; esac; shift
C="$P/build-cache"
mkdir -p "$C/cargo"
[ -d "$C/xwin" ] || cp -a --reflink=auto "$HOME/.cache/cargo-xwin" "$C/xwin"
# SRC_MOUNT=/tmp/larp-src: the source is seen there inside the sandbox, so paths baked into the exe (env!
# CARGO_MANIFEST_DIR in larp-core) carry no home folder (public releases, 2026-12-12). Default: its real path.
IN="${SRC_MOUNT:-$SRC}"
net=(--unshare-net); [ "${NET:-0}" = 1 ] && net=()
exec bwrap --ro-bind / / --dev /dev --proc /proc --tmpfs /tmp --tmpfs /home --tmpfs /run \
  --ro-bind /etc/resolv.conf /etc/resolv.conf \
  --ro-bind "$HOME/.rustup" "$HOME/.rustup" --ro-bind "$HOME/.cargo/bin" "$HOME/.cargo/bin" \
  --bind "$SRC" "$IN" --bind "$C" "$C" --chdir "$IN" \
  "${net[@]}" --unshare-pid --die-with-parent \
  --setenv HOME "$C" --setenv CARGO_HOME "$C/cargo" --setenv RUSTUP_HOME "$HOME/.rustup" \
  --setenv XWIN_CACHE_DIR "$C/xwin" --setenv XWIN_ACCEPT_LICENSE 1 \
  --setenv PATH "$HOME/.cargo/bin:/usr/bin" "$@"
