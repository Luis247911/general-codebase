# privacy-audit.ps1
# ============================
# Greppt das Repo nach Patterns, die nicht in ein Public-Repo gehoeren.
# Faellt mit Exit 1, wenn Treffer gefunden werden.
#
# Aufruf:
#   .\scripts\privacy-audit.ps1
#
# Pattern-Liste projekt-spezifisch erweitern, bevor das Template auf GitHub geht.

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$repoRoot = Split-Path -Parent $PSScriptRoot
$reportFile = Join-Path $repoRoot ".privacy-audit-report.txt"

Write-Host ""
Write-Host "==> privacy-audit" -ForegroundColor Cyan
Write-Host "    Pruefe Repo gegen Sperr-Patterns ..."
Write-Host ""

# ---- Sperr-Patterns (case-insensitive) ----
# Hinweis: erweitere diese Liste projekt-spezifisch. Generische Defaults unten.
$blockedPatterns = @(
    # Allgemein-PII (Beispiele — Pflichtanpassung pro Projekt)
    '\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b',     # E-Mail-Adresse
    '\b(?:\+?\d{1,3}[\s.-]?)?\(?\d{2,4}\)?[\s.-]?\d{3,4}[\s.-]?\d{3,4}\b',  # Telefon

    # Tokens / Secrets
    'AKIA[0-9A-Z]{16}',                    # AWS Access Key
    'sk-[a-zA-Z0-9]{20,}',                 # OpenAI-Style
    'ghp_[a-zA-Z0-9]{20,}',                # GitHub PAT
    'sbp_[a-zA-Z0-9]{20,}',                # Supabase Token
    'eyJ[A-Za-z0-9_-]{20,}\.',             # JWT-Praefix
    'BEGIN [A-Z ]*PRIVATE KEY',            # Private Key

    # Pfad-Indikatoren (Beispiel — pro Projekt anpassen!)
    '[Cc]:\\Users\\[a-zA-Z0-9_.-]+\\'      # Windows-User-Pfad
)

# Optional: zusaetzliche projekt-spezifische Strings, die NIE im Repo auftauchen duerfen.
# Beispiel: alte Mandantennamen, fruehere Identitaeten, Test-Accounts.
$blockedStrings = @(
    # 'mein-mandant-name',
    # 'altes-projekt-codewort'
)

# Whitelist: Substrings, die ein Pattern-Match neutralisieren (RFC-2606 / RFC-6761 reserved).
# Treffer werden ignoriert, wenn sie eines dieser Fragmente enthalten.
$matchWhitelist = @(
    '@example.com',
    '@example.net',
    '@example.org',
    '@example.invalid',
    '@test.invalid',
    '@localhost'
)

# ---- Ordner, die ignoriert werden ----
$excludeDirs = @(
    "node_modules",
    ".next",
    ".git",
    "dist",
    "build",
    ".vercel",
    "coverage",
    "__pycache__",
    ".venv",
    ".idea",
    ".vscode"
)

# ---- Dateien sammeln ----
$files = Get-ChildItem -Path $repoRoot -Recurse -File | Where-Object {
    $relPath = $_.FullName.Substring($repoRoot.Length + 1)
    -not ($excludeDirs | Where-Object { $relPath -like "$_*" -or $relPath -match "\\$_(\\|$)" })
} | Where-Object {
    # Skip binary-aehnliche Files
    $_.Extension -notmatch '\.(png|jpg|jpeg|gif|ico|webp|pdf|zip|gz|tar|7z|exe|dll|so|dylib|woff2?|ttf|otf|eot|mp3|mp4|mov)$'
}

Write-Host "    $($files.Count) Dateien zur Pruefung" -ForegroundColor DarkGray

# ---- Suche ----
$findings = New-Object System.Collections.Generic.List[PSObject]
$totalChecks = $blockedPatterns.Count + $blockedStrings.Count

foreach ($file in $files) {
    $relPath = $file.FullName.Substring($repoRoot.Length + 1)
    # Audit-Report selbst skippen
    if ($relPath -eq ".privacy-audit-report.txt") { continue }
    # Skript selbst skippen (sonst findet es seine eigenen Patterns)
    if ($relPath -eq "scripts\privacy-audit.ps1") { continue }
    if ($relPath -eq "scripts/privacy-audit.sh") { continue }

    try {
        $content = Get-Content -Path $file.FullName -Raw -Encoding UTF8 -ErrorAction Stop
    } catch {
        continue
    }
    if ($null -eq $content) { continue }

    foreach ($pat in $blockedPatterns) {
        $matchObjs = [regex]::Matches($content, $pat, "IgnoreCase")
        foreach ($m in $matchObjs) {
            $matchValue = $m.Value
            $isWhitelisted = $false
            foreach ($wl in $matchWhitelist) {
                if ($matchValue -like "*$wl*") {
                    $isWhitelisted = $true
                    break
                }
            }
            if ($isWhitelisted) { continue }
            $findings.Add([PSCustomObject]@{
                File    = $relPath
                Pattern = $pat
                Match   = $matchValue
            })
        }
    }

    foreach ($s in $blockedStrings) {
        if ($content -match [regex]::Escape($s)) {
            $findings.Add([PSCustomObject]@{
                File    = $relPath
                Pattern = "STRING: $s"
                Match   = $s
            })
        }
    }
}

# ---- Report schreiben ----
if ($findings.Count -gt 0) {
    Write-Host ""
    Write-Host "==> FUND: $($findings.Count) Treffer" -ForegroundColor Red

    $report = @()
    $report += "privacy-audit Report"
    $report += "===================="
    $report += "Datum: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    $report += "Treffer: $($findings.Count)"
    $report += ""

    $findings | Group-Object File | ForEach-Object {
        $report += ""
        $report += "FILE: $($_.Name)"
        $report += "-" * 60
        foreach ($f in $_.Group) {
            $report += "  Pattern: $($f.Pattern)"
            $report += "  Match:   $($f.Match)"
            $report += ""
        }
    }

    $report -join "`n" | Out-File -FilePath $reportFile -Encoding UTF8 -Force
    Write-Host "    Report: $reportFile" -ForegroundColor Yellow
    Write-Host ""

    # Erste 5 Findings im Terminal anzeigen
    $findings | Select-Object -First 5 | Format-Table -AutoSize

    exit 1
} else {
    Write-Host ""
    Write-Host "==> 0 Treffer - sauber" -ForegroundColor Green
    Write-Host ""
    if (Test-Path $reportFile) {
        Remove-Item $reportFile -Force
    }
    exit 0
}
