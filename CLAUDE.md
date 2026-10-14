# that.sucks

Machbarkeitsstudie in Godot 4. Der Spieler läuft durch eine kleine offene Welt,
sammelt weggeworfenen Müll ein, steigt im Level auf und kauft im Shop Upgrades.
NPCs laufen Wege ab und erzeugen dabei den Müll, Tiere beleben die Karte.

**Arbeitsteilung:** Der Nutzer liefert Ideen und trifft Entscheidungen.
Agenten setzen um. Wer umsetzt, entscheidet nicht — im Zweifel nachfragen.
Gemeint sind die Agenten in `.claude/agents/`, nicht der Hauptchat: **nichts wird gemergt,
ohne dass der `reviewer` daraufgeschaut hat.** Einzelheiten in Arbeitsregel 8.

Sprache: **Deutsch**, überall — Code-Kommentare, Commits, Dokumentation, Antworten.

## Technik

| | |
|---|---|
| Engine | Godot **4.7.2** (`config/features` steht auf 4.7) |
| Binary | `C:/Tools/Godot/Godot_v4.7.2-stable_win64.exe` |
| Renderer | `gl_compatibility` (nicht Forward+) |
| Projektwurzel | `game/` — das `project.godot` liegt dort, nicht im Repo-Wurzelverzeichnis |
| Spielstand | `user://` → `C:/Users/<user>/AppData/Roaming/Godot/app_userdata/that.sucks/` |

Syntaxprüfung ohne Spielstart:
```bash
"/c/Tools/Godot/Godot_v4.7.2-stable_win64.exe" --headless --check-only --script scripts/main.gd
```

Startet das Spiel überhaupt (aus `game/` heraus):
```bash
timeout 25 "/c/Tools/Godot/Godot_v4.7.2-stable_win64.exe" --headless --quit-after 300
```

## Ordnerstruktur

```
that.sucks/
├── CLAUDE.md            ← diese Datei
├── docs/                ← Projektgedächtnis, siehe unten
├── .claude/agents/      ← umsetzer, reviewer, playtest, asset
├── tools/               ← kleine Helfer, siehe unten
├── EXPORT/              ← fertige Builds (nicht versioniert)
└── game/                ← das eigentliche Godot-Projekt
    ├── project.godot
    ├── scripts/         ← main.gd (~3400 Z.), player.gd, cigarette.gd
    ├── scenes/          ← drei absichtlich fast leere Hüllen (s. Konventionen)
    ├── assets/          ← Kenney-Packs (CC0) + einzelne GLB-Modelle
    └── addons/          ← nur noch godot_ai (MCP-Brücke); sky_3d und terrain_3d sind raus
```

## Wo was steht

Diese Datei bleibt schlank. Inhalte stehen in `docs/` und werden hier **nicht** wiederholt:

- **[docs/GDD.md](docs/GDD.md)** — Game Design Document: was das Spiel sein will
- **[docs/TASKS.md](docs/TASKS.md)** — Aufgaben mit Status. Einzige Quelle, es gibt keine zweite TODO-Liste.
  Zum Überfliegen gibt es eine Ansicht darauf: `bash tools/aufgaben-uebersicht.sh` baut
  `docs/aufgaben.html` — Abschnitte zugeklappt, mit Zählern, Filter und Suche, jeder Eintrag
  einzeln aufklappbar, dazu ein zweiter Reiter mit den offenen Branches und dem Commit-Graphen.
  **Nur eine Ansicht, keine zweite Liste**: Die Datei wird erzeugt, nie
  von Hand bearbeitet, und ist deshalb nicht versioniert. Nach jeder Änderung an TASKS.md neu
  bauen
- **[docs/DECISIONS.md](docs/DECISIONS.md)** — getroffene Entscheidungen mit Datum und Begründung
- **[docs/ASSETS.md](docs/ASSETS.md)** — je Asset: Quelle, Lizenz, Status
- **[docs/EINGRIFFE.md](docs/EINGRIFFE.md)** — wann der Nutzer eingreifen musste und warum

## Arbeitsregeln

1. **Vor größeren Änderungen Plan zeigen und auf OK warten.** Größer heißt: mehr als
   eine Datei, neues System, oder etwas, das sich im Spiel spürbar anfühlt.
2. **Ein Branch pro Aufgabe.** Kleine Commits. **Nie direkt auf `main`.**
   Merges gibt ausschließlich der Nutzer frei.
   **Eine Ausnahme** (2026-10-14): Ein PR, der in `docs/TASKS.md` nur ein `[auto]` hinzufügt oder
   entfernt und sonst nichts anfasst, darf der Hauptchat selbst mergen — sonst sieht die Routine
   die Freigabe nicht, sie liest `main`. Siehe DECISIONS.md.
   **Ist die Aufgabe durch und der Branch gemergt, wird er gelöscht** — lokal und auf
   GitHub. Sonst sammeln sich Zeiger auf Commits, die längst in `main` stecken; am
   2026-09-22 waren es vierzehn Branches, von denen elf tot waren. Vor dem Löschen prüfen,
   dass der Branch wirklich nichts Eigenes mehr trägt:
   ```bash
   git rev-list --count main..<branch>    # muss 0 sein
   git branch -d <branch>                 # kleines -d, nie -D ohne Prüfung
   ```
   `git branch -d` verweigert von sich aus, was noch nicht gemergt ist. Das ist ein
   Sicherheitsnetz — wer es mit `-D` übergeht, muss vorher nachgesehen haben.
3. **Nach jeder Aufgabe `docs/TASKS.md` aktualisieren und committen** — und **danach
   `bash tools/aufgaben-uebersicht.sh` laufen lassen.** Der Nutzer verfolgt den Stand über
   `docs/aufgaben.html`, nicht über die Markdown-Datei: „So finde ich es immer, ich muss sehr
   viel scrollen und habe nicht so einen guten Überblick" (2026-09-23). Ohne den Aufruf zeigt
   die Übersicht einen alten Stand, und das fällt niemandem auf — sie sieht ja aus wie immer.
   Die HTML wird erzeugt, nie von Hand bearbeitet, und ist bewusst nicht versioniert; sie
   überlebt Branch-Wechsel auf der Platte. Fehlt sie doch einmal: einfach neu bauen.
4. **Entscheidungen gehören in `docs/DECISIONS.md`** — mit Datum und dem *Warum*,
   nicht nur dem Was.
5. **Bei Änderungen, die der Nutzer nicht eindeutig verlangt hat: nachfragen statt raten.**
   Lieber eine Rückfrage zu viel als eine ungewollte Umbauaktion.
6. **Kein Hand-Editieren von `.tscn`-Dateien**, wenn es einen anderen Weg gibt —
   und den gibt es hier fast immer, siehe Konventionen.
7. **Nichts beschaffen ohne Freigabe.** Keine Assets herunterladen, erzeugen oder kaufen,
   keine Addons installieren, bevor der Nutzer zugestimmt hat.
8. **Aufgaben gehen an die Agenten in `.claude/agents/`, nicht an den Hauptchat.**
   Eine Aufgabe aus `docs/TASKS.md` → `umsetzer` (genau eine, eigener Branch).
   **Vor jedem Merge → `reviewer`** (meldet nur, repariert nicht).
   Etwas im Spiel ansehen oder *Ungeprüft* abarbeiten → `playtest` (der Nutzer spielt).
   Assets, Lizenzen, `docs/ASSETS.md` → `asset`.
   Zu Beginn einer Session einmal nachsehen, welche Agenten es überhaupt gibt. Kann eine
   Session keine Agenten starten, ist das **zu sagen** statt still selbst zu machen —
   genau das ist am 2026-09-20 einen Arbeitstag lang passiert, ohne dass es auffiel.

   **Wann der `reviewer` läuft, entscheidet der Nutzer** (seit 2026-09-22): „Bitte nur
   prüfen, wenn ich das sage." Vor einem Merge soll er weiterhin draufgeschaut haben — aber
   den Startschuss gibt der Nutzer, nicht der Hauptchat. Nach einer Umsetzung also
   berichten und **fragen**, statt ihn loszuschicken.

   **Für den `playtest` gilt dasselbe** (seit 2026-10-04): Er wird nur gestartet, wenn der
   Nutzer es sagt. Begründung des Nutzers: Er „zieht sehr viel Leistung". Der Headless-Lauf
   vor einer Übergabe ans Spielen (siehe *Spiel ansehen und testen*) bleibt trotzdem Pflicht —
   den erledigt der Hauptchat selbst, dafür braucht es den Agenten nicht.

   **Agentenläufe sind teuer.** Ein `reviewer`-Durchgang kostet 115.000–200.000 Tokens,
   weil die Agenten die Spiellogik nachbauen und mit 60 Hz durchsimulieren. Am 2026-09-22
   liefen neun Durchgänge in einer Sitzung und der Nutzer lief mitten in der Arbeit in sein
   Limit. Daraus: **höchstens zwei Agenten gleichzeitig**, vor einer Reihe von Läufen die
   Größenordnung nennen, und **kleine klar umrissene Korrekturen** (ein Einzeiler, eine
   Zahl, ein Kommentar) im Hauptchat selbst erledigen — dabei aber **sagen**, dass man es
   selbst macht und warum.
9. **Playtest-Rückmeldungen werden als datiertes Protokoll festgehalten**, nicht nur
   abgearbeitet. Wer gespielt hat und was er gesehen hat, gehört nach `docs/TASKS.md` als
   eigener Abschnitt — `## Aus dem Playtest mit <wem> (<Datum>)`. Je Befund: die beobachtete
   Wirkung in den Worten des Spielers, die **im Code nachgesehene** Ursache, und was daraus
   geworden ist.
   **Warum das eine eigene Regel ist:** Beim Umgliedern der Liste am 2026-09-20 wurden die
   Befunde aus dem Playtest mit dem Bruder thematisch einsortiert. Inhaltlich blieb alles
   erhalten, aber ihre Herkunft verschwand — und damit die Information, dass sie jemand
   wirklich gesehen hat, statt dass sie jemand vermutete. Der Nutzer hat das am 2026-09-22
   bemerkt und zurückgefordert. Ein Protokoll ist **keine zweite Aufgabenliste**: Es nennt
   je Befund, wo er inhaltlich steht, und wird nicht doppelt gepflegt.

## Autonome Läufe

Eine Routine in der Cloud baut Aufgaben, die der Nutzer in TASKS.md mit **`[auto]`**
freigegeben hat, und legt sie als Entwurfs-PRs ab. Ablauf: **[docs/AUTONOM.md](docs/AUTONOM.md)**.
Ein solcher Lauf weicht bewusst von vier Regeln ab:

- **Regel 1:** Er wartet nicht auf ein OK. Der Plan und die getroffenen Entscheidungen
  stehen in der PR-Beschreibung; das OK ist der Merge.
- **Regel 3:** Er ändert `docs/TASKS.md` nicht (Konflikte zwischen den Auto-Branches).
- **Regel 5:** Nachfragen geht nicht — wer unsicher ist, schreibt die Frage in den Bericht
  und lässt die Aufgabe liegen, statt zu raten.
- **Regel 8:** `reviewer` und `playtest` laufen nicht; die gibt weiterhin der Nutzer frei.

Kontingent-Grenzen (weich 70 %, hart 80 %, je für 5 Stunden und Woche) stehen in
`tools/limit-grenzen.conf` und werden per Hook durchgesetzt — aber **nur**, solange
`.claude/autonom.aktiv` existiert. Normale Sitzungen betrifft das nicht; dort zeigt die
Statuszeile nur an, wo das Kontingent steht.

Godot gibt es in der Cloud nicht unter dem Windows-Pfad. **`bash tools/godot.sh <argumente>`**
läuft überall: lokal mit der Binary von oben, in der Cloud lädt es die Linux-Version, und
danach stellt es `project.godot` und `export_presets.cfg` selbst zurück.

## Konventionen

**Die Welt wird prozedural im Code gebaut, nicht in Szenen.** `scenes/main.tscn` (202 B),
`player.tscn` (450 B) und `cigarette.tscn` (279 B) sind absichtlich fast leere Hüllen;
alles Sichtbare entsteht in `main.gd` zur Laufzeit. Wer etwas zur Welt hinzufügen will,
schreibt eine Funktion in `main.gd` — nicht eine Szene.

**Kommentare erklären das *Warum*, nicht das *Was*.** Der bestehende Code macht das
vorbildlich: warum ein Wert genau so gewählt ist, welches Problem er löst, was schon
einmal schiefging. Solche Kommentare sind Projektgedächtnis — beim Umbauen mitpflegen,
nicht wegwerfen.

**Maße werden gemessen, nicht geschätzt.** Mehrere Konstanten stammen aus dem direkten
Ausmessen der GLB-Vertexdaten (Zaunpfosten, Tiergrößen, Modellhöhen). Wer solche Werte
ändert, misst nach.

**`main.gd` ist groß (~3400 Zeilen) und das ist vorerst okay.** Nicht ungefragt aufteilen.

## Bekannte Fallstricke

Hart erarbeitete Lösungen. Sie sehen an mancher Stelle wie beliebige Zahlen aus —
sind sie nicht. Wer hier etwas „aufräumt", macht bereits gelöste Bugs wieder auf.
Zeilennummern sind Anhaltspunkte, die Funktionsnamen sind verlässlicher.

### Spieler fällt durch den Boden
`setup_ground()` (≈ `main.gd:474`) baut den Boden als **1,0 Einheiten dicke** Box mit
`shape.position.y = -0.5`, sodass die Oberkante exakt auf y = 0 liegt.
- Die **Dicke ist Absicht**: eine hauchdünne Kollisionsbox lässt schnelle Körper
  durchtunneln. Nicht „optimieren".
- Der Spieler startet bei `Vector3(0, 4, 0)` (`setup_player()`, ≈ `main.gd:1151`) und
  **fällt beim Start in den Boden hinein**. Wer den Spawn auf y = 0 setzt, lässt ihn
  in der Bodenbox stecken.
- **Mesh und CollisionShape teilen sich Größe und Offset.** Wer nur eins von beiden
  ändert, erzeugt sichtbaren Boden ohne Kollision — oder umgekehrt.

### Spieler ohne Kollisionsform
`scenes/player.tscn` enthält eine **leere** `CollisionShape3D` ohne Shape. Die Kapsel
(`radius 0.32`, `PLAYER_CAPSULE_HEIGHT = 1.4`) wird erst in `setup_player()` gesetzt.
Wer diese Funktion umbaut, hat sofort einen Spieler, der durch alles fällt.

Seit dem Sprint-/Duck-Umbau hängt auch `player.gd:_ready()` an dieser Reihenfolge: Es liest
die Steh-Kapselhöhe aus der Form, die `setup_player()` vorher gesetzt hat. Gegen Höhe 0 ist
es im Code abgesichert, die Abhängigkeit selbst bleibt aber — wer `setup_player()` später
aufruft oder die Form woanders setzt, bekommt eine Duckhöhe, die aus einer Null gerechnet
ist.

### Spielstand lädt, dann crasht das Spiel
Godots JSON-Parser liefert Zahlen **immer als float**. Ohne `int()`-Cast wird
`selected_character` zu einem float und `cycle_character()` crasht am `%`-Operator
(float % int). Die Casts in `load_save_data()` (≈ `main.gd:638`) müssen bleiben.

### Upgrades aus dem Spielstand wirken nicht
`load_save_data()` **liest nur Daten**. `apply_loaded_upgrades()` muss **danach** und
erst **nach** `setup_player()` laufen — vorher existiert `pickup_shape` noch nicht.
Die Reihenfolge in `_ready()` ist bewusst so.
An dieser Reihenfolge hängen inzwischen **zwei** Upgrades (Köcher und Ladungsballon), nicht
mehr nur eines. Wer ein drittes baut, das `pickup_shape` anfasst, hängt mit drin — und
Godot meldet dabei nichts, das Upgrade wirkt einfach nicht.

### Gekaufte Upgrades landen im falschen Item
`save_game()` speichert die gekauften Upgrades als reines **Bool-Array nach Index**, ohne
IDs. In `shop_items` darf deshalb **nur hinten angehängt** werden — kein Einschub, kein
Entfernen, kein Umsortieren.
- `apply_loaded_upgrades()` fängt über `min(...)` nur den Fall „Spielstand kürzer als Liste"
  ab. Eine **Verschiebung** erkennt es nicht und crasht auch nicht: Es wendet still das
  falsche Upgrade an. Ein alter Spielstand mit gekaufter Greifzange würde nach einem
  Einschub davor den Magneten anwenden — Fortschrittsverlust ohne eine Fehlermeldung.
- Der float-Fallstrick von oben greift hier **nicht**: JSON hat einen echten Bool-Typ.
- Die Ursache ist das Format. Würde nach ID gespeichert (Dictionary), fiele die
  Einschränkung weg. Das wäre eine Entscheidung, keine Reparatur.

### Charakter steht bewegungslos da
Erst `add_child(player)`, **dann** `attach_character_model()`. Andersherum findet der
AnimationPlayer beim Start nichts zum Abspielen (≈ `main.gd:1166`).

### Animationen laufen nur einmal
glTF-Animationen kommen **ohne Loop** aus dem Import. Dauerzustände (idle, walk, sprint,
fall) brauchen manuell `loop_mode = Animation.LOOP_LINEAR` — siehe `LOOPING_ANIMATIONS`
in `player.gd:28-36`.

### Man sieht sich selbst von innen
First-/Third-Person läuft über **Cull-Masks**, nicht über Sichtbarkeit: der eigene
Charakter liegt auf Render-Layer 2, die Ego-Kamera blendet dieses Layer aus
(`CULL_MASK_FIRST_PERSON = 1048573` vs. `..._THIRD_PERSON = 1048575`, `player.gd:13-15`).

### Schattenseiten sind pechschwarz
Ambient-Licht wird als **explizite Farbe** gesetzt (`AMBIENT_SOURCE_COLOR`,
≈ `main.gd:462`), nicht als Himmel-Ambient. Nur das funktioniert unter
`gl_compatibility` zuverlässig.

### Kollisionsformen sind zu groß oder zu klein
Shapes, die unter einem **skalierten** Node hängen, werden mitskaliert. Werte deshalb
in Modell-Einheiten angeben, also durch `CHARACTER_SCALE` teilen — siehe die Aufrufe
von `add_capsule_collision()`.

### Tiere laufen durch Bäume
Tiere bewegen sich per `position +=` **ohne Physik und ohne Pathfinding**. Kollision
gibt es nur über eine eigene Ausweichkraft von Bäumen weg (≈ `main.gd:1419`).
Wer neue Hindernisse aufstellt, muss sie dieser Logik bekannt machen.

### Meshes zeigen ein Karo-/Schachbrettmuster
Normalen nicht von Hand pro Dreieck rechnen, sondern `st.index()` + `st.generate_normals()`
verwenden (≈ `main.gd:1790`) — sonst wird aus der runden Kuppel ein Facettenmuster.

### Risse zwischen den Wegkacheln
Wege bestehen aus einzelnen Dirt-Patch-Kacheln, die sich zu etwa 55 % **überlappen**
müssen, plus zufälliger Rotation. Größerer Schritt = sichtbare Lücken.

### Tiere schweben über dem Boden
`PET_Y_OFFSETS` ist ein Wert **pro Tierart**, kein gemeinsamer — und steht seit dem
2026-09-23 **überall auf 0.0**. Nachgemessen: Alle sechs Tiermodelle beginnen in der Ruhepose
bei Y = 0, und über die vollen `idle`- und `walk`-Zyklen abgetastet liegt ihr tiefster Punkt
bei −0,0365 — beim Reh exakt wie beim Hund. Kein Modell braucht derzeit einen Versatz.
Die Liste bleibt trotzdem eine Liste: Die Modelle kommen aus verschiedenen Packs, das nächste
kann anders gebaut sein.

**Der eigentliche Fallstrick ist inzwischen ein anderer.** An dieser Stelle stand **zweimal**
eine Zahl, die als „nachgemessen" bezeichnet war und es nicht war: erst ein gemeinsamer Wert,
der fünf Tiere unnötig anhob, danach 0.30 fürs Reh mit der Begründung, sein Ursprung liege bei
Y = −0.30 — den hat das Modell nicht. Beide Male fiel es erst im Spiel auf („Hasen schweben",
„die Rehe sind zu hoch"), nie beim Lesen des Codes, weil die Begründung ja plausibel dastand.

Wer hier misst: Die Tiermodelle haben **keine Skelette**, sie werden über Node-Transforms
animiert. `mesh.get_aabb()` allein genügt deshalb nicht — die Transform-Kette muss mitgerechnet
werden, und die Ruhepose allein reicht auch nicht: erst das Abtasten über den ganzen
Animationszyklus zeigt, wie tief ein Bein wirklich kommt.

### Nach jedem Headless-Lauf sind zwei Dateien verändert
Godot schreibt `game/project.godot` und `game/export_presets.cfg` bei **jedem** Start neu —
auch bei `--headless --quit-after`. Dabei gehen Dinge verloren, die es nicht kennt:
- Aus `project.godot` verschwindet der Kommentar über `window/stretch/mode` (der Kommentar
  warnt selbst davor, dass genau das passiert).
- Aus `export_presets.cfg` verschwindet der Android-Eintrag, wenn keine Android-Vorlagen
  installiert sind.

Das ist kein Fehler im Projekt, sondern Godots Verhalten. Nach jedem Testlauf deshalb:
```bash
git checkout -- game/project.godot game/export_presets.cfg
```
Wer das vergisst und `git add -A` benutzt, committet stillschweigend eine Verschlechterung.

### Das Auflösungs-Dropdown zeigt etwas anderes als eingestellt
`current_resolution_index` (`main.gd:182`) muss zum `[display]`-Block in `project.godot`
passen (aktuell 1920×1080).

## Spiel ansehen und testen

Das Spiel wird **vom Nutzer gespielt**, nicht vom Agenten. Der Agent schaut zu und wertet aus
— Details im `playtest`-Agenten. Vor jeder Übergabe an den Nutzer läuft mindestens der
Headless-Durchlauf von oben, damit niemand einen Build startet, der ohnehin crasht.


**Zum Spielen gehört EIN Branch, auf dem alles zusammenliegt.** Der Nutzer startet das
Spiel aus dem Hauptarbeitsbaum und sieht einem laufenden Godot nicht an, welcher Branch
darin steckt. Am 2026-09-22 hat er deshalb dreimal hintereinander eine Änderung gesucht,
die im ausgecheckten Branch gar nicht lag („Kamerahöhe passt nicht", „manuelles Aufheben
sehe ich nicht", „die Bewegung der NPCs ist unverändert") — jedes Mal war es der falsche
Branch, nicht der Code.

Vorgehen: einen Wegwerf-Branch `test/<thema>` aus `main` bauen, die fertigen
Feature-Branches hineinmergen, Headless-Lauf zur Sicherheit, und den Arbeitsbaum **darauf
stehen lassen**. Dann genügt „neu starten". Der Branch ist ausdrücklich **nicht** zum
Mergen da — die Einzelbranches bleiben maßgeblich, und laut Arbeitsregel 2 wird er
hinterher gelöscht.

Im Spiel selbst hilft **F3** (Debug-Overlay mit FPS, Position, internen Zählern) —
die Position verrät sofort, ob der Spieler durch den Boden gefallen ist.

*Ausbaustufe, noch nicht eingerichtet:* `addons/godot_ai/` ist eine MCP-Brücke zwischen
laufendem Godot-Editor und Claude Code. Einmal verkabelt (Godot-Editor öffnen →
Dock „Godot AI" → Client wählen → **Configure**, danach Claude-Code-Session neu starten)
kann ein Agent Screenshots aus dem **laufenden Spiel** ziehen und sogar Eingaben
simulieren. Braucht `uv`. Nicht ungefragt einrichten.
