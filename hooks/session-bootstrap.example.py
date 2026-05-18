#!/usr/bin/env python3
"""
session-bootstrap.example.py
============================

SessionStart-Hook fuer Claude Code.

Bei Session-Start:
- Liest STATUS.md (falls vorhanden)
- Liest aktive features/*.md mit Status in_progress / qa
- Gibt eine Kurz-Zusammenfassung als additionalContext zurueck

Aktivierung:
1. Umbenennen zu session-bootstrap.py (das .example-Suffix entfernen)
2. In .claude/settings.json registrieren:

   {
     "hooks": {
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

3. Bei Bedarf Pfade unten anpassen.

Stdlib-only. Kein pip install noetig.
"""

import json
import os
import re
import sys
from pathlib import Path

# Pfad zum Projekt-Root — relativ zur Hook-Datei
PROJECT_ROOT = Path(__file__).resolve().parent.parent


def read_optional(path: Path, max_chars: int = 2000) -> str:
    """Liest eine Datei, kuerzt auf max_chars, gibt leer bei Fehler."""
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
        if len(text) > max_chars:
            return text[:max_chars] + "\n[... gekuerzt]"
        return text
    except (FileNotFoundError, PermissionError):
        return ""


def active_features() -> list[str]:
    """Findet features/*.md mit status: in_progress | qa im Frontmatter."""
    features_dir = PROJECT_ROOT / "features"
    if not features_dir.is_dir():
        return []
    active: list[str] = []
    for f in features_dir.glob("*.md"):
        if f.name.startswith("FEATURE-TEMPLATE"):
            continue
        text = read_optional(f, max_chars=800)
        m = re.search(r"^status:\s*(\S+)", text, re.MULTILINE)
        if m and m.group(1).lower() in ("in_progress", "qa"):
            title_match = re.search(r"^title:\s*(.+)", text, re.MULTILINE)
            title = title_match.group(1).strip() if title_match else f.stem
            active.append(f"- `{f.name}` — {title} (status: {m.group(1)})")
    return active


def build_context() -> str:
    """Erstellt den Briefing-Text."""
    parts: list[str] = []
    parts.append("### Session-Bootstrap")

    status = read_optional(PROJECT_ROOT / "STATUS.md", max_chars=1500)
    if status:
        parts.append("\n**STATUS.md (Auszug):**\n")
        parts.append(status)

    features = active_features()
    if features:
        parts.append("\n**Aktive Features:**")
        parts.extend(features)
    else:
        parts.append("\n**Aktive Features:** keine.")

    return "\n".join(parts)


def main() -> int:
    """Liest stdin (Hook-Input), schreibt JSON-Output mit additionalContext."""
    try:
        _ = sys.stdin.read()  # Hook-Input ignorieren, nur ausloesen genuegt
    except Exception:
        pass

    context = build_context()
    output = {"additionalContext": context}
    print(json.dumps(output, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
