param(
    [switch]$Clean,
    [switch]$RebuildPlugin
)

$ErrorActionPreference = "Stop"
$Repo = Split-Path -Parent $PSScriptRoot
$Receiver = Join-Path $Repo "windows\receiver"
$ObsPlugin = Join-Path $Repo "obs-plugin"
$ReleaseDir = Join-Path $Repo "release"
$Stage = Join-Path $ReleaseDir "CamDroid-Windows-v0.6.0"
$ZipOut = Join-Path $ReleaseDir "CamDroid-Windows-v0.6.0-portable.zip"

New-Item -ItemType Directory -Force -Path $ReleaseDir | Out-Null
if ($Clean) {
    Remove-Item -Recurse -Force -ErrorAction SilentlyContinue (Join-Path $Receiver "build")
    Remove-Item -Recurse -Force -ErrorAction SilentlyContinue (Join-Path $Receiver "dist")
    Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $Stage
    Remove-Item -Force -ErrorAction SilentlyContinue $ZipOut
}

$PythonExe = Join-Path $Receiver ".venv\Scripts\python.exe"
if (-not (Test-Path $PythonExe)) {
    Write-Host "Ambiente Python do receiver nao encontrado. Preparando..."
    & (Join-Path $Receiver "setup_windows.ps1")
}

Write-Host "Compilando CamDroid Host..."
& (Join-Path $Receiver "build_exe.ps1")
if ($LASTEXITCODE -ne 0) { throw "Build do host falhou" }

$PluginDll = Join-Path $ObsPlugin "dist\camdroid-audio.dll"
if ($RebuildPlugin -or -not (Test-Path $PluginDll)) {
    Write-Host "Compilando plugin CamDroid Audio para OBS..."
    if ($Clean) {
        & (Join-Path $ObsPlugin "build_windows.ps1") -Clean
    } else {
        & (Join-Path $ObsPlugin "build_windows.ps1")
    }
    if ($LASTEXITCODE -ne 0) { throw "Build do plugin OBS falhou" }
}

$HostDist = Join-Path $Receiver "dist\CamDroid"
$HostExe = Join-Path $HostDist "CamDroid.exe"
if (-not (Test-Path $HostExe)) { throw "CamDroid.exe nao encontrado em $HostDist" }
if (-not (Test-Path $PluginDll)) { throw "camdroid-audio.dll nao encontrado em $PluginDll" }

Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $Stage
New-Item -ItemType Directory -Force -Path (Join-Path $Stage "app") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $Stage "obs-plugin\bin\64bit") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $Stage "obs-plugin\data\locale") | Out-Null

Copy-Item -Recurse -Force (Join-Path $HostDist "*") (Join-Path $Stage "app")
Copy-Item -Force $PluginDll (Join-Path $Stage "obs-plugin\bin\64bit\camdroid-audio.dll")
$Locale = Join-Path $ObsPlugin "data\locale\en-US.ini"
if (Test-Path $Locale) {
    Copy-Item -Force $Locale (Join-Path $Stage "obs-plugin\data\locale\en-US.ini")
}
Copy-Item -Force (Join-Path $PSScriptRoot "Install-CamDroid.ps1") $Stage
Copy-Item -Force (Join-Path $PSScriptRoot "Uninstall-CamDroid.ps1") $Stage
Copy-Item -Force (Join-Path $PSScriptRoot "WINDOWS_PACKAGE_README.txt") $Stage

Remove-Item -Force -ErrorAction SilentlyContinue $ZipOut
Compress-Archive -Path (Join-Path $Stage "*") -DestinationPath $ZipOut -CompressionLevel Optimal

Write-Host ""
Write-Host "OK: $ZipOut" -ForegroundColor Green
Write-Host "O pacote inclui CamDroid.exe + runtime Python/PyAV empacotado + plugin CamDroid Audio para OBS."
Write-Host "No PC final, extraia e execute Install-CamDroid.ps1."
