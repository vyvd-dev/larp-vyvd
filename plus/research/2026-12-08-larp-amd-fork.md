# iceboerg00/larp-amd (looked at 2026-12-08)
https://github.com/iceboerg00/larp-amd. A "CNF Build" fork (GitHub parent larpcity/larp, built on gamingwithhomie/larp
1c2a608), 2280 stars, 608 open issues, newest release amd-4.6 (2026-12-07 19:55 UTC, larp-amd-4.6.zip).
larpcity's own BUILD.txt says CNF builds and other forks are separate projects, not official.

- **Windows only.** Its README and release notes say nothing about Linux, Wine or Proton. Its fixes aim at AMD's Windows
  driver (amdxc64.dll shader-compiler crashes, RX 6000 device removals). We run RADV under Proton, which never loads that driver.
- **Far from our base.** Merge base with v1.2.4-linux is f209756 (2026-12-06, "Merge pull request #115"); 208 commits
  since. Most bring in larpcity PRs by number, which we already have through v1.2.4 or plus6.
- Its README warns that bot accounts post malware "fixes" (iex/irm/powershell) in its issue comments.

Worth taking if gta6 6 shows the same problem (fetched into src-plus6 as refs/remotes/larp-amd/main):
- Slow for the rest of the session after a respawn or an F10 upscaler change (old render targets kept, 0.4-0.9 GB).
  Its 4.6 notes give the fix; the commit is not yet found.
- HUD still under frame generation (53134c9, for XeSS FG; the FSR side not found yet).
- b4cab91 frame generation: only the pacer presents, 3 swap-chain buffers (v1.2.4 has LARP_SWAP_BUFFERS).
- 88c323f: host slots of released textures made null (crash class).
