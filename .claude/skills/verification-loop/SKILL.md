---
name: verification-loop
description: Nach jeder Aenderung Tests + tatsaechlichen Output pruefen und iterieren statt weiterzucoden. Trigger - "verification loop", "verify and iterate", "lauf die tests", "smoke check", "/verification-loop".
---

# Verification Loop

> Nicht "geschrieben, also fertig" — sondern "geschrieben, getestet, beobachtet, iteriert". Schliesst die haeufigste Fehlerquelle: Annahme statt Beobachtung.

## Wann nutzen

- Nach jeder Code-Aenderung — auch wenn sie "trivial" wirkt
- Vor jedem Handoff zwischen Agent-Rollen
- Wenn ein Test gruen wurde — pruefen, ob er das Richtige testet
- Bei UI-Aenderungen — Test-Suite reicht nicht, Browser-Verhalten muss gesichtet werden

## Kernprinzip

- **Tatsaechlicher Output schlaegt erwarteter Output.** Erst beobachten, dann beurteilen.
- **Iteration ist nicht Scheitern.** Wenn der erste Lauf nicht passt, ist das Information, kein Defekt.
- **Maximal 3 Iterationen ohne Strategie-Wechsel.** Wenn drei Versuche dasselbe Symptom zeigen, liegt das Problem woanders — Diagnose-Modus statt Versuchs-Modus.

## Workflow

1. **Aenderung commit-bereit machen.** Code + Tests stehen.
2. **Tests laufen.** Befehl, der lokal die relevanten Tests ausfuehrt. Erwartung: gruen.
3. **Tatsaechliches Verhalten pruefen.**
   - Backend: Endpoint mit `curl` oder Test-Client aufrufen, Response sehen.
   - Frontend: Browser oeffnen, Aktion durchklicken, Verhalten beobachten.
   - Migration: gegen lokale DB ausfuehren, `SELECT` auf veraenderte Spalten.
4. **Vergleichen.** Tatsaechlich vs. erwartet. Bei Abweichung: ist das Akzeptanzkriterium erfuellt?
5. **Bei Abweichung iterieren.**
   - Iteration 1-3: Aenderung anpassen, zurueck zu Schritt 2.
   - Nach Iteration 3: Annahme infrage stellen ("Vielleicht teste ich das falsche?"), Diagnose-Skill aktivieren.

## Checkliste / Anti-Patterns

**Pruefen vor "fertig":**
- [ ] Test-Suite gruen lokal
- [ ] Tatsaechliches Verhalten beobachtet (Browser, curl, DB)
- [ ] Akzeptanzkriterium erfuellt (nicht "Test gruen", sondern "User-Story funktioniert")
- [ ] Edge Case mind. 1× durchgeklickt

**Vermeiden:**
- "Compiliert, also funktioniert es"
- Tests aus laufen, weil "sie irrelevant scheinen"
- Mehr als 3 Iterationen ohne Strategie-Wechsel
- Browser-Konsole ignorieren — Errors dort sind oft die echten Bugs

## Beispiel

**Aenderung:** Neuer `/api/auth/signup`-Endpoint mit Zod-Validation.

```bash
# 1. Tests
npm test -- auth/signup
# → 3 passed, 0 failed ✓

# 2. Tatsaechliches Verhalten
curl -X POST http://localhost:3000/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com", "password": "short"}'
# → {"error":"Password must be at least 10 characters"} ✓

# 3. Edge Case: bereits existierende E-Mail
curl ... (mit existierender E-Mail)
# → 500 Internal Server Error  ✗  unerwartet!

# Iteration 1: Fehlerbehandlung im Endpoint fixen
# → curl-Wiederholung gibt 409 mit generischer Meldung ✓
```

## Verwandte Skills

- `[[tdd-workflow]]` — Tests zuerst schreiben
- `[[prompt-optimizer]]` — wenn die Anforderung selbst noch unklar ist
