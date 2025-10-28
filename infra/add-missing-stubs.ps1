<#
.SYNOPSIS
    Ensures all *Validator projects contain a minimal class file.

.DESCRIPTION
    This script scans each subfolder in src/ ending with "Validator"
    and ensures a minimal stub class exists (e.g., CSharpValidator.cs).
    Safe to run multiple times — skips existing files.

.EXAMPLE
    PS> powershell -f .\infra\add-missing-stubs.ps1
#>

$root = Split-Path -Parent $MyInvocation.MyCommand.Definition
$srcPath = Join-Path $root "..\src"
Write-Host "🔍 Scanning validator projects under $srcPath" -ForegroundColor Cyan

# Template content
$stubTemplate = @"
namespace BlueStage.{0}
{{
    public class {0}
    {{
        public string Name => nameof({0});
        public bool ValidateSyntax(string code) => !string.IsNullOrWhiteSpace(code);
    }}
}}
"@

# Find validator folders
$validators = Get-ChildItem -Path $srcPath -Directory | Where-Object { $_.Name -like "*Validator" }

foreach ($v in $validators) {
    $projectName = $v.Name
    $stubFile = Join-Path $v.FullName "$projectName.cs"

    if (Test-Path $stubFile) {
        Write-Host "✔️  $projectName already has a stub ($projectName.cs)" -ForegroundColor Green
        continue
    }

    Write-Host "🧩 Creating missing stub: $stubFile" -ForegroundColor Yellow
    $content = [string]::Format($stubTemplate, $projectName)
    Set-Content -Path $stubFile -Value $content -Encoding UTF8
}

Write-Host "✅ Stub check complete." -ForegroundColor Cyan
