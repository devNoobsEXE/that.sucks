# TODO – Idle Cigarette Game

## Zuletzt erledigt
- [x] Grundlegender Umbau nach Live-Test-Feedback (Sprachnotiz nach dem zweiten F5-Test):
      (1) **Weg hat jetzt wirklich Vorrang**: hof_spine/dorf_spine sind feste, durchgehende
      Wegpunkte, die Häuser werden seitlich davon versetzt (offset_house_beside_path/
      offset_house_away_from) statt der Weg an die Häuser angepasst zu werden - vorher blieb
      an Hausstellen einfach Wiese ohne Weg übrig, jetzt läuft der Weg durch und die Häuser
      stehen wie an einer echten Dorfstraße daneben. Per Debug-Messung (Abstand jedes Hauses
      zu jedem Wegsegment) und Karten-Render verifiziert, keine Überlappung mehr,
      (2) **Weg führt nicht mehr durch den See**: LAKE_WAYPOINT deutlich weiter nördlich
      gesetzt, Speiche vom Marktstand dorthin umgeleitet - Abstand zum Ufer jetzt >12 (vorher
      9.4, lag innerhalb der Uferlinie), (3) **Hügel-Verschwinden behoben**: die alte
      Abstandssuche (Wege/Zonen/Gebäude) ließ bei 7 statt 3 Häusern + Dorfstraße kaum noch
      freie Fläche übrig, keine der 150 Versuche fand mehr eine Stelle. Jetzt 3 kleinere,
      unterschiedlich hohe Hügel statt einem großen (wirkt außerdem "dynamischer", wie
      gewünscht), großzügigere Versuchszahl (400) und leicht gelockerte Puffer - in allen
      Testläufen zuverlässig 3/3 platziert, (4) **Wald nochmal spürbar dichter**: Haupt-Wald-
      Versuche 38→70, Wäldchen-Gruppen dichter (9-15 statt 5-8 Bäume) plus 2 zusätzliche
      Gruppen, mehr Streubäume, (5) **Rehe/generelles "Ruckeln" behoben**: Ursache war ein
      hartes node.rotation.y = atan2(...) jeden Frame - bei den framegenauen Flucht-/
      Trennungs-/Kohäsionskräften sah das wie ein sekundenschnelles Kopf-Umdrehen aus. Neue
      face_direction()-Hilfsfunktion dreht jetzt sanft (lerp_angle) statt hart zu snappen,
      für alle Tiere UND Passanten, (6) **Tiere laufen nicht mehr blind gegen Bäume**: neue
      get_tree_avoidance_push() gibt beim Wandern/Fliehen eine leichte Ausweich-Kraft von
      nahen Bäumen (kein echtes Pathfinding, aber deutlich weniger Kollisionen)
- [x] **Fuchs jagt jetzt wirklich Hase** (war vorher nur als Zonen-Überschneidung ohne
      tatsächliches Verhalten angelegt): neues "hunter"-Verhalten für den Fuchs - pirscht sich
      beim normalen Wandern an, sobald ein Hase in FOX_DETECT_RADIUS (12) ist, sprintet drauf
      zu (schneller als die Hasen-Flucht), bei Kontakt "klebt" der Hase am Fuchs (State
      "caught", eigenes Verhalten pausiert komplett), wird zur Fuchs-Zone getragen, dort
      losgelassen (rennt zurück in die Wiese), kurze Cooldown-Pause (8s), dann normales
      Wandern für beide weiter
- [x] Weitere Funde aus dem Video-TRANSKRIPT (Ton, nicht nur Bild) gefixt: (1) Wege liefen
      mitten durch Häuser statt daneben zu enden - neuer house_edge()-Helfer schneidet den
      letzten Wegabschnitt vor dem Hausrand ab, (2) fliehende Rehe liefen ineinander (Herden-
      Kohäsion ohne Abstoßung) - Trennungs-Kraft ergänzt, (3) Hasen (und eigentlich alle Tiere
      außer Reh) schwebten leicht über dem Boden - PET_Y_OFFSET war ein einzelner Wert für
      alle Arten, per GLB-Vermessung bestätigt: nur das Reh startet wirklich bei Y=-0.30, der
      Rest bei Y=0 (jetzt PET_Y_OFFSETS pro Art), (4) Shop-Schild hängt jetzt direkt an der
      Bude (Dachkante) statt separat auf eigenen Pfosten daneben zu stehen, (5) Grasbüschel am
      Wegrand mit mehr Abstand, damit sie nicht auf den (jetzt dichteren) Wegkacheln landen
- [x] Drei Bugs aus Video-Feedback gefunden & gefixt: (1) Hügel hatte hässliches Karo-Muster
      statt runder Kuppel (manuelle Dreiecks-Normalen durch st.index()+generate_normals()
      ersetzt), (2) Hügel landete mitten im Shop/Teich (Abstandssuche berücksichtigte die
      eigene Größe des Hügels gar nicht - jetzt eigener Radius überall mit eingerechnet),
      (3) Hof/Dorf/Einsiedlerhütte standen teils fast am Zaun (Koordinaten mit deutlich mehr
      Rand-Abstand neu gesetzt)
- [x] Wegkacheln überlappen jetzt stärker + zufällige Rotation - vorher blieben zwischen den
      unregelmäßig geformten Dirt-Patch-Kacheln sichtbare Lücken/Risse (ebenfalls per Video
      bestätigt); löst das grundsätzliche "wirkt wie Kacheln statt Weg"-Problem aber nicht,
      siehe weiterhin offener Punkt "organischere Wege" unten
- [x] Zaun repariert (dritter Anlauf, jetzt richtig): Kenney-Fence-Modell hat pro Kachel
      ZWEI eigene Pfosten (an den Rändern) samt Seil, das nur diese beiden eigenen Pfosten
      verbindet - direkt aus der GLB-Vertexgeometrie vermessen. Kacheln werden jetzt mit
      exakt dem Versatz aneinandergereiht, bei dem sich der rechte Pfosten einer Kachel mit
      dem linken der nächsten deckt (FENCE_POST_MERGE_STEP), und die Kachelzahl pro Wand so
      gewählt, dass der Rest symmetrisch auf beide Ecken verteilt wird statt einseitig
      überzustehen
- [x] Karte nach zweiter Nutzer-Skizze umgebaut: kleiner "Hof" oben links (2 Häuser, Zuhause
      von Hund/Katze), richtiges "Dorf" unten links (5 Häuser rund ums Schweine-Gehege, mit
      eigener kleiner Dorfstraße), neue Fuchs-Zone die sich bewusst mit der Wiese
      überschneidet, abgelegene Einsiedlerhütte (mit einsamem Bewohner) ganz bewusst OHNE
      Weganschluss
- [x] Reh-Fluchtverhalten erweitert: fliehen jetzt auch vor Passanten (nicht nur vor dem
      Spieler), sprinten weiter und schneller weg, leichte Herden-Kohäsion (fliehende Rehe
      ziehen sich leicht zueinander, laufen eher als Gruppe)
- [x] Hasen haben jetzt ein eigenes "skittish"-Verhalten: kurzer Hopser zur Seite bei
      Annäherung (Spieler oder Passant), viel kürzer/undramatischer als die Reh-Flucht
- [x] Wald deutlich dichter (mehr Bäume) und mit größerer Größenvarianz (echte kleine und
      große Bäume gemischt statt fast gleicher Höhe)
- [x] Wiese hat jetzt gezielt viele zusätzliche Grasbüschel, damit sie nicht leer wirkt
- [x] Experimentier-Hügel: ein einzelner, organisch abgerundeter Hügel (prozedurales
      Kuppel-Mesh mit eigener Kollision) sucht sich automatisch eine freie Stelle abseits
      von Wegen/Gebäuden/Tierzonen - Test, ob Höhenunterschiede grundsätzlich gut aussehen,
      ohne gleich ein ganzes Terrain-System aufzubauen
- [x] Kollision Spieler ↔ NPCs/Tiere/Tresen: bisher war das alles rein optisch, man konnte
      Passanten, Verkäufer, Tiere und den Kassentresen einfach durchlaufen. Jetzt hat jede
      Figur eine unsichtbare Kapsel-Kollision (Tiere passend zur jeweiligen Körpergröße),
      der Tresen eine Box-Kollision
- [x] Passanten bleiben an Wegenden kurz stehen (Idle-Animation, 3-8s) statt sofort
      umzudrehen - wirkt eher nach "ich bin am Ziel angekommen" als nach ewigem Pendeln.
      Echte Zuordnung "NPC gehört zu Haus X" ist noch offen (siehe unten)
- [x] Müll mit unterschiedlicher Wertigkeit: Kippen bleiben häufigster/wertärmster Fund
      (1 Punkt), liegengebliebenes Obst (Apfel/Banane, 3 Punkte) und Essen (Burger,
      6 Punkte) tauchen seltener, dafür wertvoller auf
- [x] Kleines Wegweiser-Schild (zwei Pfosten + Tafel) am Rondell-Rand zusätzlich zum
      weithin sichtbaren "SHOP"-Schriftzug übers Dach
- [x] Ego-Arme entfernt - der echte animierte Charakter übernimmt das jetzt automatisch in
      der Third-Person-Ansicht
- [x] Tiergrößen art-gerecht gestaffelt und insgesamt größer
- [x] Echter NPC-Bug gefunden & gefixt: Passanten liefen nach hartkodierten Alt-Koordinaten
- [x] Charakterauswahl-Bildschirm, Hauptmenü/Startbildschirm, F3-Debug-Overlay,
      Speichern/Laden, Auflösungs-Fix (siehe Grundsystem unten für Details)

## Direkt als Nächstes dran (explizit vom Nutzer angefragt, konkret ausformuliert)
- [ ] **Mülleimer-System**: kaufbar im Shop (neues Item), mit F an einer Stelle platzierbar
      (begrenzte Anzahl gleichzeitig, z.B. 3), zieht Müll in der Nähe automatisch rein
      (ähnlich Magnet-Radius, aber stationär) und sammelt einen eigenen Zwischen-Zähler.
      Läuft man mit F wieder ran, wird er geleert - Inhalt wandert in cigarette_collected.
      Eigene kleine Wirtschaft on top vom reinen Einsammeln
- [ ] **Organischere, verschlungenere Wege**: aktuell sind Wege aus einzelnen quadratischen
      Kacheln gestapelt (PATCH_DIRT_MODEL, wirkt wie ein Block-System à la Minecraft). Für
      wirklich fließende, geschwungene Wege bräuchte es vermutlich eine andere Technik -
      z.B. ein zusammenhängendes Straßen-Mesh entlang einer Kurve (Path3D/Curve3D +
      prozedurale Mesh-Extrusion) statt Einzelkacheln. Braucht einen technischen Anlauf,
      ist nicht mit den bisherigen Bausteinen einfach nachrüstbar
- [ ] **Hütten mit echten Wänden statt offener "Outposts"**: BUILDING_STRUCTURE/PLATFORM/
      ROOF sind aktuell eher offene Gerüst-Modelle (per Video/Transkript nochmal bestätigt:
      "Outpost-Varianten-Gefühl"). Nutzer-Idee: Wände einfach aus Grundkörpern (Box-Meshes)
      selbst zusammensetzen, ähnlich wie beim Zaun-Fix - bräuchte dafür zuerst eine Vermessung
      der BUILDING_STRUCTURE_MODEL-Geometrie (Pfosten-Positionen), um die Wandflächen richtig
      zwischen die vorhandenen Stützen zu setzen. Alternative: passende Wand-Module aus einem
      anderen Kenney-Pack suchen, siehe Asset-Frage unten

## Offene Entscheidungen (brauchen kurz dein Okay, bevor wir sie bauen)
- [ ] **Automatisches vs. manuelles Sammeln**: aktuell sammelt man beim Vorbeilaufen
      automatisch ein. Idee aus dem Brainstorm: am Anfang muss man wirklich draufklicken/
      interagieren, und erst ab einer gewissen Menge (z.B. 20 Stück) kann man sich einen
      Magneten/"Ballon mit statischer Ladung" kaufen, der danach automatisch einsammelt.
      Wäre ein spürbarer Eingriff ins Grundgefühl - vorschlag: erstmal so lassen wie jetzt
      und die Idee als optionalen "Hardcore-Start" oder späteres Upgrade-Gegenstück behandeln
- [ ] **Asset-Quellen jenseits Kenney.nl**: für Gegenstände, die man in der Hand trägt
      (Mülleimer, Werkzeug), ein Zigarettenstummel-Modell mit mehr Detail, ein richtiges
      Schild/Ladentisch-Modell für den Shop, oder richtige kleine Häuser mit Wänden, haben
      die bisherigen Kenney-Packs nichts Passendes. Müsste man gezielt suchen (weitere
      Kenney-Packs wie "Nature Kit"/"Furniture Kit", oder eine andere CC0-Quelle wie
      Poly Pizza / Quaternius) - sag Bescheid, wenn ich dort mal stöbern soll

## Mittelfristig (größere, aber klar umrissene Bausteine)
- [ ] NPCs "gehören" zu einem Ort: fest zu einer Hütte gehören, ab und zu zu einem Ziel
      laufen, dort kurz bleiben und zurückkehren. Kleiner Baustein (Pause an Wegenden)
      ist schon da
- [ ] Kollisionsprüfung für Bäume/Hütten/Shop-Deko GEGENEINANDER (aktuell nur Abstand zu
      Wegen und zu "occupied_positions" geprüft, Deko kann sich untereinander noch
      leicht überlappen)
- [ ] Tutorial-Hinweise beim ersten Mal, mit Skip-Button
- [ ] Hintergrundmusik/Ambiente-Sound (Wind, generelle Atmo) - aktuell nur Pickup/Level-up-SFX
- [ ] Tastenbelegung (Key-Bindings) im Einstellungsmenü änderbar machen
- [ ] Tiere helfen beim Sammeln: Hund/Katze laufen in einem Radius mit statt stur hinterher,
      sammeln selbst Müll ein (sichtbar am Tier, bis zu einer Kapazitätsgrenze), Spieler
      kann es ihnen abnehmen
- [ ] Achievements/Statistik-Bildschirm - braucht zuerst simples Stat-Tracking
- [ ] Wetter-Effekte (Regen, fallende Blätter) - rein optisch
- [ ] Tag/Nacht-Zyklus (aktuell feste ProceduralSkyMaterial-Beleuchtung)
- [ ] Mehr Shop-Items / richtige kleine Wirtschaft (Kosten steigen mit Level, mehr Auswahl)
- [ ] Eigene Outfits/Farben für den gewählten Charakter statt nur Modell-Auswahl
- [ ] Minimap oder Kompass-Pfeil zum Shop
- [ ] Partikel-/Sound-Feedback, wenn ein Tier zum ersten Mal gerufen wird
- [ ] Schwimmen/Eintauchen am See (aktuell rein dekorativ, man geht nicht unter)
- [ ] Falls sich der Experimentier-Hügel gut anfühlt: mehr davon, evtl. sanftere große
      Bodenwellen statt nur einzelner Hügel - erst nach Feedback zum ersten Hügel

## Langfristig / große Bausteine
- [ ] Zweite Karte/Gebiet: gleiches Grundmuster (Shop in der Mitte), über Eingänge mit der
      bestehenden Karte verbunden - macht auch die Minimap relevanter
- [ ] Multiplayer

## Bekannte Unsicherheiten (nicht visuell geprüft, bei Gelegenheit gegenchecken)
- Food-Deko-Platzierung am Marktstand ist grob geschätzt (Tischgröße nicht exakt vermessen)
- Hof/Dorf-Kartenlayout ist jetzt per Debug-Ausgabe (Abstand jedes Hauses zu jedem
  Wegsegment/Zaun/Gehege) UND per gerendertem Karten-Schema geprüft (nicht mehr nur
  rechnerisch blind) - im schlechtesten Fall (Wegwobble zufällig ungünstig) kommt ein
  Weg einem der beiden nördlichen Dorf-Häuser bis auf ~5.7 Einheiten Zentrumsabstand nahe,
  das eigentliche Gebäude-Mesh ist aber deutlich kleiner als der Platzierungs-Puffer (6.0),
  sollte also nicht sichtbar überlappen - trotzdem live gegenchecken
- Reh-Herden-Kohäsion und Hasen-Skittish-Timing sind nach Gefühl gewählt, nicht live
  getestet - ggf. DEER_FLEE_HOP_DISTANCE/RABBIT_FLEE_DISTANCE etc. nachjustieren
- Hügel-Kollision (create_trimesh_collision() auf dem prozeduralen Kuppel-Mesh) sollte
  funktionieren, ist aber nicht live erklettert worden

## Grundsystem (steht bereits)
- [x] Bewegung, Springen, Kamera, First-/Third-Person-Wechsel (V)
- [x] Zigaretten/Müll sammeln + Counter, Level-System mit 10 Rängen + Popup + Fortschrittsbalken
- [x] Shop: 4 kaufbare Upgrades (Köcher, Laufschuhe, Magnet, Greifzange)
- [x] Einstellungsmenü (ESC): Auflösung, Vollbild, V-Sync, Sensitivität, Sichtfeld
- [x] Sound-Effekte + Partikel-Effekt beim Einsammeln
- [x] Echte Charaktermodelle mit Animationen (12 Varianten, Verkäufer-NPC am Shop)
- [x] Zaun als Weltbegrenzung (jetzt mit sauber verankerten Pfosten)
- [x] Charakterauswahl-Bildschirm
- [x] Hauptmenü/Startbildschirm
- [x] F3-Debug-Overlay
- [x] Speichern/Laden
- [x] Kollision zwischen Spieler und NPCs/Tieren/Tresen
- [x] Müll mit unterschiedlicher Wertigkeit (Kippen + Essensreste)
- [x] Hof/Dorf/Fuchs-Zone/Einsiedlerhütte-Kartenlayout
