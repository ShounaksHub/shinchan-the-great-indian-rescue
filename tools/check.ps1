param(
    [string]$Godot = "$PSScriptRoot/../.tools/godot/Godot_v4.6.3-stable_win64_console.exe",
    [switch]$ProbeFailure
)
$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path "$PSScriptRoot/..").Path
if (-not (Test-Path -LiteralPath $Godot)) { throw "Godot missing: $Godot. See README.md." }
$engine = (Resolve-Path -LiteralPath $Godot).Path
$version = & $engine --version
if ($version -notmatch '^4\.6\.3\.stable') { throw "Expected 4.6.3.stable; got $version" }
$evidence = Join-Path $projectRoot 'evidence'
New-Item -ItemType Directory -Force $evidence | Out-Null
function Invoke-CheckedEngine([string[]]$EngineArguments, [string]$LogName, [int]$ExpectedCode = 0) {
    $outFile = Join-Path $evidence "$LogName.log"
    $errFile = Join-Path $evidence "$LogName.stderr.log"
    $process = Start-Process -FilePath $engine -ArgumentList $EngineArguments -WindowStyle Hidden -PassThru -RedirectStandardOutput $outFile -RedirectStandardError $errFile
    # Retain the process handle so Windows PowerShell can read ExitCode after exit.
    $processHandle = $process.Handle
    if (-not $process.WaitForExit(60000)) {
        $process.Kill()
        throw "$LogName exceeded 60-second timeout"
    }
    $process.Refresh()
    Get-Content -LiteralPath $outFile
    Get-Content -LiteralPath $errFile
    if ($process.ExitCode -ne $ExpectedCode) { throw "$LogName exited $($process.ExitCode), expected $ExpectedCode" }
    $combined = (Get-Content -LiteralPath $outFile,$errFile -Raw) -join "`n"
    if ($ExpectedCode -eq 0 -and $combined -match '(SCRIPT ERROR|ERROR:|FAIL:)') { throw "$LogName logged errors despite exit 0" }
}
Invoke-CheckedEngine @('--headless', '--path', ('"' + $projectRoot + '"'), '--editor', '--import') 'import'
Invoke-CheckedEngine @('--headless', '--path', ('"' + $projectRoot + '"'), '--script', 'res://tests/run_tests.gd') 'tests'
Invoke-CheckedEngine @('--headless', '--path', ('"' + $projectRoot + '"'), '--script', 'res://tests/character_manifest_test.gd') 'character-manifest-tests'
Invoke-CheckedEngine @('--headless', '--path', ('"' + $projectRoot + '"'), '--script', 'res://tests/physics_props_test.gd') 'physics-props-tests'
Invoke-CheckedEngine @('--headless', '--path', ('"' + $projectRoot + '"'), '--script', 'res://tests/physics_stress.gd') 'physics-stress-tests'
Invoke-CheckedEngine @('--headless', '--fixed-fps', '60', '--path', ('"' + $projectRoot + '"'), '--script', 'res://tests/companion_test.gd') 'companion-tests'
Invoke-CheckedEngine @('--headless', '--fixed-fps', '60', '--path', ('"' + $projectRoot + '"'), '--script', 'res://tests/combat_test.gd') 'combat-tests'
Push-Location $projectRoot
try {
    $python = Get-Command python -ErrorAction Stop
    & $python.Source -m unittest tests/reference_inventory_test.py
    if ($LASTEXITCODE -ne 0) { throw "Reference inventory tests exited $LASTEXITCODE" }
}
finally { Pop-Location }
Invoke-CheckedEngine @('--headless', '--path', ('"' + $projectRoot + '"'), '--quit-after', '120') 'launch-headless'
if ($ProbeFailure) {
    Invoke-CheckedEngine @('--headless', '--path', ('"' + $projectRoot + '"'), '--script', 'res://tests/run_tests.gd', '--', '--force-failure') 'harness-negative-probe' 1
}
Write-Output 'CHECKS PASSED (rendered/manual review is separate).'
