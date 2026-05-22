$ErrorActionPreference = 'Stop'

Write-Host 'Configuring firewall rules for LAN play...' -ForegroundColor Cyan

$frontendRule = Get-NetFirewallRule -DisplayName 'Monopoly LAN Frontend 5173' -ErrorAction SilentlyContinue
if (-not $frontendRule) {
  New-NetFirewallRule `
    -DisplayName 'Monopoly LAN Frontend 5173' `
    -Direction Inbound `
    -Action Allow `
    -Protocol TCP `
    -LocalPort 5173 | Out-Null
}

$frontendFallbackRule = Get-NetFirewallRule -DisplayName 'Monopoly LAN Frontend 5174' -ErrorAction SilentlyContinue
if (-not $frontendFallbackRule) {
  New-NetFirewallRule `
    -DisplayName 'Monopoly LAN Frontend 5174' `
    -Direction Inbound `
    -Action Allow `
    -Protocol TCP `
    -LocalPort 5174 | Out-Null
}

$backendRule = Get-NetFirewallRule -DisplayName 'Monopoly LAN Backend 8080' -ErrorAction SilentlyContinue
if (-not $backendRule) {
  New-NetFirewallRule `
    -DisplayName 'Monopoly LAN Backend 8080' `
    -Direction Inbound `
    -Action Allow `
    -Protocol TCP `
    -LocalPort 8080 | Out-Null
}

Write-Host 'Firewall rules are ready.' -ForegroundColor Green
Write-Host 'Frontend ports: 5173 / 5174'
Write-Host 'Backend port: 8080'
