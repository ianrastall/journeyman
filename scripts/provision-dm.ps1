# Pinned development inference candidate. No model downloads occur during app use.
param([string]$ModelRoot = 'D:/llm/models/journeyman')
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$projectRoot = Split-Path $PSScriptRoot -Parent
$runtimeRoot = Join-Path $projectRoot '.tools/llama-b11669-vulkan-x64'
$downloadRoot = Join-Path $projectRoot 'artifacts/downloads'
New-Item -ItemType Directory -Path $runtimeRoot,$downloadRoot,$ModelRoot -Force | Out-Null

function Get-VerifiedFile([string]$Url,[string]$Target,[string]$Hash) {
    if ((Test-Path -LiteralPath $Target) -and ((Get-FileHash -LiteralPath $Target -Algorithm SHA256).Hash -eq $Hash)) { return }
    if (Test-Path -LiteralPath $Target) { throw "Existing file has an unexpected hash; preserved: $Target" }
    $partialFile = "$Target.partial"
    # curl uses the Windows certificate store, supports resume and does not execute downloaded content.
    & "$env:SystemRoot/System32/curl.exe" --fail --location --silent --show-error --retry 3 --continue-at - --output $partialFile $Url
    if ($LASTEXITCODE -ne 0) { throw "Download failed; partial file preserved: $partialFile" }
    if ((Get-FileHash -LiteralPath $partialFile -Algorithm SHA256).Hash -ne $Hash) { throw "Download hash mismatch; partial file preserved: $partialFile" }
    Move-Item -LiteralPath $partialFile -Destination $Target
}

$runtimeZip = Join-Path $downloadRoot 'llama-b11669-bin-win-vulkan-x64.zip'
Get-VerifiedFile 'https://github.com/ggml-org/llama.cpp/releases/download/b11669/llama-b11669-bin-win-vulkan-x64.zip' $runtimeZip '2c07574e7bde71321cb785282b20cc821e951132149eeceeea32ddebdbf0598e'
if (-not (Test-Path -LiteralPath (Join-Path $runtimeRoot 'llama-server.exe'))) {
    Expand-Archive -LiteralPath $runtimeZip -DestinationPath $runtimeRoot
}
$modelPath = Join-Path $ModelRoot 'Qwen3-4B-Q4_K_M.gguf'
Get-VerifiedFile 'https://huggingface.co/Qwen/Qwen3-4B-GGUF/resolve/bc640142c66e1fdd12af0bd68f40445458f3869b/Qwen3-4B-Q4_K_M.gguf' $modelPath '7485fe6f11af29433bc51cab58009521f205840f5b4ae3a32fa7f92e8534fdf5'
$licensePath = Join-Path $ModelRoot 'LICENSE-Qwen3-4B.txt'
if (-not (Test-Path -LiteralPath $licensePath)) {
    Invoke-WebRequest -Uri 'https://huggingface.co/Qwen/Qwen3-4B-GGUF/resolve/bc640142c66e1fdd12af0bd68f40445458f3869b/LICENSE' -OutFile $licensePath
}
Write-Output "Runtime: $runtimeRoot"
Write-Output "Model: $modelPath"
