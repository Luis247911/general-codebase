---
name: feature-review
description: Startet die QA-Phase fuer ein Feature. Aktiviert den QA-Engineer-Workflow gegen die Akzeptanzkriterien in der Feature-Datei.
command: true
---

# /feature-review

> QA-Pass auf ein Feature. Geht die Akzeptanzkriterien systematisch durch, prueft Edge Cases, Security-Defaults und Responsivitaet.

## Aufruf

`/feature-review <feature-id>`

- `<feature-id>` — z.B. `F-001`, `F-002` — verweist auf `features/F-NNN-<slug>.md`

## Verhalten

1. **Feature-Datei laden** und Sektionen 1–7 lesen
2. **Pruefen, ob Vorbedingungen erfuellt sind** — Backend (Sektion 6) und Frontend (Sektion 7) muessen befuellt sein
3. **QA-Engineer-Agent aktivieren** mit Verweis auf `agents/qa-engineer/AGENT.md`
4. **Strukturierten QA-Pass starten**:
   - Akzeptanzkriterien durchgehen (jede Zeile aus Sektion 2)
   - Edge Cases reproduzieren (Sektion 3)
   - Security-Checks (RLS-Test, Rate-Limit-Test, Bundle-Secret-Scan)
   - Responsivitaet auf 3 Viewport-Groessen
5. **Sektion 8 (QA Test Report)** befuellen mit Status pro Pruefung und Bug-Liste
6. **Bei 0 Critical/Major-Bugs** Hinweis: bereit fuer DevOps. Bei Bugs Hinweis: zurueck an entsprechenden Agent.

## Output

- Sektion 8 in der Feature-Datei vollstaendig befuellt
- `STATUS.md` aktualisiert (Status auf `qa` oder zurueck auf `in_progress`)
- Im Chat: zusammenfassendes Pruefergebnis mit Bug-Liste

## Vorbedingungen

- Feature existiert
- Sektionen 1–7 sind befuellt
- Lokaler Build laeuft (Backend + Frontend)
- Test-Accounts vorhanden, falls Multi-Rollen-Test noetig

## Beispiel

```
> /feature-review F-002

[Feature-Datei geladen]
[Pruefe Akzeptanzkriterien ...]
[Pruefe Edge Cases ...]
[Security-Checks ...]

QA Report fertig:
- 7/7 Akzeptanzkriterien bestanden
- 5/5 Edge Cases ok
- Security: RLS aktiv, Rate-Limit triggert korrekt
- Bugs: 0 Critical, 0 Major, 1 Cosmetic (siehe Sektion 8)

→ Bereit fuer DevOps-Engineer
```

## Verwandte Commands / Skills

- `/feature-start` — fuer neue Features
- `/security-audit` — fuer projekt-weiten Security-Pass
