# larp-vyvd: larp for AMD + Linux

**Current build: plus15** (tag `amd-plus15`). The `amd-linux` branch always holds the newest build; each build gets
a tag (`amd-plus14`, `amd-plus15`, ...), so older ones stay one checkout away.

This is a fork of [larpcity/larp](https://github.com/larpcity/larp), the Xbox Series to PC translation layer. It is
tuned for an AMD Radeon card on Linux, running under Proton.

It is upstream's `v1.2.4-linux` release with about 170 commits from merged and open pull requests added by hand,
plus a few local fixes. Everything used to build, run and choose those commits is in [`plus/`](plus/): the build
scripts, the launcher menu, the settings, the vkd3d-proton patches, the research notes and the PR database.

The upstream README is kept as [`README.upstream.md`](README.upstream.md).

> **You need your own dump.** This repository holds no game files, no keys and no saves. larp runs a console dump
> that you made from hardware you own.

## Result on the test PC

- **About 40 fps average before frame generation** with plus14 and FSR 4 upscaling, a big step up from plus13.
- Frame generation (2x) works on top of that, with the new pacer for a single graphics queue.
- plus15 (2026-12-12) is plus14 plus a frame-pacer crash fix and 16 more pull requests (below). Tested, not yet
  played at length.
- Tests on the real card (plus15): game 65/0, pipeline 6/0, shader 117/0, hle 353/0, larp 87/0, sun-shadow tiles 4/0,
  gpu 526/1. The one gpu failure is a known test that needs a host device; it also fails upstream.

## Test PC specs

| Part | What |
|---|---|
| GPU | AMD Radeon RX 9070 XT (RDNA 4, 16 GB) |
| CPU | AMD Ryzen 7 5800X (AVX2) |
| RAM | 32 GB |
| OS | CachyOS, kernel 7.3.8-cachyos |
| Desktop | KDE Plasma 6.8.4, Wayland (KWin), 120 Hz screen |
| Driver | Mesa 26.3.1 (RADV) |
| Proton | GE-Proton11-17 (its vkd3d-proton and DXVK dxgi; Wine Wayland driver) |
| Pad | DualSense over USB (adaptive triggers and haptics) |

## What plus15 adds to plus14

Notes: [`2026-12-12-plus15.md`](plus/research/2026-12-12-plus15.md). `git log amd-plus14..amd-plus15` lists them.

| Area | Picks |
|---|---|
| Crash fixes | Frame-generation pacer no longer panics when a GPU stall (alt-tab) overruns its wait. DirectStorage read range checked before allocating (#5914). Deferred rectangle reads revalidate their piece (#6194). No double panic without stderr (#6110). Crash dumps keep their exception data (#6188) |
| Image | Squares of sunlight from the sun shadow tile shader (#6164). Pooled render targets the title discards are cleared (#6026). 64-bit inline float constants read as doubles (#5918). No wave-wide widening around barriers in multi-wave groups (#5980) |
| Ray tracing on Wine | Acceleration-structure copies get their own barrier stage, which vkd3d-proton needs (#5996). Shared BLAS slab buffers deduplicated (#6124) |
| Queues and memory | Non-presenting queue waits stay blocked at present (#6031). Free descriptor runs found across the search start (#5930). Intermediate scratch chunk tier (#6050). Pipeline warm-skip fixes (#6120, #5924). 16-bit record-set trimming only where eligible (#6203) |

## What plus14 adds to v1.2.4-linux

The full list with reasons is in [`plus/research/`](plus/research/); the newest is
[`2026-12-11-plus14.md`](plus/research/2026-12-11-plus14.md). Run `git log v1.2.4-linux..amd-plus14` for every commit.
Each commit keeps its original author.

| Area | Main picks |
|---|---|
| Frame pacing | Frame-generation pacer for one graphics queue (#5629, #5668; `LARP_FG_MIDFRAME=0` gives the old pacing). Anti-Lag 2 through `amdxc64` (#5248; F10, frame generation off) |
| Speed | Streamed geometry kept whole in VRAM on 14 GB+ cards (#5499). No double shader compiles (#4434). DirectStorage reads 4x faster (#3951). Pipeline wait budget. Built with fat LTO and x86-64-v3 (`FAST=1`) |
| Image | Face shader fix (#4633). Sky and cloud squares (#5522). f16 interpolation (#4584). Denormal flush and NaN guards in 7 replacement shaders (from Androtim/MiniXS; `LARP_DENORMALS=keep` turns the flush off). Mip bias from FSR's formula (#2018) |
| Stability | Ray-tracing device-loss fixes (#5464, #2004, #4014, #4355). Sampler in view heap fault (#3196). Audio heap (#5534). Wine watch fix (#5414) |
| Pad | DualSense trigger and haptics fixes from the plus6 to plus12 picks (`LARP_DS_TRIGGER_RUMBLE`, `LARP_HAPTICS_GAIN_DB`) |

## Build it

Builds are cross-compiled for Windows (`larp.exe` runs under Proton) inside a `bwrap` sandbox.

You need: Rust (rustup; this repo's `rust-toolchain.toml` picks the version), `cargo-xwin` (run it once so its Windows
SDK is in `~/.cache/cargo-xwin`), `bubblewrap`, Microsoft's Linux `dxc` v1.10.2611 extracted to `plus/build-cache/dxc`
(from the DirectXShaderCompiler releases on GitHub), and upstream's `v1.2.4-linux` release package, extracted. The build
lays the new `larp.exe` and scripts over it. `plus/build-cache/` is ignored by git; the sandbox keeps crates there.

1. Clone this repo to `~/Games/larp/src-plus6` and run `git checkout -b plus15 amd-plus15` (the build script checks out
   the branch named after the build). The scripts expect that path; change
   `SRC=` in `plus/scripts/larp-plus15-build.sh` to use another. (Earlier builds' scripts are in `plus/scripts/old/`.)
2. Extract upstream's `v1.2.4-linux` release to `~/Games/larp/v1.2.4-linux/extracted/Larp`.
3. Run `plus/scripts/larp-plus15-build.sh`. It runs `larp-build.sh` with `FAST=1` (fat LTO: a full build
   takes a while on 8 cores). The package lands in `~/Games/larp/plus15-build/Larp`. It copies OptiScaler's files from an older package's `bin/` at the end; without one that last step fails and the package is still complete.
4. Optional: rebuild vkd3d-proton with the two patches in [`plus/patches/vkd3d-proton/`](plus/patches/vkd3d-proton/)
   using `plus/scripts/vkd3d-proton-patched-build.sh`. plus15 does not need them. They were for the plus13a test.

`FAST=1` builds for x86-64-v3, so the exe needs a CPU with AVX2. Leave it out for a build that runs on any x86-64 CPU.

## Run it

1. Copy [`plus/config/linux.env`](plus/config/linux.env) to `~/.config/larp/linux.env`. Change `PROTONPATH` if your
   GE-Proton lives elsewhere.
2. Point the menu at your dump: `export GTA6_DUMP=/path/to/your/dump/game_scarlett_master.exe`.
3. Link the menu: `ln -s "$PWD/plus/scripts/gta6" ~/.local/bin/gta6`, then run `gta6` and pick `1`.
4. The first start translates shaders; expect several minutes before the world loads.

`plus/scripts/gta6-steam` starts the menu from a Steam shortcut and writes a log to `~/.local/share/larp/gta6-steam.log`.

### Settings that mattered

| Setting | Where | Why |
|---|---|---|
| `AllowTearing=false` | KWin (`~/.config/kwinrc`, `[Compositing]`) | Stops the horizontal tear bands |
| `VKD3D_SWAPCHAIN_PRESENT_MODE=FIFO_LATEST_READY` | `linux.env` | No tearing without the latency of plain FIFO |
| `LARP_UPSCALER=""` and `LARP_UPSCALER_SCALE=""` | `linux.env` | Lets you choose the upscaler and its mode in F10. The build patches `run.sh` so an empty value no longer means "FSR, balanced" |
| `LARP_ANISO_16=1` | `linux.env` | Sharper textures at an angle |
| `LARP_PIPELINE_WAIT_MS=8`, `LARP_KEEP_WORLD_LOAD=1` | `linux.env` | Less stutter while streaming |
| Frame cap 30, 40 or 60 | F10 | Pick one that divides 120 Hz evenly, or turning steps |
| OptiScaler 0.9.5 (upscaling only) | [`plus/config/OptiScaler.ini`](plus/config/OptiScaler.ini) | Optional; FSR 4 through OptiScaler, with its frame generation off |

Character ghosting with FSR is still open (see [`plus/research/2026-12-10-ghosting-search.md`](plus/research/2026-12-10-ghosting-search.md)).

## How the PRs were chosen

[`plus/db/`](plus/db/) holds every pull request on GitHub and on larpcity's Forgejo, the most active forks and their
extra commits, as JSON Lines. `plus/scripts/larp-db-fetch.sh` refreshes it without a token.
`plus/scripts/larp-db-filter.sh` has a local model (OpenJev Flash 9B on llama-server) give each new item a want, maybe
or skip verdict (`verdicts.jsonl`). Then each likely pick was read, built and tested by hand. The notes for each round
are in `plus/research/`, and [`plus/CHANGELOG.md`](plus/CHANGELOG.md) logs every change, newest first.

## Layout

| Path | What |
|---|---|
| `apps/`, `crates/`, `shaders/`, `linux/` ... | larp source (upstream plus the picks) |
| `plus/scripts/` | build scripts, the `gta6` menu, DB fetch and filter, `fps-summary.py`; `old/` has the earlier rounds' build scripts |
| `plus/config/` | `linux.env` and `OptiScaler.ini` as used on the test PC |
| `plus/patches/` | vkd3d-proton patches (optional) |
| `plus/research/` | one note per round of checks and builds |
| `plus/db/` | PR and fork database with verdicts |
| `plus/CHANGELOG.md` | every change to this setup, newest first |

## Credits and licence

larp is by larpcity and its contributors; it is GPL-3.0 ([`LICENSE`](LICENSE)), and so is this fork. Every
picked commit keeps its author, so `git shortlog -sn v1.2.4-linux..amd-plus15` lists the people whose
pull requests are in this build. Authors' personal email addresses were replaced with `noreply@larp-vyvd.invalid`; names are kept, and each commit message links its pull request. The integration, scripts and notes in `plus/` were put together with Claude Code.
