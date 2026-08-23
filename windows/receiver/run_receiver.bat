@echo off
setlocal
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
  echo Ambiente nao encontrado.
  echo Execute primeiro: powershell -ExecutionPolicy Bypass -File setup_windows.ps1
  pause
  exit /b 1
)
".venv\Scripts\python.exe" receiver.py
