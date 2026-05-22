$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendDir = Join-Path $projectRoot 'backend'

Write-Host '启动单机后端服务...' -ForegroundColor Cyan
Write-Host '单机后端地址: http://localhost:8080/monopoly_backend_war_exploded/api' -ForegroundColor Yellow

Set-Location $backendDir

mvn "-Dmaven.repo.local=.m2" exec:java `
  "-Dexec.mainClass=com.monopoly.DevServer" `
  "-Dserver.port=8080" `
  "-Dserver.address=127.0.0.1" `
  "-Dserver.contextPath=/monopoly_backend_war_exploded" `
  "-Dmonopoly.db.init=true" `
  "-Djdbc.driver=org.h2.Driver" `
  "-Djdbc.url=jdbc:h2:file:./data/monopoly-single;MODE=MySQL;DATABASE_TO_LOWER=TRUE;CASE_INSENSITIVE_IDENTIFIERS=TRUE;DB_CLOSE_DELAY=-1;AUTO_SERVER=TRUE" `
  "-Djdbc.username=sa" `
  "-Djdbc.password="
