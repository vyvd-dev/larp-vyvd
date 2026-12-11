# Shimmer fixes and big-performance search (2026-12-08 night, two Sonnet agents)
the player: shimmering edges remain on plus8; wants cheap settings, and any new PR/fork with a big performance gain.
Nothing was changed by the agents (only git refs fetched into src-plus6: refs/pr/*, refs/forks/*, new rc tags).

## Shimmer (agent 1)
- FSR inputs look right: FSR 4.1.2, flags 0x29 (HDR, depth inverted, auto exposure), title's reactive/transparency
  masks passed through; ~14 jitter phases at 0.77.
- **LARP_MIP_BIAS=auto-soft does nothing**: the title makes its 87 samplers at boot, before the upscaler ratio is
  known ("changed 1, unchanged by the sum 86"). The title keeps its own global mip bias (logged at debug only).
- **object_detail_distance = 2 is ignored on plus8**: the title resets the world LOD scale to 1.0 ~40 s in; merged PR
  #1937 fixes that (adds GPU cost and distant shimmer, so not wanted).
- Likely cause (inference): sub-pixel geometry at 1968x1104 with only 30 real frames/s; FSR 4 is crisper than the
  console's soft TAA. taa = 0 also kills the title's jitter (hence the fuzz) — keep taa = default.
- Cheap things to try: (1) one session with frame generation off, to see whether FG adds the shimmer; (2)
  `texture_level_bias = 0.5` (title's own mip bias, untested row; 1 if needed) for texture/specular sparkle; (3) drop
  LARP_MIP_BIAS (no visible change, removes a variable). Only real fix for thin lines costs GPU:
  LARP_UPSCALER_SCALE=0.85 (+22 % pixels). Not worth it: FSR auto-exposure off, FSR 3, RADV_TEX_ANISO,
  noatocdithering. Optional: LARP_QUAD_PREWARM=1 (fewer whole-object pops on fade-in; RAM cost).

## Performance (agent 2)
- No v1.2.6/v1.3.0 final; test tags v1.2.6-rc.1 and v1.2.6-linux-rc.1 (nothing big for speed). ~125 new PRs.
- **LARP_ALIAS_SHARE=1** (already in plus8, off on cards >= 10 GB budget): -1.4 GB VRAM on an RTX 4070 Ti, same fps.
  Untested under vkd3d. Best cheap try for the VRAM-spill slowdowns.
- Issue #3285 (VRAM/GTT growth over a session; Linux RX 7600 reporter, local fix raised 1 % lows 8.7 -> 14): checked
  on plus8 2026-12-08 07:49-08:44 UTC: card 12.4 GB and GTT 656 MB flat for 50 min. Not happening here now.
- SlaktarnVI (same GPU, Mesa 26.3.1): median 46 fps at 1440p with low/medium settings, FSR quality, FG 2x on a 9800X3D.
  Settings, not code. larp-amd notes rt_dynamic_shadows off gives "several fps" on RX 9000 (Windows).
- PR #3462 (open, v1.2.6 milestone): pools/caps for buffers and command allocators; streaming spikes -38 %, -170 MB;
  a reviewer found a 16 MiB arena leak. Merges cleanly into plus8. Wait for the leak fix.
- PRs #3458 + #3459: +4.5 % (RTX 5090 Linux) to +15 % GPU-bound (RTX 4080S Windows); stale-constant risk flagged in
  review; never run on AMD; full shader rebuild. Watch.
- larp-xmem fork (Linux AMD, RADV): 1.7-2x claimed against v1.2.3-linux (most likely already covered by v1.2.4+ work);
  its defaults include the transfer queue (GCVM fault here). Small clean commits 3f3d50fd and 6f3e1917 (ReBAR upload
  heap, opt-in) could be a separate trial.
- #3145 rechecked: changes requested, independent RTX 5080 test "no measurable gain", translation 8.9 % slower ->
  dropped. #3510 #3511 #1965 #3505 #3482 #3320: skip.
- Why plus7 ran worse (guesses): #3330 (SyncAfter=NONE barriers widened to SYNC_ALL: full waits under vkd3d), #3326
  (more queue submits), #3251/#3362 shimmer suspects.

## Agent claims corrected
Already done before this search: texture_quality/streaming high, densities default (100 %), sharpening off.
