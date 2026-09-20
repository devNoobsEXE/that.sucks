# Idee: Multiplayer

**Status:** unentschieden — nur gesammelt, nichts festgelegt.

## Worum es ginge

Mehrere Spieler laufen durch dieselbe Welt und sammeln Müll. Offen ist,
ob das überhaupt zur Grundidee passt: das Spiel lebt bisher davon, dass
die Welt langsam sauberer wird — zu zweit geht das doppelt so schnell.

## Was zuerst geklärt werden muss

- **Kooperativ oder gegeneinander?** Zusammen aufräumen fühlt sich anders
  an als ein Wettrennen um den Müll.
- **Wer hostet?** Eigener Server kostet Geld und Pflege. Peer-to-Peer über
  Godots `ENetMultiplayerPeer` wäre billiger, aber der Host bestimmt alles.
- **Was passiert mit dem Spielstand?** Level und Upgrades liegen aktuell in
  `user://`, also lokal. Bei zwei Spielern ist unklar, wessen Fortschritt gilt.
- **Passanten und Tiere** laufen heute rein lokal ohne Physik
  (siehe Fallstricke in CLAUDE.md). Die müssten synchronisiert werden,
  sonst sieht jeder Spieler anderen Müll an anderen Stellen.

## Aufwand, grob

Groß. `main.gd` baut die komplette Welt zur Laufzeit im Code auf und kennt
den Begriff „anderer Spieler" an keiner Stelle. Das ist kein Feature, das
man nebenbei einschiebt.

## Nächster Schritt

Entscheidung des Nutzers, ob das überhaupt verfolgt wird — vorher lohnt
keine weitere Recherche.
