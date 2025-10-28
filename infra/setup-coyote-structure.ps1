# -------------------------------------------------------------
# 🧠 BlueStage Structure Setup Script (Non-nested architecture)
# -------------------------------------------------------------
# This script creates the modular CoyoteKit + BlueStage.Core layout
# and wires all projects into the existing BlueStageValidator.sln
# -------------------------------------------------------------

$Root = "C:\TEST\BlueStage.Epinikion.Logos"
$Src = Join-Path $Root "src"
$Sln = Join-Path $Root "BlueStageValidator.sln"

# --- Directories ---
$Dirs = @(
    "$Src\BlueStage.Core\CoreEssence",
    "$Src\CoyoteKit\Interfaces",
    "$Src\CoyoteKit\Signals",
    "$Src\CoyoteKit\Docs",
    "$Src\CoyoteKit\Tests"
)
foreach ($dir in $Dirs) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir | Out-Null
        Write-Host "📁 Created $dir"
    }
}

# --- Create Projects if Missing ---
$Projects = @{
    "BlueStage.Core"   = "$Src\BlueStage.Core"
    "CoyoteKit"        = "$Src\CoyoteKit"
}

foreach ($proj in $Projects.Keys) {
    $projPath = Join-Path $Projects[$proj] "$proj.csproj"
    if (-not (Test-Path $projPath)) {
        Write-Host "⚙️ Creating classlib for $proj ..."
        dotnet new classlib -n $proj -o $Projects[$proj] | Out-Null
        Write-Host "✅ Created $proj.csproj"
    }
}

# --- Add to Solution ---
Write-Host "🧩 Adding projects to solution ..."
foreach ($proj in $Projects.Keys) {
    $projPath = Join-Path $Projects[$proj] "$proj.csproj"
    dotnet sln $Sln add $projPath | Out-Null
    Write-Host "   ➕ Added $proj"
}

# --- Reference CoyoteKit from BlueStage.Core ---
Write-Host "🔗 Linking BlueStage.Core -> CoyoteKit ..."
dotnet add "$Src\BlueStage.Core\BlueStage.Core.csproj" reference "$Src\CoyoteKit\CoyoteKit.csproj" | Out-Null

# --- Result Summary ---
Write-Host ""
Write-Host "🎉 Structure setup complete!"
Write-Host "Solution: $Sln"
Write-Host "Projects added: BlueStage.Core, CoyoteKit"
Write-Host "CoyoteKit referenced by BlueStage.Core"
