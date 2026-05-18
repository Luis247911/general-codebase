---
name: security-audit
description: Projekt-weiter Security-Pass. Prueft RLS, Rate-Limits, Secrets, Auth-Flows, ungenutzte Permissions. Output als Markdown-Report.
command: true
---

# /security-audit

> Systematischer Security-Pass ueber das gesamte Projekt — nicht feature-gebunden. Findet Konfigurations-Drift, ungenutzte Permissions, RLS-Policies ohne Tests.

## Aufruf

`/security-audit [scope]`

- `[scope]` — optional: `db`, `api`, `frontend`, `env`, `all` (Default: `all`)

## Verhalten

1. **DB-Schicht (wenn scope=db oder all):**
   - Alle Tabellen listen
   - Pro Tabelle pruefen: ist RLS aktiv? Gibt es mindestens 1 Policy? Sind die Policies sinnvoll (Default Deny)?
   - Tabellen ohne RLS-Test markieren
2. **API-Schicht (wenn scope=api oder all):**
   - Alle Routes scannen
   - Pro Route pruefen: Auth-Anforderung dokumentiert? Server-Validation aktiv? Rate-Limit gesetzt wo schreibend?
   - Fehler-Handling: keine Stacktraces im Response
3. **Frontend (wenn scope=frontend oder all):**
   - Build pruefen (falls vorhanden) auf bekannte Secret-Patterns (`SERVICE_ROLE`, `SECRET_KEY`, lange Base64-Strings)
   - `localStorage`/`sessionStorage`-Verwendungen fuer Tokens
   - Hardcoded URLs
4. **Env (wenn scope=env oder all):**
   - `.env*`-Dateien in `.gitignore`?
   - `.env.example` vorhanden und vollstaendig?
   - `.mcp.json` (nicht `.example`) in `.gitignore`?
   - Geheimnisse in Commit-History? (Hinweis: requires `git log` Pruefung)
5. **Report schreiben** als `.security-audit-report.md` (gitignored)

## Output

- Datei `.security-audit-report.md` mit:
  - Datum + Scope
  - Findings nach Schweregrad (Critical / Major / Minor)
  - Pro Finding: Ort, Beschreibung, empfohlener Fix
  - Summary-Statistik
- Im Chat: Kurzfassung mit Critical/Major-Anzahl

## Vorbedingungen

- Repo-Zugriff
- Optional: lokale DB-Connection (fuer Live-Schema-Pruefung)
- Optional: gebauter Frontend-Bundle fuer Secret-Scan

## Beispiel

```
> /security-audit db

[Pruefe DB-Schema ...]
[7 Tabellen gefunden]
[Pruefe RLS pro Tabelle ...]

Report:
- Critical: 0
- Major: 1 — Tabelle `audit_logs` ohne RLS-Policy (sollte: read-only fuer Admins)
- Minor: 2 — `profiles` und `posts` haben Policies, aber keine RLS-Tests

Vollstaendiger Report: .security-audit-report.md
```

## Verwandte Commands / Skills

- `/feature-review` — feature-spezifischer QA-Pass
- `[[webfetch-security]]` — externe-Inhalte-Sicherheit
- `docs/SECURITY.md` — projektweite Defaults
