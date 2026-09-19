# Eingriffe

Protokoll: wann und warum der Nutzer eingreifen musste, weil ein Agent etwas übersehen,
falsch verstanden oder eigenmächtig entschieden hat.

Das ist **keine Fehlerliste zum Abhaken**, sondern eine Lernquelle: Wiederholt sich ein
Muster, gehört daraus eine Regel in die [CLAUDE.md](../CLAUDE.md) oder ein Eintrag unter
*Bekannte Fallstricke*.

**Für Agenten:** Diese Datei nicht schönen. Ein ehrlich protokollierter Fehlgriff ist
mehr wert als ein sauberes Protokoll. Neueste Einträge oben.

Format:

```
## JJJJ-MM-TT — Kurztitel
**Was schiefging:**
**Warum der Agent es nicht gesehen hat:**
**Wie es aufgefallen ist:**
**Konsequenz:**   (Regel, Fallstrick-Eintrag, Aufgabe — oder: keine)
```

---

*Noch keine Einträge seit Einführung dieses Protokolls (2026-09-19).*

---

# Nachträglich erfasst

Rekonstruiert am 2026-09-19 aus der alten `idle-game/TODO.md`. Die Einzelheiten stimmen,
die genauen Daten sind nicht überliefert — alles davor fiel in den Zeitraum bis
`prototyp-v1`.

## vor 2026-09-19 — Wiederholte Bugrunden aus aufgenommenen Spielsitzungen

**Was schiefging:** In mindestens drei Runden fand der Nutzer beim Spielen Fehler, die
der Agent für erledigt gehalten hatte: Zaunpfosten, die nicht zusammenpassten (drei
Anläufe bis es saß), ein Hügel mit Karo-Muster, ein Hügel mitten im Teich, Wege durch
Häuser und durch den See, schwebende Tiere, Risse zwischen Wegkacheln, Rehe die
ineinanderliefen.

**Warum der Agent es nicht gesehen hat:** Er hat das Spiel nie laufen sehen. Alles war
rechnerisch geprüft — Abstände, Belegungslisten, Koordinaten — und rechnerisch auch
korrekt. Sichtbar falsch war es trotzdem. Bei den Zaunpfosten kam hinzu, dass die
Modellgeometrie *angenommen* statt gemessen wurde.

**Wie es aufgefallen ist:** Der Nutzer nahm Spielsitzungen auf und kommentierte dabei
laut mit. Mehrere Funde standen **nur im Ton**, nicht im Bild.

**Konsequenz:**
- `playtest`-Agent im Mitschau-Modus (siehe [DECISIONS.md](DECISIONS.md))
- Konvention „Maße werden gemessen, nicht geschätzt" in der CLAUDE.md
- Eigener Abschnitt *Ungeprüft* in [TASKS.md](TASKS.md) — was nicht live gesehen wurde,
  gilt nicht als fertig

## vor 2026-09-19 — Agent baute nach veralteten Koordinaten weiter

**Was schiefging:** Passanten liefen nach hartkodierten Alt-Koordinaten, nachdem die
Karte umgebaut worden war.

**Warum der Agent es nicht gesehen hat:** Die Koordinaten standen doppelt im Code —
einmal als Wegdefinition, einmal hartkodiert in der NPC-Logik. Beim Kartenumbau wurde
nur die eine Stelle angefasst.

**Konsequenz:** Aufgenommen als Muster: doppelt gehaltene Werte sind ein Warnsignal.
Der `reviewer` prüft gezielt darauf.

## vor 2026-09-19 — Wiederholtes Nachbessern statt Ursachensuche

**Was schiefging:** Mehrere Probleme brauchten zwei bis drei Anläufe, weil jeweils das
Symptom kuriert wurde (Zaun verschieben, Tiere anheben) statt die Ursache zu suchen
(Pfostengeometrie ausmessen, Ursprungshöhe pro Modell prüfen).

**Warum der Agent es nicht gesehen hat:** Nach einer plausibel klingenden Korrektur
wirkte die Sache erledigt — ohne Gegenprobe im Spiel fiel nicht auf, dass sie es nicht war.

**Konsequenz:** Regel „im Zweifel nachfragen statt raten" in der CLAUDE.md; der
`playtest`-Agent gleicht gezielt gegen die Liste *Ungeprüft* ab.
