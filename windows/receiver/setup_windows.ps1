$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

function Find-Python {
    $py = Get-Command py -ErrorAction SilentlyContinue
    if ($py) {
        & py -3.12 --version *> $null
        if ($LASTEXITCODE -eq 0) { return @("py", "-3.12") }
        & py -3.13 --version *> $null
        if ($LASTEXITCODE -eq 0) { return @("py", "-3.13") }
        & py --version *> $null
        if ($LASTEXITCODE -eq 0) { return @("py") }
    }
    $python = Get-Command python -ErrorAction SilentlyContinue
    if ($python) { return @("python") }
    throw "Python não encontrado. Instale Python 3.12 ou 3.13 e execute novamente."
}

$launcher = Find-Python
Write-Host "Criando ambiente virtual..."
if ($launcher.Count -eq 2) {
    & $launcher[0] $launcher[1] -m venv .venv
} else {
    & $launcher[0] -m venv .venv
}

$pythonExe = Join-Path $PSScriptRoot ".venv\Scripts\python.exe"
& $pythonExe -m pip install --upgrade pip
& $pythonExe -m pip install -r requirements.txt

Write-Host ""
Write-Host "OK. Agora execute run_receiver.bat" -ForegroundColor Green
