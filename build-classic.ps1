param([switch]$SkipTests)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    if (-not $SkipTests) { & ./scripts/check.ps1 }
    & ./scripts/build-desktop-core.ps1
    dotnet restore apps/Journeyman/Journeyman.csproj --locked-mode -r win-x64 --nologo -v:q
    if ($LASTEXITCODE) { throw 'Locked desktop restore failed.' }
    dotnet build apps/Journeyman/Journeyman.csproj -c Release --no-restore --nologo -v:q
    if ($LASTEXITCODE) { throw 'Desktop build/style check failed.' }
    if (-not $SkipTests) {
        dotnet restore tests/Journeyman.InteropSmoke/Journeyman.InteropSmoke.csproj --locked-mode -r win-x64 --nologo -v:q
        if ($LASTEXITCODE) { throw 'Locked interop restore failed.' }
        dotnet run --project tests/Journeyman.InteropSmoke -c Release --no-restore
        if ($LASTEXITCODE) { throw 'Managed/native checks failed.' }
    }
    $publish = Join-Path $PSScriptRoot 'artifacts/publish/Journeyman'
    dotnet publish apps/Journeyman/Journeyman.csproj -c Release -r win-x64 --self-contained true --no-restore -o $publish --nologo -v:q
    if ($LASTEXITCODE) { throw 'Desktop publish failed.' }
    # App-local Microsoft VC runtime: Rust and WinUI native dependencies must not
    # depend on a separately installed VC redistributable on the destination PC.
    $vswhere = "${env:ProgramFiles(x86)}/Microsoft Visual Studio/Installer/vswhere.exe"
    $vsroot = & $vswhere -latest -products '*' -property installationPath
    $crt = Get-ChildItem -LiteralPath (Join-Path $vsroot 'VC/Redist/MSVC') -Directory | Where-Object Name -match '^\d+\.' | Sort-Object Name -Descending | ForEach-Object { Join-Path $_.FullName 'x64/Microsoft.VC143.CRT' } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    if (-not $crt) { throw 'Microsoft VC x64 redistributable files are required to bundle native prerequisites.' }
    Get-ChildItem -LiteralPath $crt -Filter '*.dll' | Copy-Item -Destination $publish
    foreach ($file in 'Journeyman.exe','Journeyman.pri','MainWindow.xbf','journeyman_desktop.dll','Microsoft.UI.Xaml.dll','coreclr.dll','vcruntime140.dll','vcruntime140_1.dll','msvcp140.dll') {
        if (-not (Test-Path -LiteralPath (Join-Path $publish $file))) { throw "Publish missing $file" }
    }
    $iscc = @((Get-Command iscc -ErrorAction SilentlyContinue).Source,"${env:ProgramFiles(x86)}/Inno Setup 6/ISCC.exe","$env:LOCALAPPDATA/Programs/Inno Setup 6/ISCC.exe") | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
    if (-not $iscc) { throw 'Inno Setup 6 is required to produce the installer.' }
    & $iscc /Qp "/DSourceDir=$publish" "/DOutputDir=$PSScriptRoot/artifacts/installer" installer/Journeyman.iss
    if ($LASTEXITCODE) { throw 'Installer build failed.' }
    Get-Item artifacts/installer/Journeyman-0.2.0-Setup.exe
} finally { Pop-Location }
