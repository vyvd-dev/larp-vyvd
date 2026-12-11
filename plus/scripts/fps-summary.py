#!/usr/bin/env python3
"""Summarise victory_gpu::host fps lines of a VIctory-family run log: python3 -I scripts/fps-summary.py LOG"""
import re, sys
ansi = re.compile(r"\x1b\[[0-9;]*m")
pat = re.compile(r"^(\S+)Z\s+INFO (?:victory|larp)_gpu::host: ([0-9.]+) fps, ([0-9.]+) ms/frame.*?(\d+) draws/frame")
rows = []
for line in open(sys.argv[1], errors="replace"):
    m = pat.search(ansi.sub("", line))
    if m:
        rows.append((m[1][11:19], float(m[2]), int(m[4])))
print(f"{len(rows)} fps samples")
step = max(1, len(rows) // 25)
for t, fps, draws in rows[::step]:
    print(f"{t}  {fps:6.1f} fps  {draws:6d} draws")
busy = [f for _, f, d in rows if d > 500]
if busy:
    busy.sort()
    print(f"samples with >500 draws: {len(busy)}, median {busy[len(busy)//2]:.1f} fps, min {busy[0]:.1f}, max {busy[-1]:.1f}")
