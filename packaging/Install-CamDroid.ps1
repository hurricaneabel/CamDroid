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

$Source = $PSScriptRoot
$ProgramRoot = Join-Path $env:ProgramFiles "CamDroid"
$PluginRoot = "C:\ProgramData\obs-studio\plugins\camdroid-audio"
$LegacyPluginRoot = "C:\ProgramData\obs-studio\plugins\wifi-cam-obs-audio"
$StartMenu = Join-Path $env:ProgramData "Microsoft\Windows\Start Menu\Programs\CamDroid.lnk"

if (Get-Process obs64 -ErrorAction SilentlyContinue) {
    Write-Host "Feche o OBS Studio antes de instalar o CamDroid." -ForegroundColor Yellow
    Read-Host "Pressione ENTER para sair"
    exit 1
}

Write-Host "Instalando CamDroid em $ProgramRoot ..."
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $ProgramRoot
New-Item -ItemType Directory -Force -Path $ProgramRoot | Out-Null
Copy-Item -Recurse -Force (Join-Path $Source "app\*") $ProgramRoot

Write-Host "Instalando plugin CamDroid Audio no OBS ..."
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $LegacyPluginRoot
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $PluginRoot
New-Item -ItemType Directory -Force -Path (Join-Path $PluginRoot "bin\64bit") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $PluginRoot "data\locale") | Out-Null
Copy-Item -Force (Join-Path $Source "obs-plugin\bin\64bit\camdroid-audio.dll") (Join-Path $PluginRoot "bin\64bit\camdroid-audio.dll")
if (Test-Path (Join-Path $Source "obs-plugin\data\locale\en-US.ini")) {
    Copy-Item -Force (Join-Path $Source "obs-plugin\data\locale\en-US.ini") (Join-Path $PluginRoot "data\locale\en-US.ini")
}

$Exe = Join-Path $ProgramRoot "CamDroid.exe"
$Shell = New-Object -ComObject WScript.Shell
$Shortcut = $Shell.CreateShortcut($StartMenu)
$Shortcut.TargetPath = $Exe
$Shortcut.WorkingDirectory = $ProgramRoot
$Shortcut.Description = "CamDroid"
$Shortcut.Save()

Write-Host ""
Write-Host "CamDroid instalado com sucesso." -ForegroundColor Green
Write-Host "Host: $Exe"
Write-Host "OBS: Fontes -> + -> CamDroid Audio"
Write-Host ""
Read-Host "Pressione ENTER para fechar"
