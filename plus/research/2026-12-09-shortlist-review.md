# Shortlist review, 2026-12-09

73 PRs reviewed against plus10 (v1.2.4-linux + ~50 picks). Read-only: PR branches fetched as pr-N, nothing checked out or built.

Counts: port 41, already in 5, skip 14, unsure 13 (total 73)

How sizes were judged: each PR's own commits (not its stacked parents) were 3-way merged onto plus10 in a scratch index and per file; "clean" means no conflict, "N hunks" means N conflict hunks to resolve by hand. "Full rebuild" means the change alters shader translation or a replacement shader, so the shader cache rebuilds on first start.

## Port first (ranked by expected benefit for RX 9070 XT + Proton)

1. #3416 Backport #709 range allocator slot-ensure lock — fixes a long-session crash (write at +0xad533c, reported on RDNA/Linux 1.2.4 builds), clean, risk low (two title hooks at start).
2. #2243 Leave the frame generator unnamed — run.sh forces DLSS's generator when nvngx_dlssg.dll ships, which leaves FG off on AMD; clean, trivial, no risk.
3. #3205 Tell Wine larp.exe is Windows 11 — FSR4 FG 4.0.2 only offers itself on Win11; small hand-merge (common.sh/run.sh), risk low (per-app registry key). Pairs with #2243.
4. #3700 Texheap allocator skips full heaps — 12-64 ms inside long frames from walking free pieces; clean; risk low (vendored D3D12MA change, same fix VMA made).
5. #716 Split oversized indirect dispatches in four — stale 16x16 tiles of indirect light above 1440p render size (plus10 has SPLIT=2); clean, 1 constant in 2 places; risk low.
6. #447 vkd3d-proton alignment, null RTV, COPY_SOURCE barrier — Wine conformance for our exact stack; small hand-merge (host.rs 1 hunk, ~650 lines mostly tests); risk low (gated by on_wine).
7. #2259 Black phone photos on AMD — COPY_SOURCE barrier in copy_into_block, reproduced on RX 9070 XT; small hand-merge (1 hunk in barriers.rs); risk low.
8. #3535 LARP_KILLS_GO_ON — removes stair-stepped outlines above foliage on RX 9070 XT; clean; opt-in (set LARP_KILLS_GO_ON=all), shader change only when set (full rebuild then).
9. #3426 Faster cold shader lowering — about 33% less translation time, DXIL unchanged; clean; touches lower.rs retry logic (take this, drop #3437).
10. #3045 (last 3 commits only) Detile follow-ups — plus10 has the first 3 commits of this PR; the other 3 fix a reader gap, job identity and the staged cap; apply clean; low risk.
11. #2784 No fixed ceiling on kept mips — 512 MiB cap on a 16 GB card makes textures re-place each frame; clean (docs hunk only); risk medium (VRAM use rises).
12. #4258 Parallel texture detile (1..4 workers) — texture streaming hitches on an 8-core CPU; small hand-merge (texevents.rs 1 hunk); risk medium (threads, hot path), builds on #3045.
13. #3785 Water tile generator replacement — explicit LDS barrier and UINT UAVs; RADV compute runs wave64; clean; full rebuild of one shader only.
14. #2673 Async non-lasting PSOs after world load — fewer render-thread stalls while driving; clean; opt-in (LARP_ASYNC_PIPELINES=1), risk low, may drop a draw for a frame.
15. #3859 Heap feed in 8 shards, copies outside the lock — lock contention in fed-heap writes; clean, 700 lines, hot path; risk medium.
16. #4195 WS_POPUP on Wine borderless — true fullscreen on KWin/Wayland; small hand-merge (host.rs); risk low.

Next tier (port, lower value): #3784 (fast BCPack, adds a crates.io dependency), #3515, #3265, #3720 (CPU speed-ups in texture/shader work, clean), #3096, #2095, #4525 (shader correctness, do together for one full rebuild), #1586, #4404, #3728 (large), #4136, #2252, #1025, #3828, #4212, #4219, #3236, #3756, #4038, #1700, and the clean hardening ones.

## Dependencies and conflicts

- Stack: #3968 -> #3969 -> #4130 (FSR 3.1 FG fixes). Each needs the one before; all three conflict in dlssfg.rs/fsrfg.rs; build.rs fetches AMD SDK sources at build time. Only useful if we run FSR 3.1.6 frame generation (see #3205: 4.0.2 is the other choice).
- #3426 supersedes #3437 (same fill_round batching). Take one.
- #3784 replaces bcpack.rs, so #3235 (patches the old file) is superseded.
- #2243 and #3205 both edit linux/run.sh; #3824 and plus10's #2583 picks share larp_proton_radv_skip.
- draw.rs group: #4136 and #2252 both change Picks/heap_buffers; #4212 and #4219 both for issue #3285 (State::place / reset); #3546, #716 touch other lines of draw.rs. Port them in one pass and run once.
- mips/texevents group: #2784, #3045 follow-ups, #4404 (mips.rs/host.rs mips_send), #4258, #3728, #3896 (texevents.rs). #3728 and #3896 overlap the others heavily; take them last or not at all.
- host.rs submit group: #2253, #2581, #4404, #1834, #2634 all edit Host::submit/mips_send. #2253 and #2581 conflict with each other.
- Pipeline group: #2673, #4010, #3896, #3941, #1700, #1586, #4038, #183 all touch pipeline.rs, pipeline/make.rs or created.rs. #3941 (VSH2 format) and #1700 both rework console bytecode decode in pipeline.rs.
- Shader full-rebuild group: #2095, #4525, #3096, #3785, #183, #3535 (only with switch). Port together so the cache rebuilds once.
- #447 and #3518 are one split (#3518 is the blob guard taken out of #447).
- #3416, #3429, #3535 are cut from the amd 1.2.4 branch; their own commits are independent of each other.

## All 73

| # | Title | Decision | Reason |
|---|---|---|---|
| 3824 | linux: skip an old proton-cachyos on RADV by its version fil | port | version-file check for old proton-cachyos on RADV; clean; only matters for umu "Proton-CachyOS Latest", not GE-Proton (low) |
| 2259 | fix(gpu): bracket copy_into_block with COPY_SOURCE barrier ( | port | black phone photos on RX 9070 XT/7800 XT (missing COPY_SOURCE barrier); small hand-merge (barriers.rs 1 hunk) |
| 3702 | fix(hle/xg): guard null output pointer in GetResourceTiling | port | null out pointer in GetResourceTiling count query; clean; no crash report (low) |
| 3235 | fix(formats/bcpack): reject a reference past the dictionary | skip | corrupt BCPack stream only; #3784 rewrites bcpack.rs and supersedes it |
| 3205 | linux: tell Wine that larp.exe runs on Windows 11 for FSR 4  | port | sets larp.exe to Win11 in the prefix so FSR4 FG 4.0.2 starts; small hand-merge (common.sh/run.sh) + test script |
| 2839 | perf(gpu): the heap pass no longer walks its own slots a sec | already in | plus10 has "heap pass no longer names the slots it makes itself" and the same test; 3-way merge is a no-op |
| 716 | indirect: split oversized dispatches into four parts, not tw | port | stale 16x16 indirect-light tiles above 1440p render size; plus10 has SPLIT=2; clean, 1 constant (two places) |
| 3535 | fix(shader): opt-in kill form for AMD that keeps quad partne | port | opt-in LARP_KILLS_GO_ON for stair-stepped outlines over foliage on RX 9070 XT; clean; shader change only with switch set |
| 3426 | perf(shader): cut cold lowering time ~33% with read-only BDD | port | cold shader translation about 33% faster, DXIL unchanged; clean; supersedes #3437 |
| 4257 | GPU: the FidelityFX effect libraries load from the loader's  | unsure | loads FFX effect libs from loader folder; repro on RTX 4080; settle: do we use fsr\ or LARP_FSR_PATH runtime with no driver provider on RADV |
| 3969 | feat(fsr): FSR 3.1 frame generation band-aid fix for the car | unsure | FSR 3.1 FG car smear/shadow; depends on #3968; 5 hunks dlssfg.rs; same question as #3968 |
| 3756 | perf(fsr): remove temporary allocations from dispatch bookke | port | FSR/DittoSR dispatch bookkeeping on stack; clean, 1 file (low) |
| 3700 | fix(gpu/texheap): a heap with no room refuses a texture with | port | texture-heap allocator walked every free piece: 12-64 ms in long frames; clean (C++ shim + build.rs test split) |
| 4293 | fix(shader): refuse VALU scalar destination codes of 128 and | skip | malformed-ISA panic only; shader crate change (full rebuild) for no game benefit |
| 3437 | perf(shader): batch failing data phis per Stop::Retry round  | skip | earlier version of #3426 (same fill_round batching); superseded, conflicts with it |
| 3416 | Backport/amd 1.2.4: range allocator slot-ensure lock (#709) | port | #709 range-allocator crash (write at +0xad533c after ~2 h, hit on RDNA/Linux 1.2.4 builds); clean, 5 files, only hooks at start |
| 2581 | perf(gpu): coalesce pre-submission GRAPHICS helper lists int | unsure | opt-in LARP_COALESCE_SENDS; 7 hunks in host.rs; plus10 already has #3462 submit coalescing; settle: A/B submit count under vkd3d-proton |
| 183 | Fix RADV lighting, water, and facial animation on wide heaps | unsure | plus10 already has wide-heap variants and the water interface; left is the facial jaw shader edit and wave64 half-sum in lower.rs (14 files, many hunks); settle: stuck-open jaw on plus10? |
| 2784 | GPU: no fixed ceiling on unused mips; empty them at the titl | port | kept-mips cache capped at 512 MiB on a 16 GB card, textures re-placed each frame; clean (docs hunk only) |
| 4219 | perf(gpu): skip redundant State::clear on untouched recycled | port | skip redundant State::clear on recycled lists; small hand-merge (draw.rs 4 hunks, list.rs); same #3285 as #4212 (low) |
| 2583 | fix(linux): match -x86_64 GE-Proton tarballs and prefer GE-P | already in | plus10 has 4b52b121 and the GE-Proton 11-16 guard and -x86_64 names; leftover is ordering (cbc7040e covers it) |
| 349 | Fix underwater white flashes | already in | plus10 has the same sampler lines in 926c46bab3b86bd6.compute.interface; only comments differ |
| 3720 | perf(shader): keep instruction dwords inline | port | instruction dwords inline, fewer allocations in translation; clean, 3 files |
| 4136 | perf(gpu): the heap pass leaves a slot it finds unchanged in | port | heap pass leaves unchanged slots in place; clean; overlaps #2252 (both Picks) |
| 3546 | fix(gpu): bound rectangles() vertex range in u64 | skip | u32 wrap only for out-of-range draws; theoretical (1-line if wanted) |
| 3513 | perf(gpu/bvh): reuse bounded TLS scratch buffer and merge he | skip | RT-only micro allocation change; 2 hunks, tiny gain |
| 4130 | fix(fsr): FSR 3.1 frame generation at low fps: keep the car' | unsure | low-fps follow-up to #3969; depends on #3969 and #3968; same question |
| 3096 | fix(shaders): store the RT local shadow atlas as value << 2  | port | RT local shadows blocky 16x16 at medium+ (atlas byte layout); small hand-merge (code.rs 1 hunk); shaders change, full rebuild |
| 2253 | perf(gpu): start copy-queue uploads ahead of texture_send in | unsure | copy-queue uploads before texture_send; 7 hunks in host.rs, ordering risk, conflicts with #2581; settle: frame-time A/B |
| 1700 | perf(pipeline): decode console GCN bytecode once for store f | port | decode console bytecode once, cache builder check; startup only; 3 hunks in pipeline.rs (low); overlaps #3941 |
| 4195 | fix(gpu/host): set WS_POPUP on Wine borderless fullscreen an | port | WS_POPUP on Wine borderless so KWin/Wayland treat it as true fullscreen; small hand-merge (host.rs moved); native Windows untouched |
| 3518 | fix(gpu/blobs): guard GetCachedBlob pointers and slice lengt | skip | null/zero-size blob guard; no repro; split from #447 |
| 2634 | perf(vram): migrate and evict superseded alias-pool heaps on | skip | only on in-game renderer reset; 16 GB card has room; 8 commits, 4 conflicts |
| 4177 | Harden GPU memory and pager bounds | unsure | memory.rs and pager.rs hardening, no description, 660 lines; clean; settle: crash evidence |
| 4404 | perf(gpu/mips): O(1) seen lookup and wave-batched barriers i | port | O(1) seen lookup and wave-batched barriers in mips_send during world-spawn bursts; small hand-merge (host.rs 2 hunks); overlaps #2784/#3045 |
| 3785 | fix(shader): replace water reflection tile generator 5e7cd6d | port | handwritten water tile generator replacement (LDS barrier, UINT UAVs); wave64 which is RADV compute default; clean, one shader rebuilds |
| 3292 | fix(hle/dstorage): drain store queue and disable writes on f | skip | only when the dstorage store fails to open |
| 1586 | fix(gpu): recover pipeline workers from Rust panics | port | a translator panic no longer kills the pipeline worker (restores TLS modes); small hand-merge (lower.rs, ir.rs 1 hunk each) |
| 3896 | perf(gpu): fix placed-texture and journal leaks, shed shader | unsure | long-session RAM leaks; 13 files, 25 hunks over pipeline/created/texevents; settle: does RAM grow in a long session on plus10 |
| 3429 | Backport/amd 1.2.4: held queue waits and late signals keep t | already in | plus10 retains COM fence refs across held waits/signals and late signals ("fix(gpu/queue): retain COM fence references..."); rest is tests |
| 2095 | fix(shader/isa): fix RDNA2 bitwise abs/neg, v_cvt_rpi_i32_f3 | port | RDNA2 ISA lowering fixes (abs/neg, cvt_rpi, interp f16, get_lod); clean; shader change, full rebuild |
| 3968 | feat(fsr): FSR 3.1 frame generation screen-edge fade | unsure | FSR 3.1 FG screen-edge band fix; stack base of #3969/#4130; build.rs fetches AMD SDK and patches shaders; settle: do we run 3.1.6 FG or 4.0.2 |
| 2805 | perf(shader): hoist pre-shifted RootType::Table base byte of | already in | plus10 has 6880b4bc, same title "hoist pre-shifted RootType::Table base byte offset" |
| 4380 | fix(hle): saturate XMem byte counters instead of wrapping | port | XMem byte counters saturate, header validated; clean; (low) |
| 4212 | perf(gpu): inline 4-byte TableSlab bump allocator in draw::S | port | inline table slab in draw::State::place; small hand-merge (draw.rs 2 hunks); same #3285 as #4219 (low) |
| 3859 | perf(gpu): a lighter heap feed: 8 shards, bytes copied outsi | port | heap-feed lock split into 8 shards, copies outside the lock; clean, 1 file 700 lines, hot path |
| 2673 | perf(pipeline): build non-lasting graphics pipelines asynchr | port | opt-in LARP_ASYNC_PIPELINES=1: no render-thread stall on new PSOs after world load; clean; opt-in so safe |
| 604 | AMD perf: pooled host copies (LARP_COPY_SLAB) and placed GPU | unsure | opt-in LARP_COPY_SLAB / LARP_SHADOW_PLACED measured on native D3D12 AMD driver; 4 hunks; settle: CreateCommittedResource cost under vkd3d-proton |
| 3941 | perf(pipeline,shader): add VSH2 zero-inflate warm shader cac | unsure | VSH2 shader cache format (zero inflate); 9 hunks over pipeline/shader crates; invalidates whole cache; settle: warm start time |
| 3236 | perf(gpu): reuse waiting queue snapshots | port | waiting-queue snapshot reuse; clean, 1 file (low) |
| 3045 | perf(gpu): defer loaded-texture detile off the title's placi | port | only the last 3 commits (first 3 are in plus10): detile follow-up fixes; they apply clean |
| 2505 | perf(gpu/overlay): make and draw the perf panel off the pres | skip | only while the perf panel is open (diagnostics overlay) |
| 3784 | perf(formats): decode BCPack with the fast-bcpack crate | port | fast-bcpack decoder: faster, and fixes valid BC1/BC4 streams rejected (#1855); clean but adds a crates.io dependency; replaces bcpack.rs |
| 3728 | perf(gpu): fix buffer-slot re-enqueue loop and avoid SetDesc | port | descriptor-heap churn, SetDescriptorHeaps flushes (context rolls); large hand-merge (5 files, 16 hunks), hot path |
| 447 | fix(gpu,wine): harden D3D12 4 KiB placement, castable alignm | port | vkd3d-proton 4 KiB placement, castable alignment, null RTV, COPY_SOURCE barrier; small hand-merge (host.rs 1 hunk, rest clean; mostly tests) |
| 4258 | perf(gpu/texevents): parallelize background texture detiling | port | 1..4 detile workers with tail work-stealing for texture streaming hitches; small hand-merge (texevents.rs 1 hunk); builds on #3045 |
| 3367 | fix(hooks): guard against 16-bit record-set capacity overflo | unsure | 16-bit record-set overflow guard for retail build b99f876b; GPL-derived; 5 hunks; settle: our game build and late-session crash reports |
| 3307 | fix(hle/xgameui): guard null GWLP_USERDATA and negative text | skip | early WM_COMMAND in XGameUi text dialog; no repro |
| 1924 | feat(linux): warn when system power profile is power-saver | skip | startup warning for power-saver profile; also carries unrelated commits |
| 1834 | fix(gpu): remove inline UMA copies, restore TLAS UAV barrier | skip | LARP_ONE_QUEUE already exists in plus10 (try it by env); PR makes one-queue the Wine+AMD default (no async compute) and narrows barrier scope; TLAS barrier part already in |
| 4010 | fix(gpu): honor per-frame PSO wait budget after a dropped dr | port | opt-in LARP_PIPELINE_WAIT_MS: budget applies every frame, not once; 1 hunk (format noise); only matters with the env set (low) |
| 3828 | perf(xma): track within-packet frame index with PacketCursor | port | XMA frame index tracked per packet (was O(F^2) rescans); small hand-merge (xma.rs 1 hunk) (low-medium) |
| 2004 | fix(gpu/rt): bounds-check meshlet decode indices and sanitiz | port | bounds and NaN/Inf guards before BLAS builds (stops DXR hangs on bad meshlet data); clean, 1 file; no real repro (low) |
| 3515 | perf(formats/texture): unify mip-tail detile/tile onto coale | port | faster mip-tail detile/tile; clean, 1 file, CPU texture streaming |
| 3265 | perf(shader): guess the inner lane-mask branches of the wide | port | shader translation faster (guess inner lane-mask branches); clean, shader crate only |
| 4525 | fix(shader/lower): apply VOP3 accumulator abs/neg modifiers  | port | VOP3 accumulator abs/neg on v_fmac/v_mac; small hand-merge (2 test/gfx10 hunks); shader change, full rebuild; do with #2095 |
| 3988 | perf(gpu): narrow JOURNAL and GUARDS locks around watch.rs V | unsure | narrows JOURNAL/GUARDS locks in watch.rs; 1 hunk; concurrency risk (missed guarded writes); settle: lock contention profile |
| 601 | linux: MAKO Renderer as a frame generator of the F10 menu (` | skip | adds MAKO (third-party Vulkan layer) as an extra frame generator; 25 files; only if FSR FG fails |
| 4038 | perf(gpu/pipeline): parallel ListedShaders indexing and batc | port | parallel shader catalog hashing, batched manifest reads; startup only; small hand-merge (created.rs 1 hunk) (low) |
| 2572 | fix(shader): bound untrusted DXBC signature counts | skip | malformed DXBC; changes shader crate (full rebuild) for nothing |
| 2243 | linux: leave the frame generator unnamed so FSR's generates  | port | run.sh names the DLSS generator when nvngx_dlssg.dll ships, so FG stays off on AMD; clean, 3 files (trivial) |
| 2252 | perf(gpu): index Picks::by_watch with 1 MiB spatial buckets | port | by_watch spatial index for heap_buffers; small hand-merge (draw.rs 1 hunk); overlaps #4136; profile was Windows (low-medium) |
| 1025 | perf(gpu): eliminate O(/H/x/F/) Held::retain and hot-path Ve | port | finals.rs scoped eviction, no per-frame allocs; clean, 1 file, hot path (low) |
