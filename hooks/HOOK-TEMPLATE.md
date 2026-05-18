# Hooks — Template und Konventionen

Hooks sind Skripte, die bei Claude-Code-Events ausgeloest werden. Registriert in `.claude/settings.json` unter dem Key `hooks`. Diese Datei dokumentiert die sechs Event-Phasen und liefert Schreib-Konventionen.

## Phasen-Uebersicht

| Phase | Wann ausgeloest | Blockierbar | Typische Verwendung |
|---|---|---|---|
| **PreToolUse** | Bevor Claude ein Tool aufruft | **Ja** (Exit 2 blockiert) | Sicherheits-Checks, URL-Allowlist, Permission-Gates |
| **PreCompact** | Bevor der Context komprimiert wird | Nein | State-Backup, kritische Notizen sichern |
| **SessionStart** | Bei Session-Beginn | Nein | Kontext laden, Status anzeigen, Briefing |
| **PostToolUse** | Nach jedem Tool-Aufruf | Nein | Output-Quarantaene, Lint, Quality-Gate |
| **Stop** | Pro Response-Ende | Nein | Format-Check, Type-Check, Logging |
| **SessionEnd** | Bei Session-Ende | Nein | Cleanup, Persist, Summary |

## Convention

- Hook-Files leben in `hooks/`, eine Datei pro Hook
- Im Repo als `.example.py` / `.example.sh` einchecken — Aktivierung durch Umbenennen + Settings-Eintrag
- Stdlib-only, falls moeglich (kein `pip install` als Hook-Voraussetzung)
- Idempotent: Hook kann mehrfach laufen ohne Schaden
- Schnell: Timeout sollte 10 Sek nicht ueberschreiten
- Stille im Erfolgsfall — Output nur bei Warn oder Fehler

## Input / Output (Hook-API)

Hooks lesen JSON von `stdin`, schreiben JSON oder Text auf `stdout`/`stderr`.

**Input** (Beispiel `PreToolUse`):
```json
{
  "tool_name": "WebFetch",
  "tool_input": { "url": "https://example.com" },
  "session_id": "...",
  "transcript_path": "..."
}
```

**Output**:
- Exit-Code 0: alles ok, Tool darf laufen
- Exit-Code 2 (nur `PreToolUse`): Tool wird blockiert, `stderr` wird als Begruendung angezeigt
- JSON-Output mit `additionalContext`-Feld: dem Context wird Text hinzugefuegt

## Registrierung in `.claude/settings.json`

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "WebFetch",
        "hooks": [
          {
            "type": "command",
            "command": "python hooks/pretool-security-guard.py",
            "timeout": 10
          }
        ]
      }
    ],
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "python hooks/session-bootstrap.py",
            "timeout": 5
          }
        ]
      }
    ]
  }
}
```

`matcher` ist Tool-Name oder Regex (z.B. `WebFetch|WebSearch`).

## Anti-Patterns

- Lange Hooks (>10 Sek Laufzeit) — User-Frustration
- Hooks, die andere Hooks aufrufen — Debugging-Hoelle
- `PreToolUse` ohne klares Abbruch-Kriterium — blockiert dauernd grundlos
- Geheime Tokens im Hook-Code statt in Env-Variablen
- Hook-Output, der wie Tool-Output aussieht — Claude kann verwirrt werden

## Beispiele in diesem Repo

- `session-bootstrap.example.py` — laedt STATUS.md beim Session-Start, gibt Kurz-Briefing
- `pretool-security-guard.example.py` — blockiert WebFetch auf nicht-erlaubte Domains, scannt URL auf PII
