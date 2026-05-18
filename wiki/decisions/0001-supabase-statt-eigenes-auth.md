---
type: decision
decision_id: 0001
title: Supabase Auth statt eigene Implementierung
status: active
created: 2026-01-15
last_updated: 2026-01-15
related:
  - features/example-auth-feature.md
---

# 0001 — Supabase Auth statt eigene Implementierung

> Beispiel-Decision zum Lesen. Zeigt das ADR-Schema in voll ausgefuellter Form. Beim ersten echten Projekt loeschen oder ueberschreiben.

## Status

`active`

## Context

Wir brauchen Auth fuer F-001 (Login/Signup). Drei Optionen wurden im Architect-Pass erwogen. Entscheidung jetzt, weil F-001 die Datenbasis fuer alle weiteren Features ist.

## Optionen

### Option A — Eigene Implementierung

- **Pro:** maximale Kontrolle, keine externe Abhaengigkeit
- **Contra:** Password-Hashing, Session-Management, Rate-Limit, Reset-Flows — viel Arbeit, hohes Risiko fuer Bugs in sicherheitskritischer Schicht

### Option B — Supabase Auth (gewaehlt)

- **Pro:** Built-In Hashing, Session-Tokens, RLS-Integration; passt zum geplanten Stack
- **Contra:** Abhaengigkeit von Supabase, Vendor-Lock-in fuer Auth-Schema

### Option C — Auth-Provider (Auth0, Clerk, etc.)

- **Pro:** ausgereift, viele Features Out-Of-Box
- **Contra:** weiterer Vendor, Kosten skaliert mit User-Zahl, Integration komplexer als Supabase-built-in

## Entscheidung

**Option B — Supabase Auth.**

## Consequences

- **Positiv:** F-001 in 2 Tagen statt 2 Wochen umsetzbar. RLS-Integration trivial.
- **Negativ / Trade-off:** Bei Wechsel des Backends muessen User-Konten migriert werden. `auth.users`-Schema ist Supabase-spezifisch.
- **Umzukehren?** Migration auf eigenes Auth ist moeglich, geschaetzter Aufwand 1-2 Wochen plus Migration der User-Konten.

## Related

- `features/example-auth-feature.md` — Erste Anwendung dieser Entscheidung
- Supabase Auth Docs (siehe `docs/SECURITY.md`)
