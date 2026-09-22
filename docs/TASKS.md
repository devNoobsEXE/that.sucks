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

## Was gerade läuft

Gebaut, auf eigenen Branches, **noch nicht gemergt**. Merges gibt ausschließlich der
Nutzer frei (Arbeitsregel 2), davor läuft der `reviewer`.

> **Playtest vom 2026-09-22:** Der Nutzer hat alle drei Branches zusammen auf
> `test/alles-zusammen` gespielt (reiner Spiel-Branch, nicht zum Mergen — die drei
> Einzelbranches bleiben maßgeblich). **Drei von vier Punkten sind im Spiel bestätigt:**
> manuelles Aufheben klappt, Kamerahöhe passt, Begleittier-Umherstreifen klappt.
> Offen geblieben ist nur, ob sich Ducken noch nach Ducken anfühlt.

- [~] **Begleittiere streifen frei im Radius mit** (`feature/begleittier-frei-umherstreifen`,
      drei Commits) — **nachgebessert, nachgeprüft: drei von vier Befunden belegt behoben,
      der vierte nur halb. Geht noch eine Runde.**
      **Belegt behoben** (nachsimuliert mit derselben kalibrierten Nachbildung): Das Tier
      löst sich vom alten Ziel (im Stehen 2,90 m mittlerer Abstand und 4,5 erreichte Ziele,
      statt festgeklebt bei 5,92 m und null Zielen). Der Hof-Fall fiel von 41,1 auf 18,3 m
      Weg, der 252-m-Hügelfall auf 17,1 m. Die `F`-Verzögerung von bis zu 6,02 s auf **einen
      Frame**.
      **Offen:** Der Aufschließ-Zweig hat dieselbe Sackgasse wie der Wander-Zweig, dort aber
      **ohne jeden Ausweg** — `catching_up` bleibt stehen, kein Timer, kein neues Ziel. Das
      Tier vibriert dann mit 9 m/s auf der Stelle (270 m Weg, 0 m Versatz) oder steht
      bewegungslos mit Lauf-Animation. In Walddichte trifft das **69 %** der Lagen. Die
      Falle steckte schon vorher im Code, aber die Hysterese hat das 3–6-m-Band in genau
      diesen ungeschützten Zweig verschoben, und 9 m/s zucken siebenmal auffälliger als 1,4.
      **Die Nachbesserung (2026-09-20):** Hysterese über ein Flag `catching_up` — Aufschließen
      beginnt bei 6,0 m und endet erst bei `PET_FOLLOW_RESUME_DISTANCE` **3,0 m** (neuer Wert,
      ebenfalls nur ein Vorschlag); beim Verlassen des Aufschließ-Zweigs werden Zustand und
      Ziel hart zurückgesetzt, damit kein altes Ziel hinter dem Spieler weiterverfolgt wird.
      `get_building_avoidance_push()` bekommt die Spielerposition als zweites Argument und
      klemmt den Sperrradius auf `min(occupied.radius, Abstand des Spielers zum Punkt)` —
      **wo der Spieler stehen darf, darf auch sein Tier hin.** Der Idle-Zweig setzt jetzt
      immer die Idle-Animation, und wenn Zielrichtung und Ausweichkraft sich aufheben, wird
      das Ziel aufgegeben statt bewegungslos weiterzu„laufen". `follow_pet()` setzt beim
      Rufen aktiv zurück, damit `F` nicht bis zu 6 s wirkungslos bleibt.
      Der ursprüngliche Stand war: `update_pet_follow()` ruft innerhalb von 6,0 m die
      Wanderlogik auf und verschiebt deren Zonenzentrum jeden Frame auf den Spieler; erst
      beim Sprengen des Radius wird gezielt aufgeschlossen. `PET_FOLLOW_STOP_DISTANCE` ist
      ersatzlos entfallen, neu ist `get_building_avoidance_push()` gegen Häuser/Shop/Teich/
      Gehege.
      **Die vier Befunde, die dazu geführt haben** (alle am Schreibtisch per
      60-Hz-Simulation nachgemessen, keine Vermutungen — die Nachprüfung läuft mit derselben
      Methode):
      1. *Schwer:* Das Tier streift **gar nicht frei** — beim Zweigwechsel werden `state`
         und `target` nicht zurückgesetzt, ein altes Wanderziel hinter dem Spieler bleibt
         gültig. Das Tier pendelt zwischen 1,4 und 9,0 m/s und klebt bei **5,9 m** statt bei
         1,8 m. In 20 s Geradeauslauf **kein einziges Wanderziel erreicht**. Gebraucht wird
         eine Hysterese: aufschließen bis deutlich unter den Radius, nicht bis exakt darauf.
      2. *Schwer:* Die Gebäudekraft drückt das **gerufene** Tier aus Hof, Shop und Hügeln
         heraus, weil der Spieler sich selbst in diesen Kreisen aufhält. Am Hof läuft der
         Hund nach dem F-Druck **rückwärts weg**; am Hügel rennt er 252 m in 30 s, ohne
         anzukommen. Nebenbefund: `occupied.radius` ist der Platzierungs-Sperrradius, kein
         Bauwerksmaß — und der geplante Dorf-Umbau dreht genau an diesen Werten.
      3. *Mittel:* Walk-Animation läuft bis zu 6 s weiter, während das Tier still steht.
      4. *Mittel:* Der Idle-Timer friert beim Aufschließen ein — nach dem F-Druck passiert
         bis zu 6 s lang sichtbar nichts. Das ist schlechter als der Stand in `main`.
      **Offene Entscheidung:** `COMPANION_FOLLOW_SPEED` 6,6 → **9,0** ist ein Vorschlag des
      `umsetzer`, vom Nutzer noch nicht bestätigt — er hatte den Wert am selben Tag zweimal
      selbst festgelegt. Der `reviewer` hält die Zahl für rechnerisch stimmig, die
      Begründung im Kommentar aber für falsch (9,0 m/s sind 32 km/h, also voller Lauf, kein
      Trab) — und rät, sie erst nach Befund 1 zu beurteilen, weil man sonst nur das Zittern
      sieht statt des Tempos.
- [~] **Kamera sitzt über dem Kopf statt im Kopf** (`fix/kamera-augenhoehe`, ein Commit) —
      **gebaut, liegt beim `reviewer`.** Nur `player.gd`.
      **Gemessen statt geschätzt:** Die Charaktermodelle haben keine gezeichneten Gesichter,
      aber die Augen existieren als echte Geometrie im `head-mesh` — erkennbar an ihrer
      blaugrauen/weißen Vertexfarbe gegen die warme Hautfarbe drumherum. Die Wolke liegt bei
      **0,4832** Modell-Einheiten, bei zwei unbedeckten Modellen identisch.
      `CAMERA_BASE_HEIGHT` 0,85 → **0,266** (0,4832 × `CHARACTER_SCALE` 2,0 = 0,9664 m ab
      Boden, minus Spielerursprung 0,7). `CROUCH_CAMERA_HEIGHT` 0,5 → **0,093**, hergeleitet
      aus der gemessenen Kopf-Bone-Absenkung der `crouch`-Animation.
      **Das ist eine Absenkung um 58 cm** — deutlich mehr als der Richtwert „Richtung 0,6"
      aus der Aufgabe. Der `umsetzer` hat das von sich aus hervorgehoben, statt es
      stillschweigend so zu lassen. Richtig ist es rechnerisch; wie es sich anfühlt, kann
      nur das Spielen zeigen.
      **Nebenbei:** `player.tscn` hatte noch `y=0.85` als Node-Default stehen — der
      allererste Frame hätte den alten Wert gezeigt. `_ready()` setzt die Höhe jetzt aktiv,
      ohne Hand-Edit an der `.tscn`.
      **Miterledigt, wenn die Prüfung es bestätigt:** Zwischen Spieler, Passanten, Verkäufer
      und Einsiedler gibt es **keine** Größeninkonsistenz — gleiche Modelle, gleiche
      Skalierung, gleiche Fuß-auf-Boden-Konvention. Die Streuung von 1,343 bis 1,586 m kommt
      allein von den Frisuren und gilt für Spieler wie NPCs. Das „viel größer wirken" kam
      ausschließlich von der freischwebenden Kamera.
- [~] **Manuelles Aufheben mit `F`** (`feature/manuelles-aufheben`, drei Commits) — **gebaut,
      geprüft, nachgebessert, liegt in der Nachprüfung.**
      **Behoben:** Die Magnetkraft wirkt nur noch zusammen mit dem Ladungsballon (Vorschlag,
      siehe Entscheidungsliste). Der Blicktest misst jetzt die **Gier-Drehung des Spielers**
      statt der Kamerarichtung und projiziert auf die Waagerechte — dadurch verhalten sich
      Ego- und `V`-Sicht gleich; neuer Vorschlagswert **40°** statt 35°. Die `F`-Rangfolge
      gilt nur noch für den Tastendruck, die Aufforderungen stapeln sich zeilenweise im HUD.
      `CONTROL_BINDINGS` nennt das Aufheben. Der Ballon sammelt beim Kauf auch schon
      überlappenden Müll ein. Fallender Müll lässt sich nicht mehr aus der Luft pflücken.
      **Nachgeprüft: alle Korrekturen tragen.** Offen bleibt eine Frage, die der `reviewer`
      ausgerechnet hat — siehe *Wartet auf Entscheidung*, „Ist das noch Anschauen?".
      **Die Befunde, die dazu geführt haben** — handwerklich war der Bau sauber, aber zwei
      davon waren schwer:
      1. **Magnet und manuelles Aufheben arbeiten gegeneinander.** `apply_magnet_pull()`
         zieht Müll an die Kapselmitte auf 0,7 m und stoppt erst bei 0,1 m — bisher
         folgenlos, weil die Automatik ihn bei 1,3 m eingesammelt hat. Jetzt klebt bei jedem,
         der den Magnet (90) hat, aber nicht den Ballon (300), ein mitwandernder Haufen
         83–86° unter der Blickachse. Der gewinnt gegen alles, was man anpeilt, der Zähler
         sinkt kaum, `active_cigarettes` läuft gegen `MAX_CIGARETTES = 110` — **und ab da
         wirft kein Passant mehr etwas weg.** Das tötet die Wegwerf-Inszenierung.
      2. **Der Blickkegel wirkt in Ego- und `V`-Sicht völlig verschieden.** Die Reichweite
         wird ab dem Spieler gemessen, der Winkel ab der Kamera. In **Ego** liegt selbst der
         äußerste Müll 38,2° unter der Achse — **mit geradem Blick lässt sich gar nichts
         aufheben**, und die Aufforderung erscheint nie. In **`V`-Sicht** deckt derselbe
         Kegel alles im Meter-Umkreis um die Füße ab, der Blicktest ist dort **wirkungslos**.
         Genau die Absicht der Aufgabe fällt damit in der Third-Person-Sicht aus.
      Dazu vier mittlere: Die `F`-Rangfolge blockiert Shop und Tier-Loslassen (`return`, bevor
      die anderen Aufforderungen geprüft werden); **`CONTROL_BINDINGS` erwähnt das Aufheben
      nicht** — die häufigste Aktion des Spiels steht nirgends, seit die HUD-Zeile raus ist;
      der Ballon greift nicht für Müll, der beim Kauf schon in der Kugel liegt; Müll lässt
      sich mitten im Wurf aus der Luft pflücken.
      **Kein Konflikt** mit dem Kamera-Branch — die niedrigere Kamera entschärft den Kegel
      sogar.
      Gebaut ist: Müll wird nur noch aufgehoben, wenn er in Reichweite liegt
      **und** man ihn ansieht. Neue Funktion `find_nearby_litter()`, Reichweite von 1,3 auf
      **2,0** angehoben (`PICKUP_RADIUS_BASE`, die alte Sammelkugel `pickup_shape` ist von
      „Sammelradius" zu „Aufheb-Reichweite" umgewidmet), Blickkegel **35° Halbwinkel**.
      `cigarette.gd` sammelt nur noch bei gesetztem `auto_collect_enabled` ein (Standard
      aus). Das Automatik-Upgrade heißt **„Ladungsballon"**.
      **Ein technischer Zwang, der die Shop-Reihenfolge mitentscheidet:** Gekaufte Upgrades
      liegen im Spielstand als reines **Bool-Array nach Index**. Ein neues Upgrade mitten in
      die Liste einzuschieben würde alte Spielstände falsch zuordnen — Anhängen am Ende war
      die einzig sichere Position. Das schränkt die Entscheidung „welcher Skill-Level ist es"
      ein: Die *Anzeige*-Reihenfolge im Shop ist frei wählbar, die *Speicher*-Reihenfolge
      nicht. (Wird vom `reviewer` gerade gegengeprüft.)
- [~] **Asset-Quellen jenseits Kenney.nl** — Recherche beim `asset`-Agenten, siehe *Jetzt*,
      Punkt 4.

---

## Jetzt

Vom Nutzer am 2026-09-20 als das Nächste benannt. Von oben nach unten.

### 1. Kamera sitzt über dem Kopf statt im Kopf — **dringend**

- [~] Der Nutzer: „Die Kamera ist generell über dem Kopf und nicht im Kopf. Das muss man
      dringend beheben, weil man wirklich viel größer [wirkt] als alle anderen."
      Nachgerechnet: Auge bei 1,55 m über dem Boden, Figur 1,40 m hoch, also **15 cm
      darüber**; geduckt sind es 30 cm. `CAMERA_BASE_HEIGHT` müsste Richtung 0,6 statt 0,85
      — **vorher die echte Modellhöhe messen**, nicht schätzen. Die Duck-Höhe
      (`CROUCH_CAMERA_HEIGHT`) gehört in denselben Zug, sonst stimmt danach die eine und
      die andere nicht.
      **Miterledigt:** „Charaktergrößen wirken inkonsistent" hängt genau hier dran. Der
      Nutzer hat entschieden: „Sie können grundsätzlich erstmal alle gleich groß sein, das
      finde ich in Ordnung. Nur ich selbst bin halt viel größer — weil die Kamera über dem
      Kopf hängt." `CHARACTER_SCALE` wird also **nicht** angefasst, nur nachgemessen.

### 2. Manuelles Sammeln statt automatisch

- [~] **Entschieden am 2026-09-20**, war vorher offen. Der Nutzer: „Ich würde das
      automatische Sammeln erstmal jetzt in manuelles Sammeln umändern. Vielleicht, dass man
      mit F die Dinger vom Boden aufhebt. Muss mal gucken, dass man die auch wirklich
      anschauen muss. Vielleicht könnte die Hitbox von den Zigaretten ein bisschen größer
      sein. Und dann ist der Automatismus quasi der erste Skill-Level, den man kaufen kann.
      Oder vielleicht sogar nicht der erste."
      Damit ist der Punkt *Automatisches vs. manuelles Sammeln* aus „Wartet auf
      Entscheidung" heraus. **Gebaut am 2026-09-20**, liegt beim `reviewer` — Einzelheiten
      unter *Was gerade läuft*. **Fünf Zahlen und eine Rangfolge warten auf dich**, alle
      unter *Wartet auf Entscheidung*.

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

## Stand der Branches (2026-09-20)

Offen, noch nicht gemergt — jeder wartet auf den `reviewer` und danach auf den Nutzer:

- `docs/aufgabenliste-neu` — diese Neugliederung samt `DECISIONS.md`, `ASSETS.md` und dem
  nachgetragenen CLAUDE.md-Fallstrick
- `feature/begleittier-frei-umherstreifen` — Begleittiere streifen frei im Radius.
  **Vom `reviewer` durchfallen lassen**, wird gerade nachgebessert
- `feature/manuelles-aufheben` — Müll mit `F` aufheben. Gebaut, nachgebessert, in der
  Nachprüfung
- `fix/kamera-augenhoehe` — Kamera auf die gemessene Augenhöhe. Gebaut, liegt beim
  `reviewer`

**Achtung beim Mergen:** `docs/aufgabenliste-neu` und `feature/begleittier-frei-umherstreifen`
fassen beide `docs/TASKS.md` und `docs/DECISIONS.md` an — das gibt einen Konflikt. Er ist
inhaltlich harmlos (die Neugliederung enthält den Stand des anderen Branches bereits), aber
er muss von Hand aufgelöst werden.

Zuletzt in `main` gemergt: `fix/playtest-ui-und-tempo` — die fünf Sofort-Punkte plus den
zweiten Durchgang (Sprung, Grundtempo, Steuerungs-Tab), neun Commits.

`feature/multiplayer` und `feature/hintergrundmusik` liegen noch herum, sind aber nur
ältere Stände: beide Konzeptnotizen sind in `main` enthalten. Löschen darf sie der Nutzer.

Merges gibt weiterhin ausschließlich der Nutzer frei (Arbeitsregel 2).

---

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
