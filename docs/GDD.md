# Game Design Document

> **Status: vollständig** (2026-09-19, aus dem Konzept-Interview in sieben Runden).
> Offene Punkte stehen gesammelt am Ende.
>
> Agenten: **nicht eigenmächtig ausfüllen.** Was hier steht, entscheidet der Nutzer.
> Was hier *nicht* steht, ist nicht entschieden — im Zweifel nachfragen.
> Der Maßstab für jede Aufgabe steht in Abschnitt 7: *Macht das Erkunden dadurch besser?*

---

## Einseiter

**Pitch** — Die Generationen vor dir haben es verkackt und werden sich nicht mehr ändern.
Jetzt läufst du durch ihre kleine, vermüllte Welt und räumst hinterher — während sie
direkt vor deinen Augen weiterwerfen. Was du einsammelst, finanziert deinen Weg tiefer
hinein: zu Orten, Tieren und Leuten, die es zu finden gibt. Und wo es sauberer wird,
zeigt sich die Welt von einer anderen Seite.

**Genre** — Erkundungsspiel in 3D, First/Third-Person. **Ausdrücklich kein Idle-Game**
(siehe unten).

**Ton** — Trocken-satirisch. Das Thema Zigarettenkippen wird augenzwinkernd ernst
genommen; der Witz entsteht aus der Diskrepanz zwischen der Beiläufigkeit des Wegwerfens
und dem Aufwand des Einsammelns. Kein erhobener Zeigefinger, aber auch nicht beliebig.

**Zielgefühl** — Neugier. Man läuft weiter, weil hinter der nächsten Ecke etwas sein
könnte — nicht, weil ein Zähler steigt.

**Sitzung** — 20–30 Minuten, offenes Ende. Man hört auf, wenn man genug gesehen hat.
Kein Abschluss, kein „durchgespielt".

### Der Name führt in die Irre

Das Projekt heißt „Idle Cigarette Game", **ist aber kein Idle-Game** und soll auch keins
werden: kein Fortschritt ohne Anwesenheit, keine Automatisierung, keine exponentielle
Kurve. Der Name ist ein Überbleibsel aus der ersten Idee und darf fallen.

**Eine bewusste Ausnahme (2026-10-04): der Ladungsballon.** Er sammelt Müll automatisch ein,
an dem man vorbeigeht, statt dass man `F` drückt. Der Nutzer will ihn als kaufbares Item
behalten. Er bleibt mit „kein Fortschritt ohne Anwesenheit" vereinbar: Er wirkt nur, wo der
Spieler selbst gerade läuft — er nimmt das Bücken ab, nicht das Hingehen.

**Das hat Folgen für den Backlog.** Mehrere geplante Bausteine zahlen auf eine
Idle-Wirtschaft ein, die es nicht geben soll — siehe die Markierungen in
[TASKS.md](TASKS.md). Wer daran arbeitet, prüft zuerst gegen diesen Abschnitt.

---

## 1. Spielidee & Fantasie

Der Kern ist **Erkunden und Entdecken**. Die Welt ist der Star — Hof, Dorf, Wald, Wiese,
See, die abgelegene Einsiedlerhütte. Das Sammeln ist der Grund, überall hinzulaufen,
nicht der Selbstzweck.

## 2. Kernschleife

**Sammeln finanziert Zugang.** Der eingesammelte Müll ist Währung für alles, was dich
weiter in die Welt bringt — Tempo, Reichweite, Werkzeug, später neue Gebiete. Der Müll
ist das Mittel, die Welt ist der Zweck.

```
loslaufen → unterwegs sammeln → beim Shop eintauschen
   → kommst weiter/bequemer voran → neue Ecke erreichbar
   → dort ist etwas zu sehen → loslaufen
```

**Belohnt wird das Erkunden durch:**

- **Tiere und Begegnungen** — Dinge, die von selbst passieren, ob man zusieht oder nicht.
  Der Fuchs, der wirklich einen Hasen jagt; Rehe, die fliehen. Belohnt wird, wer
  zufällig dabei ist.
- **Leute und kleine Geschichten** — NPCs mit etwas zu sagen. Das trägt auch die Satire:
  Kommentare statt Textwand.
- **Anblicke und Orte** — Ecken, die schön oder überraschend sind. Die Einsiedlerhütte
  ohne Weganschluss ist genau so ein Ort: die Belohnung ist, sie gefunden zu haben.
- **Witz und Humor** — als eigenständige Belohnung, nicht als Beiwerk.

**Bewusst nicht belohnt:** steigende Zahlen um ihrer selbst willen.

### Zweite Belohnungsachse: die Welt reagiert

Neben der Währung gibt es eine Wirkung, die **nichts kostet und nichts freischaltet**:
Wird ein Gebiet sauberer, ändern die Tiere dort ihr Verhalten (Abschnitt 3). Aufräumen
zahlt sich damit doppelt aus — einmal im Shop, einmal im Ort selbst.

```
Ort aufräumen → Tiere dort werden zutraulicher → der Ort fühlt sich "gemacht" an
```

Das ist die Antwort auf die offene Frage, wann ein Ort fertig ist: nicht bei einer Zahl,
sondern wenn man es **sieht**.

### Was daraus folgt (Konsequenzen, noch nicht entschieden)

- Upgrades müssen an **Reichweite und Zugang** zahlen, nicht an Sammelgeschwindigkeit.
  Die bestehenden vier (Köcher, Laufschuhe, Magnet, Greifzange) sind daran zu messen.
- Müllmenge muss **endlich genug** wirken, damit ein Ort „gemacht" ist — sonst wird
  Sammeln zur Tretmühle statt zum Wegweiser. Die Sauberkeits-Reaktion der Tiere ist
  vermutlich die bessere Antwort darauf als eine Zahl.
- NPCs brauchen etwas zu sagen. Das ist bisher gar nicht angelegt.
- Das Wegwerfen der Passanten muss **inszeniert** werden, nicht nur stattfinden.

## 3. Charaktere

### Die Spielfigur — der Generationen-Witz

Die Prämisse trägt die Satire: **Die Generationen davor haben die Nachhaltigkeit
verkackt und werden sich nicht mehr ändern.** Die Haltung, mit der die Figur losgeschickt
wird, ist sinngemäß: *„Löst ihr das Problem. Ist schließlich auch eure Erde, ihr müsst
damit zurechtkommen. Uns gibt es bald nicht mehr."*

Der Spieler ist also nicht aus Idealismus unterwegs, sondern weil ihm der Dreck
überlassen wurde. Das ist der Witz **und** der reale Kern zugleich — genau die
Diskrepanz, aus der der trockene Ton entsteht.

Wichtig für den Ton: Das darf pointiert sein, aber nicht verbittert. Die Figur macht es
ja trotzdem.

*Offen:* Wird das erzählt (Intro, NPC-Kommentar) oder nur angedeutet? Bleibt die
Modellauswahl (12 Varianten) rein kosmetisch?

### Passanten — die Pointe

Die Passanten **erzeugen** den Müll, den der Spieler einsammelt: sie laufen ihre Wege ab
und werfen im Vorbeigehen weg. Dieser Zusammenhang soll **deutlich sichtbar** sein —
jemand geht vorbei, wirft etwas weg, du hebst es auf.

Das ist die Pointe des Spiels und muss als solche inszeniert werden, nicht nur technisch
funktionieren. Kandidaten: sichtbare Wegwerf-Geste, ein trockener Kommentar dazu,
Reaktion wenn man direkt daneben steht.

*Offen:* Reagieren Passanten darauf, dass du hinter ihnen aufräumst? Wer wirft weg —
alle, oder gibt es erkennbare Typen?

### Tiere — Kulisse, Belohnung und Anzeige zugleich

Tiere erfüllen mehrere Rollen gleichzeitig:

- **Lebendige Kulisse.** Sie machen ihr eigenes Ding, ob jemand zusieht oder nicht.
  Der Fuchs jagt den Hasen auch ohne Publikum.
- **Begleiter.** Hund und Katze folgen auf Ruf. Gesellschaft, **kein Werkzeug** — sie
  sammeln nichts für dich (siehe Idle-Abgrenzung).
- **Etwas zu entdecken.** Arten in bestimmten Ecken, manche selten. Sie zu finden ist
  ein Grund, irgendwo hinzulaufen, und **Teil des Fortschritts**.

### ⭐ Sauberkeit verändert das Verhalten der Tiere

**Wird ein Gebiet sauberer, ändern die Tiere dort ihr Verhalten.** Scheue Tiere fassen
Zutrauen, manche zeigen sich überhaupt erst, das Gebiet wirkt lebendiger.

Das ist gestalterisch der wichtigste Einfall aus dem Interview, weil es drei Probleme auf
einmal löst:

1. **Sammeln bekommt eine sichtbare Wirkung in der Welt** — nicht nur einen Zähler.
2. **Ein Ort kann sich „gemacht" anfühlen**, ohne dass man Müll zählen muss.
3. Es belohnt Aufräumen, **ohne Idle-Mechanik** zu sein: die Welt verändert sich, nicht
   die Einkommensrate.

Damit hat die Kernschleife eine zweite Belohnungsachse neben der Währung — siehe
Abschnitt 2.

**Entschieden (2026-09-19):** Sauberkeit wird **pro Zone** gerechnet (Hof, Dorf, Fuchs-Zone,
Einsiedlerhütte, Hügel), nicht global — ein Ort soll sich *gemacht* anfühlen, und ein
globaler Wert ließe den Wald aufblühen, weil man den Hof aufgeräumt hat. Ein Gebiet
**verdreckt langsam wieder**, die Welt reagiert **in kleinen Stufen** (Abschnitt 6).

*Offen:* Wie stark darf sich Tierverhalten ändern — nur zutraulicher, oder tauchen
wirklich neue Arten auf?

## 4. Umgebung & Welt

### ⭐ Der Kippen-Händler — die Schleife schließt sich

Es gibt eine satirische Figur, die **Zigarettenstummel als Zahlungsmittel annimmt** —
weil sie aus dem Resttabak neue Kippen dreht. Dafür bekommt man Items und Zugänge.

Das ist nicht nur ein Gag. Es schließt die Schleife und beantwortet eine Frage, die sonst
später schmerzhaft aufgeschlagen wäre — **warum liegt eigentlich immer wieder Müll herum?**

```
du sammelst Kippen  →  bezahlst den Händler damit
        ↑                        ↓
Passanten werfen weg  ←  er dreht daraus neue Kippen
```

Der Nachschub ist damit **erzählt statt behauptet**. Ohne diese Figur wäre ständig
nachwachsender Müll eine Tretmühle; mit ihr ist er die Pointe: Du finanzierst genau das
Problem, das du aufräumst. Niemand wird besser, das System läuft weiter — und du machst
trotzdem weiter. Das ist exakt der Ton aus Abschnitt 3.

*Offen:* Ist er der bestehende Shop-Verkäufer oder eine eigene Figur? Merkt der Spieler,
was der Mann da tut — und wann?

### Aufbau: eine zentrale Karte, vier angrenzende Gebiete

Die bestehende Karte ist die **Mitte**. An jeder ihrer vier Kanten schließt ein weiteres
Gebiet an, das **anfangs nicht freigeschaltet** ist. Zugänge werden beim Kippen-Händler
bezahlt.

```
        ┌─────────┐
        │  Nord   │
┌───────┼─────────┼───────┐
│ West  │  MITTE  │  Ost  │
└───────┼─────────┼───────┘
        │   Süd   │
        └─────────┘
```

Jedes der vier Gebiete bekommt einen eigenen Charakter. Kandidaten aus dem Interview,
Zuordnung noch offen:

- **Ein Ort mit einem Geheimnis** — eine Ecke, die eine Frage aufwirft, wie die
  Einsiedlerhütte ohne Weganschluss. Davon gibt es bisher genau eine.
- **Ein richtig vermatschter Ort** — wo der Müll sich türmt. Macht das Thema greifbar
  und lohnt sich richtig zum Aufräumen.
- **Höhenunterschiede mit Aussicht** — etwas zum Hoch- und Runtersteigen. Die Hügel sind
  ein Anfang, aber flach; eine Anhöhe mit Überblick über die Karte fehlt.
- **Ein Ort nur für Tiere** — ohne Menschen, ohne Weg, in den man nur hineingerät.
  Kontrast zu allem Vermüllten, zahlt direkt auf die Sauberkeits-Idee aus Abschnitt 3 ein.

**Technischer Anknüpfungspunkt:** Der Zaun ist bereits die Weltgrenze. Tore darin sind
der naheliegende Ort für die bezahlten Zugänge — sichtbar, aber verschlossen. Man sieht
von Anfang an, dass es weitergeht.

*Offen:* Werden Gebiete nachgeladen oder ist alles eine große Welt? Reihenfolge fest
oder frei wählbar? Wie teuer ist ein Zugang gemessen an einer 20–30-Minuten-Sitzung?

## 5. Steuerung & Kamera

**Ego-Perspektive ist Standard.** Man ist näher dran am Boden und am Müll. Third-Person
bleibt per `V` verfügbar (Umschaltung existiert bereits).

### Bewegung

Laufen und Springen gibt es. Dazu kommen:

- **Sprinten mit Ausdauer** (`Shift` halten). Dauerhaft schnell laufen kostet etwas. Macht
  Wege spürbar und Tempo-Upgrades bedeutsam — zahlt direkt auf „Reichweite kaufen" ein
  (Abschnitt 2).
- **Ducken / geduckt gehen** (`Strg` halten). Kostet deutlich Tempo — sonst wird die Hocke
  der neue Normalzustand, sobald Tiere nur geduckt näher heranlassen (siehe unten).

**Ausdrücklich nicht:** Klettern, Schwimmen. Die Welt wird über Wege und bezahlte Zugänge
erschlossen, nicht über Bewegungsfähigkeiten.

### ⭐ Ducken trifft auf scheue Tiere

Ducken ist mehr als eine Pose. Rehe und Hasen fliehen bereits vor dem Spieler
(`shy`- und `skittish`-Verhalten in `main.gd`), und Sauberkeit soll sie zutraulicher
machen (Abschnitt 3). Geduckt anschleichen wäre die dritte Stellschraube am selben
System:

```
Fluchtdistanz  =  f( wie sauber ist die Zone,  duckt sich der Spieler,  Tierart )
```

Damit hängen drei Dinge zusammen, die sonst nebeneinander her liefen — und Tiere
beobachten wird zu etwas, das man **kann**, statt zu etwas, das zufällig passiert.

*Offen:* Gibt es noch andere Gründe, sich zu ducken (irgendwo durchpassen)?

### Interaktion

**`F` ist generell „interagieren"** — reden, benutzen, öffnen, aufheben. Eine Taste,
kontextabhängig.

**Ausnahme:** Was man *wiederholt* drückt, bekommt einen eigenen Slot. Beispiel:
Begleittier herbeirufen. Das ist keine Interaktion mit etwas Bestimmtem, sondern ein
Befehl, den man oft gibt — der gehört nicht in dieselbe Taste wie „Tor öffnen".

*Offen:* Zeigt das Spiel an, was `F` gerade tun würde? Bei mehreren möglichen Zielen
in Reichweite — was gewinnt?

## 6. Grafikstil

**Der Stil ist bewusst noch nicht gesetzt.** Für die Machbarkeitsstudie wird genommen,
was da ist — Kenney-Low-Poly, weil es vorhanden und stimmig ist. Der endgültige Look
wird später entschieden.

### Zielgruppe: 16–18+, nicht Kinder

**Entschieden am 2026-09-19** (Playtest mit dem Bruder). Die kindliche Grafik ist kein
Hinweis auf die Zielgruppe, sondern der **Kontrast**, aus dem die Satire lebt: harmlose
Klötzchenwelt, erwachsenes Thema. Umweltverschmutzung als Witz funktioniert erst, wenn das
Publikum den Zynismus als Zynismus liest — ein Kind liest die Passanten-Sprüche als
Anleitung, nicht als Spott.

**Folge für die Arbeit:** Der Ton darf schärfer sein, als die Optik vermuten lässt — die
Wegwerf-Sprüche sind der Maßstab. Das ist **keine Altersfreigabe** (die Studie wird nicht
veröffentlicht, siehe Abschnitt 7), sondern eine Gestaltungsvorgabe.

**Für Agenten heißt das:** weiter im vorhandenen Stil arbeiten, damit nichts herausfällt.
Aber **keine Grundsatzentscheidung über den Look treffen** und keine Assets beschaffen,
die eine Richtung festlegen würden. Wenn eine Stilfrage aufkommt: fragen.

**Beleuchtung: Tag/Nacht-Rhythmus, nur hell und dunkel** (seit 2026-10-13, vorher feste
Tageszeit). Ein Tag dauert 24 Minuten Echtzeit; kein Mond, keine Sterne. Das Addon `sky_3d`
bleibt draußen — der Rhythmus läuft über `ProceduralSkyMaterial`, Ambient und Sonnenlicht in
`main.gd`. Siehe [DECISIONS.md](DECISIONS.md) und [TASKS.md](TASKS.md).

### Sauberkeit muss man sehen — an so viel wie möglich

Leitlinie: **so nah an der Realität wie möglich.** Wird ein Ort sauberer, verändert sich
alles, was sich in echt auch verändern würde — nicht ein einzelner Indikator:

| | |
|---|---|
| **Der Müll selbst** | wird weniger. Die Grundlage, aus der Nähe lesbar |
| **Die Vegetation** | wächst besser. Vermatschter Boden wird wieder grün, Gras und Blumen kommen zurück. Von weitem sichtbar — und Grasbüschel gibt es bereits |
| **Die Tiere** | geht es besser. Mehr zeigen sich, sie lassen einen näher heran (Abschnitt 3, zusammen mit dem Ducken aus Abschnitt 5) |

Der Ort erzählt seinen Zustand also mehrfach — von weitem über das Grün, aus der Nähe
über den Müll, und über die Zeit über die Tiere. Kein Balken, keine Prozentzahl.

**Entschieden (2026-09-19):** Die Welt reagiert **in vielen kleinen Stufen** — etwa alle
10 % Sauberkeit rastet sichtbar etwas ein, statt fließend zu wandern oder auf wenige große
Schwellen zu warten. So kommt die Rückmeldung an, während der Spieler noch da ist. Ein
aufgeräumter Ort **verdreckt wieder, aber langsam**: Passanten werfen weiter, deutlich
langsamer als der Spieler aufräumt. Begründungen in [DECISIONS.md](DECISIONS.md).

## 7. Umfang & Abgrenzung

### Woran sich Erfolg misst

**Es macht Spaß zu erkunden.** Jemand läuft 20 Minuten herum und will danach
weiterlaufen. Wenn das trägt, trägt das Konzept — alles andere ist Ausbau.

Das ist der Maßstab, an dem jede Aufgabe zu messen ist: *Macht das Erkunden dadurch
besser?* Wenn die Antwort „nein, aber es ist mehr Inhalt" lautet, ist es nicht dran.

### Ausdrücklich nicht Teil der Studie

Damit niemand darauf hinarbeitet:

- **Multiplayer.** Ein völlig anderes Projekt. Raus, bis das Grundspiel steht.
- **Veröffentlichung.** Kein Steam, kein Verkauf, keine Store-Seite. Damit auch keine
  Rücksicht auf Vertriebslizenzen, Altersfreigaben oder Ports.
- **Alle vier Gebiete.** Die vier angrenzenden Karten sind die Zielvorstellung, nicht das
  Studienziel. Eines exemplarisch reicht, um zu zeigen, dass es geht.
- **Vertonung & Musik.** Keine Sprachaufnahmen, keine komponierte Musik. Die vorhandenen
  berechneten Effektgeräusche genügen.

### Reihenfolge

Vom Nutzer festgelegt (2026-09-19):

1. **Wegwerfen sichtbar machen** — klein und wirkungsvoll, die Pointe funktioniert sofort
2. **Sprint, Ausdauer, Ducken** — das Laufgefühl zuerst; es ist das, was man 20 Minuten
   lang tut, und Ducken bereitet das Anschleichen vor
3. **Sauberkeit verändert die Welt** — der größte Baustein und der größte Beweis
4. **Kippen-Händler** — Satire und Wirtschaft in einem Zug

Die Logik dahinter: erst das, was man **fühlt**, dann das, was die Welt **verändert**.

---

## Offene Fragen

Aus dem Interview übrig geblieben, nach Dringlichkeit:

**Betrifft die nächsten Aufgaben:**
- Ist der Kippen-Händler der bestehende Shop-Verkäufer oder eine eigene Figur? Wann merkt
  der Spieler, was der Mann da tut? (Aufgabe 4)
- Wie stark darf sich Tierverhalten mit der Sauberkeit ändern — nur zutraulicher, oder
  tauchen wirklich neue Arten auf? (Abschnitt 3)

**Betrifft Späteres:**
- Wird die Generationen-Prämisse erzählt (Intro, NPC-Kommentar) oder nur angedeutet?
- Haben NPCs etwas zu sagen — Sprechblasen im Vorbeigehen, Dialog auf `F`, nur einzelne?
- Zeigt das Spiel an, was `F` gerade tun würde?
- Bleibt die Charakterauswahl (12 Modelle) rein kosmetisch?
- Werden die Gebiete nachgeladen oder ist alles eine große Welt? Reihenfolge fest oder frei?
- Wie teuer ist ein Zugang, gemessen an einer 20–30-Minuten-Sitzung?
