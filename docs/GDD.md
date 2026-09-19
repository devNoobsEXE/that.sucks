# Game Design Document

> **Status: Einseiter steht** (2026-09-19, aus dem Konzept-Interview). Die Abschnitte 3–7
> sind noch offen und werden in weiteren Interview-Runden gefüllt.
>
> Agenten: **nicht eigenmächtig ausfüllen.** Was hier steht, entscheidet der Nutzer.
> Was hier *nicht* steht, ist nicht entschieden — im Zweifel nachfragen.

---

## Einseiter

**Pitch** — Ein Erkundungsspiel in einer kleinen, verlebten Welt. Du sammelst den Müll
ein, den andere liegengelassen haben, und finanzierst damit deinen Weg tiefer hinein:
zu Orten, Tieren und Leuten, die es zu finden gibt.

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

### Was daraus folgt (Konsequenzen, noch nicht entschieden)

- Upgrades müssen an **Reichweite und Zugang** zahlen, nicht an Sammelgeschwindigkeit.
  Die bestehenden vier (Köcher, Laufschuhe, Magnet, Greifzange) sind daran zu messen.
- Müllmenge muss **endlich genug** wirken, damit ein Ort „gemacht" ist — sonst wird
  Sammeln zur Tretmühle statt zum Wegweiser.
- NPCs brauchen etwas zu sagen. Das ist bisher gar nicht angelegt.

## 3. Charaktere

Spielfigur, NPCs, Tiere — Rolle, Verhalten, Bedeutung für die Schleife.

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
