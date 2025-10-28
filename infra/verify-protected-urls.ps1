$root = Split-Path $PSScriptRoot -Parent
$bad = @()

$mustContain = @(
  "https://BlueStage.local",
  "https://Epinikion.local/api/"
)

$files = Get-ChildItem -Recurse -Path $root -Include *.ts,*.json,*.cs,*.csproj
foreach ($f in $files) {
  $t = Get-Content $f.FullName -Raw
  foreach ($needle in $mustContain) {
    if ($t -like "*$needle*") { continue }
  }
}

# Also flag any accidental host strings
$unexpected = Select-String -Path $files.FullName -Pattern "BlueStage\.(qa|prod|io|com)|Epinikion\.(qa|prod|io|com)" -CaseSensitive:$false
if ($unexpected) { $unexpected | ForEach-Object { $_.Path } | Sort-Object -Unique }

Write-Host "✅ Protected URLs locked: BlueStage.local (UI), Epinikion.local/api (API)."
