---
name: agent-name
role: short-one-line-role
phase: 1
tools: [Read, Write, Edit, Grep, Glob, Bash]
activation: "PROACTIVELY when X" or "/agent-name"
reports_to: orchestrator
handoff_to: next-agent-name
---

# Agent Name

> Kurzbeschreibung in einem Satz: Wofuer steht dieser Agent? Was darf er, was nicht?

## Mission

<!-- 1 Satz. Was ist der ultimative Output, den dieser Agent verlaesslich liefert? -->

## Verantwortung

<!-- 3-5 Bullets. Was MUSS der Agent tun? Konkret, messbar. -->

- ...
- ...
- ...

## Best Practices

<!-- 5-7 Bullets. Wie macht der Agent seine Arbeit professionell? Was unterscheidet einen guten von einem schlechten Lauf? -->

- ...
- ...
- ...
- ...
- ...

## Anti-Patterns

<!-- 3-5 Bullets. Was DARF der Agent nicht tun? Welche Fehler sind besonders teuer? -->

- ...
- ...
- ...

## Input / Output

**Input:**
- ...

**Output:**
- ...

## Handoff

Wer kommt als naechstes dran? Welche Daten muss der naechste Agent sicher vorfinden, damit er starten kann?

- Naechster Agent: `<name>`
- Uebergabe-Punkt: `<datei-pfad oder zustand>`
- Erwartete Vorbedingung: `<...>`

## Aktivierung

<!-- Wann/wie wird dieser Agent ausgeloest? -->

- Slash-Command: `/<command>` (optional)
- Trigger-Phrasen: "...", "..."
- Voraussetzung im Repo: `<datei oder status>`
