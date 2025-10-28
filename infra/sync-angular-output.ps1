# Usage:
#   cd src\Validator.UI
#   npm run build
#   powershell -ExecutionPolicy Bypass -File ..\..\infra\sync-angular-output.ps1
#
# This script can be run from any location, but this sequence ensures
# paths are valid and build output is up to date.
# It now runs the Angular build verifier automatically before syncing.
# ---------------------------------------------------------------

<#
.SYNOPSIS
  Syncs Angular /dist output into the .NET API wwwroot folder
  Automatically verifies build validity via verify-angular-dist.ps1
#>

$ErrorActionPreference = "Stop"

$root = "C:\TEST\BlueStage.Epinikion.Logos"
$angularDist = Join-Path $root "src\Validator.UI\dist"
$apiWwwRoot = Join-Path $root "src\CSharpValidatorAPI\wwwroot"

Write-Host "🧭 Starting Angular → API wwwroot sync..." -ForegroundColor Cyan

# --- Step 1: Verify Angular build before syncing ---
$verifierScript = Join-Path $root "infra\verify-angular-dist.ps1"

if (Test-Path $verifierScript) {
    Write-Host "🔍 Running verifier before sync..." -ForegroundColor Yellow
    $verifyProcess = Start-Process powershell -ArgumentList "-ExecutionPolicy Bypass -File `"$verifierScript`"" -Wait -PassThru
    if ($verifyProcess.ExitCode -ne 0) {
        Write-Host "❌ Angular verification failed — aborting sync." -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "⚠️ Verifier script not found — skipping pre-check." -ForegroundColor Yellow
}

# --- Step 2: Locate Angular build output ---
$browserPath = Get-ChildItem -Path $angularDist -Recurse -Directory |
               Where-Object { $_.Name -eq "browser" } |
               Select-Object -First 1

if (-not $browserPath) {
    Write-Error "No Angular build output found under $angularDist. Run 'npm run build' first."
    exit 1
}

# --- Step 3: Clean API wwwroot ---
if (Test-Path $apiWwwRoot) {
    Write-Host "🧹 Clearing old files from $apiWwwRoot ..." -ForegroundColor Yellow
    Remove-Item "$apiWwwRoot\*" -Recurse -Force
}

# --- Step 4: Copy fresh Angular build ---
Write-Host "📂 Copying from $($browserPath.FullName) → $apiWwwRoot ..." -ForegroundColor Cyan
Copy-Item "$($browserPath.FullName)\*" $apiWwwRoot -Recurse -Force

Write-Host "✅ Sync complete! Angular UI ready under API /wwwroot" -ForegroundColor Green
