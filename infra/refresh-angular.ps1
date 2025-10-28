<#
.SYNOPSIS
  Cleans up and rebuilds Validator.UI, then deploys it into the API's wwwroot folder.

.DESCRIPTION
  - Removes obsolete .esproj file.
  - Verifies the presence of package.json.
  - Runs npm install and npm run build inside Validator.UI.
  - Copies /dist output to CSharpValidatorAPI/wwwroot for .NET hosting.

.NOTES
  Run from repo root:
  powershell -ExecutionPolicy Bypass -File .\infra\refresh-angular.ps1
#>

# --- Config ---
$projectRoot   = "C:\TEST\BlueStage.Epinikion.Logos"
$angularPath   = Join-Path $projectRoot "src\Validator.UI"
$distPath      = Join-Path $angularPath "dist\Validator.UI"
$apiWwwRoot    = Join-Path $projectRoot "src\CSharpValidatorAPI\wwwroot"
$esprojPath    = Join-Path $angularPath "Validator.UI.esproj"

Write-Host "🚀 Refreshing Validator.UI build..." -ForegroundColor Cyan
Write-Host "Working directory: $angularPath" -ForegroundColor DarkGray

# --- 1. Remove obsolete .esproj file ---
if (Test-Path $esprojPath) {
    Remove-Item $esprojPath -Force
    Write-Host "🧹 Removed obsolete .esproj file." -ForegroundColor Yellow
} else {
    Write-Host "✅ No .esproj found (already clean)." -ForegroundColor Green
}

# --- 2. Verify package.json exists ---
$packageJson = Join-Path $angularPath "package.json"
if (-Not (Test-Path $packageJson)) {
    Write-Host "❌ package.json not found. Did you run 'ng new Validator.UI'?" -ForegroundColor Red
    exit 1
}

# --- 3. Enter Angular directory ---
Set-Location $angularPath
Write-Host "📁 Entered $angularPath" -ForegroundColor Cyan

# --- 4. Run npm install ---
Write-Host "📦 Installing npm dependencies..." -ForegroundColor Yellow
npm install
if ($LASTEXITCODE -ne 0) { Write-Host "❌ npm install failed."; exit 1 }
Write-Host "✅ npm install succeeded." -ForegroundColor Green

# --- 5. Run npm build ---
Write-Host "🏗️ Building Angular app..." -ForegroundColor Yellow
npm run build
if ($LASTEXITCODE -ne 0) { Write-Host "❌ npm run build failed."; exit 1 }

Write-Host "✅ Angular build succeeded." -ForegroundColor Green

# --- 6. Copy dist output to API wwwroot ---
if (Test-Path $distPath) {
    if (-Not (Test-Path $apiWwwRoot)) {
        New-Item -ItemType Directory -Force -Path $apiWwwRoot | Out-Null
        Write-Host "📁 Created API wwwroot folder: $apiWwwRoot" -ForegroundColor Yellow
    }

    Write-Host "🚚 Copying dist output to API wwwroot..." -ForegroundColor Yellow
    Copy-Item -Path (Join-Path $distPath "*") -Destination $apiWwwRoot -Recurse -Force
    Write-Host "✅ Copied Angular build to API wwwroot." -ForegroundColor Green
} else {
    Write-Host "⚠️ Build output not found at $distPath" -ForegroundColor Red
}

# --- 7. Return to root ---
Set-Location $projectRoot
Write-Host "↩️ Returned to $projectRoot" -ForegroundColor DarkGray
Write-Host "🎉 Angular refresh + API integration complete!" -ForegroundColor Cyan
