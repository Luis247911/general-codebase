# init-project.ps1
# ============================
# Idempotenter Init-Skript fuer das general-codebase Template.
# Ersetzt Platzhalter in CLAUDE.md, README.md, LICENSE, STATUS.md.
# Kann mehrfach laufen.
#
# Interaktiv:
#   .\scripts\init-project.ps1
#
# Non-interaktiv (CI / Test):
#   .\scripts\init-project.ps1 -ProjectName "mein-projekt" `
#                              -ProjectDescription "Beschreibung" `
#                              -CopyrightHolder "Name" -NonInteractive

[CmdletBinding()]
param(
    [string]$ProjectName,
    [string]$ProjectDescription = "Beschreibung folgt",
    [string]$CopyrightHolder,
    [switch]$NonInteractive
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$repoRoot = Split-Path -Parent $PSScriptRoot

Write-Host ""
Write-Host "==> general-codebase init" -ForegroundColor Cyan
Write-Host "    Dieses Skript ersetzt Platzhalter in CLAUDE.md, README.md, LICENSE, STATUS.md."
Write-Host "    Werte koennen jederzeit nachtraeglich von Hand korrigiert werden."
Write-Host ""

# ---- Eingaben: Parameter haben Vorrang, sonst interaktiv ----
$projectName = $ProjectName
$projectDescription = $ProjectDescription
$copyrightHolder = $CopyrightHolder

if (-not $NonInteractive) {
    if ([string]::IsNullOrWhiteSpace($projectName)) {
        $projectName = Read-Host "Projektname (kurz, z.B. 'mein-projekt')"
    }
    if ([string]::IsNullOrWhiteSpace($projectDescription) -or $projectDescription -eq "Beschreibung folgt") {
        $tmp = Read-Host "Eine Zeile Beschreibung (was tut das Projekt?)"
        if (-not [string]::IsNullOrWhiteSpace($tmp)) { $projectDescription = $tmp }
    }
    if ([string]::IsNullOrWhiteSpace($copyrightHolder)) {
        $copyrightHolder = Read-Host "Copyright-Holder fuer LICENSE (Name oder Organisation)"
    }
}

if ([string]::IsNullOrWhiteSpace($projectName)) {
    Write-Host "Abbruch: kein Projektname angegeben." -ForegroundColor Yellow
    exit 1
}
if ([string]::IsNullOrWhiteSpace($copyrightHolder)) {
    Write-Host "Abbruch: kein Copyright-Holder." -ForegroundColor Yellow
    exit 1
}
if ([string]::IsNullOrWhiteSpace($projectDescription)) {
    $projectDescription = "Beschreibung folgt"
}

$year = (Get-Date).Year.ToString()
$today = (Get-Date).ToString("yyyy-MM-dd")

Write-Host ""
Write-Host "    Projektname:    $projectName"
Write-Host "    Beschreibung:   $projectDescription"
Write-Host "    Copyright:      (c) $year $copyrightHolder"
Write-Host "    Datum:          $today"
Write-Host ""
if (-not $NonInteractive) {
    $confirm = Read-Host "Mit diesen Werten fortfahren? (j/N)"
    if ($confirm -notmatch "^[jJyY]") {
        Write-Host "Abgebrochen." -ForegroundColor Yellow
        exit 0
    }
} else {
    Write-Host "(non-interactive Mode - Fortfahren ohne Rueckfrage)"
}

# ---- Replace-Funktion (idempotent) ----
function Update-File {
    param(
        [string]$Path,
        [hashtable]$Replacements
    )
    if (-not (Test-Path $Path)) {
        Write-Host "    [skip] $Path nicht gefunden" -ForegroundColor DarkGray
        return
    }
    $content = Get-Content -Path $Path -Raw -Encoding UTF8
    $original = $content
    foreach ($key in $Replacements.Keys) {
        $content = $content.Replace($key, $Replacements[$key])
    }
    if ($content -ne $original) {
        # Schreibe ohne BOM, damit andere Tools sauber lesen
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($Path, $content, $utf8NoBom)
        Write-Host "    [ok]   $Path" -ForegroundColor Green
    } else {
        Write-Host "    [keep] $Path (keine Platzhalter mehr)" -ForegroundColor DarkGray
    }
}

# ---- Replacements ----
$replacements = @{
    "<projekt-name>"     = $projectName
    "<beschreibung>"     = $projectDescription
    "<YEAR>"             = $year
    "<COPYRIGHT HOLDER>" = $copyrightHolder
    "<YYYY-MM-DD>"       = $today
}

Write-Host ""
Write-Host "==> Ersetze Platzhalter ..." -ForegroundColor Cyan

Update-File -Path (Join-Path $repoRoot "LICENSE")     -Replacements $replacements
Update-File -Path (Join-Path $repoRoot "README.md")   -Replacements $replacements
Update-File -Path (Join-Path $repoRoot "CLAUDE.md")   -Replacements $replacements
Update-File -Path (Join-Path $repoRoot "STATUS.md")   -Replacements $replacements

Write-Host ""
Write-Host "==> Naechste Schritte" -ForegroundColor Cyan
Write-Host "    1. .env.example -> .env.local kopieren und Werte eintragen"
Write-Host "    2. .mcp.json.example -> .mcp.json kopieren und Tokens setzen (nicht commiten!)"
Write-Host "    3. src/ befuellen (z.B. 'cd src && npx create-next-app@latest .')"
Write-Host "    4. Erstes Feature: in Claude Code '/feature-start <kurztitel>'"
Write-Host ""
Write-Host "    Vor dem ersten Push: .\scripts\privacy-audit.ps1" -ForegroundColor Yellow
Write-Host ""
