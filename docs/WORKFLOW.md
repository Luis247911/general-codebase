# Workflow — Die 6 Rollen

Jedes Feature laeuft durch sechs Phasen. Pro Phase eine Claude-Session, eine Agent-Rolle, ein Sektion-Update in der Feature-Datei.

## Warum 6 Rollen

- **Context-Overload vermeiden.** Eine Session, die zugleich Requirements klaert, Tabellen anlegt und UI baut, vergisst die Akzeptanzkriterien aus dem Anfang.
- **Best Practices pro Bereich.** Jede Rolle bringt eigene Disziplin mit (RLS-first, Edge-Cases-fokussiert, Deploy-sicher).
- **Klare Handoffs.** Die Feature-Datei ist die Schnittstelle — wer eine Phase abschliesst, hinterlaesst dort einen lesbaren Stand fuer die naechste Rolle.

## Reihenfolge

```
Requirements → Architect → Backend → Frontend → QA → DevOps
     1            2           3          4        5      6
```

**Warum Backend vor Frontend:**
- Datenstruktur und RLS-Policies muessen stehen, bevor das UI darauf zugreift
- Frontend gegen API-Mocks zu bauen, fuehrt zu Drift, wenn die echte API anders aussieht
- Sicherheits-Lecks entstehen oft, wenn UI annimmt, was die DB erlaubt

## Phase-Verantwortungen

| # | Rolle | Hauptaufgabe | Output in Feature-Datei |
|---|---|---|---|
| 1 | Requirements Engineer | User Stories, Akzeptanzkriterien, Edge Cases | Sektionen 1-3 |
| 2 | Solution Architect | DB-Schema, API-Design, Komponenten-Plan, Reihenfolge | Sektionen 4-5 |
| 3 | Backend Developer | Tabellen, RLS, API-Routes, Rate-Limit, Server-Validation | Sektion 6 |
| 4 | Frontend Developer | UI-Komponenten, Form-Validation, States | Sektion 7 |
| 5 | QA Engineer | Akzeptanzkriterien pruefen, Edge Cases, Security | Sektion 8 |
| 6 | DevOps Engineer | Env-Vars, Deploy, Production-URL, Smoke-Test | Sektion 9 |

Detail-Specs pro Rolle: `agents/<rolle>/AGENT.md`.

## Session-Disziplin

- **Eine Session pro Phase.** Nach Abschluss kompacten oder neue Session.
- **Vor Start lesen:** `CLAUDE.md`, `STATUS.md`, die Feature-Datei, das eigene `agents/<rolle>/AGENT.md`.
- **Nach Abschluss schreiben:** Sektion in der Feature-Datei + Frontmatter-Update (`phase:`, `status:`) + `STATUS.md`-Eintrag.

## Plan-Modus nutzen

Phasen 1 und 2 (Requirements, Architect) profitieren stark vom Plan-Modus von Claude Code:

- Im Plan-Modus werden Tools auf Read-Only eingeschraenkt
- Annahmen und Plan werden explizit gemacht, bevor Code entsteht
- Risiko von "zuviel schreiben, zu wenig denken" sinkt

## Handoff zwischen Phasen

Jede Sektion endet mit einer Handoff-Notiz. Der naechste Agent liest:

- Was wurde entschieden?
- Was sind die Eingaben fuer mich?
- Wo gibt es offene Fragen?

Beispiel-Handoff vom Architect zum Backend:

```markdown
## Handoff an Backend Developer

**Eingaben:**
- Datenmodell in Sektion 4 (Tabellen `profiles`, `posts`)
- RLS-Anforderungen: profiles own-only, posts read-public/write-own
- API-Endpoints: /api/posts (GET, POST, PATCH, DELETE)
- Rate-Limit: 10 posts/h pro User

**Offene Punkte:**
- Soll DELETE auf Posts soft-delete oder hard-delete sein? → Entscheidung in `wiki/decisions/0003-...` festhalten
```

## Wenn ein Bug zurueckkommt

QA findet einen Critical/Major-Bug:

1. Feature-Status zurueck auf `in_progress`
2. Bug in Sektion 8 dokumentiert mit Reproduktions-Pfad
3. Backend- oder Frontend-Agent (je nach Schicht) wird wieder aktiviert
4. Nach Fix: QA wiederholt die Pruefung gegen die Akzeptanzkriterien

## Wann Phasen ueberspringen

Manche Aenderungen brauchen nicht alle 6 Phasen:

- **Typo-Fix in UI:** Frontend + QA reichen, kein Requirements, kein Backend, kein Architect
- **Migrations-Nachzieher:** Backend + QA reichen
- **Doku-Aenderung:** keine Phase, einfach committen

Wenn unsicher: Standard-Reihenfolge — sie schadet selten, sie schuetzt oft.
