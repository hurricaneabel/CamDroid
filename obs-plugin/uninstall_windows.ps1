$ErrorActionPreference = "Stop"
$obs = Get-Process obs64 -ErrorAction SilentlyContinue
if ($obs) {
    Write-Host "Feche o OBS Studio antes de remover o plugin." -ForegroundColor Yellow
    exit 1
}
$PluginRoots = @(
    "C:\ProgramData\obs-studio\plugins\camdroid-audio",
    "C:\ProgramData\obs-studio\plugins\wifi-cam-obs-audio"
)
$removed = $false
foreach ($PluginRoot in $PluginRoots) {
    if (Test-Path $PluginRoot) {
        Remove-Item -Recurse -Force $PluginRoot
        $removed = $true
    }
}
if ($removed) {
    Write-Host "CamDroid Audio removido." -ForegroundColor Green
} else {
    Write-Host "Plugin CamDroid Audio nao estava instalado." -ForegroundColor Yellow
}
