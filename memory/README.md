# Memory

Persistente Notizen fuer Claude ueber Sessions hinweg. Anders als `wiki/` ist Memory fuer **Claude-Konsum** gedacht — wird beim Session-Start oder bei Bedarf geladen, formt Claudes Verhalten und Wissen ueber das Projekt.

## 4 Typen

| Typ | Inhalt | Beispiel |
|---|---|---|
| **user** | Rolle, Vorlieben, Wissensstand des Hauptnutzers | "Nutzer ist Senior-Backend-Dev, neu in React" |
| **feedback** | Korrekturen und Bestaetigungen aus vergangenen Sessions | "Tests muessen Integration sein, keine Mocks — Grund: Bug X 2025" |
| **project** | Projekt-State, der nicht aus Code/Git ableitbar ist | "Merge-Freeze ab 2026-03-05, Mobile-Release-Cut" |
| **reference** | Wo finde ich was in externen Systemen | "Bugs werden in Linear-Projekt INGEST getrackt" |

## Was NICHT in Memory

- Code-Patterns, Architektur, Folder-Layout — koennen aus dem Repo gelesen werden
- Git-Historie — `git log` ist authoritativ
- Debug-Recipes — Fix steckt im Code, Begruendung im Commit
- Ephemere Task-Details — bleiben in der aktuellen Session

Wenn Du unsicher bist: Memory ist fuer Erkenntnisse, die ueber Code und Git hinausreichen.

## Schema

### `MEMORY.md` (Index)

Eine Datei, ein Hinweis pro Zeile. Max ~200 Zeilen (alles dahinter wird beim Laden gekuerzt).

```
## Feedback
- [Kurztitel](feedback-slug.md) — 1-Zeilen-Hook

## Project
- [Kurztitel](project-slug.md) — 1-Zeilen-Hook

## User
- [Kurztitel](user-slug.md) — 1-Zeilen-Hook

## Reference
- [Kurztitel](reference-slug.md) — 1-Zeilen-Hook
```

### Atomare Memory-Datei

Jeder Eintrag in `MEMORY.md` zeigt auf eine eigene Datei mit Frontmatter:

```yaml
---
name: kebab-case-slug
description: One line for relevance matching
metadata:
  type: feedback   # user | feedback | project | reference
---

Body: Inhalt der Notiz. Bei feedback/project: lead mit Regel/Fact, dann **Warum:** und **Anwendung:** Zeilen.
```

## Pflege

- Eintraege, die sich als falsch herausstellen: aktualisieren oder loeschen, nicht stehen lassen
- Vor Verwendung aus Memory: kurz pruefen, ob noch aktuell (siehe `docs/PATTERNS.md`)
- Datumsangaben absolut, nicht "naechste Woche" — "2026-03-05"

## Beispiele

Siehe `examples/`-Ordner — je 1 Datei pro Typ als Schreibvorlage.
