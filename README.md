# that.sucks

Ein kleines, trocken-satirisches Erkundungsspiel in 3D, gebaut mit **Godot 4.7**.

Die Generationen vor dir haben es verkackt und werden sich nicht mehr ändern. Also läufst
du durch ihre vermüllte Welt und räumst hinterher, während sie direkt vor deinen Augen
weiterwerfen.

![Ein Passant lässt Müll liegen und sagt: „Ohne mich hättest du ja nichts zu tun."](docs/bilder/passanten.webp)

**[Spiel für Windows herunterladen](https://github.com/devNoobsEXE/that.sucks/releases/latest)**:
ZIP entpacken, `that.sucks.exe` starten. Godot brauchst du dafür nicht.

> **Status:** Machbarkeitsstudie, in Arbeit.

## Was es gibt

- Eine kleine offene Welt mit Dorf, begehbaren Häusern, See, Hügel und Einsiedlerhütte
- Passanten, die ihre Wege ablaufen und dabei den Müll erzeugen, den du einsammelst
- Tiere mit eigenem Verhalten, die du rufen und wieder wegschicken kannst
- Einen Shop mit Upgrades und aufstellbaren Mülleimern
- First- und Third-Person-Ansicht, Spielstand, unterschiedliche Musik für Welt und Shop

| | |
|---|---|
| ![Passantin im Dorf: „Ist ja Natur, das verrottet."](docs/bilder/spruch.webp) | ![Aufgestellter Mülleimer am Waldrand, dahinter Rehe](docs/bilder/muelleimer.webp) |
| ![Der Shop mit Verkäuferin von außen](docs/bilder/shop-aussen.webp) | ![Der Kippen-Shop mit Upgrades](docs/bilder/shop.webp) |

## Steuerung

| Taste | Aktion |
|---|---|
| `W` `A` `S` `D` + Maus | Laufen und umsehen |
| `Leertaste` | Springen |
| `Shift` / `Strg` | Sprinten / ducken (halten) |
| `F` | Müll aufheben, Eimer leeren, Lampe schalten, Shop öffnen |
| `B` | Tier rufen oder wegschicken |
| `G` | Mülleimer aufstellen |
| `V` | Ansicht wechseln |
| `Esc` | Einstellungen, Menü schließen |
| `F3` | Debug-Anzeige |

## Aus dem Quellcode starten

1. [Godot 4.7.2](https://godotengine.org/) installieren
2. Dieses Repo klonen
3. In Godot `game/project.godot` importieren und starten

Der erste Start dauert länger, weil Godot die Assets importiert.

## Wie das Spiel entsteht

Idee, Spielkonzept, Entscheidungen und Playtests kommen von mir. Der Code entsteht mit
KI-Agenten (Claude Code), die ich beauftrage und deren Ergebnisse ich im Spiel prüfe.
Das ist hier bewusst offen dokumentiert:

- [Game Design Document](docs/GDD.md): was das Spiel sein will
- [Entscheidungen](docs/DECISIONS.md): was entschieden wurde und warum
- [Aufgaben und Playtest-Protokolle](docs/TASKS.md)
- [CLAUDE.md](CLAUDE.md): Arbeitsregeln für die Agenten und bekannte Fallstricke

Die Welt wird fast vollständig prozedural im Code gebaut, siehe
[`game/scripts/main.gd`](game/scripts/main.gd).

## Assets

3D-Modelle und die meisten Sounds stammen von [Kenney](https://kenney.nl) (CC0). Alle
Quellen und Lizenzen stehen in [docs/ASSETS.md](docs/ASSETS.md).
