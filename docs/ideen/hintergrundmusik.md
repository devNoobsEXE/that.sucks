# Idee: Hintergrundmusik

**Status:** unentschieden — nur gesammelt, nichts festgelegt.

## Worum es ginge

Das Spiel ist derzeit stumm. Musik wäre der billigste Hebel, damit die
Welt sich weniger leer anfühlt — deutlich billiger als mehr Inhalte.

## Was zuerst geklärt werden muss

- **Welcher Tonfall?** Das GDD beschreibt eine Welt, die vermüllt ist und
  langsam sauber wird. Gemütlich-entspannt zieht in eine ganz andere
  Richtung als leicht bedrückend.
- **Reagiert die Musik auf den Zustand?** Verdreckte Zone dumpfer, saubere
  Zone offener — das wäre der interessante Fall, aber auch der teurere.
- **Ein Stück oder mehrere?** Ein einzelner Loop nervt nach zwanzig Minuten.
- **Lautstärkeregler** fehlt bisher im Optionsmenü und müsste mit.

## Lizenzfrage

Alle bisherigen Assets sind CC0 (Kenney). Musik müsste demselben Maßstab
genügen — siehe `docs/ASSETS.md`. **Nichts beschaffen ohne Freigabe.**

## Aufwand, grob

Klein bis mittel. Ein `AudioStreamPlayer` in `main.gd` plus Lautstärke im
Optionsmenü ist überschaubar. Zustandsabhängige Musik wäre deutlich mehr.

## Nächster Schritt

Nutzer entscheidet über Tonfall, dann erst Suche nach passenden CC0-Stücken.
