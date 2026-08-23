#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

PYTHON="${PYTHON:-python3}"
if ! command -v "$PYTHON" >/dev/null 2>&1; then
  echo "Python 3 não encontrado. Instale Python 3.11+ e tente novamente."
  exit 1
fi

if ! "$PYTHON" - <<'PY' >/dev/null 2>&1
import tkinter
PY
then
  echo "Tkinter não está instalado."
  echo "Ubuntu/Debian: sudo apt install python3-tk python3-venv libportaudio2 libgl1"
  echo "Fedora: sudo dnf install python3-tkinter portaudio mesa-libGL"
  exit 1
fi

if [ ! -d .venv ]; then
  "$PYTHON" -m venv .venv
fi

PYEXE=".venv/bin/python"
"$PYEXE" -m pip install --upgrade pip
"$PYEXE" -m pip install -r requirements.txt

echo
echo "OK. Agora execute: ./run_receiver.sh"
echo "Se o áudio não abrir, instale PortAudio pelo gerenciador de pacotes da sua distribuição."
