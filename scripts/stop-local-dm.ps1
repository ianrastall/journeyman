$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$pidFile = Join-Path $projectRoot 'artifacts/local-dm/server.pid'
if (-not (Test-Path -LiteralPath $pidFile)) { Write-Output 'No recorded local DM process.'; return }
$serverProcessId = [int](Get-Content -LiteralPath $pidFile -Raw).Trim()
$expectedPath = [IO.Path]::GetFullPath((Join-Path $projectRoot '.tools/llama-b11669-vulkan-x64/llama-server.exe'))
$serverProcess = Get-Process -Id $serverProcessId -ErrorAction SilentlyContinue
if ($serverProcess) {
    if (-not [string]::Equals($serverProcess.Path, $expectedPath, [StringComparison]::OrdinalIgnoreCase)) {
        throw 'Recorded PID belongs to a different executable; process preserved.'
    }
    Stop-Process -Id $serverProcessId
    $serverProcess.WaitForExit()
    Write-Output "Stopped local DM process $serverProcessId. Campaigns and model files are preserved."
} else { Write-Output 'Recorded local DM process has already exited.' }
Remove-Item -LiteralPath $pidFile
