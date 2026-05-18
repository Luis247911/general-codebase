---
name: prompt-optimizer
description: Schaerft vage Prompts in praezise Aufgaben. Trigger - "/prompt-optimizer", "schaerfer formulieren", "optimiere meinen prompt", vor groesseren Multi-Agent-Laeufen.
---

# Prompt Optimizer

> Verwandelt eine vage Anfrage in eine umsetzbare Aufgabe — mit klarem Ziel, sichtbaren Annahmen und definierter Stop-Bedingung.

## Wann nutzen

Wenn ein Prompt kurz, mehrdeutig oder ohne Aktion-Verb ist. Typische Beispiele:

- "kannst du mal X anschauen"
- "verbessere das"
- "wie machen wir das"

Ohne Optimizer rate ich, was gemeint war — mit Optimizer kommt ein Pass mit drei Schaerfungen heraus.

## Kernprinzip

- **Annahmen offenlegen, dann fortfahren.** Default ist nicht "stop und frage", sondern "schreibe Annahmen sichtbar und arbeite weiter".
- **Rueckfrage nur bei kritischer Mehrdeutigkeit.** Wenn ein Wechsel der Interpretation das Ergebnis komplett aendert.
- **Output ist immer ein optimierter Prompt** — nicht die Loesung selbst.

## Workflow

1. **Klassifizieren.** Was fehlt? Aktion-Verb, Subjekt, Erfolgskriterium, Scope-Grenze.
2. **Annahmen formulieren.** Pro fehlendem Slot eine konkrete Annahme treffen — sichtbar als Liste.
3. **Schaerfung schreiben.** Re-Prompt mit den Annahmen explizit drin.
4. **Stop-Bedingung definieren.** Was muss geliefert sein, damit "fertig" stimmt?
5. **Frage stellen (optional).** Nur wenn eine der Annahmen so unsicher ist, dass falsche Wahl > 30 min Arbeit kostet.

## Checkliste / Anti-Patterns

**Pruefen vor Abschluss:**
- [ ] Aktion-Verb klar (analysieren / bauen / pruefen / vergleichen)
- [ ] Subjekt benannt (welche Datei, welcher Code, welches Feature)
- [ ] Erfolgskriterium nennt einen messbaren Zustand
- [ ] Annahmen explizit

**Vermeiden:**
- Rueckfragen-Stuerme ("ich brauche erst X, Y, Z, A, B, C ...")
- Annahmen verstecken im Prompt
- Optimieren, ohne den optimierten Prompt zurueckzugeben

## Beispiel

**Input:**
> "kannst du mal die auth schicker machen"

**Output (optimierter Prompt):**
> Analysiere `src/components/auth/LoginForm.tsx` und schlage drei UX-Verbesserungen vor.
>
> **Annahmen:**
> - "schicker" heisst UX, nicht visuelles Redesign.
> - Aenderungen sollen Akzeptanzkriterien aus F-001 (siehe `features/example-auth-feature.md`) nicht brechen.
> - Stop-Bedingung: drei priorisierte Vorschlaege mit Aufwand-Schaetzung, kein Code.
