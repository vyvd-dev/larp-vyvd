# larp on the test PC: AMD / Linux / Proton tweaks (research 2026-12-07)

Setup: larp v1.2.3-linux.1, GE-Proton11-16, RX 9070 XT, Mesa 26.3.1, kernel 7.3.5-cachyos, 5800X, 32 GB, 1440p.
Baseline: ~43 fps in world, FSR 4 (`runs="4.1.2"`) at balanced. Goal: stable >= 30 fps.
Five research agents: larp docs, larp GitHub issues, community web, RADV/vkd3d/Proton, settings import/export.

## What run.sh forces (env vars win over settings.ini, the F10 menu and imports)

- `LARP_FRAME_RATE=60` when unset (run.sh:208). At ~43 fps this gives uneven pacing.
- On AMD with FSR present: `LARP_UPSCALER=fsr`, `LARP_UPSCALER_SCALE=balanced` (run.sh:265-268).
- `PROTON_FSR4_UPGRADE=1`, `LARP_AMD_GLASS_PREPASS=1`, `VKD3D_CONFIG=pipeline_library_app_cache`. Keep these.

## Ranked tweaks

| # | Tweak | Where | Evidence |
|---|---|---|---|
| 1 | `powerprofilesctl set performance` (the test PC was `balanced`, governor `powersave`) or launch via `game-performance` | system | larp PR #1924: 7700 + 9070 XT on CachyOS, 30 -> 40 fps |
| 2 | `LARP_FRAME_RATE="40"` (or `"30"`) | linux.env | docs; issue #558: 73 min stable at 1440p, FSR Quality, 30 cap on a 9070 XT |
| 3 | `MESA_SHADER_CACHE_MAX_SIZE=16G` (the test PC cache was 1.1 GB, default cap 1 GB) | linux.env | Mesa docs |
| 4 | `LARP_UPSCALER_SCALE="quality"` once capped | linux.env | docs; fork's 9070 XT known-good setup |
| 5 | `LARP_PIPELINE_WAIT_MS="8"` (driving stutter), `LARP_KEEP_WORLD_LOAD="1"` (world-entry hitch) | linux.env | docs/environment-variables.md:115,117 |
| 6 | `LARP_RADV_TRANSFER_QUEUE="1"`: mixed. 7900 XTX 40->20.5 ms, 9060 XT +60%, but 9070 XT no change; experimental | linux.env | issue #498 |
| 7 | `LARP_AUDIO_LOCK=1` if audio crackles | linux.env | README |
| 8 | A/B `LARP_SUBRENDER_WORKERS="5"` (game's own thread count, keeps its async compute) | linux.env | subrender.rs |
| 9 | `rt_local_shadows = low` and other `[untested]` RT settings | settings.ini | troubleshooting doc; #498 says RT/LOD settings changed nothing on a 9070 XT |

Don't: `RADV_PERFTEST=rtwave64` (older, slower RT path), `LARP_NO_LIVE_QUADS` (rainbow surfaces on Linux),
`LARP_KEEP_GRAPHICS_PIPELINES=1` (needs 64 GB RAM), lowering `radv_gfx12_hiz_wa` (corruption), GE-Proton older than 11-16.

## Frame generation
- larp FSR FG fails on the test PC: `context could not be made (FidelityFX 6)` (git main bcbd0f1). Issue #173 is open.
- #558: frame generation is the suspected cause of RADV freezes on 9070 XT. Leave it off.
- The StormicK/larp-amd-linux fork claims FSR FG starts in its build (older description form for the 4.0.1 provider)
  and uses `LARP_FSR_VERSION="3"` because FSR 4.1.2 flickers on camera movement. Not in the larpcity exe.
- `LARP_FRAME_GENERATOR="mvfg"` (larp's own, any GPU) is the untested option.

## Settings import/export (in v1.2.3-linux.1)
F10 -> Picture -> Export settings / Import settings. File: `~/.local/share/larp/data/7952987A/larp-settings-export.ini`
(sections `[larp-settings]`, `[settings]`, `[menu]`, `[controls]`; no paths, no memory budgets). Values fixed by env vars
are skipped on import. No shared AMD/Linux presets exist yet (PR #1208, #1369 target weaker PCs).

## Known 9070 XT problems
#558 (freeze then watchdog kill, parked), #2179/#1768 (20 s freeze, crash at +0x2215c35, CachyOS), #1761 (GPU memory
fault after ~9 min, Mesa 26.2.8), #1087 (rainbow glass on RDNA4). Already fine on the test PC: ReBAR on, Mesa 26.3.1, kernel past
the CachyOS KDE stutter fix (#926, fixed 7.1.4).

## Opened in Vivaldi for the player (agents could not read)
larp Discussions; issues labelled linux-proton; #2488; #2472; linux-cachyos #926; GE-Proton releases.

## Safety
Avoid `larp-CNF-build/larp`, "LARP-Portable", larpcnf.com, togame.io, gta6release.org, any bundle with game files.
Original VIctory was DMCA'd 2026-12-01; larp could follow.
