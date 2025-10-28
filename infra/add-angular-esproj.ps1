<#
.SYNOPSIS
  Adds or repairs the Angular front-end project in the BlueStage.Epinikion.Logos solution.
  Cleans up obsolete placeholder files (Program.cs, old .proj) for a pristine solution.

.DESCRIPTION
  Detects whether 'Microsoft.VisualStudio.JavaScript.ProjectSystem.ProjectSdk' is available.
  If present → creates a proper .esproj (VS-compatible).
  If absent → falls back to a lightweight .csproj placeholder for CLI use.
  Cleans up placeholder scaffolds to keep repo clean.

.NOTES
  Author: AI-Houston for John (BlueStage Project)
  Version: 1.3
  Created: 2025-10-10
#>

# -----------------------------------------------------------------------------
# CONFIGURATION
# -----------------------------------------------------------------------------
$SolutionDir  = "C:\TEST\BlueStage.Epinikion.Logos"
$AngularDir   = Join-Path $SolutionDir "src\Validator.UI"
$EsProjPath   = Join-Path $AngularDir "Validator.UI.esproj"
$CsProjPath   = Join-Path $AngularDir "Validator.UI.csproj"
$ApiProj      = Join-Path $SolutionDir "src\CSharpValidatorAPI\CSharpValidatorAPI.csproj"
$SolutionFile = Join-Path $SolutionDir "BlueStageValidator.sln"

# -----------------------------------------------------------------------------
# FUNCTION: DETECT VISUAL STUDIO JAVASCRIPT SDK
# -----------------------------------------------------------------------------
function Test-JSSDK {
    try {
        $vsPath = & "C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe" `
            -latest -requires Microsoft.VisualStudio.Component.JavaScript.TypeScript `
            -property installationPath 2>$null
        if ($vsPath -and (Test-Path $vsPath)) {
            Write-Host "🧠 Visual Studio JavaScript SDK detected at $vsPath"
            return $true
        } else {
            Write-Host "⚠️ JS SDK not found — fallback mode will be used." -ForegroundColor Yellow
            return $false
        }
    } catch {
        Write-Host "⚠️ JS SDK detection failed — fallback mode assumed." -ForegroundColor Yellow
        return $false
    }
}

$HasJSSDK = Test-JSSDK

# -----------------------------------------------------------------------------
# ENSURE TARGET FOLDERS EXIST
# -----------------------------------------------------------------------------
if (!(Test-Path $AngularDir)) {
    Write-Host "📁 Creating Angular directory..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Force -Path $AngularDir | Out-Null
}

# -----------------------------------------------------------------------------
# CLEANUP OLD PLACEHOLDERS
# -----------------------------------------------------------------------------
Write-Host "🧹 Cleaning up obsolete placeholders..." -ForegroundColor Cyan

# 1. Remove the old .proj file
if (Test-Path (Join-Path $AngularDir "Validator.UI.proj")) {
    Remove-Item (Join-Path $AngularDir "Validator.UI.proj") -Force
    Write-Host "🗑️ Removed old Validator.UI.proj"
}

# 2. Remove placeholder Program.cs files across solution
$placeholders = Get-ChildItem -Path "$SolutionDir\src" -Recurse -Filter "Program.cs" -File |
    Where-Object { (Get-Content $_.FullName -ErrorAction SilentlyContinue) -match "Console.WriteLine" }

foreach ($ph in $placeholders) {
    Remove-Item $ph.FullName -Force
    Write-Host "🗑️ Removed placeholder $($ph.FullName)"
}

# -----------------------------------------------------------------------------
# CREATE PROJECT FILE BASED ON AVAILABLE SDK
# -----------------------------------------------------------------------------
if ($HasJSSDK) {
    # Create ESProj for Visual Studio
    if (!(Test-Path $EsProjPath)) {
        Write-Host "🧱 Creating Visual Studio .esproj for Validator.UI..." -ForegroundColor Green
@"
<Project Sdk="Microsoft.VisualStudio.JavaScript.ProjectSystem.ProjectSdk">
  <PropertyGroup>
    <Name>Validator.UI</Name>
    <DisplayName>Validator.UI</DisplayName>
    <StartupCommand>npm start</StartupCommand>
    <LaunchCommand>npm start</LaunchCommand>
    <NodeDebugPort>4200</NodeDebugPort>
    <NpmBuildCommand>npm run build</NpmBuildCommand>
  </PropertyGroup>
</Project>
"@ | Out-File -FilePath $EsProjPath -Encoding UTF8
    } else {
        Write-Host "✅ Existing Validator.UI.esproj found."
    }
    $ActiveProj = $EsProjPath
} else {
    # Fallback to CLI-compatible CSProj
    if (!(Test-Path $CsProjPath)) {
        Write-Host "⚙️ Creating CLI-compatible placeholder .csproj for Validator.UI..." -ForegroundColor Cyan
@"
<Project Sdk="Microsoft.Build.NoTargets/1.0.82">
  <PropertyGroup>
    <ProjectName>Validator.UI</ProjectName>
    <OutputType>None</OutputType>
    <Description>CLI fallback placeholder for Angular front-end in BlueStage.Epinikion.Logos</Description>
  </PropertyGroup>
</Project>
"@ | Out-File -FilePath $CsProjPath -Encoding UTF8
    } else {
        Write-Host "✅ Existing Validator.UI.csproj found."
    }
    $ActiveProj = $CsProjPath
}

# -----------------------------------------------------------------------------
# ADD TO SOLUTION
# -----------------------------------------------------------------------------
Write-Host "🧩 Adding project to solution..."
dotnet sln $SolutionFile add $ActiveProj 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Added $($ActiveProj | Split-Path -Leaf) to solution."
} else {
    Write-Host "ℹ️ It may already exist in the solution."
}

# -----------------------------------------------------------------------------
# ADD PROJECT REFERENCE IN API
# -----------------------------------------------------------------------------
if (Test-Path $ApiProj) {
    Write-Host "🔗 Linking Angular project to API..."
    $xml = [xml](Get-Content $ApiProj)
    $exists = $xml.Project.ItemGroup.ProjectReference |
              Where-Object { $_.Include -like "*Validator.UI*" }

    if (-not $exists) {
        $newRef = $xml.CreateElement("ProjectReference")
        $newRef.SetAttribute("Include", "..\Validator.UI\$([IO.Path]::GetFileName($ActiveProj))")

        $noRefAsm = $xml.CreateElement("ReferenceOutputAssembly")
        $noRefAsm.InnerText = "false"
        $newRef.AppendChild($noRefAsm) | Out-Null

        $ig = $xml.CreateElement("ItemGroup")
        $ig.AppendChild($newRef) | Out-Null
        $xml.Project.AppendChild($ig) | Out-Null
        $xml.Save($ApiProj)

        Write-Host "✅ Added ProjectReference to CSharpValidatorAPI.csproj"
    } else {
        Write-Host "ℹ️ Reference already exists."
    }
} else {
    Write-Host "⚠️ Could not find API project at $ApiProj"
}

# -----------------------------------------------------------------------------
# SUMMARY
# -----------------------------------------------------------------------------
Write-Host ""
Write-Host "🎉 Angular project integration complete!" -ForegroundColor Green
Write-Host "📘 Solution: $SolutionFile"
Write-Host "📂 Project added: $ActiveProj"
if ($HasJSSDK) {
    Write-Host "💡 Mode: Visual Studio ESProj (Full Integration)"
} else {
    Write-Host "💡 Mode: CLI Placeholder CSProj (Fallback)"
}
Write-Host "🧹 Cleanup phase completed successfully."
