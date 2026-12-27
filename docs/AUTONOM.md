# Autonome Läufe

Eine Routine in der Cloud arbeitet Aufgaben ab, die der Nutzer dafür freigegeben hat, und
legt jede als eigenen Branch mit Entwurfs-PR ab. Getestet und gemergt wird später, gesammelt,
vom Nutzer. Entscheidung und Begründung: [DECISIONS.md](DECISIONS.md), 2026-10-14.

Diese Datei ist die Anleitung für den Lauf. Die Routine bekommt nur einen kurzen Prompt
(unten), der hierher verweist — so ist das Vorgehen versioniert und lässt sich ändern, ohne
die Routine anzufassen.

## Welche Aufgaben

Nur offene Einträge in [TASKS.md](TASKS.md), die **`[auto]`** tragen, z. B.:

```
- [ ] [auto] **Minimap oder Kompasspfeil zum Shop.** …
```

Die Markierung setzt **ausschließlich der Nutzer**. Wer sie setzt, sagt damit: Das darf ohne
Rückfrage gebaut werden, ich schaue es mir hinterher an. Nie eine Aufgabe anfassen, die kein
`[auto]` trägt — auch keine, die „offensichtlich passt".

Übersprungen wird eine `[auto]`-Aufgabe, wenn es zu ihr schon einen offenen PR mit
`[auto]` im Titel gibt. Sie liegt dann beim Nutzer zum Testen.

## Ablauf

0. **Gibt es überhaupt etwas zu tun?** Die Routine läuft nach Zeitplan, auch wenn nichts
   freigegeben ist. Deshalb zuerst und **ohne CLAUDE.md oder main.gd zu lesen**:
   ```bash
   grep -n '^\s*- \[ \] \[auto\]' docs/TASKS.md
   gh api 'repos/devNoobsEXE/that.sucks_dev/pulls?state=open&per_page=100' -q '.[].title' | grep '^\[auto\]'
   ```
   Bleibt nach Abzug der Aufgaben mit offenem PR nichts übrig: **sofort aufhören**, kein
   Bericht. Ein leerer Lauf soll fast nichts kosten.
1. **Schalter an:** `touch .claude/autonom.aktiv`. Erst damit greift der Hook
   `tools/limit-sperre.sh`, der die Grenzen durchsetzt.
2. **Stand prüfen:** `bash tools/limit-stand.sh`.
   - `HART` → gleich zu Schritt 6, nur der Bericht.
   - `UNBEKANNT` → in diesem Lauf **höchstens eine** Aufgabe. Ohne Zahlen weiß niemand, wie
     viel noch übrig ist; eine Aufgabe ist das kleinste Risiko.
   - `WEITER` → bis zu **drei** Aufgaben, solange der Stand `WEITER` bleibt.
3. **Agenten nachsehen** (Arbeitsregel 8). Lässt sich der `umsetzer` nicht starten:
   **nicht selbst umsetzen**, sondern genau das in den Bericht schreiben und aufhören.
4. **Je Aufgabe:**
   1. Branch aus dem aktuellen `main`: `git fetch origin main && git checkout -B claude/auto-<kurzname> origin/main`
   2. `umsetzer` starten. Auftrag: die Aufgabe **im Wortlaut** aus TASKS.md, der Branchname,
      und der Satz „Autonomer Lauf, siehe Abschnitt *Im autonomen Lauf* deiner Anleitung."
   3. Kommt eine Rückfrage statt Code zurück: nicht raten. Branch verwerfen, die Frage
      in den Bericht. Hat er committet, gilt der Rest dieses Schritts.
   4. Selbst nachprüfen, nicht nur dem Agenten glauben:
      `bash tools/godot.sh --headless --check-only --script scripts/main.gd` und
      `timeout 60 bash tools/godot.sh --headless --quit-after 300`.
      Scheitert eins davon, kommt das an den **Anfang** der PR-Beschreibung.
   5. `git push -u origin claude/auto-<kurzname>`
   6. Entwurfs-PR anlegen (GraphQL ist in Cloud-Sitzungen gesperrt, also REST):
      ```bash
      gh api repos/devNoobsEXE/that.sucks_dev/pulls -f base=main -f head=claude/auto-<kurzname> \
         -F draft=true -f title="[auto] <Aufgabe kurz>" -f body="$(cat pr.md)"
      ```
      Beschreibung, in dieser Reihenfolge: die Aufgabe im Wortlaut · was gebaut wurde und
      **welche Entscheidungen dabei fielen** (das wäre sonst der Plan, auf dessen OK
      Arbeitsregel 1 wartet) · was ungeprüft ist (alles Optische) · worauf beim Spielen zu
      achten ist · neu Aufgefallenes.
   7. `bash tools/limit-stand.sh` — nur bei `WEITER` die nächste Aufgabe.
5. **Testsammlung:** `bash tools/auto-testsammlung.sh`. Endet es ohne Fehler:
   `git push --force origin claude/auto-testsammlung`. Der Branch ist ein Wegwerf-Branch,
   der bei jedem Lauf neu entsteht — deshalb ist `--force` hier richtig und nur hier.
6. **Bericht** als Kommentar an das Issue „Autonome Läufe — Berichte" (fehlt es, anlegen):
   ```bash
   nr=$(gh api 'repos/devNoobsEXE/that.sucks_dev/issues?state=open&per_page=100' \
        -q '.[] | select(.title=="Autonome Läufe — Berichte") | .number' | head -n1)
   [ -z "$nr" ] && nr=$(gh api repos/devNoobsEXE/that.sucks_dev/issues \
        -f title="Autonome Läufe — Berichte" -f body="Ein Kommentar pro Lauf." -q .number)
   gh api repos/devNoobsEXE/that.sucks_dev/issues/$nr/comments -f body="$(cat bericht.md)"
   ```
   Inhalt: Datum · Kontingent zu Beginn und am Ende (beide Zeilen aus `limit-stand.sh`,
   auch wenn sie `UNBEKANNT` sagen — genau das muss der Nutzer erfahren) · erledigte
   Aufgaben mit PR-Link · Rückfragen · Ergebnis der Testsammlung · was schiefging.
   Kurz. Der Nutzer liest das auf dem Handy.
7. **Schalter aus:** `rm -f .claude/autonom.aktiv`

Greift unterwegs der Hook (`HART`): nur noch committen, pushen, Bericht — mit dem Hinweis,
welche Aufgabe halbfertig ist. Ein Entwurfs-PR für Halbfertiges ist in Ordnung, Titel dann
`[auto][halbfertig] …`.

## Was ein autonomer Lauf nie tut

- auf `main` pushen, mergen, Branches löschen
- `reviewer` oder `playtest` starten — beides gibt der Nutzer frei (Arbeitsregel 8)
- etwas beschaffen: Assets, Addons, Pakete fürs Spiel (Arbeitsregel 7)
- `docs/TASKS.md` ändern — jeder Auto-Branch würde dort mit jedem anderen kollidieren.
  Neues steht in der PR-Beschreibung; übertragen wird beim Mergen.
- eine Aufgabe ohne `[auto]` anfassen

## Prompt der Routine

```
Autonomer Lauf im Repo devNoobsEXE/that.sucks_dev (Branch main). Lies zuerst
docs/AUTONOM.md und arbeite den Ablauf dort Schritt für Schritt ab — Schritt 0 vor allem
anderen, CLAUDE.md erst danach. Antworte auf Deutsch. Du triffst keine Entscheidungen,
die der Nutzer nicht schon getroffen hat: Im Zweifel Rückfrage in den Bericht, nicht raten.
```
