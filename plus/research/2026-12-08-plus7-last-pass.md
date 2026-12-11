# plus7: last pass before a long play (2026-12-08 afternoon)
the player: "Grab all the PRs for the app, look at all the forks and PRs ... serious fixes or major performance gains ...
build them into a new build that will be gta6 1 and update the taskbar shortcut and steam."

Source ~/Games/larp/src-plus6, branch `plus7` from `plus6-v1.2.4-linux` (f87e3ad). Package ~/Games/larp/plus7-build/Larp,
built by scripts/larp-plus7-build.sh. Menu entry 1; dock pin, app menu, desktop icon and Steam (launch option 1) start it.

## What went in
1. **v1.2.5 merged** (pre-release 2026-12-08 01:51 UTC, Windows NVIDIA only; "v1.2.4 plus the reviewed Cache: NONE
   fixes"): readback seqlock race #1774, sparse unmaps after copy-queue writes #2378, invalid barrier scopes #2389,
   allocator realloc #2537, oversized rectangle draws #2251, Opus/XMA fixes, watchdog before unload #2248, empty lists
   skipped #1230, redundant state calls skipped #1557, faster present #1448. Conflicts: tests (kept both), larp-gpu
   exports (joined), host.rs sweep (kept ours: sweep_settle), slfg.rs (v1.2.5's, #2029's ordering put back; NVIDIA only).
2. **main's commits the v1.2.4 line lacked** (17; 12 taken): #3180 #2484 #2274 #3215 #3179 #3202 #3216 #3245 #2310
   #2317 #2282 (RT index buffers sized from every block record) #3212 (flight triggers). #3196 hand-ported (a sampler's
   record in a view heap becomes a null view: a crash on the RX 9070 XT with AMD's driver). Left: #3033 (already in),
   #2493 (log line only, conflicts), two docs.
3. **Open PRs** (clean unless said):
   - #3438 a kept view asked for again gets a second chance (low mips driving back into an area)
   - #3362 (hand-ported) the title's camera-turn limit taken out: fast turns' motion vectors were far too short, so FSR
     and frame generation drew things twice. Patch at title+0x8752d4, 1.0.2.1 only (the player's dump is 1.0.2.1).
     `LARP_TURN_LIMIT=1` puts it back.
   - #3251 v_rcp_f32 correctly rounded: SSR reflections in 4x4 squares on water, boats, glass. **Changes shaders.**
   - #3372 wait_card bounded (1 s device-removed checks, 60 s timeout): no silent hang
   - #3330 barriers: SyncAfter=NONE widened (#2246)
   - #3328 write-combined allocations tracked only after commit
   - #3256 no host device made during shader replacement (#3238)
   - #3326 large late submissions split to overlap CPU prep and GPU work (perf)
   - #3291 single-pass store classify, cached Plan, early warm skip (start-up perf)
   - #3236 waiting-queue snapshots reused (perf); #3170 small streamed placements inline (perf)
   - #3426 cold shader lowering ~33% faster, DXIL unchanged
4. Already in plus6: larp-amd 88c323f (frame-reset VRAM fix).

## Checked and left out
- Forks (top 25 by stars): iceboerg00/larp-amd (Windows AMD driver; its VRAM fix taken earlier), larp-xmem (modified RADV,
  exotic), larp-amd-rdna2 (RX 6000), larp-amd-linux (last push 12-07 01:48, before v1.2.4-linux), the rest Windows/NVIDIA tunes.
- Release branches: release/amd-v1.2.4 has one commit past its tag (d51aa5a = #2378, in v1.2.5); linux-test is older.
- #3349 (AMD: unasked graphics pipelines not made): aimed at AMD's Windows driver cache; under vkd3d it would move
  compiles to first draw (stutter).
- #3249 (point samples as texel loads, Proton path): NVIDIA descriptor-heap bug, not RADV; shader change for nothing.
- #3145 (6,400-line shader optimiser port): too big to trust before a long session. Noted as a potential patch
  (README Next): runtime GPU gain, not compile time; on by default, `LARP_SHADER_OPT=127` turns it off; open, "unstable"
  against main, v1.3.0 target, measured only on an RTX 5070 under Windows.
- #3201 swap-chain buffers (LARP_SWAP_BUFFERS covers it), #3288 residency priorities (no effect under vkd3d),
  #3169/#3231/#3242/#3221/#3183 (small-RAM/VRAM cards), #3156 overlay, #3431 (NVIDIA blob names), #3437/#3436 (overlap #3426).
- Conflicted, not worth a port now: #3422 DualSense output state on HID write failure (USB here), #3364 KB/M presses
  through hitches, #3401 env order, #3135 prompts follow the last device (1,600 lines).
- Linux-script PRs #3203/#3205/#3324 sit on other branches; FG and the F10 upscaler already work here.

## Checks
Compiles (2 dead-code warnings, NVIDIA Streamline / DSP); tests: larp-shader 78 passed, larp-game 55 (incl. the
turn-limit test), larp-formats 55; dry run binds every module, 0 missing. Not played. First start rebuilds shaders
(#3251).
