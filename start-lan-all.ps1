$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendScript = Join-Path $projectRoot 'start-lan-backend.ps1'
$frontendScript = Join-Path $projectRoot 'start-lan-frontend.ps1'

Write-Host "Starting LAN backend + frontend..." -ForegroundColor Cyan

Start-Process powershell -ArgumentList "-ExecutionPolicy Bypass -NoExit -File `"$backendScript`""
Start-Sleep -Seconds 2
Start-Process powershell -ArgumentList "-ExecutionPolicy Bypass -NoExit -File `"$frontendScript`""

Write-Host "Opened backend and frontend terminals." -ForegroundColor Green
Write-Host "Frontend URL example: http://<LAN-IP>:5173" -ForegroundColor Yellow
Write-Host "Backend API example: http://<LAN-IP>:8080/monopoly_backend_war_exploded/api" -ForegroundColor Yellow
