---
feature_id: F-XXX
title: Kurzer Feature-Titel
status: draft
owner: requirements-engineer
phase: planning
created: YYYY-MM-DD
deployed_url:
related_decisions: []
---

# F-XXX — Feature-Titel

> Ein Satz: Was tut dieses Feature und fuer wen?

## 1. User Stories

<!-- Format: "Als <Rolle> moechte ich <Aktion>, damit <Nutzen>." -->

- Als `<Rolle>` moechte ich `<Aktion>`, damit `<Nutzen>`.
- Als `<Rolle>` moechte ich `<Aktion>`, damit `<Nutzen>`.

## 2. Akzeptanzkriterien

<!-- Pruefbare Checklist. QA-Engineer markiert spaeter [x] oder [ ]. -->

- [ ] `<Pruefbares Kriterium 1>`
- [ ] `<Pruefbares Kriterium 2>`
- [ ] `<Pruefbares Kriterium 3>`

## 3. Edge Cases

<!-- Was darf NICHT passieren? Welche Sonderfaelle muss das Feature abfangen? -->

- `<Edge Case 1>` — erwartetes Verhalten: `<...>`
- `<Edge Case 2>` — erwartetes Verhalten: `<...>`

---

## 4. Technisches Design  *(Solution Architect)*

### Datenmodell

<!-- Tabellen, Spalten, Beziehungen, Indizes -->

```sql
-- Beispiel
CREATE TABLE <name> (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ...
);
```

### RLS-Anforderungen

- Tabelle `<name>` — Policy `<beschreibung>` (lesen / schreiben / aendern / loeschen, je Rolle)

### API-Endpoints

| Methode | Pfad | Auth | Request | Response |
|---|---|---|---|---|
| GET | `/api/<...>` | erforderlich | — | `{...}` |
| POST | `/api/<...>` | erforderlich | `{...}` | `{...}` |

### Komponenten-Struktur

- `<KomponentenName>` — Zweck, Wiederverwendung Ja/Nein, Eltern-Komponente

### Rate-Limit

- Endpoint `<...>` — `<X Aktionen / Y Zeit>` pro User

## 5. Implementierungsreihenfolge

<!-- Verbindliche Reihenfolge. Begruendung wenn nicht Standard (Backend → Frontend). -->

1. Backend Developer — Tabellen, RLS, API
2. Frontend Developer — UI auf bestehende API
3. QA Engineer — Pruefung
4. DevOps Engineer — Deployment

---

## 6. Backend-Notizen  *(Backend Developer)*

### Tabellen / Migrationen
<!-- Welche Tabellen wurden angelegt/geaendert? Pfad zur Migration? -->

### RLS-Policies (aktiv)
<!-- Pro Tabelle: welche Policy, welche Rolle, welche Aktion. -->

### API-Implementation
<!-- Datei-Pfade, Validation-Schema, Fehler-Codes -->

### Rate-Limit
<!-- Konfiguration, wo wird gespeichert -->

### Tests
<!-- Mind. 1 RLS-Test pro Policy. Pfade zur Test-Datei. -->

---

## 7. Frontend-Notizen  *(Frontend Developer)*

### Neue Komponenten
<!-- Pfad, Name, Wiederverwendung -->

### Wiederverwendete Komponenten
<!-- Pfade -->

### Routen
<!-- Pfad, Datei -->

### Externe Libs
<!-- Name, Version, Lizenz, Begruendung -->

### States gehandhabt
- [ ] Loading
- [ ] Error
- [ ] Empty
- [ ] Auth-Required

---

## 8. QA Test Report  *(QA Engineer)*

**Pruefdatum:** YYYY-MM-DD
**Tester:** `<agent oder mensch>`
**Build:** `<branch/commit>`

### Akzeptanzkriterien

<!-- Spiegel von Sektion 2, mit Status -->

- [ ] `<Kriterium 1>` — Ergebnis: bestanden / nicht-bestanden
- [ ] `<Kriterium 2>` — Ergebnis: ...

### Edge Cases

| Edge Case | Erwartet | Tatsaechlich | Status |
|---|---|---|---|
| ... | ... | ... | ok / bug |

### Security-Checks

- [ ] RLS — Test mit User B versucht User-A-Daten zu lesen/aendern: blockiert
- [ ] Rate-Limit — `<X+1>` Aktionen in `<Y>`: korrekt geblockt mit User-Feedback
- [ ] Keine Secrets im Frontend-Bundle (grep im build)
- [ ] Auth-Flows: Login, Logout, Session-Refresh, fehlende Session

### Responsivitaet

- [ ] Mobile (375 px Breite)
- [ ] Tablet (768 px)
- [ ] Desktop (1280 px)

### Bug-Liste

| ID | Schweregrad | Beschreibung | Reproduktion | Owner |
|---|---|---|---|---|
| B-1 | Critical / Major / Minor / Cosmetic | ... | Schritt 1, 2, 3 | backend / frontend |

---

## 9. Deployment-Status  *(DevOps Engineer)*

**Deploy-Datum:** YYYY-MM-DD
**Production-URL:** `<https://...>`
**Branch / Commit:** `<...>`

### Env-Vars hinzugefuegt/geaendert
- `<VAR_NAME>` — Wert in Plattform-UI gesetzt: Ja

### Smoke-Test in Production
- [ ] Happy-Path durchgeklickt
- [ ] Auth-Flow funktioniert
- [ ] Redirect-URLs korrekt
- [ ] Logs in den ersten 5 Min nach Deploy: keine Fehler

### Rollback-Pfad
<!-- Welcher Befehl/Knopf? -->

---

## Annahmen / Offene Fragen

<!-- Was wurde angenommen, weil nicht endgueltig geklaert? Was muss vor Release noch entschieden werden? -->

## Verwandte Decisions

- `wiki/decisions/<adr-name>.md` — `<kurzer Bezug>`
