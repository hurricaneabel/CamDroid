$ErrorActionPreference = "Stop"

function Is-Admin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($id)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not (Is-Admin)) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList @(
        "-NoProfile",
        "-ExecutionPolicy", "Bypass",
        "-File", ('"' + $MyInvocation.MyCommand.Path + '"')
    )
    exit
}

if (Get-Process obs64 -ErrorAction SilentlyContinue) {
    Write-Host "Feche o OBS Studio antes de remover o CamDroid." -ForegroundColor Yellow
    Read-Host "Pressione ENTER para sair"
    exit 1
}

Remove-Item -Recurse -Force -ErrorAction SilentlyContinue (Join-Path $env:ProgramFiles "CamDroid")
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue "C:\ProgramData\obs-studio\plugins\camdroid-audio"
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue "C:\ProgramData\obs-studio\plugins\wifi-cam-obs-audio"
Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path $env:ProgramData "Microsoft\Windows\Start Menu\Programs\CamDroid.lnk")

Write-Host "CamDroid removido." -ForegroundColor Green
Read-Host "Pressione ENTER para fechar"
