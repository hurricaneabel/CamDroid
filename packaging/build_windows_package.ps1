param(
    [switch]$Clean,
    [switch]$RebuildPlugin
)

$ErrorActionPreference = "Stop"

Write-Warning "build_windows_package.ps1 is a legacy entry point. CamDroid v0.6.2 uses the Inno Setup installer."

$installer = Join-Path $PSScriptRoot "build_installer.ps1"
if (-not (Test-Path $installer)) {
    throw "build_installer.ps1 nao encontrado: $installer"
}

$params = @{}
if ($Clean) {
    $params["RebuildHost"] = $true
}
if ($RebuildPlugin) {
    $params["RebuildPlugin"] = $true
}

& $installer @params
if ($LASTEXITCODE -ne 0) {
    throw "Build do instalador falhou."
}
