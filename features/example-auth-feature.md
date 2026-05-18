---
feature_id: F-001
title: E-Mail/Passwort-Login mit Rate-Limit
status: deployed
owner: devops-engineer
phase: deployment
created: 2026-01-15
deployed_url: https://example-app.vercel.app
related_decisions:
  - wiki/decisions/0001-supabase-statt-eigenes-auth.md
---

# F-001 — E-Mail/Passwort-Login mit Rate-Limit

> Beispiel-Feature zum Lesen. Zeigt, wie eine vollstaendig durchgelaufene Feature-Datei aussieht — vom Requirements-Spec bis zum Deployment-Status. Ersetze oder loesche beim ersten echten Feature.

## 1. User Stories

- Als Besucher moechte ich mich mit E-Mail und Passwort registrieren, damit ich Daten anlegen kann.
- Als angemeldeter Nutzer moechte ich mich mit denselben Daten wieder einloggen.
- Als angemeldeter Nutzer moechte ich mich abmelden und meine Session beenden.

## 2. Akzeptanzkriterien

- [x] Registrierungs-Formular mit E-Mail, Passwort, Passwort-Wiederholung
- [x] Passwort-Mindeststaerke (10 Zeichen, mind. 1 Ziffer)
- [x] Login-Formular mit E-Mail und Passwort
- [x] Logout-Button im Header bei aktiver Session
- [x] Nach Login Weiterleitung auf `/dashboard`
- [x] Falsche Credentials zeigen generische Fehlermeldung (keine User-Enumeration)
- [x] Rate-Limit: max 5 Login-Versuche / 15 Min / IP

## 3. Edge Cases

- E-Mail bereits registriert — Fehlermeldung "Diese E-Mail ist nicht verfuegbar" (generisch, keine Bestaetigung)
- Schwaches Passwort — Inline-Validierung mit konkretem Hinweis
- Abgelaufene Session — automatische Weiterleitung auf Login, kurze Info-Banner
- Rate-Limit erreicht — Fehlermeldung mit Wartezeit-Hinweis
- Browser ohne Cookies — Login-Versuch zeigt Error mit Hinweis "Cookies erforderlich"

---

## 4. Technisches Design  *(Solution Architect)*

### Datenmodell

Nutzt Supabase-Auth-Built-In-Tabellen (`auth.users`). Eigene Tabelle:

```sql
CREATE TABLE profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name text,
  created_at timestamptz DEFAULT now()
);
```

### RLS-Anforderungen

- `profiles` — SELECT: alle authentifizierten User koennen ihr eigenes Profil lesen
- `profiles` — INSERT: nur eigene Zeile, `auth.uid() = id`
- `profiles` — UPDATE: nur eigene Zeile, `auth.uid() = id`
- `profiles` — DELETE: blockiert (Profil bleibt mit User-Account)

### API-Endpoints

| Methode | Pfad | Auth | Request | Response |
|---|---|---|---|---|
| POST | `/api/auth/signup` | nein | `{email, password}` | `{user}` oder `{error}` |
| POST | `/api/auth/login` | nein | `{email, password}` | `{session}` oder `{error}` |
| POST | `/api/auth/logout` | erforderlich | — | `{ok}` |

### Komponenten-Struktur

- `LoginForm` — neu
- `SignupForm` — neu
- `PasswordStrengthIndicator` — neu, in beiden Formularen
- `Header` — bestehend, Logout-Button neu darin

### Rate-Limit

- `/api/auth/login` — 5 Versuche / 15 Min / IP, gespeichert in Redis-aequivalentem Store
- `/api/auth/signup` — 3 Versuche / Stunde / IP

## 5. Implementierungsreihenfolge

1. Backend Developer — `profiles`-Tabelle + RLS-Policies + API-Endpoints + Rate-Limit
2. Frontend Developer — `LoginForm`, `SignupForm`, Auth-Context, Header-Update
3. QA Engineer — Pruefung
4. DevOps Engineer — Env-Vars in Vercel, Deploy, Smoke-Test

---

## 6. Backend-Notizen  *(Backend Developer)*

### Tabellen / Migrationen
- `migrations/0001_profiles.sql` — `profiles`-Tabelle mit RLS aktiv
- Trigger `on_auth_user_created` legt automatisch leeres Profil an

### RLS-Policies (aktiv)
- `profiles_select_own` — SELECT, `auth.uid() = id`
- `profiles_insert_own` — INSERT, `auth.uid() = id`
- `profiles_update_own` — UPDATE, `auth.uid() = id`

### API-Implementation
- `src/app/api/auth/signup/route.ts` — Zod-Schema fuer Request, Supabase Admin Client
- `src/app/api/auth/login/route.ts` — Zod-Schema, generische Fehlermeldungen
- `src/app/api/auth/logout/route.ts` — Supabase Session destroy

### Rate-Limit
- `src/lib/rate-limit.ts` — In-Memory + Redis-Fallback (Upstash)
- Konfiguration in `src/lib/rate-limit-config.ts`

### Tests
- `tests/rls/profiles.test.ts` — User B kann User-A-Profile nicht lesen/aendern
- `tests/api/auth.test.ts` — Rate-Limit triggert bei 6. Versuch

---

## 7. Frontend-Notizen  *(Frontend Developer)*

### Neue Komponenten
- `src/components/auth/LoginForm.tsx`
- `src/components/auth/SignupForm.tsx`
- `src/components/auth/PasswordStrengthIndicator.tsx`

### Wiederverwendete Komponenten
- `src/components/ui/Button` (ShadCN)
- `src/components/ui/Input` (ShadCN)
- `src/components/Header.tsx` — um Logout-Button erweitert

### Routen
- `src/app/login/page.tsx`
- `src/app/signup/page.tsx`
- `src/app/dashboard/page.tsx` (geschuetzt)

### Externe Libs
- `@supabase/auth-helpers-nextjs` v0.10.x — MIT
- `zod` v3.x — MIT (Schema-Validation)

### States gehandhabt
- [x] Loading
- [x] Error
- [x] Empty (nicht relevant fuer Auth)
- [x] Auth-Required

---

## 8. QA Test Report  *(QA Engineer)*

**Pruefdatum:** 2026-01-23
**Tester:** qa-engineer
**Build:** main @ a1b2c3d

### Akzeptanzkriterien

- [x] Registrierungs-Formular — bestanden
- [x] Passwort-Mindeststaerke — bestanden
- [x] Login-Formular — bestanden
- [x] Logout-Button — bestanden
- [x] Weiterleitung nach Login — bestanden
- [x] Generische Fehlermeldung — bestanden
- [x] Rate-Limit — bestanden

### Edge Cases

| Edge Case | Erwartet | Tatsaechlich | Status |
|---|---|---|---|
| E-Mail bereits registriert | generische Meldung | "Diese E-Mail ist nicht verfuegbar" | ok |
| Schwaches Passwort | Inline-Validation | Indikator zeigt rot, Submit blockiert | ok |
| Abgelaufene Session | Weiterleitung + Info | korrekt | ok |
| Rate-Limit erreicht | Wartezeit-Hinweis | korrekt | ok |
| Cookies deaktiviert | Error mit Hinweis | korrekt | ok |

### Security-Checks

- [x] RLS — User B versuchte SELECT auf User-A-Profil: blockiert (0 Rows)
- [x] Rate-Limit — 6. Login-Versuch geblockt mit 429-Status und User-sichtbarer Meldung
- [x] Keine Secrets im Bundle — `grep SUPABASE_SERVICE_ROLE` im Bundle: keine Treffer
- [x] Auth-Flows komplett

### Responsivitaet

- [x] Mobile (375 px) — Forms korrekt, Header passt
- [x] Tablet (768 px)
- [x] Desktop (1280 px)

### Bug-Liste

Keine Critical/Major-Bugs. Cosmetic-Hinweise:

| ID | Schweregrad | Beschreibung | Reproduktion | Owner |
|---|---|---|---|---|
| B-1 | Cosmetic | Passwort-Indikator-Farbe etwas dunkel | Login-Page, Passwort tippen | frontend (spaeter) |

---

## 9. Deployment-Status  *(DevOps Engineer)*

**Deploy-Datum:** 2026-01-24
**Production-URL:** https://example-app.vercel.app
**Branch / Commit:** main @ a1b2c3d

### Env-Vars hinzugefuegt/geaendert
- `NEXT_PUBLIC_SUPABASE_URL` — gesetzt
- `NEXT_PUBLIC_SUPABASE_ANON_KEY` — gesetzt
- `SUPABASE_SERVICE_ROLE_KEY` — gesetzt (Server-Only)
- `UPSTASH_REDIS_REST_URL` + `UPSTASH_REDIS_REST_TOKEN` — gesetzt

### Smoke-Test in Production
- [x] Happy-Path: Signup → Login → Dashboard
- [x] Logout funktioniert
- [x] Redirect-URLs in Supabase-Auth-Settings ergaenzt: production URL
- [x] Logs ersten 5 Min: keine 500er

### Rollback-Pfad
- Vercel-Dashboard → Deployments → vorigen Deploy als "Promote to Production"
- DB-Migration NICHT rueckgaengig (additive only)

---

## Annahmen / Offene Fragen

- Annahme: E-Mail-Verifikation wird in F-002 als separates Feature umgesetzt
- Offen: Passwort-Reset-Flow (Folge-Feature)

## Verwandte Decisions

- `wiki/decisions/0001-supabase-statt-eigenes-auth.md` — Wahl der Auth-Loesung mit Begruendung
