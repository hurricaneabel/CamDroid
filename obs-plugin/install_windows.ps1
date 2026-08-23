$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Dll = Join-Path $Root "dist\camdroid-audio.dll"

if (-not (Test-Path $Dll)) {
    Write-Host "DLL nao encontrada: $Dll" -ForegroundColor Red
    Write-Host "Execute primeiro: .\build_windows.ps1"
    exit 1
}

$obs = Get-Process obs64 -ErrorAction SilentlyContinue
if ($obs) {
    Write-Host "Feche o OBS Studio antes de instalar o plugin." -ForegroundColor Yellow
    exit 1
}

$LegacyPluginRoot = "C:\ProgramData\obs-studio\plugins\wifi-cam-obs-audio"
$PluginRoot = "C:\ProgramData\obs-studio\plugins\camdroid-audio"
$BinDir = Join-Path $PluginRoot "bin\64bit"
$LocaleDir = Join-Path $PluginRoot "data\locale"

try {
    if (Test-Path $LegacyPluginRoot) { Remove-Item -Recurse -Force $LegacyPluginRoot }
    New-Item -ItemType Directory -Force -Path $BinDir | Out-Null
    New-Item -ItemType Directory -Force -Path $LocaleDir | Out-Null
    Copy-Item -Force $Dll (Join-Path $BinDir "camdroid-audio.dll")
    Copy-Item -Force (Join-Path $Root "data\locale\en-US.ini") (Join-Path $LocaleDir "en-US.ini")
} catch [System.UnauthorizedAccessException] {
    Write-Host "Sem permissao para escrever em C:\ProgramData. Abra o PowerShell como Administrador e rode novamente." -ForegroundColor Red
    exit 1
}

Write-Host "Plugin instalado em:" -ForegroundColor Green
Write-Host $PluginRoot
Write-Host ""
Write-Host "Abra o OBS -> Fontes -> + -> CamDroid"
Write-Host "IMPORTANTE: feche run_audio_probe.bat e run_video_probe.bat antes de usar a fonte CamDroid no OBS."
