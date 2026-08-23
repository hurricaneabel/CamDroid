@echo off
setlocal
cd /d "%~dp0"
if exist ".venv\Scripts\python.exe" (
  ".venv\Scripts\python.exe" video_bridge_probe.py
) else (
  python video_bridge_probe.py
)
endlocal
