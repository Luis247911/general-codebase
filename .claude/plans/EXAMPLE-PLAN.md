# Beispiel-Plan — Plan-Mode-Vorlage

Beispiel-Plan-Datei fuer den Plan-Modus von Claude Code. Bleibt im Repo als Lese-Vorlage. Echte Plaene werden vom Plan-Modus automatisch unter `.claude/plans/<slug>.md` abgelegt und sind via `.gitignore` ausgeschlossen.

## Context

Eine kurze Beschreibung, warum dieser Plan existiert. Was ist das Problem, das geloest werden soll? Welche Vorbedingungen sind klar? Was ist der gewuenschte Outcome?

## Optionen

Wenn mehrere Wege ernsthaft erwogen wurden, kurz auflisten — sonst weglassen.

## Plan

Konkrete Schritte. Pro Schritt:

1. **Schritt 1: Kurztitel.** Was passiert? Welche Dateien? Welche Vorbedingung?
2. **Schritt 2: Kurztitel.** ...
3. **Schritt 3: Kurztitel.** ...

## Kritische Dateien

Datei-Pfade, die im Plan beruehrt werden. Wer den Plan ausfuehrt, sollte sie kennen.

- `src/...` — ...
- `features/F-XXX-...` — ...
- `wiki/decisions/...` — ...

## Verification

Wie wird gepruefte, dass der Plan funktioniert hat?

- Tests laufen gruen
- Manueller Smoke-Test
- Akzeptanzkriterien-Check
- Privacy-Audit (bei Public-Repo-Aenderungen)

## Open Items

Was bleibt offen, was muss spaeter geklaert werden?

## Risiken

Was kann schiefgehen? Wie mitigiert?
