#!/bin/bash
# Starts OpenJev Flash 9B (llama.cpp, Vulkan, 127.0.0.1:8192) if not running, then runs larp-db-filter.py.
# The server stays up afterwards; stop it with: pkill -f 'llama-server.*OpenJev'
set -e
D="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
M=~/OffDiskProjects/OpenJev-Models/OpenJev-Flash-9B-Q8_0.gguf
if ! curl -sf http://127.0.0.1:8192/health >/dev/null; then
  nohup ~/Applications/llama.cpp/build/bin/llama-server -m $M -ngl 999 -c 32768 -np 6 --host 127.0.0.1 --port 8192 \
    --alias openjev > ~/.cache/openjev-server.log 2>&1 &
  for i in $(seq 120); do curl -sf http://127.0.0.1:8192/health >/dev/null && break; sleep 1; done
fi
python3 "$D/larp-db-filter.py"
