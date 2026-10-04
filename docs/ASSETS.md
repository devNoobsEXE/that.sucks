# Assets

Quelle, Lizenz und Status je Asset. Gepflegt vom `asset`-Agenten.

**Regel:** Nichts wird beschafft, erzeugt oder gekauft ohne Freigabe des Nutzers.
Neu hinzugekommene Assets werden hier eingetragen, **bevor** sie im Code verwendet werden.

## Lizenzlage auf einen Blick

Alles im Projekt ist **CC0** (Assets) oder **MIT** (Addons) — also kommerziell nutzbar,
keine Namensnennung zwingend erforderlich. Es gibt aktuell **keine problematische Lizenz**
und keine Assets ungeklärter Herkunft.

## 3D-Assets — Kenney (alle CC0)

Geprüft am 2026-09-19 anhand der mitgelieferten `License.txt` in jedem Pack.
Lizenztext jeweils: *Creative Commons Zero (CC0)* —
<http://creativecommons.org/publicdomain/zero/1.0/>.
Nutzung für private, bildungs- und **kommerzielle** Zwecke erlaubt.
Namensnennung („Kenney" / www.kenney.nl) ist **erwünscht, aber nicht Pflicht**.

| Pack | Ordner | Verwendet für | Status |
|---|---|---|---|
| Mini Forest (1.0) | `assets/kenney_mini_forest/` | Bäume, Felsen, Steine, Pflanzen, Zaun, Hütten-Bauteile, Boden-Patches | aktiv |
| Mini Characters (1.0) | `assets/kenney_mini_characters/` | 12 Spielerfiguren, Passanten, Verkäufer, Einsiedler | aktiv |
| Mini Market (1.0) | `assets/kenney_mini_market/` | Shop/Marktstand, Tresen, Deko | aktiv |
| Cube Pets (1.0) | `assets/kenney_cube_pets/` | Hund, Katze, Fuchs, Hase, Reh, Schwein | aktiv |
| Food Kit | `assets/kenney_food_kit/` | Marktstand-Deko, Essensmüll (Apfel, Banane, Burger) | aktiv |
| Furniture Kit (2.0) | `assets/kenney_furniture_kit/` | Mülleimer (`trashcan.glb`); nur der GLB-Ordner, `License.txt` und Vorschaubild übernommen. Am 2026-10-04 von kenney.nl geladen, Lizenzdatei gelesen: CC0 | neu, wird mit `feature/muelleimer` eingebaut |

**Bezugsquelle:** <https://kenney.nl/assets> — die Packs wurden als ZIP heruntergeladen und
entpackt. Die Archive selbst sind am 2026-09-19 entfernt worden (siehe unten); die
`License.txt` liegt in jedem Pack-Ordner ausgepackt daneben.

### `assets/models/` — Arbeitskopien

Einzelne GLB-Dateien, die aus den Packs oben herauskopiert wurden, damit `main.gd` kurze,
stabile Pfade hat. **Keine eigene Quelle** — Lizenz und Herkunft entsprechen dem jeweiligen
Kenney-Pack. Enthält u. a. `tree.glb`, `tree-high.glb`, `rocks-high.glb`, `rocks-low.glb`,
`stones.glb`, `plant.glb`, `fence.glb`, `building-structure.glb`, `building-platform.glb`,
`building-roof.glb`, `patch-dirt.glb`, `patch-grass.glb`, `character-archer.glb` sowie die
Unterordner `characters/`, `pets/`, `food/`, `Textures/`.

## Addons (alle MIT)

| Addon | Version/Quelle | Zweck | Status |
|---|---|---|---|
| `godot_ai` | MIT, © 2025 Godot AI contributors | MCP-Brücke Godot-Editor ↔ KI-Client. Liefert Screenshots und Eingabe-Injection aus dem laufenden Spiel | **installiert und aktiv** (Autoload `_mcp_game_helper`), MCP-Verbindung aber noch nicht eingerichtet |

Es bleibt genau ein Addon. `sky_3d` und `terrain_3d` sind am 2026-09-19 entfernt worden,
siehe unten.

### Entfernt am 2026-09-19

Auf Entscheidung des Nutzers („alles Ungenutzte raus"), Begründung in
[DECISIONS.md](DECISIONS.md):

| Was | Umfang | Warum |
|---|---|---|
| `addons/sky_3d` | 12 MB | Die feste Tageszeit (GDD, Abschnitt 6) nimmt dem Addon den Zweck |
| `addons/terrain_3d` | 56 MB | Vom Spiel nie angefasst — Boden ist eine Box, Hügel sind prozedurale Meshes |
| `demo/` | 25 MB | Fremd-Demo des terrain_3d-Addons. Darin lagen die ambientCG-Texturen (CC0, <https://docs.ambientcg.com/license/>): Ground037, Rock030, Rock023 und zwei Prototyp-Raster |
| `pack.zip` in fünf Kenney-Ordnern | 12 MB | Inhalt liegt entpackt daneben, `License.txt` bleibt. Verloren gehen nur FBX-Dubletten der vorhandenen GLB-Modelle |

Alles davon ist CC0 oder MIT und bei der jeweiligen Quelle wieder herunterladbar; in der
Git-Historie bleibt es ohnehin erhalten.

## Selbst erzeugte Inhalte

| Inhalt | Wo | Anmerkung |
|---|---|---|
| Aufsammel- und Level-up-Sound | `main.gd`, `create_pickup_sound()` / `create_levelup_sound()` | zur Laufzeit als `AudioStreamWAV` berechnet, keine Audiodateien im Projekt |
| Hügel, See, Ufer, Zigarettenstummel, Wege | `main.gd`, prozedurale Meshes | keine externe Quelle |

## Gesuchte Assets (noch nicht beschafft — brauchen Freigabe)

**Recherchiert am 2026-09-20** durch den `asset`-Agenten. Beschafft ist nach wie vor
nichts — Arbeitsregel 7 gilt, der Nutzer gibt **je Punkt einzeln** frei.

| Lücke | Kandidat | Lizenz | Stilrisiko | Aufwand |
|---|---|---|---|---|
| ~~Mülleimer~~ | **beschafft am 2026-10-04**, siehe oben | CC0 | — | Ursprungshöhe messen |
| Häuser mit Wänden | **schon da**: `kenney_mini_market/wall*.glb`, `floor.glb`, `column.glb` | CC0 | offen — Laden-Wände an Forest-Hütten | nur Code + Messen, **kein Download** |
| Schild / Ladentresen | erst im vorhandenen Mini-Market-Ordner nachsehen (20 Objekte, nirgends einzeln gelistet) | CC0 | — | Sichtung |
| Werkzeug / Trage-Gegenstände | Kenney **Survival Kit** oder Quaternius **Survival Pack** (Axt, Schaufel, Rucksack, Messer) | CC0 bzw. QAL | gering | **hoch** — Bone-Attachment an die Hand nötig |
| Zigarettenstummel | nichts Passendes kostenlos; nur Sketchfab-Einzelstücke, meist fotorealistisch | fremd, uneinheitlich | **am höchsten** — man sieht es aus nächster Nähe | Empfehlung: nicht extern, sondern das prozedurale Mesh verfeinern |

### ⚠️ Lizenz-Korrektur: Quaternius ist nicht mehr CC0

Eine frühere Fassung dieser Datei nannte Kenney, Poly Pizza und Quaternius pauschal „jeweils
CC0". Das stimmt für Quaternius **nicht mehr**: dort gilt inzwischen eine eigene
**Quaternius Asset License** — kommerzielle Nutzung erlaubt, keine Namensnennungspflicht,
aber **kein Weiterverkauf als Einzel-Asset**. Für dieses Projekt unproblematisch.

Aggregatoren wie **Poly Pizza** sind grundsätzlich gemischt: CC0 und CC-BY stehen dort
nebeneinander, je Modell einzeln getaggt, und für gespiegelte Quaternius-Modelle steht
teils noch das veraltete „CC0". **Maßgeblich ist immer die Lizenzdatei im
heruntergeladenen Paket**, nicht die Angabe auf der Sammelseite und nicht der Ruf einer
Quelle von früher.

### Sounds

Für die synthetisierten Platzhalter (`create_pickup_sound()`, `create_levelup_sound()`)
und für Hintergrundmusik/Ambiente ist **noch keine Quelle gesucht worden**. Steht als
eigener Punkt in [TASKS.md](TASKS.md) unter *Jetzt*.
