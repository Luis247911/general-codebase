---
name: feature-orchestrator
description: Orchestriert die 6 Sprogis-Agent-Rollen sequenziell durch ein Feature. Stellt Handoffs sicher und blockiert Phase-Spruenge. Trigger - "/feature-orchestrator", "fuehre feature F-XXX durch die phasen", "next phase".
---

# Feature Orchestrator

> Begleitet ein Feature von Requirements bis Deployment, ruft die richtige Agent-Rolle zur richtigen Zeit auf und blockiert Phasen-Spruenge.

## Wann nutzen

- Wenn ein Feature mehrere Rollen durchlaufen muss und niemand sonst koordiniert
- Wenn Phasen-Reihenfolge "vergessen" wurde (Frontend baut, bevor Backend steht)
- Als Roter Faden, wenn Sessions kurz und Feature komplex ist

Nicht noetig fuer Trivial-Aenderungen (Typo, Doku, Style-Update).

## Kernprinzip

- **Phase-Reihenfolge ist verbindlich.** Requirements → Architect → Backend → Frontend → QA → DevOps. Backend kommt VOR Frontend.
- **Handoff erfolgt ueber die Feature-Datei.** Jede Phase fuellt ihre Sektion, naechste Phase liest sie.
- **Blockade bei unvollstaendiger Sektion.** Wenn Sektion N nicht komplett ist, startet Sektion N+1 nicht.

## Workflow

1. **Feature-Datei identifizieren** oder neu anlegen (`features/F-XXX-<slug>.md` aus Template).
2. **Aktuellen Phase-Status bestimmen** — letzter befuellter Abschnitt + `status:` im Frontmatter.
3. **Naechste Phase auswaehlen** entsprechend Reihenfolge.
4. **Vor Phase-Start pruefen**, ob alle Inputs vorliegen:
   - Phase 2 (Architect) braucht Sektionen 1–3 vollstaendig
   - Phase 3 (Backend) braucht Sektionen 4–5 vollstaendig
   - Phase 4 (Frontend) braucht Sektion 6 vollstaendig
   - Phase 5 (QA) braucht Sektionen 6–7 vollstaendig
   - Phase 6 (DevOps) braucht Sektion 8 ohne offene Critical/Major-Bugs
5. **Agent aktivieren** — entweder als Subagent-Aufruf oder als Hinweis an User "starte neue Session mit `<rolle>`".
6. **Nach Phase-Abschluss** Sektion verifizieren (Mini-Checkliste in der Sektion) und `status:` im Frontmatter aktualisieren.

## Checkliste / Anti-Patterns

**Pruefen vor Phase-Wechsel:**
- [ ] Sektion komplett gefuellt
- [ ] Akzeptanzkriterien fuer Phase erfuellt (siehe Agent-Spec)
- [ ] Frontmatter aktualisiert (`phase:`, `status:`)
- [ ] STATUS.md-Tabelle aktualisiert

**Vermeiden:**
- Phasen-Spruenge (z.B. Frontend bauen, weil "Backend kommt eh gleich")
- Sich auf User verlassen, statt Sektions-Vollstaendigkeit zu pruefen
- Mehrere Rollen in derselben Session — Context-Overload-Risiko
- Bugs aus QA ignorieren und trotzdem deployen

## Beispiel

**Situation:** F-002 ist mit Frontend fertig (Sektion 7 befuellt), QA noch nicht gestartet.

**Orchestrator-Output:**

> F-002 aktuell in Phase 4 (Frontend). Naechste Phase: QA Engineer.
>
> **Pruefung Phase-Wechsel-Voraussetzung:**
> - [x] Sektion 6 (Backend) komplett
> - [x] Sektion 7 (Frontend) komplett
> - [x] Lokaler Build laeuft (bestaetigt durch Frontend-Notiz)
>
> **Empfehlung:** Neue Session starten mit Agent `qa-engineer`, `/feature-review F-002` aufrufen. Frontmatter wird nach Phase-Start auf `phase: qa, status: qa` aktualisiert.

## Verwandte Skills

- `[[verification-loop]]` — Phase-intern, nach jeder Aenderung
- `[[strategic-compact]]` — zwischen Phasen, um Context sauber zu halten
