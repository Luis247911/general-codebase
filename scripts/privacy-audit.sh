#!/usr/bin/env bash
# privacy-audit.sh
# ============================
# Greppt das Repo nach Patterns, die nicht in ein Public-Repo gehoeren.
# Faellt mit Exit 1, wenn Treffer gefunden werden.

set -uo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
report_file="${repo_root}/.privacy-audit-report.txt"

echo
echo "==> privacy-audit"
echo "    Pruefe Repo gegen Sperr-Patterns ..."
echo

# ---- Sperr-Patterns (extended-regex) ----
# Hinweis: erweitere diese Liste projekt-spezifisch.
blocked_patterns=(
  # PII
  '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'           # E-Mail
  '(\+?[0-9]{1,3}[ .-]?)?\(?[0-9]{2,4}\)?[ .-]?[0-9]{3,4}[ .-]?[0-9]{3,4}'  # Telefon

  # Tokens / Secrets
  'AKIA[0-9A-Z]{16}'                  # AWS
  'sk-[a-zA-Z0-9]{20,}'               # OpenAI
  'ghp_[a-zA-Z0-9]{20,}'              # GitHub PAT
  'sbp_[a-zA-Z0-9]{20,}'              # Supabase
  'eyJ[A-Za-z0-9_-]{20,}\.'           # JWT-Anfang
  'BEGIN [A-Z ]*PRIVATE KEY'          # Private Key

  # Pfade
  '/Users/[a-zA-Z0-9_.-]+/'           # macOS / Linux User
  'C:\\Users\\[a-zA-Z0-9_.-]+\\'      # Windows User
)

# Optional: projekt-spezifische Sperr-Strings (case-insensitive)
blocked_strings=(
  # 'mein-mandant-name'
)

# Whitelist: Substrings, die einen Treffer neutralisieren (RFC-2606 / RFC-6761 reserved).
whitelist_regex='@example\.(com|net|org|invalid)|@test\.invalid|@localhost'

# ---- Skip-Pfade ----
exclude_args=(
  --exclude-dir=node_modules
  --exclude-dir=.next
  --exclude-dir=.git
  --exclude-dir=dist
  --exclude-dir=build
  --exclude-dir=.vercel
  --exclude-dir=coverage
  --exclude-dir=__pycache__
  --exclude-dir=.venv
  --exclude-dir=.idea
  --exclude-dir=.vscode
  --exclude=.privacy-audit-report.txt
  --exclude=privacy-audit.sh
  --exclude=privacy-audit.ps1
)

# Binaere Dateien skippen (grep -I)
findings_count=0
> "${report_file}.tmp"
{
  echo "privacy-audit Report"
  echo "===================="
  echo "Datum: $(date '+%Y-%m-%d %H:%M:%S')"
  echo
} >> "${report_file}.tmp"

# Grep durchlaufen
for pat in "${blocked_patterns[@]}"; do
  while IFS= read -r line; do
    if [[ -n "$line" ]]; then
      echo "PATTERN: ${pat}" >> "${report_file}.tmp"
      echo "${line}" >> "${report_file}.tmp"
      echo >> "${report_file}.tmp"
      findings_count=$((findings_count + 1))
    fi
  done < <(grep -rIEn "${exclude_args[@]}" "$pat" "$repo_root" 2>/dev/null | grep -vE "$whitelist_regex" || true)
done

for s in "${blocked_strings[@]}"; do
  while IFS= read -r line; do
    if [[ -n "$line" ]]; then
      echo "STRING: ${s}" >> "${report_file}.tmp"
      echo "${line}" >> "${report_file}.tmp"
      echo >> "${report_file}.tmp"
      findings_count=$((findings_count + 1))
    fi
  done < <(grep -rIFn "${exclude_args[@]}" "$s" "$repo_root" 2>/dev/null || true)
done

if [[ $findings_count -gt 0 ]]; then
  echo "==> FUND: ${findings_count} Treffer"
  mv "${report_file}.tmp" "$report_file"
  echo "    Report: ${report_file}"
  echo
  head -n 40 "$report_file"
  exit 1
else
  echo "==> 0 Treffer - sauber"
  rm -f "${report_file}.tmp" "$report_file"
  exit 0
fi
