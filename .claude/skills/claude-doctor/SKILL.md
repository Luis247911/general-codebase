---
name: claude-doctor
description: Health-Check fuer das Claude-Code-Setup des Projekts. Prueft Skills, Hooks, MCP-Config, Memory, Wiki-Konsistenz. Trigger - "/claude-doctor", "doctor", "setup check", "health check", "ist alles okay".
---

# Claude Doctor

> Diagnose-Pass ueber das eigene Projekt-Setup. Findet kaputte Hook-Pfade, ungueltigen YAML-Frontmatter, fehlende Referenzen — bevor sie waehrend einer wichtigen Session aufschlagen.

## Wann nutzen

- Nach groesseren Setup-Aenderungen (neuer Skill, neuer Hook, neue MCP-Anbindung)
- Vor Beginn eines neuen Sprints
- Wenn etwas "komisch" wirkt (Hooks feuern nicht, Skills werden nicht geladen)
- Vor erstem Push eines geklonten Templates auf GitHub

## Kernprinzip

- **Read-only.** Diagnose aendert nichts, schreibt nur Report.
- **Liste statt Stille.** Auch wenn alles gruen ist — gibt den Output mit "OK" zurueck, damit klar ist, dass gepruft wurde.
- **Konkrete Fix-Vorschlaege** bei Treffer, nicht nur "kaputt".

## Workflow

1. **Skills-Verzeichnis pruefen.**
   - Jede `SKILL.md` parsebarer YAML-Frontmatter?
   - `name` Feld vorhanden und kebab-case?
   - `description` Feld vorhanden, nicht leer?
2. **Agents-Verzeichnis pruefen.**
   - Jede `AGENT.md` parsebarer YAML-Frontmatter?
   - Felder `name`, `role`, `phase` gesetzt?
3. **Hooks pruefen.**
   - In `.claude/settings.json` referenzierte Hook-Pfade existieren?
   - Python-Files: Syntax-Check (`python -m py_compile`)?
4. **MCP-Config pruefen.**
   - `.mcp.json.example` parsebar?
   - Env-Variablen-Referenzen (`${VAR}`) konsistent?
5. **Memory + Wiki konsistent?**
   - `memory/MEMORY.md`: alle gelisteten Files existieren?
   - `wiki/_index.md`: alle Wikilinks `[[name]]` zeigen auf existierende Pages?
6. **Feature-Files pruefen.**
   - Jede `features/*.md` ausser Template hat Frontmatter mit `feature_id`?
   - Keine `<!-- replace -->` mehr in Production-Files?
7. **Privacy-Audit** (falls in Public-Repo-Setup).
   - `scripts/privacy-audit.{ps1,sh}` ausfuehren.

## Output-Format

Report nach Sektionen, Status pro Sektion: ok / warn / error.

```
[ok]    Skills: 7 Files, alle Frontmatter valide
[warn]  Agents: 6 Files OK, AGENT-TEMPLATE.md hat leeren `role`
[error] Hooks: settings.json verweist auf hooks/foo.py — Datei fehlt
[ok]    MCP: .mcp.json.example parsebar
[ok]    Memory: 4 Beispiel-Files, Index konsistent
[ok]    Wiki: 3 Wikilinks geprueft, alle Ziele existieren
[ok]    Features: 1 Beispiel-Feature, kein offener Platzhalter
[ok]    Privacy: 0 Treffer
```

Plus Fix-Vorschlaege bei `warn` / `error`.

## Checkliste / Anti-Patterns

**Pruefen vor "fertig":**
- [ ] Alle Files mindestens 1× durchlaufen
- [ ] Konkrete Fix-Vorschlaege bei Treffern
- [ ] Report kurz und scannbar

**Vermeiden:**
- Automatische Fixes — Diagnose berichtet, Fix entscheidet der User
- "Sieht okay aus" ohne Pruefung
- Lange Reports ohne Status-Aggregation
