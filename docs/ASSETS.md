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

**Bezugsquelle:** <https://kenney.nl/assets> — die Packs wurden als ZIP heruntergeladen
und entpackt. Die `pack.zip` liegt in einigen Ordnern noch daneben (siehe TASKS.md,
Aufräumpunkt).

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
| `sky_3d` | MIT, © 2023-2026 Cory Petkovsek u. a. | Tag/Nacht-Himmel | installiert, **im Spiel nicht verwendet** — `main.gd` baut den Himmel selbst |
| `terrain_3d` | MIT, © 2023-2026 Cory Petkovsek, Roope Palmroos u. a. | Höhenbasiertes Terrain | installiert, **im Spiel nicht verwendet** — Boden ist eine Box, Hügel sind prozedurale Meshes |

Beide ungenutzten Addons kosten zusammen rund 65 MB. Ob sie bleiben, ist eine offene
Entscheidung (siehe [TASKS.md](TASKS.md)).

### Demo-Texturen im terrain_3d-Addon

`idle-game/demo/assets/textures/` enthält Texturen von **ambientCG**, ebenfalls **CC0**
(<https://docs.ambientcg.com/license/>): Ground037 (Gras), Rock030, Rock023 (Fels/Klippe)
sowie zwei Prototyp-Raster. Teil der Addon-Demo, vom Spiel nicht benutzt.

## Selbst erzeugte Inhalte

| Inhalt | Wo | Anmerkung |
|---|---|---|
| Aufsammel- und Level-up-Sound | `main.gd`, `create_pickup_sound()` / `create_levelup_sound()` | zur Laufzeit als `AudioStreamWAV` berechnet, keine Audiodateien im Projekt |
| Hügel, See, Ufer, Zigarettenstummel, Wege | `main.gd`, prozedurale Meshes | keine externe Quelle |

## Gesuchte Assets (noch nicht beschafft — brauchen Freigabe)

Aus dem bisherigen Backlog, in den Kenney-Packs nicht vorhanden:

- Gegenstände zum In-der-Hand-Tragen (Mülleimer, Werkzeug)
- Detaillierteres Zigarettenstummel-Modell
- Richtiges Schild-/Ladentisch-Modell für den Shop
- Kleine Häuser **mit Wänden** (die vorhandenen Hütten sind offene Gerüste)

Mögliche Quellen zum Stöbern: weitere Kenney-Packs (Nature Kit, Furniture Kit),
Poly Pizza, Quaternius — jeweils CC0. **Erst nach Freigabe.**
