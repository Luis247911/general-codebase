# Getting Started

Vom Klon zum ersten Feature in 10 Minuten.

## Voraussetzungen

- Git
- Claude Code installiert
- Node.js (oder Python, je nach Stack — Default-Annahme im Template ist Node)
- Optional: Supabase-Account und Vercel-Account fuer Default-Stack

## 1. Klonen und Initialisieren

```bash
git clone <DEINE-TEMPLATE-REPO-URL> mein-neues-projekt
cd mein-neues-projekt
```

Init-Skript ausfuehren — ersetzt Platzhalter (`<projekt-name>`, `<YEAR>`, `<COPYRIGHT HOLDER>`) in `CLAUDE.md`, `README.md`, `LICENSE`, `STATUS.md`:

**Windows / PowerShell:**
```powershell
.\scripts\init-project.ps1
```

**macOS / Linux:**
```bash
./scripts/init-project.sh
```

Das Skript fragt interaktiv nach:
- Projektnamen
- Kurzbeschreibung
- Copyright-Holder fuer `LICENSE`

## 2. Optional: Eigenes Git-Repo

```bash
rm -rf .git           # falls Template-History rausfliegen soll
git init
git add .
git commit -m "Initial commit from general-codebase template"
```

## 3. Tech-Stack einrichten

Default ist Next.js + Supabase + Vercel + ShadCN. `src/` ist absichtlich leer — Du entscheidest:

```bash
# Beispiel Next.js
cd src
npx create-next-app@latest .
```

Bei anderem Stack: passe `CLAUDE.md` (Project-Context) und `.mcp.json.example` entsprechend an.

## 4. MCP-Server konfigurieren

```bash
cp .mcp.json.example .mcp.json
```

Editiere `.mcp.json` und ergaenze deine Tokens. **Wichtig:** `.mcp.json` ist in `.gitignore` — nicht commiten. Nur `.mcp.json.example` bleibt im Repo.

## 5. Env-Variablen

```bash
cp .env.example .env.local   # falls .env.example existiert
```

Werte eintragen. `.env.local` ist via `.gitignore` ausgeschlossen.

## 6. Erstes Feature anlegen

In Claude Code:

```
/feature-start hello-world
```

Was passiert:
1. Datei `features/F-001-hello-world.md` wird aus Template angelegt
2. `STATUS.md` bekommt einen Eintrag in der Feature-Tabelle
3. Der `requirements-engineer`-Agent stellt die ersten Klaerungsfragen

Folge dem 6-Rollen-Workflow — Details in [`WORKFLOW.md`](WORKFLOW.md).

## 7. Pre-Commit-Check

Vor dem ersten Push (besonders wichtig bei Public-Repo):

```bash
# Windows
.\scripts\privacy-audit.ps1
# macOS / Linux
./scripts/privacy-audit.sh
```

Erwartung: 0 Treffer. Bei Treffern: Befunde in `.privacy-audit-report.txt` lesen und bereinigen.

## Naechste Schritte

- **Workflow verstehen:** [`WORKFLOW.md`](WORKFLOW.md) — die 6 Rollen im Detail
- **Patterns verstehen:** [`PATTERNS.md`](PATTERNS.md) — Wiki, Memory, STATUS, CLAUDE.md
- **Sicherheit:** [`SECURITY.md`](SECURITY.md) — RLS, Rate-Limiting, .env-Hygiene
- **Eigene Skills schreiben:** [`SKILLS.md`](SKILLS.md) — Skill-Schreibanleitung

## Wenn etwas haengt

```
/claude-doctor
```

Health-Check ueber Skills, Hooks, MCP, Memory und Wiki. Read-only, schlaegt Fixes vor.
