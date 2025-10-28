<#
.SYNOPSIS
  Ensures all PowerShell scripts in the current directory are saved as UTF-8 with BOM.
#>
Get-ChildItem -Path . -Filter *.ps1 -Recurse | ForEach-Object {
    $content = Get-Content $_.FullName -Raw
    Set-Content -Path $_.FullName -Value $content -Encoding utf8BOM
    Write-Host "🔤 Re-saved $($_.Name) as UTF-8 with BOM"
}
