# Aufgaben

Einzige Aufgabenliste des Projekts. Die frühere `idle-game/TODO.md` ist hierin
aufgegangen und wurde entfernt (Inhalt bleibt in der Git-Historie bis `prototyp-v1`).

**Für Agenten:** Der `umsetzer` nimmt sich **genau eine** Aufgabe, arbeitet sie auf einem
eigenen Branch ab, aktualisiert danach diese Datei und committet. Aufgaben unter
*Wartet auf Entscheidung* werden **nicht** angefasst, bevor der Nutzer entschieden hat.

Status: `[ ]` offen · `[~]` in Arbeit · `[x]` erledigt ·
⚠️ = steht im Verdacht, gegen das Konzept zu arbeiten

**Wer hier frisch einsteigt:** oben *Sofort dran* (gebaut, wartet auf den ersten Blick im
Spiel), unten *Stand der Branches* (was gemergt ist und was noch offen wäre).

> **⚠️ Seit dem Konzept-Interview am 2026-09-19 gilt: Das hier ist kein Idle-Game.**
> Kern ist Erkunden; Sammeln ist Währung für Zugang zur Welt, kein Selbstzweck
> (siehe [GDD.md](GDD.md)). Mehrere Aufgaben unten stammen aus der Zeit davor und zahlen
> auf eine Idle-Wirtschaft ein, die es nicht geben soll. Sie sind mit ⚠️ markiert und
> **vor der Umsetzung mit dem Nutzer zu klären** — nicht einfach abarbeiten.

---

## Sofort dran — umgesetzt am 2026-09-20, noch nicht gespielt

**Alle fünf Punkte sind gebaut** (Branch `fix/playtest-ui-und-tempo`). Sie waren vom Nutzer
freigegeben, es fehlte nur die Umsetzung. ⚠️ **Rein rechnerisch geprüft** — Syntaxprüfung,
Headless-Lauf und Messungen am laufenden Szenenbaum sind sauber, gesehen hat es niemand.
Siehe Abschnitt *Ungeprüft*.

- [x] **UI ist auf 4K zu klein** — `window/stretch/mode` stand tatsächlich auf dem Standard
      `disabled` (per Headless-Lauf nachgemessen), jetzt `canvas_items`. Der Seitenverhältnis-
      Standard `keep` bleibt: alle vier wählbaren Auflösungen sind 16:9. Alle HUD-Elemente
      durchgesehen, ein echter Fund dabei — siehe Ausdaueranzeige unten.
- [x] **UI-Größe im Menü einstellbar machen** — Dropdown 100 / 125 / 150 / 200 % direkt unter
      der Auflösung, setzt `content_scale_factor`, liegt als `ui_scale_index` im Spielstand.
      Alte Spielstände ohne das Feld laden weiter (Standard 100 %), ein verbogener Wert wird
      geklemmt statt zu crashen — beides durchgespielt.
- [x] **Ausdaueranzeige ist schwer zu erkennen** — zuerst mit der Beschriftung „Ausdauer"
      neben dem Balken gelöst, **im zweiten Durchgang desselben Tages auf Wunsch des Nutzers
      wieder entfernt**: Der Balken steht jetzt wortlos da, dafür direkt unter dem XP-Balken.
      Dabei aufgefallen: Die Tastenzeile war 1180 px breit und lief bei 200 % rechts aus dem
      Bild — auch das hat sich erledigt, sie ist aus dem HUD verschwunden (siehe zweiter
      Durchgang unten).
- [x] **„SHOP"-Schwebetext über dem Häuschen entfernt** — das `Label3D` ist raus, das
      Brettschild an der Bude (`build_shop_sign()`) steht unverändert.
- [x] **Laufschuhe von +50 % auf +20 %** — `speed_multiplier` 1,5 → 1,2, Shop-Text
      mitgezogen. Das Grundtempo blieb in diesem Schritt unangetastet — es ist erst im
      zweiten Durchgang von 8.0 auf 6.0 gefallen, siehe unten.

**Dabei entstanden:**

- [x] **Das Einstellungsmenü war bei 200 % UI-Größe randvoll** — 535 von 540 Einheiten.
      Erledigt durch die Tabs weiter unten: mit `ScrollContainer` je Tab steht das Panel
      wieder fest bei 500, der nächste Eintrag scrollt statt zu sprengen.
- [ ] **Die rote Färbung des Ausdauerbalkens im Zwangs-Gehen erklärt sich nicht selbst** —
      seit die Beschriftung wieder draußen ist, gibt es gar keinen Text mehr, an dem man es
      erklären könnte. Offen bleibt, ob das überhaupt stört; erst im Spiel zu beurteilen.

---

## Zweiter Durchgang am 2026-09-20 — Sprung, Tempo, Steuerung

Direkt aus der Rückmeldung des Nutzers, derselbe Branch. ⚠️ **Rein rechnerisch geprüft** —
Syntax, Headless-Lauf, Simulation der Sprungbahn bei 60 Hz und Messungen am laufenden
Szenenbaum sind sauber, gespielt hat es niemand.

- [x] **Sprung war zu schwebend** — Aufstieg von 0,517 s auf **0,267 s** halbiert, die
      Sprunghöhe bleibt praktisch gleich (1,318 m → 1,360 m; Absprung 5,0 → 10,0 **und**
      Schwerkraft ×4, eines von beiden allein verschiebt zwangsläufig die Höhe). Die
      Sprunganimation läuft mit doppeltem Tempo, sonst bricht die 0,50 s lange Geste im
      0,267 s kurzen Aufstieg ab.
- [x] **Fallen war danach zu schnell** — Schwerkraft ist getrennt: aufwärts ×4, abwärts ×2.
      Abstieg **0,367 s** (vorher 0,533 s), Flugzeit gesamt 0,633 s statt 1,050 s. Gilt auch
      für Stürze ohne Absprung: aus 3 m 0,553 s statt 0,391 s mit dem symmetrischen Wert.
- [x] **Grundtempo gedrosselt** — `SPEED` 8.0 → **6.0** (−25 %), vom Nutzer aus drei
      angebotenen Stufen gewählt. Sprint und Laufschuhe stapeln unverändert darauf.
- [x] **Beschriftung „Ausdauer" wieder entfernt** — auf Wunsch. Der Balken rückt in die
      Lücke der Hinweiszeile, direkt unter den XP-Balken.
- [x] **Steuerungs-Hinweiszeile aus dem HUD entfernt, dafür ein Tab „Steuerung"** im
      Einstellungsmenü. Erreichbar auch vom Startbildschirm, bevor man losläuft. Die neun
      Belegungen stehen als `CONTROL_BINDINGS` an einer Stelle — Quelle und Platz für die
      spätere freie Tastenbelegung.

**Vom `reviewer` gefunden (2026-09-20) — vom Nutzer noch am selben Tag entschieden:**

- [x] **Die Tiere sind relativ schneller geworden** (`SPEED` 8.0 → 6.0, an den Tieren selbst
      nichts geändert). **Bleibt so.** Der Nutzer: „Das ist okay, dass der Fuchs schneller
      jagt, das ist ja auch irgendwie der Sinn." Als Maßstab gilt ab jetzt die Wirklichkeit —
      ein Fuchs ist schneller als ein gehender Mensch, ein Reh auch. Wer künftig an
      Tiertempi dreht, setzt sie ins Verhältnis zur Realität, nicht zum Spielertempo.
- [x] **Begleittier-Tempo gesenkt** — `COMPANION_FOLLOW_SPEED` 7,6 → **6,6**, also 10 % über
      dem Gehtempo statt 27 %. Das eigentliche Ziel ist aber ein anderes und steht als
      eigene Aufgabe unter *Mittelfristig*: frei im Radius mitlaufen statt hinterhertrotten.
- [x] **Ein Spielstand entsteht schon vom Startbildschirm aus** — **bleibt so.**
      Vorbestehend und vom Nutzer als in Ordnung eingestuft.
- [x] **Nur `ui_scale_index` überlebt einen Neustart** — **bleibt so.** Der Nutzer: „Der
      Neustart, da kann sich immer alles zurücksetzen." Auflösung, Vollbild, V-Sync,
      Empfindlichkeit und Sichtfeld starten also weiter auf ihren Voreinstellungen, die
      UI-Größe bleibt erhalten. Kein Mischzustand aus Versehen, sondern so gewollt.

---

## Dorf-Umbau — diagnostiziert, eingeplant, noch nicht angefangen

Der Nutzer (2026-09-19): „ich wollte eigentlich so ein Dörfchen erschaffen. Die stehen
irgendwie alle sehr weit weg voneinander, und da fehlen auch so ein bisschen die Wege dahin."
Auf seinen Wunsch **nach** den Sofort-Punkten oben, als eigener Durchgang mit Plan.

- [ ] **Häuser stehen zu weit von der Straße** — `setup_map_layout()` versetzt sie über
      `offset_house_beside_path()` / `offset_house_away_from()` um **10–15 m** von den
      Wegpunkten weg, damit sie dem Schweinegehege und der Zaunlinie nicht in die Quere
      kommen. Folge: kein Haus steht an der Straße, es entsteht kein Dorf. **Vorsicht** —
      diese Abstände sind per Debug-Ausgabe geprüft worden; wer sie verkleinert, muss
      Gehege, Zaun und Wegkacheln neu gegenprüfen.
- [ ] **Zu keiner Haustür führt ein Weg** — die `walking_routes` verbinden nur Rondell,
      Hofstraße, Dorfstraße, See und den äußeren Ring. Kurze Stichwege zu den Türen fehlen
      vollständig.

---

## Als Nächstes dran

**Reihenfolge vom Nutzer festgelegt (2026-09-19).** Von oben nach unten abarbeiten, eine
Aufgabe pro Branch. Die Logik dahinter: erst das, was man *fühlt*, dann das, was die Welt
*verändert*.

Maßstab für alles hier: *Macht das Erkunden dadurch besser?* (GDD, Abschnitt 7)

### 1. Wegwerfen der Passanten sichtbar inszenieren

- [x] **Umgesetzt und in `main` enthalten** (entstanden auf `feature/wegwerfen-sichtbar`).
      Alle drei Kandidaten sind drin:
      - **Geste:** Der Passant hält an und spielt `interact-right` (0,67 s Armbewegung —
        die einzige brauchbare Wegwerfgeste der 32 Modellanimationen, nachgesehen statt
        geraten). Während der Geste steht er still, sonst wäre sie im Weiterlaufen kaum
        zu erkennen.
      - **Sichtbarer Wurf:** Der Müll fällt aus Handhöhe vor die Füße des Passanten,
        statt lautlos mit zufälligem Versatz daneben zu erscheinen.
      - **Kommentar:** Spruch über dem Kopf, nur in 16 m Hörweite und nur in 60 % der
        Fälle, sonst schweben über der halben Karte Texte.
      - **Reaktion:** Steht der Spieler näher als 6 m, dreht sich der Passant zu ihm und
        nimmt einen anderen, direkt an ihn gerichteten Spruch.
      ⚠️ **Rein rechnerisch geprüft** — Syntax und Headless-Lauf sind sauber, aber
      niemand hat es gesehen. Siehe Abschnitt *Ungeprüft*.

### 2. Sprint mit Ausdauer + Ducken

- [x] **Umgesetzt** (auf `feature/sprint-ausdauer-ducken`). Sprint (`Shift`, Faktor 1,4 —
      eigene Konstante `SPRINT_MULTIPLIER`, stapelt mit den Laufschuhen statt
      `speed_multiplier` zu überschreiben) kostet Ausdauer: 8 s Vorrat, Verbrauch 1,0/s nur
      beim tatsächlichen Sprinten, Regeneration 0,6/s, erst 0,8 s nach dem Loslassen der
      Taste, bei leerem Vorrat Zwangs-Gehen bis wieder 25 % da sind. Ducken (`Strg`, Faktor
      0,45) bremst deutlich, Begründung und alle Werte im entsprechenden Eintrag in
      [DECISIONS.md](DECISIONS.md). Beide Tasten werden **gehalten**, nicht
      umgeschaltet. Kapsel schrumpft beim Ducken samt Y-Versatz, Kamera senkt sich gelerpt
      (~0,15 s) in Ego- **und** `V`-Sicht, Kopfwackeln wird dabei schwächer/langsamer.
      HUD-Ausdauerbalken nur sichtbar, wenn der Vorrat nicht voll ist; F3-Overlay zeigt
      Ausdauer und Duck-Zustand. Ausdauer wird **nicht** gespeichert (flüchtig).
      Nebenbei behoben: Die Sprint-Animation lief mit gekauften Laufschuhen bisher
      dauerhaft, auch im Schritttempo (`speed_multiplier > 1.2`-Check) — ersetzt durch den
      echten Sprint-Zustand.
      **Review-Runde (2026-09-19):** `is_on_floor()` als Bedingung für Tempo *und* Verbrauch
      komplett entfernt (Hüpf-Exploit + Tempo-Einbruch im Sprintsprung), Kosten hängen jetzt
      an der tatsächlichen Bewegung nach `move_and_slide()` statt am Eingabewunsch (Shift+W
      gegen eine Wand kostete sonst umsonst), Regenerations-Timer wird nur bei echtem
      Verbrauch aufgefrischt (sonst Dauer-Zwangsgehen bei gehaltener Taste), Duck-Versatz
      wird jetzt aus Steh-/Duckhöhe hergeleitet statt als eigene Konstante verdrahtet,
      Kapselhöhe-0-Absicherung ergänzt, `reset_progress()` setzt Ausdauer/Sperre jetzt
      zurück, HUD-Balken farblich unterscheidbar (XP gold, Ausdauer blau/rötlich im
      Zwangs-Gehen). Details siehe [DECISIONS.md](DECISIONS.md).
      ⚠️ **Rein rechnerisch geprüft** — Syntax und Headless-Lauf sind sauber, aber niemand
      hat es gespielt. Siehe Abschnitt *Ungeprüft*.

### 3. Sauberkeit verändert die Welt

- [ ] Der größte Baustein und der größte Beweis: Wird ein Gebiet sauberer, verändert sich
      **alles, was sich in echt auch verändern würde** (GDD, Abschnitte 3 und 6) —
      der Müll wird weniger, die Vegetation wächst besser, den Tieren geht es besser
      (mehr zeigen sich, sie lassen einen näher heran).
      Zusammen mit dem Ducken aus Aufgabe 2 ergibt das:
      `Fluchtdistanz = f(Sauberkeit der Zone, duckt sich der Spieler, Tierart)`.
      Danach fühlt sich Sammeln anders an — es hat eine sichtbare Wirkung statt nur
      einen Zähler.
      Technisch: die Zonen (`FOREST_ZONE_CENTER` etc.), die `pets`-Zustandsfelder und die
      bestehenden Grasbüschel in `main.gd` sind die Ansatzpunkte.
      **Entschieden (2026-09-19):** Sauberkeit **pro Zone** (Hof, Dorf, Fuchs-Zone,
      Einsiedlerhütte, Hügel), nicht global. Die Welt reagiert **in vielen kleinen Stufen**
      (etwa alle 10 %), nicht fließend und nicht an wenigen großen Schwellen. Ein Gebiet
      **verdreckt wieder, aber langsam** — deutlich langsamer, als der Spieler aufräumt.
      Begründungen in [DECISIONS.md](DECISIONS.md).
      **Noch offen:** Wie stark darf sich Tierverhalten ändern — nur zutraulicher, oder
      tauchen wirklich neue Arten auf?

### 4. Kippen-Händler als Figur etablieren

- [ ] Die satirische Figur, die Zigarettenstummel als Zahlung annimmt, weil sie aus dem
      Resttabak neue Kippen dreht (GDD, Abschnitt 4). Etabliert Satire und Wirtschaft in
      einem Zug und macht den Shop zur Figur statt zum Menü. Erklärt nebenbei, **warum
      immer wieder Müll herumliegt** — der Nachschub ist damit erzählt statt behauptet.
      **Vorher klären:** der bestehende Shop-Verkäufer oder eine eigene Figur? Wann merkt
      der Spieler, was der Mann da tut?

---

## Aus dem Playtest mit dem Bruder (2026-09-19)

Zwei Leute haben gespielt. Jeder Befund unten ist gegen den Code geprüft und hat eine
nachgewiesene Ursache — keine Vermutung. **Die Reihenfolge ist mein Vorschlag, nicht deine
Festlegung.** UI-Größe und der Müll-Ursprung sind schon abgearbeitet und stehen deshalb
nicht mehr hier.

- [ ] **Passanten laufen durch den Shop und durch alles andere** — sie bewegen sich per
      `position +=` **ohne Physik** (`update_walking_npcs`, ≈ `main.gd:1394`). Die Kapsel aus
      `add_capsule_collision()` blockt nur den Spieler; der Passant selbst spürt nichts.
      Derselbe Fallstrick wie „Tiere laufen durch Bäume" in CLAUDE.md, nur für Passanten.
      Zwei Wege: eine Ausweichkraft wie bei den Tieren, oder Routen, die nie durch ein
      Gebäude führen. Ersteres ist ehrlicher, Letzteres billiger.

- [ ] **Man rutscht durch Bäume und Häuser** — `spawn_model()` gibt jedem Modell Kollision
      per `create_trimesh_collision()` (≈ `main.gd:2289`), also **konkave Dreiecksnetze**.
      Beim Baum ist die ganze Blätterkrone Kollision, und zwar als dünne Haut. Für einen
      `CharacterBody3D` bei 8–11 m/s der schlechteste Fall: man schiebt sich durch Lücken
      und wird wieder herausgedrückt. Einfache Formen wären robuster — Zylinder für den
      Stamm, Box fürs Haus. **Vorsicht:** Die Tiere weichen Bäumen über eine eigene Kraft
      aus, nicht über Kollision; wer die Formen tauscht, muss dort nachsehen.

- [ ] **Alle 17 Passanten pendeln auf einer festen Strecke** — jeder hängt an genau einer
      der `walking_routes` und läuft sie endlos hin und her (≈ `main.gd:1382`); der äußere
      Ring ist ein echter Kreis. Kein Routenwechsel, kein Ziel, kein Grund irgendwohin zu
      gehen. Gehört mit „NPCs gehören zu einem Ort" (Mittelfristig) zusammen gedacht.

- [ ] **Kamera sitzt über dem Schädel** — nachgerechnet: Auge bei 1,55 m über dem Boden,
      Figur 1,40 m hoch, also **15 cm darüber**; geduckt sind es 30 cm (eigener Eintrag
      unter Mittelfristig). Der `reviewer` hatte es gefunden, ich hatte es als folgenlos
      zurückgestellt, der Playtest sagt: nicht folgenlos. `CAMERA_BASE_HEIGHT` müsste
      Richtung 0,6 statt 0,85 — **vorher die echte Modellhöhe messen**, nicht schätzen.

- [ ] **Charaktergrößen wirken inkonsistent** — `CHARACTER_SCALE = 2.0` gilt für alle
      Figuren, `PLAYER_CAPSULE_HEIGHT = 1.4` nur für den Spieler. Ob Spieler, Passanten,
      Verkäufer und Einsiedler zueinander passen, ist nie gemessen worden. Messen, dann
      entscheiden — hängt direkt am Punkt darüber.

- [ ] **Pickup- und Levelup-Sound sind synthetisierte Töne** — `create_pickup_sound()` und
      `create_levelup_sound()` (≈ `main.gd:505`) erzeugen sie zur Laufzeit als
      `AudioStreamWAV`. Das ist der „8-Bit-Platzhalter" aus dem Playtest, wörtlich. Es gibt
      nichts zu ersetzen, es muss beschafft werden — braucht eine CC0-Quelle und damit die
      Asset-Entscheidung. Mit „Hintergrundmusik / Ambiente-Sound" (Mittelfristig) zusammen.

- [ ] **Hügel-Geometrie wirkt „weird"** — deckt sich mit dem älteren Punkt „Hügel
      dynamischer" unter *Später*. Zwei unabhängige Rückmeldungen zum selben Ding heben die
      Dringlichkeit.

---

## Später, aber schon ausformuliert

Stand vor dem Konzept-Interview. Nicht vergessen, aber auch nicht vorziehen.

- [ ] **Mülleimer als Ort, nicht als Automat** — ursprünglich als Idle-Sammler gedacht
      (stationärer Magnet mit eigenem Zwischenzähler). **Entschieden am 2026-09-19:** Die
      Entscheidung „kein Idle-Game" bleibt, der Mülleimer wird umgeformt — er sammelt
      nichts von allein. Er ist ein **Grund, an einen Ort zurückzukehren**, und ein
      sichtbares Zeichen, dass eine Zone gekippt ist: wo ein Eimer steht, liegt weniger
      herum, weil die Passanten ihn benutzen. Das zahlt auf „Sauberkeit verändert die Welt"
      (Aufgabe 3) ein statt auf eine Einkommensrate. Begründung in
      [DECISIONS.md](DECISIONS.md).

- [ ] **Organischere, verschlungenere Wege** — Wege bestehen aktuell aus quadratischen
      Einzelkacheln (`PATCH_DIRT_MODEL`) und wirken dadurch wie ein Blocksystem. Für
      wirklich fließende Kurven braucht es vermutlich eine andere Technik: ein
      zusammenhängendes Straßen-Mesh entlang einer Kurve (`Path3D`/`Curve3D` +
      prozedurale Extrusion) statt Einzelkacheln. **Braucht einen technischen Anlauf** —
      mit den bisherigen Bausteinen nicht nachrüstbar.

- [ ] **Hütten mit echten Wänden statt offener „Outposts"** — `BUILDING_STRUCTURE` /
      `PLATFORM` / `ROOF` sind offene Gerüstmodelle.
      **Asset-Frage beantwortet (2026-09-19):** Es braucht **keine neuen Assets**. Im
      Mini-Market-Pack liegen `wall.glb`, `wall-corner.glb`, `wall-door-rotate.glb` und
      `wall-window.glb`, dazu `floor.glb` und `column.glb`. Vorbehalt: das sind Laden-Wände,
      die Hütten kommen aus dem Forest-Pack — ob die Stile zusammenpassen, entscheidet erst
      der Blick im Spiel. Maße aus den GLB-Daten messen, nicht schätzen (auch die
      Pfostenpositionen von `BUILDING_STRUCTURE_MODEL`, damit die Wände zwischen die Stützen
      passen). Fallback bleibt: Wände aus Box-Meshes selbst zusammensetzen wie beim Zaun-Fix.

- [ ] **Hügel dynamischer** — Feedback war „muss viel dynamischer sein". Inzwischen sind es
      mehrere kleinere Hügel mit geglätteten Normalen; ob das reicht, muss erst im Spiel
      beurteilt werden.

---

## Wartet auf Entscheidung

Nicht anfangen, bevor der Nutzer entschieden hat. Ergebnis gehört nach
[DECISIONS.md](DECISIONS.md).

- [ ] **CLAUDE.md-Fallstrick ergänzen?** Der Eintrag „Spieler ohne Kollisionsform" nennt nur
      `setup_player()`. Seit Aufgabe 2 hängt auch `player.gd:_ready()` an dieser Reihenfolge —
      es liest die Steh-Kapselhöhe aus der dort bereits gesetzten Form. Im Code ist das gegen
      Höhe 0 abgesichert, die Abhängigkeit steht aber nirgends in CLAUDE.md. Agenten fassen
      CLAUDE.md nicht eigenmächtig an, deshalb deine Entscheidung.

- [ ] **Geparkt: Umweltverschmutzer verprügeln / Schlägertrupp** — Playtest-Idee als Ventil
      („zynischer Humor erlaubt"). **Am 2026-09-19 geparkt — nicht verworfen, aber auch
      nicht gebaut.** Das GDD trägt die Satire bisher rein über Kommentare; ein Kampfsystem
      ist ein eigenes System (Treffererkennung, NPC-Reaktionen, Folgen) und verschiebt den
      Ton des Spiels spürbar. Die Modelle könnten es: `attack-melee-right/left` und
      `attack-kick-right/left` sind unter den 32 Animationen. Wenn es kommt, gehört es als
      Entscheidung ins GDD, nicht als Nebenbei-Feature.

- [ ] **Automatisches vs. manuelles Sammeln** — aktuell sammelt man beim Vorbeilaufen
      automatisch ein. Idee aus dem Brainstorming: am Anfang muss man wirklich
      interagieren/klicken, und erst ab einer gewissen Menge (z. B. 20 Stück) kann man
      sich einen Magneten / „Ballon mit statischer Ladung" kaufen, der danach automatisch
      einsammelt. Das ist ein spürbarer Eingriff ins Grundgefühl.
      *Neu bewertet nach dem GDD:* Automatisches Einsammeln nimmt dem Laufen die Aufgabe
      und schiebt das Spiel Richtung Idle — genau die Richtung, die ausgeschlossen wurde.
      Umgekehrt ist manuelles Klicken auf jede Kippe Fleißarbeit, wenn Erkunden der Kern
      ist. Vermutlich ist die richtige Frage nicht „automatisch oder nicht", sondern
      wie *wenig* Müll es braucht, damit ein Ort sich „gemacht" anfühlt.

- [ ] **Was haben NPCs zu sagen?** Das GDD nennt „Leute und kleine Geschichten" als
      eine der vier Belohnungen fürs Erkunden und will die Satire über Kommentare
      transportieren statt über Textwände. Bisher ist davon **nichts angelegt** — NPCs
      laufen nur Wege ab. Braucht eine Grundsatzentscheidung: Sprechblasen im
      Vorbeigehen? Dialog auf `F`? Nur der Einsiedler und der Verkäufer, oder alle?
      **Erste konkrete Antwort aus dem Playtest (2026-09-19):** ein **Story-NPC am
      Outpost**, der Geschichten erzählt. Das wäre „nur einzelne Figuren" statt „alle" —
      und es gäbe dem Outpost einen Grund, außer dass er da ist.

- [ ] **Asset-Quellen jenseits Kenney.nl** — für Trage-Gegenstände (Mülleimer, Werkzeug),
      ein detaillierteres Zigarettenstummel-Modell, ein richtiges Schild/Ladentisch und
      Häuser mit Wänden gibt es in den vorhandenen Packs nichts Passendes. Gezielt suchen
      (weitere Kenney-Packs, Poly Pizza, Quaternius)? Siehe [ASSETS.md](ASSETS.md).

---

## Mittelfristig

Größere, aber klar umrissene Bausteine.

- [ ] **Leute rekrutieren — als Zeichen, nicht als Arbeitskraft.** Playtest-Idee war:
      Rekrutierte bringen selbst Müll weg. Das ist Automatisierung und damit ausgeschlossen
      ([DECISIONS.md](DECISIONS.md), 2026-09-19). Umgeformt: Wer eine Zone sauber hat, zieht
      Leute an, die **mitmachen statt wegwerfen** — sie sind die sichtbare Folge der
      Sauberkeit, kein Einkommen. Gehört zu Aufgabe 3.
- [ ] **Zufallsevent: Zigarette entzündet einen Baum, NPCs bilden eine Löschkette.**
      Playtest-Idee, ungefähr alle 30 Minuten. Passt zu „die Welt reagiert" und erzählt die
      Folge des Wegwerfens ohne ein Wort Text. Braucht: Auslöser am liegenden Müll,
      Brand-Zustand am Baum, ein Kettenverhalten der NPCs (die laufen bisher nur Routen ab)
      und einen Endzustand. Eigenes System, nichts für nebenbei.
- [ ] NPCs „gehören" zu einem Ort: fest zu einer Hütte, laufen ab und zu zu einem Ziel,
      bleiben kurz und kehren zurück. Der Baustein „Pause an Wegenden" existiert schon.
- [ ] Kollisionsprüfung für Bäume/Hütten/Shop-Deko **gegeneinander** — aktuell wird nur
      der Abstand zu Wegen und zu `occupied_positions` geprüft, Deko kann sich
      untereinander noch leicht überlappen.
- [ ] Tutorial-Hinweise beim ersten Mal, mit Skip-Button.
- [ ] Hintergrundmusik / Ambiente-Sound (Wind, Atmosphäre) — aktuell nur Pickup- und
      Level-up-Effekte.
- [ ] Tastenbelegung im Einstellungsmenü änderbar machen. **Der Ort steht seit 2026-09-20:**
      der Tab „Steuerung" zeigt die neun Belegungen bereits an, `CONTROL_BINDINGS` in
      `main.gd` ist die eine Liste dafür. Was fehlt: Die Tastenabfragen hängen noch fest in
      `player.gd` (`_physics_process`, `_input`) und in `handle_interaction()` /
      `handle_escape_key()` — die müssten sich ihren Wert aus der Liste holen, statt ihn zu
      verdrahten. Godots `InputMap` wäre der saubere Weg, das Spiel fragt bisher aber roh
      über `Input.is_key_pressed()` ab.
- [x] **Begleittiere laufen frei in einem Radius mit, statt hinterherzutrotten** —
      **umgesetzt auf `feature/begleittier-frei-umherstreifen` (2026-09-20), nach einer
      Review-Runde mit zwei schweren und zwei mittleren Befunden nachgebessert.** Innerhalb
      von `PET_FOLLOW_DISTANCE` (6 m) nutzt ein gerufenes Tier dieselbe Wander-Logik wie in
      seiner Heimatzone (`update_wandering_pet()`, wie vorgeschlagen), nur mit dem Spieler
      statt eines festen Punkts als Zentrum. Aufschließen beginnt bei `PET_FOLLOW_DISTANCE`,
      endet aber erst bei `PET_FOLLOW_RESUME_DISTANCE` (Hysterese, neuer Wert, 3,0) — der
      erste Anlauf ohne diese Hysterese und ohne Reset von `state`/`target` beim Zweigwechsel
      klebte laut 1:1-Simulation des `reviewer` bei ~5,9 m fest, statt frei zu wandern.
      `PET_FOLLOW_STOP_DISTANCE` ist komplett entfallen, es gibt keinen direkten Ersatzwert
      dafür — das Tier bleibt nicht mehr auf einer festen Distanz kleben.
      **Häuser:** `get_building_avoidance_push()` (analog zur Baum-Ausweichkraft, nutzt die
      vorhandene `occupied_positions`-Liste) — **im ersten Anlauf zu grob geprüft:** sie
      drückte auch das gerufene Tier aus Bereichen, in denen der Spieler selbst gerade steht
      (Hof beim Rufen, Shop-Rondell, Hügelfuß), weil beim Folgen `zone_center` auf dem
      Spieler liegt und `occupied.radius` ein pauschaler Platzierungs-Sperrradius ist, kein
      gemessenes Bauwerksmaß. Jetzt auf höchstens den Abstand geklemmt, den der Spieler
      selbst gerade zu einem Sperrpunkt hat — wo der Spieler stehen darf, darf auch sein
      Begleittier hin. Details in [DECISIONS.md](DECISIONS.md).
      **Tempo:** `COMPANION_FOLLOW_SPEED` bedeutet jetzt „Aufschließ-Tempo" statt „Dauer-Folge-
      Tempo", vorgeschlagen und auf **9,0** angehoben (Begründung im Kommentar über der Konstante
      und in DECISIONS.md) — **das ist ein Vorschlag, keine Festlegung**, der Nutzer hatte diesen
      Wert erst am selben Tag zweimal selbst entschieden und sollte ihn nach dem Spielen
      bestätigen oder korrigieren.
      ⚠️ **Teilweise simuliert geprüft, gespielt hat es niemand.** Die erste Fassung dieser
      Zeile behauptete, eine 1:1-Simulation durch den `reviewer` sei „sauber" — das war zum
      Commit-Zeitpunkt falsch: Die Simulation hatte vier Befunde erzeugt, und den
      nachgebesserten Stand hatte noch niemand nachgerechnet. Inzwischen gilt: Befunde 1, 2
      und 4 sind nachsimuliert und behoben; die zweite Hälfte von Befund 3 (Sackgasse im
      Aufschließ-Zweig) ist behoben, aber **nicht** nachsimuliert. Siehe *Ungeprüft*.
- [ ] ⚠️ Tiere helfen beim Sammeln: Hund/Katze sammeln selbst Müll (sichtbar am Tier, bis zu einer Kapazitätsgrenze),
      der Spieler kann es ihnen abnehmen. **Konflikt:** Helfer, die für dich sammeln,
      sind Idle-Mechanik. Als *Begegnung* („der Hund bringt dir was") dagegen passend —
      das ist ein Unterschied im Gefühl, nicht in der Technik. Erst klären.
- [ ] Achievements / Statistikbildschirm — braucht zuerst simples Stat-Tracking.
- [ ] Wetter-Effekte (Regen, fallende Blätter) — rein optisch.
- [ ] Tag/Nacht-Zyklus (aktuell feste `ProceduralSkyMaterial`-Beleuchtung).
- [ ] ⚠️ Mehr Shop-Items / richtige kleine Wirtschaft (Kosten steigen mit Level).
      **Konflikt:** Laut GDD zahlen Upgrades auf **Reichweite und Zugang** ein, nicht auf
      Sammelgeschwindigkeit. „Mehr Wirtschaft" ist damit kein Ziel für sich — erst klären,
      welche Upgrades dich weiter in die Welt bringen.
- [ ] Eigene Outfits/Farben für den gewählten Charakter statt nur Modellauswahl.
- [ ] Minimap oder Kompasspfeil zum Shop.
- [ ] Partikel-/Sound-Feedback, wenn ein Tier zum ersten Mal gerufen wird.
- [ ] Schwimmen/Eintauchen am See (aktuell rein dekorativ, man geht nicht unter).
- [x] Aufräumen: übrig gebliebene `pack.zip` in den Kenney-Asset-Ordnern entfernt
      (2026-09-19, fünf Archive, 12 MB). `License.txt` liegt in jedem Pack ausgepackt
      daneben — verloren gehen nur FBX-Dubletten der bereits vorhandenen GLB-Modelle,
      bei Kenney jederzeit wieder herunterladbar.
- [ ] **Ego-Kamera sitzt geduckt 0,30 über der Kapsel-Oberkante** (`player.gd`) — Kapsel-
      Oberkante geduckt 0,90 m über dem Boden, Kamera bei `CROUCH_CAMERA_HEIGHT` liegt bei
      1,20 m; stehend sind es nur 0,15 m Abstand. Heute folgenlos, weil es keine niedrigen
      Durchgänge gibt, unter die man sich ducken müsste. Wird scharf, sobald es welche gibt —
      und genau darauf zahlt das Ducken laut GDD (Abschnitt 5) ein. **Auflage:** Wer
      Durchgänge baut, unter die man sich duckt, muss Kamerahöhe und Kapsel-Oberkante
      zusammenbringen, sonst schaut man durch die Decke des Durchgangs.
      Aus dem Review von Aufgabe 2 (2026-09-19).
- [ ] **`V`-Sicht taucht beim Aufwärtsblick unter den Boden** (`player.gd`, Third-Person-
      Kamera) — vorbestehender Fehler, unabhängig vom Ducken: Die Third-Person-Kamera hat
      weder Feder noch Raycast gegen den Boden. Schwelle für den Durchbruch liegt stehend
      bei ca. 39° Blickwinkel nach oben, geduckt bei ca. 31°; bei voller Clamp-Grenze liegt
      die Kamera geduckt 1,55 m unter der Bodenoberfläche, also **innerhalb** der 1,0 Einheiten
      dicken Bodenbox (siehe Fallstrick „Spieler fällt durch den Boden" in der
      [CLAUDE.md](../CLAUDE.md)). Das Ducken verschärft den Fehler nur (niedrigere Schwelle),
      es verursacht ihn nicht. Eigener Fehler, unabhängig von Aufgabe 2 zu beheben.
      Aus dem Review von Aufgabe 2 (2026-09-19).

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

## Ungeprüft

Gebaut, aber im laufenden Spiel noch nicht angesehen. Beim nächsten Playtest gezielt
gegenchecken — der `playtest`-Agent arbeitet diese Liste ab.

- [ ] **Begleittiere streifen frei statt zu folgen** (Branch
      `feature/begleittier-frei-umherstreifen`) — gezielt ansehen: Wirkt das Rumstreifen
      natürlich, oder bleibt der Hund/die Katze doch eigenartig oft direkt neben einem stehen?
      Kommt das Aufschließen nach dem Sprengen des Radius zügig genug, wenn man wegsprintet, oder
      wirkt es zu behäbig oder zu schnell/unnatürlich? Fühlt sich `COMPANION_FOLLOW_SPEED = 9.0`
      (Vorschlag, noch nicht vom Nutzer bestätigt) richtig an? Läuft ein Begleittier trotz der
      neuen `get_building_avoidance_push()` sichtbar in ein Haus, den Shop, den Teich oder das
      Schweinegehege hinein? Bleibt die Idle-Animation korrekt, wenn das Tier stehen bleibt, oder
      läuft die Walk-Animation weiter?

- [ ] **Sprung, Grundtempo und der Steuerungs-Tab** (Branch `fix/playtest-ui-und-tempo`) —
      gezielt ansehen: Fühlt sich der Sprung jetzt richtig an, oder ist der Aufstieg zu
      abgehackt? Ist der Abstieg mit 0,350 s das richtige Maß, oder darf er noch langsamer?
      Achtung, derselbe Wert gilt beim Herunterlaufen von Hügeln — dort merkt man ihn ohne
      Absprung am deutlichsten. Wirkt `SPEED = 6.0` beim Erkunden angenehm oder zäh,
      besonders mit Laufschuhen und Sprint zusammen? Und: Findet man die Steuerung im Menü,
      oder fehlt die Hinweiszeile im HUD doch? Sitzt die Tabelle im Tab sauber, auch bei
      200 % UI-Größe?

- [ ] **UI-Skalierung und die vier Sofort-Punkte** (Branch `fix/playtest-ui-und-tempo`) —
      gezielt ansehen: Ist das HUD auf dem 4K-Schirm jetzt in normaler Größe da, oder ist es
      auf einmal **zu** groß? Welche der vier Stufen (100 / 125 / 150 / 200 %) ist die
      richtige Voreinstellung — bisher startet das Spiel auf 100 %. Bleibt die Wahl nach
      einem Neustart erhalten? Sitzt bei 200 % noch alles im Bild: Einstellungsmenü mit
      seinen beiden Tabs, Shop-Fenster, Level-up-Popup, F3-Overlay? **Besonders hinsehen:**
      ob die Aufklapplisten (Auflösung, UI-Größe) bei 200 % an der richtigen Stelle und in
      der richtigen Größe erscheinen — eingebettete Popups sind in Godot bei aktivem
      Content-Scaling eine bekannte Schwachstelle und headless nicht prüfbar (Befund des
      `reviewer` vom 2026-09-20).
      Fehlt der Schwebetext über dem Shop, also findet man den Laden trotzdem noch?
      Und fühlen sich die Laufschuhe mit +20 % noch nach einem Kauf an oder nach nichts?

- [ ] **Müll kommt jetzt nur noch von den Passanten** (Branch
      `fix/muell-kommt-von-passanten`) — gezielt nachsehen: Siehst du jemanden werfen,
      inklusive Spruch über dem Kopf? Reichen ~11 Stück pro Minute, oder wirkt die Welt zu
      schnell wieder zugemüllt bzw. zu leer? Fühlen sich 50 Stück Grundbestand richtig an?
      Bleibt eine aufgeräumte Ecke lange genug aufgeräumt, dass es sich lohnt? Und: wird die
      110er-Obergrenze im Spiel überhaupt je erreicht — wenn ja, wirft niemand mehr, und das
      muss auffallen.

- [ ] **Charakterwechsel** — im Playtest berichtet: „im Preview-Build noch nicht nutzbar".
      Der Knopf „🧍 Charakter wählen" existiert im Startmenü **und** in den Einstellungen
      (`open_character_select`). Nachsehen, was genau nicht ging: Knopf ohne Wirkung, Panel
      öffnet sich nicht, oder greift der Wechsel erst nach einem Neustart?

- [ ] **Die 16 neuen Wegwerf-Sprüche** (Branch `feature/wegwerf-spruche-fieser`) — gezielt
      hinhören: Sitzt der Ton, oder kippt einer der spitzeren Sätze ins Gehässige statt ins
      Beiläufige? Besonders die konfrontativen, die den Spieler direkt ansprechen
      („Bück dich, ist gut für den Rücken.", „Machst du das ehrenamtlich? Traurig.").
      Passen sie noch zur Figur, die das Wegwerfen *nicht als Thema* empfindet?
      Nebenbei: Die Auswahl ist reines `randi()` ohne Wiederholungsschutz — bei 14 bzw. 12
      Sprüchen fällt ein doppelter direkt hintereinander seltener auf als bei zehn, ganz
      ausgeschlossen ist er nicht.

- [ ] **Sprint/Ausdauer/Ducken** (Branch `feature/sprint-ausdauer-ducken`) — gezielt
      ansehen: Fühlen sich Sprint (1,4×) und Ducken (0,45×) richtig an, oder sind die
      Faktoren zu stark/schwach? Reicht der 8s-Ausdauer-Vorrat für einen 20–30-Minuten-Lauf,
      oder nervt das Zwangs-Gehen zu oft? Wirkt der gelerpte Kamera-Übergang beim Ducken
      (~0,15 s) sauber oder ruckelt er? Rutscht der Charakter in `V`-Sicht beim
      Ducken-in-Bewegung störend sichtbar über den Boden (keine eigene Duck-Lauf-Animation
      vorhanden)? Steckt die geschrumpfte Kapsel irgendwo fest oder ragt sie durch den
      Boden?
      Nach dem Review-Durchgang zusätzlich gezielt prüfen: Hält das Tempo beim
      **Sprintsprung** jetzt durch (Tempo/Verbrauch hängen nicht mehr an `is_on_floor()`),
      statt in der Luft einzubrechen und beim Aufsetzen zurückzuschnappen? Ergibt eine
      **dauerhaft gehaltene Shift-Taste** bei leerem Vorrat jetzt einen Zyklus
      (regenerieren bis 25 %, kurz sprinten, wieder gesperrt) statt eines Dauer-Zwangsgehens?
      Und: Sind die beiden HUD-Balken (Gold für XP, Blau/Rötlich für Ausdauer) im Spiel
      tatsächlich klar unterscheidbar, oder wirkt die Färbung zu ähnlich/zu grell?

- [ ] **Wegwerf-Inszenierung** (Branch `feature/wegwerfen-sichtbar`) — gezielt ansehen:
      Ist die Geste als Wegwerfen **erkennbar**, oder sieht sie nach etwas anderem aus?
      Fällt der Müll plausibel, oder schwebt er? Steht der Spruch in der richtigen Höhe
      und ist er lesbar (Label3D hängt am doppelt skalierten NPC-Node und wird
      gegengerechnet — genau da geht so etwas gern schief)? Kommt der Ton als trocken
      an oder als aufdringlich? Sind 60 % Sprechwahrscheinlichkeit zu viel oder zu wenig?
      Und: Bleibt in der Nähe eines Passanten mal ein Spruch hängen?

- [ ] Kartenlayout (Hof, Dorf, Fuchs-Zone, Einsiedlerhütte, Hügel) ist rechnerisch
      überlappungsfrei, aber nicht live angesehen. Falls Häuser/Bäume/Hügel zu nah
      beieinander stehen: Koordinaten in `setup_map_layout()`, `FOX_ZONE_CENTER`,
      `HERMIT_HUT_POS` in `main.gd` anpassen.
- [ ] Hügel-Kollision (`create_trimesh_collision()` auf dem prozeduralen Kuppel-Mesh)
      sollte funktionieren, ist aber noch nie erklettert worden.
- [ ] Reh-Herdenkohäsion und Hasen-Timing sind nach Gefühl gewählt, nicht getestet —
      ggf. `DEER_FLEE_HOP_DISTANCE`, `RABBIT_FLEE_DISTANCE` nachjustieren.
- [ ] Fuchs-jagt-Hase (Pirschen, Tragen, Absetzen) — **vom Nutzer am 2026-09-19 im Spiel
      gesehen.** Sein Urteil: „eigentlich geht's … der ist halt immer an derselben Stelle und
      läuft dann nochmal hin. Lass es erstmal so." Also **nicht anfassen**, bis er etwas
      anderes sagt. Notiert bleibt der Befund: der Fuchs beginnt jede Jagd an derselben Stelle.
- [ ] Food-Deko-Platzierung am Marktstand ist grob geschätzt (Tischgröße nicht vermessen).

---

## Stand der Branches (2026-09-20)

**`main` ist auf dem aktuellen Stand, es ist nichts mehr offen.** `git branch --no-merged
main` ist leer. Zuletzt gemergt (vom Nutzer freigegeben):
`fix/playtest-ui-und-tempo` — die fünf Sofort-Punkte plus den zweiten Durchgang
(Sprung, Grundtempo, Steuerungs-Tab), neun Commits.

`feature/multiplayer` und `feature/hintergrundmusik` liegen noch herum, sind aber nur
ältere Stände: beide Konzeptnotizen sind in `main` enthalten. Löschen darf sie der Nutzer.

Merges gibt weiterhin ausschließlich der Nutzer frei (Arbeitsregel 2). Alles Gemergte ist
per Syntaxprüfung, Headless-Lauf, Simulation und Messungen geprüft; **gespielt ist nichts
davon** — siehe *Ungeprüft*.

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
