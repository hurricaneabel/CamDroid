#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ -x .venv/bin/python ]]; then
  exec .venv/bin/python audio_bridge_probe.py
else
  exec python3 audio_bridge_probe.py
fi
