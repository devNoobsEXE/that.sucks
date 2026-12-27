# Entscheidungen

Getroffene Entscheidungen mit Datum und Begründung — damit später niemand rätselt,
warum etwas so ist, und niemand versehentlich dagegen arbeitet.

**Für Agenten:** Jede Entscheidung, die während einer Aufgabe fällt, kommt hier hinein.
Neueste oben. Format: Datum, Entscheidung, **Warum**, ggf. **Verworfen**.
Offene, noch nicht entschiedene Fragen stehen dagegen in [TASKS.md](TASKS.md).

---

## 2026-12-27 — Zwei Repos: `that.sucks_dev` zum Arbeiten, `that.sucks` zum Zeigen

Der Nutzer will das Spiel öffentlich und herunterladbar haben, um sein GitHub-Profil für
Bewerbungen zu nutzen.

**Entscheidung des Nutzers:** Entwickelt wird weiter im privaten Repo, es heißt künftig
**`that.sucks_dev`**. Getestete, fertige Stände kommen in ein öffentliches Repo mit dem
richtigen Projektnamen. Das Namensschema soll auch für spätere Projekte gelten.

**Warum zwei:** In den Commits hier steht eine private Mailadresse, und alte Pull Requests
halten die Commits auf GitHub auch nach einem Umschreiben der Historie erreichbar.

**Wie:** `tools/oeffentlicher-stand.sh` baut die bereinigte Kopie aus `origin/main`. Es lädt
nichts hoch; das Veröffentlichen gibt jedes Mal der Nutzer frei.

**Lokal gibt es nur einen Projektordner**, und der soll heißen wie sein Repo:
`that.sucks_dev`. Die bereinigte Kopie entsteht nur zum Hochladen und wird danach gelöscht.
Der Nutzer zu zwei Ordnern mit abweichenden Namen: „Da kommt man doch nur durcheinander."

**Reihenfolge ist wichtig:** Erst das private Repo umbenennen, dann überall die neue Adresse
eintragen (`origin`, AUTONOM.md, Cloud-Routine), **erst danach** das öffentliche `that.sucks`
anlegen. GitHub leitet den alten Namen nur um, solange ihn niemand neu vergibt. Danach
zeigt eine vergessene alte Adresse auf das öffentliche Repo.

**Lizenz:** vorerst keine für den eigenen Code. Ansehen und spielen geht trotzdem, und eine
Lizenz lässt sich später ergänzen, eine einmal erteilte aber kaum zurücknehmen.

**Verworfen:** dieses Repo selbst öffentlich stellen (Mailadresse, siehe oben).

---

## 2026-10-14 — `[auto]`-Tags darf der Hauptchat selbst nach `main` mergen

Die autonome Routine liest `docs/TASKS.md` aus `main`. Ein `[auto]`, das nur auf einem Branch
steht, sieht sie nicht — genau das ist mit Tag/Nacht-Zyklus und Test-Entwickler-Modus passiert:
Der Nutzer hatte sie freigegeben, sie lagen aber unbemerkt auf einem nie gemergten Branch, und
die Routine meldete „nichts gefunden".

**Entscheidung des Nutzers:** Reine Tag-Änderungen darf der Hauptchat selbst per PR mergen:
„Mit dem Autotag … das ist voll in Ordnung."

**Die Grenze:** Der Diff ändert **ausschließlich** `docs/TASKS.md` und fügt nur `[auto] ` an einem
bestehenden Eintrag hinzu oder entfernt es. Alles andere — Aufgabentext, Code, übrige Docs — bleibt
bei Arbeitsregel 2: Merges gibt der Nutzer frei.

**Warum:** Ein Tag ist eine Textmarkierung, kein Inhalt; der Nutzer hat die Entscheidung ohnehin
schon getroffen, indem er den Tag verlangt hat. Der PR danach wäre reine Formsache und würde die
Automatik genau dort bremsen, wo sie funktionieren soll.

**Verworfen:** eine eigene Freigabedatei (wäre eine zweite Liste neben TASKS.md, die Routine liest
sie auch aus `main`, das Problem bliebe); die Routine aus einem Sonderbranch lesen lassen (driftet
von `main` weg).

**Ebenfalls festgehalten (2026-10-14):** Die Lampen gehen mit dem Tag/Nacht-Zyklus abends an und
morgens aus — Teil der `[auto]`-Aufgabe, siehe TASKS.md.

---

## 2026-10-04 — Die Entscheidungsliste durchgegangen

Der Nutzer hat die offenen Fragen aus TASKS.md *Wartet auf Entscheidung* in einem Zug
beantwortet. Festgelegt:

- **Hütten mit Wänden vor dem Gelände.** Punkt 6 (Gelände) bleibt der nächste große
  Brocken, die Wände kommen aber zuerst: „Da fände ich das mit den Häusern erstmal kurz
  wichtiger … dann kann ich mir das anschauen und sagen, ob das so passt."
  **Warum:** kleiner, ohne Download, und sofort sichtbar.
- **Ladungsballon bleibt, das GDD bekommt eine Ausnahme.** Automatisch aufsammeln im
  Vorbeigehen „könnte halt ein Item sein, was man sich dann kauft … das wäre ganz gut."
  **Warum vereinbar:** Er wirkt nur, wo der Spieler selbst läuft — kein Fortschritt ohne
  Anwesenheit. Die Grenze gegen Idle-Mechaniken bleibt sonst bestehen.
- **Magnet bleibt, wie er ist** (wirkt nur mit dem Ballon): „Eigentlich ist es egal."
- **Begleittier:** Aufschließtempo 9,0 bestätigt; freies Streifen nur im Stehen ist in
  Ordnung („ergibt Sinn"). Ob es durch Häuser läuft, wird erst angefasst, wenn es auffällt.
- **Abgenommen aus dem Spiel:** Aufheb-Reichweite 2 m mit Blickkegel, Ducken mit 17 cm
  Kamerahub, Charakterwechsel.
- **Zigarettenstummel:** Die heutigen sind „ganz okay", trotzdem nach Varianten suchen
  (Größen, abgebranntes Ende) — entgegen der Empfehlung vom 2026-09-20, extern gar nicht
  zu suchen. Die Recherche fand nur CC-BY-Modelle; was daraus wird, ist offen.
- **Die Wegwerf-Inszenierung soll erzählen, wie der Müll entsteht:** Passanten rauchen
  sichtbar, essen sichtbar, und werfen dann den Rest weg — Bananenschale statt Banane.

## 2026-10-14 — Autonome Läufe: freigegebene Aufgaben ohne Zutun bauen lassen

Der Nutzer will sein Kontingent nicht verfallen lassen: Eine Automatik soll Aufgaben
abarbeiten, „die dann quasi einfach nur meiner Kontrolle irgendwann bedürfen" — gesammelt,
„ich habe jetzt hier schon mal sieben Aufgaben gemacht, die kannst du jetzt mal testen".
Sein PC läuft nicht immer, deshalb in der Cloud.

**Festgelegt vom Nutzer:**
- **Grenzen: 70 % weich, 80 % hart**, für das 5-Stunden- und für das Wochenkontingent.
  Weich heißt: laufende Aufgabe fertig, keine neue. Hart heißt: aus. Ausdrücklich gewollt,
  dass es *nicht* knallhart mitten in einer Aufgabe abbricht, weil das Wiedereinlesen Tokens
  kostet. Die Zahlen sind ein Anfang: „lasse ich mich auch ein bisschen spielen".
- **Welche Aufgaben, entscheidet er** — durch die Markierung `[auto]` in TASKS.md.

**Vorschläge, beim Bau so umgesetzt** (nicht vom Nutzer im Einzelnen festgelegt):
- Ablauf als Datei im Repo (`docs/AUTONOM.md`), die Routine bekommt nur einen Verweis.
- Ein Branch `claude/auto-<kurzname>` und ein Entwurfs-PR je Aufgabe; dazu ein Sammel-Branch
  `claude/auto-testsammlung` zum Spielen, und je Lauf ein Kommentar an ein Bericht-Issue.
- Höchstens drei Aufgaben pro Lauf; eine, wenn der Kontingent-Stand unbekannt ist.

**Warum ein Hook und nicht nur eine Anweisung:** Ein Agent, der mitten in einer Aufgabe
steckt, achtet nicht verlässlich auf Prozentzahlen. Der Hook sperrt ab der weichen Grenze das
Starten neuer `umsetzer`, ab der harten alles außer git.

**Der unsichere Teil:** Claude Code reicht die Kontingentwerte nur an die Statuszeile weiter.
Ob die in einer Cloud-Sitzung überhaupt läuft, ist nirgends dokumentiert. Tut sie es nicht,
meldet `tools/limit-stand.sh` `UNBEKANNT`, der Hook sperrt nichts, und es bleibt nur die
Obergrenze von einer Aufgabe pro Lauf. Der erste Lauf klärt das; sein Bericht nennt den Stand.

**Verworfen:** Den Kontingentstand über eine nicht dokumentierte Schnittstelle mit dem
Anmelde-Token abzufragen — das Token außerhalb von Claude Code zu verwenden, verstößt gegen
die Nutzungsbedingungen.

---

## 2026-10-13 — Tag/Nacht-Zyklus kommt doch; dazu ein Test-Entwickler-Modus

Der Nutzer hebt die Entscheidung vom 2026-09-19 („feste Tageszeit, kein Tag/Nacht-Zyklus")
auf und will einen Rhythmus. Dazu einen Test-Modus, in dem man Spielparameter live ändert.
Beide Aufgaben stehen mit `[auto]` in TASKS.md.

**Festgelegt vom Nutzer:**
- **Nur Hell und Dunkel.** Kein Mond, keine Sterne, nichts am Himmel, das sich bewegt.
- Der Test-Modus ist ein Schalter im Spiel, der ein paar Parameter freigibt; Tag und Nacht
  sind das erste Beispiel dafür.

**Vorschlag, in die Aufgabe geschrieben** (der Nutzer hat die Zahl selbst angeregt: „eine
Spielminute = eine Echtzeitsekunde, oder so"): **24 Minuten pro Tag.** Das liegt bei den
Vorbildern (Minecraft 20 Min., Zelda: Breath of the Wild ≈ 24 Min.) und passt zu einer
Studie, die man in einer Viertelstunde anspielt. Echtzeit wie bei Animal Crossing scheidet
aus: Wer abends spielt, bekäme nie den Tag zu sehen.

**Warum die Nacht trotzdem hell genug bleibt:** Spielziel ist Müll finden. Pechschwarz würde
das Spiel nachts unspielbar machen, und der Fallstrick „Schattenseiten sind pechschwarz"
(explizite Ambient-Farbe) ist genau dafür schon einmal gelöst worden.

**Warum der Zeitregler im Test-Modus eine eigene Folgeaufgabe ist:** Die `[auto]`-Branches
starten alle aus `main`. Der Modus-Branch kennt die Tageszeit nicht, der Zyklus-Branch den
Modus nicht — ein Regler in einem der beiden hinge in der Luft. Nach dem Merge beider ist
die Zeile klein.

**Offen:** Ob Geld-Eingriffe im Test-Modus den Spielstand verfälschen dürfen. Heute: ja.

---

## 2026-10-04 — Mülleimer: kaufen, aufstellen, und der Spieler leert sie

Der Nutzer am 2026-10-04: Mülleimer kauft man im Shop, stellt sie in der Gegend auf, und
Passanten werfen ihren Müll mit einer gewissen Wahrscheinlichkeit dort hinein statt auf den
Boden — „so dass man einfach merkt, okay, wenn ich jetzt was hinstelle, dann wird das ein
bisschen besser." Weggeworfen wird weiterhin, nur seltener; mit genug Eimern soll es fast
ganz aufhören. Weitere Mechaniken (Leute aufklären) kommen später.

**Festgelegt:**
- **40 Kippen pro Eimer, jeder gleich teuer**, egal wie viele man schon hat. **Keine
  Level-Sperre** — „mit einer gewissen Höhe" meinte den Preis.
- **Der Shop wird zweiteilig:** „Fähigkeiten" (die bisherigen Upgrades) und „Gegenstände"
  (neu, der Mülleimer als erster Eintrag).
- **Modell: Kenney Furniture Kit, `trashcan.glb`** (CC0), vom Nutzer zum Download freigegeben.
- **Der Spieler leert die Eimer und bekommt den Inhalt.** „Das ist ja für mich dann von
  Vorteil, wenn die Leute das halt in einem Punkt sammeln, und dann kann man das daraus
  extrahieren. Das finde ich auch eine tolle Mechanik."

**Das ändert eine frühere Entscheidung, bewusst:** Am 2026-09-19 hieß es „Mülleimer wird ein
Ort, kein Automat — er sammelt nichts von allein". Ein Eimer, den man leert, sammelt jetzt
doch. Der Nutzer hat das in Kenntnis dieser Entscheidung so gewollt. Was vom alten Gedanken
bleibt: Der Eimer ist ein **Ort, zu dem man zurückkehren muss** — er füllt sich nur, solange
gespielt wird, und leeren kann man ihn nur selbst vor Ort. Offline-Fortschritt gibt es
weiterhin nicht.

**Vorschläge, im Spiel zu beurteilen** (nicht vom Nutzer festgelegt): Wahrscheinlichkeit
`1 − 0,6^n` bei n Eimern in 10 m Umkreis (40 / 64 / 78 / 92 % für 1 / 2 / 3 / 5 Eimer), ein
Passant geht dafür sichtbar zum Eimer; Fassungsvermögen 15 Stück — ein voller Eimer wird
nicht mehr benutzt, dann liegt der Müll wieder daneben; aufstellen mit `G`, leeren mit `F`.

### Umsetzung der Mülleimer (2026-10-04) — Auslegungen des Umsetzers

Das ließ der Auftrag offen oder ergab sich beim Bauen. Gewählt wurde das jeweils Einfachste, im Spiel zu beurteilen:
- **n in `1 − 0,6^n` zählt nur nicht volle Eimer** im 10-m-Umkreis. Ein voller Eimer wird laut
  Auftrag nicht benutzt, also soll er auch die Chance nicht erhöhen. Ziel ist der nächste nicht
  volle Eimer.
- **Ein Wurf in den Eimer geht vor der Obergrenze `MAX_CIGARETTES`.** Er legt nichts auf den
  Boden, also gibt es keinen Grund, ihn bei vollem Boden zu verbieten.
- **Gespeicherte Eimer werden ungeprüft zurückgestellt.** Bäume und Hügel werden bei jedem Start
  neu gewürfelt; ein Eimer kann deshalb nach dem Laden nah an einem Baum stehen. Die Höhe
  kommt beim Laden aus `get_hill_height_at()`, gespeichert werden nur x/z und Drehung.
- **Füllstand besteht aus Stückzahl und Summenwert.** Passanten werfen Kippen (1), Äpfel/Bananen
  (3) und Burger (6); Leeren schreibt den Summenwert mal `value_per_cigarette` gut. Nur Stücke
  zu zählen hätte Essen in Kippenwert umgerechnet.
- **F-Rangfolge: Müll, dann Eimer mit Inhalt, dann Shop.** Ein leerer Eimer ist kein F-Ziel und
  wird nur angezeigt, damit F dort weiter den Shop öffnet.

## 2026-09-23 — Wurfhäufigkeit verdoppelt, Obergrenze mit angehoben

Der Nutzer bei der Durchsicht der Liste: „Wurfhäufigkeit der Passanten müsste doch auch erhöht
worden sein. Wenn nicht, kann man das ja machen. Ich sage so, einmal in 30 Sekunden gefühlt so
ein bisschen." Sie war tatsächlich nie erhöht worden — der Punkt stand seit dem Playtest mit
dem Kumpel offen.

`NPC_DROP_INTERVAL_MIN/MAX` von 60–120 s auf **30–60 s**. Die genannten 30 Sekunden sind
bewusst der **schnellste** Fall, nicht der mittlere, und die Spanne behält ihr 1:2-Verhältnis.
Bei 17 Passanten ergibt das rund **23 Stück pro Minute** statt 11.

**Die Zahl zeigt beim dritten Anlauf in die richtige Richtung.** Ursprünglich 6–15 s, also gut
100 Stück pro Minute — dagegen kam niemand an. Dann 60–120 s, was die Gegenrichtung war: Dem
Spieler ging der Müll aus. 30–60 s liegt dazwischen.

**`MAX_CIGARETTES` von 110 auf 140.** Das ist keine Kosmetik, sondern notwendig: Ist die
Grenze erreicht, wirft **niemand** mehr — dann ist die ganze Wegwerf-Inszenierung unsichtbar,
genau der Fehler, den die 110 schon einmal behoben haben. Vom Grundbestand 50 aus wären sie
bei der neuen Rate nach 2,6 Minuten erreicht statt nach 5,3. Die 140 stellen gut vier Minuten
wieder her.

**Der saubere Weg wäre ein anderer**, und er steht als Aufgabe: am Limit das **älteste Stück
weit weg vom Spieler** ersetzen, statt das Werfen einzustellen. Dann bliebe die Inszenierung
sichtbar und die Zahl trotzdem gedeckelt. Das ist eine Entscheidung und keine Reparatur.

## 2026-09-23 — Gehaltenes `F` hebt nicht wiederholt auf

Aus dem Playtest mit dem Kumpel stand die Frage offen, ob Gedrückthalten wiederholt aufheben
soll. **Entschieden: nein.** Der Nutzer: „Finde ich in Ordnung, kannst du löschen. Will ich so
eigentlich haben — dass man halt öfter `F` drücken muss."

**Warum das zusammenpasst:** Am 2026-09-20 ist entschieden worden, das Sammeln überhaupt von
automatisch auf manuell umzustellen. Ein gehaltener Knopf wäre wieder eine Automatik, nur mit
einem Finger darauf — der Unterschied zum abgeschafften Zustand wäre allein die Haltung der
Hand.

## 2026-09-23 — „Man rutscht durch Bäume und Häuser" vom Nutzer geschlossen

„Ich glaube, das ist nicht mehr so, das kann man auch löschen." Der Punkt stammte aus dem
Playtest mit dem Bruder und stand seither unter *Mittelfristig*.

**Festgehalten, weil es wichtig ist: Am Code hat sich dafür nichts geändert.** Die Kollision
ist weiterhin ein konkaves Dreiecksnetz aus `create_trimesh_collision()`, beim Baum inklusive
Blätterkrone als dünner Haut. Wenn das Durchrutschen zurückkommt, ist die Ursache unverändert
die alte — sie steht deshalb im Protokoll weiterhin ausgeschrieben, statt gelöscht zu werden.

---

## 2026-09-23 — Laufradien um Bauwerke werden gemessen, nicht pauschal vergeben

Letzter Teil der Trennung von `occupied_positions`. Bis dahin trug jedes Haus im Laufwert
dieselbe **6,0**, die eigentlich die Platzierungssperre ist („hier darf kein Baum stehen") —
absichtlich großzügig und ohne jeden Bezug zur Größe des Hauses. Die kleinste Hütte der Karte
ist 2,25 m breit, die größte 3,0 m; beide ließen Tiere und Passanten einen 6-m-Bogen laufen,
also gut das Doppelte ihrer selbst.

**Jetzt gemessen**, aus den GLB-Vertexdaten: `building-structure.glb` ist 1,0 × 1,0 (halbe
Diagonale 0,7071), `building-platform.glb` 1,3 × 1,3 (0,9192). Beide bekommen in
`spawn_model()` Kollision, das Dach nicht — die Plattform zählt also mit, sobald ein Haus eine
hat. `building_block_radius()` rechnet `Skalierung × halbe Diagonale + 0,35`.

**Warum die Diagonale und nicht die Breite:** Die Modelle sind quadratisch. Ein Kreis mit der
halben Breite schneidet die vier Ecken ab — jemand würde durch die Hausecke laufen. Der Kreis
muss das Quadrat enthalten, nicht in ihm stecken.

**Warum + 0,35:** halbe Breite dessen, der da herumläuft. Anhalt ist die Spielerkapsel mit
Radius 0,32. Derselbe Zuschlag steckt in `BARREL_BLOCK_RADIUS`.

**Teich und Gehege ohne Messung:** Ihr Radius **ist** schon das Bauwerk. Der Sandstrand um den
Teich ist begehbar, das Wasser beginnt bei `POND_RADIUS`; der Zaun des Geheges steht auf
`PIG_PEN_RADIUS`. Die +2,0 darüber sind reiner Platzierungspuffer und haben im Laufen nichts
verloren.

**Nachgeprüft zur Laufzeit:** Shop 2,19 · Häuser 2,05 bis 3,11 je nach eigener Größe ·
Einsiedlerhütte 2,05 · Teich 9,0 · Gehege 5,5 · Hügel 0,0 · Fässer 1,07.

**Die `allowed_pos`-Klemmung bleibt.** Sie war der Flicken für genau diese zu großen Radien
und wäre jetzt größtenteils entbehrlich. Sie kann aber nur verkleinern, nie vergrößern, und
schadet deshalb nicht. Sie herauszunehmen wäre eine eigene Entscheidung — die Regel dahinter
(„wo der Spieler stehen darf, darf auch sein Tier hin") ist ja unabhängig davon gewollt.

---

## 2026-09-23 — Tiere ruft man aus der Nähe und mit Blickkontakt

Erst war die Richtung unklar: Auf die Frage, wie weit man rufen können soll, lautete mein
Vorschlag, die Weite zu **verdoppeln**. Der Nutzer wollte im Spiel das Gegenteil: „Man muss
wirklich zu den beiden hingehen und dann auf `B` drücken. Das ist vielleicht sogar jetzt noch
ein bisschen zu weit — ich würde das so weit machen, ähnlich wie beim Shop."

**Entschieden:**
- **Rufweite 2,0 m** statt 6,0. Eigene Konstante `PET_CALL_RANGE`, getrennt von
  `PET_FOLLOW_DISTANCE`.
- **Rufen verlangt Blickkontakt**, mit demselben Test wie das Aufheben
  (`PICKUP_LOOK_ANGLE_MAX_DEG`, 40° Halbwinkel um die Gier-Drehung, waagerecht projiziert).
- **Wegschicken verlangt ebenfalls Blickkontakt**, aber **keine Nähe**: „Ich würde sogar beim
  Loslassen sagen, dass man da auch drauf gucken muss … dass das halt ein bisschen intuitiver
  wird." Eine Nähebedingung wäre hier falsch — ein folgendes Tier streift bis zu 6 m weit
  umher, man müsste sonst warten, bis es zufällig herankommt.

**Warum 2,0 und nicht die 3,0 vom Shop**, obwohl der Nutzer den Shop als Maß nannte: In den
3,0 m des Shops steckt der **2,6 m breite Marktstand** mit drin, davor bleiben also nur rund
1,7 m freier Raum. Ein Hund ist keine Bude. Bei 2,0 m ist der Weg, den man tatsächlich
zurücklegen muss, derselbe — 3,0 hätten sich beim Tier deutlich weiter angefühlt als beim
Shop. Nebenbei ist 2,0 exakt `PICKUP_RADIUS_BASE`: „`F` an einer Kippe" und „`B` am Hund"
fühlen sich damit gleich an.

**Warum die Trennung der Konstante zwingend war:** `PET_FOLLOW_DISTANCE` war zugleich die
Rufweite **und** der Radius, in dem ein gerufenes Tier frei umherstreifen darf. Ein Wert, zwei
Bedeutungen — dasselbe Muster, das bei `occupied_positions` zweimal zugeschlagen hat. Hätte
man einfach „die Range" geändert, wäre nebenbei das Umherstreifen verstellt worden, das am
2026-09-22 ausdrücklich abgenommen wurde. `PET_FOLLOW_DISTANCE` bleibt bei 6,0 und heißt jetzt
nur noch das eine.

**Der Blickkegel ist bewusst derselbe wie beim Aufheben**, nicht ein zweiter eigener: Ein
zweiter Winkeltest wäre genau die Art Doppelung, die später auseinanderläuft. Die Funktion
`player_is_looking_at()` ist dafür aus `find_nearby_litter()` herausgezogen worden, inhaltlich
unverändert — reine Gier-Drehung des Spielers, waagerecht projiziert, mit der Ausnahme
„innerhalb der eigenen Standfläche zählt draufstehen statt hinsehen".

---

## 2026-09-23 — Bewegung in 3D vor dem Gelände, das zweite Gebiet zuletzt

Ausgelöst durch einen Befund aus dem Playtest: Seit Hügel keine Laufhindernisse mehr sind,
laufen Tiere **durch** den Berg statt außen herum. Nachgesehen und bestätigt: Nur der Spieler
ist ein `CharacterBody3D` mit echter Physik. Tiere und Passanten bewegen sich per
`position +=`, ihre Kapsel aus `add_capsule_collision()` ist ein `StaticBody3D` — und zwei
statische Körper berühren sich in Godot nie. Ihre Kapsel existiert allein dafür, dass der
**Spieler** gegen sie läuft. Nicht der Hügel ist kaputt, die Bewegung ist zweidimensional.

Der Nutzer wollte daraus einen eigenen Auftrag machen und schlug vor, dafür ein **zweites
Gebiet** neben die bestehende Karte zu setzen: Grundstruktur dupliziert (Zäune, Wege), aber
bergig, gräulichere Grundfarbe, die Zäune in der Mitte geöffnet — und darin mit ein, zwei
Passanten das Höhen-Movement erproben.

**Entschieden: in drei Schritten, und das zweite Gebiet zuletzt.** Der Nutzer: „Ich halte
deine Vorgehensweise für so gut, was das Gebirge angeht."

1. **Bewegung in 3D**, auf der bestehenden Karte. Tiere und Passanten fragen die
   Geländehöhe ab, statt ihre Spawn-Höhe für immer zu behalten.
2. **Gelände grundsätzlich** (*Jetzt* Punkt 6 in [TASKS.md](TASKS.md)). Dort gehören
   richtige Berge hinein.
3. **Das zweite Gebiet** bleibt, was es im [GDD](GDD.md) schon ist: eines der vier
   angrenzenden Gebiete, deren Zugang beim Kippen-Händler bezahlt wird.

**Warum:** Was erprobt werden soll — ob Tiere und Passanten Höhen bewältigen — ist an den
drei vorhandenen Hügeln heute testbar. Es fehlen keine Berge, es fehlt die Höhenabfrage, und
die setzt an genau zwei Stellen an. Ein neues Gebiet macht diesen Test nicht besser, nur
später. Dazu kommt: „Die Berge, die wir jetzt hier haben, die sind Quatsch" ist inzwischen
die **vierte** unabhängige Meldung zum Gelände — ein zweites Gebiet auf dem heutigen
Kuppel-Generator würde verdoppeln, was ohnehin ersetzt werden soll.

**Und es ist teurer, als es klingt:** Die Welt ist heute genau *ein* Quadrat. `WORLD_SIZE`
steckt an 8 Stellen, der Zaun ist als Weltgrenze daraus gerechnet, `random_world_position()`
würfelt darin, und es gibt **24** feste Zonen-Konstanten. „Das Gebiet duplizieren" heißt: die
Weltgenerierung von „ein Quadrat" auf „mehrere Quadrate" verallgemeinern — das berührt alles,
was irgendetwas platziert. Ein größerer Umbau als die Höhenabfrage, nicht ihr Nebenprodukt.

**Nicht verworfen, nur eingeordnet:** Der Gedanke hinter dem Vorschlag — ein getrenntes
Gebiet kann nichts kaputtmachen, was schon läuft — ist richtig. Diese Sicherheit gibt aber
schon der Branch; dafür braucht es keinen zweiten Landstrich.

**Offen geblieben:** Was bis dahin mit den Hügeln passiert. Sie sind seit dem 2026-09-23
begehbar eingetragen, Tiere laufen also durch sie hindurch, bis Schritt 1 steht. Die Rückkehr
zum alten Stand wäre ein Einzeiler.

## 2026-09-23 — Tiere werden mit `B` gerufen, nicht mehr mit `F`

`F` trug fünf Bedeutungen in einer Rangfolge: Shop schließen, Müll aufheben, Tier loslassen,
Shop öffnen, Tier rufen. Der Nutzer im Playtest: „Ich würde das tatsächlich auf eine andere
Taste als auf `F` legen, weil das ist sonst sehr verwirrend." Vorgeschlagen und **bestätigt:
`B`** — Rufen und Wegschicken wandern dorthin, `F` behält Aufheben und Shop.

**Warum:** Die Rangfolge auf `F` war schon eine Notlösung. Sie brauchte sogar einen eigenen
Hinweistext („zuerst Müll aufheben"), weil die Taste je nach Umgebung etwas anderes tat. Mit
einer eigenen Taste fällt dieser Text ersatzlos weg.

**Mitentschieden: keine Leine.** Der Nutzer hat sie erwogen und selbst verworfen („ist
Quatsch"), auch für den Hund. Damit ist das Wort „loslassen" hinfällig — es klingt nach einer
Leine, die es nicht gibt. Welches Wort stattdessen, steht im Eintrag darunter.

**Ausdrücklich nicht mitentschieden: die Rufweite.** Der Wunsch, sie zu erhöhen, steht weiter
offen. `PET_FOLLOW_DISTANCE` ist zugleich der Streifradius eines folgenden Tiers — beides muss
erst auseinander, bevor eine Zahl steigt, sonst verstellt sich nebenbei das
Begleittier-Verhalten, das am 2026-09-22 abgenommen wurde. Eigene Aufgabe in
[TASKS.md](TASKS.md).

## 2026-09-23 — Wort für „Tier loslassen" wird „wegschicken"

Der Nutzer hat „loslassen" ausdrücklich bemängelt, weil es nach Leine klingt — eine Leine
hat er selbst erwogen und verworfen („ist Quatsch"). Die Aufgabe verlangte einen eigenen
Vorschlag aus zwei bis drei Wortpaaren; entschieden für die Umsetzung (`feature/tier-rufen-
taste-b`) wurde **„rufen" / „wegschicken"**.

**Erwogen und verworfen:**
- „herbeirufen" / „verabschieden" — „verabschieden" klingt nach endgültigem Abschied, nicht
  nach "geh jetzt wieder deiner Wege, du darfst zurückkommen".
- „rufen" / „entlassen" — "entlassen" hat einen Job-/Kündigungs-Beiklang, der hier fehl am
  Platz wirkt.

**Warum „wegschicken":** kurz, alltagssprachlich, kommt ohne jedes Leine- oder Job-Bild
aus, und ist das genaue Gegenstück zu „rufen" (kommen lassen / weggehen lassen).

**Nicht endgültig:** Der Nutzer entscheidet am Ende selbst, welches Wortpaar bleibt — diese
Wahl ist nur die Umsetzung, keine Festlegung. Ebenso vorläufig sind die Zahlen für die
beiden Pfeiftöne (500→1100 Hz / 1100→500 Hz, 0,35 s) — Vorschlagswerte, im Code als solche
kommentiert, nur im Spiel zu beurteilen.

## 2026-09-23 — Passanten-Movement ist abgenommen

„Passanten laufen nun auch gut, ist auch gelöst." Damit stehen die acht Zahlen aus
`test/passanten` (Ankunftstoleranz 1,2 m, Spurversatz 0,15–0,6 m, Trennungsradius 1,0 m und
-stärke 1,5, Kopf-an-Kopf-Schwelle 0,3, Beiseitetreten 0,7 m/s, Pausenwahrscheinlichkeit
55 %, Anteil langer Pausen 25 %) nicht mehr als Vorschläge, sondern als abgenommen.

**Warum das hier steht:** Sie waren ausdrücklich als „Vorschläge, keine Festlegungen"
eingetragen. Ohne diesen Eintrag wüsste beim nächsten Anfassen niemand, dass sie inzwischen
im Spiel bestätigt sind — und würde sie für frei verstellbar halten.

**Offen bleibt die Form, nicht die Sache:** Der `reviewer` hat den Branch nie gesehen. Laut
Arbeitsregel 8 müsste er das vor einem Merge; wann er läuft, entscheidet der Nutzer.

---

## 2026-09-20 — Durchsprache der gesamten Aufgabenliste

Der Nutzer ist die komplette Liste durchgegangen und hat sechs offene Punkte entschieden.
Die Aufgabenliste ist daraufhin neu gegliedert worden (*Jetzt* / *Mittelfristig* /
*Später* / *Langfristig*), weil die alte Gliederung an Terminen statt an Dringlichkeit hing.

**1. Fallstricke kommen fortlaufend in CLAUDE.md, nicht vorab gesammelt.** Die Frage war,
ob der Nutzer weitere Fallstricke aus dem Vorprojekt nachtragen soll. Seine Antwort: „Das
finde ich Quatsch. Wir bauen jetzt einfach weiter, und falls wir irgendwo ein Missverständnis
haben, das wir geklärt bekommen, würde ich es einfach dann da ergänzen — zum Beispiel für
kommende Projekte."
**Warum:** Ein Fallstrick, den niemand erlebt hat, ist eine Vermutung; die Liste in
CLAUDE.md lebt davon, dass jeder Eintrag einen echten, bereits bezahlten Fehler beschreibt.
**Folge:** Der eine konkrete offene Punkt — dass seit dem Sprint-/Duck-Umbau auch
`player.gd:_ready()` an der Reihenfolge von `setup_player()` hängt — ist bereits geklärt
und deshalb am selben Tag eingetragen worden. Weitere kommen, wenn sie auftreten.

**2. Umweltverschmutzer verprügeln: kommt, als eigener großer Branch.** Vorher stand der
Punkt als „geparkt" auf der Liste, mit dem Einwand, ein Kampfsystem verschiebe den Ton des
Spiels. Der Nutzer hat den Einwand ausgeräumt: „Das soll ja ein bisschen den Frust loslassen
können, finde ich irgendwie ganz witzig. Das soll ja ein Erwachsenen-Game werden, und
Erwachsene können das ja relaten, dass das nicht richtig ist."
**Warum:** Der Ton ist gewollt, nicht ein Versehen — die Zielgruppe kann die Satire
einordnen. **Auflage bleibt:** eigener Branch, eigene Unterliste, und die Entscheidung
gehört ins GDD, nicht als Nebenbei-Feature.

**3. Sammeln wird manuell, die Automatik wird ein Upgrade.** „Ich würde das automatische
Sammeln erstmal jetzt in manuelles Sammeln umändern. Vielleicht, dass man mit F die Dinger
vom Boden aufhebt. Muss mal gucken, dass man die auch wirklich anschauen muss. Und dann ist
der Automatismus quasi der erste Skill-Level, den man kaufen kann. Oder vielleicht sogar
nicht der erste."
**Warum:** Automatisches Einsammeln nimmt dem Laufen die Aufgabe und schiebt das Spiel
Richtung Idle — genau die Richtung, die am 2026-09-19 ausgeschlossen wurde. Als *gekaufte*
Bequemlichkeit bleibt sie dagegen eine Belohnung für Fortschritt statt der Grundzustand.
**Noch offen:** Preis und Platz des Upgrades in der Shop-Liste.

**4. Story-Elemente bekommen je einen eigenen Branch.** „Story-Elemente würde ich in eigene
Branches packen." Die Form (Sprechblasen, Dialog auf `F`, welche Figuren) will der Nutzer
noch selbst ausarbeiten. **Warum:** Erzählung ist kein Nebenbei-Feature; sie schnürt
Assets, UI und Weltzustand zusammen.

**5. Alle Figuren dürfen gleich groß sein.** „Sie können grundsätzlich erstmal alle gleich
groß sein, das finde ich in Ordnung. Nur ich selbst bin halt viel größer." **Warum:** Der
Eindruck, größer zu sein als alle anderen, kommt nicht von `CHARACTER_SCALE`, sondern von
der Kamera, die 15 cm über dem Kopf sitzt. Damit ist der alte Punkt „Charaktergrößen wirken
inkonsistent" **kein eigener Auftrag mehr**, sondern eine Messung innerhalb der
Kamerakorrektur.

**6. Sound und Hintergrundmusik sind ein Punkt, nicht zwei.** „Wir müssen auf jeden Fall den
Sound angehen — dass die Hintergrundmusik in dem Punkt mit aufgegriffen ist, den [separaten
Eintrag] kannst du erstmal rauslöschen." **Warum:** Beides hängt an derselben offenen
Beschaffungsfrage; getrennt geführt hätte es zweimal dieselbe Entscheidung gebraucht.

**Nebenbefund zur Prüflage:** Der Abschnitt *Ungeprüft* war deutlich zu lang. Der Nutzer
hatte den Großteil längst gespielt, es war nur nie eingetragen worden — „das habe ich
vielleicht dir nicht so richtig vermittelt". Bestätigt sind damit Sprint/Ausdauer/Ducken,
UI-Skalierung, Sprung und Grundtempo, Wegwerf-Inszenierung, die Sprüche, Charakterwechsel,
Müllursprung, Hügel-Kollision und Fuchs-jagt-Hase. **Nicht** in Ordnung sind die Rehe
(staggern, finden im Wald ihren Weg nicht) — daraus ist eine eigene Aufgabe geworden.
## 2026-09-20 — Begleittiere streifen frei statt zu folgen; Häuser-Ausweichkraft; Tempo-Vorschlag

Umsetzung der freigegebenen Aufgabe „Begleittiere laufen frei in einem Radius mit, statt
hinterherzutrotten" (siehe Eintrag unten und [TASKS.md](TASKS.md)).

**1. Umbau der State-Maschine: `followed_pet` statt `pet_data.state == "follow"` als
Master-Flag.** `update_pet_follow()` ruft beim freien Umherstreifen jetzt direkt
`update_wandering_pet()` auf (der Baustein, den der Nutzer als Vorlage genannt hatte). Die
kennt aber nur die Zustände `idle`/`walk`/`flee`, keinen eigenen `follow`-Zustand — hätte
`follow_pet()` weiterhin `pet_data.state = "follow"` gesetzt, wäre die Wander-State-Machine
blockiert gewesen (keine ihrer Verzweigungen hätte gegriffen, das Tier wäre stehen
geblieben). Der Dispatcher in `update_pets()` prüft deshalb jetzt `pet_data == followed_pet`
statt des States; `followed_pet` existierte als Variable ohnehin schon (für den HUD-Prompt
„F drücken, um … loszulassen").

**2. Häuser-Ausweichkraft über `occupied_positions`, nicht fest in `update_wandering_pet()`
eingebaut.** Neue Funktion `get_building_avoidance_push()`, analog zu
`get_tree_avoidance_push()` — reicht auf die ohnehin vorhandene `occupied_positions`-Liste
zurück (Häuser, Shop, Teich, Schweinegehege, Einsiedlerhütte; von `setup_map_layout()`
gepflegt, damit Deko sich nicht mit Gebäuden überlappt). Bewusst **nicht** als feste
Ausweichkraft in `update_wandering_pet()` selbst, sondern als optionaler Parameter
(`extra_push`), den nur `update_pet_follow()` befüllt. **Warum:** Sowohl das Schweinegehege
als auch das Begleittier-Hofhaus sind selbst als „occupied" registriert, und ihr jeweiliger
Wanderradius liegt komplett innerhalb des Ausweichradius um den eigenen Mittelpunkt. Eine
fest eingebaute Ausweichkraft hätte Schweine dauerhaft aus dem eigenen Gehege und
Hund/Katze beim normalen (nicht gerufenen) Wandern aus der eigenen Heimatzone gedrückt.

**Korrektur (2026-09-20, nach Review):** Geprüft war an dieser Stelle nur der Fall, dass
ein Zonenmittelpunkt selbst „occupied" ist (Schwein im eigenen Gehege, Begleittier beim
normalen Wandern zu Hause). **Durchgerutscht ist der eigentliche Anwendungsfall:** Beim
**gerufenen** Tier liegt `zone_center` auf dem Spieler, und der Spieler hält sich beim
Rufen und beim Erkunden regelmäßig selbst innerhalb dieser Sperrkreise auf (Hof beim
Rufen, Shop-Rondell, Hügelfuß) — die Kraft drückte das Tier dort spürbar vom Spieler weg
statt nur um Gebäude herum. Der `reviewer` hat das mit einer 1:1-Simulation gemessen und
die Lösung vorgegeben: `get_building_avoidance_push()` bekommt zusätzlich `allowed_pos`
(die aktuelle Spielerposition) und klemmt den wirksamen Sperrradius je Punkt auf höchstens
den Abstand, den der Spieler selbst gerade zu diesem Punkt hat — wo der Spieler stehen
darf, darf auch sein Begleittier hin. Dabei fiel zusätzlich auf: `occupied.radius` ist der
Platzierungs-Sperrradius aus `mark_occupied()`/`is_placement_free()`, kein gemessenes
Bauwerksmaß (ein kleines Haus bekommt denselben 6-m-Kreis wie ein großes) — hier weiterhin
so verwendet, aber jetzt mit Kommentar an der Stelle benannt, nicht stillschweigend als
Gebäudegröße missverstanden.

**3. `COMPANION_FOLLOW_SPEED` bedeutet jetzt „Aufschließ-Tempo", nicht mehr
„Dauer-Folge-Tempo".** Wert von 6,6 auf **9,0 vorgeschlagen** (rund 50 % über dem
Grundtempo `SPEED = 6.0`, unter dem maximal möglichen Spielertempo mit Laufschuhen+Sprint
von 10,08). Begründung: Der alte Wert war für dauerhaftes, gemächliches Hinterherlaufen
kalibriert; jetzt kommt er nur noch selten zum Einsatz (Radius gesprengt), und dort soll es
nach einem zügigen Aufschließen aussehen statt nach weiterem Trotten. **Das ist ein
Vorschlag des `umsetzer`, keine Festlegung** — der Nutzer hatte diesen Wert erst am
selben Tag zweimal persönlich entschieden (8,0 → 7,6 → 6,6) und soll ihn bestätigen oder
korrigieren, sobald er das neue Verhalten gesehen hat.

**Korrektur (2026-09-20, nach Review):** Die ursprüngliche Begründung „ein trabender
Hund/eine trabende Katze" war falsch — 9,0 m/s sind 32 km/h, das ist voller Lauf, ein
Hundetrab liegt bei 3–4 m/s. Die Zahl selbst bleibt vertretbar (ein aufgeregt zum Halter
zurücklaufendes Tier), nur die Begründung im Kommentar wurde richtiggestellt.

**4. Hysterese zwischen Aufschließen und freiem Umherstreifen (`PET_FOLLOW_RESUME_DISTANCE
= 3.0`, neuer Wert, ebenfalls Vorschlag).** Der erste Bauversuch prüfte den Zweigwechsel
einzig gegen `PET_FOLLOW_DISTANCE` und setzte beim Zurückwechseln weder `state` noch
`target` zurück. Der `reviewer` hat das mit einer 1:1-Simulation gemessen: Ein beim
Aufschließen liegengebliebenes Wanderziel blieb gültig, das Tier lief damit sofort wieder
darauf zu, sprengte den Radius erneut und wurde zurückgeholt — der Abstand pendelte sich
bei ~5,9 m ein, das Tier streifte in der Praxis nie frei umher. Behoben über zwei
zusammenhängende Änderungen: ein Hysterese-Flag `pet_data.catching_up` (Aufschließen
beginnt bei `PET_FOLLOW_DISTANCE`, endet erst bei `PET_FOLLOW_RESUME_DISTANCE`) und ein
harter Reset von `state`/`timer` beim Verlassen des Aufschließ-Zweigs, der sofort ein
neues Wanderziel um die aktuelle Spielerposition würfelt. `PET_FOLLOW_RESUME_DISTANCE = 3.0`
ist die Hälfte von `PET_FOLLOW_DISTANCE` — „deutlich darunter", wie vom `reviewer`
gefordert, aber ohne weitere Messreihe gewählt und damit ein Vorschlag wie
`COMPANION_FOLLOW_SPEED`.

**5. Idle-Sicherheitsnetz und Sackgassen-Fall in `update_wandering_pet()`.** Zwei vom
`reviewer` gemessene Quellen für dieselbe sichtbare Verwirrung (Tier steht, Walk-Animation
läuft weiter): (a) `state == "idle"` mit noch laufendem Timer traf weder den
Zielwahl-Zweig noch den Bewegungs-Zweig — jetzt setzt der Idle-Zweig die Idle-Animation
immer, unabhängig vom Timer-Stand. (b) Wenn sich Zielrichtung und Ausweichkraft (Baum
oder Gebäude) fast exakt aufheben, ergab die Normierung einen Nahe-Null-Vektor — das Tier
blieb bewegungslos mit weiterlaufender Walk-Animation stehen, „gegen eine unsichtbare
Wand". Jetzt wird dieser Fall wie das normale Erreichen eines Ziels behandelt: kurz idlen,
danach neu würfeln.

**Verworfen:** Ein eigener Zustand wie `pet_data.roam_state` für die Wander-Unterlogik
während des Folgens — überflüssig, weil `update_wandering_pet()` mit `zone_center` =
Spielerposition unverändert wiederverwendbar war, sobald der Dispatcher nicht mehr an
`pet_data.state` hängt.

---

## 2026-09-20 — Vier Befunde des `reviewer` entschieden

Der `reviewer` hatte nach dem Merge vier Verschiebungen gemeldet, die niemand bewusst
entschieden hatte. Der Nutzer hat alle vier am selben Tag beantwortet.

**1. Tiere sind relativ zum Spieler schneller geworden — bleibt so.** Durch `SPEED` 8.0 →
6.0 jagt der Fuchs (6,5) jetzt schneller, als der Spieler geht. Der Nutzer: „Das ist okay,
dass der Fuchs schneller jagt, das ist ja auch irgendwie der Sinn." Daraus wird ein
**Maßstab für künftige Tiertempi: die Wirklichkeit**, nicht das Spielertempo. Ein Fuchs
ist schneller als ein gehender Mensch, ein Reh auch — wer an diesen Werten dreht, setzt
sie ins Verhältnis zur Realität.

**2. Begleittier-Tempo 7,6 → 6,6.** 7,6 war einmal als „knapp unter dem Grundtempo"
gewählt, als `SPEED` noch 8.0 war; danach lag es 27 % darüber, und das Tier klebte
dauerhaft am Mindestabstand. 6,6 sind 10 % über dem Gehtempo.

**Was die Senkung allein nicht löst** (vom `reviewer` nachgerechnet, ein erster Anlauf
dieses Eintrags behauptete das Gegenteil): Ob das Tier klebt, hängt nicht an der Höhe des
Überschusses, sondern nur an seinem Vorzeichen — `update_pet_follow()` klemmt den Schritt
auf den Restabstand, das Tier überholt also nie und läuft bei jedem Wert über 6,0 am Ende
exakt auf den Mindestabstand ein. Geändert hat sich die Dauer: aus 6 m Rufentfernung rund
7 s statt 2,6 s. Zurück fällt es erst mit Laufschuhen (7,2), Sprint (8,4) oder beidem
(10,08) — und holt auf, sobald man stehen bleibt.

**Das eigentliche Ziel ist aber kein Zahlenwert:** Der Nutzer will, dass Begleittiere „ein
bisschen frei rumlaufen, auch um mich herum" und nur „in meiner Range" bleiben, statt
direkt hinterherzulaufen. Das ist ein Verhaltensumbau und steht als eigene, freigegebene
Aufgabe in [TASKS.md](TASKS.md). Damit ist auch der alte ⚠️-Punkt „Tiere helfen beim
Sammeln" entschärft: Der Teil „im Radius mitlaufen" ist herausgelöst und freigegeben, der
Teil „sammeln für dich" bleibt als Idle-Konflikt offen.

**3. Ein Spielstand entsteht schon vom Startbildschirm aus — bleibt so.** Wer dort
Einstellungen oder Charakter ändert, löst `save_game()` aus; beim nächsten Start bietet
das Menü „Weiterspielen" für ein Spiel, das nie lief. Vorbestehendes Verhalten
(`close_character_select()` macht das seit jeher), vom Nutzer als in Ordnung eingestuft.

**4. Nur die UI-Größe überlebt einen Neustart — bleibt so.** Auflösung, Vollbild, V-Sync,
Maus-Empfindlichkeit und Sichtfeld starten weiter auf ihren Voreinstellungen. Der Nutzer:
„Der Neustart, da kann sich immer alles zurücksetzen." Der Mischzustand ist damit gewollt
und kein Versehen — wichtig, weil er sonst beim nächsten Durchsehen wie ein Fehler aussieht.

## 2026-09-20 — Sprung: schnell hoch, langsamer runter; Grundtempo auf 6.0

Der Nutzer nach dem ersten Blick: die Flugzeit von 1,02 s fühlte sich schwebend an, sie
sollte halbiert werden, die Sprunghöhe von 1,28 m aber bleiben. Beides zusammen geht nur
über **beide** Werte: Flugzeit = 2·v/g, Höhe = v²/(2·g) — wer nur den Absprung anfasst,
verschiebt zwangsläufig die Höhe, wer nur die Schwerkraft anfasst, ebenso. Also Absprung
5,0 → **10,0** und Schwerkraft ×4.

Direkt danach die Korrektur: „das Hochspringen ist gut, runterfallen würde ich etwas
langsamer gestalten". Die Schwerkraft ist deshalb **getrennt** — aufwärts ×4, abwärts ×2.
Das ist die Umkehrung des üblichen Kniffs, bei dem Spielfiguren schneller fallen als sie
steigen; hier ist es Absicht und kein vertauschtes Vorzeichen.

Bei 60 Hz simuliert, nicht überschlagen:

| | vorher | jetzt |
|---|---|---|
| Aufstieg | 0,517 s | **0,267 s** |
| Abstieg | 0,533 s | **0,367 s** |
| Flugzeit gesamt | 1,050 s | **0,633 s** |
| Sprunghöhe | 1,318 m | 1,360 m |
| Sturz aus 3 m (ohne Absprung) | 0,782 s | 0,553 s |

**Zur Sprunghöhe, weil sie leicht *steigt* statt gleich zu bleiben:** Der Absprungframe
bekommt noch keine Schwerkraft ab — der Spieler ist in diesem Frame ja noch am Boden, und
`_physics_process()` überspringt die Schwerkraft dann. Das schenkt dem Sprung einen vollen
Frame Anstieg, und dieser Frame wiegt bei verdoppeltem Absprung mehr als vorher. Rein
stetig gerechnet wären es 1,276 m. Die Schulformeln `2·v/g` und `v²/(2·g)` führen hier
also **in die Irre** — doppelt, weil die Schwerkraft seit der Fall-Bremse auch noch
unsymmetrisch ist. Ein erster Anlauf dieses Eintrags nannte deshalb 0,250 / 0,350 / 1,19;
das war um einen Frame daneben und ist oben korrigiert.

**Warum eigene Konstanten statt `physics/3d/default_gravity`:** Die Projekt-Schwerkraft gilt
für jeden künftigen RigidBody — fallender Müll, Ragdolls, was auch immer noch kommt. Der
soll nicht mitschweren, nur weil der Sprung knackiger werden sollte.

**Animationstempo:** Die Sprunggeste ist im Modell 0,50 s lang (aus den GLB-Daten gelesen),
der Aufstieg dauert nur noch 0,25 s — sie läuft deshalb mit doppeltem Tempo, sonst bricht
sie zur Hälfte ab. Die Fallschleife (0,333 s) bleibt bei einfachem Tempo, sie deckt den
0,35 s langen Abstieg von selbst ab.

**Grundtempo:** `SPEED` 8.0 → **6.0** (−25 %), auf Wunsch des Nutzers aus drei angebotenen
Stufen gewählt. Sprint (1,4) und Laufschuhe (1,2) stapeln unverändert darauf: 8,4 bzw. 7,2,
mit beidem 10,1.

## 2026-09-20 — Steuerung steht im Menü, nicht mehr dauerhaft im HUD

Die Hinweiszeile („W/A/S/D Bewegen | …") stand dauerhaft unten links im Bild und war
trotzdem nur beim allerersten Blick nützlich. Sie ist raus. Stattdessen hat das
Einstellungsmenü jetzt **Tabs**: „Allgemein" und „Steuerung".

**Warum Tabs und nicht einfach eine längere Spalte:** Das Menü war mit der UI-Größen-Zeile
schon 535 von 540 verfügbaren Einheiten hoch (bei UI-Größe 200 %). Mit Tabs und je einem
`ScrollContainer` steht es wieder fest bei 500 — der nächste Eintrag sprengt es nicht mehr,
sondern scrollt. Damit ist auch die unter *Sofort dran* notierte Enge erledigt.
„Weiter spielen" und „Spiel beenden" bleiben bewusst außerhalb der Tabs, die müssen immer
erreichbar sein.

**Warum das kein Wissensverlust ist:** Der Startbildschirm hat einen Knopf „⚙ Einstellungen",
die Steuerung ist also erreichbar, **bevor** man überhaupt losläuft — nicht erst, wenn man
im Spiel ESC findet.

**Vorbereitung für später:** Die neun Belegungen stehen als `CONTROL_BINDINGS` an einer
Stelle statt in neun einzelnen Labels. Die Tasten selbst hängen weiterhin fest in
`player.gd` und `handle_interaction()`; sobald sie frei belegbar werden (eigene Aufgabe
unter *Mittelfristig*), wird diese Liste zur Quelle, und der Tab ist schon der Ort dafür.
Das steht als Hinweis auch im Tab selbst.

**Nebenbei:** Die Beschriftung „Ausdauer" ist auf Wunsch des Nutzers wieder raus — der
Balken steht ohne Wort da, dafür jetzt direkt unter dem XP-Balken (y = 196 → 145), wo die
Hinweiszeile eine Lücke hinterlassen hat.

## 2026-09-20 — UI skaliert mit der Auflösung, Größe in vier Stufen wählbar

Aus dem Playtest: Auf einem 4K-Schirm war die Oberfläche halb so groß wie gedacht. Ursache
war **eine fehlende Projekteinstellung**, nicht die Schriftgrößen: `window/stretch/mode`
stand auf dem Standard `disabled`, gemessen mit einem Headless-Lauf. Godot zeichnete die UI
damit in echten Fensterpixeln, während alle HUD-Werte im Code für 1920 × 1080 gedacht sind.

**Entschieden:**

| | |
|---|---|
| `window/stretch/mode` | `disabled` → **`canvas_items`** (Basis 1920 × 1080 stand schon im `[display]`-Block) |
| `window/stretch/aspect` | bleibt auf dem Standard **`keep`** |
| UI-Größe im Menü | Auswahl **100 / 125 / 150 / 200 %** über `content_scale_factor`, direkt unter der Auflösung |
| Spielstand | neues Feld `ui_scale_index` |

**Warum `keep` beim Seitenverhältnis:** Alle vier wählbaren Auflösungen sind 16:9, ebenso
der 4K-Schirm des Nutzers — Balken entstehen also nicht. `expand` würde bei einem
16:10-Schirm die Balken vermeiden, aber die Basisbreite verändern, und damit wäre kein
HUD-Wert im Code mehr verlässlich. Falls jemals ein anderes Seitenverhältnis dazukommt, ist
das die Stelle zum Nachdenken.

**Warum feste Stufen statt eines Reglers:** `content_scale_factor` nimmt jeden Wert an, aber
krumme Zwischenwerte lassen Schrift unscharf werden, weil Glyphen auf ganze Pixel gerundet
werden. Vier Stufen decken 1080p bis 4K ab.

**Was die Umstellung am HUD nach sich zog** (alles am laufenden Szenenbaum gemessen, nicht
geschätzt): Je höher der Faktor, desto **kleiner** die UI-Fläche in Einheiten — bei 200 %
sind es nur noch 960 × 540. Die Tastenzeile ist 1180 px breit und lief damit rechts aus dem
Bild. Sie wurde daraufhin über die volle Breite verankert und umgebrochen, wofür der
Ausdauerbalken von y = 172 auf y = 196 rutschte.

> **Überholt:** Die Tastenzeile ist noch am selben Tag ganz aus dem HUD geflogen (siehe
> „Steuerung steht im Menü"), der Ausdauerbalken sitzt seitdem bei y = 145. Der Befund
> selbst — 1180 px passen bei 200 % nicht in 960 Einheiten — bleibt gültig und ist der
> Grund, warum die Zeile am Ende ins Menü gewandert ist.

**Bekannte Enge** ~~(erledigt, siehe „Steuerung steht im Menü" — die Tabs mit je eigenem
`ScrollContainer` haben das Panel wieder auf feste 500 Einheiten gebracht)~~**:**
Das Einstellungsmenü ist mit der neuen Zeile 535 Einheiten hoch. Bei
200 % stehen 540 zur Verfügung — es passt, aber **jede weitere Zeile dort sprengt es**. Wer
dort etwas ergänzt, braucht vorher einen `ScrollContainer`.

## 2026-09-20 — Ausdauerbalken bekommt eine Beschriftung (noch am selben Tag zurückgenommen)

> **Überholt:** Der Nutzer wollte das Wort „Ausdauer" wieder weg. Der Balken steht jetzt
> ohne Beschriftung da. Der Eintrag bleibt stehen, weil die Überlegung zur Platzierung beim
> nächsten Anlauf wieder gebraucht wird.

Aus dem Playtest: Der Balken war schwer zu deuten. Er steht jetzt mit dem Wort „Ausdauer"
rechts daneben, nicht darüber — darüber liegt die Tastenzeile. Die Beschriftung teilt
Sichtbarkeit und Farbe mit dem Balken; ein Wort, das stehen bleibt, während der Balken
verschwunden ist, wäre schlimmer als gar keine Beschriftung.

**Offen gelassen:** Die rote Färbung im Zwangs-Gehen erklärt sich weiterhin nicht selbst.
Ein Zusatz wie „Ausdauer (Zwangs-Gehen)" wäre möglich, ist aber eine Textentscheidung des
Nutzers und wurde deshalb nicht einfach gebaut.

## 2026-09-20 — Laufschuhe geben 20 % statt 50 % mehr Tempo

Der Nutzer nach dem Playtest über die 50 %: „viel zu krass". Das Grundtempo `SPEED = 8.0`
ist schon hoch, und seit Aufgabe 2 stapelt der Sprint (`SPRINT_MULTIPLIER = 1.4`) obendrauf —
mit Laufschuhen waren das 16,8 Einheiten pro Sekunde, jetzt sind es 13,4.

`speed_multiplier` geht damit von 1,5 auf **1,2**, der Shop-Text von „50%" auf „20%".
Das Grundtempo selbst bleibt unangetastet; darüber wollte der Nutzer erst nach dem nächsten
Spielen entscheiden.

## 2026-09-20 — Kein schwebendes „SHOP"-Schild mehr über dem Häuschen

Der Nutzer will es weg. Das `Label3D` in Schriftgröße 96 über dem Dach war UI im Raum: Es
hat den Laden angeschrieben, statt ihn findbar zu machen — gegen das GDD, in dem Erkunden
der Kern ist. **Das Brettschild an der Bude (`build_shop_sign()`) bleibt**, das ist Teil der
Welt und ausdrücklich in Ordnung.


## 2026-09-19 — Müll entsteht nur noch dadurch, dass Passanten ihn wegwerfen

Der Nutzer hat beim Spielen gemeldet, dass er niemanden wegwerfen sieht und der Müll
„einfach so in der Welt gespawnt" wird. Beides stimmte, und die Ursache war doppelt:

1. `_process()` legte **alle 1,5 Sekunden** ein Stück Müll irgendwo auf der Karte ab, bis 50
   erreicht waren. Dazu 30 beim Start.
2. Der Wurf eines Passanten war an `active_cigarettes < MAX_CIGARETTES` gekoppelt. Weil der
   Auto-Spawner die Welt binnen einer halben Minute ans Limit füllte, **hat nach dem Start
   kein Passant mehr ein einziges Mal geworfen**. Die komplette Inszenierung — Anhalten,
   Wurfgeste, Müll aus Handhöhe, Spruch über dem Kopf — lief praktisch nie.

Die zwei Fehler haben sich gegenseitig versteckt: Müll war da, also fiel nicht auf, dass
niemand warf; und weil niemand warf, fiel nicht auf, woher er kam.

**Entschieden:**

| | |
|---|---|
| Auto-Spawner | **entfernt**, samt `SPAWN_INTERVAL` und `spawn_timer` |
| Grundbestand | **50** Stück beim Start und nach „Neues Spiel" (`INITIAL_LITTER_COUNT`) |
| Obergrenze | 50 → **110** (`MAX_CIGARETTES`) |
| Wurfintervall | 6–15 s → **60–120 s** pro Passant (`NPC_DROP_INTERVAL_MIN/MAX`) |
| Erster Wurf | über 15–120 s gestreut statt 2–10 s |
| Spruch | **immer** in 16 m Hörweite statt in 60 % der Fälle |
| „Neues Spiel" | räumt allen liegenden Müll weg und legt 50 neue aus |

**Warum die Obergrenze mit hoch musste:** Bei 50 Grundbestand und Obergrenze 50 startet die
Welt genau am Limit — und die Passanten wären vom ersten Moment an wieder blockiert, also
derselbe Fehler nochmal. 110 lässt vom Grundbestand aus etwa fünf Minuten Nachschub zu, auch
wenn der Spieler nichts aufsammelt. Die Grenze ist ein **Sicherheitsventil, kein
Normalzustand** — wird sie im Spiel regelmäßig erreicht, ist das Intervall falsch, nicht die
Grenze.

**Warum 60–120 s:** 17 Passanten laufen auf der Karte, das ergibt zusammen etwa **11 Stück
pro Minute**. Vorher waren es bei 6–15 s gut 100 pro Minute — dagegen kommt kein Spieler an.
11 pro Minute ist die Zahl zur Entscheidung „verdreckt wieder, aber langsam": Aufräumen
kommt sichtbar voran, und ein sauberer Ort bleibt eine Sitzung lang sauber.

**Warum der Spruch jetzt immer kommt:** Die 60 % waren gegen Textwände gedacht, als alle
6–15 s jemand warf. Bei einem Wurf pro Minute und Passant muss jeder einzelne ankommen —
sonst bleibt der Zusammenhang „der Müll kommt von denen" unsichtbar, und genau der war das
Problem.

## 2026-09-19 — Zielgruppe ist 16–18+, nicht Kinder

Aus dem Playtest mit dem Bruder. Die kindliche Low-Poly-Optik bleibt, ist aber **kein
Hinweis auf die Zielgruppe** — sie ist der Kontrast, aus dem die Satire lebt.

**Warum:** Umweltverschmutzung als Witz funktioniert erst, wenn das Publikum den Zynismus
als Zynismus liest. Ein Kind liest „Macht doch eh wer weg." als Anleitung, nicht als Spott.
Die harmlose Optik ist dann nicht das Problem, sondern das Mittel: sie macht die Diskrepanz
zwischen Bild und Thema erst sichtbar.

**Folge:** Der Ton darf schärfer sein als die Grafik vermuten lässt — die Wegwerf-Sprüche
sind der Maßstab, nach oben offen. Ausdrücklich **keine** Altersfreigabe: veröffentlicht
wird nichts (GDD, Abschnitt 7), das hier ist eine Gestaltungsvorgabe. Steht jetzt im GDD,
Abschnitt 6.

## 2026-09-19 — „Kein Idle-Game" bleibt, die Idle-Ideen werden umgeformt

Aus dem Playtest kamen zwei Vorschläge: **Mülleimer, die X Müll pro Minute automatisch
sammeln**, und **Leute rekrutieren, die selbst Müll wegbringen**. Beide stehen gegen die
Kernentscheidung vom selben Tag („kein Idle-Game, keine Automatisierung, kein Fortschritt
ohne Anwesenheit"). Der Nutzer hat die Kernentscheidung **bestätigt** und die Ideen
umgeformt statt sie zu verwerfen.

- **Mülleimer** wird ein **Ort**, kein Automat: ein Grund zurückzukehren, und ein sichtbares
  Zeichen, dass eine Zone gekippt ist — wo ein Eimer steht, liegt weniger herum, weil die
  Passanten ihn benutzen.
- **Rekrutierte Leute** räumen nicht für den Spieler ab. Sie sind die **Folge** der
  Sauberkeit: wer eine Zone sauber hat, zieht Leute an, die mitmachen statt wegzuwerfen.

**Warum nicht gekippt:** Automatisches Sammeln nimmt dem Laufen die Aufgabe, und Laufen ist
der Kern (GDD, Abschnitt 1). Eine Einkommensrate pro Minute belohnt Warten statt Neugier —
danach müssten auch die Shop-Upgrades neu gedacht werden, die laut GDD auf **Reichweite und
Zugang** zahlen. Der Bruch wäre größer als der Gewinn.

**Beide Ideen zahlen umgeformt auf Aufgabe 3 ein** („Sauberkeit verändert die Welt") statt
auf eine Wirtschaft. Die ⚠️-Markierung am Mülleimer-Eintrag in
[TASKS.md](TASKS.md) ist damit aufgelöst.

## 2026-09-19 — Gewalt gegen Umweltverschmutzer ist geparkt, nicht verworfen

Playtest-Idee: Umweltverschmutzer verprügeln, ein Schlägertrupp als Ventil, wenn Passanten
dumme Sprüche machen. Entscheidung: **parken** — die Idee bleibt notiert, gebaut wird
nichts.

**Warum nicht jetzt:** Das GDD trägt die Satire über Kommentare, nicht über Handlung. Ein
Kampfsystem ist ein eigenes System (Treffererkennung, NPC-Reaktionen, Folgen für die Welt)
und würde die vier nächsten Aufgaben nach hinten schieben. Es verschiebt außerdem den Ton
spürbar — das ist eine GDD-Entscheidung, keine Nebenbei-Funktion.

**Warum nicht verworfen:** Der zynische Humor ist ausdrücklich erlaubt, und die Idee passt
zur Zielgruppe (siehe oben). Die Charaktermodelle könnten es sogar schon:
`attack-melee-right/left` und `attack-kick-right/left` liegen unter den 32 Animationen.

## 2026-09-19 — Alles Ungenutzte ist aus dem Projekt raus (105 MB)

Auf ausdrückliche Anweisung des Nutzers: „alles ungenutzte raus".

| Weg | Umfang |
|---|---|
| `addons/sky_3d/` | 12 MB, 43 Dateien |
| `addons/terrain_3d/` | 56 MB |
| `demo/` | 25 MB, 94 Dateien — die Fremd-Demo des terrain_3d-Addons |
| `scenes/sky3d.tscn`, `scenes/terrain.tscn` | die zweite hing an `demo/data/assets.tres` |
| fünf `pack.zip` in den Kenney-Ordnern | 12 MB |
| `project.godot`, `editor_plugins` | nur noch `godot_ai` |

**Warum:** `sky_3d` hat durch die Entscheidung „feste Tageszeit" (GDD, Abschnitt 6) keinen
Zweck mehr. `terrain_3d` war nie in Gebrauch — der Boden ist eine Box, die Hügel sind
prozedurale Meshes. Die Demo gehörte dem Addon und war reines Beiwerk (Teekannen, Kristalle,
Suzanne-Köpfe). Die Archive lagen entpackt daneben.

**Vorher geprüft, damit nichts hängen bleibt:** `grep` über `scripts/*.gd`, `main.tscn`,
`player.tscn`, `cigarette.tscn` und `project.godot` fand **keinen einzigen** Verweis auf
sky, terrain oder `res://demo`. Jedes Kenney-Pack hat seine `License.txt` ausgepackt daneben
— die Lizenzlage bleibt dokumentiert, siehe [ASSETS.md](ASSETS.md). Aus den Archiven gehen
nur FBX-Dubletten der bereits vorhandenen GLB-Modelle verloren.

**Verworfen:** `terrain_3d` behalten, weil eines der vier geplanten Gebiete
„Höhenunterschiede mit Aussicht" bieten soll. Der Nutzer hat sich dagegen entschieden; wenn
das Gebiet kommt, wird das Addon neu installiert und dann neu bewertet — Godot-Addons ändern
sich zwischen Versionen ohnehin.

**Bleibt: `addons/godot_ai/`** (2,3 MB). Nicht ungenutzt — es läuft als Autoload
(`_mcp_game_helper`) und meldet sich in jedem Headless-Lauf.

**Was das nicht tut:** Die Git-Historie schrumpft nicht. `.git` bleibt bei etwa 75 MB, weil
die Dateien in alten Commits liegen; wer klont, zieht sie weiter mit. Umschreiben würde alle
bereits gepushten Branches ungültig machen und ist den Aufwand nicht wert.

**Nebenbefund:** Terrain3D ist eine GDExtension und war in `.godot/extension_list.cfg`
registriert. Diese Cache-Datei ist nicht versioniert, verursachte lokal aber drei Ladefehler
beim Start. Gelöscht, Godot legt sie neu an. Wer nach einem Addon-Ausbau Ladefehler sieht:
dort zuerst schauen.

## 2026-09-19 — Sauberkeit: pro Zone, langsame Verdreckung, viele kleine Stufen

Die drei Fragen, die Aufgabe 3 („Sauberkeit verändert die Welt") blockiert haben, sind
entschieden. Sie hängen zusammen und stehen deshalb in einem Eintrag.

**Sauberkeit wird pro Zone gerechnet, nicht global.** Jede Zone (Hof, Dorf, Fuchs-Zone,
Einsiedlerhütte, Hügel) hat ihren eigenen Wert.

*Warum:* Das GDD will, dass ein Ort sich **„gemacht" anfühlt** (Abschnitt 3). Ein globaler
Wert lässt den Wald aufblühen, weil man den Hof aufgeräumt hat — dann ist kein Ort
persönlich verdient, und die Belohnung für Erkunden zerfällt. Verworfen: ein Mischmodell,
bei dem die Summe aller Zonen zusätzlich Großes freischaltet. Nicht weil es schlecht wäre,
sondern weil zwei Fortschrittsachsen für eine Machbarkeitsstudie zu viel sind; als
Erweiterung bleibt es möglich.

**Ein aufgeräumtes Gebiet verdreckt wieder, aber langsam.** Passanten werfen weiter,
deutlich langsamer als der Spieler aufräumt — über eine Sitzung bleibt sauber sauber.

*Warum:* „Die hören einfach nicht auf" ist der Kern des Witzes, und eine Welt, die sich nie
zurückverändert, wirkt wie ein abgehakter Fortschrittsbalken. Volles Tempo wäre dagegen
Sisyphos: man kommt zurück und alles ist wieder zugemüllt. Die Langsamkeit ist der
Kompromiss, und sie ist eine Zahl — nach dem ersten Spielen nachstellbar.

**Die Welt reagiert in vielen kleinen Stufen**, etwa alle 10 % Sauberkeit rastet sichtbar
etwas ein: ein Grasbüschel grüner, ein Tier lässt einen spürbar näher.

*Warum:* Die Rückmeldung muss ankommen, **während** der Spieler noch da ist. Wenige große
Schwellen (33/66/100 %) machen starke Momente, lassen aber das Sammeln dazwischen
wirkungslos wirken — und genau das Sammeln ist die Tätigkeit. Ein fließender Übergang wäre
zu leise, um bemerkt zu werden. Ausdrücklich keine Prozentanzeige: die Stufen sollen an der
Welt ablesbar sein, nicht an einem Balken (GDD, Abschnitt 6).

**Noch offen und bewusst nicht mitentschieden:** wie stark sich Tierverhalten ändern darf —
nur zutraulicher, oder tauchen wirklich neue Arten auf. Das gehört zur Umsetzung von
Aufgabe 3 und braucht vorher niemandes Erlaubnis.

## 2026-09-19 — Ducken kostet Tempo, Sprint kostet Ausdauer

Offene Frage aus dem GDD (Abschnitt 5, „Kostet Ducken Tempo?") entschieden: **ja, deutlich.**

**Werte (`player.gd`):**
- Sprint: Faktor **1,4** (`SPRINT_MULTIPLIER`), **eigene** Konstante statt `speed_multiplier`
  zu überschreiben — der gehört den Laufschuhen (`main.gd` setzt dort 1,5). Beide stapeln
  sich multiplikativ: Endtempo = `SPEED * speed_multiplier * sprint * duck`.
- Ducken: Faktor **0,45** (`CROUCH_MULTIPLIER`).
- Ausdauer: Vorrat **8 s** Sprint, Verbrauch 1,0/s nur beim tatsächlichen Sprinten
  (Taste gehalten, Spieler bewegt sich tatsächlich vorwärts), Regeneration 0,6/s, erst
  0,8 s nach dem Ende des Verbrauchs. Bei leerem Vorrat Zwangs-Gehen, Sprint erst wieder
  ab 25 % Ausdauer.
  **Korrektur (Review 2026-09-19):** Ursprünglich stand hier zusätzlich „steht am Boden"
  als Bedingung für den Verbrauch — das war falsch gedacht und ist aufgehoben. Tempo *und*
  Kosten hängen jetzt an genau demselben Zustand, ohne `is_on_floor()`. Ein Sprint, der in
  der Luft gratis ist, macht Springen zum Kosten-Halbierer (Hüpf-Exploit); ein Sprint, der
  in der Luft das Tempo verliert, ließ es beim Sprintsprung mitten in der Flugbahn
  einbrechen und beim Aufsetzen zurückschnappen (dazu flackerte `is_on_floor()` an
  Hügelkanten bei Sprinttempo). Wer im Sprung sprintet, behält jetzt das Tempo und zahlt
  weiter dafür. Außerdem war der Verbrauch bis dahin an den **Eingabewunsch** gekoppelt
  (Taste + Richtungstasten), nicht an echte Bewegung — Shift+W gegen eine Wand oder den
  Zaun kostete Ausdauer für 0 m/s Fortschritt. Die Kosten hängen jetzt an der tatsächlichen
  waagerechten Bewegung *nach* `move_and_slide()`; die Tempoberechnung braucht den
  Eingabewunsch weiterhin *davor* (zwei getrennte Signale für denselben Tastendruck, siehe
  Kommentare in `player.gd`).
  **Ebenfalls behoben:** Der Regenerations-Timer (`stamina_regen_delay_timer`) wurde bisher
  aufgefrischt, solange die Taste **gehalten** wurde — bei leerem Vorrat blieb die Taste
  aber gedrückt, der Timer erreichte nie 0, die Regeneration griff nie, das Zwangs-Gehen war
  dauerhaft statt nur bis 25 % Ausdauer wieder da sind. Er wird jetzt nur noch aufgefrischt,
  solange auch tatsächlich verbraucht wird. Bei dauerhaft gehaltener Taste ergibt sich damit
  ein Zyklus (regenerieren bis 25 %, kurz sprinten, wieder gesperrt) statt des Dauerzustands
  0 — sichtbar am HUD-Balken, der dafür jetzt im Zwangs-Gehen rötlich statt blau eingefärbt
  ist (`main.gd`, `STAMINA_BAR_COLOR_*`). Das Stotter-Sprinten, gegen das
  `STAMINA_SPRINT_UNLOCK_RATIO` ursprünglich gebaut ist, flackert **pro Frame**; dieser
  Zyklus läuft über **Sekunden** — zwei unterschiedliche Probleme, beide bewusst gelöst.
- Kapsel geduckt: Höhe 1,4 → 0,9, mit `shape.position.y`-Versatz −0,25 (sonst hebt sich
  die Unterkante an und der Spieler schwebt kurz).
- Kamera geduckt: 0,85 → 0,5, über ~0,15 s gelerpt, in Ego- **und** `V`-Sicht identisch
  umgesetzt (derselbe Höhenunterschied wird von der Third-Person-Kamera abgezogen).
- Ausdauer wird **nicht** gespeichert — sie ist flüchtig und beim Spielstart immer voll.

**Warum Ducken deutlich langsamer statt nur „etwas leiser":** Sobald Tiere ab Aufgabe 3 nur
geduckt näher erreichbar sind (GDD Abschnitt 5, „Ducken trifft auf scheue Tiere"), würde
kostenloses oder kaum spürbares Ducken zum neuen Normalzustand — man würde die Hocke einfach
dauerhaft halten. Erst die spürbare Langsamkeit macht Anschleichen zu einer echten
Entscheidung zwischen schneller und näher heran.

**Warum Shift/Strg gehalten statt umgeschaltet:** Ein Umschalt-Zustand kann einen unter
einem Vorsprung oder in einer Engstelle geduckt festsetzen, wenn man vergisst, die Taste
erneut zu drücken. Gehaltene Tasten geben die Kontrolle sofort zurück, sobald man loslässt.

**Nebenbefund beim Umsetzen:** Unter den 32 Animationen der Charaktermodelle gibt es
`crouch` als Dauerpose, aber **keine eigene Duck-Lauf-Animation** (nachgesehen per
`AnimationPlayer.get_animation_list()`, nicht geraten). `crouch` läuft deshalb auch beim
Vorwärtsducken unverändert weiter — in Third-Person (`V`-Sicht) rutscht der Charakter dabei
sichtbar über den Boden. Laut Auftrag bewusst in Kauf genommen statt eine Animation zu
erfinden, die es nicht gibt.

**Ebenfalls dabei behoben:** Die Sprint-Animation in `player.gd` wählte bisher
`speed_multiplier > 1.2` als Bedingung — mit gekauften Laufschuhen lief sie dadurch
dauerhaft, auch im reinen Schritttempo. Ersetzt durch den tatsächlichen Sprint-Zustand
(Taste + Bewegung + Ausdauer vorhanden).

**Nicht angefasst:** `SPEED = 8.0` bleibt unverändert — der Nutzer will das Grundtempo
erst im Spiel beurteilen, bevor daran gedreht wird.

## 2026-09-19 — Code liegt in einem privaten GitHub-Repo, alte Branches bleiben

Remote `origin` = **https://github.com/devNoobsEXE/that.sucks**, privat, Default-Branch
`main`. Alle fünf damals vorhandenen Branches sind gepusht, nicht nur `main`.

**Warum privat:** Die Machbarkeitsstudie soll nicht öffentlich bewertet werden, solange
das Konzept noch wackelt. Aufdrehen lässt sich später jederzeit, zurücknehmen nicht.

**Warum alle Branches:** Sie sind die einzige Sicherung der Historie. Inhaltlich sind
`feature/wegwerfen-sichtbar`, `konzept/gdd-einseiter`, `refactor/ordner-umbenennen` und
`setup/arbeitsweise` bereits in `main` aufgegangen — gelöscht werden sie trotzdem nicht,
weil sie nichts kosten und der Blick auf einen einzelnen Arbeitsschritt sonst verloren
geht.

**Unverändert:** Push auf Feature-Branches macht jeder Agent selbst, **Merges nach `main`
gibt weiterhin ausschließlich der Nutzer frei** (Arbeitsregel 2). Ein Remote ändert daran
nichts; er macht nur sichtbar, was schon da ist.

**Nebenbefund:** `gh` liegt unter `C:\Program Files\GitHub CLI\gh.exe` und stand beim
Anlegen nicht im PATH der Session. Wer `gh: command not found` sieht, ruft es mit vollem
Pfad auf oder startet die Claude-App neu.

## 2026-09-19 — Das Spiel ist ein Erkundungsspiel, **kein Idle-Game**

Aus dem Konzept-Interview. Kern ist Erkunden und Entdecken; Müllsammeln ist **Währung
für Zugang** zur Welt, kein Selbstzweck. Kein Fortschritt ohne Anwesenheit, keine
Automatisierung, keine exponentielle Kurve. Der Projektname „Idle Cigarette Game" ist
ein Überbleibsel und darf fallen.

**Warum:** Der Reiz soll aus Neugier entstehen, nicht aus steigenden Zahlen. Man läuft
weiter, weil hinter der nächsten Ecke etwas sein könnte.

**Folgen:** Mehrere Backlog-Punkte zahlten auf eine Idle-Wirtschaft ein und sind in
[TASKS.md](TASKS.md) mit ⚠️ markiert (Mülleimer-System, sammelnde Tiere, „mehr
Shop-Wirtschaft"). Upgrades müssen künftig an **Reichweite und Zugang** zahlen, nicht an
Sammelgeschwindigkeit — auch die vier bestehenden sind daran zu messen.

## 2026-09-19 — Projekt heißt „that.sucks", Ordner heißt `game/`

`config/name` in `project.godot` von „Idle Cigarette Game" auf **„that.sucks"** geändert,
der Godot-Projektordner von `idle-game/` auf **`game/`**.

**Warum:** Der alte Name war doppelt falsch. „Idle" stimmt seit dem Konzept-Interview
ausdrücklich nicht mehr (siehe GDD), und „idle-game" als Ordnername hätte jeden neuen
Mitleser in dieselbe falsche Erwartung geschickt. Der Ordner heißt schlicht `game/`, weil
der Repo-Ordner bereits `that.sucks` heißt — ein zweites `that.sucks` darin wäre nur
verwirrend.

**Folgen, die man kennen muss:**
- Godot leitet den Spielstandpfad aus `config/name` ab. Der Spielstand lag unter
  `app_userdata/Idle Cigarette Game/` und wurde nach `app_userdata/that.sucks/` **kopiert**
  (nicht verschoben — der alte Ordner bleibt als Sicherung).
- Der Eintrag im Godot-Projektmanager zeigt auf den alten Pfad und muss einmal entfernt
  und neu importiert werden.
- Historische Einträge weiter unten in dieser Datei und in `EINGRIFFE.md` nennen noch
  `idle-game/`. Das ist Absicht: sie beschreiben, was damals galt.

## 2026-09-19 — Wie die Passanten beim Wegwerfen klingen

Vom Nutzer bestätigt. Der `reviewer` hatte zu Recht angemerkt, dass hier der Tonfall des
Spiels festgelegt wird — das ist Nutzer-Terrain, nicht Agenten-Terrain.

**Richtungsvorgabe des Nutzers: „kann fieser sein."** Der Ton stimmt, die Schärfe darf
nach oben. Neue Sprüche dürfen also deutlich spitzer ausfallen als die ersten zehn —
die bleiben trotzdem drin.

**26 Sprüche in zwei Listen** (`NPC_DROP_LINES`, `NPC_DROP_LINES_CONFRONT` in `main.gd`):
die ersten zehn aus der ersten Runde, 16 spitzere in der zweiten nachgelegt.
Beiläufig, wenn der Spieler nur in der Nähe ist („Macht doch eh wer weg.", „Ist ja Natur,
das verrottet."), direkt an ihn gerichtet, wenn er danebensteht („Du sammelst das doch eh
ein.", „Nicht mein Jahrhundert, nicht mein Problem.").

**Warum so:** Der GDD verlangt trocken-satirisch und die Satire über Kommentare statt über
Textwände. Die Sprüche sind deshalb nicht bösartig, sondern vollkommen selbstverständlich —
das Wegwerfen ist für diese Leute kein Thema, sondern Alltag. Genau daraus entsteht die
Diskrepanz zum Aufwand des Einsammelns. Der Konfrontations-Satz greift zusätzlich die
Generationen-Prämisse aus GDD Abschnitt 3 auf.

**Form:** Label3D über dem Kopf, 16 m Sichtweite, 60 % Wahrscheinlichkeit, 2,4 s sichtbar.
Die Radien und die Wahrscheinlichkeit sind geschätzt und müssen im Playtest nachjustiert
werden — sie steuern, ob das Ganze als trocken oder als aufdringlich ankommt.

**Nebenwirkung, die zu beachten ist:** Damit ist die noch offene Aufgabe „Was haben NPCs
zu sagen?" in ihrer *Darreichungsform* faktisch vorentschieden (Sprechblase im
Vorbeigehen, alle Passanten). Wer dort später etwas anderes will — Dialog auf `F`, nur
einzelne Figuren — muss das hier mitdenken.

## 2026-09-19 — Erfolgsmaßstab: „Es macht Spaß zu erkunden"

Die Studie gilt als gelungen, wenn jemand 20 Minuten herumläuft und danach weiterlaufen
will.

**Warum:** Gibt einen Maßstab, an dem sich jede Aufgabe messen lässt — *macht das
Erkunden dadurch besser?* Wenn die Antwort „nein, aber es ist mehr Inhalt" lautet, ist
sie nicht dran.

**Nicht Teil der Studie:** Multiplayer, Veröffentlichung, alle vier Nachbargebiete
(eines exemplarisch genügt), Vertonung und Musik.

## 2026-09-19 — Reihenfolge der nächsten vier Aufgaben

Wegwerfen sichtbar machen → Sprint/Ausdauer/Ducken → Sauberkeit verändert die Welt →
Kippen-Händler.

**Warum:** Erst das, was man *fühlt*, dann das, was die Welt *verändert*. Die beiden
ersten sind klein und wirken sofort; Ducken bereitet außerdem das Anschleichen an Tiere
vor, das in Aufgabe 3 gebraucht wird.

## 2026-09-19 — Ego-Perspektive bleibt Standard, feste Tageszeit

Third-Person bleibt per `V` verfügbar. Kein Tag/Nacht-Zyklus.

**Warum:** Ego ist näher dran am Boden und am Müll. Die feste Tageszeit spart Aufwand und
Folgefragen (Sichtbarkeit nachts, schlafende Tiere) — und macht das installierte Addon
`sky_3d` überflüssig.

**Bewegung:** Sprint mit Ausdauer und Ducken kommen dazu. **Ausdrücklich nicht** Klettern
und Schwimmen — die Welt wird über Wege und bezahlte Zugänge erschlossen, nicht über
Bewegungsfähigkeiten.

## 2026-09-19 — Grafikstil bleibt vorerst offen

Für die Studie wird genommen, was da ist (Kenney-Low-Poly). Der endgültige Look wird
später entschieden.

**How to apply:** Weiter im vorhandenen Stil arbeiten, damit nichts herausfällt — aber
**keine Grundsatzentscheidung über den Look treffen** und keine Assets beschaffen, die
eine Richtung festlegen würden.

## 2026-09-19 — Ton: trocken-satirisch

Das Thema Zigarettenkippen wird augenzwinkernd ernst genommen. Der Witz entsteht aus der
Diskrepanz zwischen der Beiläufigkeit des Wegwerfens und dem Aufwand des Einsammelns.

**Warum:** Gibt dem Sammeln eine Haltung, ohne belehrend zu werden. **Verworfen:** rein
gemütlich-freundlich (zu beliebig) und neutral-mechanisch (passt nicht zum Erkundungskern).

**Folge:** Humor ist eine **eigenständige Belohnung** fürs Erkunden, kein Beiwerk — und
er soll über NPC-Kommentare laufen, nicht über Textwände. Dafür gibt es bisher nichts.

## 2026-09-19 — Sitzungslänge 20–30 Minuten, offenes Ende

Kein Abschluss, kein „durchgespielt". Man hört auf, wenn man genug gesehen hat.

**Warum:** Passt zum Erkundungskern. **Verworfen:** „bis alles gefunden ist" — eine
endliche Welt, die irgendwann durch ist, hätte Druck erzeugt, den das Spiel nicht will.

## 2026-09-19 — Arbeitsweise: Nutzer entscheidet, Agenten setzen um

Der Nutzer liefert Ideen und Entscheidungen, Agenten implementieren. Dazu vier
spezialisierte Subagenten (`umsetzer`, `reviewer`, `playtest`, `asset`) mit jeweils
eng zugeschnittenen Rechten.

**Warum:** Machbarkeitsstudie mit hohem Tempo. Ohne klare Rollentrennung erweitern
Agenten den Auftrag eigenmächtig und bauen Dinge um, die bereits durchdacht waren.

## 2026-09-19 — Ein Branch pro Aufgabe, nie direkt auf `main`

Merges gibt ausschließlich der Nutzer frei.

**Warum:** Vor heute gab es überhaupt keine Versionskontrolle — jede Änderung war
unwiderruflich. Der Branch-Workflow macht jede Agenten-Änderung einzeln prüf- und
verwerfbar, bevor sie den funktionierenden Stand berührt.

## 2026-09-19 — Tag `prototyp-v1` als Rückfallpunkt

Erster Commit hält den Prototyp unverändert fest, ohne eine Zeile Code anzufassen.

**Warum:** Ein garantiert funktionierender Zustand, zu dem man jederzeit zurückkann.
Bewusst ohne Aufräumarbeiten, damit der Tag wirklich den Stand abbildet, den der
Nutzer kennt und getestet hat.

## 2026-09-19 — Repo-Wurzel ist `that.sucks/`, nicht `idle-game/`

**Warum:** `.claude/` und `EXPORT/` liegen ebenfalls dort und gehören zum Projekt.
Ein Repo nur um das Godot-Projekt hätte Agentenkonfiguration und Dokumentation
außerhalb der Versionierung gelassen.

## 2026-09-19 — `EXPORT/` wird nicht versioniert

**Warum:** 158 MB Build-Artefakte (`.exe`, `.pck`), jederzeit aus dem Quellstand neu
erzeugbar, und sie würden mit jedem Export weiter wachsen.

## 2026-09-19 — `.import`-Dateien werden mitcommittet

Abweichend von der verbreiteten Godot-Empfehlung, die sie ignoriert (1286 Dateien).

**Warum:** Nutzervorgabe. Ein frischer Clone öffnet damit die Assets ohne kompletten
Reimport. `.godot/` (der eigentliche Cache) bleibt dagegen ignoriert.

## 2026-09-19 — Git verändert keine Zeilenenden

`core.autocrlf = false` plus `.gitattributes` mit `* -text`.

**Warum:** Godot-Editor und Engine schreiben `.tscn`, `.import` und `project.godot`
selbst. Würde Git die Zeilenenden umschreiben, wiche der Arbeitsstand dauernd vom
Index ab und Diffs wären unbrauchbar.

## 2026-09-19 — Playtesting im Mitschau-Modus

Der Nutzer spielt, der Agent wertet aus (Aufnahme oder Beobachtung), statt dass ein
Agent das Spiel selbst „durchspielt".

**Warum:** Nutzervorschlag („Kann nicht ich das spielen und er schaut zu?"). Deckt sich
mit dem, was ohnehin schon funktioniert hat: die bisher ergiebigsten Fehlerfunde kamen
aus aufgenommenen Spielsitzungen samt gesprochenem Kommentar. Ein Agent, der selbst
spielt, sieht nicht, was sich *falsch anfühlt*.

**Verworfen:** Vollautomatisches Playtesting über die `godot_ai`-MCP-Brücke — technisch
vorhanden, aber nicht eingerichtet, und es beantwortet die eigentlich interessante Frage
nicht. Bleibt als spätere Ausbaustufe.

## 2026-09-19 — `docs/TASKS.md` ersetzt `idle-game/TODO.md`

Die alte Datei wurde migriert und entfernt.

**Warum:** Zwei Aufgabenlisten driften garantiert auseinander. Die alte Datei vermischte
außerdem Backlog, offene Entscheidungen, ungeprüfte Vermutungen und behobene Bugs — das
liegt jetzt getrennt in TASKS.md, DECISIONS.md und den Fallstricken der CLAUDE.md.

---

# Nachträglich erfasst

Die folgenden Entscheidungen wurden **vor** Einführung dieses Dokuments getroffen und am
2026-09-19 aus Code und der alten `TODO.md` rekonstruiert. Datum und Wortlaut der
Begründung sind daher nicht verbürgt — die Sache selbst schon, sie steckt im Code.

## Die Welt wird prozedural im Code gebaut, nicht in Szenen

`main.gd` erzeugt Boden, Wege, Gebäude, Zaun, Bäume, Tiere und UI zur Laufzeit. Die drei
`.tscn`-Dateien sind fast leere Hüllen (202–450 Byte).

**Warum (rekonstruiert):** Ein Agent kann Code zuverlässig ändern, `.tscn`-Dateien nicht —
die sind ein Binärformat in Textkleidung mit internen Referenzen. Prozedural gebaute Welt
heißt: jede Änderung ist ein normales Code-Diff und damit review- und rückrollbar.

## Maße werden aus den GLB-Dateien gemessen, nicht geschätzt

Zaunpfosten-Versatz, Tierhöhen, Modell-Ursprünge stammen aus dem Ausmessen der
Vertexdaten.

**Warum (rekonstruiert):** Geschätzte Werte haben mehrfach zu schwebenden Tieren,
klaffenden Zäunen und schwebenden Schildern geführt. Messen kostet einmal Zeit und
beendet die Rateschleife.

## Feedback kommt aus aufgenommenen Spielsitzungen mit Kommentar

Mehrere Bugrunden entstanden aus Video **samt Ton** („per Video-TRANSKRIPT bestätigt").

**Warum (rekonstruiert):** Der gesprochene Kommentar enthielt Befunde, die im Bild allein
nicht zu sehen waren. Das ist die Grundlage für den heutigen `playtest`-Agenten.

## Renderer bleibt `gl_compatibility`

**Warum (rekonstruiert):** Läuft überall. Erzwingt aber Rücksichten — etwa das explizit
gesetzte Ambient-Licht, siehe Fallstricke in der [CLAUDE.md](../CLAUDE.md).

## `main.gd` bleibt eine große Datei

Rund 2500 Zeilen, nicht aufgeteilt.

**Warum (rekonstruiert):** Alles Weltbauende liegt zusammen und teilt sich Konstanten
und Belegungslisten (`occupied_positions`). Eine Aufteilung wäre eigene Arbeit mit
eigenem Risiko und war nie das Ziel der Machbarkeitsstudie.

## Sounds: Busse zur Laufzeit, Shop-Musik ab 7 m (2026-10-04)

- Drei Busse „Music", „SFX", „Ambient" entstehen in `setup_sounds()` per AudioServer, nicht in
  einem Bus-Layout-`.tres` (kein Handeditieren). Regler 0..1 im Spielstand (`volume_music` usw.),
  fehlende Schlüssel = 1,0. Grundpegel: Musik -16 dB, Ambiente -14 dB, Effekte 0 dB.
- Shop-Musik beginnt bei 7 m (Austritt 9 m) statt der vorgeschlagenen ~12 m: der Spawn liegt
  8,5 m vom Marktstand, bei 12 m startete das Spiel mit der Shop-Musik.
- Beide Musikstücke laufen dauerhaft, nur die Lautstärken werden gegeneinander geblendet.
- Die synthetischen Töne (`create_*_sound`, Phasen-Aufsummierung für die Sweeps) sind entfernt.

## Müll aus echten Müll-Modellen, Shop-Deko ausgedünnt (2026-10-04)

- Apfel, Banane und Burger fliegen aus `LITTER_TYPES`, ebenso Brot/Apfel/Burger als Deko vor dem
  Tresen. Eine Bananenschale gibt es im Food Kit nicht - laut Nutzer dann eben weglassen.
- Neu: zerdrückte Dose, Riegelpapier, Schokopapier, leere Pommestüte, flache Tüte (alle Food Kit,
  direkt aus `assets/kenney_food_kit/` geladen, keine Kopien). Bewusst NICHT genommen: Pizzakarton
  (0,94 x 0,88 m, größer als alles andere am Boden), Styropor (1,28 m lang), halbe Früchte
  (lesen sich als Essen, nicht als Müll), Kaffeebecher und offene Dose (könnten als Ware
  durchgehen).
- Werte: Das Gesamtgewicht der Nicht-Kippen bleibt 25 (Kippe 70) und der Durchschnittswert 3,6
  wie vorher (Obst 3 x 20, Burger 6 x 5). Dose 3/8, Riegelpapier 3/6, Schokopapier 3/5,
  Pommestüte 5/4, Tüte 6/2 - das Größte und Seltenste ist am meisten wert, wie beim Burger.
- `item_scale`: 1,3 bis 1,4 für die kleinen Teile (ergibt 0,3 bis 0,4 m, Kippe 0,34 m), die Tüte
  0,8 (0,52 m breit). Die Aufsammel-Box hängt unverändert an `item_scale` und ist dadurch
  großzügig.
- Fässer: Zylinderkollision (Radius 0,38, Höhe 0,68 in Modell-Einheiten, gemessen) als
  StaticBody3D am Fass; `BARREL_BLOCK_RADIUS` bleibt für die Passanten.

## 2026-10-04 (Abend) — Sperrzone um den Shop für Passanten und Müll
- Passanten laufen nicht ins Rondell (Radius 4,5 m), dort liegt und fällt auch kein Müll. Grund:
  Passanten haben kein Pathfinding, nur Kräfte; eine Route, die frontal auf ein Fass zeigt,
  hängt fest. Die Zone behebt die Ursache statt die Kraft zu verstärken (6.0 aus dem Vorgänger
  zurück auf 2.0, damit nichts anderes ruppiger wird).
- Billigste Lösung: Route 0 endet am Rondell statt am Süd-Punkt. Eimer im Platz bleiben
  aufstellbar, Passanten ignorieren sie nur (`pick_bucket_for_drop()`).

## 2026-10-04 (Abend) — Dorf aus dem Fantasy Town Kit
Anlass: Playtest-Befunde zu den Gerüst-Hütten (zusammengeschustert, keine Tür, offene Fenster,
zweistöckig, zu weit auseinander, nicht am Weg) und die Freigabe des Nutzers, alles durch Häuser
aus dem Kit zu ersetzen. `feature/huetten-waende` (Mini-Market-Box-Wände) ist verworfen.
- **Maße (GLB-Vertexdaten, Transformkette mitgerechnet):** Jedes Wandteil belegt eine Zelle
  (x/z -0,5...0,5, Höhe 0...1,0), Wand 0,1 dick am +x-Rand = Außenseite. Türloch 0,4 breit und
  0,75 hoch, Türblatt = eigener Node `door` mit Drehpunkt an der Türkante. `wall-corner` ist ein
  L (+x- und +z-Wand mit drei Eckpfosten). `roof.glb` ist ein einseitiges Schrägstück (Oberkante
  0,626 am +x-Rand, 1 Zelle), `roof-gable` hat einen First pro Zelle und taugt nur für Häuser
  mit EINER Zelle Tiefe. `planks` 1 x 1 x 0,06.
- **Maßstab 2,6** (= `SHOP_SCALE`): Zelle und Geschoss 2,6 m, Tür 1,95 x 1,04 m. Die Kapsel ist
  1,4 x 0,64 m, die Figur 1,4 m hoch. 2,4 wäre auch gegangen (Tür 1,8 m); 2,6 hält Haus und
  Shop gleich hoch und liegt im gewünschten Bereich 2,5-3 m.
- **Alle Häuser 2 Zellen tief, 2-4 Zellen breit** (`HOUSE_DEPTH_CELLS`). Grund: Das Dach besteht
  aus zwei `roof`-Schrägstücken Rücken an Rücken (Firststück gibt es nicht); bei Tiefe 3 hätte
  das Dach zwei Firste oder ein Loch. Das heißt: **keine 2 x 2-Zellen-Häuser mit Tür im
  Mittelstück** - die Einsiedlerhütte ist 2 x 2 und hat die Tür in einer Eckzelle (Türteil
  plus eine einfache Wand rechtwinklig dazu; die Wandenden überlappen am Eckpfosten, beides
  gleiche Farbe, kein sichtbares Flackern). Dorf: 3 breit (6 Häuser) und 4 breit (1 Haus).
- **Tür:** Das Türblatt ist um 90 Grad nach außen aufgeschwenkt und hat **keine Kollision**. Grund:
  Ein geschlossenes Blatt würde den Eingang versperren, ein offenes Blatt mit Kollision ragt
  einen Meter nach draußen und ist an der Türkante eine Stolperkante für die Kapsel. Die Wand
  mit dem Türloch hat Trimesh-Kollision; per Skript geprüft: Kapsel (r 0,32, h 1,4) geht in
  0,4-m-Schritten glatt durch, an der Fensterzelle ist sie blockiert.
- **Boden:** `planks` ohne Kollision, Oberkante 3 cm über dem Gelände (wie die Wegkacheln). Eine
  echte 15-cm-Stufe an der Schwelle wäre eine Kante, an der die Kapsel hängen bleibt.
- **Dach ohne Kollision**, wie vorher; Höhe fest = Wandhöhe.
- **Sperrflächen:** `occupied_positions` kennt nur Kreise, ein Haus ist ein Rechteck. Je Zelle
  ein Kreis: Laufhindernis = halbe Zellendiagonale + 0,35 m (2,19 m), Platzierungssperre =
  halbe Diagonale + 2 m. Dadurch halten Passanten, Tiere, Müll und Eimer etwa 0,9 m Abstand
  von der Wand. `building_block_radius()` gilt nur noch für den Shop. Die Plattform-Konstanten
  sind entfernt; `BUILDING_STRUCTURE_MODEL`/`BUILDING_ROOF_MODEL` bleiben (Shop).
- **Layout:** Hausfront `HOUSE_SETBACK` = 4 m von der Straßenmitte (Wegkachel 3 m breit, 2,5 m
  Rasen davor). Das Haus wird so verschoben, dass seine TÜRZELLE auf dem Fußpunkt liegt. Die
  Straßen im Dorf und am Hof sind jetzt **gerade** (`add_organic_path(..., wobble_scale 0.0)`) -
  eine gewackelte Straße würde 4 m neben einem Haus zufällig durch dieses laufen. Anschluss-
  wege wackeln weiter. Hofstraße von 12 auf 16 m verlängert ((-24,34) -> (-24,38)), weil der
  Ring-Weg sonst die Südostecke des Osthauses streifte. Per Skript über 12 Würfe geprüft:
  alle Häuser mindestens 3,0 m Rand-zu-Rand von jedem Weg (außer dem eigenen Stichweg), nie
  auf einem Hügel, 2,1 m Lücke zwischen Nachbarhäusern.
- **Stichwege:** je Haus ein Segment von der Straße bis 0,6 m vor die Schwelle, Kacheln 2,0 m
  statt 3,0 m (`add_path_segment(..., tile_scale)`). Keine `walking_routes` - Passanten laufen
  nicht in Sackgassen. Sie stehen in `path_segments`, also sperren sie Bäume (5 m) und können
  Müll aufnehmen.
- **Stein und Holz:** Haupt-Material (Ecken, Front, Seiten) und Zweit-Material (Rückwand) je
  Haus, abwechselnd. Bewusst keine Wandmischung innerhalb einer Fassade.
- **Einsiedlerhütte:** gleicher Baukasten, 2 x 2, ohne Weg; Tür Richtung Kartenmitte (-45 Grad).
  Bleibt wie bisher ohne Weganschluss, auch wenn der Nutzer „Stichweg bis zur Tür" für das
  Dorf wollte - zur Einsiedlerhütte gehört der fehlende Weg. Frage an den Nutzer im Bericht.
- **Müll/Büschel in Wänden:** neuer Helfer `is_inside_obstacle()` (gleiche Liste und gleicher
  Radius wie die Ausweichkraft). Er gilt für Zufallsmüll und für die Wegrand-Büschel, die sonst
  durch Wände ragten (Stichwege enden an Wänden). Dazu 6 Versuche je Haus für Büschel an den
  Seiten und hinten („verwunschener").
- **Begleittiere** (Bello, Minka) starten im Vorgarten des ersten Hofhauses statt in der
  Hausmitte (dort steht jetzt ein Gebäude).
- **Gespeicherte Mülleimer:** `restore_saved_buckets()` stellt sie wie bisher ungeprüft zurück.
  Nach dem Umbau kann ein alter Eimer an einer Stelle stehen, die jetzt ein Haus ist. Nicht
  gelöst, weil er (wie bei Bäumen) ungeprüft bleibt und der Fall nur für Spielstände mit Eimern
  im Dorfgebiet auftritt; Entscheidung beim Nutzer (Eimer ins Inventar zurück oder zur
  nächsten freien Stelle schieben).

## 2026-10-04 (spät) — Dorf: Vielfalt, Obergeschosse, Bodenfix
Anlass: Playtest des Nutzers („Durch die Bodendielen sieht man das Gras durch. Das Dorf ist süß.
Vielleicht kann man die Häuser unterschiedlicher gestalten. Wie ist es mit einem weiteren
Stockwerk auf manche Häuser?").
- **Boden:** `planks.glb` besteht aus Brettern mit Fugen (Oberseiten 0,06/0,03/0,0 über dem
  Ursprung). Der Boden saß mit dem Maßstab 2,6 so tief, dass bis auf das höchste Brett alles unter
  dem Gelände lag. Jetzt: Modell nur in der Fläche skaliert (Dicke 1:1, höchstes Brett +3 cm) und
  darunter eine geschlossene Platte (0,98 Zelle, 5 cm dick, braun) - die Platte füllt die Fugen,
  ihre Oberkante (+2,5 cm) liegt unter dem niedrigsten sichtbaren Brett.
- **Vielfalt von Hand statt gewürfelt:** `house_on_street(..., style)` bekommt je Haus ein
  Dictionary. Gewürfelt wäre das Dorf bei jedem Start ein anderes; der Nutzer soll „sein" Dorf
  wiedererkennen (gleiche Linie wie die geraden Straßen). Kosten: neue Häuser brauchen einen
  Eintrag, sonst sind sie glatt.
- **Eckzellen:** Wo eine Eckzelle ein Fenster/Detail an einer Kante tragen soll, wird das fertige
  `wall-corner` durch zwei Wände plus `wall-corner-detail` (Eckpfosten, gleiche Maße wie am L-Teil)
  ersetzt - sonst hätte ein 3 breites Haus an der Front nie ein Fenster neben der Tür. Der Pfosten
  ist an Holzhäusern aus Stein (es gibt kein Holz-Gegenstück): optisch ungeprüft.
- **Breiten:** zwei Häuser (Dorf West, Dorf Nord 2) sind jetzt 2 breit statt 3, Tür in der
  Eckzelle (wie die Einsiedlerhütte). Ihre Fläche liegt komplett innerhalb der alten 3er-Fläche
  (Türzelle bleibt auf dem Fußpunkt), also werden Lücken zu Nachbarn und Wegen nur größer. Kein
  Haus wurde breiter. Das mildert die Scheunen-Wirkung (Frage des Vorgängers) etwas, beantwortet
  sie nicht.
- **Zweistöckig:** Hof West (4 breit), Dorf Südwest (3 breit) und Dorf Nordost (3 breit). Wände
  einfach darüber gestapelt (Geschosshöhe 2,6 = eine Zelle, GEMESSEN). **Zwischendecke: ja** -
  geschlossene Platte (0,96 Zelle, 6 cm), damit man von unten durch Fenster nicht ins offene
  Dachgeschoss sieht. Keine Treppe, innen nicht begehbar. **Obergeschoss ohne Kollision** (niemand
  kommt hin; die Wände des Erdgeschosses reichen schon bis 2,6 m). Im Obergeschoss wird die Tür
  zum Fenster. Dach 2,6 m höher; Dachfenster/Kamin rechnen mit der Geschosszahl.
- **Dach:** flach (`roof`) oder steil (`roof-high`), Gaubenvariante (`roof-window`) nur in
  Mittelspalten (die Endstücke mit Zierleiste haben keine). Der Kamin steht auf der Rückseite;
  Höhe in geschlossener Form so gerechnet, dass er 0,2 Zellen über den First ragt und unten 0,1
  im Dach steckt.
- **Nicht benutzt:** `overhang` (liegt gemessen INNEN an der Wand, x 0,14...0,425, ist also kein
  Vordach), Balkon und Treppe (Treppe würde eine Kollisionsstufe vor die Tür setzen; Balkon
  bräuchte begehbares Obergeschoss), `roof-point` (Pyramide für ein Haus mit einer Zelle).
- **Zuschnitt je Haus** (Reihenfolge wie `house_data`): Hof West: 4 breit, 2 Geschosse, flaches
  Dach mit 2 Gauben, Kamin, Laterne, Läden/Glas; Hof Ost: 3 breit, steiles Dach, Kamin, rote und
  grüne Banner; Dorf West: 2 breit, rundes Fenster, Laterne, Seitenfenster; Dorf Südwest: 2
  Geschosse, Läden oben, Gaube, Kamin; Dorf Nord 1: kleine Fenster, Gaube, Kamin, Laterne, Kreuz-
  Detail hinten; Dorf Nord 2: 2 breit, steiles Dach, Läden, waagerechte Details hinten, Kamin;
  Dorf Nordost: 2 Geschosse, Läden, Diagonal-Detail hinten, Holz/Holz, Kamin; Einsiedlerhütte:
  2 breit, steiles Dach, Kamin, Läden, Laterne.

## 2026-10-06 — Shop: Dach eine Stufe tiefer, Schild als Hängeschild mit Bannern

Nutzer nach dem Playtest: Dach vom Shop "eins runtersetzen", Schild "sieht scheiße aus".
- **Dach:** `building-roof.glb` hat unten einen eigenen 0,55 hohen Pfostenunterbau (gemessen,
  Traufe erst ab y = 0,60). Das Dach stand mit Versatz `STRUCTURE_HEIGHT` und damit ein
  Zwischengeschoss (1,4 m) zu hoch. Jetzt Versatz `STRUCTURE_HEIGHT - 0.55`: Traufe sitzt auf
  dem Gerüst. Kollision und Sperrzone unverändert.
- **Schild:** dunkel gerahmtes Brett an zwei Stangen von der Traufe (vorher schwebte es 0,5 m
  vor den Pfosten), Schrift "SHOP" dunkel mit hellem Umriss auf Vorder- und Rückseite (kein
  Emoji mehr), dazu zwei `banner-red` aus dem Fantasy Town Kit links und rechts.
- Alternativen für den Nutzer: grüne Banner (`banner-green`), nur Brett ohne Banner, Markise vom
  `stall`, Schild auf eigenen `pillar-wood`-Pfosten vor dem Stand.

## 2026-10-06 — Dorf: Grundstruktur der Häuser neu geprüft, Schweinegehege am Haus
Anlass: Playtest des Nutzers („Die Häuser sehen auf jeden Fall viel besser aus" — aber Gras in der
Mitte des Bodens, Planken außen sichtbar, Pfosten nur an einer Seite der Ecke, bei Zweistöckern
durchschaubar, Fensterläden nach innen, kleine Fenster mal ja, mal nein). Statt zu flicken wurde
das Kit systematisch gemessen und jedes Haus per Strahltest (Raycasts aus 36 Richtungen, mehreren
Höhen, auch Obergeschoss) und Testkamera-Bildern geprüft. Das Zusammensetzen selbst war richtig
(Zelle 1 x 1 x 1, Wand am +x-Rand, Geschosse 2,6 m übereinander, gemessen); kaputt waren Einzelheiten.
- **Ursachen und Lösungen:**
  - *Läden innen:* `wall-window-shutters` (Stein) trägt die offenen Läden auf der -x-Seite des
    Stücks (x 0,325...0,4) und die Wand sitzt am +x-Rand = außen. Das Kit meint das so (nach innen
    geöffnete Läden), uns gefällt es nicht. Stück um 180 Grad drehen und 0,9 Zellen nach außen setzen,
    dann liegt die Wand wieder auf 0,4...0,5 und die Läden stehen davor. Das Läden-Stück ist
    links-rechts symmetrisch, die Spiegelung ist unsichtbar. Alle anderen Fensterstücke sind
    symmetrisch (Holz rund/klein 0,35...0,55) oder innerhalb der Wandstärke. Die Läden haben jetzt
    (wie vorher innen) Kollision; sie stehen 0,2 m ab.
  - *Eckpfosten:* Das Eckstück hat nur Holzenden, der Steinpfosten `wall-corner-detail` kam nur an
    Ecken mit Fenster/Detail. Jetzt an jeder Ecke (Holzhäuser tragen ihn weiter in Steingrau, es gibt
    kein Holz-Gegenstück; optisch ungeprüft).
  - *Durchblick:* Wandstücke sind dicht (Strahltest), aber gegenüberliegende Öffnungen lassen
    Strahlen durch das leere Haus. **Dunkler Kern** (sehr dunkles Braun, beidseitig sichtbar): hintere
    Zellenreihe im Erdgeschoss (mit Kollision) und beide Reihen aller Obergeschosse (ohne Kollision).
    Der Vorraum der vorderen Reihe bleibt begehbar, weil der Nutzer am 2026-10-04 die Tür als
    durchgehbar abgenommen hat; dort liegen Öffnungen nur in der Fassade, also keine Gegenüberliegende.
    Außerdem eine Decke unter dem Dach bei jedem Haus (das Dach ist von unten einseitig, also
    unsichtbar). **Folge:** Man kommt 2,6 m ins Haus und steht vor einer dunklen Wand; der Raum
    dahinter ist nicht begehbar. Alternative wäre ein völlig geschlossenes Haus (Tür nur Nische) -
    Entscheidung beim Nutzer, falls der Vorraum stört. Ergebnis des Strahltests danach: 0 Durchblicke
    in allen acht Häusern, bei Giebelstrahlen ebenfalls 0 (ein paar einzelne Strahlen knapp unter
    dem Dachrand bei Hof West mit 10 Grad Neigung sind übrig, jeweils 1 von 15 000).
  - *Boden:* Eine durchgehende Platte je Haus statt einer 0,98-Zellen-Platte je Zelle (die ließ eine
    5-cm-Fuge, auf die man in der Hausmitte aufs Gras sah). Die Platte (und alle Decken) enden
    0,05 Zellen hinter der Wandinnenfläche, also mitten in der Wandstärke. Die Bretter sind in der
    Fläche je Zelle skaliert und enden an den Außenkanten an der Wandinnenfläche (statt bündig mit
    der Wandaußenfläche) und stoßen innen ohne Lücke aneinander.
    Offen: an der Türschwelle enden Platte und Bretter an der Wandmitte bzw. -innenfläche, in der
    Türlaibung (0,26 m) liegt das Gelände frei (vom Stichweg 0,6 m entfernt, kein Gras sichtbar
    im Testbild, aber nicht gezielt geprüft).
- **Regel für kleine Fenster (Schießscharten):** nur in Rück- und Seitenwänden, **nie** in der
  Fassade; jede Rückwand trägt genau eines, zweistöckige Häuser haben es in beiden Geschossen.
  Warum: Das schmale Fenster liest sich als Nebenfenster/Luke; in der Fassade neben der Tür wirkte
  es wie ein Fehlteil. Die Fassaden bekommen Glas, Läden und runde Fenster. Folge: Dorf Nord 1 hat
  vorn jetzt Glas/Tür/rund statt klein/Tür/klein, Hof West im Obergeschoss (entfallen) usw.
- **Geschosse:** Hof West einstöckig, Einsiedlerhütte einstöckig (war es schon). Zweistöcker nur im
  Dorf: Dorf Südwest und Dorf Nordost (zwei, nach Nutzerwunsch „ein, zwei").
- **Schweinegehege:** Pfostenring (10 selbstgebaute Zylinder, keine Kollision) ersetzt durch den Zaun
  des Kits. **Maße (gemessen):** Stücke belegen eine Zelle (z -0,5...0,5), Zaun am +x-Rand 0,425...0,5,
  0,38 hoch, Pfosten an beiden Enden; `fence-curved` ist ein Viertelbogen mit Armen zum +x- und -z-
  Rand, `fence-gate` hat 0,4 Lücke und das Blatt als Node `gate` (Drehpunkt an der Kante, +90 Grad =
  nach außen aufgeschwenkt, wie das Türblatt), `fence-broken` x 0,245...0,5. Maßstab 2,6
  (`HOUSE_CELL`): 0,99 m hoch, 2,6 m lang - passt zum Zellraster der Häuser, sodass das Gehege
  nahtlos an die Hauswand anschließt (3 x 2 Zellen, Hauswand als vierte Seite).
  - **Lage:** an der rechten Wand von Dorf Nord 2 (`PIG_PEN_HOST_HOUSE` = 5, 2 breit, Tür links,
    also rechte Seite frei), am Dorfrand, Fassadenlinie bündig mit dem Haus (4 m von der Straße).
    Vorher bei (-22, -28) im Bogen der Dorfstraße. Die Straße ist **nicht** verändert und biegt
    jetzt um leere Wiese (organisch, fällt kaum auf; zurückmelden, falls es stört). Mitte und Zone
    werden aus dem Hausrahmen berechnet (`layout_pig_pen()`), `PIG_PEN_CENTER/RADIUS` entfallen.
  - **Zaun:** hinten zwei Stücke, davon das mittlere kaputt (mit Kollision - die umgefallenen
    Latten bleiben harmlos, die Rückseite liegt am Kartenrand), rechts und an den Außenecken
    Viertelbögen, vorn ein Stück, Tor und ein Viertelbogen. **Kollision** als Trimesh wie bei den
    Hauswänden. Tor aufgeschwenkt ohne Kollision: Kapsel-Probe per Skript, durch die Lücke geht es
    bei |Versatz| < 0,2 m (Lücke 1,04 m - 0,64 m Kapsel), seitlich davon blockiert; hinten und vorn
    neben dem Tor blockiert der Zaun. Das ist enger als die Haustür-Probe (0,4 m Schritte), nicht
    schlimmer.
  - **Schweine:** bleiben wie bisher über ihre Zone drin, nicht wegen des Zauns. Zonenradius 2,0 m
    statt 3,6 m (Gehege innen etwa 7,5 x 4,9 m, Schwein ~0,5 m, 2,0 hält Luft zum Zaun). Der Zaun
    ist für Spieler und Optik da.
  - **Sperrflächen:** je Zelle ein Kreis wie bei Häusern (Platzierung halbe Diagonale + 2 m,
    Laufhindernis halbe Diagonale + 0,35 m). Passanten, Müll, Bäume, Hügel und Büsche halten
    Abstand zu Zaun und Innenraum; Tiere folgen der eigenen Zonenlogik und werden von der Liste
    nicht beeinflusst (siehe 2026-09-23, Begleittier-Ausweichkraft). Begleittiere laufen nur ins
    Gehege, wenn der Spieler drin steht.

## 2026-10-06 (Abend) — Grundsatz: Sichtbares aus Modellen statt aus Grundkörpern; Häuser innen hohl
Anlass: Playtest des Nutzers („Shop-Schild ist ja auch irgendwie mit Grundkörpern gemacht, oder?
Wir sollten von diesen Grundkörper-Dingern wegkommen. Ist schön, aber Details fehlen." und „Jetzt
ist eine schwarze Wand mitten in den Häusern? Warum? Ich will die ja eventuell auch von innen
nutzen ... Treppen").
- **Grundsatz (Nutzer, 2026-10-06): Sichtbares kommt aus Modellen, nicht aus Grundkörpern**
  (`BoxMesh`, `CylinderMesh`, `SphereMesh` ...). **Warum:** Quader sehen nach Platzhalter aus und
  tragen nichts zur Welt bei; die Kits liefern passende Teile mit Farbpalette und Kanten, die
  zusammenpassen. Ausgenommen sind **unsichtbare Kollisionsformen** (`BoxShape3D` usw.) und
  Partikel. Bleibt ein Grundkörper nötig, braucht er einen Kommentar, warum.
- **Dunklen Kern entfernt.** Er war am selben Tag (301ca53) die Antwort auf „man sieht durch das
  Haus" und mauerte dafür den halben Raum zu. Gewichtung jetzt anders: Durchblick durch
  gegenüberliegende Fenster ist bei einem echten Raum in Ordnung und wird in Kauf genommen,
  dafür sind die Häuser innen nutzbar. **Warum jetzt:** Der Nutzer will sie eventuell von innen
  nutzen (Treppen); mit Kern ginge das nicht, ohne ihn wieder herauszureißen.
- **Keine oberste Decke.** Gemessen sind alle Kit-Materialien doppelseitig (cull_mode DISABLED):
  Dach und Wandinnenseiten sind von innen sichtbar. Der Befund „Dach ist von unten unsichtbar"
  von 301ca53 stammte aus dem Strahltest (Physik), nicht aus dem Bild.
- **Platten aus `floorFull.glb`** (Furniture Kit, 1 x 0,05 x 1) statt Quadern: Unterboden unter
  den Brettern und Zwischendecke bei Zweistöckern (zugleich Boden des Obergeschosses, darauf
  Bretter wie unten). Das Obergeschoss bleibt **ohne Kollision**; es ist so angelegt, dass eine
  Treppe später nur ein Loch in der Platte (zwei Platten statt einer), Kollision oben und eine
  Treppe (`stairsOpen.glb`, Furniture Kit, oder `stairs-wood.glb`, Fantasy Kit) braucht. Nicht
  gebaut: Der Nutzer sagt „eventuell".
- **Möbel: Furniture Kit, Maßstab 2,0.** Gemessen: `doorway.glb` ist 1,01 hoch, unsere Tür
  1,95 m; bei 2,0 ist der Tisch 0,65 m, der Stuhl 0,94 m, das Einzelbett 1,14 x 2,25 m hoch/lang.
  Die Modelle haben den Ursprung an einer Ecke der Grundfläche; deshalb misst
  `add_house_furniture()` die Bounding-Box zur Laufzeit und setzt die Mitte der Grundfläche auf
  den Pivot. **Je Haus von Hand gelegt** (`HOUSE_FURNITURE`), nicht gewürfelt - gleiche Linie wie
  die Hauszuschnitte: das Dorf soll bei jedem Start gleich sein. Der Streifen von der Tür zur
  Raummitte bleibt frei, hohe Regale stehen nur vor Wandzellen ohne Fenster (Fenster in 1,4-1,9 m
  Höhe). Kollision (Quader aus der Bounding-Box) nur für Betten, Tische, Regale, Kommoden;
  Stühle, Hocker, Teppiche, Pflanzen, Bücher ohne - sonst bleibt die Kapsel an Stuhlbeinen hängen.
  Möbel sind hell und etwas modern (Kit-Farben); Alternativen gibt es im Fantasy-Kit kaum
  (`stall-bench`, `stall-stool`).
- **Innenlicht:** eine warme `OmniLight3D` je Geschoss ohne Schatten. Ohne sie ist das Haus nur
  vom kühlen Ambient-Blau (0,55) beleuchtet und wirkt grau. Reichweite endet 0,6 m hinter der
  Wand, damit der Rasen draußen nicht leuchtet (im Testbild kein Leck zu sehen).
- **Shop-Schild:** Schildfläche aus `planks.glb` (hochkant, Bretter waagerecht), Rahmen und
  Aufhängung aus `pillar-wood.glb`; Schrift bleibt `Label3D`, Banner bleiben. Die Enden der
  Holzpfosten sind im Kit steinfarben, sie wirken wie Beschläge.
- **Dorfdetails außen** (`setup_village_details()`): feste Positionen statt Würfeln.
  Brunnenplatz 4,4 m südlich der Dorfstraße (Seite ohne Häuser) mit Stichweg, Brunnen
  (`fountain-round-detail`, 3 m Durchmesser), Bänken und Laternen, daneben ein Heukarren
  (`cart-high`). Platz und Karren sind **vor Hügeln und Bäumen** in `setup_map_layout()`
  reserviert, damit dort nichts wächst. Straßenlaternen alle 8 m abwechselnd 2,1 m neben der
  Straßenmitte (mit Prüfung gegen Wege, Hindernisse, Hügel, Shop-Zone). Bänke (`stall-bench`) an
  den Fassaden von Hof West, Dorf Südwest und Dorf Nord 1; niedrige Hecken (`hedge`) beidseits
  des Stichwegs an vier Häusern; Felsen und ein Hocker an der Einsiedlerhütte. Bewusst sparsam.
- **2026-10-14: Decke als Platte unter dem Dach, Lampen als Modelle, Laternenlicht vorbereitet.**
  Die Schlitze in den Decken (Nutzer) sind die Dachunterseite am First; statt das Dach zu ändern
  (Kit-Teile, gemessen) schließt eine `floorFull`-Platte 3 cm unter der Wandoberkante jedes Haus
  oben ab. Damit sieht man von innen kein Dach mehr (Preis: keine Dachbalken-Optik, dafür sauber).
  Lampen: Tischlampe auf dem Nachttisch neben dem Bett, Stehlampe in den Obergeschossen - nicht
  die Deckenlampe, weil ihre Einbaurichtung im Modell nicht eindeutig ist (Mesh 0,23 hoch, Schirm
  unten, Birne oben). Das Licht sitzt an der Lampe; Farbe und Energie wie zuvor. Straßenlaternen
  hatten keine Lichter; sie haben jetzt ausgeschaltete `OmniLight3D` in der Gruppe
  `village_lights`, geschaltet über `set_village_lights()`, damit ein Tag-Nacht-Rhythmus nur noch
  umschalten muss. Der Rhythmus und ein Entwicklermodus sind nur in TASKS.md eingetragen.
- **2026-10-14 (zweiter Durchgang): Eckpfosten gespiegelt, Lampen verkleinert, Innenlicht per
  Render-Layer begrenzt.**
  - Eckpfosten: `wall-corner-detail` trägt die Quader nur an einer der beiden Kanten (Vertexdaten
    gemessen, siehe TASKS.md). Gewählt: eine gespiegelte Kopie desselben Teils (negative
    Skalierung) statt eines anderen Kit-Teils - `wall-corner-edge` ist eine Abschrägung und
    keine Pfostenvariante. Beide Kopien überlappen auf der langen Seite deckungsgleich; die
    Kit-Materialien sind doppelseitig, die Spiegelung (negative Determinante) schadet nicht.
  - Lampengröße ist eine **Auslegung**: Der Nutzer war „nicht ganz sicher" und nannte keinen Wert.
    Tischlampe 0,7 (0,41 m), Stehlampe 0,85 (1,46 m), begründet mit Nachttisch-/Kissenhöhe und
    Türhöhe, nicht mit einer Vorgabe. Zwei Faktoren statt einem, weil ein gemeinsamer Wert die
    Stehlampe (0,7: 1,2 m) zu klein gemacht hätte. Ein Faktor in `FURNITURE_SCALE_FACTOR`, leicht
    zu ändern.
  - Lichtleck: `light_cull_mask` mit einer Layer je Haus (ab 3) statt Schatten oder kürzerer
    Reichweite. Schatten kosten je Lampe eine Tiefenkarte und wirken in Compatibility bei Omni
    nur eingeschränkt; Reichweite allein reicht nicht, weil die Lampe an der Rückwand steht.
    Preis: Der Rasen vor einem Fenster bekommt keinen Lichtschein mehr (gewollt: lieber kein
    Leck als ein falsches), und der Spieler (Layer 2) wird auch draußen nah am Haus von der
    Lampe erfasst, weil er auf einer festen Layer liegt, die die Lampe sehen muss. Das Dach liegt
    bewusst nicht auf der Haus-Layer. Die Layer-Belegung (1 Welt, 2 eigener Charakter, 3 ff. je
    ein Haus) steht bei `house_light_bit`; wer eine weitere Layer braucht, nimmt ab 12.

## 2026-10-14 (dritter Durchgang) — Eckpfosten als ein Netz, Lampen mit leuchtendem Schirm, F schaltet Lampen, Möblierung neu
Anlass: Playtest des Nutzers nach dem zweiten Durchgang (Ecksteine „leckt, hell und dunkel",
Lampenschirm „nicht durchlässig / Licht geht durch", „übelster Lichtfleck", Wunsch Lampen mit F
schalten, „Betten stecken in den Fensterbänken", „Tisch mit Stühlen am Fuß des Bettes").
- **Eckpfosten: ein zusammengeführtes Netz statt zweier Instanzen.** Die gespiegelte Kopie
  (Entscheidung vom zweiten Durchgang, oben) lag an den Fasen, den Blöcken und den Außenflächen
  deckungsgleich über dem Original; die Zeile „die negative Skalierung schadet nicht" war falsch:
  Die Tiefenprüfung kann koplanare Flächen nicht trennen, und die gespiegelte Instanz wird mit
  umgekehrter Dreiecksrichtung anders beleuchtet. Vertexdaten gemessen (`wall-corner-detail`):
  lange Seite x 0,4...0,5 an z = 0,53, Stummel z 0,475...0,5 an x = 0,53, dazwischen eine Fase
  (0,5/0,53 - 0,53/0,5), innen ein Pfosten x 0,37...0,425. Gewählt: `corner_post_mesh()` baut zur
  Laufzeit EIN `ArrayMesh` aus Original und gespiegelter Hälfte (x <-> z, zwei Ecken vertauscht,
  weil eine Spiegelung die Dreiecksrichtung umkehrt) und wirft je Dreieck weg, was die andere
  Hälfte in derselben Ebene und Richtung an vier Stützpunkten schon abdeckt (bei Gleichstand bleibt
  das Original, Stummel gegen lange Seite: die lange bleibt). Nicht ausprobiert: die Kopie um 1 mm nach
  außen versetzen (hilft nur gegen die Tiefenprüfung, die abweichende Beleuchtung der gespiegelten
  Instanz bliebe) und die Kopie teilweise ausblenden (das Modell ist ein einziges Mesh, einzelne
  Teile lassen sich nicht ausblenden). Ergebnis: 216 statt 352 Dreiecken je Ecke, einmalig etwa
  10 ms beim Start (gemessen), danach gecacht. Der Pfosten liegt
  jetzt auch auf der Haus-Layer, die Innenpfosten bekommen damit Lampenlicht wie die Wände.
  Andere koplanare Überlappungen gemessen (Skript über alle Flächen eines Hauses): Dielen und
  Platten an Wandinnenseiten, Zwischendecke, Dachkanten, Wand gegen Wand an Zellgrenzen - alle
  entgegengesetzt gerichtet in einem Volumen oder verdeckt, nicht sichtbar, nichts geändert.
- **Lampe: Licht in die Schirmmitte, Schirm leuchtet, Lichtfleck weicher.** Gemessen: Der Schirm
  (Material `lamp`) ist ein Kasten (Tischlampe y 0,14...0,29, Stehlampe 0,14...0,86 im Modell);
  das Licht saß bei 90 % der Lampenhöhe. Ein ungedimmtes, schattenloses Omni-Licht lässt den
  Schirm durchlässig wirken, aber sein Material war grau und von innen beleuchtet, die
  Außenseite also dunkel. Gewählt: das Schirmmaterial je Lampe duplizieren und emissiv machen
  (warm, Energie 1,4) - ein leuchtender Schirm darf Licht hindurchlassen; das Licht sitzt in der
  gemessenen Schirmmitte plus 0,3 m in den Raum (Lampen stehen alle mit dem Rücken an der Wand,
  das Licht bekommt damit Abstand zur Wand). Lichtfleck: kein Wandfleck durch flacheren Abfall
  (0,7 statt 1,2) bei Energie 1,0 statt 1,5 und `light_specular = 0`. Zahlen sind Vorschläge,
  abgeglichen an Testbildern (mittlere Helligkeit 0,435 -> 0,44), nicht am Spiel. Verworfen:
  Schatten (je Lampe eine Tiefenkarte, in Compatibility bei Omni eingeschränkt, siehe oben).
- **F an der Lampe: Rangfolge und Gruppenschalter.** `F` steht heute (Tiere liegen seit
  2026-09-23 auf `B`) in der Kette Shop schließen -> Müll aufheben -> Eimer leeren -> **Lampe
  schalten** -> Shop öffnen. Begründung: Müll hat Vorrang (häufigste Aktion, soll nie wegen einer
  Lampe in der Nähe liegenbleiben), die Lampe gewinnt gegen den Shop, weil beides praktisch nie
  zusammenfällt (Häuser und Shop liegen weit auseinander) und dann die nähere Sache gemeint
  ist. Der Hinweistext nennt wie beim Shop den Vorrang („zuerst Müll aufheben" / „zuerst Eimer
  leeren"). Nur Hauslampen (kind `indoor`), nur Erdgeschoss: Obergeschoss-Lampen liegen 2,6 m
  höher (Höhenunterschied-Grenze 2 m). Reichweite 1,8 m waagerecht, Blickkegel wie beim
  Aufheben, freie Sicht per Strahl (sonst Schalten durch die Rückwand von außen).
  **Gruppen- und Handschalter sind gleichrangig, „wer zuletzt schaltet, gewinnt"**: beide laufen
  über `set_lamp_on()`; `set_village_lights()` schaltet auch eine von Hand ausgeknipste Lampe
  wieder an. Das Einfachere: ein „Spieler hat aus"-Merker bräuchte eine Regel, wann er wieder
  verfällt (nächster Abend? nächster Raumbesuch?), die niemand verlangt hat. Wenn der Tag-Nacht-
  Rhythmus kommt und das stört, ist der Merker eine kleine Ergänzung. Zustand nicht im
  Spielstand (Start: alle an wie bisher).
- **Möblierung: Regeln statt Einzelverschiebungen.** Gemessen an den Wandteilen: Alle
  Fensteröffnungen beginnen bei 0,65 m (Modell 0,25...0,3 mal 2,6) und reichen bis 1,95 m; die
  Holzwand-Fenster `small`/`round` haben innen eine 0,13 m tiefe Fensterbank (0,65...0,78 bzw.
  0,52...0,65 m hoch). Regeln, im Kopf von `HOUSE_FURNITURE`: Betten, Regale, Beistelltische
  nie vor einer Fensterzelle (Zellmitte +-0,45 m); Tisch mit Stühlen mindestens 1 m vom Bett,
  Bänke 0,8 m; Weg von der Tür frei. Pflanzen und Lampen vor Fenstern sind in Ordnung (niedrig
  bzw. dünn). Bewusste Abweichung: In der Einsiedlerhütte liegt das Bett mit dem Kopf an der
  linken Wand, nicht an der Rückwand, weil beide Rückwand-Fenster die Fläche zerschneiden und
  der Raum (4,68 x 4,68 m) Bett und Tisch sonst nicht trennt. Die Möblierung ist jetzt in zwei
  Fällen nicht mehr „Bett hinten, Tisch davor": Dorf West/Nord 2 haben Bett und Tisch nebeneinander.
  Hof Ost blieb unverändert, die Prüfung fand nichts.
- **Prüfwerkzeuge in `tools/`:** Testkamera (Bilder aus beliebiger Position in Hauskoordinaten,
  mit Bildhelligkeit) und Möbelprüfung (Fenster, Überlappung, Abstände, Kapselweg) lagen als
  Wegwerfskripte; sie liegen jetzt als `testkamera.gd` und `moebel-pruefung.gd` in `tools/`,
  weil „im Skript geprüft" sonst nicht reproduzierbar wäre.
