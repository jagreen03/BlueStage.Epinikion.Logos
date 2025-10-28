param(
    [Parameter(Mandatory = $true)]
    [string]$AppPoolName,

    [Parameter(Mandatory = $true)]
    [string]$FolderPath
)

Write-Host "🔍 Verifying folder and App Pool before granting permissions..." -ForegroundColor Cyan

# --- Step 1: Verify folder exists ---
if (-not (Test-Path -Path $FolderPath)) {
    Write-Host "❌ Folder not found: $FolderPath" -ForegroundColor Red
    Write-Host "🛑 Aborting — no changes made." -ForegroundColor Yellow
    exit 1
}

# --- Step 2: Verify IIS App Pool exists ---
Import-Module WebAdministration -ErrorAction SilentlyContinue
$appPool = Get-WebAppPoolState -Name $AppPoolName -ErrorAction SilentlyContinue

if (-not $appPool) {
    Write-Host "❌ App Pool '$AppPoolName' not found in IIS." -ForegroundColor Red
    Write-Host "💡 Tip: Run 'Get-WebAppPoolState' to list all pools." -ForegroundColor Yellow
    Write-Host "🛑 Aborting — no ACLs changed." -ForegroundColor Yellow
    exit 1
}

# --- Step 3: Build identity and verify it exists ---
$appPoolIdentity = "IIS AppPool\$AppPoolName"
try {
    $account = New-Object System.Security.Principal.NTAccount($appPoolIdentity)
    $sid = $account.Translate([System.Security.Principal.SecurityIdentifier])
    Write-Host "✅ Verified App Pool identity: $appPoolIdentity (SID: $sid)" -ForegroundColor Green
}
catch {
    Write-Host "❌ Failed to resolve account $appPoolIdentity" -ForegroundColor Red
    Write-Host "🛑 Aborting — no ACLs changed." -ForegroundColor Yellow
    exit 1
}

# --- Step 4: Apply permissions safely ---
Write-Host "📁 Applying Modify (M) permission to $appPoolIdentity on $FolderPath" -ForegroundColor Cyan
icacls $FolderPath /grant "$appPoolIdentity:(OI)(CI)(M)" /T
Write-Host "✅ Permission successfully granted." -ForegroundColor Green

