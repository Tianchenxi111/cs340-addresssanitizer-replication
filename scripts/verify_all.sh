#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 run.py --cc clang-18 --runs 3 --sizes 8388608 16777216
python3 run_memory.py
