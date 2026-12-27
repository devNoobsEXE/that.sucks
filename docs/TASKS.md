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

## Aus dem Playtest mit dem Nutzer (2026-10-14) — Dorf innen

Gespielt auf dem Stand mit Häusern innen und Dorfdetails (`feature/shop-dach-schild`). Der Nutzer
wörtlich (Auszüge): „Die Möbel haben eine gute Größe. Das Licht drinnen finde ich auch toll. Das
hat auch keine Lampe, das könnte man vielleicht bemängeln. Draußen die Details passen auch, es ist
sehr schön, die Hecken sind nicht zu klein, stimmig. Das Einzige: da steht immer ein hoher Hocker
an Schreibtischen. Man sitzt normalerweise auf einem normalen Stuhl. Die Decken, da sind
tatsächlich Schlitze drin in den Mitten immer. Bei den großen Häusern sieht das ganz gut aus, bei
den kleineren ein bisschen weird. Bei den großen Häusern fehlt ein Treppenhaus, da kommt man nicht
in den zweiten Stock — nicht tragisch, als To-Do aufschreiben. Vielleicht sollte man noch Lampen
reinstellen. Die Straßenlaternen könnte man, falls man einen Tag-Nacht-Rhythmus reinbringt, angehen
lassen — vielleicht schon mal Lichter reinbauen, die angehen, wenn es dunkel wird. Und vielleicht
provisorisch eine Art Test-Account, den ich aktivieren kann, wo ich Parameter wie Tag-Nacht
einstellen kann."

- [x] **Möbelgröße, Innenlicht, Außendetails, Hecken** - vom Nutzer bestätigt, nichts zu tun.
- [x] **„Hoher Hocker an Schreibtischen".** Ursache im Code: `HOUSE_FURNITURE` stellte an beide
      Schreibtische (Hof Ost, Dorf Nord 1) `stoolBar.glb`, einen Barhocker. Jetzt `chairDesk.glb`
      (Schreibtischstuhl, gemessen 0,33 x 0,61 x 0,31, mit Maßstab 2 passend zur Schreibtischhöhe).
      Der Hocker ist als Modell `stool` noch in `FURNITURE`, aber unbenutzt.
- [x] **„Schlitze in den Decken".** Ursache: Bei einstöckigen Häusern sieht man von innen die
      Unterseite des Dachs; die beiden Dachhälften stoßen am First in der Hausmitte aneinander
      (`build_house_roof`, je Spalte ein Stück mit `+x`-Rand auf z = 0), dort und im offenen
      Dachgeschoss darüber entstand der Spalt. Bei Zweistöckern war es dasselbe über dem
      Obergeschoss. Jetzt schließt eine `floorFull`-Platte knapp unter der Wandoberkante
      (`build_house_interior`) jedes Haus nach oben ab; das Dach bleibt unverändert. **Die Ursache
      ist aus Modellmaßen und Code abgeleitet, nicht im Spiel gesehen** - siehe *Ungeprüft*.
- [x] **„Keine Lampe".** Je Raum ein Lampenmodell aus dem Furniture Kit: Tischlampe
      (`lampSquareTable`) auf dem Nachttisch neben dem Bett bzw. auf der Kommode in der
      Einsiedlerhütte, Stehlampe (`lampSquareFloor`) in den Obergeschossen. Das bisherige warme
      Raumlicht (Farbe, Energie 1,5) hängt jetzt an der Lampe statt frei im Raum.
- [ ] **Treppenhaus in den Zweistöckern** (Nutzer: „Bei den großen Häusern fehlt ein Treppenhaus,
      da kommt man nicht in den zweiten Stock — nicht tragisch, als To-Do aufschreiben"). Gehört
      zum Punkt *Treppe und begehbares Obergeschoss* im Abschnitt vom 2026-10-06 (Abend): Treppe
      (`stairsOpen.glb` / `stairs-wood.glb`), Loch in der Zwischendecke (zwei Platten statt einer,
      siehe `build_house_interior`), Kollision oben. Nicht gebaut.

**Zweiter Durchgang am selben Tag** (nach dem Gespielten mit den Änderungen oben). Der Nutzer
wörtlich (Auszüge): „Die Schlitze in der Decke sind weg, das ist perfekt. Die Stühle sind okay. Die
Lampen sitzen auf den Nachttischen, die sind vielleicht ein bisschen groß, ich bin mir nicht ganz
sicher. Das Licht leckt leider auch nach draußen — das erkennt man so ein bisschen an diesen
Vertiefungen, glaube ich; ich kann es nicht ganz sehen, weil ich keinen Tag-Nacht-Rhythmus habe.
Und diese Zierleisten an den Häuserwänden, die gehen nicht ganz um die Ecke: diese Steinleisten,
die sollen immer in den Ecken sein, das sind zwei Kanten und die sind irgendwie nur an einer."

- [x] **Schlitze in der Decke weg, Stühle okay** - vom Nutzer bestätigt, nichts zu tun.
- [x] **„Steinleisten gehen nicht um die Ecke - zwei Kanten, nur an einer".** Der Eintrag vom
      2026-10-06 (Abend, „Eckpfosten nur an einer Seite") war **nur halb diagnostiziert**: Dass
      der Pfosten an jeder Ecke steht, stimmte nach 301ca53, half aber nicht. **Ursache im
      Modell** (Vertexdaten, Draufsicht): `wall-corner-detail` ist nicht spiegelsymmetrisch. Die
      Eckquader laufen voll an der +z-Außenfläche (x 0,37...0,5, 3 cm vorstehend); an der
      +x-Außenfläche ist nur ein 2,5-cm-Stummel (z 0,475...0,5). Von den zwei sichtbaren Kanten
      der Ecke trug also immer nur eine den Pfosten. **Behoben:** eine an der Diagonale x=z
      gespiegelte Kopie (`scale.x = -1`, +90 Grad) an jeder Ecke, in jedem Geschoss
      (`build_house_cell`). Beleg: Schnitt in 0,4 m Höhe von oben und Außenansicht aus allen vier
      Ecken von Haus 3 (Zweistöcker) - der Eckring umschließt jetzt beide Kanten.
- [x] **Lampen „vielleicht ein bisschen groß".** Gemessen (Modell, im Spiel mal 2,0): Tischlampe
      0,24 x 0,58 x 0,24 m, Nachttisch 0,53 m hoch, Kissenoberkante 0,57 m - die Lampe war so hoch
      wie der Nachttisch. Jetzt Faktor 0,7 (0,41 m hoch, 0,17 m breit) für die Tischlampe und 0,85
      (1,46 m, 72 % der Türhöhe) für die Stehlampe, `FURNITURE_SCALE_FACTOR`. Der Faktor ist eine
      Auslegung, siehe DECISIONS.
- [x] **Licht leckt nach draußen.** Ohne Schatten beleuchtet eine Omni-Lampe alles in Reichweite;
      mit abgedunkeltem Test-Ambient war es als warmer Fleck auf dem Rasen neben den Wänden zu
      sehen (Befund vor der Änderung, Testkamera). Die Reichweite zu kürzen reicht nicht (Lampe an
      der Rückwand braucht fast die Hausbreite). **Behoben** über `light_cull_mask`: jedes Haus
      bekommt eine eigene Render-Layer (ab 3), Wände, Böden, Platten und Möbel liegen darauf, die
      Lampe beleuchtet nur diese Layer und Layer 2 (eigener Charakter). Gelände, Dach, Zierde und
      Nachbarhäuser sind für die Lampe unsichtbar. Dieselbe Ansicht danach: kein Fleck mehr.
      **Bleibt:** Die Fensterlaibungen leuchten von innen (die Innenfläche der Laibung ist Teil der
      Wand, sie liegt in Lampenrichtung) - das sind vermutlich die „Vertiefungen" des Nutzers; bei
      einem beleuchteten Fenster ist das gewollt, nicht entfernt. Einen Lichtkegel auf dem Rasen
      vor dem Fenster gibt es dadurch nicht mehr.

**Dritter Durchgang am selben Tag** (nach den Änderungen des zweiten). Der Nutzer wörtlich
(Auszüge): „Die Steine sitzen an jeder Kante. Aber an den Kanten, wo vor allem Sonnenlicht drauf
fällt, leckt das so rum, weil jetzt die Modelle ineinander stecken. Das sieht grausam aus. Das
wird nur so hell und dunkel - man sieht richtig, dass die Modelle übereinander liegen und
klitschen. Die Lampen wirken stimmiger, die sind auch an, das finde ich sehr toll. Ich glaube,
der Lampenschirm ist nicht wirklich durchlässig. Das Licht kommt oben und unten raus, und der
Schirm ist nicht wirklich erleuchtet, aber das Licht geht irgendwie durch den Schirm durch - die
Physik stimmt nicht ganz. Es ist sehr hell an der Wand, da ist so ein übelster Lichtfleck. Von
außen sieht es voll schön aus, wie das Licht durch [die Fenster] kommt, das ist eigentlich ganz
schön. Drinnen ist es so hell wie vorher, passt. Aber mit den Lampen: guck, dass das Licht ein
bisschen besser ist. Und richtig geil wäre: man geht an die Lampen ran und kann sie mit F an- und
ausschalten. Ach ja, die Betten stecken oft in den Fensterbänken. Und oft steht am Fuß des Bettes
ein Tisch mit Stühlen - das würde niemand so direkt hinstellen, sehr eng."

- [x] **„Steine an jeder Kante", „Lampen stimmiger und an", „Licht von außen durchs Fenster
      schön", „drinnen so hell wie vorher"** - vom Nutzer bestätigt, nichts zu tun.
- [x] **Ecksteine flimmern bei Sonne („Modelle liegen übereinander").** Ursache: Die in
      `852b772` ergänzte gespiegelte Kopie von `wall-corner-detail` lag als zweite Instanz an
      Fasen, Blöcken und Kanten **koplanar** über dem Original (Vertexdaten gemessen, siehe
      DECISIONS). Die Tiefenprüfung kann das nicht entscheiden; dazu kehrt die negative
      Skalierung die Dreiecksrichtung um, die gespiegelte Hälfte wird anders beleuchtet - das
      „hell und dunkel". Beleg per Testkamera (Haus 0, Ecke vorn rechts, Sonne): mit beiden
      Instanzen Zähne und Streifen an der Sonnenkante, ohne die Spiegelkopie sauber, mit dem neuen
      Netz sauber und die Steinquader weiterhin auf beiden Kanten. **Behoben:** `corner_post_mesh()`
      baut einmal ein Netz aus Original und Spiegelhälfte (Spiegelung in die Vertexdaten
      gerechnet) und lässt je Dreieck weg, was die andere Hälfte in derselben Ebene abdeckt.
      Geprüft an allen vier Ecken von Haus 0 und Haus 3, unten und oben, auch an Ecken mit
      Fenster/Läden. **Andere koplanare Überlappungen** (Skript über alle Flächen eines Hauses):
      Dielen/Platten an Wandinnenseiten, Zwischendecke, Dachkanten und Pfosten gegen Wände
      überlappen zwar, liegen aber entgegengesetzt gerichtet innerhalb eines Volumens oder
      hinter einer vorstehenden Fläche und sind aus keiner Sicht sichtbar - nichts zu tun.
- [x] **Lampe „physikalisch unstimmig", „übelster Lichtfleck".** Ursachen im Code
      (`add_house_lamp_light`): (1) das Licht saß bei 90 % der Lampenhöhe, am oberen Schirmrand
      statt in der Schirmmitte; (2) der Schirm war ein graues Material, von innen angestrahlt -
      seine Außenseite liegt vom Licht abgewandt und blieb dunkel, obwohl das Licht ohne Schatten
      ungehindert hindurchging; (3) die Nachttischlampe steht 0,15 m vor der Wand, eine
      Lichtquelle so nah an einer Fläche macht dort einen kleinen sehr hellen Fleck.
      **Behoben:** Licht in der gemessenen Mitte der `lamp`-Flächen (Tischlampe Schirm
      0,14...0,29 im Modell, Stehlampe 0,14...0,86), 0,3 m vor den Schirm gerückt (weg von der
      Wand), Schirm mit eigenem warm leuchtendem Material je Lampe, flacherer Abfall
      (`omni_attenuation` 1,2 -> 0,7) bei Energie 1,5 -> 1,0, kein Glanzlicht. Vorher/Nachher
      derselben Ansicht: mittlere Bildhelligkeit 0,435 -> 0,44, hellstes Prozent 0,77 -> 0,75,
      Fleck an der Wand deutlich weicher (Testkamera, gl_compatibility).
- [x] **Lampen mit F schalten.** `F` an einer Hauslampe (kind `indoor`, im Erdgeschoss) schaltet
      sie, mit Hinweiszeile „F drücken: Lampe ausschalten/einschalten" und Klickgeräusch. Reichweite
      1,8 m (waagerecht), Blickkegel wie beim Aufheben, freie Sicht per Strahl (sonst ließe sich die
      Lampe von außen durch die Wand schalten). Rangfolge und Verhältnis zum Gruppenschalter:
      siehe DECISIONS. Zustand wird nicht gespeichert, Start immer alle an. Beleg per Skript
      (Spieler gestellt, `find_nearby_lamp()`): davor mit Blick ja, hinter der Wand nein, zu weit
      nein, abgewandt nein; Aus: Licht und Schirmleuchten erlöschen; `set_village_lights` schaltet
      weiterhin alle.
- [x] **„Betten stecken in den Fensterbänken".** Ursache (Wandteile gemessen): Bei Holzwänden mit
      Fenster `small`/`round` ragt die Fensterbank 0,13 m in den Raum (Höhe 0,65...0,78 bzw.
      0,52...0,65 m); alle Fensteröffnungen beginnen bei 0,65 m. Das Bett (0,78 m) stand in sechs
      Häusern (Dorf West, Südwest unten und oben, Nord 1, Nord 2, Nordost unten und oben,
      Einsiedlerhütte) direkt vor einem Fenster der Rückwand; in der Einsiedlerhütte auch der
      Beistelltisch vor dem runden Fenster, in Hof West der Beistelltisch vor einem Fenster der
      Vorderwand.
- [x] **„Tisch mit Stühlen am Fuß des Bettes".** Ursache: Das Bett steht mit dem Kopf an der
      Rückwand und ragt 2,25 m in den Raum (Fußende z = -0,06); in den 2 breiten Häusern, in
      Nordost und in der Einsiedlerhütte lag der Esstisch mit Stühlen 0,0...0,5 m dahinter (in Nordost
      überlappte ein Stuhl das Bettfußende). **Alle
      acht Häuser neu gelegt**, siehe DECISIONS für die Regeln. Belegt mit einem Prüfskript:
      keine Möbel vor Fensterzellen (Pflanzen ausgenommen), Tisch/Stühle mindestens 1 m vom Bett,
      Bänke mindestens 0,8 m, Weg von der Tür zu Raummitte und zu allen großen Möbeln frei
      (Kapsel 0,32 m). Pro Haus kurz: Hof West Bank 0,3 m weiter weg, Beistelltisch von vor dem
      Fenster an die rechte Wand; Dorf West Bett rechts hinten, Tisch links vorn, Regal an die
      linke Wand; Südwest unten Bett an die rechte Wand, Regal in die Fensterlücke, Tisch links,
      oben Bett nach rechts, Regal und Stehlampe zur Lücke; Nord 1 Bett neben das Fenster, Schreibtisch
      nach rechts; Nord 2 Bett links, Regal rechte Wand, Tisch rechts; Nordost unten und oben Bett
      neben das Fenster, Tisch auf die andere Seite; Einsiedlerhütte Bett mit dem Kopf an die linke
      Wand, Tisch rechts. Hof Ost war unauffällig und blieb. Per Testkamera von innen gesehen
      (alle acht Häuser, Tür- und Gegenansicht).
- [ ] **Lampen im Obergeschoss lassen sich nicht schalten**, weil man dort nicht hinkommt (keine
      Treppe, siehe *Treppenhaus*). Bis dahin brennen sie dauerhaft, außer ein Tag-Nacht-Rhythmus
      schaltet sie über `set_village_lights`.
- [ ] **Prüfwerkzeuge liegen jetzt in `tools/`** (`testkamera.gd`, `moebel-pruefung.gd`,
      Aufruf im Dateikopf). Falls sie im Alltag gebraucht werden: einen Wrapper (`bash`) dazu.

### Abschluss der Runde am 2026-10-14 (Nutzer, nach dem dritten und vierten Durchgang)

Wörtlich (Auszüge): „Die Lampe sieht gut aus, das Licht sieht auch gut aus, die Ecksteine sehen
ebenso gut aus. Die Position der Betten und Tische sieht jetzt auch besser aus." Und: „Passanten
und Fässer nach der Sperrzone — ich habe jetzt erstmal keine Passanten mehr an den Fässern hängen
sehen. Müsste okay sein."

- [x] **Ecksteine, Lampen (Größe, Licht, Schirm), Betten und Tische** - bestätigt.
- [x] **Passanten und Fässer nach der Sperrzone** - bestätigt, kein Hängenbleiben mehr gesehen.
- [x] **Lampenschalter klang nach Piepton** („das ist kein Klicken"). Ursache: `toggle_001.ogg`
      aus dem Interface-Pack ist ein Ton, kein Klick. Jetzt `metalClick.ogg` (RPG-Audio). **Noch
      nicht gehört.**
- [x] **Shop-Schild** - „das war jetzt nicht so geil, aber ist erstmal in Ordnung". Bleibt so;
      die Alternativen stehen in DECISIONS.md (2026-10-06).
- [x] **Gespeicherte Mülleimer in Haus, Gehege oder Shop** - entschieden: „pack die Mülleimer
      bitte ins Inventar". `restore_saved_buckets()` stellt sie nicht mehr dorthin, sondern
      erhöht den Vorrat und schreibt den Inhalt gut. **Nicht mit einem echten alten Spielstand
      ausprobiert**, nur Start und Syntax geprüft.
- [x] **Einsiedlerhütte ohne Weg** - in Ordnung. Wege zu den Häusern will der Nutzer ohnehin an
      anderer Stelle ausbauen.

## Aus dem Playtest mit dem Nutzer (2026-10-06, Abend) — Dorf innen, Details, Schild

Gespielt auf dem Stand mit Sperrzone, Dorf, Gehege und Shop (`feature/shop-dach-schild`). Der
Nutzer wörtlich: „Schweinestall ist super. Jetzt ist eine schwarze Wand mitten in den Häusern?
Warum? Ich will die ja eventuell auch von innen nutzen, da können eventuell ja auch Treppen und
so rein. Ich komme schon in die Häuser. Shop-Schild ist ja auch irgendwie mit Grundkörpern
gemacht, oder? Wir sollten von diesen Grundkörper-Dingern wegkommen. Ist schön, aber Details
fehlen." Umgesetzt auf `feature/shop-dach-schild`, **noch nicht gespielt**.

- [x] **Schweinestall.** „Schweinestall ist super." Bestätigt, nichts zu tun.
- [x] **Schwarze Wand mitten im Haus.** **Ursache (im Code nachgesehen):** Der dunkle Kern kommt
      aus Commit `301ca53` (`build_house_interior()`): Als Antwort auf „man kann durchschauen"
      mauerte er die hintere Zellenreihe im Erdgeschoss und beide Reihen aller Obergeschosse mit
      einer sehr dunklen Box zu. Ein Haus war damit kein Raum, sondern ein Gang mit Wand dahinter.
      **Behoben:** Kern entfernt, die Häuser sind innen hohl. Unterboden und Zwischendecken aus
      `floorFull.glb` (Furniture Kit) statt aus Quadern. Gemessen: Alle Kit-Materialien sind
      doppelseitig (cull_mode DISABLED), Wandinnenseiten und Dach von unten sind sichtbar - das
      frühere „Dach ist von unten unsichtbar" galt nur für den Strahltest, nicht fürs Auge. Die
      oberste Decke entfällt deshalb. Durchsicht durch gegenüberliegende Fenster ist gewollt.
      Im Testbild (Kamera im Haus) lesen sich alle Räume als Raum, Boden, Wände, Dachunterseite,
      Zweistöcker mit sichtbarem Obergeschoss-Boden.
- [x] **Möblierung.** Je Haus von Hand gelegte Stücke aus dem Furniture Kit (`HOUSE_FURNITURE`):
      Betten, Nachttische, Tische mit Stühlen und Teppich, Regale, Bänke, Schreibtisch, Pflanzen.
      Maßstab 2,0 (gemessen: `doorway.glb` 1,01 hoch = unsere Tür 1,95 m). Kollision nur für große
      Stücke; Türweg per Kapsel-Probe in allen acht Häusern frei. Dazu eine warme Lampe je Geschoss
      (ohne Lampe war der Raum blaugrau und dunkel). Zweistöcker haben oben Bett/Regal, ohne Kollision.
- [x] **Shop-Schild aus Grundkörpern.** `add_sign_box()` ist weg: Schildfläche aus `planks.glb`,
      Rahmen und Aufhängung aus `pillar-wood.glb`; nur die Schrift ist `Label3D`. Banner bleiben.
- [x] **„Details fehlen" (außen).** Brunnenplatz im Dorf (Brunnen, zwei Bänke, zwei Laternen,
      Stichweg), Heukarren daneben, Straßenlaternen an Hof- und Dorfstraße, Bänke an drei
      Fassaden, Vorgarten-Hecken an vier Häusern, Felsen und Hocker an der Einsiedlerhütte.
- [x] **Grundsatz „Sichtbares aus Modellen statt aus Grundkörpern"** in DECISIONS.md festgehalten.
- [ ] **Offen aus dieser Runde:** Treppe und begehbares Obergeschoss (Nutzer: „eventuell") -
      Obergeschoss-Boden liegt, es fehlt Treppe (`stairsOpen.glb`/`stairs-wood.glb`), ein Loch in
      der Zwischendecke und Kollision oben. Verbleibende Grundkörper im Spiel: Kippen-Modell
      (`CylinderMesh` x3 in `cigarette`-Bau), Funkenpartikel (`SphereMesh`), Bodenplatte
      (`BoxMesh`, Absicht, siehe CLAUDE.md) sowie die selbst gebauten Hügel- und Teichnetze.

## Aus dem Playtest mit dem Nutzer (2026-10-06) — Dorf

Gespielt auf `test/dorf` (Häuser mit Vielfalt, Obergeschossen und Bodenfix). Gesamteindruck:
„Die Häuser sehen auf jeden Fall viel besser aus. Richtig geil, auch schön, dass du es so
modular gemacht hast." Die Befunde zu den Häusern, zum Gehege und zur Einsiedlerecke sind auf
`feature/dorf-fantasy-town` umgesetzt, **noch nicht gespielt**; die Shop-Befunde bearbeitet ein
zweiter `umsetzer` auf `feature/shop-dach-schild` (hier nur zur Herkunft).

- [x] **Gras in der Mitte, Dielen außen sichtbar.** „Das Gras unter den Dielen ist jetzt
      weitestgehend weg. Es ist nur in der Mitte — ich denke, da treffen zwei Planken
      aufeinander … Und außen sieht man die Planken auch ein bisschen durch."
      **Ursache (im Code und im Bild nachgesehen):** `build_house_floor()` legte je Zelle eine
      Platte von 0,98 Zellen: zwischen zwei Zellen blieb eine 5-cm-Fuge, durch die man aufs Gras
      sah. Die Bretter reichten bis zum Zellrand, also bündig mit der Wandaußenfläche, und
      standen dort 3 cm über dem Gras (im Bild ein gestrichelter Streifen am Fuß jeder Wand).
      **Behoben:** eine durchgehende Platte je Haus (`build_house_interior()`), Bretter enden an
      den Außenkanten an der Wandinnenfläche.
- [x] **Eckpfosten nur an einer Seite.** „Diese Pfosten an den Seiten, die sind immer nur an
      einer Seite von der Ecke und nicht an beiden Seiten." **Ursache:** Das fertige Eckstück
      `wall-corner` hat nur Holzenden. Der Steinpfosten (`wall-corner-detail`) kam nur an Ecken,
      an denen eine Wand ein Fenster trug — an der Front also oft, hinten nie: vorn Stein,
      hinten Holz. **Behoben:** Steinpfosten an **jeder** Ecke.
- [x] **Obergeschoss: man kann durchschauen.** „Bei den Häusern mit zweiter Ebene sehe ich zwar
      das Modul, aber da kann man irgendwie durchschauen." **Ursache:** Per Strahltest über alle
      Häuser (Strahlen aus 36 Richtungen und mehreren Höhen) nachgewiesen: durch die Wandstücke
      selbst geht kein Strahl, aber durch gegenüberliegende Öffnungen (Fenster vorn, Fenster
      hinten), weil die Häuser innen leer waren; zusätzlich war das Dach von unten einseitig
      (unsichtbar). **Behoben:** dunkler Kern in der hinteren Reihe und allen Obergeschossen, Decke
      unter dem Dach bei jedem Haus; der Vorraum hinter der Tür bleibt begehbar. Danach null
      Durchblicke in allen acht Häusern (Giebel ebenfalls dicht). **Später überholt:** Der Kern wurde
      am Abend wieder entfernt (siehe oben, „Schwarze Wand"). Der Nutzer vermutete „nicht
      richtig gecheckt, wie man das zusammensetzt": Die Stapelung selbst (Geschoss 2,6 m, gemessen)
      war richtig, kaputt war die Leere dahinter.
- [x] **Fensterläden nach innen.** „Bei manchen Fenstern scheinen die Fensterläden nach innen
      aufzugehen." **Ursache:** `wall-window-shutters` (Stein) trägt die offenen Läden auf der
      −x-Seite des Stücks (x 0,325…0,4, GEMESSEN), die Wand sitzt aber am +x-Rand = außen. Die
      Holzvariante hat keine abstehenden Läden, deshalb „bei manchen". **Behoben:** Stück um 180°
      gedreht und nach außen versetzt.
- [x] **Kleine Fenster („Schießscharten") mal ja, mal nein.** „Check nochmal, wo es Sinn macht …
      bei manchen Häusern hast du sie, bei manchen nicht." **Regel jetzt:** nur in Rück- und
      Seitenwänden, nie in der Fassade; jede Rückwand trägt eines (DECISIONS.md).
- [x] **Zweistöcker nur im Dorf, Einsiedlerecke einstöckig.** „Die zweistöckigen Häuser:
      eigentlich gut, kann man so lassen. Bei der Einsiedlerecke würde ich nur einstöckige
      Häuser nehmen. Nur im Dorf, wie jetzt, ein, zwei zweistöckige." Hof West ist jetzt
      einstöckig; zwei Zweistöcker bleiben im Dorf (Südwest, Nordost). Die Einsiedlerhütte war
      schon einstöckig.
- [x] **Schweinegehege mit Kit-Zaun, ans Haus gelehnt (Nebenaufgabe).** Der Nutzer: „Kannst du
      gerne auch dann an ein Haus ransetzen, das wirkt einfach ein bisschen schöner zusammen."
      Der Pfostenring ohne Kollision ist ersetzt durch `fence`/`fence-curved`/`fence-gate`/
      `fence-broken` des Kits, an der rechten Wand von Dorf Nord 2; Zaun mit Kollision, Tor
      aufgeschwenkt ohne Kollision. Details: DECISIONS.md.
- [x] **Kamine sitzen.** „Kamine sitzen, das passt." Bestätigt, nichts zu tun.
- [x] **Zweistöcker nicht zu mächtig.** Bestätigt (siehe oben, „kann man so lassen").
- [ ] **Shop: Dach eins runtersetzen.** „Das Dach vom Shop eins runtersetzen." Bearbeitet auf
      `feature/shop-dach-schild` (zweiter `umsetzer`), nicht hier.
- [ ] **Shop-Schild.** „Das Shop-Schild … sieht ein bisschen scheiße aus." Ebenfalls auf
      `feature/shop-dach-schild`.

## Aus dem Playtest mit dem Nutzer (2026-10-04, spät) — Dorf

Gespielt auf `test/dorf` (Dorf aus dem Fantasy Town Kit). Gesamteindruck: „Sieht schon mal gut
aus … Das Dorf ist süß." Drei Befunde, umgesetzt auf `feature/dorf-fantasy-town`, **noch nicht
gespielt**.

- [x] **Gras unter den Dielen.** „Durch die Bodendielen sieht man das Gras durch."
      **Ursache (im Code und an den GLB-Vertexdaten nachgesehen):** `planks.glb` ist keine
      Platte, sondern einzelne Bretter mit Fugen; die Oberseiten liegen auf 0,06 / 0,03 / 0,0
      über dem Modellursprung. `build_house()` setzte den Ursprung auf `PATH_SURFACE_HEIGHT -
      0,06 * 2,6` = −12,6 cm (Modell auf Zellmaßstab 2,6 vergrößert, damit auch die Dicke) — nur
      das höchste Brett ragte über das Gelände, die niedrigeren Flächen und alle Fugen lagen
      darunter. **Behoben:** Boden nur in der Fläche skaliert (Dicke 1:1, höchstes Brett wieder
      +3 cm) und eine geschlossene dunkle Platte darunter (`build_house_floor()`).
- [x] **Häuser unterschiedlicher gestalten.** „Vielleicht kann man die Häuser unterschiedlicher
      gestalten." **Ursache:** Alle Häuser kamen aus derselben Regel (`build_house_cell` mit fest
      verdrahteten Fenstern, ein Dach, 3 breit). **Umgesetzt:** Jedes Haus hat einen von Hand
      festgelegten Zuschnitt (`style`, deterministisch, kein Zufall) mit Fensterart je Zelle
      (Glas, rund, klein, Läden), Wand-Details (Kreuz, waagerecht, diagonal), steilem oder
      flachem Dach, Dachfenstern, Kamin, Laterne, Bannern und Breiten 2 bis 4. Liste je Haus:
      DECISIONS.md. Damit ist auch die Scheunen-Frage (Ungeprüft) teilweise entschärft: zwei
      Häuser sind jetzt nur 5,2 m lang.
- [x] **Zweites Stockwerk.** „Wie ist es mit einem weiteren Stockwerk auf manche Häuser?"
      **Umgesetzt:** drei von acht Häusern (Hof West, Dorf Südwest, Dorf Nordost), Wände
      gestapelt, Dach oben, geschlossene Geschossdecke, innen nicht begehbar, ohne Kollision im
      Obergeschoss. Mit dem früheren Befund „zwei Stockwerke statt einem" (Abschnitt Abend) ist
      das **kein** Widerspruch: Damals störte die zusammengestückelte Plattform, nicht das zweite
      Geschoss selbst — der Nutzer fragt jetzt ausdrücklich danach.

## Aus dem Playtest mit dem Nutzer (2026-10-04, Abend)

Gespielt auf `test/huetten-waende` (Hütten-Wände + Müll-Modelle + Shop-Deko).

- [ ] **Die Wände wirken zusammengeschustert.** „Du hast ja jetzt einfach nur irgendwelche
      Quader reingesetzt … man sieht die Querbalken ein bisschen durch … ich dachte, du hast
      richtige Wände." Das Braun ist „okay", aber nicht die Pfostenfarbe. **Ursache:** Die
      Mini-Market-Wände waren nachgemessen 1,8 m dick, der `umsetzer` hat deshalb 0,06 dünne
      Box-Platten mittig in die Pfosten gesetzt — die Gerüstbalken liegen außen und bleiben
      sichtbar. Weiter offen; siehe *Hütten mit echten Wänden*.
- [ ] **Keine Tür, nur ein Loch; Fenster ohne Glas.** „Eine Tür sehe ich leider gar nicht" —
      der Durchgang zeigt aber „immer so sinnvoll zum Weg, das passt", und man kommt durch.
      Fenster: „Da sollte eigentlich auch was hin."
- [ ] **Zwei Stockwerke statt einem, und das Dach sitzt unterschiedlich hoch.** Hütten mit
      Plattform sehen zweistöckig aus; ohne Plattform „setzt das Dach doch tiefer drauf …
      ein bisschen weird". Gewünscht: ein Stockwerk. Ursache: `build_hut()` stapelt
      wahlweise Plattform und Dach auf das Gerüst.
- [ ] **Häuser stehen zu weit auseinander und nicht am Weg.** „Ich dachte, die würden näher
      aneinander stehen … der Weg führt auch nicht zu den Häusern." Dazu die Idee, zwei
      Hütten zu **einer längeren** zusammenzusetzen. Das ist Layout (`setup_map_layout`,
      `setup_paths`), nicht Hüttenbau.
- [x] **Begleittier läuft nicht durch die Hütten.** „Die Katze läuft dran vorbei, ist okay."
      Die zurückgestellte Frage unter *Wartet auf Entscheidung* bleibt damit ruhen.
- [x] **Der neue Müll gefällt.** „Sieht eigentlich ganz gut aus … gefällt mir."
- [x] **Fass-Kollision wirkt**, man kommt nicht mehr durch, und der Platz vor dem Tresen ist
      ohne die Lebensmittel „sauber, das ist in Ordnung".
- [x] **Passant hängt am Fass statt darum herum** („der checkt das Pathfinding irgendwie nicht
      … eine Zone um den Shop, wo kein Passant langläuft, vielleicht auch kein Müll").
      *Umgesetzt auf `fix/fass-verkaeuferin`, noch nicht gespielt.* **Ursache:** Route 0 war
      eine Gerade vom Ursprung zum Rondell-Süd-Punkt und schnitt als Sehne quer durch den
      Platz; ein Passant, der frontal auf das Fass zuläuft, hat kein Pathfinding, nur Kräfte —
      Weg- und Fass-Kraft hoben sich auf (die 6.0 aus 1031f0f verschob das nur). **Änderung:**
      Route 0 endet jetzt am Rondell-Punkt der Dorf-Speiche (Anschluss an Route 3 per
      `build_route_connections()`). Neu `SHOP_NPC_ZONE_RADIUS` (= Rondell 4,5 m) und
      `is_in_shop_zone()`: Müll wird in der Zone neu gewürfelt bzw. bei Passantenwurf an den
      Rand geschoben; Eimer in der Zone zieht keine Passanten an. Ausweichstärke wieder 2.0,
      `NPC_OBSTACLE_PUSH_STRENGTH` entfernt. Nachgemessen (6 Starts): kein Routenpunkt näher
      als 4,5 m am Shopmittelpunkt. Sichtbare Wegkacheln enden am Rondell, passt zum Ring.
- [x] **Verkäuferin näher an die Kasse.** *Umgesetzt auf `fix/fass-verkaeuferin`, noch nicht
      gespielt.* Kasse aus der GLB gemessen: 0,85 × 0,85 × 0,59 m, mal `CHARACTER_SCALE` 2;
      Rückseite bei Shop-z −0,4. Verkäuferin von z −1,2 auf −0,8 (Kapselradius 0,35 + 0,05
      Luft). Das Fließband bleibt („sonst lassen wir das erstmal so", kein anderes Modell im
      Pack). Beim Messen aufgefallen: die Kassen-Kollisionsbox (0,9 × 0,6, z 0,1…0,7) deckt
      nur einen Teil des Modells (z −0,4…1,3) ab — siehe neue Aufgabe unten.
- [ ] **Kassen-Kollision passt nicht zum Modell.** Box in `setup_shop()` ist 0,9 × 0,6 m,
      das Modell 1,7 × 1,7 m (nach Skalierung); man kann in die vordere und hintere Hälfte
      hineinlaufen. Nicht angefasst, nur aufgefallen.
- [ ] **Der Shop darf später in dieselbe Richtung gehen** wie die Hütten — beantwortet die
      Frage unter *Wartet auf Entscheidung* grundsätzlich mit ja, sobald die Hütten stehen.

## Aus dem Playtest mit dem Nutzer (2026-10-04)

Gespielt wurden `feature/muelleimer` und danach `feature/sounds`. Kurze Runden, fünf Befunde.

- [x] **Mülleimer funktionieren.** „Das mit dem Mülleimer funktioniert schon sehr gut."
      Kaufen, Aufstellen mit `G`, Passanten, die hineinwerfen, und Leeren mit `F` sind
      damit im Spiel bestätigt. Steht inhaltlich unter *Mittelfristig* → *Welt und Karte*.
- [ ] **Das Modell ist ein Treteimer** — „die haben jetzt so einen Trittmechanismus, aber das
      ist erstmal okay." `trashcan.glb` aus dem Furniture Kit ist ein Badezimmer-/Küchen-
      Treteimer, kein Straßen-Mülleimer. Ausdrücklich **kein Handlungsbedarf jetzt**; ein
      passenderes Modell wäre eine neue Asset-Frage.
- [x] **Die Sounds passen — bis auf den Aufhebeton.** Gespielt auf `feature/sounds`: „Töne sind
      super. Nur der Aufsammelton gefällt mir nicht." Ersetzt am selben Tag: statt des
      Interface-„pluck" jetzt `impactSoft_medium_000..004` (weicher Aufprall). **Wieder ein
      Vorschlag**, noch nicht gehört.
- [x] **Beim Leeren des Eimers überlagerten sich zwei Töne.** „Der überschneidet sich auch, wenn
      ich den Mülleimer leere." **Ursache im Code:** `empty_bucket()` spielte den Aufhebeton und
      das Metallklappern gleichzeitig ab. Jetzt nur noch das Klappern.
- [x] **Der Level-up-Ton läuft abwärts.** „Die Tonabfolge ist abwärts, was ja eher schlechter
      ist. Also aufwärts wäre besser." **Nachgemessen, stimmt:** `jingles_STEEL07` fällt von
      etwa 355 auf 297 Hz. Ersetzt durch `jingles_STEEL02`, das von etwa 262 auf 459 Hz steigt.
      Noch nicht gehört.

## Aus dem Playtest mit dem Nutzer (2026-09-23)

Gespielt wurde `test/hindernisse` — der Spiel-Branch mit der Hindernis-Trennung und dem
Passanten-Movement zusammen. Sechs Befunde, alle gegen den Code geprüft.

- [x] **Passanten laufen nicht mehr durch das Fass.** „Die laufen jetzt drum rum, das sieht
      schon mal gut aus." Bestätigt die Reparatur vom selben Tag — der gemessene
      Hindernis-Radius von 1,07 m reicht aus, und der Abstand ist nicht so groß, dass der
      Umweg auffiele.
- [x] **Die Katze lief durch den Hügel.** „Anscheinend ist irgendeine Kollision mit dem Hügel
      nicht fähig. Vielleicht bin nur ich imstande, da drüberzugehen."
      **Genau so war es:** `add_capsule_collision()` hängt an jedes Tier einen
      **`StaticBody3D`**, und die Hügel bekommen über `create_trimesh_collision()` ebenfalls
      einen. Zwei statische Körper berühren sich in Godot nie — sie sind Hindernisse **für
      andere**, nicht füreinander. Die Kapsel am Tier existiert allein dafür, dass **der
      Spieler** gegen das Tier läuft. Nur der Spieler ist ein `CharacterBody3D` mit echter
      Physik. Nicht der Hügel war kaputt, die Bewegung war zweidimensional.
      **Behoben am 2026-09-23** (`feature/tiere-gelaendehoehe`): Tiere und Passanten fragen die
      Geländehöhe ab. Im Spiel bestätigt: „Ich habe es jetzt mit dem Hund geprüft, aber der
      läuft den Hügel hoch tatsächlich."
- [x] **Rehe schweben.** „Die Rehe sind zu hoch." **Gemessen und behoben**
      (`fix/reh-hoehe`): `PET_Y_OFFSETS` trug fürs Reh 0.30 mit der Begründung, nur dieses
      Modell beginne bei Y = −0.30. Nachgemessen stimmt das nicht — in der Ruhepose beginnt
      das Reh bei Y = 0,0000 wie alle anderen, und über die vollen `idle`- und `walk`-Zyklen
      in 21 Schritten abgetastet liegt sein tiefster Punkt bei −0,0365, **exakt derselbe Wert
      wie beim Hund**. Die 0.30 haben es um 0,30 × 0,71 = **0,213 m** angehoben, bei 1,415 m
      Gesamthöhe rund 15 % seiner selbst. Der Wert steht jetzt auf 0.0.
      Der Fallstrick in [CLAUDE.md](../CLAUDE.md) ist mitgezogen: Dort stand **zweimal** eine
      Zahl, die als „nachgemessen" bezeichnet war und es nicht war.
- [x] **Die beiden Pfeiftöne sitzen.** „Pfeifen ist super, passt." Damit sind die Zahlen
      dahinter **keine Vorschläge mehr**, sondern abgenommen: aufsteigend **500 → 1100 Hz**
      beim Rufen, exakt gespiegelt **1100 → 500 Hz** beim Wegschicken, **0,35 s** lang,
      Amplitude 0,3 wie beim Aufheb-Ton. Beide entstehen zur Laufzeit als `AudioStreamWAV`
      über den gemeinsamen Baustein `create_pet_sweep_sound()` — **ohne jede
      Asset-Beschaffung**, nach dem Vorbild von `create_pickup_sound()`.
      Eine Besonderheit darin ist bewusst so und darf nicht „aufgeräumt" werden: Die Phase
      wird Sample für Sample aufsummiert statt aus der Zeit neu gerechnet. Bei einer vollen
      Oktave Gleitweg über 0,35 s knackst die direkte Formel hörbar.
      **Noch offen am selben Umbau:** ob **„wegschicken"** das richtige Wort ist. Erwogen
      wurden „verabschieden" (klingt endgültig) und „entlassen" (klingt nach Kündigung).
- [x] **Die Rufweite war zu groß — und zwar andersherum, als ich gedacht hatte.** Ich hatte
      nach dem ersten Hinweis („die Range vielleicht ein bisschen erhöhen") angeboten, sie zu
      **verdoppeln**. Im Spiel wollte der Nutzer das Gegenteil: „Man muss wirklich zu den
      beiden hingehen und dann auf `B` drücken. Das ist vielleicht sogar jetzt noch ein
      bisschen zu weit — ich würde das so weit machen, ähnlich wie beim Shop." Dazu: „Ich
      würde sogar beim Loslassen sagen, dass man da auch drauf gucken muss."
      **Gebaut am 2026-09-23** (`feature/tier-rufen-naeher`): Rufweite 2,0 m in einer eigenen
      Konstante `PET_CALL_RANGE`, Blickkontakt beim Rufen **und** beim Wegschicken — Letzteres
      ohne Nähebedingung. Die nötige Trennung von Rufweite und Streifradius stand schon als
      eigene Aufgabe in der Liste und ist damit miterledigt.
      **Merkposten für mich:** Eine beiläufige Richtungsangabe („ein bisschen erhöhen") ist
      keine Zahl. Hätte ich sie ungefragt verdoppelt, wäre es doppelt falsch gewesen.
- [x] **Tiere rufen gehört auf eine eigene Taste, nicht auf `F`.** „Das ist sonst sehr
      verwirrend." **Gebaut am 2026-09-23** und im Spiel bestätigt: Rufen und Wegschicken
      liegen auf **`B`**, `F` behält Aufheben und Shop. Dazu das Wort „wegschicken" statt
      „loslassen" (eine Leine hat der Nutzer erwogen und selbst verworfen) und zwei Pfeiftöne,
      aufsteigend beim Rufen, gespiegelt beim Wegschicken — „Pfeifen ist super, passt."
      Ohne jede Asset-Beschaffung, zur Laufzeit erzeugt.
      Nachgezogen am selben Tag: Rufweite von 6,0 auf **2,0 m**, und Blickkontakt beim Rufen
      wie beim Wegschicken. Einzelheiten in [DECISIONS.md](DECISIONS.md).
- [x] **Die Aufgabenliste war zum Überfliegen zu lang.** „So finde ich es immer, ich muss sehr
      viel scrollen und habe nicht so einen guten Überblick."
      **Gebaut am 2026-09-23:** `bash tools/aufgaben-uebersicht.sh` erzeugt `docs/aufgaben.html`
      — die Ansicht, über die der Nutzer den Stand seither verfolgt. Zähler oben (anklickbar
      als Filter), Abschnitte zugeklappt, jede Aufgabe einzeln aufklappbar, dazu ein zweiter
      Reiter mit den Branches und dem Commit-Graphen als Liniennetz. Diese Datei hier bleibt
      die einzige Quelle; die Ansicht wird erzeugt und nie von Hand bearbeitet.
      Verankert als **Arbeitsregel 3** in [CLAUDE.md](../CLAUDE.md): nach jeder Änderung hier
      neu bauen.
## Aus dem Playtest mit dem Kumpel (2026-09-22)

Zweiter Mensch am Steuer, der Nutzer daneben. **Vier Befunde, alle gegen den Code geprüft**
— die Ursachen unten sind nachgesehen, nicht vermutet. Der Nutzer hat im Gespräch vier
nächste Schritte benannt, sie sind mit **→ benannt** markiert.

- [x] **→ benannt: Die Katze läuft außen um den Hügel herum statt darüber.** Für sie wirkt
      der Hügel wie eine Mauer. **Ursache gefunden, und sie war selbstgemacht:**
      `setup_hills()` trug jeden Hügel mit `mark_occupied(hill_pos, spec.radius + 2.0)` in
      `occupied_positions` ein — derselben Liste, aus der `get_building_avoidance_push()`
      ihre Hindernisse liest. Die Kraft, die seit dem Begleittier-Umbau verhindert, dass Tiere
      durch Häuser laufen, schob sie damit auch von jedem Hügel weg. Der `reviewer` hatte
      genau das als Nebenwirkung vorhergesagt; der Playtest bestätigte es.
      **Behoben am 2026-09-23** auf `fix/laufhindernisse-trennen`: Hügel stehen jetzt mit
      einem Laufhindernis-Radius von 0,0 in der Liste — begehbar, mit eigener Kollision, nur
      noch Platzierungssperre. Zur Laufzeit nachgeprüft, alle drei Hügel auf 0,0.
      Die andere Hälfte — Tiere passten ihre Höhe nie an und liefen deshalb **durch** den
      Hügel — ist am selben Tag mit der Geländehöhe behoben und im Spiel bestätigt, siehe
      *Welt und Karte*.
- [x] **→ benannt: Ein Passant läuft durch ein Fass.** Dort fehlte die Kollision. Deko wird
      über `spawn_model()`/`place_food_prop()` gesetzt und tauchte in keiner Hindernisliste
      auf, die Ausweichkraft kannte das Fass also nicht.
      **Behoben am 2026-09-23:** Die beiden Fässer am Shop stehen jetzt als Laufhindernis in
      `occupied_positions`, mit Radius **1,07** — aus den GLB-Vertexdaten vermessen (halbe
      Breite 0,38 Modell-Einheiten × Platzierungsskalierung 1,9 = 0,722 m, plus 0,35 m für die
      halbe Breite dessen, der da herumläuft; Anhalt ist die Spielerkapsel mit 0,32).
      Wirkt für Begleittiere und — seit dem Merge vom 2026-09-23 — auch für Passanten; beide
      nutzen dieselbe Funktion.
- [x] **→ benannt: Die Wurfhäufigkeit der Passanten soll hoch**, damit dem Spieler der Müll
      nicht ausgeht. **Erhöht am 2026-09-23**, nachdem der Nutzer bei der Durchsicht bemerkte,
      dass es nie passiert war: „Ich sage so, einmal in 30 Sekunden gefühlt so ein bisschen."
      `NPC_DROP_INTERVAL_MIN/MAX` von 60–120 s auf **30–60 s** — der schnellste Fall ist damit
      genau die genannte halbe Minute, und die Spanne behält ihr 1:2-Verhältnis. Bei 17
      Passanten macht das rund **23 Stück pro Minute** statt 11.
      **Die Obergrenze musste mit:** Ist `MAX_CIGARETTES` erreicht, wirft **niemand** mehr —
      dann wäre die ganze Wegwerf-Inszenierung unsichtbar. Vom Grundbestand 50 aus wären 110
      bei der neuen Rate schon nach 2,6 Minuten erreicht statt nach 5,3. Deshalb **140**, was
      die alte Luft von rund vier Minuten wiederherstellt.
      **Im Spiel zu beurteilen:** ob 23 pro Minute sich richtig anfühlen — und ob die Grenze
      trotzdem erreicht wird. Der saubere Weg wäre, am Limit das **älteste Stück weit weg vom
      Spieler** zu ersetzen statt das Werfen einzustellen; dann bliebe die Inszenierung
      sichtbar und die Zahl trotzdem gedeckelt. Das wäre eine Entscheidung, keine Reparatur.
- [x] **→ benannt: Mülleimer-Mechanik einbauen und mit dem Fortschrittssystem verheiraten.**
      Der Punkt steht schon unter *Mittelfristig* („Mülleimer als Ort, nicht als Automat") —
      neu ist die Verknüpfung mit dem Fortschritt und die Idee, dass **NPCs den Eimer selbst
      benutzen**, also weniger wegwerfen, wo einer steht. Braucht ein Mülleimer-Modell,
      hängt also an der Asset-Freigabe (*Jetzt* Punkt 4, Kenney Furniture Kit, „Trashcan").
      **In Arbeit seit 2026-10-04** auf `feature/muelleimer` — Auftrag unter *Mittelfristig*.
- [x] **`F` zum Aufheben reagiert nicht aufs Gedrückthalten** — jedes Stück braucht einen
      neuen Tastendruck, weil `handle_interaction()` am Flankenwert `f_just_pressed` hängt.
      **Entschieden am 2026-09-23: bleibt so.** Der Nutzer: „Finde ich in Ordnung, kannst du
      löschen. Will ich so eigentlich haben — dass man halt öfter F drücken muss."
      Passt zur Entscheidung vom 2026-09-20, das Sammeln überhaupt manuell zu machen: Ein
      gehaltener Knopf wäre wieder eine Automatik, nur mit einem Finger darauf.
- [x] **Die Shop-Hitbox ist zu groß.** Dass Objekte davor liegen, ist dagegen **Absicht**
      und ausdrücklich kein Fehler — das hat der Nutzer im Gespräch klargestellt.
      **Ursache gemessen, behoben am 2026-09-23:** `SHOP_INTERACT_RANGE` stand auf **7,0**,
      gerechnet ab der Mitte des Marktstands. Der Stand selbst ist aber nur **2,6 m** breit
      (`building-structure.glb` misst 1,0 Einheiten, mal `SHOP_SCALE` 2,6), seine halbe Breite
      also 1,3 m — die Reichweite war mehr als das Fünffache davon. Praktische Folge: Der
      Rondell-Ring hat Radius 4,5 und lag damit **komplett** im Einkaufsbereich; wer außen am
      Shop vorbeilief, bekam durchgehend „F drücken zum Einkaufen" zu sehen.
      Jetzt **3,0** = 1,3 m halbe Standbreite + 1,7 m davorstehen. Die Kollision des Stands
      hält den Spieler ohnehin bei rund 1,6 m ab, es bleibt also gut ein Meter Spielraum.
      **Nicht mitgeändert, weil nicht gemeldet:** Der Bereich ist ein **Kreis** — man kann
      weiterhin von hinten durch die Rückwand einkaufen.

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
- [x] **Man rutscht durch Bäume und Häuser** → **vom Nutzer geschlossen** (2026-09-23): „Ich
      glaube, das ist nicht mehr so, das kann man auch löschen." **Wichtig für später: am
      Code hat sich dafür nichts geändert** — die Kollision ist weiterhin ein konkaves
      Dreiecksnetz, bei Bäumen inklusive Blätterkrone. Wenn es wiederkommt, ist die Ursache
      also unverändert die alte; Einzelheiten standen unter *Mittelfristig* und stehen jetzt
      hier.
- [ ] **Pickup- und Levelup-Sound sind synthetisierte Töne** → **offen**, steht als *Jetzt*
      Punkt 5, zusammengelegt mit Hintergrundmusik und Ambiente. Hängt an der
      Asset-Beschaffung.
- [x] **Hügel-Geometrie wirkt „weird"** → **mit *Jetzt* Punkt 6 zusammengelegt** (2026-09-23,
      auf Wunsch des Nutzers: „Das ist ja das Gleiche wie Punkt 6, Gelände grundsätzlich
      verbessern — kann man zusammenlegen"). Dort steht es als eine Aufgabe mit inzwischen
      **vier** unabhängigen Meldungen zum selben Ding.
---

## Passanten-Movement — im Spiel abgenommen und gemergt (2026-09-23)

Branch `test/passanten`, **Pull Request #1**. Der Nutzer hat es am 2026-09-23 auf
`test/hindernisse` gespielt und abgenommen: **„Passanten laufen nun auch gut, ist auch
gelöst."** Damit ist *Jetzt* Punkt 3 erledigt und die drei Befunde aus dem Playtest mit dem
Bruder, die daran hingen, ebenfalls. **Am selben Tag in `main` gemergt**, zusammen mit den
übrigen fünf Branches über den Spielbranch (Begründung im Merge-Commit `b870681`).

**Ohne `reviewer`, bewusst:** Der Nutzer: „den brauchst du ja nicht, wenn ich sage, dass es
passt, oder?" — eine Auslassung mit Ansage, kein Versehen.

- [x] **Was drin ist:** Passanten weichen Gebäuden aus (`get_building_avoidance_push()`) und
      einander; am Streckenende wechseln sie auf eine dort anschließende Route statt
      umzudrehen; die Ankunftstoleranz ist von 0,6 auf 1,2 m hoch und jeder hat einen eigenen
      seitlichen Spurversatz (0,15–0,6 m), damit sie nicht wie auf Gleisen laufen. Bei
      frontaler Begegnung wird **seitlich** ausgewichen statt radial zurückgedrückt (±72°-Kegel
      per Skalarprodukt, immer dieselbe Seite) — die erste Fassung erzeugte sonst einen
      Kopf-an-Kopf-Deadlock. Auch im Stehen wird beiseitegetreten. Pausen sind seltener
      (55 %) und unterschiedlich lang (meist 1–4 s, selten 6–14 s).
      **Im Spiel bestätigt am 2026-09-23.** Alle acht Zahlen bleiben damit so stehen — sie
      waren als Vorschläge eingetragen und sind jetzt abgenommen.
- [x] **Fässer** — am 2026-09-23 ebenfalls im Spiel bestätigt: „Die laufen jetzt drum rum, das
      sieht schon mal gut aus." Gebaut auf `fix/laufhindernisse-trennen`, siehe das Protokoll
      oben.
- [ ] **Noch offen aus dieser Arbeit:** Am **Rondell** wird weiter umgedreht, weil der Ring
      selbst keine `walking_route` ist. Vom Nutzer bisher nicht bemängelt — es fällt
      offenbar nicht auf. Andere Deko als die Fässer (Bäume, Büsche) ist für Passanten
      weiterhin kein Hindernis; für Bäume gibt es `get_tree_avoidance_push()`, die Passanten
      aber nicht nutzen.
- [x] **Aufräumen vor dem Merge — hat sich erledigt.** Geplant war, die aufgeräumte Fassung
      `fix/passanten-movement` zu mergen statt des Spielbranches. Gemergt wurde am 2026-09-23
      stattdessen alles zusammen über `test/hindernisse`, wo die Konflikte schon aufgelöst
      waren. Beide Branches sind gelöscht, ihr Inhalt steckt in `main`.

---

## Jetzt

Vom Nutzer am 2026-09-20 als das Nächste benannt. Von oben nach unten.
**Punkt 1 und 2 sind am 2026-09-22 erledigt und gemergt** — Einzelheiten oben unter
*Gemergt am 2026-09-22*. **Punkt 3 ist am 2026-09-23 erledigt und gemergt**, siehe
*Passanten-Movement* oben. **Punkt 5 ist am 2026-10-04 erledigt.** Punkt 6 bleibt der
nächste große Brocken; am 2026-10-04 hat der Nutzer aber die **Hütten mit Wänden**
vorgezogen („erstmal kurz wichtiger"), siehe *Welt und Karte*.

### 3. Passanten haben kein brauchbares Movement — erledigt am 2026-09-23

- [x] **Erledigt und gemergt am 2026-09-23**, im Spiel abgenommen — Einzelheiten oben unter
      *Passanten-Movement*. Nicht abgedeckt ist nur der dritte Befund in seinem zweiten Teil
      („kein Grund, irgendwohin zu gehen"): Die Passanten wechseln jetzt Routen, haben aber
      weiter kein Ziel. Das gehört zu „NPCs gehören zu einem Ort" unter *Mittelfristig*.
      Der ursprüngliche Befund zum Nachlesen:
      Drei Befunde, die der Nutzer ausdrücklich zusammengezogen hat: „Die Passanten laufen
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
- [x] **Jetzt zu entscheiden: was wird beschafft? Weitgehend entschieden am 2026-10-04** —
      Stand je Punkt unter *Wartet auf Entscheidung*. Arbeitsregel 7 — nichts wird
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

### 5. Sounds — Platzhalter ersetzen und Ambiente dazu — erledigt am 2026-10-04

- [x] **Erledigt und gemergt am 2026-10-04, im Spiel abgenommen:** „Die Töne passen für mich jetzt erstmal so. Das kann man so lassen." Aufheben (weicher Aufprall, nach dem ersten Hören getauscht),
      Level-up (aufsteigender Steel-Jingle, ebenfalls getauscht), Kauf (Münzen), echte Pfiffe, Eimer (3D), Schritte, Welt-/Shop-Musik mit
      Überblendung, Ambiente, Regler im Reiter „Ton". Einzelheiten, die niemand gezielt geprüft hat, unter *Ungeprüft*.
      **Zusammengelegt am 2026-09-20** auf Wunsch des Nutzers: „Wir müssen auf jeden Fall
      den Sound angehen — dass die Hintergrundmusik in dem Punkt mit aufgegriffen ist, den
      [separaten Eintrag] kannst du erstmal rauslöschen."
      `create_pickup_sound()` und `create_levelup_sound()` (≈ `main.gd:505`) erzeugen ihre
      Töne zur Laufzeit als `AudioStreamWAV` — der „8-Bit-Platzhalter" aus dem Playtest,
      wörtlich. Es gibt nichts zu ersetzen, es muss beschafft werden. Dazu gehört
      Hintergrundmusik und Ambiente (Wind, Atmosphäre). **Hängt an Punkt 4.**
      **Dazu am 2026-10-04:** „Generell Background Music wäre toll, vielleicht beim Shop etwas
      anders als in der normalen Welt.“ Und die Pfeiftöne fürs Tierrufen „könnten gerne
      richtige Pfeiftöne sein, die sind ja jetzt noch nicht so super“ — die synthetischen
      sind damit nicht mehr abgenommen, sondern Platzhalter wie die anderen. Kandidaten hat
      der `asset`-Agent recherchiert (Kenney Interface/Impact Sounds, Music Jingles,
      OpenGameArt-Ambiente), heruntergeladen wird nach Auswahl durch den Nutzer.

### 6. Gelände grundsätzlich verbessern

- [ ] Der Nutzer: „Das sieht bis jetzt nur aus wie eine Art halbe Kugel, so Kuppeln halt.
      Die müssen wir verbessern, also Gelände quasi grundsätzlich."
      Deckt sich mit drei früheren Rückmeldungen („Hügel wirken weird" aus dem Playtest mit
      dem Bruder, „muss viel dynamischer sein", und der Befund des Nutzers selbst) — **vier
      unabhängige Meldungen zum selben Ding**, am 2026-09-23 auf seinen Wunsch hier
      zusammengelegt: „Das ist ja das Gleiche wie Punkt 6." Inzwischen sind es mehrere
      kleinere Hügel mit geglätteten Normalen, es reicht erkennbar nicht.
      **Neu dazugekommen (2026-09-23):** Der Nutzer will „schon irgendwann Berge reinbringen",
      und die Reihenfolge dahin ist entschieden — erst die Bewegung in 3D (steht, Tiere und
      Passanten folgen der Geländehöhe), dann **dieser Punkt**, danach erst ein zweites
      Gebiet. Er ist damit der nächste große Brocken. Über seine eigenen Worte zum jetzigen
      Stand: „Die Berge, die wir jetzt hier haben, die sind Quatsch."
      **Vorsicht, zwei Dinge hängen jetzt daran:** Die Hügel haben eigene Kollision über
      `create_trimesh_collision()`, und der Fallstrick „Meshes zeigen ein Karo-Muster"
      (`st.index()` + `generate_normals()`) hängt direkt daran. **Dazu neu:**
      `get_hill_height_at()` rechnet die Kuppelformel aus `build_hill_mesh()` zurück, damit
      Tiere und Passanten der Höhe folgen. Wer die Geländeerzeugung ersetzt, muss diese
      Umkehrung mit ersetzen — sonst laufen alle wieder durch den Berg.

---

- [x] **Spiel öffentlich auf GitHub stellen** (Nutzer, 2026-12-27, für Bewerbungen).
      Freigegeben vom Nutzer nach dem Probespiel mit dem Windows-Build
      `2026-12-27_Version_03` („Es lief gut"). Öffentliches Repo: `that.sucks`, bereinigt über
      `tools/oeffentlicher-stand.sh`, Build als Release, vorerst ohne Lizenz.
      Siehe [DECISIONS.md](DECISIONS.md), 2026-12-27.
- [ ] **Cloud-Routine auf `that.sucks_dev` umstellen**, bevor sie wieder eingeschaltet wird.
      In ihrem Auftrag stand zuletzt noch der alte Repo-Name, und der zeigt jetzt auf das
      öffentliche Repo.

## Mittelfristig

Größere, aber klar umrissene Bausteine. Nichts davon ist dringend, alles ist entschieden.

### Welt und Karte

- [ ] [auto] **Schild „Automatik läuft" auf einem Hügel.** Auf einem zufällig gewählten
      der Hügel steht ein Pfosten mit einem Schild, auf dem „Automatik läuft" steht. Erste
      Probeaufgabe für die autonomen Läufe ([AUTONOM.md](AUTONOM.md)) — absichtlich klein,
      es geht darum, ob die Kette (Routine → `umsetzer` → Entwurfs-PR → Testsammlung) steht,
      nicht um das Schild.
      Vorgaben des Nutzers: ein Pfosten (oder Stock) mit Schild, Text „Automatik läuft",
      Hügel zufällig. Mehr nicht.
      Hinweise fürs Umsetzen, damit nichts davon geraten werden muss: Alles entsteht
      prozedural in `main.gd` (Konvention), ohne neue Assets und ohne Szene (Arbeitsregel 7) —
      Pfosten und Schild aus `BoxMesh`/`CylinderMesh`, der Text als `Label3D`. Hügel kommen
      aus `hill_terrain_data` (gefüllt in `setup_hill()`), die Höhe am Standort aus
      `get_hill_height_at()` — der Fuß des Pfostens muss auf dem Gelände stehen, nicht auf
      y = 0. Aufruf **nach** `setup_hill()`. Fällt kein Hügel an (Liste leer): einfach kein
      Schild, kein Fehler — so verhält sich `setup_hill()` selbst. Das Schild soll lesbar
      sein, auch von der Rückseite (zweiseitig oder `Label3D` doppelseitig).
      Erledigt, wenn: Spiel startet headless, das Schild steht bei jedem Start auf einem
      Hügel, und die Hügel-Kollision bleibt unangetastet.

- [x] **`occupied_positions` trug zwei Bedeutungen in einem Wert — am 2026-09-23 ganz
      aufgelöst.** `mark_occupied(pos, radius)` hieß ursprünglich „hier darf keine Deko
      stehen": ein **Platzierungs**-Abstand, pauschal vergeben, jedes Haus bekam 6,0
      unabhängig von seiner Größe. Seit dem Begleittier-Umbau las
      `get_building_avoidance_push()` dieselbe Liste als „hier darf **niemand hinlaufen**".
      Zwei belegte Folgen: die Katze außen um den Hügel, und ein Passant, der vor dem Shop
      stehenblieb, weil sein Wegziel 1,5 m innerhalb des Sperrkreises lag.
      **Erster Teil** (`fix/laufhindernisse-trennen`): `mark_occupied()` bekam einen dritten
      Parameter `block_radius`. Hügel stehen seither mit 0,0 drin (begehbar), die Fässer am
      Shop mit 1,07 (gemessen).
      **Zweiter Teil** (`fix/gemessene-laufradien`): Jetzt ist auch für Häuser, Shop,
      Einsiedlerhütte, Teich und Gehege **gemessen** statt pauschal. Die Bauwerksmodelle sind
      quadratisch — `building-structure.glb` misst 1,0 × 1,0 (halbe Diagonale 0,7071),
      `building-platform.glb` 1,3 × 1,3 (0,9192). Beide haben Kollision, das Dach nicht.
      `building_block_radius()` rechnet daraus `Skalierung × halbe Diagonale + 0,35` (halbe
      Breite dessen, der herumläuft — derselbe Zuschlag wie beim Fass).
      Gerechnet wird mit der **Diagonale**, nicht der Breite: Ein Kreis mit der halben Breite
      schnitte die vier Ecken ab und ließe jemanden durch die Hausecke laufen.
      **Ergebnis zur Laufzeit nachgeprüft:** Shop 2,19 · Häuser 2,05 bis 3,11 je nach eigener
      Größe · Einsiedlerhütte 2,05 · Teich 9,0 (der Sandstrand bleibt begehbar, das Wasser
      nicht) · Gehege 5,5 (der Zaun) · Hügel 0,0 · Fässer 1,07. Vorher stand überall 6,0 —
      die Bögen um Gebäude sind jetzt also grob halb so weit und passen zum Bauwerk.
      **Was bewusst geblieben ist:** die `allowed_pos`-Klemmung. Sie wurde als Flicken für die
      zu großen Radien gebaut und wäre jetzt größtenteils entbehrlich — sie kann aber nur
      **verkleinern**, nie vergrößern, und schadet damit nicht. Sie herauszunehmen wäre eine
      eigene Entscheidung, keine Aufräumarbeit.
- [x] **Tiere und Passanten passen ihre Höhe nie an — seit die Hügel begehbar sind, fällt das
      auf.** Beide bewegen sich per `position +=` und behielten ihre Spawn-Höhe für immer. Bis
      zum 2026-09-23 fiel das kaum auf, weil die Ausweichkraft sie von jedem Hügel wegschob;
      seit Hügel keine Laufhindernisse mehr sind, liefen sie **durch** den Hügel statt außen
      herum. Bei einem 7-m-Hügel mit 2,6 m Höhe heißt das: mehrere Sekunden lang war das Tier
      komplett im Berg verschwunden.
      **Behoben am 2026-09-23** auf `feature/tiere-gelaendehoehe` (gebaut auf
      `fix/laufhindernisse-trennen`), **rückgerechnet statt geraten:** `build_hill_mesh()`
      legt die Kuppel als `höhe = peak * cos(t * PI/2)` an, mit `t` = Abstand geteilt durch
      Radius, moduliert den Radius je Winkel um `1.0 + 0.08 * sin(winkel * 4.0 + seed_offset)`.
      `seed_offset` wurde bisher **innerhalb** von `build_hill_mesh()` gewürfelt und danach
      weggeworfen — jetzt würfelt `setup_hill()` ihn vorher, reicht ihn als dritten Parameter
      hinein und merkt sich `pos`, `radius`, `peak` **und** `seed_offset` je Hügel in der neuen
      Liste `hill_terrain_data`. Die neue Funktion `get_hill_height_at(position)` rechnet daraus
      pro Weltpunkt `t = abstand / (radius * wobble(winkel))` und dann die Kosinus-Formel zurück;
      überlappen sich zwei Hügel, zählt die größere Höhe, außerhalb ist es 0,0.
      Angesetzt an den vorgesehenen zwei Stellen — am Ende der Schleife in `update_pets()`
      (`pet_data.node.position.y = get_hill_height_at(...) + pet_data.height_offset`) und am
      Ende von `update_walking_npcs()` (ohne Zusatzterm, Passanten-Ursprung liegt an den Füßen).
      Kein Raycast, wie vorgesehen **schlechter** gewesen wäre: Bäume haben Trimesh-Kollision
      auf der ganzen Blätterkrone, ein Tier darunter würde in den Wipfel gehoben.
      **`PET_Y_OFFSETS` blieb unangetastet** — der neue Wert `height_offset` je Tier
      (`PET_Y_OFFSETS[model_index] * pet_scale`) wird beim Spawnen einmal berechnet und in
      `update_pets()` auf die Geländehöhe **addiert**, nicht ersetzt (Fallstrick „Tiere
      schweben über dem Boden" bleibt also gewahrt).
      Der gefangene Hase (`state == "caught"`) wird weiterhin per `continue` übersprungen und
      korrigiert seine Höhe nicht selbst — geprüft: `update_hunting_fox()` setzt
      `prey.node.position = node.position + Vector3(-0.4, 0, -0.4)`, übernimmt also die
      Fuchsposition komplett inklusive Y, kein Sonderfall nötig.
      **Im Spiel bestätigt am 2026-09-23:** „Ich habe es jetzt mit dem Hund geprüft, aber der
      läuft den Hügel hoch tatsächlich." Ob es an den wabbelnden Hügelrändern ruckelt, hat
      niemand gezielt angesehen — gemeldet wurde es auch nicht.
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
- [x] **Mülleimer als Ort, nicht als Automat** — ursprünglich als Idle-Sammler gedacht
      (stationärer Magnet mit eigenem Zwischenzähler). **Entschieden am 2026-09-19:** Die
      Entscheidung „kein Idle-Game" bleibt, der Mülleimer wird umgeformt — er sammelt
      nichts von allein. Er ist ein **Grund, an einen Ort zurückzukehren**, und ein
      sichtbares Zeichen, dass eine Zone gekippt ist: wo ein Eimer steht, liegt weniger
      herum, weil die Passanten ihn benutzen. Das zahlt auf „Sauberkeit verändert die Welt"
      ein statt auf eine Einkommensrate.
      Der Nutzer am 2026-09-20: „Mülleimer als Ort, ja, stimmt — das würde ich gerne
      angehen." Braucht ein Mülleimer-Modell, hängt also an *Jetzt* Punkt 4.
      **In Arbeit seit 2026-10-04 auf `feature/muelleimer`.** Der Nutzer hat die Mechanik
      festgelegt, Begründung in [DECISIONS.md](DECISIONS.md) (2026-10-04). Der Auftrag:
      1. **Shop zweiteilig:** Reiter „Fähigkeiten" (die bisherigen `shop_items`) und
         „Gegenstände" (neu). Gegenstände bekommen eine **eigene Liste und einen eigenen
         Schlüssel im Spielstand** — nicht an `shop_items` anhängen (Fallstrick „Gekaufte
         Upgrades landen im falschen Item": Upgrades kauft man einmal, Eimer mehrfach).
      2. **Mülleimer kaufen:** 40 Kippen, jeder gleich teuer, keine Level-Sperre, beliebig
         oft. Gekaufte Eimer kommen in einen Vorrat, das HUD zeigt ihn an.
      3. **Aufstellen** mit `G` vor dem Spieler, nicht auf Gebäuden, Teich, Gehege, Shop
         (kurzer Hinweis, warum nicht). Aufgestellte Eimer sind Laufhindernis für Tiere und
         Passanten (`mark_occupied()` mit gemessenem Radius) und werden mit Position und
         Füllstand gespeichert. Modell `assets/kenney_furniture_kit/.../trashcan.glb` —
         Ursprung und Größe **messen**, Größe passend zu den Mini-Figuren wählen.
      4. **Passanten benutzen Eimer:** Fällt ihr Wurf fällig und steht ein nicht voller Eimer
         in 10 m Umkreis, gehen sie mit Wahrscheinlichkeit `1 − 0,6^n` (n = Eimer im Umkreis)
         **sichtbar hin**, machen die Wurfgeste und kehren auf ihre Route zurück; sonst wird
         wie bisher auf den Boden geworfen.
      5. **Leeren:** Mit `F` am Eimer (Blickkontakt wie beim Aufheben) bekommt der Spieler
         den Inhalt gutgeschrieben, so als hätte er ihn aufgehoben (Greifzange zählt mit).
         Fassungsvermögen 15; ein voller Eimer wird nicht mehr benutzt.
      Alle Zahlen außer dem Preis sind **Vorschläge**, im Spiel zu beurteilen.
      **Stand 2026-10-04: umgesetzt auf `feature/muelleimer`, noch nicht gespielt** (daher
      weiter `[~]`). Alle fünf Punkte sind gebaut; Beobachtungen unter *Ungeprüft*. Gemessen
      aus `trashcan.glb`: 0,2077 x 0,4279 x 0,2341, Ursprung an der Unterkante; Skalierung 1,7
      (0,73 m hoch), Laufradius 0,62. Ausgelegt wurden zwei Dinge, die der Auftrag offen ließ:
      n zählt nur **nicht volle** Eimer im Umkreis, und gespeicherte Eimer werden ungeprüft
      zurückgestellt (Bäume und Hügel sind pro Start neu gewürfelt) — siehe DECISIONS.md.
- [~] **Hütten mit echten Wänden statt offener „Outposts"** — umgesetzt auf
      `feature/dorf-fantasy-town` (2026-10-04, ungespielt): alle Hütten **und** die
      Einsiedlerhütte sind jetzt Häuser aus dem **Fantasy Town Kit** (Stein und Holz gemischt,
      echte Tür mit aufgeschwenktem Blatt, Fenster mit Glas, ein Stockwerk, Giebeldach), das
      Dorf ist enger und hat Stichwege bis zur Tür. Der Shop bleibt vorerst das Gerüstmodell —
      eigene Aufgabe. **`feature/huetten-waende` (Mini-Market-Box-Wände) ist verworfen** und
      nicht Grundlage. Auslegungen und Maße: DECISIONS.md, „Dorf aus dem Fantasy Town Kit".
      Die vier Befunde aus dem Playtest (Wände, Tür/Fenster, Stockwerke, Abstand/Weg) oben
      stehen hier im Spiel zur Abnahme; wenn bestätigt, dort auf `[x]`.
      Stand 2026-10-06: Häuser „viel besser" (Playtest), Grundstruktur nachgebessert, siehe den
      Abschnitt vom 2026-10-06.
- [ ] **Shop im Stil der Dorfhäuser** — der Shop ist noch das Gerüstmodell
      (`BUILDING_STRUCTURE_MODEL`, `BUILDING_ROOF_MODEL`) und fällt neben den Kit-Häusern auf.
      Vom Nutzer als eigene spätere Aufgabe benannt (2026-10-04). Wartet auf die Abnahme der
      Dorfhäuser; `building_block_radius()` und `STRUCTURE_HALF_DIAGONAL` hängen nur noch am
      Shop und fallen mit ihm weg.
- [ ] **Organischere, verschlungenere Wege** — Wege bestehen aktuell aus quadratischen
      Einzelkacheln (`PATCH_DIRT_MODEL`) und wirken dadurch wie ein Blocksystem. Für
      wirklich fließende Kurven braucht es vermutlich eine andere Technik: ein
      zusammenhängendes Straßen-Mesh entlang einer Kurve (`Path3D`/`Curve3D` +
      prozedurale Extrusion) statt Einzelkacheln. **Braucht einen technischen Anlauf** —
      mit den bisherigen Bausteinen nicht nachrüstbar.
- [x] **Man rutscht durch Bäume und Häuser — vom Nutzer geschlossen am 2026-09-23**, ohne dass
      etwas geändert wurde: „Ich glaube, das ist nicht mehr so." Die Ursache steht hier, falls
      es zurückkommt: `spawn_model()` gibt jedem Modell Kollision per
      `create_trimesh_collision()`, also **konkave Dreiecksnetze**. Beim Baum ist die ganze
      Blätterkrone Kollision, und zwar als dünne Haut — für einen `CharacterBody3D` bei
      8–11 m/s der schlechteste Fall: man schiebt sich durch Lücken und wird wieder
      herausgedrückt. Einfache Formen wären robuster (Zylinder für den Stamm, Box fürs Haus).
      **Vorsicht dann:** Tiere weichen Bäumen über eine eigene Kraft aus, nicht über Kollision.
- [ ] Kollisionsprüfung für Bäume/Hütten/Shop-Deko **gegeneinander** — aktuell wird nur
      der Abstand zu Wegen und zu `occupied_positions` geprüft, Deko kann sich
      untereinander noch leicht überlappen.

### Tiere und NPCs

- [x] **Tiere rufen bekommt eine eigene Taste, einen eigenen Namen und zwei Pfeiftöne.**
      Aus dem Playtest mit dem Nutzer (2026-09-23): „Ich würde das tatsächlich auf eine andere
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
         `create_pickup_sound()`. Die Zahlen (Frequenzen, 0,35 s Dauer) waren Vorschläge und
         sind seit dem 2026-09-23 abgenommen: „Pfeifen ist super, passt."
      **Nicht angefasst wie angewiesen:** `PET_FOLLOW_DISTANCE` (eigene Aufgabe direkt
      darunter).
      **Im Spiel bestätigt am 2026-09-23**, alles gemergt. Offen ist nur noch, ob
      „wegschicken" das richtige Wort ist — siehe das Protokoll oben.
- [x] **Rufweite und Streifradius waren derselbe Wert — getrennt am 2026-09-23.**
      `PET_FOLLOW_DISTANCE = 6.0` wurde an zwei Stellen gelesen: `find_nearby_pet()` als
      **Rufweite**, `update_pet_follow()` als **Streifradius** eines folgenden Tiers. Ein Wert,
      zwei Bedeutungen — dasselbe Muster wie bei `occupied_positions`, diesmal vorher bemerkt.
      Es gibt jetzt `PET_CALL_RANGE`; `PET_FOLLOW_DISTANCE` bedeutet nur noch das Streifen.
      **Und die Richtung war eine andere als gedacht:** Mein Vorschlag war, die Rufweite zu
      verdoppeln. Der Nutzer wollte im Spiel das Gegenteil — „man muss wirklich zu den beiden
      hingehen … das ist vielleicht sogar jetzt noch ein bisschen zu weit, ähnlich wie beim
      Shop". Jetzt **2,0 m** statt 6,0, dazu **Blickkontakt** wie beim Aufheben. Das
      Wegschicken verlangt ebenfalls Blickkontakt, aber ausdrücklich **keine** Nähe — ein
      folgendes Tier streift bis zu 6 m weit, man müsste sonst warten, bis es herankommt.
      Herleitung der 2,0 (und warum nicht die 3,0 des Shops) in [DECISIONS.md](DECISIONS.md).
      **Im Spiel zu beurteilen:** ob 2,0 m und 40° sich richtig anfühlen, und ob das
      Wegschicken ohne Nähebedingung nicht doch zu leicht aus Versehen passiert.
- [ ] **Upgrade-Idee: „Tier immer herbeirufen".** Der Nutzer am 2026-09-23, ausdrücklich als
      Notiz und nicht als Auftrag: „Was ich ganz cool fände, wäre, dass man zum Beispiel
      freischalten kann: Tier immer herbeirufen. Dass man, wenn man einmal mit einem Tier
      verbunden ist sozusagen, und das loslässt, dass man dann aber auch wieder `B` drücken
      kann und dann kommt das halt über die ganze Map quasi daher gelaufen zu dir. Oder spawnt
      vielleicht auch einfach direkt neben dir. Dass es dann immer so an dich gebunden ist.
      Das finde ich ganz süß."
      **Passt zum Konzept**, im Gegensatz zu den meisten Shop-Ideen: Das Upgrade zahlt auf
      **Zugang und Reichweite** ein (du erreichst dein Tier überall), nicht auf
      Sammelgeschwindigkeit — genau das, was das GDD von Upgrades verlangt.
      **Was vorher zu klären wäre:** herlaufen oder danebenspawnen? Herlaufen ist das
      schönere Bild und zugleich das teurere — quer über die Karte laufen heißt Wegfindung,
      und die haben Tiere nicht (`position +=` plus Ausweichkräfte, siehe *Rehe staggern*).
      Danebenspawnen ist ein Einzeiler, kostet aber genau das Süße daran.
      **Achtung Fallstrick:** Ein neues Shop-Item darf nur **hinten angehängt** werden — der
      Spielstand speichert gekaufte Upgrades als Bool-Array nach Index, siehe „Gekaufte
      Upgrades landen im falschen Item" in [CLAUDE.md](../CLAUDE.md).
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
      Spruch und fallender Müll stehen.
      **Was fehlt, hat der Nutzer am 2026-10-04 benannt:** „Mir fehlt natürlich noch das
      Rauchen, dass die Charaktere rauchen und dann ihre Zigarette wegschmeißen." Und beim
      übrigen Müll: „Momentan liegen ja einfach nur Bananen, also ganze Bananen und Burger
      rum, das wäre geil, wenn es Bananenschalen wären oder halt angefressene Burger …
      oder angebissene Äpfel. Und wenn die halt zuerst was mit dem Objekt machen, du siehst
      halt, dass sie es verwenden, und dann den Rest davon wegwerfen." Es soll erzählt
      werden, **wie es überhaupt dazu kommt**. Drei Teile:
      1. **Passanten rauchen sichtbar** und werfen danach den Stummel weg. Braucht eine
         Zigarette in der Hand (Bone-Anbindung, derselbe Mechanismus wie *Werkzeug in der
         Hand*) und eine Rauch-Geste.
      2. **Essensreste statt ganzer Lebensmittel**: Bananenschale, angebissener Burger,
         Apfelgriebs.
      3. **Erst benutzen, dann wegwerfen**: essen/rauchen als kurze Phase vor dem Wurf.
      **Stummel-Modelle** in verschiedenen Längen mit abgebranntem Ende sollen gesucht werden
      — die heutigen findet der Nutzer „eigentlich ganz okay", Abwechslung wäre aber gut.
      **Recherche des `asset`-Agenten (2026-10-04), nichts beschafft:**
      - *Stummel/Zigarette extern:* weiterhin nichts ohne Auflage — nur CC-BY 3.0 (Poly
        Pizza „Cigarette" von Zgeal, „Cigarette Butts" von Jarlan Perez), Stil unsicher.
        Empfehlung: das prozedurale Mesh (`build_cigarette_visual`) um Längenvarianten,
        Asche-Spitze und geknicktes Ende erweitern; die ganze Zigarette für die Hand ist
        derselbe Bau in voller Länge. **Freigabe offen.**
      - *Essensreste:* liegen **schon im Projekt** — das Kenney Food Kit hat 200 Modelle,
        genutzt werden sechs. Brauchbar: `apple-half`, `pear-half`, `soda-can-crushed`,
        `can-open`, `candy-bar-wrapper`, `chocolate-wrapper`, `fries-empty`, `bag-flat`,
        `pizza-box`, `styrofoam`, `popsicle-stick`, `cup-coffee`. **Keine** Bananenschale,
        kein Apfelgriebs, kein angebissener Burger. Bananenschale ginge als flachgedrückte,
        braun getönte `banana.glb` per Code. **Freigabe offen.**
      - *Animation:* Die Mini-Characters haben `holding-right/-left`, `interact-right/-left`,
        `pick-up`, aber nichts zum Rauchen oder Essen. Das Rig ist sehr einfach (kein
        Hand-Bone, nur `arm-right`). Vorschlag: Gegenstand per `BoneAttachment3D` an
        `arm-right`, den Arm per Code zum Mund schwenken, Passant bleibt dabei stehen.
        Neuer Mechanismus, braucht vorher einen Plan (Arbeitsregel 1).
      **Freigaben des Nutzers am 2026-10-04**, daraus drei Aufgaben:
- [x] **Müll aus echten Müll-Modellen** — **gespielt und gemergt am 2026-10-04** („gefällt mir"; ohne `reviewer`, auf Ansage des Nutzers: „Spieltest reicht"): zerdrückte Dose, zwei Riegelpapiere, leere Pommes-Tüte, flache Tüte (Werte und Gewichte so gewählt, dass Durchschnitt und Kippen-Anteil gleich bleiben; Maße in DECISIONS.md). Nicht genommen: Pizzakarton und Styropor (zu groß), halbe Früchte (lesen sich als Essen), Becher und offene Dose (wirken wie Ware). Ursprünglicher Auftrag: „Nimm bitte jetzt Modelle, die wirklich so Müll
      sind", aus dem schon vorhandenen Food Kit. Ganze Banane, ganzer Apfel und ganzer Burger
      fliegen aus `LITTER_TYPES` raus. Bananenschale: „Wenn es keine gibt, dann lassen wir
      das halt weg." Gemeinsamer Branch mit der Shop-Deko (beide fassen die `FOOD_*`-Modelle an).
- [x] **Shop-Deko: Brot, Apfel und Burger vor dem Tresen weg, Fässer bekommen Kollision** — **gespielt und gemergt am 2026-10-04**. Offen nur: Passanten laufen noch durch die Fässer, Korrektur auf `fix/fass-verkaeuferin` (Zylinderkollision, gemessen 0,76 × 0,68, Höhe 0,679 Modell-Einheiten) —
      „diese komischen Items" sollen weg; „die zwei Fässer sind ja ganz nett … da musst du
      vielleicht sogar noch eine Hitbox rumpacken." Im Code nachgesehen: Die Fässer sind
      über `BARREL_BLOCK_RADIUS` nur für Passanten ein Hindernis, der Spieler läuft durch.
- [ ] **Zigarette prozedural verbessern** — Längenvarianten, Asche-Spitze, geknicktes Ende;
      dazu die ganze Zigarette als Vorbereitung fürs Rauchen. Freigegeben: „klingt doch gut,
      dass wir die ganze selber bauen."
- [ ] **Passanten rauchen und essen sichtbar** — Weg wie vorgeschlagen freigegeben
      (Gegenstand an `arm-right`, Arm per Code zum Mund). **Vor dem Bauen Plan zeigen.**
      Kommt nach den drei Aufgaben oben.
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
- [x] **Charakterwechsel genauer ansehen — am 2026-10-04 erledigt, ohne Änderung.** Der
      Nutzer hatte 2026-09-20 „da müsste man noch ein bisschen nachhaken" gesagt; nach dem
      Konkreten gefragt, kam nur noch: „Ich finde das an sich ganz geil." Was ihm fehlt
      (Rauchen, Essensreste), gehört zur Wegwerf-Inszenierung unter *Tiere und NPCs*. Der Knopf „🧍 Charakter wählen" existiert im Startmenü **und** in den
      Einstellungen (`open_character_select`).
- [ ] **Die rote Färbung des Ausdauerbalkens im Zwangs-Gehen erklärt sich nicht selbst** —
      seit die Beschriftung draußen ist, gibt es keinen Text mehr, an dem man es erklären
      könnte. Ob das überhaupt stört, ist im Spiel noch nicht aufgefallen.
- [ ] Tutorial-Hinweise beim ersten Mal, mit Skip-Button.
- [ ] Minimap oder Kompasspfeil zum Shop.

### Kleinkram

- [ ] **Verwaiste Lebensmittel-Modelle aufräumen** — seit `feature/muell-modelle-shop-deko`
      nutzt nichts mehr `assets/models/food/{apple,banana,bread,burger}.glb` (samt `.import`
      und den Zeilen in `docs/ASSETS.md`); `FOOD_CARROT` war schon vorher unbenutzt. Erst
      nach dem Merge angehen, und erst nachsehen, ob die Rauch-/Ess-Aufgabe sie als
      „Essen in der Hand" doch wieder braucht.

- [ ] Achievements / Statistikbildschirm — braucht zuerst simples Stat-Tracking.
- [ ] Wetter-Effekte (Regen, fallende Blätter) — rein optisch.
- [ ] [auto] **Tag/Nacht-Zyklus — nur hell und dunkel.** Bisher feste Tageszeit
      (`setup_sky()`, ≈ `main.gd:1059`); der Nutzer will am 2026-10-13 einen Rhythmus. Vorgaben
      des Nutzers: **nur Hell/Dunkel**, kein Mond, keine Sterne, keine Animation am Himmel.
      Dauer: seine Idee war „eine Spielminute = eine Echtzeitsekunde" — das ergibt **24 Min.
      pro Tag**, was auch den Vorbildern entspricht (Minecraft 20 Min., Zelda: Breath of the
      Wild ≈ 24 Min.; Animal Crossing läuft dagegen in Echtzeit, das passt nicht zu einer
      Studie, die man in einer Viertelstunde anspielt).
      Vorschlag zum Umsetzen (Details sind Teil der Aufgabe, nicht des Nutzers):
      - Konstante `DAY_LENGTH_SECONDS = 1440.0` und eine Variable `time_of_day` in Stunden
        (0–24), die in `_process` mit `24.0 / DAY_LENGTH_SECONDS` pro Sekunde hochläuft.
        Start um 8:00, damit das Spiel zum Start so aussieht wie bisher.
      - `setup_sky()` hält `ProceduralSkyMaterial`, `Environment` und `DirectionalLight3D`
        in Membervariablen (heute sind es Lokale), eine Funktion `update_time_of_day()`
        setzt daraus Himmelsfarben, Ambient-Farbe/-Energie, Lichtfarbe, -energie und
        -winkel. Die Kurve geht **gleitend** über ein paar Stunden (Dämmerung), kein
        Umschalten. Warmes Orange nur als Tönung in der Dämmerung, mehr nicht.
      - **Nacht bleibt spielbar:** Der Müll muss auch nachts zu finden sein. Ambient nie
        unter etwa ein Drittel des Tageswerts, bläulich getönt; Licht wird zum schwachen
        „Mondlicht" und wandert **nicht unter den Horizont** (Elevation nach unten
        klemmen), sonst beleuchtet es die Unterseiten. Schatten bei sehr niedriger Energie
        aus (günstiger, flackert nicht).
      - Der Fallstrick „Schattenseiten sind pechschwarz" gilt weiter: Ambient bleibt eine
        **explizite Farbe** (`AMBIENT_SOURCE_COLOR`), die Kurve verändert nur deren Werte.
      - Uhrzeit im F3-Overlay anzeigen (`HH:MM`), nicht im HUD. Im Speicherstand mitführen;
        fehlt der Schlüssel in einem alten Spielstand, gilt 8:00 (JSON-Zahlen sind floats —
        kein `int()` nötig, es ist ohnehin ein float).
      - Läuft die Zeit im Pausenmenü weiter? Nein — dort anhalten, falls das Spiel pausiert.
      **Schon vorbereitet (Stand 2026-10-14):** alle Haus- und Straßenlichter liegen in der Gruppe
      `village_lights` (Meta `kind` = `indoor`/`street`), `set_village_lights(on, kind)` schaltet sie;
      Straßenlaternen haben je eine `OmniLight3D`, ausgeschaltet.
      **Entscheidung des Nutzers (2026-10-14): Die Lichter gehen abends mit dem Zyklus an und morgens
      wieder aus** — Straßenlaternen und Hauslampen (`set_village_lights()`), beim Übergang in die
      Dämmerung bzw. zurück in den Tag. `F` schaltet Hauslampen von Hand (`set_lamp_on()`); wer zuletzt
      schaltet, gewinnt — der Zyklus schaltet nur beim Übergang, nicht jeden Frame, sonst überstimmt
      er die Handschaltung sofort. Ersetzt den früheren Eintrag *Tag-Nacht-Rhythmus*.
      Nicht Teil der Aufgabe: Himmelskörper, Sterne, Wetter, Vogel-/Grillen-Ambiente je nach
      Tageszeit, Verhalten von NPCs/Tieren bei Nacht.
      Erledigt, wenn: Spiel startet headless, `update_time_of_day()` liefert bei 0:00, 6:00,
      12:00 und 18:00 plausible Werte (Ausgabe im Bericht), die Tageszeit steht im Overlay, und die
      Lichter gehen abends an und morgens aus.
      **Entscheidung 2026-09-19 („feste Tageszeit") ist damit aufgehoben** — Eintrag in
      [DECISIONS.md](DECISIONS.md) vom 2026-10-13, das GDD ist angepasst.
- [ ] [auto] **Test-Entwickler-Modus im Spiel.** Ein Modus, den man anschalten kann und in dem
      man ein paar Spielparameter live ändert, um Dinge schnell auszuprobieren, ohne den Code
      anzufassen. Idee des Nutzers vom 2026-10-13; als erstes Beispiel nannte er Tag und
      Nacht — das kommt als eigene Folgeaufgabe (siehe unten), weil beide `[auto]`-Branches
      aus `main` starten und der Modus die Tageszeit sonst noch gar nicht kennen könnte.
      Vorschlag zum Umsetzen:
      - **Schalter:** neuer Tab „Entwickler" in den Einstellungen (`build_settings_panel()`),
        darin eine CheckBox „Test-Modus". Nicht auf F3 legen — das ist das Debug-Overlay und
        soll es bleiben; Overlay und Modus sind zwei Dinge.
      - **Standard aus, nicht gespeichert.** Jeder Start beginnt im normalen Spiel, damit
        niemand versehentlich im Test-Modus weiterspielt und sich wundert.
      - Solange er aus ist, sind die Regler ausgegraut/versteckt **und wirken nicht** (Werte
        gehen beim Ausschalten auf die Standardwerte zurück).
      - **Startparameter** (alle schon im Code, kein neues System): Lauftempo-Faktor über
        `player.speed_multiplier` (0,5–3×), unbegrenzte Ausdauer (CheckBox), und ein Knopf
        „Spielgeld +100" über die vorhandene Geld-Logik (Namen im Code nachsehen, nicht raten).
        Mehr nicht — jede Zeile ist später ein Eintrag mehr in der Pflege.
      - Neue Parameter sollen sich mit **einer Zeile** anhängen lassen (eine kleine Helfer-
        funktion pro Reglertyp, analog `make_settings_row()`).
      - Sichtbarer Hinweis, solange der Modus an ist (z. B. kleines „TEST-MODUS" im HUD-Eck),
        damit er auf Screenshots und im Playtest nicht übersehen wird.
      Anknüpfungspunkt: das F3-Debug-Overlay gibt es schon (FPS, Position, Zähler). Ersetzt den
      früheren Eintrag *Test-/Entwicklermodus* (Nutzer: „provisorisch eine Art Test-Account, den
      ich aktivieren kann, wo ich Parameter wie Tag-Nacht einstellen kann").
      Offen für den Nutzer, nicht für den Umsetzer: ob Geldeingriffe den Spielstand
      berühren dürfen (heute: ja, der Test-Modus sperrt das Speichern nicht).
      Erledigt, wenn: Spiel startet headless, Tab „Entwickler" existiert, bei ausgeschaltetem
      Modus ändert sich am normalen Spiel nichts.
- [ ] **Tageszeit-Regler im Test-Modus** — Folgeaufgabe, **erst anstoßen (`[auto]`), wenn
      Tag/Nacht-Zyklus und Test-Entwickler-Modus gemergt sind.** Zeile im Tab „Entwickler":
      Regler 0–24 Uhr, CheckBox „Zeit anhalten", Faktor für die Zeitgeschwindigkeit
      (1×, 5×, 20×). Kleine Aufgabe, damit man Nacht und Dämmerung ansehen kann, ohne
      zwölf Minuten zu warten.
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

- [x] **Wie kommt die Bewegung in die dritte Dimension — und braucht es dafür ein zweites
      Gebiet? Entschieden am 2026-09-23.** Der Nutzer hatte vorgeschlagen, für das Erproben
      des Höhen-Movements ein **zweites Gebiet** neben die Karte zu setzen: Grundstruktur
      dupliziert, aber bergig, gräulicher, die Zäune in der Mitte geöffnet.
      **Entschieden wurde die Gegenempfehlung** — „Ich halte deine Vorgehensweise für so gut,
      was das Gebirge angeht":
      1. **Bewegung in 3D zuerst**, auf der bestehenden Karte (der Punkt unter *Mittelfristig*).
      2. **Danach das Gelände** (*Jetzt* Punkt 6) — dort gehören richtige Berge hinein.
      3. **Das zweite Gebiet zuletzt**, als das, was es im GDD schon ist: eines der vier
         angrenzenden Gebiete, Zugang beim Kippen-Händler bezahlt (*Langfristig*).
      Begründung und Zahlen stehen in [DECISIONS.md](DECISIONS.md).
      **Schritt 1 ist erledigt** (2026-09-23): Tiere und Passanten folgen der Geländehöhe und
      laufen über die Hügel statt hindurch — im Spiel bestätigt. Als Nächstes kommt Schritt 2.
- [x] **Welche Assets werden beschafft? Bis auf zwei Punkte entschieden (Stand 2026-10-04).**
      Mülleimer und Sounds sind beschafft und eingebaut. **Wände** (kein Download) laufen
      jetzt als Aufgabe — der Nutzer zieht sie dem Gelände vor: „Da fände ich das mit den
      Häusern erstmal kurz wichtiger." **Zigarettenstummel**: entgegen der Empfehlung doch
      nach Modellen suchen, verschiedene Größen, abgebranntes Ende (siehe
      *Wegwerf-Inszenierung ausbauen*). **Werkzeug**: „brauchen wir irgendwann", nicht jetzt.
      Offen bleibt nur das **Schild** (erst im Mini-Market-Ordner nachsehen).
- [x] **Begleittier-Tempo `COMPANION_FOLLOW_SPEED` — 9,0 bestätigt am 2026-10-04** („mach das
      gerne"). Stand schon im Code, nur noch als Vorschlag markiert. Der `umsetzer` schlug **9,0** statt
      6,6 vor, weil die Konstante seit dem Umbau etwas anderes bedeutet: nicht mehr das
      Dauer-Folgetempo, sondern nur noch das Aufschließen nach dem Sprengen des Radius.
      9,0 wären rund 50 % über dem Grundtempo (6,0), aber unter dem maximalen Spielertempo
      mit Laufschuhen und Sprint (10,08) — wer wegsprintet, hängt sein Tier ab.
      Der Nutzer hatte den Wert am 2026-09-20 selbst festgelegt, deshalb seine Entscheidung.
- [x] **Begleittiere streifen nur frei, wenn du stehenbleibst — reicht dir das? Ja, entschieden
      am 2026-10-04:** „Das ist in Ordnung, genau. Das ergibt Sinn." Wandertempo bleibt. Das ist
      der ehrliche Befund zur ganzen Aufgabe, und er ist keine Frage der Umsetzung, sondern
      der Tempi. Beim **Dauerlauf** verbringt das Tier rund **63 % der Zeit mit Aufschließen**
      und ist nur **1,9 %** der Zeit vor dir. Bleibst du stehen, sind es **43 %** — dann
      nutzt es den vollen 5-m-Radius, läuft um dich herum und erreicht 8,8 Wanderziele pro
      Minute. Ursache: Du gehst 6,0 m/s, das Tier wandert mit 1,0–1,8 m/s. Solange diese
      Schere so steht, gibt es freies Umherstreifen nur im Stehen oder beim Schlendern.
      **Wenn du es auch im Laufen willst**, führt kein Weg daran vorbei, das Wandertempo
      der Begleittiere anzuheben — nicht das Aufschließ-Tempo.
- [ ] **Darf das Begleittier durch Häuser und in Hügel laufen, wenn du danebenstehst?**
      **Zurückgestellt am 2026-10-04:** Der Nutzer weiß nicht, ob es im Spiel überhaupt
      passiert — „das können wir erstmal liegen lassen". Neu anfassen, wenn es auffällt;
      spätestens die Hütten mit Wänden und das neue Gelände ändern die Lage ohnehin.
      Folge der Regel „wo der Spieler stehen darf, darf auch sein Tier hin": Die Klemmung
      ist ein **Kreis**, deine Position aber eine **Richtung**. Stehst du nördlich der Bude,
      darf das Tier von Süden genauso nah heran — und läuft dabei **durch** die Hütte.
      Bei Hügeln (die mit `radius + 2` als Sperrpunkt eingetragen sind) heißt das: Stehst du
      oben, folgt dir das Tier im Grundriss **in den Hügel hinein**. Kein Rechenfehler, sondern
      der Preis der Regel — mögliche Auswege wären eine richtungsabhängige Klemmung oder Hügel
      davon auszunehmen.
      **Teilaspekt seit 2026-09-23 entschärft** (`feature/tiere-gelaendehoehe`): Tiere passen
      ihre Höhe jetzt an (siehe *Welt und Karte*), das Tier sinkt beim „in den Hügel hinein"
      also nicht mehr sichtbar in den Berg ein, sondern läuft auf dessen Oberfläche. Die
      eigentliche Frage bleibt aber offen — es läuft weiterhin geradewegs über die Kuppe statt
      außen herum, nur eben sichtbar korrekt hoch statt unsichtbar im Berg.
- [x] **Soll gehaltenes `F` wiederholt aufheben? Entschieden am 2026-09-23: nein.** Der
      Nutzer: „Finde ich in Ordnung, will ich so eigentlich haben — dass man halt öfter F
      drücken muss." Begründung in [DECISIONS.md](DECISIONS.md).
- [x] **Ist das noch „Anschauen"? Abgenommen am 2026-10-04:** Reichweite und Blickkegel
      „fand ich eigentlich so ganz gut". Die Rechnung unten bleibt als Begründung stehen.
      Deine Vorgabe war: „Muss mal gucken, dass man die auch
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
- [x] **Bleibt Ducken noch Ducken? Ja, am 2026-10-04:** „Ich glaube, das war okay." Durch die neue Kamerahöhe fällt der Kamerahub beim
      Ducken von 0,35 m auf **0,173 m** — halbiert. Die Kapsel schrumpft weiterhin um 0,5 m.
      Die Herleitung ist sauber (gemessene Absenkung des Kopf-Bones in der `crouch`-
      Animation), aber eine richtige Rechnung kann ein schlechtes Ergebnis liefern: Ducken
      ist ein Kernstück aus Aufgabe 2 und zahlt laut GDD aufs Anschleichen an Tiere ein.
      Wenn der Blick kaum noch sinkt, fehlt dem Ducken das Gefühl. **Nur im Spiel zu
      beurteilen.**
- [x] **Wofür ist der Magnet jetzt da? Bleibt wie er ist (2026-10-04):** „Eigentlich ist es
      egal." Die Zwischenlösung (wirkt nur mit dem Ballon) gilt damit als Stand. Seit das Sammeln manuell ist, hat das Item seinen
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
- [x] **Der Ladungsballon ist per Definition Automatisierung — das GDD wird nachgezogen
      (2026-10-04).** Der Nutzer: Das „könnte halt ein Item sein, was man sich dann kauft,
      dass man automatisch Zeug aufsammelt, wenn man nebendran vorbeigeht, [statt] dass man
      F drücken muss. Das wäre ganz gut." GDD Abschnitt „Der Name führt in die Irre" nennt
      jetzt die Ausnahme. Du hast ihn entschieden,
      also bleibt er — aber `GDD.md` (Abschnitt 2) und dieser Liste zufolge sollte es ihn
      nicht geben. **Eines von beidem muss nachgezogen werden**, sonst beschreiben die
      Dokumente ein anderes Spiel als das gebaute. Befund des `reviewer`, ausdrücklich als
      Hinweis gemeldet, nicht als Beanstandung.
- [x] **Die Zahlen am manuellen Aufheben — abgenommen am 2026-10-04** („fand ich eigentlich so
      ganz gut"); Preis und Platz des Ballons waren nicht eigens Thema. Alles Vorschläge des
      `umsetzer`, ausdrücklich keine Festlegungen, und alles nur im Spiel beurteilbar:
      - **Aufheb-Reichweite 2,0** (vorher 1,3 als Sammelradius). Das „Köcher"-Upgrade
        skaliert sie weiter auf 3,5.
      - **Blickkegel 35° Halbwinkel** (70° gesamt). Zu eng = man bückt sich umsonst, zu
        weit = das „Anschauen" ist bedeutungslos.
      - **Ladungsballon: Preis 300, letzter Listenplatz.** Der Nutzer wollte „mal gucken,
        welcher Skill-Level" — der Listenplatz ist aber **technisch nicht ganz frei**, siehe
        den Fallstrick „Gekaufte Upgrades landen im falschen Item" in der CLAUDE.md. Frei ist, an welcher Stelle er im Shop
        *angezeigt* wird und was er kostet.
      - **`F`-Rangfolge:** Shop schließen → Müll aufheben → Tier loslassen → Shop öffnen →
        Tier rufen. Begründung: Aufheben ist die häufigste Aktion, sonst lässt man aus
        Versehen sein Tier los, nur weil zufällig Müll danebenliegt.
        *Nachtrag 2026-10-14:* Tiere liegen seit 2026-09-23 auf `B`, die Kette für `F` ist heute
        Shop schließen -> Müll aufheben -> Eimer leeren -> **Lampe schalten** -> Shop öffnen
        (Begründung bei der Lampe in DECISIONS).- [x] **Was fehlt der Wegwerf-Inszenierung? Benannt am 2026-10-04:** Rauchen vor dem
      Wegwerfen, Essensreste statt ganzer Lebensmittel, erst benutzen, dann wegwerfen —
      Einzelheiten unter *Tiere und NPCs → Wegwerf-Inszenierung ausbauen*.
- [x] **Was genau klemmt am Charakterwechsel? Nichts mehr (2026-10-04):** „Ich finde das an
      sich ganz geil."
- [ ] **Bekommt auch der Shop Wände?** Er steht auf demselben offenen Gerüstmodell wie die
      Hütten, der `umsetzer` hat ihn auf `feature/huetten-waende` bewusst nicht angefasst
      (2026-10-04). Zu entscheiden, sobald die Hütten-Wände im Spiel gesehen sind.
- [x] **Weniger Müll durch mehr Eimer?** Am 2026-10-04 bestätigt, dass es schon so wirkt: „Die
      Leute werfen ja jetzt ihren Müll teilweise in die Eimer, deswegen liegt weniger Müll
      auf den Straßen rum, das sollte ja nachher auch das Ziel sein." Keine eigene Aufgabe.

---

## Ungeprüft

Gebaut, aber im laufenden Spiel noch nicht angesehen. Der `playtest`-Agent arbeitet diese
Liste ab. **Am 2026-09-20 deutlich geschrumpft:** Der Nutzer hatte den Großteil längst
gespielt, es war nur nie hier eingetragen.

- [ ] **Ecksteine ohne Flimmern, Lampen mit leuchtendem Schirm, F schaltet Lampen, neue
      Möblierung (2026-10-14, dritter Durchgang, `feature/shop-dach-schild`)** - nur per
      Testkamera gesehen und per Skript geprüft (Fenstertreffer, Abstände, Kapselweg), nie
      gespielt. Im Spiel: Flimmern die Ecksteine bei Sonne noch irgendwo (alle Ecken, unten und
      oben, auch mit Laufen vorbei und Kamerawinkel)? Wirkt der Lichtfleck neben der Nachttischlampe
      jetzt weich, ohne dass der Raum dunkler wirkt? Leuchtet der Schirm glaubwürdig, auch von der
      Seite und von oben (die Stehlampe im Obergeschoss ist ein langer leuchtender Kasten, das
      Modell hat einen 0,72 m hohen „Schirm")? F an der Lampe: Reichweite 1,8 m und Blickkegel
      angenehm, Hinweiszeile lesbar, Klick passt (nur der Dateiname `toggle_001.ogg` aus dem
      Interface-Sounds-Pack ist ausgewählt, nie gehört)? Lampe von außen durch die Wand nicht
      schaltbar? Bett nirgends in einer Fensterbank, Tisch nirgends am Bettfuß, kein Möbelstück
      im Weg von der Tür, auch nicht mit dem Sprint? Wirkt die Einsiedlerhütte mit dem Bett an der
      linken Wand stimmig? Was **nicht** geprüft ist: ob F ein Aufhebe-Ziel in einem Haus (Müll
      neben der Lampe) wirklich zuerst bedient - nur aus dem Code abgeleitet.

- [ ] **Eckpfosten an beiden Kanten, Lampengröße, Lichtleck (2026-10-14, zweiter Durchgang,
      `feature/shop-dach-schild`)** - nur per Testkamera gesehen. Im Spiel: Sitzen die Steinquader
      an jeder Hausecke auf beiden Kanten, auch im Obergeschoss und an Ecken mit Fenster? Wirkt
      die Tischlampe (0,41 m) neben dem Nachttisch jetzt stimmig, die Stehlampe (1,46 m) im
      Obergeschoss? Innen genauso hell wie vorher? Der Spieler (Layer 2) steht im Raum beleuchtet
      da? Bekannt: Der Spieler wird auch draußen von der Lampe erfasst, wenn er nah am Fenster
      steht. Ob der Rasen nachts noch leuchtet, ist erst mit Tag-Nacht-Rhythmus sichtbar -
      bis dahin nur mit abgedunkeltem Ambient geprüft.

- [ ] **Decke, Schreibtischstuhl, Lampen (2026-10-14, `feature/shop-dach-schild`)** - Schlitz in der
      Decke verschwunden (Ursache vermutet: Dachfirst, nicht im Spiel gesehen)? Decke zu niedrig
      oder störend bei Zweistöckern? Schreibtischstuhl steht passend am Schreibtisch (Hof Ost,
      Dorf Nord 1)? Tischlampen auf dem Nachttisch sichtbar und nicht im Bett/Regal; Raum
      ähnlich hell wie vorher (Licht sitzt jetzt neben der Wand, Reichweite +0,5 x Wandabstand)?
      Leckt Licht draußen auf den Rasen? Straßenlaternen unverändert (Licht ist aus)?
- [ ] **Häuser innen, Dorfdetails, Shop-Schild (2026-10-06, Abend, `feature/shop-dach-schild`)** —
      nur per Testkamera angesehen, nie gespielt. Im Spiel zu beurteilen: Wirken die Räume als
      Räume (Möbelgröße neben der 1,4-m-Figur, Stühle/Tische nicht zu klein)? Kommt man durch die
      Möbel nicht ins Hängen (Kollisionsboxen von Bett, Tisch, Regal)? Ist das Innenlicht zu
      warm/hell, und leuchtet draußen der Rasen neben einer Wand (sollte nicht)? Zweistöcker von
      außen durchs Fenster: Obergeschoss mit Boden und Möbeln lesbar? Brunnenplatz, Bänke,
      Laternen, Karren, Hecken: zu viel, zu wenig, an der falschen Stelle (Passanten laufen
      darum herum)? Schild: Bretter und Rahmen aus der Nähe in Ordnung (die Pfostenenden sind
      grau, wirken wie Beschläge)? Möbel sind hell (Kit-Farbe) und etwas modern.
- [ ] **Dorf aus dem Fantasy Town Kit (2026-10-04, `feature/dorf-fantasy-town`)** — nur per
      Screenshot aus einer Testkamera angesehen, nie gespielt. Im Spiel zu beurteilen: Passt
      die Größe (Geschoss 2,6 m, Tür 1,95 x 1,04 m) neben der Figur? Kommt man durch jede Tür
      hinein und wieder hinaus (Kollisionsprobe per Skript war sauber), und stört das
      aufgeschwenkte Türblatt? Wirken die Häuser mit 7,8 m Länge zu scheunenhaft? Ist das Dorf
      „enger und verwunschener" genug oder zu leer (Bäume dürfen dank `PATH_CLEARANCE` nicht
      näher als 5 m an Straßen und Stichwege)? Stehen Katze und Hund sinnvoll im Vorgarten des
      ersten Hofhauses? Liegt kein Müll in Wänden? Zwei Häuser Nordseite ~2 m Lücke: zu eng?
      Gespeicherte Mülleimer aus einem alten Spielstand können jetzt in einem Haus stehen
      (siehe DECISIONS.md) — ein Eimer-Stand-in-Wand-Fall bitte melden.

- [ ] **Vielfalt und Obergeschosse im Dorf (2026-10-04, spät, `feature/dorf-fantasy-town`)** —
      nur Maße und Kollision per Skript geprüft (alle 8 Türen frei, alle Fenster-/Detailwände
      blockiert, Obergeschoss sitzt exakt auf 2,6 m), optisch nie gesehen. Im Spiel zu
      beurteilen: Sieht der Gras-Durchblick weg aus (Boden: Bretter 3-6 cm über dem Gelände auf
      dunkler Platte)? Sitzen Eckpfosten bei den Eckzellen mit Fenster richtig (`wall-corner-detail`
      auch an Holzhäusern in Steingrau)? Stehen Kamine auf dem Dach (nicht schwebend, nicht
      durch die Dachunterseite)? Sind die Laternen (0,45 maßstäblich, 1,8 m) neben der Tür
      stimmig? Hängen die Banner bündig an der Wand? Wirken die drei Zweistöcker (7,35 m hoch)
      neben der Figur zu mächtig? Ist die Zwischendecke von außen durch Fenster sichtbar?

- [ ] **Hausgrundstruktur und Schweinegehege (2026-10-06, `feature/dorf-fantasy-town`)** — per
      Strahltest (kein Durchblick, Giebel dicht) und Testkamera-Bildern geprüft, nie gespielt.
      Im Spiel zu beurteilen: Gehen die Läden bei Steinhäusern jetzt nach außen auf und stehen
      sie als Hindernis im Weg (sie haben Kollision, 0,2 m)? Sitzt an jeder Hausecke ein
      Steinpfosten, auch an Holzhäusern? Sieht man durch kein Fenster mehr den Himmel hinter dem
      Haus? Wirkt der dunkle Raum hinter den Fenstern stimmig oder zu schwarz? Ist der Vorraum
      hinter der Tür (2,6 m tief, dann eine dunkle Wand) in Ordnung oder soll man gar nicht mehr
      hinein können? Fehlt irgendwo der Boden an der Schwelle (Gras in der Türlaibung, die Bretter
      enden an der Wandinnenfläche)? Schweinegehege: Kommt man durch das Tor (Lücke 1,04 m, die
      Kapsel hat nur etwa ±0,2 m Spiel), laufen die Schweine nur innen, und sieht der Straßenbogen
      im Dorf ohne Gehege leer aus (Gehege stand vorher bei (-22, -28), jetzt am Dorfrand)?

- [ ] **Müll-Modelle und Shop-Deko (2026-10-04, gemergt)** — Aussehen, Fass-Kollision und leerer Tresen am selben Abend bestätigt; offen bleiben nur die Feinheiten — nur
      über Namen und gemessene Maße gewählt, nie angesehen. Im Spiel zu beurteilen: Liest
      sich jedes der fünf Modelle eindeutig als Müll, und passt die Größe neben Figur und
      Kippe? Ist die Aufsammel-Box (0,5 × 0,4 × 0,5 × `item_scale`) bei Tüte und Papieren zu
      großzügig? Steht man sauber am Fass an — weder hindurch noch an einer unsichtbaren
      Wand? Wirkt der Platz vor dem Tresen ohne die drei Lebensmittel zu leer? Fallen und
      landen die neuen Teile bei der Wegwerf-Geste und beim Eimerleeren stimmig?
- [ ] **Sounds (2026-10-04)** — **als Ganzes abgenommen** („passen so"), gezielt angesehen wurde aber nichts davon. Offen, falls es auffällt: Lautstärkeverhältnisse (Musik
      -16 dB, Ambiente -14 dB, Effekte 0 dB, Schritte -14 dB); Loop-Nähte der drei langen Dateien
      (Knacken beim Neubeginn?); Überblendung Welt/Shop (Eintritt 7 m, Austritt 9 m, 1,5 s);
      Schritttakt (1,8 m pro Schritt, geduckt -6 dB); Reichweite des Eimer-Sounds (18 m);
      Tonhöhenstreuung beim Aufheben (±6 %); Regler im Reiter „Ton" und dass sie gespeichert werden.
- [ ] **Mülleimer (2026-10-04)** — **Grundfunktion am selben Tag im Spiel bestätigt** („funktioniert
      schon sehr gut"); offen sind nur noch die Einzelheiten unten. Gebaut und headless durchgespielt (kaufen, aufstellen,
      Passant geht hin und wirft, leeren, Speichern/Laden, Neues Spiel), aber nie gesehen.
      Im Spiel zu beurteilen: Sitzt der Eimer auf dem Boden und ist 0,73 m hoch passend zu
      den Figuren? Läuft der Passant sichtbar hin und danach auf seine Route zurück, ohne
      zu zappeln oder vor dem Eimer hängenzubleiben? Sind 40 % / 15 Stück / 10 m Umkreis
      (alles Vorschläge) spürbar? Passen die zwei Shop-Reiter ins Panel, auch bei 200 %
      UI-Größe, und bricht die Zeile "Mülleimer — Vorrat: N (G: aufstellen)" nicht? Ist
      die Meldung beim Aufstellen an verbotener Stelle verständlich? Steht ein geladener
      Eimer manchmal in einem Baum (Bäume sind pro Start neu gewürfelt)? Sounds sind noch
      die von Aufheben/Levelaufstieg — eigene folgen in einer eigenen Aufgabe.
- [ ] **Läuft ein Begleittier sichtbar in ein Haus, den Shop, den Teich oder das Gehege?**
      Das Umherstreifen selbst ist am 2026-09-22 im Spiel bestätigt. Offen bleibt nur die
      Kehrseite der Klemmregel — rechnerisch ist klar, dass es in Spielernähe passieren
      *kann* (siehe *Wartet auf Entscheidung*); ob man es sieht, ist eine andere Frage.
- [x] **Fühlt sich Ducken noch nach Ducken an? Ja (Nutzer, 2026-10-04): „Ich glaube, das
      war okay."** Der einzige Punkt der Kamera-Aufgabe, den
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
- [ ] **Müll-Nachschub im Gleichgewicht?** Seit dem 2026-09-23 werfen die Passanten
      ~23 Stück pro Minute (vorher ~11), der Grundbestand liegt bei 50, die Obergrenze bei
      140 (vorher 110). Bestätigt ist, *dass* es funktioniert; ob die neuen Zahlen sich
      richtig anfühlen, ist nicht beurteilt. Wird die 140er-Grenze je erreicht, wirft niemand
      mehr — das müsste auffallen.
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

## Stand der Branches (2026-10-14)

**Gemergt am 2026-10-14, vom Nutzer freigegeben** („ansonsten ja mal mergen"): `feature/shop-dach-schild`.
Darin stecken `fix/fass-verkaeuferin` (Sperrzone um den Shop), `assets/fantasy-town-kit`,
`feature/dorf-fantasy-town` (Häuser, Wege zur Tür, Gehege) und der Shop mit neuem Dach und Schild,
dazu Innenräume, Möbel, Lampen mit `F`, Dorfdetails und Licht je Haus. **Ohne `reviewer`:** Der
Nutzer hat nach dem Sinn gefragt und ihn nicht angefordert. Offene Randfälle, die er prüfen würde
(alter Spielstand, die Render-Ebenen 3 bis 10 für die Haus-Lichter reichen nur für acht Häuser,
Last durch viele Lichter), stehen unter *Ungeprüft*.
**Verworfen:** `feature/huetten-waende` (Box-Wände, wirkten zusammengeschustert).
**Nicht von dieser Sitzung:** `claude/auto-schild-automatik`, `chore/autonom-kontext` und die
autonomen Läufe kamen aus anderen Sitzungen des Nutzers.

**Übergabe für den nächsten Chat (Tag-Nacht-Rhythmus) — überholt am 2026-10-14:** Beide Teile
stehen jetzt als `[auto]`-Aufgaben unter *Mittelfristig*; der Stand
unten gilt weiter als Hintergrund.
Ursprüngliche Übergabe: Der Nutzer will ihn in einem eigenen
Chat bauen, damit der Kontext klein bleibt. Der Stand: Alle Haus- und Straßenlichter liegen in
der Gruppe `village_lights` (Meta `kind` = `indoor` oder `street`), `set_village_lights(on, kind)`
schaltet sie, Straßenlaternen haben ein Licht (`visible=false`). Fehlt: Uhr, Sonne, Himmel und
Ambient abhängig von der Tageszeit, abends Lichter an, und ein Test-Modus (am besten am F3-Overlay)
mit einstellbarer Tageszeit. Gewünschte Tageslänge: noch offen (Vorschlag etwa 10 Minuten).
Beim Bauen beachten: Ambient wird als explizite Farbe gesetzt (CLAUDE.md, „Schattenseiten sind
pechschwarz"), und `F` schaltet Hauslampen von Hand (`set_lamp_on()`); wer zuletzt schaltet, gewinnt.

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
