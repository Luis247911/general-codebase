# Patterns — Wiki, Memory, STATUS, CLAUDE.md

Wissensmanagement-Layer des Templates. Diese vier Bausteine entscheiden, ob Claude in zwei Wochen noch versteht, was passiert ist, ohne dass Du es erneut erklaerst.

## CLAUDE.md — Project Context

**Rolle:** Pflicht-Datei pro Projekt. Wird in jeder Claude-Code-Session vor der ersten Aktion gelesen.

**Inhalt:**
- Was das Projekt ist, fuer wen, welche Phase
- Tech-Stack
- Folder-Konventionen
- Workflow-Hinweis
- Output-Protokoll (Anti-Halluzination, Security)
- Verweise auf Wiki, Memory, Decisions

**Pflege:** Bei groesserer Aenderung im Projekt (neue Phase, Stack-Wechsel, neue Rollen) anpassen. Nicht zur Tagebuch-Datei verkommen lassen.

## STATUS.md — Operativer Stand

**Rolle:** Dashboard. "Wo stehe ich, was ist als naechstes dran?"

**Inhalt:**
- Aktiver Modus (discovery / build / qa / maintenance)
- Aktive Features mit Status und naechstem Schritt
- Agent-Rollen mit letztem Einsatz
- Offene Entscheidungen
- Bekannte Risiken

**Pflege:** Beim Session-Start lesen, beim Session-Ende ggf. aktualisieren. Bei Phase-Wechsel eines Features Pflicht.

## Wiki — Persistentes Wissen

**Rolle:** Was nicht in Code gehoert, aber ueber Sessions hinweg gelten soll.

**Struktur:**
- `decisions/` — ADR (Architecture Decision Record). Jede Tech-Wahl, Trade-off, Strategie-Aenderung
- `briefings/` — Recherchen, Marktbeobachtungen, externe Inputs
- `glossary/` — projektspezifische Begriffe (was nicht in `CONTEXT.md` Platz hat)
- `_index.md` — Inhaltsverzeichnis
- `_log.md` — Aenderungs-Protokoll

**Konventionen:**
- Atomare Notizen — eine Seite, ein Konzept
- Wikilinks `[[name]]` zwischen Seiten
- Frontmatter Pflicht (`type`, `status`, `last_updated`, `related`)
- Decisions bekommen ID (`0001`, `0002`, ...)

**Wann Wiki vs. Memory:**
- Wiki: fuer Menschen lesbar, dauerhaft, Versionierung wichtig
- Memory: fuer Claude geladen, dynamischer, kann gepflegt-vergessen werden

## Memory — Claude-Persistenz

**Rolle:** Notizen, die Claude beim Session-Start zur Verfuegung stehen. Formt Verhalten, ohne dass Du es jedes Mal neu erklaerst.

**Vier Typen:**

| Typ | Wofuer |
|---|---|
| **user** | Wer ist der Nutzer, was kann er, was bevorzugt er |
| **feedback** | Korrekturen und bestaetigte Patterns aus frueheren Sessions |
| **project** | Aktueller Stand, der nicht aus Code/Git ableitbar ist |
| **reference** | Wo finde ich was in externen Systemen |

**Was NICHT in Memory:**
- Code-Patterns, Folder-Layout, Architektur — Repo lesen genuegt
- Git-History — `git log` ist authoritativ
- Ephemere Task-Details — bleiben in der Session

**Pflege:**
- Eintraege, die falsch werden, aktualisieren oder loeschen
- Datumsangaben absolut ("2026-03-05"), nicht relativ ("naechste Woche")
- Vor Verwendung kurz pruefen, ob noch aktuell

## Zusammenspiel

```
CLAUDE.md (Pflicht-Read pro Session)
   ↓ verweist auf
STATUS.md (Tagesdashboard)
   ↓ verweist auf
features/F-XXX.md (laufende Feature-Specs)
   ↓ verweist auf
wiki/decisions/, wiki/briefings/ (langlebiges Wissen)
   ↓
memory/ (Claude-spezifische Notizen, laeuft parallel)
```

## Praxis-Beispiel

Du startest eine neue Session:

1. Claude liest `CLAUDE.md` — kennt Projekt-Kontext und Workflow
2. Claude liest `STATUS.md` — sieht aktive Features und Modus
3. Falls aktive Features mit Status `in_progress`: liest die jeweilige Feature-Datei
4. Memory-System laedt Eintraege, die zur Aufgabe passen
5. Du tippst `/feature-start checkout` — `requirements-engineer` wird mit Plan-Modus aktiviert

Ohne diese Schicht: jede Session faengt bei Null an. Mit ihr: jede Session steigt da ein, wo die letzte aufgehoert hat.

## Anti-Patterns

- **Wiki als Tagebuch.** Aenderungs-Log gehoert in `_log.md`, nicht in jede Decision.
- **Memory als Code-Doku.** Wenn die Info im Repo grepbar ist, gehoert sie nicht in Memory.
- **STATUS.md veraltet.** Eine Status-Datei, die seit zwei Wochen nicht aktualisiert wurde, ist schlimmer als keine.
- **Decisions ohne Alternative.** Wenn Optionen A, B, C nicht erwogen wurden, ist es keine Decision, sondern ein Hinweis.

## Weiterfuehrend

- `wiki/README.md` — Wiki-Konventionen im Detail
- `memory/README.md` — Memory-Schema im Detail
- `SKILLS.md` — wie Du eigene Skills schreibst, die diese Strukturen nutzen
