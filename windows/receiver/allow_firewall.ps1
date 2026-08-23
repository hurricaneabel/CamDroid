$ErrorActionPreference = "Stop"
$rule = "WiFi Cam Receiver UDP 5001"
$existing = Get-NetFirewallRule -DisplayName $rule -ErrorAction SilentlyContinue
if ($existing) {
    Write-Host "Regra já existe: $rule" -ForegroundColor Green
    exit 0
}
New-NetFirewallRule -DisplayName $rule -Direction Inbound -Protocol UDP -LocalPort 5001 -Action Allow -Profile Any | Out-Null
Write-Host "Regra criada: UDP 5001 liberada." -ForegroundColor Green
