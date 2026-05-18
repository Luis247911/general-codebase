---
name: feature-start
description: Startet ein neues Feature in der Requirements-Phase. Legt features/F-XXX-<slug>.md aus FEATURE-TEMPLATE.md an, aktiviert den Requirements Engineer.
command: true
---

# /feature-start

> Erster Schritt jedes neuen Features. Vergibt Feature-ID, legt Feature-Datei aus dem Template an, startet den Requirements-Engineer-Workflow.

## Aufruf

`/feature-start <kurztitel>`

- `<kurztitel>` — kurzer Slug fuer das Feature (z.B. "checkout-paypal", "profile-edit")

## Verhalten

1. **Naechste Feature-ID ermitteln** durch Lesen aller `features/F-*.md` und Inkrementieren der hoechsten ID
2. **Datei anlegen** als `features/F-NNN-<kurztitel>.md` aus `features/FEATURE-TEMPLATE.md`
3. **Frontmatter ausfuellen**: `feature_id`, `title` (Mensch-fragen falls noetig), `created`, `status: draft`, `phase: planning`, `owner: requirements-engineer`
4. **STATUS.md aktualisieren** — neue Zeile in der Features-Tabelle
5. **Requirements-Engineer aktivieren** — Verweis auf `agents/requirements-engineer/AGENT.md`, Hinweis "Plan-Modus empfohlen"
6. **Erste Klaerungsfrage** an den User stellen: Was ist der User-Outcome? Wer ist die Hauptrolle?

## Output

- Neue Datei `features/F-NNN-<kurztitel>.md` mit befuelltem Frontmatter
- Aktualisierte `STATUS.md`
- Erste Klaerungsfrage im Chat

## Vorbedingungen

- `STATUS.md` und `features/FEATURE-TEMPLATE.md` vorhanden
- Kurztitel ist kebab-case und einzigartig

## Beispiel

```
> /feature-start password-reset

[Anlegen von features/F-003-password-reset.md ...]
[STATUS.md aktualisiert]

Requirements-Engineer aktiviert. Erste Frage:

Was ist der User-Outcome dieses Features?
- (a) User kann sein Passwort selbst zuruecksetzen, ohne Support anzuschreiben
- (b) User bekommt nur einen Hinweis auf E-Mail-Adresse zum Support
- (c) Anderes
```

## Verwandte Commands / Skills

- `/feature-review` — fuer QA-Phase
- `[[feature-orchestrator]]` — fuer Multi-Phasen-Begleitung
