# New PRs and forks, sorted by OpenJev (2026-12-10)

Fetch 2026-12-10 19:01: 295 new PRs (2,212 total), 6 new forks, 240 new fork commits. Compare failed: DekompileDisDih/larp-xmem, rickestrickster/larp.
OpenJev: 535 new verdicts in 587 s. PRs: 148 want, 4 maybe, 143 skip. Fork commits: 110 want, 130 skip. Server stopped after.

## want, confidence >= 0.9
- pr 5409 (0.944): perf(gpu): batch fillclose, lock-free hudless cache, O(N^2) poolheap packing, and indexed pieces FreeRuns
- pr 5408 (0.93): perf(gpu): remove list state mutexes, dedup barrier reads, and batch sparse tile unmaps
- pr 5401 (0.95): perf(gpu): AMD root signatures (constants first + deny unused stages)
- pr 5349 (0.9): perf(input): separate SDL device enumeration from sampling
- pr 5290 (0.905): fix(tools/measure): name the GPU larp ran on, from its log
- pr 5254 (0.93): feat(gpu): port LARP_FSR_VERSION upscaler version override to main
- pr 5248 (0.962): AMD Anti-Lag 2: insert the per-frame delay and give the driver the title's max FPS
- pr 5242 (0.923): perf(gpu/pipeline): on AMD, make the pipelines created next to drawn ones in the background
- pr 5184 (0.95): fix(input): restore mouse cursor behavior under Proton
- pr 5165 (0.908): perf(settings): paint the new-look F10 menu 3.8x faster at 4K (#5116)
- pr 5118 (0.946): fix(linux): prefer configured Proton path over shell export
- pr 5017 (0.949): perf(shader): byte-identical translator speedups (~7% faster)
- pr 4915 (0.903): fix(shader): read an inline float of a 64-bit operand as a double
- pr 4834 (0.927): gpu: cap the kept-mip trim ask at the reserve, keep a floor (LARP_TRIM_CAP, LARP_TRIM_V2)
- pr 4703 (0.922): fix(loader): a frame batch take that finds the pool empty waits for a context instead of breaking (#2989)
- pr 4633 (0.906): Fix RADV facial workspace and partial-wave FP16 sums
- fork_commit Bad3r/larp@84da8bcd8ba9 (0.962): feat(linux): add AMD RADV vkd3d-proton and dxil-spirv patches
- fork_commit Bad3r/larp@12f9f780b3c5 (0.916): perf(gpu): check for a tracked phone-photo target before its layout
- fork_commit Bad3r/larp@c8252764474e (0.949): fix(linux): write linux.env values in single quotes
- fork_commit Bad3r/larp@12e987e3f3f0 (0.955): feat(linux): ship the patched vkd3d-proton DLLs
- fork_commit Bad3r/larp@586ac877c0ed (0.938): fix(gpu): read a saved frame's rows only to the last row's texels
- fork_commit Bad3r/larp@96d88f650294 (0.947): fix(linux): disable Steam's Fossilize layer and own the Mesa shader cache
- fork_commit Bad3r/larp@2c56bd040942 (0.906): fix(shader): restrict empty-EXEC loop stall guard to lane reads reaching branches
- fork_commit Bad3r/larp@9d1782181048 (0.907): fix(gpu): land phone-camera photos before the title reads them
- fork_commit Bad3r/larp@53a6bc080dce (0.918): fix(gpu): stop phone-photo checks reading released resources and honour LARP_PHONE_PHOTO_BACK=0
- fork_commit Bad3r/larp@649205b71d6d (0.908): perf(gpu): skip unused record buffers when a table's list is built
- fork_commit Bad3r/larp@201c3e5f1b6a (0.962): fix(gpu): fix unbounded VRAM growth and GPU heap pinning
- fork_commit Bad3r/larp@a3bc15ee4acd (0.903): perf(shader): port LARP_MESH_DYNAMIC_COUNTS dynamic mesh output counts and culling

## Read by Claude
- #5248 (open) Anti-Lag 2 was a no-op: larp never made the null call that inserts the delay, and max_fps was 0. plus12 has the
  Anti-Lag 2 code (off by default, LARP_ANTILAG2). RADV here exposes VK_AMD_anti_lag; whether vkd3d-proton passes
  Anti-Lag 2 through is untested. Candidate for the added latency.
- #4633 (open) focused rebase of #183 (RADV partial-wave FP16 sums + facial expression compute replacement; story faces
  deform/flicker, #110). plus12 has the original #183 merge; check what the rebase adds.
- #5401 (merged upstream) AMD root signatures, constants first. #5242 (open) AMD: pipelines next to drawn ones made in
  the background. #4703 (open) loader frame batch waits instead of breaking (#2989).
- Bad3r/larp fork (140 commits ahead): patched vkd3d-proton and dxil-spirv for RADV, unbounded VRAM growth fix, phone
  photo fixes. Large; worth its own look.
- Nothing new for: DualSense over Bluetooth, the character ghost (#2908), FSR FG pacing. #5085 only adds diagnostics
  for the view-heap clamp (the null-slot warning).
