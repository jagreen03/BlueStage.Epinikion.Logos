<#
.SYNOPSIS
  Restores npm packages and opens Validator.UI folder.
.DESCRIPTION
  Runs npm install inside src\Validator.UI, verifies node_modules,
  and optionally starts ng serve or opens the folder in VS Code / Notepad++.
#>

$ProjectDir = "C:\TEST\BlueStage.Epinikion.Logos\src\Validator.UI"

if (!(Test-Path $ProjectDir)) {
    Write-Host "❌ Validator.UI directory not found at $ProjectDir"
    exit 1
}

Push-Location $ProjectDir
Write-Host "📦 Running npm install..." -ForegroundColor Cyan
npm install

if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️ npm install failed, check your Node.js installation." -ForegroundColor Yellow
    Pop-Location
    exit 1
}

if (Test-Path "node_modules") {
    Write-Host "✅ npm install completed successfully." -ForegroundColor Green
} else {
    Write-Host "⚠️ node_modules not found, something went wrong." -ForegroundColor Yellow
}

# Optional: start the Angular dev server
$startNg = Read-Host "Would you like to run 'ng serve' now? (y/n)"
if ($startNg -eq 'y') {
    Write-Host "🚀 Launching Angular dev server..." -ForegroundColor Green
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$ProjectDir'; npm start"
}

# Open project in VS Code or Notepad++
if (Get-Command code -ErrorAction SilentlyContinue) {
    Write-Host "🧭 Opening in VS Code..." -ForegroundColor Green
    code $ProjectDir
} elseif (Get-Command notepad++ -ErrorAction SilentlyContinue) {
    Write-Host "🧭 Opening in Notepad++..." -ForegroundColor Green
    Start-Process notepad++ "$ProjectDir"
} else {
    Write-Host "ℹ️ Neither VS Code nor Notepad++ found. Open manually if desired."
}

Pop-Location
Write-Host "🎯 Done. Angular environment restored and ready." -ForegroundColor Green
