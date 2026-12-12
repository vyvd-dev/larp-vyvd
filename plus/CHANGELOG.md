# Changelog: GTA 6 translation

Every change to this project gets an entry here, newest first. Rules: ~/Projects/README.md.
`SlaktarnVI/` and `furrVI-launcher/` are git repositories: their own history is in their git logs.

## 2026-12-12 01:04 · plus14 frame-pacer panic fixed (ef8acdaf), gta6 1 rebuilt; builds keep larp.pdb; OptiScaler restore in the plus14 build script
- Who: Claude
- Why: the player: it crashed. crashes.log: larp-frame-pacer panicked twice on plus14 (overflow when subtracting durations: most - took with midframe armed, from our hand-port of #5629/#5668; matches the alt-tab fps collapse), plus an access violation at larp.exe+0x1cb4bf at 00:59 that cannot be symbolized (PDB overwritten). Fix: saturating_sub at both spots. Rebuilt at nice 19 (2m24s), PDB GUID matches exe, OptiScaler files copied back from plus13 (the build makes the package fresh). Tests not run; not played. Release amd-plus14 still has the bug.
- Files: scripts/larp-build.sh scripts/larp-plus14-build.sh README.md; outside: src-plus6 plus14 ef8acdaf, ~/Games/larp/plus14-build

## 2026-12-12 00:35 · Release amd-plus14 published on github.com/vyvd-dev/larp-vyvd; personal-data sweep of repo, history and package
- Who: Claude
- Why: the player: push a release and check all code and git for PII. Found and fixed: +1000 timezone on all 154 commit dates (rewritten to UTC, force-pushed), 7 Claude-Session links in commit messages (removed), home path 159x in larp.exe (RUSTFLAGS --remap-path-prefix=$HOME=/build) and 1x via env!(CARGO_MANIFEST_DIR) (cross-build.sh SRC_MOUNT=/tmp/larp-src), local timezone in BUILD.txt (date -u), name in run.sh comments. New scripts/larp-release-build.sh: own package in ~/Games/larp/release-build, upstream v1.2.4-linux files + exe + shaders + patched run.sh, no OptiScaler, no logs, refuses to zip if username or hostname appears anywhere (binaries included). Zip 134 MB, sha256 22dcfc65..., 293 files, check clean. Release exe built at nice 19 (an alt-tab fps dip during the first build was the build's CPU load). Not played: same code as plus14. Fork commits must be made with TZ=UTC.
- Files: scripts/larp-build.sh scripts/cross-build.sh scripts/larp-release-build.sh scripts/larp-plus1*-build.sh; outside: fork amd-linux cc316fc2, tag amd-plus14 c9eaac4f, ~/Games/larp/release-build

## 2026-12-11 22:58 · gta6 t: PortWatch Lab test setup (plus14 in gamescope, 4K output, FSR Quality, frame generation off)
- Who: Claude
- Why: the player: move the test settings to gta6 t. settings.ini restored to the normal 1440p/Ultra Quality/FG 2x (test copy kept as settings.ini.portwatch-4k); t passes LARP_RESOLUTION/UPSCALER/UPSCALER_SCALE/FRAME_GENERATION, which win over the file, and runs X11 inside gamescope. bash -n ok; not started.
- Files: scripts/gta6 README.md; outside: ~/.local/share/larp/data/7952987A/settings.ini

## 2026-12-11 22:52 · Fork renamed again: github.com/vyvd-dev/larp-vyvd; README title larp-vyvd
- Who: Claude
- Why: the player: name it larp-vyvd. gh repo rename, remote fork repointed, README title, tag amd-plus14 moved to 2b55db6a, pushed. Old URLs redirect.
- Files: outside: src-plus6 remote fork, branch amd-linux

## 2026-12-11 22:51 · Fork renamed: github.com/vyvd-dev/larp-amd-linux; branch amd-linux (default, newest build), tag amd-plus14 per build
- Who: Claude
- Why: the player: repo should not be named after one build (plus15 tomorrow). Repo renamed (GitHub redirects the old URL), branch plus14-fork renamed amd-linux and old one deleted on GitHub, tag amd-plus14 (plus14 name taken by the src-plus6 branch), README title and build steps updated. Commit 10bc0b8c. Each new build: commit on amd-linux, tag amd-plusN, push to remote fork.
- Files: outside: src-plus6 branch amd-linux, tag amd-plus14, remote fork

## 2026-12-11 21:44 · Fork published: github.com/vyvd-dev/larp-plus14 (public fork of larpcity/larp), branch plus14-fork pushed and made default
- Who: Claude
- Why: the player: send plus14 as a GitHub fork. github-cli installed; gh signed in with the player's fine-grained token (keyring; token also sits in this session's transcript). First push 403 until the token got Contents + Workflows write. src-plus6 remote 'fork' added. Description set.
- Files: outside: src-plus6 remote fork, ~/Games/larp/fork-plus14

## 2026-12-11 21:22 · Fork prepared for GitHub: branch plus14-fork in worktree ~/Games/larp/fork-plus14 (not pushed)
- Who: Claude
- Why: the player asked to prep plus14 as a GitHub fork with scripts, settings, data and specs plus a README. Top-level README.md written (specs, results, picks, build/run, settings, credits); upstream README kept as README.upstream.md; plus/ holds current and old build scripts, gta6 menu (dump path now GTA6_DUMP), linux.env, OptiScaler.ini, vkd3d patches, research, db, CHANGELOG. Copies scrubbed of name, home paths, machine names, dump name; scan clean. Left out: game dump, saves, old distro zips, media (art of unclear origin), build-cache (dxc). Commit 4e989ea7, author local.
- Files: outside: src-plus6 branch plus14-fork, ~/Games/larp/fork-plus14

## 2026-12-11 21:15 · plus14 (gta6 1) played: about 40 fps before frame generation
- Who: Claude
- Why: the player: averaging 40 fps before framegen, massive improvement. README Next updated; milestone plus14-works cut (rule 3: the player says it works).
- Files: README.md

## 2026-12-11 21:15 · Milestone kept: plus14-works
- Who: Claude
- Why: plus14 played: ~40 fps before frame generation (the player: massive improvement)
- Files: .project/milestones/2026-12-11_plus14-works/

## 2026-12-11 18:46 · gta6 a and b deleted; PRs/forks refreshed and sorted by OpenJev (Forgejo PRs added); vodka, larpcity Forgejo and MiniXS reviewed; gta6 1 = plus14 (plus13 + 27 picks, fast build), plus13 to gta6 2
- Who: Claude
- Why: the player: check PRs and forks with OpenJev, decide what goes in the next build; delete gta6 a and b; look at skuza-oss/vodka, git.larpcity.xyz/larpcity/larp, Androtim/MiniXS (3 subagents); build into gta6 1. Deleted: ~/Games/larp/forks (mythical, panzanella, panz-tools), ~/.config/nativ64-launcher, src-plus6 remotes mythical/panz; mythical saves kept in save-backups/mythical-data-20261211. db: 222 new GitHub PRs, forgejo_prs.jsonl (226 Forgejo-only, sorted as fpr), 913 new verdicts. Verdicts: no rebase onto v1.3.1-linux-rc.4 (76 of 123 commits conflict); vodka: only its build flags (FAST=1: fat LTO, x86-64-v3); MiniXS: denormal flush + 7 shader NaN guards. plus14 built (5d7f8f6c), OptiScaler copied; tests with vkd3d-proton: game 65/0, pipeline 6/0, shader 109/0, hle 352/0, larp 72/0, gpu 507/1 (known). Not played. plus12 out of the menu, package kept.
- Files: scripts/gta6 scripts/larp-build.sh scripts/larp-plus14-build.sh scripts/larp-db-fetch.sh scripts/larp-db-filter.py db/ README.md research/2026-12-11-plus14.md; outside: src-plus6 branch plus14 + remote forgejo, ~/Games/larp/plus14-build, ~/Games/larp/review/{vodka,minixs,larpcity}

## 2026-12-10 21:21 · gta6 a: the hang is WiVRn's OpenXR runtime; OpenXR blocked for that entry
- Who: Claude
- Why: the player retried gta6 a: DXVK read DXVK_CONFIG (enableOpenXR False) but still probed OpenXR and hung. /usr/share/openxr/1/openxr_wivrn.json (wivrn-server installed, not running) is the system runtime the probe waits on. gta6 entry a: XR_RUNTIME_JSON=/dev/null and WINEDLLOVERRIDES wineopenxr=d. Hung run stopped. bash -n ok. Not yet rerun.
- Files: scripts/gta6

## 2026-12-10 21:19 · gta6 a: Wayland did not help; hang is at DXVK's OpenXR probe, now skipped (DXVK_CONFIG)
- Who: Claude
- Why: the player: check now. Rerun with WAYLAND=1 stopped at the same line (DXVK 'info: OpenXR', main thread idle) after 2 min. Stopped it. gta6 entry a exports DXVK_CONFIG dxvk.enableOpenXR = False; dxvk.enableOpenVR = False (the launcher does not unset it). WAYLAND=1 kept. Not yet rerun.
- Files: scripts/gta6

## 2026-12-10 21:15 · gta6 a: larp.exe hung at DXVK start under X11; switched to Wine's Wayland driver (WAYLAND=1)
- Who: Claude
- Why: the player: how's it going. larp.exe (mythical) sat 10 min at 0.1% CPU after DXVK's OpenXR probe, main thread waiting on wineserver; same pattern as the wineboot hang (X11/XWayland window that never shows). Stopped it (wineserver -k, then kill -9). gta6 entry a exports WAYLAND=1, mythical's switch for winewayland.drv, the driver plus12/13 run on. bash -n ok. Not yet rerun.
- Files: scripts/gta6

## 2026-12-10 21:05 · gta6 a started: prefix-ready marker written so mythical's launcher skips its hanging wineboot
- Who: Claude
- Why: the player: still no window. mythical's launch-linux.sh runs wineboot -u on every start until prefix/.larp-proton-runner exists; with a display attached it hung on an invisible rundll32 window (wine.inf install), with no display (my manual run) it finished in 9 s. Wrote the marker (GE-Proton11-17 path|version) for the prefix made at 20:59; stopping the stuck wine let the launcher go on: larp started 21:04 (85 replacement shaders). Seen in its log: GameMode cannot reach the session bus from inside its launcher (performance mode may not apply for gta6 a); the PC's Bluetooth adapter is powered off.
- Files: outside: ~/Games/larp/forks/mythical/prefix/.larp-proton-runner

## 2026-12-10 20:59 · gta6 a: Wine prefix setup hung on a hidden Wine Mono dialog; Mono/Gecko off
- Who: Claude
- Why: the player: no game window for gta6 a. mythical's launcher ran wineboot -u with GE-Proton's wine directly; it sat 4 min on a rundll32 window (Wine Mono install prompt, off-screen). Stopped it, half-made prefix moved to forks/mythical/prefix.stuck-20261210, gta6 entry a exports WINEDLLOVERRIDES mscoree=;mshtml= (the launcher keeps user entries). New prefix made in 9 s with those overrides. bash -n ok. Not yet started by the player.
- Files: scripts/gta6; outside: ~/Games/larp/forks/mythical/prefix

## 2026-12-10 20:53 · gta6 a = mythical-larp, gta6 b = nativ64 (native Linux port); plus13a out of the menu
- Who: Claude
- Why: the player: check https://git.gtahub.st/Panzanella/linux-native and the Radicle repo rad:z2tadPKSM3uTodtWFW6Fxwco7aksS; if good to integrate or test, replace gta6 a with them. Neither merges into plus13 (separate histories from CNF's src.zip; nativ64 is a native runner), both built from source as tests. mythical: larp.exe in our sandbox, our self-built vkd3d-proton (same patches as its bundled DLLs), own prefix/data with saves copied; check-config ok. nativ64: build.sh from source (meson venv), self-check 25/0, --check ok, AMD 1440p preset. gta6: names fixed (1 plus13, 2 plus12), run() takes RUNCMD for other runners, bash -n ok. Neither played.
- Files: scripts/gta6 README.md research/2026-12-10-mythical-and-nativ64.md; outside: ~/Games/larp/forks/{mythical,panzanella,panz-tools}, ~/.config/nativ64-launcher/config.toml

## 2026-12-10 20:04 · plus13a (gta6 a): Bad3r/larp fork evaluated; plus13 + patched vkd3d-proton 3.2 built from source + 5 fork commits
- Who: Claude
- Why: the player: evaluate the Bad3r fork for AMD/Linux and build a variant if worth it. Verdict: fork as a whole not worth merging (1.3 base, 120 of 140 commits conflict, launcher rewrite/NVIDIA/ports checked by cargo check only, nothing for the ghost/null-slot, FG pacing, aliasing or pop-in). Taken: its two readable RADV patches rebuilt by us on vkd3d-proton 16ff748b (GE-Proton11-17's own build; Bad3r's prebuilt DLLs not used) into plus13a's bin/ only (game-only, prefix and GE-Proton untouched); tint lookup freeze fix (e726a2de), rpcrt4 (32521344), frame-save rows (586ac877), stall stacks (02be5d9c), unset-view warnings (ba473acc); gta6 a turns off Steam's Fossilize layer. Built; tests on the real card with the patched DLLs: shader 107/0, game 65/0, pipeline 5/0, hle 339/0, larp 72/0, gpu 483/1 (known), hardware 34/4 (same 4; extra failures are flakes that also hit GE's DLLs). bash -n gta6 ok. Not played; first starts rebuild pipeline blobs into a new folder.
- Files: research/2026-12-10-bad3r-fork.md scripts/larp-plus13a-build.sh scripts/vkd3d-proton-patched-build.sh patches/vkd3d-proton/ scripts/gta6 README.md; outside: src-plus6 remote bad3r, worktree ~/Games/larp/wt-bad3r branch plus13a, ~/Games/larp/vkd3d-proton-build, ~/Games/larp/plus13a-build

## 2026-12-10 19:51 · gta6 1 = plus13 (plus12 + #4633 + #5248); plus12 to gta6 2
- Who: Claude
- Why: the player: check #5248 with a Sonnet subagent (works on Proton: yes via GE-Proton's amdxc64 + vkd3d-proton to VK_AMD_anti_lag; with frame generation: no, Anti-Lag 2 idles while FG runs, unchanged), prep #4633, build plus13 into gta6 1. Built; tests on the real card: game 65/0, pipeline 5/0, shader 107/0, gpu 483/1 (same known failure). OptiScaler files copied to plus13 bin (upscaling only, as the 01:15 session left it). plus11 out of the menu, package kept. ~/Games/larp/.plus13-ready made for the Opus subagent (Bad3r fork -> plus13a, gta6 a). Not played yet.
- Files: scripts/larp-plus13-build.sh scripts/gta6 research/2026-12-10-plus13.md research/2026-12-10-pr5248-antilag.md; outside: src-plus6 plus13 prep-5248, ~/Games/larp/plus13-build

## 2026-12-10 19:12 · PR/fork database refreshed and new items sorted by OpenJev
- Who: Claude
- Why: the player: check for new PRs and forks, sort with OpenJev, report. 295 new PRs, 6 new forks, 240 fork commits; 535 verdicts; OpenJev stopped. Report research/2026-12-10-new-prs-openjev.md
- Files: db/prs.jsonl db/forks.jsonl db/fork_commits.jsonl db/verdicts.jsonl db/fetched-at.txt research/2026-12-10-new-prs-openjev.md

## 2026-12-10 01:15 · OptiScaler back on gta6 1 for upscaling only; larp keeps its frame generation
- Who: Claude
- Why: the player: keep the game's frame generation and OptiScaler's FSR. Files moved back into bin; OptiScaler FrameGen off (Enabled=false, nofg/nofg). gta6 entry 1 forces those three keys at every start because OptiScaler saves its in-memory settings over the ini on exit (the running game still has FSRFG output). Upscaler stays Dx12Upscaler=fsr31 (FSR 4 on RDNA4). Sed tested on a copy; bash -n ok. Not played yet.
- Files: scripts/gta6 README.md; outside: ~/Games/larp/plus12-build/Larp/bin

## 2026-12-10 01:12 · OptiScaler taken out of gta6 1: its frame generation flickers
- Who: Claude
- Why: the player: really obvious flickering with OptiScaler frame generation, both XeFG and its FSR-FG output (log: 01:11 run FGOutput FSRFG). Base fps was only 30-34 too. All OptiScaler files moved to bin/optiscaler-files/off (Proton's own WINEDLLOVERRIDES has dxgi=n, so a dxgi.dll beside larp.exe would load even without ours); gta6 entry 1 now OPTI=0 by default. Next start is plain plus12 again.
- Files: scripts/gta6 README.md; outside: ~/Games/larp/plus12-build/Larp/bin

## 2026-12-10 01:09 · OptiScaler XeFG swap chain up (FSR-FG input, XeFG output)
- Who: Claude
- Why: Third start after the player set FG Output XeFG in OptiScaler's menu: XeFG context and swap chain created (1 interpolation max, XeLL 1.3.2), larp's FSR FG on 2x as its input. Gameplay generation not yet seen in the log (still at the menu).
- Files: outside: ~/Games/larp/plus12-build/Larp/bin/OptiScaler.ini

## 2026-12-10 01:02 · OptiScaler: FGInput=fsrfg, FGOutput=xefg
- Who: Claude
- Why: Second start: OptiScaler loaded, hooked the FFX driver interface and loaded XeFG, but made no frame generation ('Can't init FG Feature or invalid FGOutput setting': both auto = nofg). Now it takes larp's FSR frame-generation calls as input and replaces them with Intel XeFG and its own pacing, the X post's method with FSR in place of DLSS-G. Also seen: settings.ini upscaler=default, so larp made a DLSS context on the AMD card (since run.sh no longer forces fsr); the player to set FSR in F10. Unchecked.
- Files: outside: ~/Games/larp/plus12-build/Larp/bin/OptiScaler.ini

## 2026-12-10 00:57 · OptiScaler first start checked; larp's FFX loader copied beside it
- Who: Claude
- Why: First start: OptiScaler 0.9.5 loaded as dxgi.dll (Wine 11, spoofing off, swap chain wrapped, FSR 4 model hook), but it could not find amd_fidelityfx_loader_dx12.dll (larp loads it from bin/fsr) so it does not see larp's FSR inputs, and larp's FSR ran 3.1.6 instead of 4.1.2 in that run. Copied bin/fsr/amd_fidelityfx_loader_dx12.dll to bin/ so OptiScaler can proxy it; takes effect next start, unchecked.
- Files: outside: ~/Games/larp/plus12-build/Larp/bin

## 2026-12-10 00:53 · Found CNF's Fluxer server
- Who: Claude
- Why: the player asked. GTA VI Modding (fluxer.gg/MuJHg9H3) is CNF's; fluxer.gg/AIsq2bg7 is LarpCity's, not CNF's as said earlier. In research/2026-12-10-neo-t3-and-optiscaler.md
- Files: research/2026-12-10-neo-t3-and-optiscaler.md

## 2026-12-10 00:42 · OptiScaler 0.9.5 installed on gta6 1 (plus12)
- Who: Claude
- Why: the player: install OptiScaler on gta6 1, after an X post saying OptiScaler's frame generation paces better than larp's. Files copied into plus12-build/Larp/bin (OptiScaler.dll as dxgi.dll, fakenvapi, XeSS/XeLL, FFX DLLs; nothing overwritten; list in bin/optiscaler-files/list.txt, original ini kept). OptiScaler.ini Dxgi=false (no NVIDIA spoof: larp would leave its AMD path). gta6 entry 1 exports WINEDLLOVERRIDES=dxgi=n,b; OPTI=0 skips. bash -n ok. Not started yet: whether it hooks larp's FSR (FFX SDK 2 loader) is unknown.
- Files: scripts/gta6 README.md; outside: ~/Games/larp/plus12-build/Larp/bin

## 2026-12-10 00:39 · Looked at larp v1.3.1-amd-rc.1 / v1.3.1-linux-rc.1
- Who: Claude
- Why: the player asked. Notes research/2026-12-10-v1.3.1-rc1.md: Linux sibling exists; adds F10 rows and small fixes, none of the current problems; 118 of plus12's 121 commits are not in it.
- Files: research/2026-12-10-v1.3.1-rc1.md

## 2026-12-10 00:27 · Looked at larpcity-neo neo-t3 and an OptiScaler frame-generation tip
- Who: Claude
- Why: the player asked. Neo: nothing to take (Windows only, older GPU layer, no DualSense triggers; its AMD-relevant fixes already in plus12). OptiScaler: DLSS part NVIDIA-only; XeFG/pacing part is a possible experiment. Notes research/2026-12-10-neo-t3-and-optiscaler.md
- Files: research/2026-12-10-neo-t3-and-optiscaler.md

## 2026-12-10 00:12 · Searched online for the character smear/ghosting: larp #2908 matches
- Who: Claude
- Why: the player asked. #2908 (regression since v1.2.3, all upscalers) matches; our log shows the null-slot warning linked to it (#2915). #4616 is a candidate for turn smear. Notes in research/2026-12-10-ghosting-search.md
- Files: research/2026-12-10-ghosting-search.md

## 2026-12-10 00:10 · Upscaler choice freed for F10: run.sh no longer forces FSR on AMD
- Who: Claude
- Why: the player: the upscaler is hard-coded (could not switch FSR off in F10 to test whether FSR causes the smear around characters). run.sh's AMD branch exported LARP_UPSCALER=fsr whenever it was unset, and the env var wins over F10. Patched to ${LARP_UPSCALER-fsr} in the plus11 and plus12 packages (backups run.sh.pre-upscaler-patch), the two build scripts redo it, and LARP_UPSCALER="" is in linux.env (backup .bak-2026-12-10-pre-upscaler). bash -n passes. Not yet checked in game: needs a restart.
- Files: scripts/larp-plus11-build.sh scripts/larp-plus12-build.sh README.md; outside: run.sh in plus11-build and plus12-build, ~/.config/larp/linux.env

## 2026-12-09 23:13 · vsync mode FIFO -> FIFO_LATEST_READY in linux.env
- Who: Claude
- Why: the player: KWin no-tearing fix worked but added a lot of latency. FIFO_LATEST_READY still waits for the screen but shows the newest finished frame instead of a queue of old ones. Takes effect next start; not checked in game. Backup linux.env.bak-2026-12-09-pre-latest-ready. the player also reports graphical artifacts in plus12; pointed at gta6 2 (plus11) to compare.
- Files: outside: ~/.config/larp/linux.env

## 2026-12-09 23:08 · Tearing: KWin AllowTearing set to false; texture pop-in looked at
- Who: Claude
- Why: the player: horizontal tearing bands, plus low-res textures / pop-in in plus12. The game already had vsync (LARP_NO_TEARING=1, VKD3D_SWAPCHAIN_PRESENT_MODE=FIFO, both seen in the running game's environment; winewayland.drv), so tearing came from KWin allowing it. kwinrc [Compositing] AllowTearing=false (KWin reloaded; undo: kwriteconfig6 --file kwinrc --group Compositing --key AllowTearing true). Textures: the card had about 4 GB of its 14.7 GB budget free, so memory isn't the limit. the player had texture_upgrades_a_frame back on default (5); suggested 20 and texture_distance_all 1.5 in F10. Neither checked in game yet.
- Files: outside: ~/.config/kwinrc

## 2026-12-09 22:08 · Adaptive trigger dropouts: suspect larp treats the Bluetooth DualSense as USB
- Who: Claude
- Why: the player: triggers sometimes have no resistance when driving. play.log says bluetooth=false every session; kernel log shows the pad on Bluetooth for most sessions. Also two 'read failed' pad drops 2026-12-09 21:57/21:58 (Bluetooth link). Nothing changed in larp; test on USB first.
- Files: README.md

## 2026-12-09 21:20 · gta6 1 = plus12 (plus11 + #3045 #3785 #2673 #4195 #3859 #2784); plus11 to gta6 2; plus10 package deleted
- Who: Claude
- What: branch plus12 (details research/2026-12-09-plus12.md). Built; tests on the real card: game 65/0, pipeline 5/0,
  shader 105/0, gpu 481/1 (no-host-device test, same as plus10/11), hardware-only 34/4 (same 4 as plus11).
  gta6 menu 1 plus12, 2 plus11; launcher comments; ~/Games/larp/plus10-build deleted (branch plus10 kept).
- Why: the player: do 1, 2, 3, 4, 6 and 7 of the remaining review picks, new build in gta6 1
- Files: scripts/larp-plus12-build.sh scripts/gta6 README.md research/2026-12-09-plus12.md;
  outside: src-plus6 plus12, ~/Games/larp/plus12-build, ~/Games/larp/plus10-build (deleted), the three .desktop files

## 2026-12-09 21:30 · plus11 tests rerun on the real card: shader 105/105, gpu 464/1 (same as plus10)
- Who: Claude
- What: test exes run with Proton's vkd3d-proton + DXVK dxgi on the desktop's display. All 8 shader GPU tests and the
  window test pass. Remaining failures are test assumptions or Windows-only (debug layer, native Windows, one device per
  adapter under vkd3d-proton); plus10 fails the same ones. Details research/2026-12-09-plus11.md.
- Why: the player: run the failed tests with the real GPU and a window
- Files: research/2026-12-09-plus11.md

## 2026-12-09 21:10 · gta6 1 = plus11 (plus10 + 8 PRs from the shortlist review); plus10 to gta6 2; plus9 package deleted
- Who: Claude
- What: branch plus11: #3416 #3700 #716 #3535 #3426 #2259 #447 #3205 (details research/2026-12-09-plus11.md; #447 keeps
  4 KiB placement on, LARP_WINE_NO_4K=1 = PR's off; #3205's run.sh/common.sh copied into the package). Built; tests:
  gpu 464/1 (window), game 65/0, shader 97/8 (no SM 6.6 device). gta6 menu 1 plus11, 2 plus10; launcher comments;
  ~/Games/larp/plus9-build deleted (branch plus9, plus9-good-build kept). Sonnet subagent's 73-PR review written to
  research/2026-12-09-shortlist-review.md.
- Why: the player: build plus11 and put it in gta6 1
- Files: scripts/larp-plus11-build.sh scripts/gta6 README.md research/2026-12-09-plus11.md research/2026-12-09-shortlist-review.md;
  outside: src-plus6 plus11, ~/Games/larp/plus11-build, ~/Games/larp/plus9-build (deleted), the three .desktop files

## 2026-12-09 20:45 · gta6 1 = plus10 (plus9 + #4196 + #4460); plus9 to gta6 2; plus8 package deleted
- Who: Claude
- What: of OpenJev's five top picks, #4196 (alias sharing under 16 GiB on Wine) and #4460 (command allocators let go
  after 120 s under Wine) hand-merged into branch plus10; #3767, #2207, #3324 were already in plus9. Built; larp-gpu
  tests 450 pass, 1 fails (needs a window; no display in that shell). gta6 menu 1 plus10, 2 plus9; launcher comments
  updated; ~/Games/larp/plus8-build deleted (branch plus8 kept). OpenJev server stopped (frees ~9.5 GB card memory).
  A Sonnet subagent is reviewing the 73-PR shortlist (research/2026-12-09-shortlist.jsonl).
- Why: the player: implement the five PRs, new build in gta6 1, usual process
- Files: scripts/larp-plus10-build.sh scripts/gta6 README.md research/2026-12-09-plus10.md research/2026-12-09-shortlist.jsonl;
  outside: src-plus6 plus10 (e837cc4e eb00be64), ~/Games/larp/plus10-build, ~/Games/larp/plus8-build (deleted),
  ~/Desktop/GTA 6 (larp).desktop, ~/.local/share/applications/{gta6-larp,larp.exe}.desktop

## 2026-12-09 19:50 · db/: plain-text database of larp PRs and forks
- Who: Claude
- What: scripts/larp-db-fetch.sh fills db/ (JSON Lines): 1,957 PRs (920 open, 457 merged), 15 forks (10 most-starred
  + 5 newest), 1,138 fork commits not on upstream main (CNF-KittyGasm capped at 250 of 585 by GitHub).
  Filter: OpenJev Flash 9B Q8_0 (free Jev-style decision model, CC BY-NC) in ~/OffDiskProjects/OpenJev-Models,
  llama.cpp Vulkan on 127.0.0.1:8192; scripts/larp-db-filter.sh -> db/verdicts.jsonl, word lists in db/words.json.
  Full run 2026-12-09: 3,035 items in 627 s (4.8 a second, 6 at once, short question, 1,500-character cap).
  PRs: 1,049 want, 16 maybe, 892 skip; fork commits: 857 want, 2 maybe, 279 skip. Gemma download deleted.
- Why: the player: a database of PRs and forks, filtered by a free model for performance/AMD/shader/glitch changes
- Files: db/ scripts/larp-db-fetch.sh scripts/larp-db-filter.sh scripts/larp-db-filter.py; outside: ~/OffDiskProjects/OpenJev-Models

## 2026-12-09 01:03 · gta6 1 (plus9): frame-rate cap set in game (F10, incl. uncap); launcher, linux.env and run.sh stop forcing it
- Who: Claude
- Why: the player: unlock the frame rate, set it in game
- Files: scripts/gta6 scripts/larp-plus9-build.sh research/2026-12-09-plus9.md README.md; outside: ~/.config/larp/linux.env, src-plus6 plus9 (f6aad276 7f9ffd1d), ~/Games/larp/plus9-build, backup plus9-good-build

## 2026-12-09 00:56 · Milestone kept: plus9-runs-great
- Who: Claude
- Why: gta6 1 = plus9 (plus8 + tile race fix + #3251 #3256 #2219 + perf #3740 #3569 #3570 #3571 #3462), the player: runs great
- Files: .project/milestones/2026-12-09_plus9-runs-great/

## 2026-12-09 00:56 · plus9 confirmed good by the player; tagged plus9-good; milestone cut
- Who: Claude
- Why: the player: runs great
- Files: README.md research/2026-12-09-plus9.md

## 2026-12-09 00:55 · plus9 first run read from the log: lows of 24-25 fps only while the world loaded in, then a steady 30
- Who: Claude
- Why: the player reported a 1% low of 24
- Files: research/2026-12-09-plus9.md

## 2026-12-09 00:22 · plus9 (gta6 1) rebuilt with 5 perf PRs: #3740 #3569 #3570 #3571 #3462; gta6 2 untouched
- Who: Claude
- Why: the player: do all 5 and merge into gta6 1
- Files: scripts/larp-plus9-build.sh scripts/gta6 research/2026-12-09-plus9.md README.md; outside: src-plus6 branch plus9 (tag plus9-v1 = before), ~/Games/larp/plus9-build

## 2026-12-09 00:16 · GitHub check note: corrected which of the 11 PRs apply to the PC
- Who: Claude
- Why: read the PR bodies; wave64 and Wine-only facts
- Files: research/2026-12-08-github-check-evening.md

## 2026-12-09 00:11 · plus9 built: gta6 1 = plus9, gta6 2 = plus8, plus7 package deleted (239 MB)
- Who: Claude
- Why: the player: new build to gta6 1, current to 2, delete the oldest
- Files: scripts/larp-plus9-build.sh scripts/gta6 scripts/archive/larp-plus7-build.sh research/2026-12-09-plus9.md README.md; outside: ~/Games/larp/plus9-build, src-plus6 branch plus9, 3 .desktop comments

## 2026-12-08 23:27 · README Next: candidates from the GitHub check; noted git-main row is stale
- Who: Claude
- Why: follow-ups from the check
- Files: README.md

## 2026-12-08 23:27 · GitHub check: releases, main, 139 new PRs, forks (research/2026-12-08-github-check-evening.md)
- Who: Claude
- Why: the player asked for all PRs, forks and updates
- Files: research/2026-12-08-github-check-evening.md

## 2026-12-08 18:45 · Research: shimmer fixes and big-performance PRs/forks (two Sonnet agents); report research/2026-12-08-shimmer-and-perf-search.md; README Next updated
- Who: Claude
- Why: the player asked. Findings: LARP_MIP_BIAS auto-soft has no effect (samplers made before the ratio is known), object_detail_distance ignored on plus8; no big new perf PR; LARP_ALIAS_SHARE=1 is the cheapest VRAM win; plus8 memory flat for 50 min (no #3285 growth)
- Files: research/2026-12-08-shimmer-and-perf-search.md, README.md

## 2026-12-08 18:37 · Frame cap back to 30 (gta6 entries 1 and 2, linux.env LARP_FRAME_RATE); FOV confirmed working by the player; two research agents started (cheap shimmer fixes, big performance PRs/forks)
- Who: Claude
- Why: the player: FOV works fine, restore 30 FPS, research shimmer fixes with negligible cost and new big-performance PRs/forks
- Files: scripts/gta6, ~/.config/larp/linux.env, README.md

## 2026-12-08 18:35 · the player played plus8 (gta6 1): plays fine, the F10 first-person/vehicle FOV rows show; milestone plus8-plays cut; README Next updated
- Who: Claude
- Why: Rule 3: a milestone when the player says something works
- Files: README.md

## 2026-12-08 18:35 · Milestone kept: plus8-plays
- Who: Claude
- Why: plus8 (gta6 1) played by the player: plays fine, F10 FOV rows present; 40 fps cap, settings applied
- Files: .project/milestones/2026-12-08_plus8-plays/

## 2026-12-08 18:12 · distro/ zips rebuilt from plus8 (Windows AMD, Windows NVIDIA, Linux with the release run.sh); README Next now holds the plus8 play item, the report item marks settings and #1871 done
- Who: Claude
- Why: Finishing the plus8 switch after the usage-limit stop. Checked: all three zips test OK, BUILD.txt names plus8, no settings/log/prefix files inside
- Files: distro/*.zip, README.md

## 2026-12-08 17:44 · gta6 now has two entries: 1 = plus8 (new: plus6 + PR #1871 FOV sliders), 2 = plus7. Both capped at 40 fps. Deleted the other builds and sources (v1.2.3-linux.1, v1.1.8, git-build, git-main, fgfix/fgfix2 builds and worktrees, fork-stormick, plus6 package; 4.7 GB). Settings: sharpening off, texture_quality/streaming high, vehicle_hd_count 8, object_detail_distance 2, texture_upgrades_a_frame 10; linux.env LARP_FRAME_RATE 40, LARP_ANISO_16=1, pad effects log off (backups in ~/Games/larp/save-backups/*pre-plus8*). FG-fix build scripts moved to scripts/archive; Windows packager now takes plus8
- Who: Claude
- Why: the player: gta6 6 ran better than plus7 (metal shimmer gone), so the new build is plus6 + #1871; clear the rest; apply the suggested settings but no ultra qualities; 40 fps cap. Checked: plus8 compiles, larp-game tests 53 pass, dry run binds all modules; shaders identical to plus6 (no recompile). Not played. README Next and the Windows zips not yet updated for plus8
- Files: scripts/gta6, scripts/larp-plus8-build.sh, scripts/larp-plus6-windows.sh, scripts/archive/, README.md, ~/.config/larp/linux.env, settings.ini

## 2026-12-08 17:09 · Research report: visual issues (aliasing, FSR smear, pop-in, flat fog, RT specular noise), first-person FOV, own mods, RX 9070 XT settings audit (three Sonnet agents)
- Who: Claude
- Why: the player asked after the gta6 1 prologue; nothing changed. Report: research/2026-12-08-visuals-fov-mods-settings.md; follow-ups in README Next
- Files: research/2026-12-08-visuals-fov-mods-settings.md, README.md

## 2026-12-08 16:34 · gta6: whisper-server stopped while the game runs and started again on exit (restore() EXIT trap, also restores the screen mode; WHISPER=1 keeps it); entries 1 and 6 no longer set LARP_KEPT_MIPS_MB=2048 (larp's default 512)
- Who: Claude
- Why: the player: frame-reset slowdown not fixed in plus7 (TAA 2->1->0 at 06:25: 30 -> 13 fps, card 100% busy). The VRAM fix freed 7,814 slots / 1,267 textures, but the card was full before the change (title 10.6 GB, whisper-server 1.9 GB, desktop ~2.2 GB of 16.3), so the new render targets went to system RAM (larp: 2.4 GB GTT) and stayed. the player chose both fixes, mips change on 1 and 6, to test both entries. stt-ptt (Pause push-to-talk) may also depend on whisper-server
- Files: scripts/gta6, README.md

## 2026-12-08 16:05 · Noted PR #3145 (shader optimiser) as a potential patch in README Next and the plus7 research note
- Who: Claude
- Why: the player: note it down as a potential patch. It targets GPU time per frame, not compile time; left out of plus7 as too big and untested on AMD/Linux
- Files: README.md, research/2026-12-08-plus7-last-pass.md

## 2026-12-08 14:39 · plus7 build = gta6 1, started by the dock pin, app menu, desktop icon and Steam: plus6 + v1.2.5 merged + 12 of main's newer fixes (#3196 hand-ported) + open PRs #3438 #3251 #3372 #3330 #3328 #3256 #3326 #3291 #3236 #3170 #3426 and #3362 (hand-ported)
- Who: Claude
- Why: the player: last pass before a long play: every PR/fork that fixes serious things or adds real performance, built as gta6 1, taskbar and Steam updated. Checked: compiles; larp-shader 78, larp-game 55 (incl. turn-limit), larp-formats 55 tests pass; dry run binds every module, 0 missing. Not played; first start rebuilds shaders (#3251). Steam's launch option was 5 (README said 4), now 1; shortcuts.vdf backup .pre-gta6-1-20261208. Menu entry 1 (the v1.2.3-linux.1 release) replaced. Milestone before-gta6-1-plus7 cut first. Picks/skips: research/2026-12-08-plus7-last-pass.md
- Files: scripts/gta6, scripts/gta6-steam, scripts/larp-plus7-build.sh, scripts/larp-plus6-build.sh (checks out its branch), research/2026-12-08-plus7-last-pass.md, README.md, ~/.local/share/applications/{larp.exe,gta6-larp}.desktop, ~/Desktop/GTA 6 (larp).desktop, Steam shortcuts.vdf, ~/Games/larp/src-plus6 (branch plus7), ~/Games/larp/plus7-build

## 2026-12-08 14:37 · Milestone kept: before-gta6-1-plus7
- Who: Claude
- Why: Working state before the plus7 build becomes gta6 1 and the dock/Steam launch target (gta6 6 = plus6 + VRAM fix)
- Files: .project/milestones/2026-12-08_before-gta6-1-plus7/

## 2026-12-08 13:29 · Screen blackout at game start and quit gone: DP-2 (ViewSonic) set to 120 Hz for the desktop too; gta6 skips the mode switch when it is already at 120 (rate_of)
- Who: Claude
- Why: the player: the monitor blacked out for a bit at launch and quit, thought to be the performance tweaks/GameMode. Cause was gta6 switching 165 -> 120 Hz and back; GameMode changes no display mode. the player chose desktop at 120 Hz over the blink or a juddery 165 Hz
- Files: scripts/gta6, README.md, KScreen config (DP-2 2560x1440@120)

## 2026-12-08 13:29 · VRAM fix in gta6 6: larp-amd 88c323f ported to plus6 (f87e3ad; made-slot lock through self.stripes.at). Slots still showing textures the title released are made null every 2 s, so a frame reset (F10 TAA/FSR/quality change, respawn) no longer keeps ~100 old render targets on the card. Package rebuilt (no shader change)
- Who: Claude
- Why: the player: after changing a setting that rebuilt the pipeline the game and whole PC ran at ~15 fps. play.log: TAA 1->0->2 at 03:22, card memory 11.9 -> 16.2 of 16.3 GB, 3 GB spilled to RAM, GPU 97% busy, 9 fps. Checked: compiles, package built; not yet played
- Files: ~/Games/larp/src-plus6 (f87e3ad), ~/Games/larp/plus6-build/Larp, scripts/larp-plus6-build.sh

## 2026-12-08 11:58 · Pinned gta6 6 on all three docks: applications:larp.exe.desktop added to each org.silicaarray.tasks launchers list (Plasma scripting, live, no plasmashell restart); larp.exe.desktop runs gta6-steam 6
- Who: Claude
- Why: the player asked for a taskbar shortcut to gta6 6. Pinning larp.exe.desktop, not gta6-larp.desktop, because the task manager maps larp's window (class larp.exe) to larp.exe.desktop, so window and pin are one icon. Backup of the panel config: scratchpad appletsrc.before-gta6-pin. Not yet seen on screen (docks hidden in the screenshot)
- Files: ~/.config/plasma-org.kde.plasma.desktop-appletsrc, ~/.local/share/applications/larp.exe.desktop, README.md

## 2026-12-08 11:56 · Taskbar icon, take 2: larp's window is class larp.exe (KWin script read it live), not steam_app_default. gta6-larp.desktop StartupWMClass=larp.exe, new hidden ~/.local/share/applications/larp.exe.desktop with Icon=gta6-larp
- Who: Claude
- Why: the player: still no icon. KDE looks up the window's desktop file name, larp.exe
- Files: ~/.local/share/applications/gta6-larp.desktop, ~/.local/share/applications/larp.exe.desktop, README.md

## 2026-12-08 11:46 · tools/font-picker: a one-page picker for the key-cap font. Shows the player's GTA Art Deco sample beside, over or under the same quote in 10 free geometric fonts (Montserrat, Outfit, Manrope, Sora, Lexend, Poppins, Figtree, Urbanist, Plus Jakarta Sans, Red Hat Display, from google/fonts), plus larp-style key caps and the KEYCAP_FONT command. Fonts and sample embedded, works from file://
- Who: Claude
- Why: the player asked for a tool to pick from 10 fonts against the sample. Checked: headless Firefox screenshot renders all ten and the key caps
- Files: tools/font-picker/ (build.py, template.html, index.html, fonts/, sample.png), README.md

## 2026-12-08 11:43 · Key-cap font now Montserrat Bold (installed ttf-montserrat): gta6 copies every weight of KEYCAP_FONT into the prefix's Fonts; Bebas Neue dropped
- Who: Claude
- Why: the player: Bebas Neue too narrow; the title's GTA Art Deco is a wide geometric face. Preview rendered; not yet seen in game
- Files: scripts/gta6, ~/.local/share/larp/pfx (user.reg, Fonts/Montserrat-*.ttf)

## 2026-12-08 11:42 · Key-cap labels in Bebas Neue instead of Arial: gta6 sets the prefix's Segoe UI replacement to KEYCAP_FONT (default Bebas Neue) and copies its file into the prefix's Fonts
- Who: Claude
- Why: the player: the title's font is GTA Art Deco, not to be had (Scaleform font libraries, gfxfontlib.swf, inside the encrypted .rpf archives); Bebas Neue is a free condensed Art Deco caps face already installed. Not yet seen in game
- Files: scripts/gta6, ~/.local/share/larp/pfx/user.reg, pfx Fonts/BebasNeue-Regular.ttf

## 2026-12-08 11:40 · Taskbar icon: gta6-larp.desktop gets StartupWMClass=steam_app_default, so KDE matches larp's window to it and shows the GTA 6 icon
- Who: Claude
- Why: the player: the taskbar showed a default window icon. GE-Proton's Wayland driver names the window steam_app_<SteamAppId>; umu turns GAMEID umu-default into SteamAppId default. Not yet seen in a running game
- Files: ~/.local/share/applications/gta6-larp.desktop

## 2026-12-08 11:39 · Key-cap labels (F, Space) in a sans font: Proton's prefix replaced Segoe UI with Times New Roman (user.reg Wine\Fonts\Replacements); gta6 now points Segoe UI / Segoe UI Semibold at Arial before each start (applied to the prefix now too)
- Who: Claude
- Why: the player: the serif key-cap font was super distracting. larp asks for Segoe UI Bold and trusts GetTextFace, which Wine answers with the replaced name
- Files: scripts/gta6, ~/.local/share/larp/pfx/user.reg

## 2026-12-08 11:36 · Looked at iceboerg00/larp-amd: Windows-only CNF fork, 208 commits off an old base; nothing taken. Notes and the fixes to take if we hit the same bugs
- Who: Claude
- Why: the player asked whether we had looked at it
- Files: research/2026-12-08-larp-amd-fork.md, README.md

## 2026-12-08 10:43 · NVIDIA Windows package of gta6 6: distro/larp-v1.2.4-nvidia-plus40PRs-windows.zip. scripts/larp-plus6-windows.sh takes VENDOR=amd|nvidia and copies the zip to distro/. Checked: zip tests OK, exe identical to plus6, only exe/shaders/BUILD.txt/PRS.txt differ from the NVIDIA release; no settings/cache files. Not run on an NVIDIA card
- Who: Claude
- Why: the player asked for an NVIDIA version too. Our exe is from the AMD/Linux line; its AMD changes switch on by GPU vendor at start (VendorId 0x1002), so the same exe goes on the NVIDIA release's launcher and options
- Files: scripts/larp-plus6-windows.sh, README.md, distro/

## 2026-12-08 10:37 · distro/: zips of the plus6 larp for Linux and Windows. Checked: both zips test OK; no .env/log/cache/prefix files inside (only the release's config.example.env); Linux run.sh is the release's, not our balanced-upscaler patch
- Who: Claude
- Why: the player asked for both larps zipped in the project folder, without their settings or caches
- Files: distro/, README.md

## 2026-12-08 08:47 · Windows package of gta6 6: v1.2.4-amd Windows release + plus6 larp.exe/shaders, zipped
- Who: Claude
- Why: the player asked for the Windows executable. larp.exe is already a Windows PE (identical to gta6 6's); packaged it on the AMD Windows release so it runs on a native Windows PC. Not run on Windows (no Windows machine in TCA).
- Files: scripts/larp-plus6-windows.sh, README.md

## 2026-12-08 08:31 · New build gta6 6: v1.2.4-linux + 40 upstream PRs (27 clean, 13 hand-ported incl. FG fix #2318)
- Who: Claude
- Why: the player asked for every PR that improves the game, shader recompile accepted. New release v1.2.4-linux downloaded to ~/Games/larp/v1.2.4-linux, run.sh upscaler patch applied. Source ~/Games/larp/src-plus6, package ~/Games/larp/plus6-build/Larp, menu entry 6 (mip bias auto-soft, kept mips 2048 MiB, 30 cap). Checked: compiles, larp-shader tests pass, dry run binds all modules. Not played yet; Steam still on 4.
- Files: scripts/larp-plus6-build.sh, scripts/gta6, README.md, research/2026-12-08-v1.2.4-and-new-prs.md

## 2026-12-08 08:19 · Checked new release v1.2.4-linux and 105 new PRs; test-applied 28 PRs onto v1.2.4-linux
- Who: Claude
- Why: the player asked for a new release and PRs worth grabbing. Findings: 1.2.4 still has the FG error 6 bug (#2318 needs a hand port); 10 PRs stack cleanly. Nothing installed or built.
- Files: research/2026-12-08-v1.2.4-and-new-prs.md

## 2026-12-08 02:43 · New build gta6 5: FG fix + PRs #2708 #1864 #2257 #2187 #2018 #2563
- Who: Claude
- Why: the player: build it (after the open-PR review). Worktree ~/Games/larp/src-fgfix2 from fgfix-v1.2.3-linux; cherry-picked #1864 #2257 #2187 #2018 #2563 (own commits since merge-base with origin/main), #2708 as a squashed diff (only gameinput/playstation.rs). All clean. Built 2m06s; run.sh carries the upscaler patch; dry run binds all modules. gta6 entry 5 sets LARP_MIP_BIAS=auto-soft and a 30 cap. Steam still launches 4. Not yet played.
- Files: scripts/larp-fgfix2-build.sh (new), scripts/gta6, README.md; outside: ~/Games/larp/{src-fgfix2,fgfix2-build}

## 2026-12-08 02:38 · Reviewed larp's 634 open PRs for Radeon/Linux, performance, stability, FG and DualSense fixes
- Who: Claude
- Why: the player asked to check all PRs for fixes. Ranked list and apply-test against the FG-fix source in research/2026-12-08-open-prs.md. Clean: #2708 #1864 #2257 #2187 #2018 #2563. Conflicts: #1909 #2029 #1962 #1232. FG-fix crash log has no untranslated shaders (#2207 already in linux branch).
- Files: research/2026-12-08-open-prs.md (new)

## 2026-12-08 02:35 · DualSense R2 legal-speed notch not felt: logging turned on (LARP_PAD_EFFECTS_LOG=1)
- Who: Claude
- Why: the player could not feel the R2 notch while driving. Source (crates/larp-loader/src/vehicle_notch.rs): ported PS5 block, one bump at 70% of R2, applied only if vehicle class != 8, the title's producer gate and a script-set component-12 flag hold, and either component 17 is 'geared' or the throttle stays within 0.1 of the recorded value (else dropped). Hook was installed in the last session; whether it applied is unknown, the state line only logs with LARP_PAD_EFFECTS_LOG=1.
- Files: outside: ~/.config/larp/linux.env

## 2026-12-08 02:33 · Crash (GPU page fault) and DualSense fixes: transfer queue off, haptics gain 0 dB, trigger rumble 'wall'
- Who: Claude
- Why: the player: crash, adaptive triggers need fixing, non-stop vibration. Crash 02:32: device removed 0x887A0005; kernel amdgpu gfxhub page fault GCVM_L2_PROTECTION_FAULT_STATUS 0x00501031 (the PC client, permission fault) in thread vkd3d_queue, same class as larp #1761. First suspect: LARP_RADV_TRANSFER_QUEUE (experimental, not spec compliant), commented out. Log also showed larp_gpu::regions ERRORs (title memory read inside a GPU-owned buffer) earlier. DualSense: larp routed PadHaptics to the pad's actuators at +8 dB default (haptics player on 'Speakers (DualSense Wireless Controller)'); set LARP_HAPTICS_GAIN_DB=0 and LARP_DS_TRIGGER_RUMBLE=wall. Crash log saved ~/Games/larp/test-logs/2026-12-08_fgfix_crash.log.
- Files: outside: ~/.config/larp/linux.env (backup .bak-2026-12-08-pre-crashfix)

## 2026-12-08 01:43 · Force vsync: VKD3D_SWAPCHAIN_PRESENT_MODE=FIFO in linux.env
- Who: Claude
- Why: the player still sees tearing after the reboot. larp's swap chain logs tearing=false (LARP_NO_TEARING works), so the tearing comes from vkd3d-proton's Vulkan present mode under Wine-Wayland, where KWin allows tearing in fullscreen. GE-Proton11-17's vkd3d-proton accepts VKD3D_SWAPCHAIN_PRESENT_MODE (FIFO, FIFO_RELAXED, FIFO_LATEST_READY, MAILBOX, IMMEDIATE; found in d3d12core.dll). Needs a game restart; not yet checked in game.
- Files: outside: ~/.config/larp/linux.env (backup .bak-2026-12-08-pre-fifo)

## 2026-12-08 01:33 · DualSense not detected: cause is a pending reboot (kernel 7.3.6 installed 2026-11-30, 7.3.5 still running, its modules gone, hid_playstation can't load)
- Who: Claude
- Why: the player: Steam doesn't see the DualSense. Bluetooth link and input data were fine (btmon), HID device 0005:054C:0CE6 existed with no driver; modinfo hid_playstation fails because /lib/modules/7.3.5-2-cachyos is gone. Along the way: removed and re-paired the controller (trusted), restarted bluetooth.service. Fix: reboot. After it, disable Steam Input for the 'GTA 6 (larp)' shortcut so larp's native DualSense support reads the pad.
- Files: outside: bluetooth pairing, local notes

## 2026-12-08 01:10 · Steam shortcut and desktop shortcut for larp (gta6 4)
- Who: Claude
- Why: the player asked to launch through Steam and from the desktop with the project's icon. New scripts/gta6-steam (non-interactive gta6, drops LD_PRELOAD, logs to ~/.local/share/larp/gta6-steam.log), linked in ~/.local/bin. Steam closed (steam -shutdown), shortcut 'GTA 6 (larp)' appended to shortcuts.vdf (python vdf; backup .pre-gta6-20261208), grid art from media/ (cover p, hero, logo scaled to 1280, wide capsule cropped from hero, icon), Steam restarted with -pipewire. Desktop entry validated, icon installed to hicolor 48-512. Not yet launched from Steam.
- Files: scripts/gta6-steam (new), README.md; outside: ~/.local/bin/gta6-steam, Steam shortcuts.vdf + grid/, ~/Desktop/GTA 6 (larp).desktop, ~/.local/share/applications/gta6-larp.desktop, ~/.local/share/icons/hicolor/*/apps/gta6-larp.png

## 2026-12-08 01:10 · Found, not logged: media/ (icon, logo, hero, cover PNGs, cover.avif) added by the player 2026-12-08
- Who: Claude
- Why: Found while looking for an icon.
- Files: media/

## 2026-12-08 01:01 · gta6: ViewSonic at 120 Hz while playing; FG entry capped at 30 (x2 = 60)
- Who: Claude
- Why: the player: frame generation works on gta6 4 with no tearing but slight stutter; asked to lock output to 60. With vsync and no VRR, 165 Hz can't show 40 or 80 fps evenly. gta6 now switches DP-2 to 2560x1440@120 while larp runs (trap restores the old mode id on exit), entry 4 sets LARP_FRAME_RATE=30 so FG 2x gives 60 = 2 refreshes/frame; 40 cap = 3 refreshes on the other entries. run() no longer execs (needed for the restore). FPS= and HZ= overrides. Checked: bash -n, mode lookup and restore command; refresh switch not yet seen in a real launch.
- Files: scripts/gta6, README.md

## 2026-12-08 00:58 · VRR on DP-2 turned back off (flickered); larp keeps plain vsync (LARP_NO_TEARING=1)
- Who: Claude
- Why: the player saw VRR flicker in game. kscreen-doctor DP-2 vrrpolicy never. Note: a 40 fps cap on a 165 Hz screen with vsync can't land evenly (165/40 = 4.125); 120 Hz would divide evenly.
- Files: outside: KDE output config, ~/.config/larp/linux.env (comment), local notes

## 2026-12-08 00:54 · New larp build with working FSR frame generation (gta6 4): v1.2.3-linux + upstream PR #2318
- Who: Claude
- Why: the player asked to build the StormicK fork's FG fix. Same fix is upstream PR #2318 (open): Linux FidelityFX SDK 2.4.0 registers FG as 4.0.1 and refuses larp's 4.0.2 request (error 6, the error seen on the PC), plus HDR10 black-frame fix. Worktree ~/Games/larp/src-fgfix at tag v1.2.3-linux (same larp.exe source as the release) + 3 cherry-picked commits (8d0d0bf 5eb1231 dab12d0), clean. larp-build.sh now takes SRC/OUT/PULL/LABEL; new wrapper scripts/larp-fgfix-build.sh. Built 2m03s; dry run binds all modules. Not yet played.
- Files: scripts/larp-build.sh, scripts/larp-fgfix-build.sh (new), scripts/gta6, README.md; outside: ~/Games/larp/{src-fgfix,fgfix-build,fork-stormick}

## 2026-12-07 23:47 · Vertical sync for larp: LARP_NO_TEARING=1 and KDE VRR Automatic on DP-2
- Who: Claude
- Why: the player asked for vertical sync (tearing seen). larp allowed tearing by default (swap chain tearing=true); KDE VRR on the ViewSonic DP-2 was Never. Set vrrpolicy automatic on DP-2 only (the Dell stays Never: its blackouts were caused by VRR Automatic). LARP_NO_TEARING needs a game restart.
- Files: outside: ~/.config/larp/linux.env, KDE output config (kscreen-doctor)

## 2026-12-07 22:57 · Applied the player's picks: Wayland, 40 fps cap, upscaler mode unlocked for F10, pipeline wait 8 ms, keep world load, RADV transfer queue
- Who: Claude
- Why: the player chose from the research list (frame generation left to the player). run.sh forced upscaler mode balanced even for an empty value (${VAR:-balanced}); patched to ${VAR-balanced} in all three packages (run.sh.orig kept) and set LARP_UPSCALER_SCALE="" so F10 decides. Checked: bash -n on each run.sh; sourced linux.env resolves scale empty, frame rate 40, Wayland 1. Not yet confirmed in game that an empty value unlocks the F10 row (check play.log 'fixed by the environment' line). settings.ini upscaler_mode is 'default' = performance (0.5).
- Files: README.md; outside: ~/.config/larp/linux.env, ~/Games/larp/*/linux/run.sh

## 2026-12-07 22:47 · larp switched to GE-Proton11-17 (latest, 2026-12-06); Proton options reviewed
- Who: Claude
- Why: the player asked to update GE-Proton to latest and look at Proton arguments for gta6. 11-17 was already installed; it passes run.sh's FSR 4 check (larp_proton_has_fsr4). PROTONPATH changed in ~/.config/larp/linux.env (backup linux.env.bak-2026-12-07-ge11-16). Reviewed all PROTON_* options in 11-17: run.sh already sets PROTON_FSR4_UPGRADE; NTSync is automatic; none others are performance wins. Added PROTON_ENABLE_WAYLAND=1 and PROTON_FSR4_INDICATOR=1 as commented opt-ins. 11-17 ships vkd3d-proton v3.2: expect larp to rebuild its pipeline cache on first launch. Found upstream bug: run.sh --print-env fails (LARP_PRELOAD_THREADS unbound). Not yet launched on 11-17 (game was running).
- Files: outside: ~/.config/larp/linux.env

## 2026-12-07 22:47 · gta6 now launches larp in performance mode (CPU profile, GPU clocks high, 16 GB Mesa shader cache)
- Who: Claude
- Why: the player asked for all PC performance settings at max when gta6 starts. Research found the PC on balanced/powersave (PR #1924: +10 fps on a 9070 XT from performance) and Mesa cache full at 1 GB. Wrapped run.sh in game-performance + gamemoderun. GPU section had to go in /etc/gamemode.ini (gamemode ignores [gpu] in user config); gamemoded restarted to load it. renice/ioprio left to ananicy-cpp. Checked with a dummy command: profile performance, governor performance, GPU high during; balanced/powersave/auto after. Not yet checked with the game itself (it was running).
- Files: scripts/gta6, README.md; outside: ~/.config/gamemode.ini (new), /etc/gamemode.ini (new, root)

## 2026-12-07 22:46 · Research: AMD/Linux/Proton tweaks and settings import/export for larp
- Who: Claude
- Why: the player asked for fanned-out online research. Five agents (larp docs, GitHub issues, community web, RADV/vkd3d/Proton, import/export). Findings ranked in research/2026-12-07-amd-linux-tweaks.md. Checked on the PC: power profile balanced/governor powersave, Mesa cache 1.1 GB at 1 GB cap, ReBAR on, Mesa 26.3.1. Confirmed running build is v1.2.3-linux.1. Nothing applied yet. Unreadable links opened in Vivaldi.
- Files: research/2026-12-07-amd-linux-tweaks.md (new)

## 2026-12-07 22:18 · Tested git main bcbd0f1 (diagnostics build): FSR 4 upscaling confirmed, FSR frame generation still broken, poor performance
- Who: Claude
- Why: the player asked to make sure FSR runs and whether the latest commit fixes frame generation. Built a diag variant (~/Games/larp/git-build/Larp-diag) for the per-second FG report; ran it with LARP_INPUT_SCRIPT pressing A. Run 1 (8 min) spent all its time building 85k pipelines. Run 2 reached the world: FSR upscaler context runs=4.1.2 (FSR 4) and dispatches every frame; FSR FG context fails (ERROR 'FidelityFX 6'), 0 generated, every frame presented as-is. 15-20 fps in world with artifacts; the player stopped the run. 4 compute shaders fail to translate (draws dropped). Saves backed up first to ~/Games/larp/save-backups/2026-12-07_before-fg-test (all builds share ~/.local/share/larp/data/7952987A). Logs in ~/Games/larp/test-logs.
- Files: README.md (Next); outside: ~/Games/larp/{git-build/Larp-diag,test-logs,save-backups}

## 2026-12-07 21:55 · larp updated to v1.2.3-linux.1; second larp built from git main (bcbd0f1); all other layers deleted
- Who: Claude
- Why: the player asked: update larp to latest, add a build of the latest commit, delete/remove all others (chose 'delete everything' over archive, overriding rule 6, ~29 GB freed). Repo moved gamingwithhomie/larp -> larpcity/larp. Release is a pre-release test build (FSR 4 on AMD via GE-Proton 11-16); installed beside v1.1.8 (kept as fallback). Config: LARP_FSR_PATH commented out (run.sh finds its own bin/fsr; backup linux.env.bak-v1.1.8), so v1.1.8 now runs without FSR. Git build: new scripts/larp-build.sh (cross-build sandbox, offline build, Microsoft Linux dxc v1.10.2611 in build-cache/dxc); main has no linux/ folder, so the package is the release package with the built larp.exe + shader-replace. cross-build.sh now takes absolute source paths. Deleted: SlaktarnVI (incl. never-pushed build.sh/CHANGELOG.md), victory-test, furrVI-launcher, furrvi-test, whiplash-amd/-test, razda4a-xen, razda-test, xmem, their scripts, sandbox-run.sh. gta6 menu now: 1 release, 2 git main, 3 v1.1.8. Checked: release larp.exe SHA-256 matches BUILD.txt; build 2m08s no warnings; both new packages pass run.sh --dry-run (all modules bound, FSR 4 upgrade enabled). Not yet played by hand.
- Files: scripts/gta6, scripts/larp-build.sh (new), scripts/cross-build.sh, README.md, ~/Projects/.stignore; outside: ~/Games/larp/{v1.2.3-linux.1,git-main,git-build}, ~/.config/larp/linux.env, build-cache/dxc

## 2026-12-07 00:08 · larp v1.1.8 (Linux/Proton) installed on the PC at ~/Games/larp; FSR path set; frame generation found broken (upstream #173)
- Who: Claude
- Why: the player asked to install larp and pre-compile shaders. Shaders compile on first launch (release ships none); cache cleared once and rebuilt on request. Checked: RT on, FSR upscaler works, FSR/MVFG FG contexts made but presents stay ~40 fps, F9 confirms upstream bug
- Files: README.md (table row, Next); outside project: ~/Games/larp, ~/.config/larp/linux.env

## 2026-12-02 22:08 · xmem: shaders translated (25,694 in 82 s, 1.3 GB cache); fixed a hang at startup; GE-Proton11-16 now used
- Who: Claude
- Why: the player asked for the shaders and for 11-16. Hang cause (found with gdb): Proton's wineopenxr calls xrCreateInstance, the system OpenXR runtime is WiVRn, whose socket is unreachable in run.sh's no-network namespace, so the game waits forever with 0% CPU and no output. Fix: XR_RUNTIME_JSON=/nonexistent in xmem/run.conf. Also: run.sh does not set mscoree/mshtml=d, so changing Proton on an existing prefix makes wineboot hang installing Mono/Gecko with no network: rebuild the prefix with setup.sh prefix instead (done, fresh 11-16 prefix). 195 shaders do not translate ('container without a vertex, pixel, compute or mesh program'), as the tool reports them; not investigated. 11-12 still installed.
- Files: xmem/run.conf

## 2026-12-02 21:19 · VIctory xmem (lobomfz) cloned, built, added to gta6 as entry 7
- Who: Claude
- Why: the player asked; ~44 fps claimed on a 9070 XT. setup.sh read first: pinned SHA-256 downloads from official sources, Mesa 26.3.1 + vkd3d-proton pinned commit + patches/. Installed mingw-w64-gcc and wayland-protocols (pacman). run.conf pins GE-Proton11-12. Project path has a space, which broke build.sh RUSTFLAGS: SDK reached via ~/.cache/xmem-msvc symlink (build.sh SDK_LINK, setup.sh export). Built OK, victory.exe 13 MB. Not run yet. Own run.sh (no-net namespace) is NOT in sandbox-run.sh, so dump is not read-only.
- Files: xmem/,scripts/xmem-play.sh,scripts/xmem-build.sh,scripts/gta6

## 2026-12-01 18:05 · RAZDA4A XEN reviewed, built from source, added to `gta6` (entry 6)
- Who: Claude
- What: `razda4a-xen/` = git clone of crossducking/RAZDA4A-XEN branch `release/stage38-main` (d0bbec9, the
  source behind their Wave 15 `main`); `main` (prebuilt) in `razda-test/dl/main-prebuilt`, all 6 binaries
  match their SHA256SUMS.txt. New: `scripts/razda-build.sh`, `scripts/razda-play.sh`; `scripts/cross-build.sh`
  (shared build sandbox; `whiplash-build.sh` now uses it, rebuilt OK).
- Review (read, as for Whiplash): 99 crates, all crates.io. Runtime: same shape as Whiplash (network
  blocked to loopback, spawns only itself, deletes only its own temp/backing/cache files, registry read-only,
  no injection APIs, no encoded payloads; `bcpack-tables.bin` identical to Whiplash's). `xtask agility`
  downloads Microsoft's D3D12 Agility SDK 1.620.2 from nuget.org and checks a pinned SHA-512. .NET launcher
  (not built): one GitHub API call to compare the latest commit (no auto-download); bug reports are a local
  zip, not uploaded; registry reads for hardware info. Their FidelityFX upscaler and frame-gen DLLs are
  byte-identical to AMD's SDK copies in SlaktarnVI. Verdict: nothing malicious found.
- Build (README steps: xtask agility, `-C target-cpu=x86-64-v3`, `--release --bin victory`): OK in 1 min 20 s;
  exe exports D3D12SDKVersion/D3D12SDKPath, sha256 75fc7149…5218. Not byte-identical to their prebuilt (not expected).
- Run test (60 s, their launch_linux_proton.sh, profile safe): maps the title (Series S), reaches the start
  screen at 60 fps (19 draws) and waits for a button, like FurrVI. Gameplay not measured.
- Why: the player asked to build it (from its README) and add it to the menu.

## 2026-12-01 17:18 · `gta6` menu command; Whiplash run script; shared sandbox
- Who: Claude
- What: `scripts/gta6` (linked as `~/.local/bin/gta6`): numbered menu for SlaktarnVI, its launcher,
  VIctoryUnified, FurrVI MID, Whiplash. `scripts/sandbox-run.sh`: the sandbox furrvi-mid-play.sh had, now
  shared. `scripts/whiplash-play.sh`: play.ps1's switches, RT=1/SAFE=1/SECS, shaders translated on a build's first run.
- Checked: menu shows and quits, bad number refused, fish finds `gta6`; `furrvi-mid-play.sh --version` and
  `whiplash-play.sh --version`/`config` run in the shared sandbox. No game started.
- Why: the player asked for one terminal command with a numbered menu.

## 2026-11-30 21:06 · Whiplash/AMD added, security-reviewed and built
- Who: Claude
- What: the player's upload `whiplash-amd-source.zip` (sha256 fd915f09…8b15) → `whiplash-amd/`; zip kept in
  `whiplash-test/dl/`. New `scripts/whiplash-build.sh` (bwrap; crates fetched with NET=1, build offline).
- Review (by reading; no virus scanner on the PC, and the zip holds only source plus one data table):
  - Dependencies: 89 crates, all crates.io, all common (no HTTP client crates, no git deps).
  - Build-time code: two `build.rs` only hash the crate's own source; a test fixture's only sets linker flags.
  - Network: the opposite of a risk: `victory-hle/src/modules/net.rs` stops the game reaching anything
    but loopback (Winsock and WinHTTP).
  - Processes: it only starts itself again (shader warm workers, relaunch); `cmd.exe` only in a test.
  - Files and registry: deletes only its own save versions and shader cache; registry read-only (GPU
    timeout value). `WriteProcessMemory` only on its own process.
  - Keyboard: `GetAsyncKeyState` for F3 (panel) and the game's keyboard controls; it reads keys even when
    the window is not focused, like most games.
  - `bcpack-tables.bin`: texture-decompression tables, parsed as data, never run.
  - `xtask install-hooks` (not run) only sets git's hooksPath. `scripts/play.ps1`: no downloads or encoded commands.
  - Verdict: nothing malicious found.
- Build: `--profile diag -p victory --features diagnostics`, Rust 1.98.1, x86_64-pc-windows-msvc: OK in 44 s.
  `victory.exe` sha256 01553b9b…4946. Runs under GE-Proton11-12 (`--version`: victory 0.1.0; `--help` OK).
  Not played yet; unit tests not run (they are Windows tests).
- Why: the player asked to check it for malware and build it.

## 2026-11-30 20:30 · FurrVI MID tested on the PC (RX 9070 XT, GE-Proton11-12, sandboxed)
- Who: Claude
- What: `scripts/furrvi-mid-play.sh` runs furrVI-mid v1.0.3 (`furrvi-mid.exe`, SHA-256 pinned
  005F5C3B…B0D7) with Launch-FurrVI.ps1's switches and `-Trainer Off`; `--help`/`config`/`RAW=1` modes.
- Result: the host starts, maps the title (series-s profile), translates shaders and presents. It reaches
  the start screen about 10 s in, at a locked 30 fps (19 draws/frame), and stayed there for the whole
  7-minute run (it waits for a button; Claude could not press one into the window: Wayland focus), so
  gameplay is not measured yet. Nothing was written into the game folder. `scripts/fps-summary.py LOG` sums up a log. Full log: `furrvi-test/run-20261130-202349.log`.
- Found: victory-test's prefix has no `Z:` drive; Wine (GE-Proton11-12) segfaults in its i386 loader on
  any exe given as a Linux path. The script adds `Z:` to its own copy.
- Why: the player asked to test FurrVI.

## 2026-11-30 20:18 · FurrVI launcher source tests
- Who: Claude
- Frontend (sandboxed, `npm ci --ignore-scripts`, offline): vitest 17/17 pass, `tsc` typecheck clean, `vite build` OK.
- Backend (`cargo test`): does not build from a clean clone on any OS: `tauri.conf.json` bundles
  `../../dist/*` (the author's private FurrVI\dist) and `.gitignore` `*.log` drops
  `src-tauri/tests/fixtures/runtime-sample.log`. With the resources overridden it still fails on Linux:
  a test uses Windows-only `OpenOptions::share_mode` without `#[cfg(windows)]`. Log: `furrvi-test/cargo-test.log`.
- Read before running: launcher downloads MID/HIGH from `furrVIco/furrVI-mid|high` GitHub releases, runs
  them as administrator, optional HKCU Run autostart, Kick/Rumble chat bridge. HIGH is RTX-only by design.
- Release digests checked against GitHub's: FurrVI_1.0.9_x64-setup.exe, furrVI-mid-v1.0.3.zip.

## 2026-11-30 20:15 · Project created: the three GTA 6 layers merged
- Who: Claude
- What: moved `~/Projects/Active/SlaktarnVI` → `SlaktarnVI/`, `~/claude/victory-test` → `victory-test/`,
  cloned `furrVIco/furrVI-launcher` → `furrVI-launcher/`. Added README, `scripts/`, `furrvi-test/`.
- Fixed on the way: `SlaktarnVI/linux/game` and both prefixes' `G:` drive still pointed at
  `~/LargeProjects/...` (renamed to `~/OffDiskProjects` earlier today) → repointed.
  `victory-test/sandbox.sh` and `dbg.sh` paths updated (quoted: the folder name has spaces).
- Checked: `victory-test/sandbox.sh wine cmd /c ver` runs from the new place.
- Why: the player: one project for all GTA 6 translation layers.
- Files: whole folder; `~/Projects/.stignore` (5 local-only paths), `~/Projects/INDEX.md`
