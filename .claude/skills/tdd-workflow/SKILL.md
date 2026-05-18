---
name: tdd-workflow
description: Test-First-Disziplin fuer Code-Aenderungen. Schreibt zuerst den failing Test, dann die Implementierung. Trigger - "tdd", "test first", "schreibe erst den test", "/tdd".
---

# TDD Workflow

> Rot, Gruen, Refactor. Erst der Test, dann die Implementierung. Verhindert "es funktioniert irgendwie" und macht Regressionen sichtbar.

## Wann nutzen

- Neue Funktion / Endpoint / Komponente, deren Verhalten klar spezifizierbar ist
- Bug-Fix mit reproduzierbarer Bedingung — der Test reproduziert den Bug zuerst
- Refactoring, wo bestehendes Verhalten erhalten bleiben muss

Nicht nutzen fuer reine Visual-Tweaks, Doku-Aenderungen oder Throwaway-Spike-Code.

## Kernprinzip

- **Roter Test zuerst.** Ohne Test, der vorher fehlschlaegt, ist die Implementierung nicht verifizierbar.
- **Kleinster Schritt zum Gruenen.** Nicht 5 Tests bauen und dann alle gleichzeitig fixen — pro Iteration ein Test rot → gruen.
- **Refactor erst nach Gruen.** Saubermachen ist erlaubt, wenn alle Tests gruen sind.

## Workflow

1. **Akzeptanzkriterium identifizieren.** Welche pruefbare Aussage soll am Ende stimmen?
2. **Test schreiben.** Public-Interface-Ebene (Endpoint, Komponente, Funktion), nicht innere Privatzustaende.
3. **Lauf bestaetigen — rot.** Test muss fehlschlagen. Wenn er gruen ist, testet er nichts Neues.
4. **Minimal-Implementierung.** Gerade so viel Code, dass der Test gruen wird.
5. **Lauf bestaetigen — gruen.** Test + andere bestehende Tests laufen durch.
6. **Refactor.** Lesbarkeit, Duplikation entfernen — Tests bleiben gruen.
7. **Naechstes Kriterium.** Zurueck zu Schritt 1.

## Checkliste / Anti-Patterns

**Pruefen vor Commit:**
- [ ] Test wurde gesehen als rot, bevor die Implementierung kam
- [ ] Test prueft Verhalten, nicht Implementierungs-Detail
- [ ] Test-Name beschreibt das Akzeptanzkriterium ("should reject signup when email exists")
- [ ] Andere Tests laufen weiter

**Vermeiden:**
- Implementierung schreiben, dann Test "drumherum bauen"
- Mehrere Tests in einem Schritt rot-machen
- Mocks bis zur Bedeutungslosigkeit — Integration-Tests sind oft naeher an der Wahrheit
- Tests, die mit `assertTrue(true)` enden — kein echtes Akzeptanzkriterium

## Beispiel

**Akzeptanzkriterium:** "Login mit falschem Passwort liefert generische Fehlermeldung."

```ts
// 1. Test (rot)
test('login with wrong password returns generic error', async () => {
  const res = await POST('/api/auth/login', {
    email: 'user@example.com',
    password: 'wrong'
  });
  expect(res.status).toBe(401);
  expect(res.body.error).toBe('Invalid credentials');
  expect(res.body.error).not.toMatch(/email|password/i);
});
```

Lauf: rot ✓. Endpoint existiert noch nicht oder gibt anderen Fehler.

```ts
// 2. Minimal-Implementierung
// ... (kleinstmoeglich, um gruen zu werden)
```

Lauf: gruen ✓. Test fuer naechstes Kriterium aufsetzen.

## Verwandte Skills

- `[[verification-loop]]` — nach jeder Aenderung Tests + tatsaechlichen Output pruefen
