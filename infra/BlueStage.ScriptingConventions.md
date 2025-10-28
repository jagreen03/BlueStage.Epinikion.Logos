# 🧠 BlueStage Scripting Conventions

_A shared reference for maintaining PowerShell, Python, and CLI scripts across the BlueStage ecosystem._

---

## 1️⃣ General Philosophy

> “Readable code is reusable code — and reusable code is knowledge made durable.”

Each script — whether PowerShell (`.ps1`) or Python (`.py`) — is treated as both an automation tool **and** a narrative artifact.  
Use clear section headers, emoji cues, and structured comments for human legibility.

---

## 2️⃣ Encoding and Unicode Policy

### ✅ Always Save as UTF-8 with BOM

All PowerShell scripts **must** be saved in `UTF-8 with BOM` encoding to preserve emoji and special characters.

#### Correct Save Methods

| Editor | Action |
|--------|---------|
| **PowerShell ISE** | File → Save As → Encoding → **Unicode (UTF-8 with BOM)** |
| **VS Code** | Click encoding in status bar → “Save with Encoding” → **UTF-8 with BOM** |
| **Programmatic** | `Set-Content -Encoding utf8BOM` or `Out-File -Encoding Unicode` |

**⚠️ Never save in ANSI or OEM code pages.**  
These will corrupt emoji and break build-log readability.

#### Quick Fix Helper

```powershell
# ensure-utf8bom.ps1
Get-ChildItem -Recurse -Filter *.ps1 | ForEach-Object {
    $c = Get-Content $_.FullName -Raw
    Set-Content $_.FullName -Value $c -Encoding utf8BOM
    Write-Host "🔤 Re-saved $($_.Name) as UTF-8 with BOM"
}
