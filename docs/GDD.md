# Game Design Document

> **Status: Einseiter steht** (2026-09-19, aus dem Konzept-Interview). Die Abschnitte 3–7
> sind noch offen und werden in weiteren Interview-Runden gefüllt.
>
> Agenten: **nicht eigenmächtig ausfüllen.** Was hier steht, entscheidet der Nutzer.
> Was hier *nicht* steht, ist nicht entschieden — im Zweifel nachfragen.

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

*Offen:* Sauberkeit pro Zone oder global? Wie stark darf sich Verhalten ändern —
zutraulicher, oder tauchen wirklich neue Arten auf? Verdreckt ein Gebiet wieder,
weil Passanten weiterwerfen? (Das wäre satirisch stimmig, aber möglicherweise frustrierend.)

## 4. Umgebung & Welt

Aufbau der Karte, Orte und ihre Funktion, wie viel Welt es überhaupt braucht.

## 5. Steuerung & Kamera

Eingaben, Perspektive, was sich gut anfühlen muss.

## 6. Grafikstil

Look, Referenzen, welche Asset-Quellen dazu passen (siehe [ASSETS.md](ASSETS.md)).

## 7. Umfang & Abgrenzung

Was gehört zur Machbarkeitsstudie — und vor allem: **was ausdrücklich nicht**.

---

## Offene Fragen

*(sammeln sich während des Interviews)*
