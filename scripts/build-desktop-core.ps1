$ErrorActionPreference = 'Stop'
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
    cargo build -p journeyman-desktop --release --locked
    if ($LASTEXITCODE) { throw 'Desktop core build failed.' }
    $metadata = cargo metadata --no-deps --format-version 1 --locked | ConvertFrom-Json
    New-Item -ItemType Directory -Path artifacts/core -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $metadata.target_directory 'release/journeyman_desktop.dll') -Destination artifacts/core/journeyman_desktop.dll
} finally { Pop-Location }
