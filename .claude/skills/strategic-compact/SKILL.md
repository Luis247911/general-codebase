---
name: strategic-compact
description: Schlaegt Manual-Compaction an sinnvollen Stellen vor, damit Context durch Task-Phasen erhalten bleibt statt willkuerlich von Auto-Compaction zerteilt zu werden. Trigger - "strategic compact", "/compact-jetzt", lange Multi-Step-Sessions.
---

# Strategic Compact

> Auto-Compaction faellt oft mitten in einen Gedanken. Strategic Compact heisst: an logischen Schnittstellen bewusst zusammenfassen — bevor das Tool es fuer dich macht.

## Wann nutzen

- Nach Abschluss einer Phase (z.B. Requirements fertig, vor Architekt-Phase)
- Nach groesserem Refactor, bevor das naechste Feature startet
- Wenn Context-Auslastung ueber 60% steigt
- Vor Wechsel der Agent-Rolle, wenn dieselbe Session weiterlaeuft

Nicht nutzen, wenn der naechste Schritt unmittelbar bevorsteht (Mid-Refactor).

## Kernprinzip

- **Bewusst zusammenfassen ist besser als zwangs-zusammengefasst werden.**
- **Was fuer den naechsten Schritt zaehlt, bleibt; Rest geht.**
- **Skip explizit, wenn unguenstig.** Wenn ein Compact mitten in einem Gedanken kommen wuerde, sag das und vertage.

## Workflow

1. **Phase-Ende erkennen.** Letzte Aktion war ein abgeschlossener logischer Block?
2. **Was bleibt relevant?**
   - Aktive Datei-Pfade
   - Offene Entscheidungen
   - User-Intentionen, die ueber diesen Schritt hinaus gelten
3. **Was kann weg?**
   - Detail-Ausgaben von Tool-Calls
   - Diskussionen, die zu Decisions fuehrten (Decisions stehen jetzt in `wiki/decisions/`)
   - Failed-Attempts, deren Erkenntnis in der Loesung steckt
4. **Compact ausloesen** (User-Manual oder Tool-spezifischer Befehl).
5. **Nach Compact** kurz pruefen: ist der Faden noch da? Sonst Pointer-Datei lesen.

## Checkliste / Anti-Patterns

**Pruefen vor Compact:**
- [ ] Phase-Ergebnis ist in einem File festgehalten (Feature-MD, Decision-ADR, etc.)
- [ ] User-Intention fuer naechsten Schritt klar
- [ ] Keine offene Iteration mittendrin

**Vermeiden:**
- Compact mitten in einer Werkzeug-Kette
- Compact unmittelbar vor User-Antwort, die Detail-Context braucht
- Sich auf Auto-Compact verlassen — der entscheidet ohne Kontext

## Beispiel

**Situation:** Requirements fuer F-003 sind fertig, Architect-Phase steht an, Context-Auslastung 65%.

**Compact-Vorschlag:**

> Phase 1 fuer F-003 abgeschlossen — Specs in `features/F-003-checkout.md` festgehalten. Bevor Solution Architect uebernimmt: manueller Compact sinnvoll, um Diskussion ueber User-Story-Wording rauszunehmen. Kern-Erkenntnisse stehen in der Feature-Datei.

Nach Compact: nur Feature-Datei + STATUS.md im Context, Architect-Phase kann frisch starten.
