# Visual issues, FOV, mods, and the RX 9070 XT settings audit (2026-12-08 evening)
Asked by the player after the prologue on `gta6 1` (plus7): aliasing, FSR smear, pop-in, flat fog, RT specular noise; a
first-person FOV slider; own mods; settings vs published 9070 XT tuning. Three Sonnet research agents; nothing changed.
The play.log they read was a plus6 (`gta6 6`) run, same settings.

## Constraint that decides most of this
The card is the limit twice over:
- **memory**: title ~10.6 GB + desktop ~2 GB of 16.3 (whisper-server now stopped during play; kept mips back to 512);
- **GPU time**: in the prologue the card was 80-83 % busy at the 30 fps cap (play.log 06:24), so there is little
  headroom for "more quality" settings. Raising render scale to native would likely drop below 30.
So quality-raising suggestions below are to be tried one at a time, and paid for by lowering texture size/density.

## Current settings worth changing (settings agent)
- `texture_quality` / `texture_streaming_quality` = ultra: biggest VRAM item; high frees ~1-2 GB (guess).
- `draw_scale`, `crowd_density`, `traffic_density` = 150 %: CPU and VRAM; 100 % is the A/B. Traffic 150 % also
  spawns more cars close by, which matches "a car appeared at the roadside".
- `upscaler_mode` = ultra quality (0.77, 1968x1104). Trade-off: lower = less GPU/VRAM but softer, thin lines worse;
  higher = cleaner thin lines but more GPU.
- `LARP_FRAME_RATE=40` in linux.env (gta6 overrides with 30; set 30 for consistency), `LARP_UPSCALER_SCALE=""`
  logs a harmless warning, `LARP_PAD_EFFECTS_LOG=1` is diagnostics (remove).
- Keep: GE-Proton11-17, FIFO/no tearing, PIPELINE_WAIT_MS 8, KEEP_WORLD_LOAD, transfer queue off (GCVM fault here),
  game-performance + gamemode, Mesa cache 16G, MIP_BIAS auto-soft. Pacing in the log: 30.0 fps, 99th pct 33.7 ms.
- Windows-only AMD advice (amdxc64.dll, LOOP_EXIT, HEAP_FIRST_LANE, Anti-Lag 2) does not apply under RADV.

## The five visual issues (visual agent; confidence low-medium throughout)
1. Edge aliasing: FSR 4 at 0.77 reconstructs from 59 % of the pixels; 0.2 sharpening crispens leftovers. Under FSR the
   title's TAA2 is not the AA. Try: sharpening off; `LARP_ANISO_16=1` (from #2910, in the build; restart);
   `upscaler_mode = quality`→ worse, `native` → best but GPU cost.
2. Smear/thin-line fuzz (FG off too): FSR 4 temporal history at 0.77. Try: higher render scale, sharpening off,
   `LARP_FSR_AUTO_EXPOSURE=0` (experimental, restart). No reactive-mask knob exists. #3079 is the open umbrella issue.
3. Pop-in: likely traffic/parked-car spawning plus vehicle LOD, not streaming (no budget refusals in the log).
   Try: `vehicle_hd_count = 8`, `object_detail_distance = 2`, `imposter_quality = ultra`, `texture_upgrades_a_frame
   = 10-20`; A/B `traffic_density = 100 %`. #2973 (trees pop above Medium tree quality) if trees.
4. Flat fog: no matching issue found. Host translates for wave64 (`effective=64`). Related: #2990/#2998 (fog tile
   classifier; #2998 is in our build), #3447 (water volumetrics samplers, open). Try volumetrics_quality /
   volumetrics_lighting_quality = ultra, volumetrics_raymarch_resolution_unclamped = on. `LARP_HOST_MAX_WAVE=32`
   only as a last experiment (full shader rebuild, undocumented). Best: note place/time, file with log + screenshot.
5. RT specular noise on rough metal: likely the title's RT reflection denoiser at render resolution; no larp issue
   matches (#3021, #3336 are NVIDIA). Try reflection_quality = ultra, ssro_sample_count = 8, bvh_quality = ultra
   (#3289: apply timing, restart if no change); higher render scale helps too.

## FOV (mods agent)
- None in larp today. Issue #490 (FOV) closed "not planned"/parked: no projection write path known then.
- **PR #1871** (open, CI-blocked): F10 rows for first-person and vehicle FOV, 70-120 Hor+, for exactly build 1.0.2.1
  (detour of the first-person camera finalize at 0x420C260, FOV at cam+0x70; fixed RVAs). 18 files +441/-30.
  Conflicts with plus7 in settings.rs (game + hle) and locales/es.json: mechanical. CPU-side only; untested here.
- erfet/VI-FirstPerson (MIT dxgi.dll proxy, F6 + numpad FOV scaling): may not load under larp (larp maps the title
  itself; mods\ loads with LoadLibraryW, not as a dxgi proxy).

## Mods
- larp loads native Windows `.dll` / `.asi` from `<larp-root>\mods`, `<exe-dir>\mods`, `%LOCALAPPDATA%\larp\mods`
  (apps/larp/src/mods.rs), first folder wins per file name, sorted; before the title runs. `LARP_NO_MODS=1` off.
  No archive/data overrides (out of scope for the repo). `LARP_TRAINER=1` maps a shared pad page for mod menus.
- PRs: #3360 LARP_MODS_DIR (2 files, likely clean), #3316 path bounds fix (small), #3411 pause-menu mod manager (WIP,
  conflicts), #3414/#3479 NVIDIA MFG.
- Starter ideas: (1) hello-mod DLL that logs at load (toolchain: mingw/MSVC cross build); (2) FOV multiplier DLL from
  #1871's offsets; (3) a check-then-patch byte toggle like turn_limit; (4) population scaler DLL from
  larp-hle/population.rs (built in already); (5) an in-tree F10 row on plus7 (best integrated).

## Corrections to the agents
Already in our builds (plus6/plus7), not ports to do: #1864, #2791 (#3264 audio), #2257 (in v1.2.4), #2910, #2998,
#3196, #2018. #2784 was skipped on purpose (kept-mips cap).
