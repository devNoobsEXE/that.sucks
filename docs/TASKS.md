# Aufgaben

Einzige Aufgabenliste des Projekts. Die frühere `idle-game/TODO.md` ist hierin
aufgegangen und wurde entfernt (Inhalt bleibt in der Git-Historie bis `prototyp-v1`).

**Für Agenten:** Der `umsetzer` nimmt sich **genau eine** Aufgabe, arbeitet sie auf einem
eigenen Branch ab und berichtet. Aufgaben unter *Wartet auf Entscheidung* werden **nicht**
angefasst, bevor der Nutzer entschieden hat.

Status: `[ ]` offen · `[~]` in Arbeit · `[x]` erledigt ·
⚠️ = steht im Verdacht, gegen das Konzept zu arbeiten

> **⚠️ Seit dem Konzept-Interview am 2026-09-19 gilt: Das hier ist kein Idle-Game.**
> Kern ist Erkunden; Sammeln ist Währung für Zugang zur Welt, kein Selbstzweck
> (siehe [GDD.md](GDD.md)). Aufgaben, die auf eine Idle-Wirtschaft einzahlen, sind mit ⚠️
> markiert und **vor der Umsetzung mit dem Nutzer zu klären** — nicht einfach abarbeiten.

**Die Reihenfolge stammt aus der Durchsprache am 2026-09-20**, in der der Nutzer die
gesamte Liste durchgegangen ist. Wörtliche Zitate unten sind seine.

---

## Gemergt am 2026-09-22

Vier Branches sind nach Freigabe des Nutzers in `main` gelandet. Alles davon ist
**gespielt**, nicht nur gerechnet — der Playtest lief auf `test/alles-zusammen`, einem
reinen Spiel-Branch, auf dem die drei Code-Branches zusammen lagen.

- [x] **Kamera sitzt auf Augenhöhe statt über dem Kopf.** `CAMERA_BASE_HEIGHT` 0,85 →
      **0,266**, `CROUCH_CAMERA_HEIGHT` 0,5 → **0,093**. Beide Zahlen sind **gemessen**:
      Die Modelle haben keine gezeichneten Gesichter, aber die Augen existieren als
      Geometrie, erkennbar an ihrer blaugrauen Vertexfarbe — 0,4832 Modell-Einheiten ×
      `CHARACTER_SCALE`, minus Spielerursprung. Im Spiel bestätigt: „Kamerahöhe passt."
      Eine Anmerkung dazu steht unter *Anmerkungen*.
- [x] **Müll wird mit `F` aufgehoben statt automatisch eingesammelt.** Reichweite 2,0,
      Blicksektor 40° um die Gier-Drehung des Spielers (waagerecht, damit Ego- und `V`-Sicht
      sich gleich verhalten). Die Automatik ist als Shop-Upgrade **„Ladungsballon"**
      erhalten. Der Magnet wirkt nur noch zusammen mit dem Ballon — sonst klebte der Müll
      auf Brusthöhe und blockierte das Aufheben. Im Spiel bestätigt: „klappt."
- [x] **Begleittiere streifen frei im Radius mit, statt hinterherzutrotten.** Hysterese
      über `catching_up` (Aufschließen ab 6,0 m, Ende erst bei 3,0 m), Gebäude-Ausweichkraft
      mit der Regel „wo der Spieler stehen darf, darf auch sein Tier hin", und ein Ausweg
      aus der Sackgasse, wenn ein Hindernis genau zwischen Tier und Spieler steht.
      Im Spiel bestätigt: „klappt."
- [x] **Aus dem Playtest direkt nachgebessert:** Die Tiere liefen noch selbst aus dem Radius
      heraus und sprinteten zurück. Ursache war nicht das Aufschließen, sondern die
      Zielwahl — `random_point_in_circle()` würfelte **einmal** eine feste Weltposition, die
      liegenblieb, während der Spieler weiterlief. Das Ziel wird jetzt jeden Frame auf den
      Radius um die **aktuelle** Spielerposition zurückgeholt. Damit verlässt das Tier den
      Radius nur noch, wenn der Spieler ihm davonläuft.
- [x] **Die Aufgabenliste neu gegliedert** (diese Datei), dazu `DECISIONS.md`, `ASSETS.md`
      mit der Asset-Recherche samt Lizenz-Korrektur, und **zwei neue Fallstricke** in
      `CLAUDE.md`.

**Was dabei nicht passiert ist:** Keiner dieser Punkte ist auf alles hin geprüft. Was noch
offen ist, steht unter *Wartet auf Entscheidung* (Zahlen, die nur im Spiel zu beurteilen
sind) und unter *Ungeprüft* (Randfälle, die niemand gesehen hat).

## Aus dem Playtest mit dem Kumpel (2026-09-22)

Zweiter Mensch am Steuer, der Nutzer daneben. **Vier Befunde, alle gegen den Code geprüft**
— die Ursachen unten sind nachgesehen, nicht vermutet. Der Nutzer hat im Gespräch vier
nächste Schritte benannt, sie sind mit **→ benannt** markiert.

- [ ] **→ benannt: Die Katze läuft außen um den Hügel herum statt darüber.** Für sie wirkt
      der Hügel wie eine Mauer. **Ursache gefunden, und sie ist selbstgemacht:**
      `setup_hills()` trägt jeden Hügel mit `mark_occupied(hill_pos, spec.radius + 2.0)` in
      `occupied_positions` ein (≈ `main.gd:2410`) — derselben Liste, aus der die neue
      `get_building_avoidance_push()` ihre Hindernisse liest. Die Kraft, die seit dem
      Begleittier-Umbau verhindert, dass Tiere durch Häuser laufen, schiebt sie damit auch
      von jedem Hügel weg. **Das ist eine Verschlechterung gegenüber dem Stand davor**, wo
      Tiere nur Bäumen ausgewichen sind. Der `reviewer` hatte genau das als Nebenwirkung
      vorhergesagt; der Playtest bestätigt es.
      Die Liste hat zwei Bedeutungen in einem Wert: „hier darf keine Deko stehen" und „hier
      darf kein Tier hin". Für Häuser stimmt beides, für Hügel nur das erste. Naheliegend
      wäre, Hügel von der Ausweichkraft auszunehmen — sie sind begehbar, sie haben eigene
      Kollision, und Tiere passen ihre Höhe ohnehin nie an.
- [ ] **→ benannt: Ein Passant läuft durch ein Fass.** Dort fehlt die Kollision. Deko wird
      über `spawn_model()` gesetzt und taucht nicht in `occupied_positions` auf, die
      Ausweichkraft kennt das Fass also nicht. **Hinweis:** Auf `fix/passanten-movement`
      lernen Passanten gerade, Gebäude zu meiden — Deko wie Fässer ist davon **nicht**
      erfasst. Beides gehört zusammen gedacht.
- [ ] **→ benannt: Die Wurfhäufigkeit der Passanten soll hoch**, damit dem Spieler der Müll
      nicht ausgeht. Aktuell ~11 Stück pro Minute bei 50 Grundbestand und einer Obergrenze
      von `MAX_CIGARETTES = 110`. **Vorsicht bei der Obergrenze:** Ist sie erreicht, wirft
      niemand mehr — das würde bei erhöhter Frequenz schneller passieren und die
      Wegwerf-Inszenierung stillstehen lassen.
- [ ] **→ benannt: Mülleimer-Mechanik einbauen und mit dem Fortschrittssystem verheiraten.**
      Der Punkt steht schon unter *Mittelfristig* („Mülleimer als Ort, nicht als Automat") —
      neu ist die Verknüpfung mit dem Fortschritt und die Idee, dass **NPCs den Eimer selbst
      benutzen**, also weniger wegwerfen, wo einer steht. Braucht ein Mülleimer-Modell,
      hängt also an der Asset-Freigabe (*Jetzt* Punkt 4, Kenney Furniture Kit, „Trashcan").
- [ ] **`F` zum Aufheben reagiert nicht aufs Gedrückthalten** — jedes Stück braucht einen
      neuen Tastendruck. **Ursache:** `handle_interaction()` hängt am Flankenwert
      `f_just_pressed` (≈ `main.gd:428`), nicht am gehaltenen Zustand. Das ist für Shop und
      Tier-Rufen genau richtig, fürs Aufheben aber die häufigste Aktion des Spiels.
      **Entscheidung nötig** (siehe *Wartet auf Entscheidung*): Soll Halten wiederholt
      aufheben, und wenn ja, mit welchem Abstand?
- [ ] **Die Shop-Hitbox ist zu groß.** Dass Objekte davor liegen, ist dagegen **Absicht**
      und ausdrücklich kein Fehler — das hat der Nutzer im Gespräch klargestellt.

**Nicht als Aufgabe aufgenommen, weil schon vorhanden:** der anheuerbare Schlägertrupp
gegen Müllsünder. Steht unter *Später* Punkt 4 — neu ist nur, dass er **anheuerbar** sein
soll statt vom Spieler selbst ausgeführt. Als Notiz dort vermerkt.

---

## Aus dem Playtest mit dem Bruder (2026-09-19)

Zwei Leute haben gespielt. Jeder Befund war gegen den Code geprüft und hatte eine
nachgewiesene Ursache. **Dieser Abschnitt ist ein Protokoll, keine Arbeitsliste** — die
offenen Punkte stehen inhaltlich weiter unten, hier steht, woher sie kamen und was daraus
geworden ist. (Beim Umgliedern der Liste am 2026-09-20 waren die Befunde thematisch
verteilt und ihre Herkunft dabei verlorengegangen; am 2026-09-22 auf Wunsch des Nutzers
wiederhergestellt.)

- [x] **Passanten laufen durch den Shop und durch alles andere** → **gebaut**, siehe
      *Passanten-Movement* oben. Sie nutzen jetzt dieselbe Ausweichkraft wie die Tiere.
- [x] **Alle 17 Passanten pendeln auf einer festen Strecke** → **gebaut**, am Streckenende
      wechseln sie jetzt auf eine anschließende Route. Ebenfalls im PR.
- [x] **Kamera sitzt über dem Schädel** → **erledigt und in `main`.** Die Augenhöhe wurde
      aus den Modelldaten gemessen, `CAMERA_BASE_HEIGHT` fiel von 0,85 auf 0,266. Vom Nutzer
      im Spiel bestätigt.
- [x] **Charaktergrößen wirken inkonsistent** → **aufgelöst, es gab gar keinen Unterschied.**
      Nachgemessen: Spieler, Passanten, Verkäufer und Einsiedler nutzen dieselben Modelle mit
      derselben Skalierung; die Streuung von 1,34 bis 1,59 m kommt allein von den Frisuren
      und gilt für alle gleich. Der Eindruck „ich bin viel größer" kam ausschließlich von der
      Kamera über dem Kopf — mit dem Punkt darüber miterledigt.
- [ ] **Man rutscht durch Bäume und Häuser** → **offen**, steht unter *Mittelfristig*. Der
      Nutzer am 2026-09-20: „Das ist jetzt erstmal nebensächlich."
- [ ] **Pickup- und Levelup-Sound sind synthetisierte Töne** → **offen**, steht als *Jetzt*
      Punkt 5, zusammengelegt mit Hintergrundmusik und Ambiente. Hängt an der
      Asset-Beschaffung.
- [ ] **Hügel-Geometrie wirkt „weird"** → **offen**, steht als *Jetzt* Punkt 6. Inzwischen
      dreifach gemeldet (Bruder, ein älteres Feedback, der Nutzer selbst am 2026-09-20:
      „also Gelände quasi grundsätzlich").

Schon vor der Umgliederung abgearbeitet und deshalb nicht mehr einzeln aufgeführt: die zu
kleine UI auf 4K und der Müll-Ursprung (Müll kommt seither nur noch von den Passanten).

---

## Passanten-Movement — gebaut, im PR, ungeprüft

Branch `test/passanten`, **Pull Request #1**, fünf Commits, zu GitHub gepusht. Der
`reviewer` hat den Branch **nicht** gesehen — laut Arbeitsregel 8 müsste er das vor einem
Merge. Vom Nutzer mehrfach angespielt, die letzten drei Commits stammen direkt aus seinen
Befunden.

- [~] **Was drin ist:** Passanten weichen Gebäuden aus (`get_building_avoidance_push()`) und
      einander; am Streckenende wechseln sie auf eine dort anschließende Route statt
      umzudrehen; die Ankunftstoleranz ist von 0,6 auf 1,2 m hoch und jeder hat einen eigenen
      seitlichen Spurversatz (0,15–0,6 m), damit sie nicht wie auf Gleisen laufen. Bei
      frontaler Begegnung wird **seitlich** ausgewichen statt radial zurückgedrückt (±72°-Kegel
      per Skalarprodukt, immer dieselbe Seite) — die erste Fassung erzeugte sonst einen
      Kopf-an-Kopf-Deadlock. Auch im Stehen wird beiseitegetreten. Pausen sind seltener
      (55 %) und unterschiedlich lang (meist 1–4 s, selten 6–14 s).
- [ ] **Noch offen an diesem Branch:** Deko wie **Fässer** steht in keiner der Listen — ein
      Passant läuft weiterhin hindurch. Am **Rondell** wird weiter umgedreht, weil der Ring
      selbst keine `walking_route` ist. Alle acht Zahlen sind Vorschläge, keine Festlegungen.
- [ ] **Aufräumen vor dem Merge:** Die beiden obersten Commits sitzen nur auf
      `test/passanten` und nicht auf `fix/passanten-movement`. `test/passanten` ist
      ursprünglich als Wegwerf-Spielbranch entstanden.

---

## Jetzt

Vom Nutzer am 2026-09-20 als das Nächste benannt. Von oben nach unten.
**Punkt 1 und 2 sind am 2026-09-22 erledigt und gemergt** — Einzelheiten oben unter
*Gemergt am 2026-09-22*. Es geht also mit Punkt 3 weiter.

### 3. Passanten haben kein brauchbares Movement

- [ ] Drei Befunde, die der Nutzer ausdrücklich zusammengezogen hat: „Die Passanten laufen
      teilweise durch den Shop durch, die haben keine Kollision, auch nicht miteinander. Das
      Movement von denen ist so kacke, dass wir wirklich hier arbeiten [müssen]."
      1. **Sie laufen durch Gebäude.** Bewegung per `position +=` **ohne Physik**
         (`update_walking_npcs`, ≈ `main.gd:1394`). Die Kapsel aus `add_capsule_collision()`
         blockt nur den Spieler; der Passant selbst spürt nichts. Derselbe Fallstrick wie
         „Tiere laufen durch Bäume". Zwei Wege: eine Ausweichkraft wie bei den Tieren, oder
         Routen, die nie durch ein Gebäude führen. Ersteres ist ehrlicher, Letzteres billiger.
         **Hinweis:** `get_building_avoidance_push()` existiert seit dem Begleittier-Branch
         bereits — sie ist genau dieser Baustein.
      2. **Sie laufen durcheinander hindurch.** Untereinander gibt es gar keine Prüfung.
      3. **Alle 17 pendeln auf fester Strecke.** Jeder hängt an genau einer der
         `walking_routes` und läuft sie endlos hin und her (≈ `main.gd:1382`); der äußere
         Ring ist ein echter Kreis. Kein Routenwechsel, kein Ziel, kein Grund irgendwohin zu
         gehen. Der Nutzer: „Die sollten eigentlich ein besseres Verhalten haben, vielleicht
         so ein bisschen zufällig." Gehört mit „NPCs gehören zu einem Ort" zusammen gedacht.

### 4. Asset-Quellen klären

- [x] **Recherche erledigt am 2026-09-20** durch den `asset`-Agenten. Der Nutzer: „Das würde
      ich tatsächlich jetzt als Nächstes erstmal angehen. Welche Möglichkeiten haben wir,
      Assets da reinzubauen?" Zum Stil: „Vielleicht bleiben wir beim Stil, vielleicht auch
      nicht, das ist mir eigentlich echt wurscht."
- [ ] **Jetzt zu entscheiden: was wird beschafft?** Arbeitsregel 7 — nichts wird
      heruntergeladen, bevor der Nutzer je Punkt zustimmt. Die fünf Lücken, nach Sicherheit
      sortiert:
      1. **Mülleimer — sicherster Fall.** Das **Kenney Furniture Kit** (CC0) enthält ein
         Modell „Trashcan". Gleiche Familie, gleicher Look, kein Stilrisiko. Aufwand:
         herunterladen, `License.txt` lesen, Ursprungshöhe messen wie bei `PET_Y_OFFSETS`.
      2. **Häuser mit Wänden — braucht gar keinen Download.** Die Wandteile liegen schon
         im Projekt (`assets/kenney_mini_market/`: `wall.glb`, `wall-corner.glb`,
         `wall-door-rotate.glb`, `wall-window.glb`, `floor.glb`, `column.glb`). Reiner
         Code- und Messaufwand. **Empfehlung: zuerst das, es kostet nichts.**
      3. **Schild/Ladentresen — erst im vorhandenen Ordner nachsehen.** Das Mini-Market-Pack
         hat 20 Objekte, die nirgends einzeln gelistet sind. Extern suchen erst bei echter
         Lücke; das Kenney City Kit hätte Schilder, ist aber eine andere Sublinie mit
         größerem Maßstab und knalligeren Farben — würde nebeneinander auffallen.
      4. **Trage-Gegenstände/Werkzeug — machbar, aber teurer als es aussieht.** Kandidaten:
         Kenney Survival Kit (CC0, bleibt in der Familie) oder Quaternius Survival Pack
         (Axt, Schaufel, Rucksack, Messer — bestätigt). Der Aufwand steckt nicht im
         Download: das Modell muss an die **Hand des Charakters** gebunden werden, also an
         einen Bone. Das ist ein neuer Mechanismus, kein Platzieren in der Welt.
      5. **Zigarettenstummel — Empfehlung: NICHT extern beschaffen.** Es gibt kostenlos
         nichts Passendes; einzige Fundstelle sind einzelne Sketchfab-Uploads, meist
         fotorealistisch und fremdlizenziert. Ausgerechnet das Sammelobjekt sieht man aus
         nächster Nähe — hier fiele ein Stilbruch stärker auf als bei jedem anderen Asset.
         Besser: das bestehende prozedurale Mesh in `main.gd` verfeinern (Filterband,
         leichte Krümmung, echte Proportionen nachmessen).
      **Lizenz-Warnung, neu und wichtig:** Quaternius steht **nicht mehr unter CC0**,
      sondern unter einer eigenen „Quaternius Asset License" — kommerziell erlaubt, keine
      Namensnennungspflicht, aber **kein Weiterverkauf als Einzel-Asset**. Für dieses
      Projekt unproblematisch. Aggregatoren wie Poly Pizza zeigen für dieselben Modelle
      teils noch „CC0" an; das ist veraltet. **Beim tatsächlichen Download gilt die
      mitgelieferte Lizenzdatei, nicht der Ruf von früher.**

### 5. Sounds — Platzhalter ersetzen und Ambiente dazu

- [ ] **Zusammengelegt am 2026-09-20** auf Wunsch des Nutzers: „Wir müssen auf jeden Fall
      den Sound angehen — dass die Hintergrundmusik in dem Punkt mit aufgegriffen ist, den
      [separaten Eintrag] kannst du erstmal rauslöschen."
      `create_pickup_sound()` und `create_levelup_sound()` (≈ `main.gd:505`) erzeugen ihre
      Töne zur Laufzeit als `AudioStreamWAV` — der „8-Bit-Platzhalter" aus dem Playtest,
      wörtlich. Es gibt nichts zu ersetzen, es muss beschafft werden. Dazu gehört
      Hintergrundmusik und Ambiente (Wind, Atmosphäre). **Hängt an Punkt 4.**

### 6. Gelände grundsätzlich verbessern

- [ ] Der Nutzer: „Das sieht bis jetzt nur aus wie eine Art halbe Kugel, so Kuppeln halt.
      Die müssen wir verbessern, also Gelände quasi grundsätzlich."
      Deckt sich mit zwei früheren Rückmeldungen („Hügel wirken weird", „muss viel
      dynamischer sein") — drei unabhängige Meldungen zum selben Ding. Inzwischen sind es
      mehrere kleinere Hügel mit geglätteten Normalen, es reicht erkennbar nicht.
      **Vorsicht:** Die Hügel haben eigene Kollision über `create_trimesh_collision()`, und
      der Fallstrick „Meshes zeigen ein Karo-Muster" (`st.index()` + `generate_normals()`)
      hängt direkt daran.

---

## Mittelfristig

Größere, aber klar umrissene Bausteine. Nichts davon ist dringend, alles ist entschieden.

### Welt und Karte

- [ ] **`occupied_positions` trägt zwei Bedeutungen in einem Wert — das hat an einem Tag
      zweimal zugeschlagen.** `mark_occupied(pos, radius)` heißt ursprünglich „hier darf keine
      Deko stehen": ein **Platzierungs**-Abstand, pauschal vergeben, jedes Haus bekommt 6,0
      unabhängig von seiner Größe. Seit dem Begleittier-Umbau liest
      `get_building_avoidance_push()` dieselbe Liste als „hier darf **niemand hinlaufen**".
      Dafür ist der Wert zu groß und nicht gemessen.
      **Zwei belegte Folgen:** Die Katze läuft außen um den Hügel herum statt darüber, weil
      Hügel mit `radius + 2.0` in der Liste stehen (im Playtest gesehen, Ursache nachgewiesen).
      Und ein Passant blieb vor dem Shop stehen, weil sein Wegziel 1,5 m **innerhalb** des
      Sperrkreises lag — die Wegkraft zog hinein, die Ausweichkraft drückte heraus.
      Beides ist einzeln geflickt, über den `allowed_pos`-Parameter, der den Radius am Ziel
      klemmt. **Die Ursache steht weiter.** Sauber wären zwei getrennte Radien: einer fürs
      Platzieren, einer fürs Laufen — Letzterer gemessen statt pauschal, und Hügel gar nicht
      erst als Laufhindernis geführt, weil sie begehbar sind und eigene Kollision haben.
      Das schlägt sonst ein drittes Mal zu.
- [ ] **Dorf-Umbau: Häuser stehen zu weit von der Straße** — `setup_map_layout()` versetzt
      sie über `offset_house_beside_path()` / `offset_house_away_from()` um **10–15 m** von
      den Wegpunkten weg, damit sie dem Schweinegehege und der Zaunlinie nicht in die Quere
      kommen. Folge: kein Haus steht an der Straße, es entsteht kein Dorf. **Vorsicht** —
      diese Abstände sind per Debug-Ausgabe geprüft worden; wer sie verkleinert, muss
      Gehege, Zaun und Wegkacheln neu gegenprüfen.
      Der Nutzer dazu (2026-09-19): „Ich wollte eigentlich so ein Dörfchen erschaffen. Die
      stehen irgendwie alle sehr weit weg voneinander, und da fehlen auch so ein bisschen
      die Wege dahin." Am 2026-09-20 bestätigt: „Generell, die Map kann man verbessern. Da
      müssen wir noch eine gute Gelegenheit finden."
- [ ] **Zu keiner Haustür führt ein Weg** — die `walking_routes` verbinden nur Rondell,
      Hofstraße, Dorfstraße, See und den äußeren Ring. Kurze Stichwege zu den Türen fehlen
      vollständig. Gehört mit dem Punkt darüber in denselben Durchgang.
- [ ] **Mülleimer als Ort, nicht als Automat** — ursprünglich als Idle-Sammler gedacht
      (stationärer Magnet mit eigenem Zwischenzähler). **Entschieden am 2026-09-19:** Die
      Entscheidung „kein Idle-Game" bleibt, der Mülleimer wird umgeformt — er sammelt
      nichts von allein. Er ist ein **Grund, an einen Ort zurückzukehren**, und ein
      sichtbares Zeichen, dass eine Zone gekippt ist: wo ein Eimer steht, liegt weniger
      herum, weil die Passanten ihn benutzen. Das zahlt auf „Sauberkeit verändert die Welt"
      ein statt auf eine Einkommensrate.
      Der Nutzer am 2026-09-20: „Mülleimer als Ort, ja, stimmt — das würde ich gerne
      angehen." Braucht ein Mülleimer-Modell, hängt also an *Jetzt* Punkt 4.
- [ ] **Hütten mit echten Wänden statt offener „Outposts"** — `BUILDING_STRUCTURE` /
      `PLATFORM` / `ROOF` sind offene Gerüstmodelle.
      **Asset-Frage beantwortet (2026-09-19):** Es braucht **keine neuen Assets**. Im
      Mini-Market-Pack liegen `wall.glb`, `wall-corner.glb`, `wall-door-rotate.glb` und
      `wall-window.glb`, dazu `floor.glb` und `column.glb`. Vorbehalt: das sind Laden-Wände,
      die Hütten kommen aus dem Forest-Pack — ob die Stile zusammenpassen, entscheidet erst
      der Blick im Spiel. Maße aus den GLB-Daten messen, nicht schätzen (auch die
      Pfostenpositionen von `BUILDING_STRUCTURE_MODEL`, damit die Wände zwischen die Stützen
      passen). Fallback: Wände aus Box-Meshes selbst zusammensetzen wie beim Zaun-Fix.
- [ ] **Organischere, verschlungenere Wege** — Wege bestehen aktuell aus quadratischen
      Einzelkacheln (`PATCH_DIRT_MODEL`) und wirken dadurch wie ein Blocksystem. Für
      wirklich fließende Kurven braucht es vermutlich eine andere Technik: ein
      zusammenhängendes Straßen-Mesh entlang einer Kurve (`Path3D`/`Curve3D` +
      prozedurale Extrusion) statt Einzelkacheln. **Braucht einen technischen Anlauf** —
      mit den bisherigen Bausteinen nicht nachrüstbar.
- [ ] **Man rutscht durch Bäume und Häuser** — `spawn_model()` gibt jedem Modell Kollision
      per `create_trimesh_collision()` (≈ `main.gd:2289`), also **konkave Dreiecksnetze**.
      Beim Baum ist die ganze Blätterkrone Kollision, und zwar als dünne Haut. Für einen
      `CharacterBody3D` bei 8–11 m/s der schlechteste Fall: man schiebt sich durch Lücken
      und wird wieder herausgedrückt. Einfache Formen wären robuster — Zylinder für den
      Stamm, Box fürs Haus. **Vorsicht:** Die Tiere weichen Bäumen über eine eigene Kraft
      aus, nicht über Kollision; wer die Formen tauscht, muss dort nachsehen.
      Der Nutzer am 2026-09-20: „Ich hab es geschafft, dass ich so ein bisschen durch die
      Häuser geflutscht bin, aber nicht wirklich. Das ist jetzt erstmal nebensächlich."
- [ ] Kollisionsprüfung für Bäume/Hütten/Shop-Deko **gegeneinander** — aktuell wird nur
      der Abstand zu Wegen und zu `occupied_positions` geprüft, Deko kann sich
      untereinander noch leicht überlappen.

### Tiere und NPCs

- [ ] **Rehe staggern und finden ihren Weg nicht** — im Spiel bestätigt (2026-09-20): „Die
      staggern immer noch so ein bisschen rum und kriegen ihr Pathfinding nicht hin, gerade
      durch die Wälder — das ist ein bisschen schwierig." Tiere bewegen sich ohne Physik und
      ohne Pathfinding, nur über die Ausweichkraft von Bäumen (≈ `main.gd:1419`); im dichten
      Wald stehen die Kräfte mehrerer Bäume gegeneinander, das ist die vermutete Ursache.
      Die Herdenkohäsion (Trennungskraft gegen Zusammenhalt) kommt als zweite Kraft dazu.
- [ ] **Fuchs und Hase: der Ablauf sitzt, die Ausführung nicht** — im Spiel bestätigt und
      grundsätzlich für gut befunden. Zwei Nachbesserungen: „Der Hase ist nicht richtig im
      Fuchsmaul drin" (Trageposition messen, nicht schätzen — wie bei `PET_Y_OFFSETS`), und
      „es passiert immer wieder das Gleiche, das könnte man noch ein bisschen ausbauen"
      (Varianz im Ablauf: Pirschen, Fehlschläge, unterschiedliche Absetzorte).
- [ ] **Wegwerf-Inszenierung ausbauen** — im Spiel bestätigt: „funktioniert, ist vielleicht
      noch ein bisschen ausbaufähig, aber im Grunde genommen funktioniert es." Geste,
      Spruch und fallender Müll stehen; was genau fehlt, muss der Nutzer noch benennen.
- [ ] NPCs „gehören" zu einem Ort: fest zu einer Hütte, laufen ab und zu zu einem Ziel,
      bleiben kurz und kehren zurück. Der Baustein „Pause an Wegenden" existiert schon.
      Gehört mit *Jetzt* Punkt 3 zusammen gedacht.
- [ ] **Zufallsevent: Zigarette entzündet einen Baum, NPCs bilden eine Löschkette.**
      Playtest-Idee, ungefähr alle 30 Minuten. Passt zu „die Welt reagiert" und erzählt die
      Folge des Wegwerfens ohne ein Wort Text. Braucht: Auslöser am liegenden Müll,
      Brand-Zustand am Baum, ein Kettenverhalten der NPCs (die laufen bisher nur Routen ab)
      und einen Endzustand. Eigenes System, nichts für nebenbei.
- [ ] **Leute rekrutieren — als Zeichen, nicht als Arbeitskraft.** Playtest-Idee war:
      Rekrutierte bringen selbst Müll weg. Das ist Automatisierung und damit ausgeschlossen
      ([DECISIONS.md](DECISIONS.md), 2026-09-19). Umgeformt: Wer eine Zone sauber hat, zieht
      Leute an, die **mitmachen statt wegwerfen** — sie sind die sichtbare Folge der
      Sauberkeit, kein Einkommen. Gehört zu *Später* Punkt 1.
- [ ] Partikel-/Sound-Feedback, wenn ein Tier zum ersten Mal gerufen wird.
- [x] **Tiere rufen bekommt eine eigene Taste, einen eigenen Namen und zwei Pfeiftöne.**
      Aus dem Playtest mit dem Nutzer (2026-09-23, protokolliert auf dem noch nicht in `main`
      gemergten Branch `docs/playtest-nutzer`): „Ich würde das tatsächlich auf eine andere
      Taste als auf `F` legen, weil das ist sonst sehr verwirrend." Umgesetzt auf
      `feature/tier-rufen-taste-b`:
      1. **Eigene Taste `B`.** `handle_interaction()` fragt jetzt `KEY_B` mit eigener
         Flanke (`b_key_was_pressed`) ab. `F` behält Aufheben und Shop, `B` ist
         ausschließlich für Tiere. Der Zusatz „(zuerst Müll aufheben)" ist bei den
         Tier-Zeilen weg, weil sich `B` mit nichts mehr eine Taste teilt.
      2. **Wort statt „loslassen".** Gewählt: „wegschicken" (HUD: „B drücken, um … wegzuschicken").
         Erwogene Alternativen: „herbeirufen/verabschieden" und „rufen/entlassen" — der
         Nutzer entscheidet, ob eine der beiden Varianten besser passt.
      3. **Zwei Pfeiftöne**, `create_pet_call_sound()` (500→1100 Hz) und
         `create_pet_release_sound()` (1100→500 Hz, exakt gespiegelt), beide über einen neuen
         gemeinsamen Baustein `create_pet_sweep_sound()` nach dem Vorbild von
         `create_pickup_sound()`. Alle Zahlen (Frequenzen, 0,35 s Dauer) sind Vorschläge,
         keine Festlegung — im Code kommentiert, warum genau diese.
      **Nicht angefasst wie angewiesen:** `PET_FOLLOW_DISTANCE` (eigene Aufgabe direkt
      darunter/auf dem genannten Branch).
      **Ungeprüft:** Alles Akustische — ob die Pfeiftöne wie ein Pfeifen statt wie ein Piepsen
      klingen, kann nur im Spiel beurteilt werden. Ebenso das neue Wort im HUD.
      **Für die Fusion wichtig:** Diese Erledigung wurde direkt auf `main` nachgetragen, weil
      der ursprüngliche Aufgabentext nur auf `docs/playtest-nutzer` (bzw. dem Testbranch
      `test/hindernisse`) steht und dort noch nicht in `main` ist. Beim Mergen beider
      Branches kann es deshalb zu einem Konflikt in dieser Datei kommen — bitte beim Merge
      darauf achten, dass der [x]-Stand hier nicht durch die ältere [ ]-Fassung überschrieben
      wird.

### Steuerung, Kamera, HUD

- [ ] **`V`-Sicht taucht beim Aufwärtsblick unter den Boden** (`player.gd`, Third-Person-
      Kamera) — vorbestehender Fehler, unabhängig vom Ducken: Die Third-Person-Kamera hat
      weder Feder noch Raycast gegen den Boden. Schwelle für den Durchbruch liegt stehend
      bei ca. 39° Blickwinkel nach oben, geduckt bei ca. 31°; bei voller Clamp-Grenze liegt
      die Kamera geduckt 1,55 m unter der Bodenoberfläche, also **innerhalb** der 1,0
      Einheiten dicken Bodenbox (Fallstrick „Spieler fällt durch den Boden" in
      [CLAUDE.md](../CLAUDE.md)). **Achtung:** Eine tiefere Kamera aus *Jetzt* Punkt 1
      senkt diese Schwelle weiter.
- [ ] Tastenbelegung im Einstellungsmenü änderbar machen. **Der Ort steht seit 2026-09-20:**
      der Tab „Steuerung" zeigt die neun Belegungen bereits an, `CONTROL_BINDINGS` in
      `main.gd` ist die eine Liste dafür. Was fehlt: Die Tastenabfragen hängen noch fest in
      `player.gd` (`_physics_process`, `_input`) und in `handle_interaction()` /
      `handle_escape_key()` — die müssten sich ihren Wert aus der Liste holen, statt ihn zu
      verdrahten. Godots `InputMap` wäre der saubere Weg, das Spiel fragt bisher aber roh
      über `Input.is_key_pressed()` ab.
- [ ] **Charakterwechsel genauer ansehen** — funktioniert laut Nutzer (2026-09-20) „in
      sich", aber „da müsste man noch ein bisschen nachhaken". Was genau, muss er noch
      benennen. Der Knopf „🧍 Charakter wählen" existiert im Startmenü **und** in den
      Einstellungen (`open_character_select`).
- [ ] **Die rote Färbung des Ausdauerbalkens im Zwangs-Gehen erklärt sich nicht selbst** —
      seit die Beschriftung draußen ist, gibt es keinen Text mehr, an dem man es erklären
      könnte. Ob das überhaupt stört, ist im Spiel noch nicht aufgefallen.
- [ ] Tutorial-Hinweise beim ersten Mal, mit Skip-Button.
- [ ] Minimap oder Kompasspfeil zum Shop.

### Kleinkram

- [ ] Achievements / Statistikbildschirm — braucht zuerst simples Stat-Tracking.
- [ ] Wetter-Effekte (Regen, fallende Blätter) — rein optisch.
- [ ] Tag/Nacht-Zyklus (aktuell feste `ProceduralSkyMaterial`-Beleuchtung).
- [ ] Eigene Outfits/Farben für den gewählten Charakter statt nur Modellauswahl.
- [ ] Schwimmen/Eintauchen am See (aktuell rein dekorativ, man geht nicht unter).
- [ ] ⚠️ Tiere helfen beim Sammeln: Hund/Katze sammeln selbst Müll (sichtbar am Tier, bis zu
      einer Kapazitätsgrenze), der Spieler kann es ihnen abnehmen. **Konflikt:** Helfer, die
      für dich sammeln, sind Idle-Mechanik. Als *Begegnung* („der Hund bringt dir was")
      dagegen passend — das ist ein Unterschied im Gefühl, nicht in der Technik. Erst klären.
- [ ] ⚠️ Mehr Shop-Items / richtige kleine Wirtschaft (Kosten steigen mit Level).
      **Konflikt:** Laut GDD zahlen Upgrades auf **Reichweite und Zugang** ein, nicht auf
      Sammelgeschwindigkeit. „Mehr Wirtschaft" ist damit kein Ziel für sich — erst klären,
      welche Upgrades dich weiter in die Welt bringen.

---

## Später

Große Brocken mit eigenem Charakter. Jeder bekommt **einen eigenen Branch und eine eigene
Unterliste**, keiner wird nebenbei erledigt.

### 1. Sauberkeit verändert die Welt

- [ ] Der größte Baustein und der größte Beweis: Wird ein Gebiet sauberer, verändert sich
      **alles, was sich in echt auch verändern würde** (GDD, Abschnitte 3 und 6) —
      der Müll wird weniger, die Vegetation wächst besser, den Tieren geht es besser
      (mehr zeigen sich, sie lassen einen näher heran).
      Zusammen mit dem Ducken ergibt das:
      `Fluchtdistanz = f(Sauberkeit der Zone, duckt sich der Spieler, Tierart)`.
      Danach fühlt sich Sammeln anders an — es hat eine sichtbare Wirkung statt nur
      einen Zähler.
      Technisch: die Zonen (`FOREST_ZONE_CENTER` etc.), die `pets`-Zustandsfelder und die
      bestehenden Grasbüschel in `main.gd` sind die Ansatzpunkte.
      **Entschieden (2026-09-19):** Sauberkeit **pro Zone** (Hof, Dorf, Fuchs-Zone,
      Einsiedlerhütte, Hügel), nicht global. Die Welt reagiert **in vielen kleinen Stufen**
      (etwa alle 10 %), nicht fließend und nicht an wenigen großen Schwellen. Ein Gebiet
      **verdreckt wieder, aber langsam** — deutlich langsamer, als der Spieler aufräumt.
      **Noch offen:** Wie stark darf sich Tierverhalten ändern — nur zutraulicher, oder
      tauchen wirklich neue Arten auf?

### 2. Kippen-Händler als Figur etablieren

- [ ] Die satirische Figur, die Zigarettenstummel als Zahlung annimmt, weil sie aus dem
      Resttabak neue Kippen dreht (GDD, Abschnitt 4). Etabliert Satire und Wirtschaft in
      einem Zug und macht den Shop zur Figur statt zum Menü. Erklärt nebenbei, **warum
      immer wieder Müll herumliegt** — der Nachschub ist damit erzählt statt behauptet.
      **Vorher klären:** der bestehende Shop-Verkäufer oder eine eigene Figur? Wann merkt
      der Spieler, was der Mann da tut?

### 3. Story-NPCs — jede Geschichte ein eigener Branch

- [ ] **Entschieden am 2026-09-20:** „Story-Elemente würde ich in eigene Branches packen."
      Das GDD nennt „Leute und kleine Geschichten" als eine der vier Belohnungen fürs
      Erkunden und will die Satire über Kommentare transportieren statt über Textwände.
      Bisher ist davon **nichts angelegt** — NPCs laufen nur Wege ab.
      **Erste konkrete Figur (Playtest 2026-09-19):** ein **Story-NPC am Outpost**, der
      Geschichten erzählt. Das wäre „nur einzelne Figuren" statt „alle" — und gäbe dem
      Outpost einen Grund, außer dass er da ist.
      **Der Nutzer will die Form noch selbst ausarbeiten** („darauf würde ich später
      eingehen, wenn ich das Gesamte erkläre"). Bis dahin nicht anfangen: Sprechblasen im
      Vorbeigehen? Dialog auf `F`? Welche Figuren?

### 4. Umweltverschmutzer verprügeln

> **Nachtrag aus dem Playtest mit dem Kumpel (2026-09-22):** Die Figur soll **anheuerbar**
> sein — ein Schlägertrupp, den man auf Müllsünder ansetzt, statt selbst zuzuschlagen. Das
> ändert den Ton spürbar: nicht der Spieler prügelt, er beauftragt. Ob das besser oder
> schlechter zur Satire passt, ist noch nicht entschieden.

- [ ] **Entschieden am 2026-09-20: kommt, aber als eigener großer Branch mit eigener
      Unterliste.** Vorher stand der Punkt als „geparkt, Ton-Frage" auf der Liste — der
      Nutzer hat den Einwand ausgeräumt: „Das soll ja ein bisschen den Frust loslassen
      können, finde ich irgendwie ganz witzig. Das soll ja ein Erwachsenen-Game werden, und
      Erwachsene können das ja relaten, dass das nicht richtig ist, dass man da nur
      verprügelt." Der Ton ist also **gewollt**, nicht ein Versehen.
      „Das würde ich tatsächlich dann irgendwann als eigenen Branch entwickeln. Das kann
      einfach auch eine große To-Do-Liste sein, mit eigenen Funktionen."
      Die Modelle könnten es schon: `attack-melee-right/left` und `attack-kick-right/left`
      sind unter den 32 Animationen. Braucht Treffererkennung, NPC-Reaktionen und Folgen.
      **Wenn es kommt, gehört es als Entscheidung ins GDD**, nicht als Nebenbei-Feature.

---

## Langfristig

- [ ] **Vier angrenzende Gebiete** — an jeder Kante der bestehenden Karte schließt ein
      weiteres Gebiet an, anfangs verschlossen, Zugang wird beim Kippen-Händler bezahlt
      (GDD, Abschnitt 4). Jedes bekommt einen eigenen Charakter: Geheimnis-Ort,
      vermatschter Ort, Höhenunterschiede mit Aussicht, Ort nur für Tiere.
      Der Zaun ist schon die Weltgrenze — Tore darin sind der naheliegende Ansatzpunkt.
      **Der größte Brocken im Projekt.** Vorher sollte die Mitte stehen.
- [ ] Multiplayer.

---

## Wartet auf Entscheidung

Nicht anfangen, bevor der Nutzer entschieden hat. Ergebnis gehört nach
[DECISIONS.md](DECISIONS.md).

- [ ] **Welche Assets werden beschafft?** Die Recherche liegt vor (*Jetzt* Punkt 4), die
      Freigabe fehlt — **je Punkt einzeln**, weil sie unterschiedlich sicher sind:
      Mülleimer (sehr sicher, CC0) · Wände (kein Download nötig) · Schild (erst nachsehen) ·
      Werkzeug (Bone-Attachment nötig) · Zigarettenstummel (Empfehlung: nicht extern).
      Dazu die **Sounds** aus *Jetzt* Punkt 5, für die noch keine Quelle gesucht wurde.
- [ ] **Begleittier-Tempo `COMPANION_FOLLOW_SPEED`** — der `umsetzer` schlägt **9,0** statt
      6,6 vor, weil die Konstante seit dem Umbau etwas anderes bedeutet: nicht mehr das
      Dauer-Folgetempo, sondern nur noch das Aufschließen nach dem Sprengen des Radius.
      9,0 wären rund 50 % über dem Grundtempo (6,0), aber unter dem maximalen Spielertempo
      mit Laufschuhen und Sprint (10,08) — wer wegsprintet, hängt sein Tier ab.
      Der Nutzer hatte den Wert am 2026-09-20 selbst festgelegt, deshalb seine Entscheidung.
- [ ] **Begleittiere streifen nur frei, wenn du stehenbleibst — reicht dir das?** Das ist
      der ehrliche Befund zur ganzen Aufgabe, und er ist keine Frage der Umsetzung, sondern
      der Tempi. Beim **Dauerlauf** verbringt das Tier rund **63 % der Zeit mit Aufschließen**
      und ist nur **1,9 %** der Zeit vor dir. Bleibst du stehen, sind es **43 %** — dann
      nutzt es den vollen 5-m-Radius, läuft um dich herum und erreicht 8,8 Wanderziele pro
      Minute. Ursache: Du gehst 6,0 m/s, das Tier wandert mit 1,0–1,8 m/s. Solange diese
      Schere so steht, gibt es freies Umherstreifen nur im Stehen oder beim Schlendern.
      **Wenn du es auch im Laufen willst**, führt kein Weg daran vorbei, das Wandertempo
      der Begleittiere anzuheben — nicht das Aufschließ-Tempo.
- [ ] **Darf das Begleittier durch Häuser und in Hügel laufen, wenn du danebenstehst?**
      Folge der Regel „wo der Spieler stehen darf, darf auch sein Tier hin": Die Klemmung
      ist ein **Kreis**, deine Position aber eine **Richtung**. Stehst du nördlich der Bude,
      darf das Tier von Süden genauso nah heran — und läuft dabei **durch** die Hütte.
      Bei Hügeln (die mit `radius + 2` als Sperrpunkt eingetragen sind) heißt das: Stehst du
      oben, folgt dir das Tier im Grundriss **in den Hügel hinein**, weil Tiere ihre Höhe
      nie anpassen. Letzteres ist auch auf `main` schon so. Kein Rechenfehler, sondern der
      Preis der Regel — mögliche Auswege wären eine richtungsabhängige Klemmung oder Hügel
      davon auszunehmen.
- [ ] **Soll gehaltenes `F` wiederholt aufheben?** Aus dem Playtest mit dem Kumpel: Jedes
      Stück braucht heute einen neuen Tastendruck. Fürs Aufheben — der häufigsten Aktion des
      Spiels — ist das womöglich zu zäh; für Shop und Tier-Rufen wäre eine Wiederholung
      dagegen falsch. Wenn ja: mit welchem Abstand zwischen zwei Aufhebevorgängen? Ein zu
      kurzer Abstand macht aus dem Umbau wieder das automatische Sammeln, das du abgeschafft
      hast.
- [ ] **Ist das noch „Anschauen"?** Deine Vorgabe war: „Muss mal gucken, dass man die auch
      wirklich anschauen muss." Der `reviewer` sagt dazu klar **nein** — der Test verlangt
      jetzt „in die ungefähre Richtung gedreht stehen", die Kopfneigung geht mathematisch
      gar nicht mehr ein. **Die Zahlen dazu, ausgerechnet statt geschätzt:**
      - Beim Geradeauslaufen ist der Aufsammel-Korridor **2,44 m breit** — das alte
        automatische Einsammeln erwischte **2,26 m**. Der neue Test ist also sogar etwas
        **großzügiger** als die Automatik, die du abschaffen wolltest.
      - **Bei 36,7° wären beide exakt gleich breit.** Darunter bist du strenger als früher,
        darüber großzügiger. Die vorgeschlagenen 40° liegen bewusst darüber, 35° hätten
        2,17 m ergeben.
      - Was den Unterschied zur Automatik trotzdem trägt, ist **nicht der Blick, sondern die
        Zeit**: Im Gehen hast du 0,32 s pro Stück, im Sprint 0,23 s, mit Laufschuhen 0,19 s.
        Seitlich schrumpft es schnell — 0,9 m daneben nur noch 0,10 s. Im Vorbeirennen ist
        Aufheben ein Reaktionstest; wer zuverlässig sammeln will, bleibt stehen.
      **Warum nicht einfach zurück zum Zielen:** Der alte 3D-Test deckte in Ego-Sicht bei
      waagerechtem Blick **0,000 m²** ab und verlangte für jedes Stück 10–50° Kopfsenkung —
      und war in `V`-Sicht gleichzeitig wirkungslos. Wer das Zielen zurückwill, braucht einen
      Pitch-Anteil **und** eine Sonderbehandlung der `V`-Sicht, wo die Kamera 3,2 m hinter
      dem Kopf sitzt. Das ist eine Entscheidung, keine Reparatur.
- [ ] **Bleibt Ducken noch Ducken?** Durch die neue Kamerahöhe fällt der Kamerahub beim
      Ducken von 0,35 m auf **0,173 m** — halbiert. Die Kapsel schrumpft weiterhin um 0,5 m.
      Die Herleitung ist sauber (gemessene Absenkung des Kopf-Bones in der `crouch`-
      Animation), aber eine richtige Rechnung kann ein schlechtes Ergebnis liefern: Ducken
      ist ein Kernstück aus Aufgabe 2 und zahlt laut GDD aufs Anschleichen an Tiere ein.
      Wenn der Blick kaum noch sinkt, fehlt dem Ducken das Gefühl. **Nur im Spiel zu
      beurteilen.**
- [ ] **Wofür ist der Magnet jetzt da?** Seit das Sammeln manuell ist, hat das Item seinen
      Sinn verloren: Es zieht Müll an einen heran, damit die Automatik ihn einsammelt — und
      die Automatik ist jetzt ein *anderes*, teureres Item. Als Zwischenlösung wirkt die
      Magnetkraft nur noch zusammen mit dem Ladungsballon (Vorschlag des `umsetzer`, nicht
      entschieden). Die eigentliche Frage ist deine: Bleibt der Magnet eine Vorstufe zum
      Ballon, wird er etwas anderes, oder fliegt er raus? Laut GDD sollen Upgrades auf
      **Reichweite und Zugang** einzahlen, nicht auf Sammelgeschwindigkeit — das spricht
      gegen beide in ihrer heutigen Form.
      **Was die Zwischenlösung für dich heißt:** Wer den Magnet (90) hat und den Ballon
      (300) nicht, besitzt ein Upgrade, das **nichts tut**. Die einzige Erklärung steht im
      Shoptext, den man nur beim Einkaufen sieht. In einem **alten Spielstand verliert ein
      bereits gekaufter Magnet ohne jede Ankündigung seine Funktion.** Der `reviewer` hat
      die Kopplung technisch als sauber bestätigt — das hier ist kein Fehler, sondern die
      Folge, die du kennen solltest.
- [ ] **Der Ladungsballon ist per Definition Automatisierung.** Du hast ihn entschieden,
      also bleibt er — aber `GDD.md` (Abschnitt 2) und dieser Liste zufolge sollte es ihn
      nicht geben. **Eines von beidem muss nachgezogen werden**, sonst beschreiben die
      Dokumente ein anderes Spiel als das gebaute. Befund des `reviewer`, ausdrücklich als
      Hinweis gemeldet, nicht als Beanstandung.
- [ ] **Die Zahlen am manuellen Aufheben** (siehe *Jetzt* Punkt 2). Alles Vorschläge des
      `umsetzer`, ausdrücklich keine Festlegungen, und alles nur im Spiel beurteilbar:
      - **Aufheb-Reichweite 2,0** (vorher 1,3 als Sammelradius). Das „Köcher"-Upgrade
        skaliert sie weiter auf 3,5.
      - **Blickkegel 35° Halbwinkel** (70° gesamt). Zu eng = man bückt sich umsonst, zu
        weit = das „Anschauen" ist bedeutungslos.
      - **Ladungsballon: Preis 300, letzter Listenplatz.** Der Nutzer wollte „mal gucken,
        welcher Skill-Level" — der Listenplatz ist aber **technisch nicht ganz frei**, siehe
        das Bool-Array unter *Was gerade läuft*. Frei ist, an welcher Stelle er im Shop
        *angezeigt* wird und was er kostet.
      - **`F`-Rangfolge:** Shop schließen → Müll aufheben → Tier loslassen → Shop öffnen →
        Tier rufen. Begründung: Aufheben ist die häufigste Aktion, sonst lässt man aus
        Versehen sein Tier los, nur weil zufällig Müll danebenliegt.
- [ ] **Was fehlt der Wegwerf-Inszenierung?** Sie funktioniert, der Nutzer nennt sie
      „ausbaufähig" — woran genau, muss er benennen.
- [ ] **Was genau klemmt am Charakterwechsel?** „Funktioniert in sich, aber da müsste man
      noch ein bisschen nachhaken."

---

## Ungeprüft

Gebaut, aber im laufenden Spiel noch nicht angesehen. Der `playtest`-Agent arbeitet diese
Liste ab. **Am 2026-09-20 deutlich geschrumpft:** Der Nutzer hatte den Großteil längst
gespielt, es war nur nie hier eingetragen.

- [ ] **Läuft ein Begleittier sichtbar in ein Haus, den Shop, den Teich oder das Gehege?**
      Das Umherstreifen selbst ist am 2026-09-22 im Spiel bestätigt. Offen bleibt nur die
      Kehrseite der Klemmregel — rechnerisch ist klar, dass es in Spielernähe passieren
      *kann* (siehe *Wartet auf Entscheidung*); ob man es sieht, ist eine andere Frage.
- [ ] **Fühlt sich Ducken noch nach Ducken an?** Der einzige Punkt der Kamera-Aufgabe, den
      der Playtest vom 2026-09-22 **nicht** beantwortet hat. Der Blick sinkt beim Ducken nur
      noch 17 cm statt 35 cm, während die Kapsel weiter um 50 cm schrumpft. Ducken zahlt
      laut GDD aufs Anschleichen an Tiere ein — wenn der Blick kaum noch sinkt, fehlt ihm
      das Gefühl.
- [ ] **Die Randfälle am Aufheben** — das Aufheben selbst ist am 2026-09-22 im Spiel
      bestätigt. Offen: Kommt man am Shop noch an den Verkäufer, wenn dort Müll liegt?
      Bricht der Beschreibungstext des Ladungsballons im schmalen Shop-Panel sauber um
      (Labels brechen dort nicht um, der Text wurde deshalb kurz gehalten)? Sitzt der auf
      zwei Zeilen vergrößerte Hinweiskasten sauber, auch bei 200 % UI-Größe?
- [ ] **UI bei 200 %** — die Aufklapplisten (Auflösung, UI-Größe) bei 200 % UI-Größe:
      erscheinen sie an der richtigen Stelle und in der richtigen Größe? Eingebettete Popups
      sind in Godot bei aktivem Content-Scaling eine bekannte Schwachstelle und headless
      nicht prüfbar (Befund des `reviewer` vom 2026-09-20). Der Rest der UI-Skalierung ist
      bestätigt.
- [ ] **Welche UI-Stufe ist die richtige Voreinstellung?** Das Spiel startet auf 100 %.
- [ ] **Müll-Nachschub im Gleichgewicht?** Die Passanten werfen ~11 Stück pro Minute, der
      Grundbestand liegt bei 50, die Obergrenze bei 110. Bestätigt ist, *dass* es
      funktioniert; ob die Zahlen sich richtig anfühlen, ist nicht beurteilt. Wird die
      110er-Grenze je erreicht, wirft niemand mehr — das müsste auffallen.
- [ ] **Wiederholen sich die Wegwerf-Sprüche spürbar?** Die Auswahl ist reines `randi()`
      ohne Wiederholungsschutz. Ein paar Sprüche sind im Spiel gesehen und für gut befunden.
- [ ] Kartenlayout (Hof, Dorf, Fuchs-Zone, Einsiedlerhütte, Hügel) ist rechnerisch geprüft,
      aber nie als Ganzes im Spiel beurteilt worden.
- [ ] Hasen-Timing ist nach Gefühl gewählt, nicht getestet.
- [ ] Food-Deko-Platzierung am Marktstand ist grob geschätzt (Tischgröße nicht vermessen).

**Am 2026-09-20 vom Nutzer im Spiel bestätigt und hier gestrichen:** Sprint/Ausdauer/Ducken,
UI-Skalierung, Sprung und Grundtempo, Wegwerf-Inszenierung (funktioniert, siehe
*Mittelfristig*), die 16 Wegwerf-Sprüche, Charakterwechsel (funktioniert in sich, siehe
*Mittelfristig*), Müllursprung bei den Passanten, Hügel-Kollision (man läuft sauber
darüber), Fuchs-jagt-Hase (funktioniert, zwei Nachbesserungen unter *Mittelfristig*).
Rehe wurden geprüft und sind **nicht** in Ordnung — eigener Eintrag unter *Mittelfristig*.

---

## Anmerkungen

Beobachtungen, die keine Aufgabe sind — noch nicht, vielleicht nie. Nichts davon ist
dringend, nichts davon blockiert etwas.

- **Die Ego-Kamera sitzt möglicherweise etwas zu niedrig.** Aus dem Playtest vom
  2026-09-22: „Kamera ist evtl. etwas zu niedrig." Der Nutzer hat die Aufgabe im selben
  Zug ausdrücklich als **gelöst** eingestuft — das hier ist eine Anmerkung für später,
  kein offener Punkt.
  Zum Nachschlagen, falls es je angefasst wird: `CAMERA_BASE_HEIGHT` steht auf **0,266**,
  hergeleitet aus der gemessenen Augenposition der Modelle (0,4832 Modell-Einheiten ×
  `CHARACTER_SCALE`, minus Spielerursprung 0,7). Die Zahl ist also **nicht geschätzt** —
  wer sie anhebt, weicht bewusst von der Messung ab und sollte dazuschreiben, warum. Eine
  mögliche Erklärung fürs Gefühl: Die Figuren sind nur ~1,4 m groß, die Augen liegen bei
  69 % der Körperhöhe (beim Menschen sind es ~93 %) — die Modelle haben sehr große Köpfe.
- **`THIRD_PERSON_HEIGHT` ist bei 1,3 geblieben.** Die `V`-Sicht schaut der 1,4 m großen
  Figur damit praktisch auf den Scheitel. War nicht Teil der Kamera-Aufgabe und ist nie
  bemängelt worden — fällt nur auf, wenn man beide Ansichten direkt vergleicht.

---

## Stand der Branches (2026-09-22)

**`main` ist auf dem aktuellen Stand, es ist nichts mehr offen.** Zuletzt gemergt:
`fix/kamera-augenhoehe`, `feature/manuelles-aufheben`,
`feature/begleittier-frei-umherstreifen` (über den Spiel-Branch `test/alles-zusammen`)
und `docs/aufgabenliste-neu`.

`test/alles-zusammen` war ein reiner Spiel-Branch, um alles in einem Durchgang testen zu
können — er hat seinen Zweck erfüllt und darf weg.

`feature/multiplayer` und `feature/hintergrundmusik` liegen weiter herum, sind aber nur
ältere Stände: beide Konzeptnotizen sind in `main` enthalten. Löschen darf sie der Nutzer.

Merges gibt weiterhin ausschließlich der Nutzer frei (Arbeitsregel 2), und vor jedem Merge
läuft der `reviewer` (Arbeitsregel 8). Beides ist hier eingehalten worden: Jeder der drei
Code-Branches hat mindestens eine Prüfrunde durchlaufen, zwei davon mehrere.

## Erledigt

### Grundsystem
- [x] Bewegung, Springen, Kamera, First-/Third-Person-Wechsel (`V`)
- [x] Müll sammeln + Zähler, Level-System mit 10 Rängen, Popup, Fortschrittsbalken
- [x] Shop mit 4 Upgrades (Köcher, Laufschuhe, Magnet, Greifzange)
- [x] Einstellungsmenü (`ESC`): Auflösung, Vollbild, V-Sync, Sensitivität, Sichtfeld
- [x] Sound-Effekte + Partikel beim Einsammeln
- [x] Echte Charaktermodelle mit Animationen (12 Varianten, Verkäufer-NPC am Shop)
- [x] Charakterauswahl-Bildschirm, Hauptmenü/Startbildschirm
- [x] F3-Debug-Overlay, Speichern/Laden
- [x] Zaun als Weltbegrenzung
- [x] Kollision zwischen Spieler und NPCs/Tieren/Tresen
- [x] Müll mit unterschiedlicher Wertigkeit (Kippen 1, Obst 3, Essen 6 Punkte)

### Welt & Karte
- [x] Kartenlayout nach Nutzerskizze: Hof oben links (2 Häuser, Zuhause von Hund/Katze),
      Dorf unten links (5 Häuser um das Schweinegehege, eigene Dorfstraße), Fuchs-Zone
      bewusst überlappend mit der Wiese, abgelegene Einsiedlerhütte ohne Weganschluss
- [x] Wald dichter, mit echter Größenvarianz statt fast gleicher Baumhöhen
- [x] Wiese mit zusätzlichen Grasbüscheln, damit sie nicht leer wirkt
- [x] Mehrere organisch abgerundete Hügel mit eigener Kollision
- [x] See mit unregelmäßigem Umriss und sandigem Ufer
- [x] Wegweiser-Schild am Rondell, Shop-Schild direkt an der Bude statt auf eigenen Pfosten

### Tiere & NPCs
- [x] Reh-Fluchtverhalten: flieht auch vor Passanten, mit Herdenkohäsion und Trennungskraft
- [x] Hasen mit eigenem „skittish"-Verhalten (kurzer Hopser zur Seite)
- [x] Fuchs jagt Hase: pirschen, fangen, in die eigene Zone tragen, freilassen, Cooldown
- [x] Tiergrößen artgerecht gestaffelt und insgesamt größer
- [x] Passanten bleiben an Wegenden 3–8 s stehen statt sofort umzudrehen
- [x] Sanftes Drehen statt hartem Richtungswechsel
- [x] Ausweichkraft, damit Tiere nicht durch Bäume laufen

### Behobene Fehler
Ursache und Lösung stehen unter *Bekannte Fallstricke* in der [CLAUDE.md](../CLAUDE.md).

- [x] Zaun: Kacheln werden mit exakt dem Versatz aneinandergereiht, bei dem sich die
      eigenen Pfosten decken (aus der GLB-Vertexgeometrie vermessen), Rest symmetrisch
      auf beide Ecken verteilt
- [x] Hügel: Karo-Muster durch `st.index()` + `generate_normals()` ersetzt
- [x] Hügel landete im Shop/Teich — Abstandssuche rechnet jetzt die eigene Größe mit
- [x] Wege liefen mitten durch Häuser — `house_edge()` schneidet den letzten Abschnitt ab
- [x] Weg lief durch den See — Wegpunkt weiter nördlich gesetzt
- [x] Wegkacheln überlappen stärker + zufällige Rotation gegen sichtbare Risse
- [x] Tiere schwebten — `PET_Y_OFFSETS` pro Art statt eines gemeinsamen Werts
- [x] Passanten liefen nach hartkodierten Alt-Koordinaten
- [x] Ego-Arme entfernt, der animierte Charakter übernimmt das in Third-Person
- [x] Auflösungs-Fix
