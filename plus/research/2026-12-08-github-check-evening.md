# larp on GitHub: PRs, forks, updates (checked 2026-12-08 ~13:30 UTC)
larpcity/larp: 10,801 stars, 1,826 forks, 1,117 open issues+PRs, last push 13:26 UTC. No `gh` on the test PC: checked with
`git fetch` in ~/Games/larp/src-plus6 and the public GitHub API (curl). README's `~/Games/larp/git-main/` no longer exists.

## Releases
- v1.2.6-rc.1 (Windows NVIDIA, pre, 05:44 UTC) and **v1.2.6-linux-rc.1** (Linux/Proton test, 06:17 UTC). Its headline,
  #3445 (fast warm starts under Wine: ~7.5 min to seconds; one full shader rebuild), is already in plus7 and plus8.
- Branch `release/linux-v1.2.6-rc.2` exists, not released: adds #1181 (title textures in heaps, Linux opt-in),
  #1944 (log line), #1726 (keep the screen awake while the game runs).

## main since the plus7 pass (15 commits, 05:52-12:26 UTC)
- In plus7: #3251 (SSR 4x4 squares), #3256 (no host device in shader replacement). plus8 has neither (plus6 base).
- In neither build: #2219 (a concurrent publisher's pipeline cache file counts as a hit), #2338 and #2226 (small perf),
  #1937 (hold world LOD scale at lod_scale), #2023 (CPU reverb bypass), #3250 (LARP_STACKS overflow clamp),
  #2480 / #3232 (warnings and log lines), #2741 (ViceHook .asi load), docs/tests.

## New PRs: 139 opened 04:30-13:25 UTC (open unless said). Ones that fit AMD/RADV/Proton
- #3767 keep tiled sparse buffers on with RADV under Wine
- #3672 / #3673 console wave64 compute as two full host waves on 32-lane hosts (RDNA), barrier-in-loop fix
- #3535 opt-in AMD kill form keeping quad partners (stepped outlines above foliage)
- #3611 MVFG: replaced history textures retired safely, scoped UAV barriers (we have not tried MVFG yet)
- #3624 FSR 2x pacing through AMD's FidelityFX DX12 proxy swap chain
- Also perf: #3740 (2 background compilers after world load), #3571 (128 MiB upload heap thrash), #3569 targeted
  barriers, #3570 submit coalescing, #3462 (already watched). Settings: #3563/#3576 F10 frame cap applies at once.

## Forks
- **iceboerg00/larp-amd amd-4.6.1** (09:23 UTC, 2,572 stars). Now names Linux. Three hits on our setup:
  1. FSR frame generation flickered black; **RX 9070 XT on Linux: 714 of 1432 frames black before, 0 after** (its PR 622).
  2. Page-fault device losses on an RX 9070 XT (its issue 698): graphics queue now waits for copy-queue tile writes
     (`LARP_TILES_AFTER_COPIES=0` turns off). Same class as open upstream #3457.
  3. Coloured spots on lights/glass under Proton+AMD: its `no_live_quads` lists off under Wine (upstream did this for #1087).
  Still Windows-first and far from our base (see 2026-12-08-larp-amd-fork.md); larp-amd/main already fetched as a remote.
- Others are small: DekompileDisDih/larp-xmem (50, modified RADV for unified memory), TrinityForever15/larp-amd-rdna2
  (18, RX 6000), MrStuffnStuff/larp-amd-linux (10, no push since 12-07), the rest CNF re-uploads.

## Correction after reading the PRs (2026-12-09)
Our host runs console wave64 natively (play.log: "wave lanes min=32 max=64 effective=64"), so #3672/#3673 (32-lane
hosts: NVIDIA) do not apply. #3767 is already in our base. #3535 is for Windows' AMD default (NO_LIVE_QUADS=all), off under
Wine. #3611 is MVFG only (we use FSR FG). #3624 is native Windows AMD only (unchanged under Wine; would matter for the
Windows zips). Worth trying for us: #3740 (we run 12 compiler workers on 16 threads, as its repro), #3569, #3570, #3571, #3462.
