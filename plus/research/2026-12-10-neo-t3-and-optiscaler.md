# larpcity-neo neo-t3 and the OptiScaler tip (looked at 2026-12-10)

## larpcity/larpcity-neo neo-t3 (2026-12-09)
Experimental C++ rewrite; GPU layer is larp 06c7b857 (v1.2.6-rc.2). Windows NVIDIA/AMD only, no Linux package.
No native DualSense (no adaptive triggers/light bar), not performance-gated, one AMD tester report.
Its fixes: #3251 SSR 4x4 squares is already in plus12 (3c6ba53e); #2673 async pipelines already in plus12;
the rest are NVIDIA-only or opt-in memory/CPU switches. Nothing to take.

## OptiScaler tip (X post by @guilherme_ta510)
Forces DLSS through NVIDIA's Streamline DLLs with OptiScaler, plus XeFG; says larp's own FG paces badly.
DLSS part is NVIDIA-only. OptiScaler's own frame generation (XeFG, or FSR FG through OptiScaler) and its frame
pacing could apply to the RX 9070 XT under Proton; untried here.

## Fluxer servers (checked with Fluxer's invite API, 2026-12-10)
- CNF's server, where the original larp was posted: **GTA VI Modding**, https://fluxer.gg/MuJHg9H3 (also fluxer.gg/4DO7J7CJ), 163,009 members.
- LarpCity's own server: **Larpcity**, https://fluxer.gg/AIsq2bg7, 34,543 members (the link in larpcity/larp's README).
- fluxer.gg/dAXPui0kWE (on some fan sites): expired.
