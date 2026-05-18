---
name: example-merge-freeze
description: Merge-Freeze ab 2026-03-05 wegen Mobile-Release-Cut
metadata:
  type: project
---

Merge-Freeze auf `main` ab 2026-03-05 fuer 5 Tage — Mobile-Team schneidet einen Release-Branch.

**Warum:** Mobile-Native-App folgt einer separaten Release-Cadence (App-Store-Review). Wenn `main` waehrend des Cut bewegt wird, koennen Bugs in der Mobile-Version landen, die das Web-Team gar nicht kennt.

**Anwendung:** Vor jedem Merge nach `main` zwischen 2026-03-05 und 2026-03-10 ruecksprechen mit Mobile-Lead. Hotfixes ueber `hotfix/`-Branch + Cherry-Pick, nicht ueber `main`.
