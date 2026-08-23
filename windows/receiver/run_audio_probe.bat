@echo off
setlocal
cd /d "%~dp0"
if exist ".venv\Scripts\python.exe" (
  ".venv\Scripts\python.exe" audio_bridge_probe.py
) else (
  python audio_bridge_probe.py
)
endlocal
