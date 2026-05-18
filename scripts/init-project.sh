#!/usr/bin/env bash
# init-project.sh
# ============================
# Idempotenter Init-Skript fuer das general-codebase Template.
# Ersetzt Platzhalter in CLAUDE.md, README.md, LICENSE, STATUS.md.
# Kann mehrfach laufen.

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo
echo "==> general-codebase init"
echo "    Dieses Skript ersetzt Platzhalter in CLAUDE.md, README.md, LICENSE, STATUS.md."
echo "    Werte koennen jederzeit nachtraeglich von Hand korrigiert werden."
echo

# ---- Interaktive Eingaben ----
read -rp "Projektname (kurz, z.B. 'mein-projekt'): " project_name
if [[ -z "${project_name}" ]]; then
  echo "Abbruch: kein Projektname angegeben." >&2
  exit 1
fi

read -rp "Eine Zeile Beschreibung (was tut das Projekt?): " project_description
if [[ -z "${project_description}" ]]; then
  project_description="Beschreibung folgt"
fi

read -rp "Copyright-Holder fuer LICENSE (Name oder Organisation): " copyright_holder
if [[ -z "${copyright_holder}" ]]; then
  echo "Abbruch: kein Copyright-Holder." >&2
  exit 1
fi

year="$(date +%Y)"
today="$(date +%Y-%m-%d)"

echo
echo "    Projektname:    ${project_name}"
echo "    Beschreibung:   ${project_description}"
echo "    Copyright:      (c) ${year} ${copyright_holder}"
echo "    Datum:          ${today}"
echo
read -rp "Mit diesen Werten fortfahren? (j/N): " confirm
if [[ ! "${confirm}" =~ ^[jJyY] ]]; then
  echo "Abgebrochen."
  exit 0
fi

# ---- Replace-Funktion (Python statt sed, damit Sonderzeichen sauber bleiben) ----
update_file() {
  local file="$1"
  if [[ ! -f "${file}" ]]; then
    printf "    [skip] %s nicht gefunden\n" "${file}"
    return 0
  fi
  python3 - "$file" "$project_name" "$project_description" "$year" "$copyright_holder" "$today" <<'PY'
import sys, pathlib

path, project_name, project_description, year, copyright_holder, today = sys.argv[1:7]
p = pathlib.Path(path)
text = p.read_text(encoding="utf-8")
original = text
replacements = {
    "<projekt-name>": project_name,
    "<beschreibung>": project_description,
    "<YEAR>": year,
    "<COPYRIGHT HOLDER>": copyright_holder,
    "<YYYY-MM-DD>": today,
}
for k, v in replacements.items():
    text = text.replace(k, v)

if text != original:
    p.write_text(text, encoding="utf-8")
    print(f"    [ok]   {path}")
else:
    print(f"    [keep] {path} (keine Platzhalter mehr)")
PY
}

echo
echo "==> Ersetze Platzhalter ..."

update_file "${repo_root}/LICENSE"
update_file "${repo_root}/README.md"
update_file "${repo_root}/CLAUDE.md"
update_file "${repo_root}/STATUS.md"

echo
echo "==> Naechste Schritte"
echo "    1. .env.example -> .env.local kopieren und Werte eintragen"
echo "    2. .mcp.json.example -> .mcp.json kopieren und Tokens setzen (nicht commiten!)"
echo "    3. src/ befuellen (z.B. 'cd src && npx create-next-app@latest .')"
echo "    4. Erstes Feature: in Claude Code '/feature-start <kurztitel>'"
echo
echo "    Vor dem ersten Push: ./scripts/privacy-audit.sh"
echo
