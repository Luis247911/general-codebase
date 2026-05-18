# Wiki

Der `wiki/`-Ordner ist die Wissens-Schicht des Projekts. Hier landet alles, was nicht in Code gehoert, aber auch nicht ephemer in einer Session bleiben darf:

- **Decisions** (`decisions/`) — Architecture Decision Records. Jede nicht-triviale Tech-Wahl, Trade-off oder Strategie-Aenderung.
- **Briefings** (`briefings/`) — Recherchen, Marktbeobachtungen, externe Beobachtungen, die Folgearbeit anstossen.
- **Glossary** (`glossary/`) — projektspezifische Begriffsdefinitionen, die ueber `CONTEXT.md` hinausgehen.

## Konventionen

### Atomare Notizen

Eine Seite = ein Konzept. Wenn eine Seite zu lang wird oder zu viele Themen vermengt, splitten.

### Frontmatter-Pflicht

Jede Wiki-Seite startet mit YAML-Frontmatter. Minimal:

```yaml
---
type: decision | briefing | glossary | note
status: proposed | active | superseded | archived
created: YYYY-MM-DD
last_updated: YYYY-MM-DD
related: []        # Liste verlinkter Pages (Wikilinks oder Pfade)
---
```

Decisions haben zusaetzlich `decision_id` (z.B. `0001`, `0002`).

### Wikilinks

Verlinke andere Wiki-Pages mit Obsidian-Style-Syntax: `[[seitenname]]`. Wikilinks ohne Ziel sind ok als Hinweis "Seite kommt spaeter".

### Pflege

- `_index.md` listet alle aktiven Pages — bei neuer Seite eintragen.
- `_log.md` protokolliert Aenderungen — wer hat wann was geaendert + warum.
- Veraltete Decisions auf `status: superseded` setzen, nicht loeschen.

## Was NICHT ins Wiki

- Code (gehoert in `src/`)
- Feature-Specs (gehoeren in `features/`)
- Memory fuer Claude (gehoert in `memory/`)
- Geheimnisse (gehoeren in `.env`, nicht ins Repo)
