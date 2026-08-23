param(
    [switch]$Clean
)

$ErrorActionPreference = "Stop"
& (Join-Path $PSScriptRoot "build_android_package.ps1") -Clean:$Clean
& (Join-Path $PSScriptRoot "build_windows_package.ps1") -Clean:$Clean

Write-Host ""
Write-Host "Pacotes CamDroid gerados na pasta release." -ForegroundColor Green
