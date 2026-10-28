param(
    [string]$Model = 'D:/llm/models/journeyman/Qwen3-4B-Q4_K_M.gguf',
    [int]$Port = 18081
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$runtime = Join-Path $projectRoot '.tools/llama-b11669-vulkan-x64/llama-server.exe'
if (-not (Test-Path -LiteralPath $runtime)) { throw 'Run scripts/provision-dm.ps1 first.' }
if (-not (Test-Path -LiteralPath $Model)) { throw "Model not found: $Model" }
if ($Port -lt 1024 -or $Port -gt 65535) { throw 'Choose a port between 1024 and 65535.' }
if (Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue) { throw "Port $Port is already in use; existing service preserved." }
$logRoot = Join-Path $projectRoot 'artifacts/local-dm'
New-Item -ItemType Directory -Path $logRoot -Force | Out-Null
$arguments = @('-m',"`"$Model`"",'--host','127.0.0.1','--port',"$Port",'--device','Vulkan0','-ngl','99','-c','4096','-np','1','-t','6','--jinja','--alias','journeyman-dm','--no-ui')
$process = Start-Process -FilePath $runtime -ArgumentList $arguments -PassThru -WindowStyle Hidden -RedirectStandardOutput (Join-Path $logRoot 'server.stdout.log') -RedirectStandardError (Join-Path $logRoot 'server.stderr.log')
$process.Id | Set-Content -LiteralPath (Join-Path $logRoot 'server.pid')
Write-Output "Started local DM process $($process.Id) at http://127.0.0.1:$Port (loopback only)."
Write-Output 'Check /health before play. Logs and PID are under artifacts/local-dm.'
