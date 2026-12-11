# mythical-larp and nativ64 (looked at and built 2026-12-10)

Neither can be merged into plus13: no shared git history with larpcity/larp (both start from CNF's src.zip), and
nativ64 is a different program. Both are set up as standalone tests: gta6 a and gta6 b (plus13a out of the menu).

## a: mythical-larp (Radicle rad:z2tadPKSM3uTodtWFW6Fxwco7aksS, delegate "mythical")
- Readable over Radicle's HTTP API and plain git (https://iris.radicle.network/z2tadPKSM3uTodtWFW6Fxwco7aksS.git).
  361 commits, 64 merged patches, active (newest 2026-12-10, 062fba7f). Linux/Proton first.
- Clone ~/Games/larp/forks/mythical; larp.exe built here in our sandbox (scripts/cross-build.sh, cargo xwin, dxc).
- Ships prebuilt vkd3d-proton DLLs; its two patches are byte-identical to patches/vkd3d-proton/ (built from source for
  plus13a), so options.ini uses vkd3d_dir=vkd3d-selfbuilt (our DLLs). fsr_path=bin/fsr (copied from plus13).
- Own prefix/, cache/, data/ in its folder; saves + settings.ini copied from ~/.local/share/larp/data/7952987A.
- DualSense: opens Z:\dev\hidrawN directly and reads Linux's uevent HID_ID bus (0x0005 = Bluetooth)
  (crates/larp-loader/src/sony_pad.rs:1054). Our build guesses Bluetooth from the Windows path / report length and
  says bluetooth=false every session: this is the likely fix for the trigger dropouts. Port candidate for plus14.
- ./start.sh --check-config: ok. Not played.

## b: nativ64 (git.gtahub.st/Panzanella/linux-native, v1.3.5)
- Native Linux port: the title's x86-64 code runs as a Linux process, larp on vkd3d-proton, no Wine/Proton.
  Tested by its author on an RX 9070 XT, CachyOS, Plasma Wayland: 1440p median 51 fps (game upscaler), 50 (FSR Quality)
  with a 60 cap, but on a Ryzen 9 9950X3D2.
- Built from source (build.sh fetches vkd3d-proton, crates, DXC, NVIDIA DLSS headers, FSR SDK at pinned commits /
  checksums). meson from a venv (~/Games/larp/forks/panz-tools). Release tarball (prebuilt) not used. FSR 4 model
  assets only come in the release: this build has FSR 3.1, not FSR 4.
- ~/.config/nativ64-launcher/config.toml game_dir; preset "AMD 1440p" loaded. --self-check 25/0, --check exit 0.
- Saves: ~/.local/share/nativ64; the launcher's Saves page imports larp saves from a Wine prefix. Not played.
- No DualSense adaptive triggers (SDL controllers). Known: driving hitches up to ~1 s; AMD 4K without FSR runs out of
  card memory.
