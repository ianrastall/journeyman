param([string]$Godot, [switch]$SkipTests)
$ErrorActionPreference = 'Stop'
Push-Location "$PSScriptRoot/game"
try {
    if (-not $Godot) { $Godot = (Get-ChildItem build -Filter '*console.exe' | Select-Object -First 1).FullName }
    if (-not $Godot) { throw 'Supply -Godot or place the Godot console editor in game/build.' }
    if (-not (Test-Path srd.dat)) { throw 'Download srd.dat from the release into game/ or run index_srd.py.' }
    $iscc = @((Get-Command iscc -ErrorAction SilentlyContinue).Source,"$env:LOCALAPPDATA/Programs/Inno Setup 6/ISCC.exe","$([Environment]::GetFolderPath('ProgramFilesX86'))/Inno Setup 6/ISCC.exe") | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
    if (-not $iscc) { throw 'Install Inno Setup 6.' }
    function Invoke-JourneymanCheck($Name,$Arguments,$Match) {
        $log = "build/$Name.log"
        & $Godot @Arguments *> $log
        if ($LASTEXITCODE -or (Select-String -Path $log -Pattern 'SCRIPT ERROR|ERROR:') -or ($Match -and -not (Select-String -Path $log -Pattern $Match))) {
            Get-Content $log -Tail 15
            throw "$Name failed"
        }
        Write-Host "$Name passed"
    }
    if (-not $SkipTests) {
        foreach ($suite in 'levels','combinations','interactions','battle_tests') {
            Invoke-JourneymanCheck $suite @('--headless','-s',"$suite.gd",'--quit-after','3') 'PASS'
        }
        foreach ($suite in 'tests','panels','multi_ui','battle_ui') {
            Invoke-JourneymanCheck $suite @('--audio-driver','Dummy','-s',"$suite.gd",'--quit-after','240') 'PASS'
        }
    }
    Invoke-JourneymanCheck 'release' @('--headless','--export-release','Windows') ''
    $run=Start-Process '.\Journeyman.exe' -WindowStyle Hidden -ArgumentList '--headless --log-file build/verify.log -- --verify-srd' -Wait -PassThru
    Get-Content build/verify.log -Tail 8
    if ($run.ExitCode -or -not (Select-String 'Release check    true' build/verify.log) -or (Select-String 'ERROR:' build/verify.log)) {throw 'Packaged game check failed.'}
    & $iscc /Q setup.iss
    if ($LASTEXITCODE) { throw 'Installer build failed.' }
    Get-Item ../Journeyman-0.6.0-Setup.exe
} finally { Pop-Location }
