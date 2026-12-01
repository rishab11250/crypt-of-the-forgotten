<#
.SYNOPSIS
    Headless Godot 4.7.2 asset import & sidecar verification for Crypt of the Forgotten.
#>
param(
    [string]$ProjectPath = "D:\Rishab\CRYPT OF THE FORGOTTEN",
    [string]$GodotExe = "C:\Users\ADMIN\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe",
    [switch]$UpdateManifest
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $GodotExe)) {
    Write-Error "Godot console executable not found at $GodotExe"
    exit 1
}

Write-Host "Running Godot 4.7.2 headless import on: $ProjectPath"
$output = & $GodotExe --headless --path $ProjectPath --import --quit 2>&1
$exitCode = $LASTEXITCODE
$output | ForEach-Object { Write-Host $_ }

if ($exitCode -ne 0) {
    Write-Error "Godot headless import failed with exit code $exitCode"
    exit $exitCode
}

$errorLines = $output | Where-Object { $_ -match "ERROR:|SCRIPT ERROR:" }
if ($errorLines) {
    Write-Error "Godot reported errors during import:`n$($errorLines -join "`n")"
    exit 1
}

$assetsRoot = Join-Path $ProjectPath "assets"
$missingImports = @()
$checkedCount = 0

if (Test-Path $assetsRoot) {
    $prodFiles = Get-ChildItem -Path $assetsRoot -Recurse -File | Where-Object {
        $_.FullName -notmatch "\\assets\\concepts\\" -and
        $_.Extension -in @(".png", ".wav", ".ogg")
    }

    foreach ($file in $prodFiles) {
        $checkedCount++
        $importSidecar = "$($file.FullName).import"
        if (-not (Test-Path $importSidecar)) {
            $missingImports += $file.FullName
        }
    }
}

if ($missingImports.Count -gt 0) {
    Write-Error "Missing .import sidecar(s):`n$($missingImports -join "`n")"
    exit 1
}

$manifestPath = Join-Path $ProjectPath "production\ASSET_MANIFEST.md"
if ($UpdateManifest -and (Test-Path $manifestPath)) {
    $content = Get-Content $manifestPath -Raw -Encoding UTF8
    $updated = $content -replace "\bproduction-ready\b", "engine-validated"
    Set-Content -Path $manifestPath -Value $updated -Encoding UTF8 -NoNewline
    Write-Host "Updated production-ready entries to engine-validated in $manifestPath"
}

Write-Host "[PASS] Godot headless import succeeded (exit 0). Verified $checkedCount production asset(s) with .import sidecars."
exit 0
