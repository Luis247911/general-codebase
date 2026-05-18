---
name: example-tests-must-be-integration
description: Tests muessen Integration sein, keine Mocks — Grund frueheres Migrations-Inzident
metadata:
  type: feedback
---

Integration-Tests gegen eine echte Test-Datenbank, keine Mocks der Datenbank-Schicht.

**Warum:** In einem frueheren Sprint sind Mock-basierte Tests gruen geblieben, obwohl eine Migration auf Production einen Index gebrochen hat. Mocks bilden die Schema-Realitaet nicht ab.

**Anwendung:** Bei jedem Test, der DB-Interaktion involviert, einen lokalen Postgres in Docker verwenden (siehe `docs/SECURITY.md` Sektion Test-Setup). Mocks nur fuer externe HTTP-Calls.
