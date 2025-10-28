<#
.SYNOPSIS
  Verifies that the Angular /dist output exists and is valid
.DESCRIPTION
  Checks for presence of key files (index.html, /assets)
  under the /dist/browser/ folder of Validator.UI.
  Intended to run before sync-angular-output.ps1.
#>

$ErrorActionPreference = "Stop"

$root = "C:\TEST\BlueStage.Epinikion.Logos"
$angularDist = Join-Path $root "src\Validator.UI\dist"

Write-Host "🔍 Verifying Angular build output..." -ForegroundColor Cyan

# Find the "browser" build folder automatically
$browserPath = Get-ChildItem -Path $angularDist -Recurse -Directory |
               Where-Object { $_.Name -eq "browser" } |
               Select-Object -First 1

if (-not $browserPath) {
    Write-Host "❌ No 'browser' folder found under $angularDist. Run 'npm run build' first." -ForegroundColor Red
    exit 1
}

# Verify required files
$indexFile = Join-Path $browserPath.FullName "index.html"
$assetsDir = Join-Path $browserPath.FullName "assets"

$ok = $true

if (-not (Test-Path $indexFile)) {
    Write-Host "❌ Missing: $indexFile" -ForegroundColor Red
    $ok = $false
} else {
    Write-Host "✅ Found: index.html" -ForegroundColor Green
}

if (-not (Test-Path $assetsDir)) {
    Write-Host "⚠️ Missing: assets directory (expected at $assetsDir)" -ForegroundColor Yellow
} else {
    Write-Host "✅ Found: assets directory" -ForegroundColor Green
}

# Check total file count for sanity
$fileCount = (Get-ChildItem -Path $browserPath.FullName -Recurse -File).Count
Write-Host "📦 Files in build: $fileCount"

if ($ok -eq $true) {
    Write-Host "🎉 Angular build verified OK at $($browserPath.FullName)" -ForegroundColor Green
    exit 0
} else {
    Write-Host "⚠️ Verification failed — rebuild Angular project." -ForegroundColor Red
    exit 1
}
