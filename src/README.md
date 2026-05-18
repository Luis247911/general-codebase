# src/

Hier kommt der Anwendungs-Code rein.

## Default-Annahme

Das Template gibt keinen Tech-Stack vor. Die Empfehlung im Workflow ist **Next.js + Supabase + Vercel + ShadCN**, aber Du entscheidest beim ersten Setup.

## Setup-Beispiel: Next.js

```bash
cd src
npx create-next-app@latest .
# Fragen beantworten — TypeScript ja, App Router ja, Tailwind ja
```

## Setup-Beispiel: Anderes

- **Remix:** `npx create-remix@latest .`
- **SvelteKit:** `npm create svelte@latest .`
- **Python (FastAPI):** `mkdir api && cd api && python -m venv .venv && pip install fastapi uvicorn`
- **Go:** `go mod init <projekt>`

## Nach dem Setup

- Passe `CLAUDE.md` an — Sektion `Project Context > Tech-Stack` aktualisieren
- `.mcp.json.example` ggf. ueberarbeiten (z.B. Supabase raus, wenn anderes Backend)
- `docs/SECURITY.md` Stack-spezifisch ergaenzen (z.B. Frontend-Build-Path fuer Secret-Scan)

## Ordner-Konventionen

Frei waehlbar pro Stack. Empfehlung: bestehende Konventionen des Stacks halten, nicht neu erfinden.
