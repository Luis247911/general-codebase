#!/usr/bin/env python3
"""
pretool-security-guard.example.py
==================================

PreToolUse-Hook fuer WebFetch und WebSearch.

Vor jedem externen Call:
- URL gegen Domain-Allowlist pruefen
- URL gegen PII-/Secret-Patterns pruefen
- Bei Treffer: Tool-Aufruf blockieren (Exit 2)
- Begruendung auf stderr

Aktivierung:
1. Umbenennen zu pretool-security-guard.py
2. In .claude/settings.json registrieren:

   {
     "hooks": {
       "PreToolUse": [
         {
           "matcher": "WebFetch|WebSearch",
           "hooks": [
             {
               "type": "command",
               "command": "python hooks/pretool-security-guard.py",
               "timeout": 10
             }
           ]
         }
       ]
     }
   }

3. Allowlist + PII-Patterns unten projekt-spezifisch anpassen.

Stdlib-only. Kein pip install noetig.
"""

import json
import re
import sys
from urllib.parse import urlparse

# ---------------------------------------------------------------------------
# KONFIG — projektspezifisch anpassen
# ---------------------------------------------------------------------------

# Domains, die ohne Rueckfrage fetch-berechtigt sind.
ALLOWED_DOMAINS = {
    # Tech-Doku
    "docs.anthropic.com",
    "claude.com",
    "developer.mozilla.org",
    "nodejs.org",
    "python.org",
    "supabase.com",
    # Code
    "github.com",
    "raw.githubusercontent.com",
    "pypi.org",
    "npmjs.com",
    # Wissenschaft / Standards
    "arxiv.org",
    "doi.org",
    "wikipedia.org",
}

# Suffix-Match: alle Subdomains von z.B. "vercel.app" sind dann auch erlaubt
ALLOWED_DOMAIN_SUFFIXES = {
    ".vercel.app",  # Anpassen falls Projekt anders deployed
}

# PII / Secret-Patterns, die NIE in URL-Parametern auftauchen duerfen.
# Diese Liste muss projektspezifisch ergaenzt werden — Beispiele neutral.
PII_PATTERNS = [
    r"@\w+\.(com|de|org|net|io)",     # E-Mail-Adresse in URL
    r"AKIA[0-9A-Z]{16}",              # AWS Access Key
    r"sk-[a-zA-Z0-9]{20,}",           # OpenAI-Style Token
    r"sbp_[a-zA-Z0-9]{20,}",          # Supabase-Style Token
    r"ghp_[a-zA-Z0-9]{20,}",          # GitHub Personal Token
    r"eyJ[A-Za-z0-9_-]{20,}\.",       # JWT-Anfang
]

# ---------------------------------------------------------------------------
# LOGIK
# ---------------------------------------------------------------------------


def is_domain_allowed(hostname: str) -> bool:
    if hostname in ALLOWED_DOMAINS:
        return True
    return any(hostname.endswith(suf) for suf in ALLOWED_DOMAIN_SUFFIXES)


def find_pii(url: str) -> str | None:
    for pat in PII_PATTERNS:
        m = re.search(pat, url)
        if m:
            return m.group(0)
    return None


def deny(reason: str) -> int:
    print(f"BLOCKED by pretool-security-guard: {reason}", file=sys.stderr)
    return 2  # PreToolUse: Exit 2 blockiert den Tool-Aufruf


def main() -> int:
    try:
        raw = sys.stdin.read()
        data = json.loads(raw) if raw.strip() else {}
    except json.JSONDecodeError:
        print("WARN: invalid hook input", file=sys.stderr)
        return 0  # Im Zweifel durchlassen — Hook ist nicht selbst der Schutz

    tool_input = data.get("tool_input", {})
    url = tool_input.get("url") or tool_input.get("query")

    if not url:
        return 0  # Kein URL-Argument — nichts zu pruefen

    # Bei WebSearch: URL ist eigentlich ein Query-String. Nur PII-Check.
    if data.get("tool_name") == "WebSearch":
        hit = find_pii(url)
        if hit:
            return deny(f"PII/Secret in search query: {hit[:8]}...")
        return 0

    # WebFetch: vollstaendige URL pruefen
    parsed = urlparse(url)
    if not parsed.hostname:
        return deny("URL hat keinen Hostname")

    if not is_domain_allowed(parsed.hostname):
        return deny(
            f"Domain '{parsed.hostname}' nicht auf Allowlist. "
            f"Falls bewusst, ergaenze hooks/pretool-security-guard.py."
        )

    hit = find_pii(url)
    if hit:
        return deny(f"PII/Secret in URL: {hit[:8]}...")

    return 0  # alles okay


if __name__ == "__main__":
    sys.exit(main())
