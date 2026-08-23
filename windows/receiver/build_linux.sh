#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [ ! -x .venv/bin/python ]; then
  echo "Execute ./setup_linux.sh antes."
  exit 1
fi
PYEXE=.venv/bin/python
"$PYEXE" -m pip install --upgrade pyinstaller
"$PYEXE" -m PyInstaller \
  --noconfirm \
  --clean \
  --windowed \
  --onedir \
  --name CamDroid \
  --collect-all av \
  --collect-all pyglet \
  receiver.py

echo
echo "Build Linux pronto em: dist/CamDroid/CamDroid"
