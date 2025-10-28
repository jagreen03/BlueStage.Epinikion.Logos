param(
    $Folder = "C:\inetpub\wwwroot\BlueStage",
    $AppPoolAce = "IIS AppPool\BlueStage.UI.AppPool",
    $ProbeUrl  = "http://localhost/BlueStage/index.html"
)


function Show-Ace {
  Write-Host "`nCurrent ACEs for $AppPoolAce under $($Folder):"
  icacls $Folder | Select-String -SimpleMatch $AppPoolAce | ForEach-Object { "  " + $_.Line } | Write-Host
}

function Test-BlueStage {
  try {
    $resp = Invoke-WebRequest -Uri $ProbeUrl -UseBasicParsing -Method GET -TimeoutSec 5
    Write-Host ("HTTP " + $resp.StatusCode + " " + $resp.StatusDescription) -ForegroundColor Green
  } catch {
    Write-Host ("Request failed: " + $_.Exception.Message) -ForegroundColor Yellow
    if ($_.Exception.Response -and $_.Exception.Response.StatusCode) {
      Write-Host ("HTTP " + [int]$_.Exception.Response.StatusCode + " " + $_.Exception.Response.StatusDescription) -ForegroundColor Yellow
    }
  }
}

Write-Host "== Baseline: remove ACE (if present) and test =="
icacls $Folder /remove "$AppPoolAce" /T | Out-Null
Show-Ace
Test-BlueStage

Write-Host "`n== Apply grant and test again =="
icacls $Folder /grant "$($AppPoolAce):(OI)(CI)(M)" /T | Out-Null
Show-Ace
Test-BlueStage
