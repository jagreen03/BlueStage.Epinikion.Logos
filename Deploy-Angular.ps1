# Deploy-Angular.ps1
# This script builds the Angular project and copies the output to the IIS target.

# Define variables based on the script's execution context
$AngularSourceDir = "C:\TEST\BlueStage.Epinikion.Logos\src\Validator.UI"
$AngularDistDir = "$AngularSourceDir\dist\validator.ui\browser"
$IISTargetDir = "C:\inetpub\wwwroot\BlueStage"
$WebConfigFile = "$AngularSourceDir\web.config"

# --- 1. Angular Build ---
Write-Host "--- Starting Angular Build ---"
Set-Location $AngularSourceDir

# Execute the core build command
npm run build -- --base-href /BlueStage/ --configuration=production

if ($LASTEXITCODE -ne 0) {
    Write-Error "Angular build failed! Exiting deployment script."
    exit 1
}

# --- 2. Deployment to IIS Target ---
Write-Host "--- Deploying to IIS Target: $IISTargetDir ---"

# Create the target directory if it doesn't exist
if (-not (Test-Path $IISTargetDir)) {
    Write-Host "Creating IIS target directory: $IISTargetDir"
    New-Item -Path $IISTargetDir -ItemType Directory -Force | Out-Null
}

# Copy the web.config file into the built output (if it exists)
if (Test-Path $WebConfigFile) {
    Copy-Item $WebConfigFile -Destination $AngularDistDir -Force
} else {
    Write-Warning "web.config not found in $AngularSourceDir. Deploying without it."
}

# Copy ALL built files to the IIS deployment directory
Copy-Item "$AngularDistDir\*" -Destination $IISTargetDir -Force -Recurse

Write-Host "--- Deployment Completed Successfully ---"
exit 0