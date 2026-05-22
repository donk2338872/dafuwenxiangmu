$ErrorActionPreference = 'Continue'

Write-Host 'Check LAN environment...' -ForegroundColor Cyan

Write-Host ''
Write-Host '[1] LAN IPv4 Addresses' -ForegroundColor Yellow
$ips = Get-NetIPAddress -AddressFamily IPv4 | Where-Object {
  $_.IPAddress -notlike '127.*' -and
  $_.IPAddress -notlike '169.254.*' -and
  (
    $_.IPAddress -like '192.168.*' -or
    $_.IPAddress -like '10.*' -or
    $_.IPAddress -match '^172\.(1[6-9]|2\d|3[0-1])\.'
  )
} | Select-Object InterfaceAlias, IPAddress
$ips | Format-Table -AutoSize

Write-Host ''
Write-Host '[2] Listening Ports 5173 / 5174 / 8080' -ForegroundColor Yellow
$listeners = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Where-Object {
  $_.LocalPort -in 5173, 5174, 8080
} | Select-Object LocalAddress, LocalPort, OwningProcess
$listeners | Format-Table -AutoSize

Write-Host ''
Write-Host '[3] Port Usage Check' -ForegroundColor Yellow
foreach ($port in @(5173, 5174, 8080)) {
  $inUse = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue
  if ($null -eq $inUse) {
    Write-Host "Port $port is NOT listening" -ForegroundColor Red
  }
  if ($null -ne $inUse) {
    Write-Host "Port $port is listening" -ForegroundColor Green
  }
}

Write-Host ''
Write-Host '[4] Firewall Rules (Monopoly LAN)' -ForegroundColor Yellow
$rules = Get-NetFirewallRule -DisplayName 'Monopoly LAN Frontend 5173','Monopoly LAN Frontend 5174','Monopoly LAN Backend 8080' -ErrorAction SilentlyContinue
if ($null -eq $rules) {
  Write-Host 'No project firewall rules found.' -ForegroundColor Red
}
if ($null -ne $rules) {
  $rules | Select-Object DisplayName, Enabled, Direction, Action | Format-Table -AutoSize
}

Write-Host ''
Write-Host '[5] Suggestions' -ForegroundColor Yellow
Write-Host '- If ports are not listening, run .\start-lan-all.ps1'
Write-Host '- If firewall rules are missing, run .\enable-lan-firewall.ps1 as Administrator'
