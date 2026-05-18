# Skills schreiben

Skills sind wiederverwendbare Verfahren unter `.claude/skills/<name>/SKILL.md`. Sie helfen Claude, wiederkehrende Aufgaben konsistent zu loesen — Diagnose, TDD, Security-Checks, Output-Quality-Gates.

## Frontmatter (minimal)

```yaml
---
name: skill-name
description: Ein Satz, was der Skill loest, plus 2-3 Trigger-Beispiele
---
```

Optional: `disable-model-invocation: true` — falls der Skill nur via Slash-Command, nie automatisch aktiviert werden soll.

**Bewusst minimal.** Keine Author-Felder, keine Versionierung, keine Dependencies. Wenn doch noetig: einzeln ergaenzen statt vorab vollstopfen.

## Body — 5 Sektionen

Bewaehrtes Aufbau-Pattern:

### 1. Wann nutzen

Welches Problem rechtfertigt diesen Skill? Wer aktiviert ihn? Wann NICHT nutzen?

### 2. Kernprinzip

Eins bis drei Leitgedanken, die diesen Skill von einem generischen Versuch unterscheiden. Je Prinzip ein Satz.

### 3. Workflow

Schrittfolge oder Entscheidungsbaum. Konkret, durchlaufbar, mit Erwartung pro Schritt.

### 4. Checkliste / Anti-Patterns

Was muss vor Abschluss gepruefte sein? Was vermeiden? Beides als Bullet-Listen.

### 5. Beispiel

Ein konkretes Szenario. Input → Workflow → Output. Macht den Skill greifbar.

## Laengen-Ziele

- **Action-Skills:** 500-800 Worte. Ausreichend Detail, aber nicht Buch.
- **Meta-Skills** (z.B. "Compact-Vorschlag", "Handoff-Hinweis"): <300 Worte.
- **Pattern-Skills** (TDD, Security-Baseline): koennen Richtung 1000 Worte gehen, wenn die Schritt-Detail-Tiefe es rechtfertigt.

Skills mit ueber 1500 Worten sind ein Symptom — entweder vermengen sie zwei Themen oder verlieren sich in Beispielen.

## Trigger-Doku

In der `description` Trigger nennen:

- Slash-Command: `/skill-name`
- Natuerlichsprachliche Phrasen: "diagnose das", "test first"
- Voraussetzungen: "vor jedem WebFetch", "nach Phase-Wechsel"

Max 3-4 Trigger pro Skill — mehr verwirrt das Routing.

## Anti-Patterns beim Schreiben

- **Vage Anwendungs-Beschreibung:** "Dieser Skill hilft mit Code-Qualitaet." → Konkret: "Findet Mocks in Tests, die nicht reproduzieren, was Production tut."
- **Workflow ohne Erwartung pro Schritt:** "1. Schreibe Test, 2. Schreibe Code, 3. Fertig" → Mit Erwartung: "1. Test schreiben, Lauf bestaetigen rot, 2. Minimal-Code, Lauf bestaetigen gruen, 3. Refactor, Lauf bleibt gruen."
- **Beispiel weglassen:** ohne Beispiel bleibt der Skill abstrakt.
- **Mehrere Themen in einem Skill:** "diagnose-and-fix-and-test" — splitten in 3 Skills.
- **Frontmatter mit Yaml-Bibel:** 10 Felder, 8 davon leer. Minimum genuegt.

## Skill-Interdependenzen

Wenn ein Skill einen anderen voraussetzt, das in der Sektion "Verwandte Skills" am Ende erwaehnen:

```markdown
## Verwandte Skills

- `[[tdd-workflow]]` — Test-First als Pflicht-Vorbedingung
- `[[verification-loop]]` — nach jeder Aenderung
```

Wikilinks (`[[name]]`) — wenn der verwiesene Skill noch nicht existiert, markiert der Link das als "TODO".

## Skill-Discovery

Skills werden ueber:

- Slash-Commands (`/skill-name`)
- `description`-Match (Claude erkennt Trigger-Phrasen im User-Prompt)
- Explizites Laden in CLAUDE.md (`"Lade Skill X vor Aktion Y"`)

Die `description` ist die Discovery-Schicht — sie muss praezise Trigger nennen, sonst wird der Skill nie aufgerufen.

## Test eines Skills

Vor "fertig":

1. Lies ihn als Fremder — verstehst Du in 60 Sek, wofuer er ist?
2. Wuerde der Workflow Dich durchs Problem fuehren, ohne im Detail haengen zu bleiben?
3. Wuerden die Anti-Patterns Dich vor klassischen Fehlern bewahren?
4. Trigger-Phrasen praezise genug, dass der Skill bei richtigem Anlass geladen wird?

## Verwandte Doku

- `[[PATTERNS]]` — wie Skills mit Wiki, Memory, STATUS zusammenspielen
- `.claude/skills/_TEMPLATE/SKILL.md` — leere Vorlage
- `.claude/skills/*/SKILL.md` — Beispiele im Default-Set
