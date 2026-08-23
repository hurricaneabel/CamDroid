$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
$pythonExe = Join-Path $PSScriptRoot ".venv\Scripts\python.exe"
if (-not (Test-Path $pythonExe)) {
    throw "Execute setup_windows.ps1 antes."
}

& $pythonExe -m pip install --upgrade pyinstaller
& $pythonExe -m PyInstaller `
    --noconfirm `
    --clean `
    --windowed `
    --onedir `
    --name CamDroid `
    --collect-all av `
    --collect-all pyglet `
    receiver.py

Write-Host ""
Write-Host "Build pronto em: dist\CamDroid\CamDroid.exe" -ForegroundColor Green
