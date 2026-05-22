$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$frontendDir = Join-Path $projectRoot 'frontend'

Write-Host '启动局域网前端服务...' -ForegroundColor Cyan
Write-Host '访问地址示例: http://你的局域网IP:5173' -ForegroundColor Yellow

Set-Location $frontendDir

npm run dev -- --host 0.0.0.0 --port 5173
