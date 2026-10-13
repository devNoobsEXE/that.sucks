extends Node3D

const CIGARETTE_SCENE = preload("res://scenes/cigarette.tscn")
const PLAYER_SCENE = preload("res://scenes/player.tscn")
const WORLD_SIZE = 100.0
## Sicherheitsventil, kein Normalzustand: ab hier werfen die Passanten nichts mehr weg. Lag
## früher bei 50 und war zusammen mit dem alten Auto-Spawner dauernd erreicht - dadurch hat
## kein Passant mehr geworfen und die ganze Wegwerf-Inszenierung blieb unsichtbar.
##
## Am 2026-09-23 von 110 auf 140 angehoben, weil die Wurfhäufigkeit im selben Zug verdoppelt
## wurde (NPC_DROP_INTERVAL_MIN/MAX). Die 110 liessen vom Grundbestand 50 aus rund fünf
## Minuten Nachschub zu; bei 23 Stück pro Minute wären es nur noch 2,6 gewesen. 140 stellt die
## alte Luft von gut vier Minuten wieder her, in denen der Spieler nichts aufsammeln muss.
##
## Der saubere Weg wäre ein anderer: am Limit das ÄLTESTE Stück weit weg vom Spieler ersetzen,
## statt das Werfen ganz einzustellen. Dann bliebe die Inszenierung sichtbar und die Zahl
## trotzdem gedeckelt. Das ist eine Entscheidung und keine Reparatur - steht als Aufgabe.
const MAX_CIGARETTES = 140
## Grundbestand beim Start und nach "Neues Spiel" - alles Weitere kommt von den Passanten.
const INITIAL_LITTER_COUNT = 50

const TREE_MODEL = preload("res://assets/models/tree.glb")
const TREE_HIGH_MODEL = preload("res://assets/models/tree-high.glb")
const PLANT_MODEL = preload("res://assets/models/plant.glb")
const FENCE_MODEL = preload("res://assets/models/fence.glb")
const PATCH_DIRT_MODEL = preload("res://assets/models/patch-dirt.glb")
const EMPLOYEE_MODEL = preload("res://assets/models/characters/character-employee.glb")
const CASH_REGISTER_MODEL = preload("res://assets/models/characters/cash-register.glb")

# 12 Charaktervarianten - für Spielerauswahl, NPCs und später Multiplayer-Skins
const CHARACTER_MODELS = [
	preload("res://assets/models/characters/character-male-a.glb"),
	preload("res://assets/models/characters/character-male-b.glb"),
	preload("res://assets/models/characters/character-male-c.glb"),
	preload("res://assets/models/characters/character-male-d.glb"),
	preload("res://assets/models/characters/character-male-e.glb"),
	preload("res://assets/models/characters/character-male-f.glb"),
	preload("res://assets/models/characters/character-female-a.glb"),
	preload("res://assets/models/characters/character-female-b.glb"),
	preload("res://assets/models/characters/character-female-c.glb"),
	preload("res://assets/models/characters/character-female-d.glb"),
	preload("res://assets/models/characters/character-female-e.glb"),
	preload("res://assets/models/characters/character-female-f.glb"),
]
# Anzeigenamen für die Charakterauswahl, Reihenfolge passend zu CHARACTER_MODELS
const CHARACTER_NAMES = [
	"Max", "Ben", "Leo", "Finn", "Paul", "Tom",
	"Mia", "Emma", "Lena", "Anna", "Lea", "Nina",
]
# Charaktermodelle sind ca. 0.7 Einheiten hoch, Spielerkapsel 1.4 -> Faktor 2
const CHARACTER_SCALE = 2.0
const PLAYER_CAPSULE_HEIGHT = 1.4
const BUILDING_STRUCTURE_MODEL = preload("res://assets/models/building-structure.glb")
const BUILDING_ROOF_MODEL = preload("res://assets/models/building-roof.glb")

# Tiere - lockern die Map auf, laufen frei in einem Heimatradius herum
const PET_MODELS = [
	preload("res://assets/models/pets/animal-dog.glb"),
	preload("res://assets/models/pets/animal-cat.glb"),
	preload("res://assets/models/pets/animal-fox.glb"),
	preload("res://assets/models/pets/animal-bunny.glb"),
	preload("res://assets/models/pets/animal-deer.glb"),
	preload("res://assets/models/pets/animal-pig.glb"),
]
# Alle Modelle sind im GLB nahezu gleich groß aufgebaut (H 1.70-2.13) - die Skalierung hier
# gibt ihnen erst eine art-gerechte Größe: Reh > Hund > Schwein > Fuchs > Katze > Hase,
# insgesamt großzügig bemessen, damit sie neben den großen Bäumen/Häusern nicht untergehen.
# Reihenfolge passend zu PET_MODELS: dog, cat, fox, bunny, deer, pig
const PET_SCALES = [0.56, 0.32, 0.41, 0.21, 0.71, 0.50]
# Y-Versatz je Tierart, in MODELL-Einheiten (wird beim Spawnen mit pet_scale multipliziert).
# Reihenfolge passend zu PET_MODELS: dog, cat, fox, bunny, deer, pig.
# Aktuell braucht KEINS der sechs Modelle einen Versatz. Es bleibt trotzdem ein Array und kein
# einzelner Wert: Die Modelle kommen aus verschiedenen Packs, das nächste kann anders gebaut
# sein - und genau dafür ist die Liste da.
#
# Korrigiert am 2026-09-23 (Playtest: "die Rehe sind zu hoch"). Hier stand für das Reh 0.30,
# begründet mit: "NUR das Reh-Modell beginnt tatsächlich bei Y=-0.30 (Beinspielraum fürs
# Animieren)". Nachgemessen stimmt das nicht:
#   - Ruhepose: Das Reh beginnt bei Y=0.0000, genau wie Hund/Katze/Fuchs/Hase/Schwein.
#   - Über die vollen idle- und walk-Zyklen in 21 Schritten abgetastet liegt der tiefste Punkt
#     des Rehs bei -0.0365 - exakt derselbe Wert wie beim Hund. Kein Sonderfall, nirgends.
# Die 0.30 haben das Reh also um 0.30 x 0.71 = 0,213 m angehoben, bei 1,415 m Gesamthöhe rund
# 15 % seiner selbst. Genau das war im Spiel zu sehen.
# Die Modelle haben keine Skelette - sie werden über Node-Transforms animiert. Wer hier
# nachmisst, muss deshalb die Transform-Kette mitrechnen, nicht nur mesh.get_aabb() lesen.
const PET_Y_OFFSETS = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
# Radius, in dem ein GERUFENES Tier frei um den Spieler herumstreifen darf, statt stur
# hinterherzulaufen (update_pet_follow()). Nutzer am 2026-09-20: "Die müssen ja nur in meiner
# Range sein."
#
# Bis zum 2026-09-23 war das ZUGLEICH die Rufweite in find_nearby_pet() - ein Wert mit zwei
# Bedeutungen, dasselbe Muster, das bei occupied_positions zweimal zugeschlagen hat. Wer nur
# "die Rufweite ändern" wollte, verstellte damit unbemerkt das Umherstreifen, das der Nutzer
# am 2026-09-22 ausdrücklich abgenommen hatte. Die Rufweite steht jetzt eigenständig direkt
# darunter; dieser Wert bedeutet nur noch das Streifen.
# PET_FOLLOW_RESUME_DISTANCE weiter unten hängt an DIESER Bedeutung, nicht an der Rufweite.
const PET_FOLLOW_DISTANCE = 6.0
# Rufweite: So nah muss man an Hund oder Katze heran, um sie mit B zu rufen. Nutzer am
# 2026-09-23: "Man muss wirklich zu den beiden hingehen und dann auf B drücken. Das ist
# vielleicht sogar jetzt noch ein bisschen zu weit - ich würde das so weit machen, ähnlich wie
# beim Shop." Vorher 6.0, also das Dreifache.
#
# Warum 2.0 und nicht die 3.0 von SHOP_INTERACT_RANGE, obwohl der Shop das genannte Maß ist:
# In dessen 3,0 m steckt der 2,6 m breite Marktstand mit drin, davor bleiben nur rund 1,7 m
# freier Raum. Ein Hund ist keine Bude - bei 2.0 ist der Weg, den man tatsächlich zurücklegen
# muss, derselbe. 3.0 hätten sich am Tier spürbar weiter angefühlt als am Shop.
# Nebenbei ist es exakt PICKUP_RADIUS_BASE: "F an einer Kippe" und "B am Hund" fühlen sich
# damit gleich an. Vorschlag, im Spiel zu beurteilen.
const PET_CALL_RANGE = 2.0
# Hysterese zu PET_FOLLOW_DISTANCE (reviewer-Befund 2026-09-20, "schwer"): Ohne einen
# niedrigeren Rückkehr-Schwellwert kippte update_pet_follow() sofort wieder in den
# Aufschließ-Zweig, sobald ein frisch gewähltes Wanderziel (bis zu wander_radius = 5.0 vom
# GERADE AKTUELLEN Spielerstandort entfernt) beim Ablaufen den inzwischen weitergelaufenen
# Spieler wieder aus PET_FOLLOW_DISTANCE trug - gemessen pendelte sich der Abstand bei 5,9 m
# ein statt frei zu wandern. Deutlich niedriger als PET_FOLLOW_DISTANCE (hier: die Hälfte),
# damit ein frisches Wanderziel Luft hat, bevor der nächste Aufschließ-Zyklus ausgelöst wird.
# Seit 2026-10-04 kein Vorschlag mehr: Der Nutzer hat das Mitstreifen als Ganzes abgenommen.
const PET_FOLLOW_RESUME_DISTANCE = 3.0
# Hund und Katze sollen mitkommen können, aber jetzt als freies Umherstreifen um den Spieler
# statt als starres Hinterhertrotten (Nutzer, 2026-09-20: "Die sollen ja auch ein bisschen frei
# rumlaufen, dass sie auch um mich herumlaufen können.").
#
# Vorher lief update_pet_follow() JEDEN Frame auf den Spieler zu und klemmte den Schritt auf
# den Restabstand zu einer festen Stopp-Distanz (1,8 m) - das Tier blieb dadurch dauerhaft
# exakt auf dieser Distanz kleben, egal wie hoch dieser Wert hier gewählt war (vom reviewer
# nachgerechnet: die Klebrigkeit hing nur am VORZEICHEN des Überschusses über dem Gehtempo,
# nicht an seiner Höhe - ein früherer Kommentar hier behauptete fälschlich das Gegenteil).
# Die feste Stopp-Distanz ist mit diesem Umbau komplett entfallen, es gibt keinen Ersatzwert.
#
# COMPANION_FOLLOW_SPEED bedeutet jetzt etwas anderes: nur noch die Aufschließ-Geschwindigkeit,
# wenn ein Begleittier den Radius PET_FOLLOW_DISTANCE gesprengt hat (Spieler sprintet los, oder
# das Tier war gerade zu einem eigenen Wanderziel unterwegs, das jetzt zu weit weg liegt) -
# siehe update_pet_follow(). Innerhalb des Radius wandert es stattdessen mit seiner eigenen,
# gemütlichen Wander-Geschwindigkeit (pet_data.speed, 1,0-1,8) frei umher, siehe
# update_wandering_pet().
#
# Der bisherige Wert 6,6 (10 % über dem Grundtempo SPEED = 6.0) war fürs Dauer-Hinterherlaufen
# gedacht und dafür richtig bemessen - fürs seltenere, zügige Aufschließen ist er zu behäbig.
# Vom Nutzer am 2026-10-04 bestätigt: 9.0, rund 50 % über dem Grundtempo. Richtigstellung
# (reviewer-Befund 2026-09-20): 9,0 m/s sind 32 km/h, also voller Lauf, KEIN Trab - ein Hundetrab
# liegt bei 3-4 m/s. Die Zahl bleibt vertretbar (ein aufgeregt zum Halter zurückrennendes Tier),
# nur die vorherige Begründung "trabender Hund" war falsch. Bleibt unter dem maximal möglichen
# Spielertempo mit Laufschuhen+Sprint (10,08): wer aktiv wegsprintet, hängt sein Tier damit
# durchaus ab, wie im echten Leben. Läuft weiterhin mit der "walk"-Animation (siehe
# update_pet_follow()) - beide Tiermodelle haben zwar eine "run"-Animation, die ist hier
# absichtlich NICHT nachgerüstet: spawn_pet() setzt LOOP_LINEAR bisher nur für idle/walk, "run"
# bräuchte das zusätzlich (Fallstrick "Animationen laufen nur einmal"), und das Aussehen bei
# vollem Tempo war nicht Teil dieser Aufgabe.
const COMPANION_FOLLOW_SPEED = 9.0
const DEER_FLEE_DISTANCE = 9.0
const DEER_FLEE_SPEED = 5.5
const DEER_FLEE_HOP_DISTANCE = 11.0
# Hasen weichen nur kurz aus (kleiner Hopser), Rehe sprinten weit und schnell weg
const RABBIT_FLEE_DISTANCE = 5.0
const RABBIT_FLEE_SPEED = 3.2
const RABBIT_HOP_DISTANCE = 3.0

const TURN_SPEED = 8.0

const FOX_DETECT_RADIUS = 12.0
const FOX_CHASE_SPEED = 6.5
const FOX_CATCH_DISTANCE = 1.3
const FOX_HUNT_COOLDOWN = 8.0

# Zonen, in denen sich bestimmte Tierarten aufhalten (Mittelpunkt + Radius)
const FOREST_ZONE_CENTER = Vector3(32, 0, 30)
const FOREST_ZONE_RADIUS = 16.0
const MEADOW_ZONE_CENTER = Vector3(24, 0, -30)
const MEADOW_ZONE_RADIUS = 13.0
# Schweinegehege: lehnt mit seiner Westseite an der rechten Wand eines Dorfhauses (Nutzer
# 2026-10-06: "kannst du gerne an ein Haus ransetzen, das wirkt schöner zusammen"). Mittelpunkt
# und Zone entstehen in setup_map_layout() aus diesem Haus, siehe pig_pen.
const PIG_PEN_HOST_HOUSE = 5
const PIG_PEN_CELLS_X = 3
const PIG_PEN_CELLS_Z = 2
const POND_CENTER = Vector3(20, 0, -4)
const POND_RADIUS = 9.0
# Der Weg berührt den See hier, etwas außerhalb des Ufers, statt mittendurch zu führen
## Deutlich weiter nördlich als vorher (30,5) - die alte Position lag so nah am See, dass der
## Weg sichtbar über das Ufer lief (per Video-Transkript bestätigt: "Der Weg führt auch immer
## noch durch den See durch"). Von hier aus bleibt die direkte Linie vom Marktstand klar
## nördlich der Uferlinie.
const LAKE_WAYPOINT = Vector3(34, 0, 16)
# Überlappt bewusst mit der Wiese (nach Nutzer-Skizze) - der Fuchs jagt schließlich dort,
# wo die Hasen sind.
const FOX_ZONE_CENTER = Vector3(8, 0, -30)
const FOX_ZONE_RADIUS = 9.0
# Bewusst weit ab vom Wegenetz - eine einsame Hütte für einen Einsiedler
const HERMIT_HUT_POS = Vector3(38, 0, -40)

const SHOP_ROUNDABOUT_RADIUS = 4.5

# Deko-Requisiten für den Marktstand - jedes Objekt braucht seine eigene Skalierung,
# da die Roh-Modelle stark unterschiedliche Größen haben (Fass 0.68 hoch, Brot nur 0.04 hoch).
const FOOD_CARROT = preload("res://assets/models/food/carrot.glb")
const FOOD_BARREL = preload("res://assets/models/food/barrel.glb")

# Das Fass ist die einzige Shop-Requisite, die groß genug ist, dass man sie umläuft statt
# durchquert. Halbe Breite direkt aus der GLB vermessen (0,38 Modell-Einheiten) mal der
# Platzierungs-Skalierung 1,9 = 0,722 m, plus 0,35 m für die halbe Breite dessen, der da
# herumläuft - Anhalt ist die Spielerkapsel mit Radius 0,32.
const BARREL_BLOCK_RADIUS = 1.07
# Kollisionszylinder des Fasses in MODELL-Einheiten (barrel.glb vermessen: Breite 0,76 in X,
# 0,68 in Z, Höhe 0,679, Ursprung mittig an der Unterkante). Der größere Wert gilt, damit
# nichts in der Tonne steckt. Der Zylinder hängt am skalierten Fass und wird mitskaliert -
# deshalb nicht durch die Platzierungs-Skalierung teilen oder malnehmen.
const BARREL_MODEL_RADIUS = 0.38
const BARREL_MODEL_HEIGHT = 0.68

# Müll-Modelle aus dem Food Kit (CC0), direkt aus dem Kit geladen. Maße vermessen (Breite x
# Höhe x Tiefe in Modell-Einheiten, Ursprung mittig an der Unterkante):
# zerdrückte Dose 0,25 x 0,18 x 0,25 / Riegelpapier 0,29 x 0,08 x 0,12 /
# Schokopapier 0,29 x 0,06 x 0,20 / leere Pommestüte 0,16 x 0,24 x 0,27 /
# flache Tüte 0,65 x 0,19 x 0,47. Zum Vergleich: die Kippe ist 0,34 lang.
const LITTER_CAN = preload("res://assets/kenney_food_kit/Models/GLB format/soda-can-crushed.glb")
const LITTER_CANDY_WRAPPER = preload("res://assets/kenney_food_kit/Models/GLB format/candy-bar-wrapper.glb")
const LITTER_CHOCOLATE_WRAPPER = preload("res://assets/kenney_food_kit/Models/GLB format/chocolate-wrapper.glb")
const LITTER_FRIES = preload("res://assets/kenney_food_kit/Models/GLB format/fries-empty.glb")
const LITTER_BAG = preload("res://assets/kenney_food_kit/Models/GLB format/bag-flat.glb")

# Echte Modellmaße, direkt aus den GLB-Dateien ausgelesen. Fast alle Modelle haben ihren
# Ursprung bereits an der Unterkante (Y beginnt bei 0) und brauchen daher keinen Höhenversatz.
const STRUCTURE_HEIGHT = 1.0

# Jede Zaun-Kachel hat zwei eigene Pfosten (bei lokalem X ≈ ∓0.31 bis ∓0.54) statt nur einem
# an der Kante - direkt aus den Vertex-Positionen der fence.glb vermessen (nicht nur die
# Bounding-Box, sondern gezielt die Vertices mit nennenswerter Tiefe = Pfosten-Querschnitt,
# getrennt von den dünnen Seil-Vertices in der Mitte). Bei diesem Versatz deckt sich der
# rechte Pfosten einer Kachel exakt mit dem linken Pfosten der nächsten.
const FENCE_POST_MERGE_STEP = 0.85
# Abstand von der Kachel-Mitte bis zur äußeren Kante ihres eigenen Pfostens (ebenfalls
# vermessen: Pfosten reichen bis X = ∓0.5393) - für die Ecken-Berechnung in create_fence_wall().
const FENCE_POST_HALF_WIDTH = 0.5393
const FENCE_SCALE = 4.0

const TREE_SCALE = 2.7
const TREE_HIGH_SCALE = 2.4
const BUSH_SCALE = 3.5
const SHOP_SCALE = 2.6
# Halbe Diagonale des Shop-Modells in MODELL-Einheiten, direkt aus den GLB-Vertexdaten
# vermessen: building-structure.glb ist 1,0 x 1,0 (halbe Diagonale 0,7071). Es bekommt in
# spawn_model() Kollision, das Dach nicht. Wer das Modell tauscht, misst nach (Konvention
# "Maße werden gemessen, nicht geschätzt"). Die Dorfhäuser rechnen anders, siehe HOUSE_CELL.
const STRUCTURE_HALF_DIAGONAL = 0.7071

# --- Dorfhäuser aus dem Fantasy Town Kit (CC0) ---------------------------------------------
# Jedes Wandteil des Kits belegt genau EINE Zelle (x/z -0,5...0,5, Höhe 0...1,0, GEMESSEN aus
# den GLB-Vertexdaten); die Wand selbst ist 0,1 dick und sitzt am +x-Rand der Zelle (außen
# ist +x). Das Türloch ist 0,4 breit und 0,75 hoch, das Türblatt ist ein eigener Node "door"
# mit dem Drehpunkt an der Türkante (0,45 / 0 / -0,2). Dach: roof.glb ist ein einseitiges
# Schrägstück, 1 Zelle groß, Oberkante am +x-Rand 0,626 hoch, der niedrige Rand ragt 0,067
# über. Zwei Stücke Rücken an Rücken ergeben ein Giebeldach über zwei Zellen Tiefe.
# Maßstab 2,6: gleich dem Shop (SHOP_SCALE) -> Zelle und Geschoss 2,6 m, Tür 1,95 x 1,04 m.
# Die Spielfigur ist 1,4 m hoch (Kapsel) und 0,64 m breit, passt also mit Luft durch.
const HOUSE_CELL = 2.6
# Alle Häuser sind 2 Zellen tief. Das Dachstück deckt genau eine Zelle Neigung ab; tiefere
# Häuser bekämen zwei Firste nebeneinander. Länge (Breite entlang der Straße) variiert.
const HOUSE_DEPTH_CELLS = 2
const HOUSE_DOOR_OPEN_ANGLE = 90.0
# Abstand Straßenmitte bis Hausfront. Wegkachel 3 m breit -> 1,5 m Weg, 2,5 m Rasen davor,
# auf dem der Stichweg zur Tür läuft.
const HOUSE_SETBACK = 4.0
const HOUSE_STUB_TILE_SCALE = 2.0
const KIT_DIR = "res://assets/kenney_fantasy_town_kit/Models/GLB format/"
const HOUSE_WALLS = {
	"stone": {
		"wall": preload(KIT_DIR + "wall.glb"),
		"door": preload(KIT_DIR + "wall-door.glb"),
		"window": preload(KIT_DIR + "wall-window-glass.glb"),
		"corner": preload(KIT_DIR + "wall-corner.glb"),
		"round": preload(KIT_DIR + "wall-window-round.glb"),
		"shutters": preload(KIT_DIR + "wall-window-shutters.glb"),
		"small": preload(KIT_DIR + "wall-window-small.glb"),
		"cross": preload(KIT_DIR + "wall-detail-cross.glb"),
		"horizontal": preload(KIT_DIR + "wall-detail-horizontal.glb"),
		"diagonal": preload(KIT_DIR + "wall-detail-diagonal.glb"),
	},
	"wood": {
		"wall": preload(KIT_DIR + "wall-wood.glb"),
		"door": preload(KIT_DIR + "wall-wood-door.glb"),
		"window": preload(KIT_DIR + "wall-wood-window-glass.glb"),
		"corner": preload(KIT_DIR + "wall-wood-corner.glb"),
		"round": preload(KIT_DIR + "wall-wood-window-round.glb"),
		"shutters": preload(KIT_DIR + "wall-wood-window-shutters.glb"),
		"small": preload(KIT_DIR + "wall-wood-window-small.glb"),
		"cross": preload(KIT_DIR + "wall-wood-detail-cross.glb"),
		"horizontal": preload(KIT_DIR + "wall-wood-detail-horizontal.glb"),
		"diagonal": preload(KIT_DIR + "wall-wood-detail-diagonal.glb"),
	},
}
# Dach in zwei Neigungen: flach (roof) und steil (roof-high). Je Sorte Mittelstück, Giebelenden
# mit Zierleiste (-left/-right) und die Variante mit Dachfenster (Gaube). GEMESSEN (Vertexdaten,
# Transformkette): Oberkante am +x-Rand 0,626 (flach) bzw. 1,1407 (steil), Steigung 0,607 bzw.
# 1,10 pro Zelleneinheit; roof-window und roof-high-window haben dieselben Maße wie roof.
const HOUSE_ROOFS = {
	"gable": {
		"mid": preload(KIT_DIR + "roof.glb"),
		"left": preload(KIT_DIR + "roof-left.glb"),
		"right": preload(KIT_DIR + "roof-right.glb"),
		"dormer": preload(KIT_DIR + "roof-window.glb"),
		"ridge": 0.626, "slope": 0.607,
	},
	"high": {
		"mid": preload(KIT_DIR + "roof-high.glb"),
		"left": preload(KIT_DIR + "roof-high-left.glb"),
		"right": preload(KIT_DIR + "roof-high-right.glb"),
		"dormer": preload(KIT_DIR + "roof-high-window.glb"),
		"ridge": 1.1407, "slope": 1.10,
	},
}
const HOUSE_CHIMNEY = preload(KIT_DIR + "chimney.glb")
const HOUSE_LANTERN = preload(KIT_DIR + "lantern.glb")
const HOUSE_BANNERS = {
	"banner_red": preload(KIT_DIR + "banner-red.glb"),
	"banner_green": preload(KIT_DIR + "banner-green.glb"),
}
# Eckpfosten (+x/+z-Ecke, 0,37...0,53): gebraucht, wo eine Ecke nicht aus dem fertigen
# wall-corner besteht, weil eine der beiden Wände ein Fenster oder Detail tragen soll.
const HOUSE_CORNER_POST = preload(KIT_DIR + "wall-corner-detail.glb")
# Zaun des Kits fürs Schweinegehege. GEMESSEN (Vertexdaten, Transformkette): jedes Teil belegt wie
# die Wände eine Zelle (z -0,5...0,5), der Zaun sitzt am +x-Rand (x 0,425...0,5) und ist 0,38
# hoch, mit Pfosten an beiden Enden. fence-curved ist ein Viertelbogen mit Armen zum +x- und
# -z-Rand, fence-gate hat 0,4 breite Lücke samt Torblatt (Node "gate", Drehpunkt an der Kante),
# fence-broken liegt bei x 0,245...0,5. Bei Maßstab HOUSE_CELL (2,6): Zaun 0,99 m hoch, Stück 2,6 m
# lang - passend zum Zellraster der Häuser.
const PEN_FENCE = preload(KIT_DIR + "fence.glb")
const PEN_FENCE_GATE = preload(KIT_DIR + "fence-gate.glb")
const PEN_FENCE_CURVED = preload(KIT_DIR + "fence-curved.glb")
const PEN_FENCE_BROKEN = preload(KIT_DIR + "fence-broken.glb")
const HOUSE_FLOOR = preload(KIT_DIR + "planks.glb")
const HOUSE_FLOOR_THICKNESS = 0.06
# --- Möbel aus dem Furniture Kit (Kenney, CC0) ---------------------------------------------
# GEMESSEN: doorway.glb ist 1,01 hoch, unsere Tür 1,95 m -> Maßstab 2,0 (Tür 2,02 m). Dann ist
# der Tisch 0,65 m hoch, der Stuhl 0,94 m, das Einzelbett 1,14 x 2,25 m, das Regal 1,7 m. Der
# zweite Wert je Eintrag sagt, ob das Stück Kollision bekommt (große Stücke ja, Stühle,
# Teppiche, Pflanzen und Kleinkram nicht - sonst bleibt die Kapsel an Stuhlbeinen hängen).
const FURNITURE_DIR = "res://assets/kenney_furniture_kit/Models/GLB format/"
const FURNITURE_SCALE = 2.0
# Lampen sind kleiner als der allgemeine Maßstab (Nutzer 2026-10-14: "die sind vielleicht ein
# bisschen groß"). GEMESSEN im Modell (mal 2,0 = im Spiel): Tischlampe 0,12 x 0,29 x 0,12 (0,24 x 0,58
# x 0,24 m), Stehlampe 0,86 hoch (1,72 m); Nachttisch cabinetBedDrawer 0,53 m hoch und breit,
# Kissenoberkante 0,57 m. Die Tischlampe war damit so hoch wie der Nachttisch selbst, ihr Fuß
# fast halb so breit. Mit 0,7 (Faktor auf 1,4) ist sie 0,41 m hoch und 0,17 m breit: Nachttisch-
# höhe minus ein Viertel, im Rahmen einer echten Nachttischlampe (30-45 cm). Die Stehlampe mit
# 0,85 (1,46 m, 72 % der Türhöhe von 2,02 m) bleibt deutlich unter dem Regal (1,7 m) und über
# dem Bett (0,75 m).
const FURNITURE_SCALE_FACTOR = {"lampTable": 0.7, "lampFloor": 0.85}
# Lampenlicht und Schirmleuchten (Begründung bei add_house_lamp_light). Zahlen sind Vorschläge zum
# Beurteilen im Spiel, nicht gemessen; abgeglichen an Testbildern der Lampenecke in Hof West: mittlere
# Bildhelligkeit vorher 0,435, nachher 0,44, helles Perzentil (p99) 0,77 -> 0,75. Energie 1,5 -> 1,0
# bei Abfall 1,2 -> 0,7 und Lichtquelle 0,3 m vor den Schirm gerückt (weg von der Wand).
const LAMP_LIGHT_ENERGY = 1.0
const LAMP_LIGHT_ATTENUATION = 0.7
const LAMP_LIGHT_FORWARD = 0.3
const LAMP_GLOW_COLOR = Color(1.0, 0.8, 0.5)
const LAMP_GLOW_ENERGY = 1.4
# Reichweite zum Schalten mit F, von der Spielerposition zur Schirmmitte (waagerecht)
const LAMP_SWITCH_RANGE = 1.8
# Echter Schalterklick statt des Interface-Pieptons (toggle_001 war ein Ton, kein Klick; Nutzer 2026-10-14).
const SOUND_LAMP_SWITCH = preload("res://assets/kenney_rpg_audio/Audio/metalClick.ogg")
const FURNITURE = {
	"bedSingle": [preload(FURNITURE_DIR + "bedSingle.glb"), true],
	"bedDouble": [preload(FURNITURE_DIR + "bedDouble.glb"), true],
	"table": [preload(FURNITURE_DIR + "table.glb"), true],
	"tableRound": [preload(FURNITURE_DIR + "tableRound.glb"), true],
	"desk": [preload(FURNITURE_DIR + "desk.glb"), true],
	"sideTable": [preload(FURNITURE_DIR + "sideTable.glb"), true],
	"sideTableDrawers": [preload(FURNITURE_DIR + "sideTableDrawers.glb"), true],
	"cabinetBed": [preload(FURNITURE_DIR + "cabinetBedDrawer.glb"), true],
	"bookcaseClosed": [preload(FURNITURE_DIR + "bookcaseClosed.glb"), true],
	"bookcaseClosedWide": [preload(FURNITURE_DIR + "bookcaseClosedWide.glb"), true],
	"bookcaseOpen": [preload(FURNITURE_DIR + "bookcaseOpen.glb"), true],
	"chair": [preload(FURNITURE_DIR + "chair.glb"), false],
	"stool": [preload(FURNITURE_DIR + "stoolBar.glb"), false],
	"deskChair": [preload(FURNITURE_DIR + "chairDesk.glb"), false],
	"lampTable": [preload(FURNITURE_DIR + "lampSquareTable.glb"), false],
	"lampFloor": [preload(FURNITURE_DIR + "lampSquareFloor.glb"), false],
	"bench": [preload(FURNITURE_DIR + "bench.glb"), false],
	"rugRect": [preload(FURNITURE_DIR + "rugRectangle.glb"), false],
	"rugRound": [preload(FURNITURE_DIR + "rugRound.glb"), false],
	"plant": [preload(FURNITURE_DIR + "pottedPlant.glb"), false],
	"books": [preload(FURNITURE_DIR + "books.glb"), false],
	"coatRack": [preload(FURNITURE_DIR + "coatRackStanding.glb"), false],
	"box": [preload(FURNITURE_DIR + "cardboardBoxClosed.glb"), false],
}
# Geschlossene Platte für Unterboden und Zwischendecken (1 x 0,05 x 1, Ursprung an der Ecke)
const HOUSE_SLAB = preload(FURNITURE_DIR + "floorFull.glb")
# Möblierung je Haus, von Hand gelegt (gleiche Linie wie die Zuschnitte der Häuser: das Dorf soll
# bei jedem Start gleich sein). Reihenfolge wie house_data, zuletzt die Einsiedlerhütte. Maße in m
# ab Raummitte, Front = +z, Tür auf der +z-Seite; "wall"-Stücke stehen mit dem Rücken an der Wand
# (a = Lage entlang der Wand), freie Stücke haben x/z/yaw. Der Streifen von der Tür bis etwa zur
# Raummitte (Türbreite plus je 0,5 m) bleibt frei, damit der Vorraum begehbar ist.
# Regeln aus dem zweiten Playtest (Nutzer 2026-10-14: "die Betten stecken oft in den Fensterbänken",
# "am Fuß des Bettes ein Tisch mit Stühlen - sehr eng"), GEMESSEN an den Wandteilen: Die
# Fensteröffnungen reichen von 0,65 bis 1,95 m Höhe (Modell 0,25...0,75 mal 2,6), die Fensterbank der
# Holzwände mit Fenster "small"/"round" ragt 0,13 m in den Raum (Höhe 0,65...0,78 bzw. 0,52...0,65,
# Breite 0,68 bzw. 0,57 m um die Zellmitte). Deshalb: Betten, Regale und Beistelltische nie vor
# einer Fensterzelle (Zellmitte plus/minus 0,45 m an der Wand); Tisch mit Stühlen mindestens
# 1 m vom Bett, Bänke mindestens 0,8 m. In den engen Häusern (2 breit) liegt das Bett dafür neben
# dem Tisch statt davor. Geprüft mit einem Skript, das Fenstertreffer, Überlappungen, Abstände und
# die Begehbarkeit (Kapsel 0,32 m) von der Tür zu Raummitte und Möbeln durchrechnet.
const HOUSE_FURNITURE = [
	# 0 Hof West (4 breit, Tür bei x = -1,3): Wohn- und Schlafstube
	[
		{"m": "bedDouble", "wall": "back", "a": -3.7}, {"m": "cabinetBed", "wall": "back", "a": -2.4}, {"m": "lampTable", "wall": "back", "a": -2.4, "y": 0.53},
		{"m": "bookcaseClosed", "wall": "back", "a": -0.9}, {"m": "bookcaseClosedWide", "wall": "back", "a": 3.7},
		{"m": "rugRect", "x": 3.0, "z": 0.5}, {"m": "table", "x": 3.0, "z": 0.5}, {"m": "books", "x": 3.0, "z": 0.5, "y": 0.65},
		{"m": "chair", "x": 2.5, "z": -0.08}, {"m": "chair", "x": 3.5, "z": -0.08},
		{"m": "chair", "x": 2.5, "z": 1.08, "yaw": 180.0}, {"m": "chair", "x": 3.5, "z": 1.08, "yaw": 180.0},
		{"m": "bench", "wall": "left", "a": 1.2}, {"m": "sideTable", "wall": "right", "a": -0.9},
		{"m": "plant", "x": 4.4, "z": 1.9}, {"m": "plant", "x": -4.5, "z": 1.9},
	],
	# 1 Hof Ost (3 breit, Tür bei x = 0): Schreibstube
	[
		{"m": "bedSingle", "wall": "back", "a": -3.0}, {"m": "cabinetBed", "wall": "back", "a": -1.95}, {"m": "lampTable", "wall": "back", "a": -1.95, "y": 0.53},
		{"m": "bookcaseClosedWide", "wall": "back", "a": 2.7},
		{"m": "desk", "wall": "right", "a": -0.6}, {"m": "books", "x": 3.2, "z": -0.6, "y": 0.77},
		{"m": "deskChair", "x": 2.45, "z": -0.6, "yaw": 90.0},
		{"m": "bookcaseClosed", "wall": "left", "a": 0.6}, {"m": "rugRound", "x": 0.0, "z": 0.6},
		{"m": "coatRack", "x": -3.2, "z": 1.9}, {"m": "plant", "x": 3.2, "z": 1.9},
	],
	# 2 Dorf West (2 breit, Tür bei x = +1,3): Kammer. Bett rechts hinten (Fenster hinten links, auf
	# der rechten Seite eins in der Wand), Tisch links vorn: 1,5 m Luft zwischen beiden.
	[
		{"m": "bedSingle", "wall": "back", "a": 1.5}, {"m": "cabinetBed", "wall": "back", "a": 0.45}, {"m": "lampTable", "wall": "back", "a": 0.45, "y": 0.53},
		{"m": "bookcaseClosed", "wall": "left", "a": -1.3},
		{"m": "rugRound", "x": -0.9, "z": 1.0}, {"m": "table", "x": -0.9, "z": 1.0}, {"m": "books", "x": -0.9, "z": 1.0, "y": 0.65},
		{"m": "chair", "x": -1.3, "z": 0.42}, {"m": "chair", "x": -0.5, "z": 0.42},
		{"m": "chair", "x": -1.3, "z": 1.58, "yaw": 180.0}, {"m": "chair", "x": -0.5, "z": 1.58, "yaw": 180.0},
		{"m": "plant", "x": -2.0, "z": 1.95},
	],
	# 3 Dorf Südwest (3 breit, 2 Geschosse): unten Stube, oben Schlafraum. Hinten sitzen Fenster bei
	# x -2,6 und 0 (beide Geschosse): Regal in die Lücke dazwischen, Bett an die rechte Wand ohne Fenster.
	[
		{"m": "bedSingle", "wall": "back", "a": 2.9}, {"m": "cabinetBed", "wall": "back", "a": 1.8}, {"m": "lampTable", "wall": "back", "a": 1.8, "y": 0.53},
		{"m": "bookcaseClosedWide", "wall": "back", "a": -1.3},
		{"m": "table", "x": -2.2, "z": 1.0}, {"m": "chair", "x": -2.6, "z": 0.42}, {"m": "chair", "x": -1.8, "z": 0.42},
		{"m": "chair", "x": -2.6, "z": 1.58, "yaw": 180.0}, {"m": "chair", "x": -1.8, "z": 1.58, "yaw": 180.0},
		{"m": "bench", "wall": "right", "a": 1.2}, {"m": "coatRack", "x": 3.35, "z": 2.0}, {"m": "plant", "x": -3.3, "z": 1.95},
		{"m": "bedDouble", "wall": "back", "a": 2.4, "level": 1}, {"m": "bookcaseClosed", "wall": "back", "a": -1.3, "level": 1},
		{"m": "rugRect", "x": 0.0, "z": 0.3, "level": 1}, {"m": "lampFloor", "wall": "back", "a": 1.0, "level": 1},
	],
	# 4 Dorf Nord 1 (3 breit, Tür bei x = 0): Arbeitsstube. Fenster hinten bei x -2,6: Bett daneben.
	[
		{"m": "bedSingle", "wall": "back", "a": -1.4}, {"m": "cabinetBed", "wall": "back", "a": -0.35}, {"m": "lampTable", "wall": "back", "a": -0.35, "y": 0.53},
		{"m": "desk", "wall": "back", "a": 0.9}, {"m": "deskChair", "x": 0.9, "z": -1.15, "yaw": 180.0},
		{"m": "books", "x": 0.9, "z": -1.9, "y": 0.77}, {"m": "bookcaseClosedWide", "wall": "back", "a": 2.8},
		{"m": "bench", "wall": "left", "a": 0.9},
		{"m": "tableRound", "x": 2.5, "z": 0.6}, {"m": "chair", "x": 1.6, "z": 0.6, "yaw": 90.0},
		{"m": "chair", "x": 3.4, "z": 0.6, "yaw": -90.0}, {"m": "plant", "x": -3.2, "z": 1.95},
	],
	# 5 Dorf Nord 2 (2 breit, Tür bei x = -1,3; Schweinegehege an der Wand): Stube. Fenster hinten
	# rechts: Bett links, Regal an die rechte Wand, Tisch rechts vorn (mehr als 1,5 m vom Bett).
	[
		{"m": "bedSingle", "wall": "back", "a": -1.7}, {"m": "cabinetBed", "wall": "back", "a": -0.65}, {"m": "lampTable", "wall": "back", "a": -0.65, "y": 0.53},
		{"m": "bookcaseClosed", "wall": "right", "a": -1.4},
		{"m": "rugRound", "x": 1.4, "z": 0.9}, {"m": "table", "x": 1.4, "z": 0.9}, {"m": "books", "x": 1.4, "z": 0.9, "y": 0.65},
		{"m": "chair", "x": 1.0, "z": 0.32}, {"m": "chair", "x": 1.8, "z": 0.32},
		{"m": "chair", "x": 1.0, "z": 1.48, "yaw": 180.0}, {"m": "chair", "x": 1.8, "z": 1.48, "yaw": 180.0},
	],
	# 6 Dorf Nordost (3 breit, 2 Geschosse): unten Wohnstube, oben Schlafraum. Fenster hinten bei
	# x -2,6 in beiden Geschossen: Betten daneben, Tisch auf die andere Seite.
	[
		{"m": "bedSingle", "wall": "back", "a": -1.4}, {"m": "cabinetBed", "wall": "back", "a": -0.35}, {"m": "lampTable", "wall": "back", "a": -0.35, "y": 0.53},
		{"m": "bookcaseClosedWide", "wall": "back", "a": 2.8},
		{"m": "rugRound", "x": 2.2, "z": 0.8}, {"m": "table", "x": 2.2, "z": 0.8},
		{"m": "chair", "x": 1.8, "z": 0.22}, {"m": "chair", "x": 2.6, "z": 0.22},
		{"m": "chair", "x": 1.8, "z": 1.38, "yaw": 180.0}, {"m": "chair", "x": 2.6, "z": 1.38, "yaw": 180.0},
		{"m": "sideTableDrawers", "wall": "right", "a": -0.8}, {"m": "plant", "x": 3.3, "z": 1.95},
		{"m": "bedSingle", "wall": "back", "a": -1.4, "level": 1}, {"m": "bookcaseOpen", "wall": "right", "a": 0.0, "level": 1}, {"m": "lampFloor", "wall": "back", "a": -0.4, "level": 1},
	],
	# 7 Einsiedlerhütte (2 breit, Tür bei x = -1,3): Hinten zwei Fenster (x -1,3 und 1,3), deshalb
	# liegt das Bett mit dem Kopf an der linken Wand; Tisch rechts vorn.
	[
		{"m": "bedSingle", "wall": "left", "a": -1.5}, {"m": "cabinetBed", "wall": "left", "a": -0.55}, {"m": "lampTable", "wall": "left", "a": -0.55, "y": 0.53},
		{"m": "sideTableDrawers", "wall": "right", "a": -0.9},
		{"m": "rugRound", "x": 1.3, "z": 0.8}, {"m": "tableRound", "x": 1.3, "z": 0.8}, {"m": "books", "x": 1.3, "z": 0.8, "y": 0.73},
		{"m": "chair", "x": 0.5, "z": 0.8, "yaw": 90.0}, {"m": "chair", "x": 2.1, "z": 0.8, "yaw": -90.0},
		{"m": "plant", "x": 2.0, "z": 1.95}, {"m": "box", "x": 2.0, "z": -2.0},
	],
]
# Halbe Breite dessen, der um das Bauwerk herumläuft. Anhalt ist die Spielerkapsel (Radius
# 0,32 in setup_player()); Tiere und Passanten liegen in derselben Größenordnung. Derselbe
# Zuschlag steckt in BARREL_BLOCK_RADIUS - die beiden gehören gedanklich zusammen.
const WALKER_HALF_WIDTH = 0.35

const PATH_SCALE = 3.0
const PATH_TILE_SIZE = 1.0 * PATH_SCALE
const PATH_TILE_THICKNESS = 0.10
const PATH_SURFACE_HEIGHT = 0.03
const PATH_CLEARANCE = 5.0

## Entscheidung 2026-09-20: Sammeln ist nicht mehr automatisch beim Vorbeilaufen, sondern
## bewusstes Aufheben mit F (siehe find_nearby_litter()/handle_interaction()). Dieselbe
## Kugel (pickup_shape auf der PickupArea des Spielers) bleibt der Ansatzpunkt für die
## Reichweite - sie hieß vorher "Sammelradius", jetzt ist sie die "Aufheb-Reichweite".
## Der Nutzer wollte sie großzügiger als vorher, weil man ja jetzt zusätzlich noch hinschauen
## und F drücken muss - die Enge von 1.3 war fürs bloße Durchlaufen gedacht. 2.0 ist ein
## Vorschlag (ca. +54%), keine gemessene Größe - zur Bestätigung an den Nutzer gemeldet.
const PICKUP_RADIUS_BASE = 2.0
## Blickkegel-Test fürs manuelle Aufheben: Ohne ihn könnte man Müll aus dem Augenwinkel
## mitnehmen, während man in eine ganz andere Richtung schaut - genau das sollte die
## Umstellung von automatisch auf manuell verhindern (siehe docs/TASKS.md, Entscheidung
## vom Nutzer 2026-09-20: "Muss mal gucken, dass man die auch wirklich anschauen muss").
## Reviewer-Befund 2026-09-20 (schwer): Ursprünglich als voller 3D-Winkel ab der Kamera
## gedacht, dabei aber in Ego- und V-Sicht komplett unterschiedlich streng (siehe
## find_nearby_litter() für die Herleitung und den Fix - jetzt reine Gier-Drehung des
## Spielers, auf die Waagerechte projiziert). 40° Halbwinkel (80° Kegel) sind der neu bewertete
## Vorschlag dafür: großzügiger als die ursprünglichen 35°, weil ohne Kopf-Neigung schon das
## bloße Hindrehen zur Kippe reichen soll. Gefühlswert, nicht gemessen - Vorschlag, keine
## Festlegung.
const PICKUP_LOOK_ANGLE_MAX_DEG = 40.0
# Abstand zur MITTE des Marktstands, ab dem "F drücken zum Einkaufen" gilt. Aus dem Playtest
# mit dem Kumpel (2026-09-22): "Die Shop-Hitbox ist zu groß." Sie stand auf 7.0 - der Stand
# selbst ist aber nur 2,6 m breit (building-structure.glb misst 1,0 Einheiten, mal SHOP_SCALE
# 2.6), seine halbe Breite also 1,3 m. Mit 7.0 lag der komplette Rondell-Ring (Radius 4,5) im
# Einkaufsbereich: Wer außen am Shop vorbeilief, bekam durchgehend die Aufforderung.
# 3.0 = 1,3 m halbe Standbreite + 1,7 m davorstehen. Die Kollision des Stands hält den Spieler
# ohnehin bei ~1,6 m von der Mitte ab (1,3 + Kapselradius 0,32), es bleibt also gut ein Meter
# Spielraum - man muss zum Stand hingehen, aber nicht zielen.
# Offen und bewusst nicht mitgeändert: Der Bereich ist ein KREIS, man kann also weiterhin von
# hinten durch die Rückwand einkaufen. Das war nicht der gemeldete Befund.
const SHOP_INTERACT_RANGE = 3.0
const MAGNET_RANGE = 9.0
const MAGNET_PULL_SPEED = 7.0

# --- Mülleimer (Entscheidung 2026-10-04, docs/DECISIONS.md) ---
const BUCKET_MODEL = preload("res://assets/kenney_furniture_kit/Models/GLB format/trashcan.glb")
# Preis: vom Nutzer festgelegt, jeder Eimer gleich teuer.
const BUCKET_PRICE = 40
# Maße aus den Vertexdaten von trashcan.glb gemessen (Transform-Kette des Modells eingerechnet,
# nicht nur mesh.get_aabb(): das Mesh selbst ist 0,496 x 0,906 x 0,440, ein Kindknoten skaliert
# es um ~0,42). Ursprung liegt an der Unterkante (Y 0 bis 0,4279), Mitte in X/Z bei +-0,006,
# also ohne Höhenversatz nutzbar. Grundfläche 0,2077 x 0,2341, halbe Diagonale 0,1565.
const BUCKET_MODEL_SIZE = Vector3(0.2077, 0.4279, 0.2341)
const BUCKET_HALF_DIAGONAL = 0.1565
# 1.7: Die Mini-Figuren sind 1,4 m hoch (PLAYER_CAPSULE_HEIGHT), ein echter Straßeneimer reicht
# einem Erwachsenen etwa bis zur Hüfte. 0,4279 x 1,7 = 0,73 m, also gut die Hälfte der
# Figurenhöhe. Grundfläche dann 0,35 x 0,40 m. Vorschlag, im Spiel zu beurteilen.
const BUCKET_SCALE = 1.7
# Laufhindernis wie beim Fass (BARREL_BLOCK_RADIUS): halbe Diagonale x Skalierung + halbe Breite
# dessen, der herumläuft. 0,1565 x 1,7 + 0,35 = 0,616.
const BUCKET_BLOCK_RADIUS = BUCKET_HALF_DIAGONAL * BUCKET_SCALE + WALKER_HALF_WIDTH
# Alles Folgende: Vorschlag, im Spiel zu beurteilen.
# Fassungsvermögen in Stück (nicht in Wert): ein voller Eimer wird von Passanten nicht benutzt.
const BUCKET_CAPACITY = 15
# Umkreis um den Passanten, in dem er einen Eimer in Betracht zieht.
const BUCKET_USE_RADIUS = 10.0
# Chance, dass ein Wurf NICHT im Eimer landet, je Eimer im Umkreis. Mit n nicht vollen Eimern
# gehen Passanten mit 1 - 0,6^n hin: 40 / 64 / 78 / 92 % für 1 / 2 / 3 / 5 Eimer.
const BUCKET_MISS_CHANCE = 0.6
# Wie weit vor dem Spieler (m, Mitte zu Mitte) der Eimer landet: Kapselradius 0,32 + halbe
# Eimerbreite ~0,27 + etwas Luft, damit er nicht in der Figur steht.
const BUCKET_PLACE_DISTANCE = 1.4
# Mindestabstand zwischen zwei Eimern, damit nicht zehn auf einem Haufen stehen.
const BUCKET_MIN_SPACING = 1.2
# Abstand zum Eimer, bei dem der Passant die Wurfgeste macht. Größer als BUCKET_BLOCK_RADIUS,
# damit ihn die Ausweichkraft des Eimers nicht gerade dort wieder wegdrückt.
const NPC_BUCKET_THROW_DISTANCE = 0.9
# Nach so vielen Sekunden gibt ein Passant den Weg zum Eimer auf (hängt hinter einem Hindernis).
const NPC_BUCKET_WALK_TIMEOUT = 12.0

var player
var ui_label
var ui_level_label
var ui_progress
var ui_stamina_bar
var ui_canvas
var ui_shop_prompt
var cigarette_collected = 0
var active_cigarettes = 0
var current_level = 0

var shop_position: Vector3
var house_data = []
# Schweinegehege: {pos, facing} = Hausrahmen des Nachbarhauses, center = Mittelpunkt der Fläche,
# zone_radius = Wanderkreis der Schweine
var pig_pen = {}
var hermit_house = {}
# Innenlicht der Häuser: jedes Haus bekommt eine eigene Render-Layer (ab 3; 1 = Welt, 2 = eigener
# Charakter, siehe CULL_MASK_FIRST_PERSON), damit die Lampe nur ihr eigenes Haus beleuchtet.
# build_house() zählt hoch; house_light_bit ist die Layer-Maske des Hauses, das gerade gebaut wird.
const HOUSE_LIGHT_FIRST_LAYER = 3
var houses_built = 0
var house_light_bit = 0
var hof_spine = []
var dorf_spine = []
var tree_positions = []
var f_key_was_pressed = false
# Eigene Flanke für B (Tier rufen/wegschicken) - getrennt von f_key_was_pressed, seit beide
# Aktionen aus main.gd:handle_interaction() auf eine eigene Taste gewandert sind (Playtest
# 2026-09-23: "auf eine andere Taste als F, weil das ist sonst sehr verwirrend").
var b_key_was_pressed = false
# Eigene Flanke für G (Mülleimer aufstellen), aus demselben Grund wie bei B.
var g_key_was_pressed = false
# Mülleimer: Vorrat (gekauft, noch nicht aufgestellt) und die aufgestellten Eimer. Jeder Eintrag
# {node, pos, count, value, occupied}: count = Stück im Eimer, value = deren Summenwert (Essen
# ist mehr wert als Kippen), occupied = der Eintrag in occupied_positions. Eigener Spielstand-
# Schlüssel statt shop_items - siehe CLAUDE.md, "Gekaufte Upgrades landen im falschen Item".
var bucket_stock = 0
var placed_buckets = []
var pending_buckets = []
var ui_bucket_label: Label
var ui_notice_label: Label
var notice_tween: Tween
var shop_goods_list: VBoxContainer
var pickup_shape: CollisionShape3D
var shop_open = false
var shop_panel: PanelContainer
var shop_item_list: VBoxContainer
var value_per_cigarette = 1
var selected_character = 0
var character_model_instance: Node3D
var character_panel: PanelContainer
var character_name_label: Label
var character_open = false
var settings_panel: PanelContainer
var settings_open = false
var escape_was_pressed = false
# Muss zur echten Startauflösung passen (project.godot [display]), sonst zeigt das
# Dropdown beim ersten Öffnen etwas anderes an, als tatsächlich eingestellt ist.
var current_resolution_index = 2

## UI-Größe als feste Stufen statt als freier Regler: content_scale_factor darf beliebige
## Werte annehmen, aber krumme Zwischenwerte lassen Schrift unscharf werden, weil Godot die
## Glyphen auf ganze Pixel rundet. Die vier Stufen decken 1080p bis 4K ab.
const UI_SCALE_OPTIONS = [1.0, 1.25, 1.5, 2.0]
var current_ui_scale_index = 0
var path_segments = []
var walking_routes = []
## Für jede Route (parallel zu walking_routes indiziert): welche andere Route dockt an ihrem
## Start- bzw. Endpunkt an. Gefüllt von build_route_connections(), genutzt beim Routenwechsel
## in update_walking_npcs().
var route_connections = []
# Jeder Eintrag: {pos, radius, block_radius}. radius sperrt das PLATZIEREN von Deko,
# block_radius das DURCHLAUFEN - siehe mark_occupied(), wo steht, warum das zwei Werte sind.
var occupied_positions = []
# Je Hügel {pos, radius, peak, seed_offset} - für get_hill_height_at(), das damit die
# Kosinus-Formel aus build_hill_mesh() rückwärts rechnet. Ohne seed_offset läge man am
# wabbelnden Rand (±8%) bis zu 0,3 m daneben, siehe dortiger Kommentar.
var hill_terrain_data = []
var walking_npcs = []
var pets = []
var followed_pet = null

var debug_overlay: Label
var debug_overlay_visible = false
var f3_was_pressed = false

var start_menu_panel: PanelContainer
var start_menu_open = true
var has_save_file = false

const SAVE_PATH = "user://savegame.json"
const AUTOSAVE_INTERVAL = 30.0
var autosave_timer = 0.0
var pending_bought_flags = []
var litter_weight_total = 0.0

const RESOLUTIONS = [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440),
]

var shop_items = [
	# Reviewer-Hinweis 2026-09-20: 2.0/3.5 sind Kugelradien um die Spielerkapsel (ungefähr
	# Brusthöhe), keine Bodenreichweiten - am Boden entspricht das real ca. 1,895 -> 3,441 m.
	# Der Köcher ist durch die neue Basis (1.3 -> 2.0) rechnerisch schwächer geworden
	# (+82% statt vorher +169%). Balance-Hinweis, nicht eigenmächtig nachjustiert.
	{
		"id": "quiver",
		"name": "Köcher",
		"desc": "Aufheb-Reichweite 2.0 → 3.5",
		"cost": 20,
		"bought": false,
	},
	{
		"id": "boots",
		"name": "Laufschuhe",
		"desc": "Bewegt dich 20% schneller",
		"cost": 45,
		"bought": false,
	},
	# Reviewer-Befund 2026-09-20: Ohne Ballon zog der Magnet Müll bis auf 0,1 m an die
	# Kapselmitte heran und ließ ihn dort liegen (kein Automatismus mehr, der ihn aufnimmt,
	# und der Blickwinkel zu einem Haufen auf Brusthöhe liegt 83-86° unter der Achse - manuell
	# nicht mehr erreichbar). Der Haufen wuchs bis MAX_CIGARETTES, ab dem Passanten nichts
	# mehr werfen. Deshalb wirkt der Magnet jetzt nur noch zusammen mit dem Ballon (siehe
	# apply_magnet_pull()) - Vorschlag, keine Festlegung. Was der Magnet ohne Ballon einmal
	# tun soll, ist offen und steht beim Nutzer auf der Entscheidungsliste.
	{
		"id": "magnet",
		"name": "Magnet",
		"desc": "Zieht Müll heran (nur mit Ladungsballon)",
		"cost": 90,
		"bought": false,
	},
	{
		"id": "gloves",
		"name": "Greifzange",
		"desc": "Jeder Stummel zählt doppelt",
		"cost": 160,
		"bought": false,
	},
	# Der alte Automatismus (Einsammeln beim bloßen Vorbeilaufen, ohne F) kommt als teuerstes
	# Upgrade zurück - Idee aus dem Brainstorming war ein "Ballon mit statischer Ladung".
	# ACHTUNG: Sowohl Preis als auch Listenplatz sind ein Vorschlag, keine Festlegung des
	# Nutzers (siehe Bericht). Der Platz am Ende ist aber nicht nur Geschmackssache: gekaufte
	# Upgrades landen in save_game() als reines Bool-Array nach INDEX (shop_items_bought,
	# siehe apply_loaded_upgrades()) - ein Item mittendrin einzufügen hätte alte Spielstände
	# falsch zugeordnet. Anhängen ist die einzige Position, die alte Spielstände nicht verschiebt.
	{
		"id": "balloon",
		"name": "Ladungsballon",
		# Kurz gehalten wie die anderen desc-Texte - die Zeile läuft in einer schmalen,
		# fix breiten Spalte im Shop-Panel (siehe build_shop_panel()), eine lange Erklärung
		# würde dort über den Rand hinauslaufen statt umzubrechen.
		"desc": "Sammelt Müll automatisch beim Gehen ein",
		"cost": 300,
		"bought": false,
	},
]

# Gegenstände im Shop (Reiter "Gegenstände"): mehrfach kaufbar, deshalb bewusst NICHT in
# shop_items (einmalige Upgrades, Spielstand als Bool-Array nach Index). Der Bestand steht
# unter eigenem Schlüssel im Spielstand (bucket_stock). Kurze desc-Texte: die Zeile läuft in
# einer fest breiten Spalte und bricht nicht um.
var shop_goods = [
	{"id": "trashcan", "name": "Mülleimer", "cost": BUCKET_PRICE},
]

# --- Sounds (Aufgabe 5; alles CC0, Quellen in docs/ASSETS.md) ---
# Alle Pfade als Konstanten, damit der Nutzer nach dem Hören leicht tauscht. Am 2026-10-04 im
# Spiel gehört: „Töne sind super" - bis auf den Aufhebeton, siehe dort.
# Aufheben: Der erste Vorschlag (Interface-„pluck") gefiel dem Nutzer nicht. Jetzt ein weicher,
# kurzer Aufprall (0,12-0,14 s) - etwas Greifbares statt eines UI-Klicks. Wieder ein Vorschlag;
# Ersatzkandidaten im selben Pack: impactSoft_medium_*, impactGeneric_light_* (der Aufprall
# des Passanten-Wurfs in den Eimer ist impactTin_*, also deutlich anders).
const SOUNDS_PICKUP = [
	preload("res://assets/kenney_impact_sounds/Audio/impactSoft_medium_000.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactSoft_medium_001.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactSoft_medium_002.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactSoft_medium_003.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactSoft_medium_004.ogg"),
]
# Aufheben hört man hunderte Male: leichte Tonhöhenstreuung (±6 %) gegen das Maschinengewehr-Gefühl.
const PICKUP_PITCH_SPREAD = 0.06
# Level-up muss AUFWÄRTS laufen. Der erste Vorschlag STEEL07 fiel (gemessen ca. 355 → 297 Hz),
# und der Nutzer hörte es sofort: „die Tonabfolge ist abwärts, was ja eher schlechter ist"
# (2026-10-04). STEEL02 steigt als Lauf von ca. 262 auf 459 Hz, fast eine Oktave. Gemessen per
# Autokorrelation je 0,1-s-Fenster. Weitere aufsteigende im Pack: STEEL10, PIZZI02, PIZZI10.
const SOUND_LEVELUP = preload("res://assets/kenney_music_jingles/Audio/Steel jingles/jingles_STEEL02.ogg")
const SOUND_BUY = preload("res://assets/kenney_rpg_audio/Audio/handleCoins.ogg")
const SOUND_PET_CALL = preload("res://assets/audio/whistle_call.ogg")
const SOUND_PET_RELEASE = preload("res://assets/audio/whistle_release.ogg")
const SOUNDS_BIN_DROP = [
	preload("res://assets/kenney_impact_sounds/Audio/impactTin_medium_000.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactTin_medium_001.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactTin_medium_002.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactTin_medium_003.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactTin_medium_004.ogg"),
]
const SOUNDS_BIN_EMPTY = [
	preload("res://assets/kenney_impact_sounds/Audio/impactMetal_light_000.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactMetal_light_001.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactMetal_light_002.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactMetal_light_003.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactMetal_light_004.ogg"),
]
const SOUNDS_BIN_PLACE = [
	preload("res://assets/kenney_impact_sounds/Audio/impactPlate_light_000.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactPlate_light_001.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactPlate_light_002.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactPlate_light_003.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/impactPlate_light_004.ogg"),
]
const MUSIC_WORLD = preload("res://assets/audio/music_world_elevator_music_2.ogg")
const MUSIC_SHOP = preload("res://assets/audio/music_shop_buy_something_radio.ogg")
const AMBIENT_LOOP = preload("res://assets/audio/ambient_countryside.ogg")

# Eimer-Geräusche sind 3D-Sounds: man hört sie nur in der Nähe (max_distance, ab dort stumm).
const BIN_SOUND_MAX_DISTANCE = 18.0
const BIN_SOUND_UNIT_SIZE = 4.0
# Shop-Musik: Eintritt bei 7 m, Austritt bei 9 m (Hysterese gegen Hin-und-her-Blenden am Rand).
# Gewünscht waren ~12 m, aber der Spawn liegt nur 8,5 m vom Marktstand (Shop bei (6,0,6)) -
# bei 12 m begänne das Spiel mit der Shop-Musik. 7 m liegt knapp außerhalb des Kreisverkehrs
# (SHOP_ROUNDABOUT_RADIUS 4,5), ist also "am Stand", nicht "irgendwo im Dorf".
const SHOP_MUSIC_ENTER_RADIUS = 7.0
const SHOP_MUSIC_LEAVE_RADIUS = 9.0
const MUSIC_CROSSFADE_TIME = 1.5
# Grundpegel der Busse in dB bei Regler 100 %: Effekte voll, Musik und Ambiente deutlich darunter,
# damit Aufheb-Töne und Schritte darüber stehen. Der Regler wirkt zusätzlich (linear -> dB).
const BUS_BASE_DB = {"Music": -16.0, "SFX": 0.0, "Ambient": -14.0}
# Reglerwerte 0..1, im Spielstand gespeichert (Schlüssel volume_<bus>).
var bus_volumes = {"Music": 1.0, "SFX": 1.0, "Ambient": 1.0}
var music_world_player: AudioStreamPlayer
var music_shop_player: AudioStreamPlayer
var shop_music_blend = 0.0 # 0 = nur Welt-Musik, 1 = nur Shop-Musik
var shop_music_target = false

const LEVEL_MILESTONES = [0, 10, 25, 50, 100, 250, 500, 1000, 2500, 5000]
const LEVEL_TITLES = [
	"Anfänger",
	"Kippensucher",
	"Straßenfeger",
	"Kippen-Jäger",
	"Umwelt-Held",
	"Sammel-Profi",
	"Kippen-König",
	"Legende",
	"Zigaretten-Meister",
	"Öko-Gott"
]

func _ready():
	# Vor setup_ui(), damit das Startmenü schon weiß, ob es "Weiterspielen" anbieten kann
	has_save_file = load_save_data()
	# Vor setup_ui(), damit Startmenü und HUD gleich in der gespeicherten Größe erscheinen
	# statt für einen Moment in 100 % aufzublitzen.
	apply_ui_scale()
	# Nach load_save_data() (Reglerwerte) - die Busse müssen stehen, bevor irgendein Player auf
	# "Music"/"SFX"/"Ambient" zeigt, sonst fällt er stumm auf Master zurück.
	setup_sounds()
	setup_sky()
	setup_ground()
	setup_ui()
	setup_debug_overlay()
	setup_player()
	apply_loaded_upgrades()
	if has_save_file:
		attach_character_model(player, selected_character)
	setup_decorations()
	# Erst NACH der Weltgenerierung: Hügel (get_hill_height_at) und die Hindernisliste müssen
	# stehen, sonst säße ein Eimer auf Höhe 0 in einem Hügel. Bäume/Hügel sind pro Start neu
	# gewürfelt, ein gespeicherter Eimer wird deshalb nicht gegen Bäume geprüft; steht er in einem
	# Gebäude, Gehege oder Shop, wandert er stattdessen in den Vorrat (restore_saved_buckets()).
	restore_saved_buckets()
	setup_walking_npcs()
	setup_pets()
	spawn_initial_cigarettes()
	update_ui()
	show_start_menu()

func _process(delta):
	if not start_menu_open:
		autosave_timer += delta
		if autosave_timer >= AUTOSAVE_INTERVAL:
			autosave_timer = 0.0
			save_game()
	handle_escape_key()
	handle_debug_overlay_toggle()
	update_debug_overlay()
	update_stamina_bar()
	handle_interaction()
	apply_magnet_pull(delta)
	update_walking_npcs(delta)
	update_pets(delta)
	update_music_blend(delta)

func handle_escape_key():
	var pressed = Input.is_key_pressed(KEY_ESCAPE)
	var just_pressed = pressed and not escape_was_pressed
	escape_was_pressed = pressed
	if not just_pressed:
		return

	# ESC schließt immer erst das oberste offene Menü (Charakterauswahl liegt "über" den
	## Einstellungen), bevor es weiter nach außen geht. Läuft noch das Startmenü und ist
	## sonst nichts offen, tut ESC nichts (kein "Spiel pausieren" ohne laufendes Spiel).
	if shop_open:
		close_shop()
	elif character_open:
		close_character_select()
	elif settings_open:
		close_settings()
	elif not start_menu_open:
		open_settings()

## F hat je nach Situation eine andere Bedeutung. Für den TASTENDRUCK gilt eine feste
## Rangfolge (Vorschlag, siehe Bericht): Shop-Menü offen -> schließen. Sonst: Müll aufheben
## (häufigste Aktion) -> Shop öffnen. Tier rufen/wegschicken lag früher mit in dieser Kette,
## ist aber seit dem Playtest 2026-09-23 auf B ausgelagert (siehe unten) - der Nutzer fand
## fünf Bedeutungen auf einer Taste "sehr verwirrend".
##
## Seit dem 2026-10-04 steht ein Eimer mit Inhalt zwischen Müll und Shop: Müll -> Eimer leeren
## -> Lampe im Haus schalten -> Shop (Begründung an der Stelle unten). G (Mülleimer aufstellen) liegt außerhalb dieser
## Kette, weil es nichts mit F konkurriert.
##
## Reviewer-Befund 4 (schwer, historisch): Die erste Fassung endete im Müll-Zweig mit einem
## harten `return`, bevor Tier/Shop überhaupt geprüft wurden. Jetzt gilt die Rangfolge nur
## noch dafür, WAS F tatsächlich auslöst - die ANZEIGE stapelt alle zutreffenden
## Aufforderungen als eigene Zeile, auch wenn F gerade etwas anderes täte.
##
## B ist ausschließlich für Tiere da: Loslassen und Rufen schließen sich ohnehin gegenseitig
## aus (find_nearby_pet() liefert nur etwas, wenn followed_pet leer ist), es gibt also
## innerhalb von B keine Rangfolge und damit auch keinen Konkurrenz-Hinweistext nötig, wie
## ihn F sich mit dem Shop teilen muss.
func handle_interaction():
	if player == null or settings_open or start_menu_open:
		return

	var f_pressed = Input.is_key_pressed(KEY_F)
	var f_just_pressed = f_pressed and not f_key_was_pressed
	f_key_was_pressed = f_pressed

	var b_pressed = Input.is_key_pressed(KEY_B)
	var b_just_pressed = b_pressed and not b_key_was_pressed
	b_key_was_pressed = b_pressed

	# Flanke wird auch bei offenem Shop mitgeführt, sonst löst ein im Menü gehaltenes G nach
	# dem Schließen sofort aus.
	var g_pressed = Input.is_key_pressed(KEY_G)
	var g_just_pressed = g_pressed and not g_key_was_pressed
	g_key_was_pressed = g_pressed

	if shop_open:
		if f_just_pressed:
			close_shop()
		return

	if g_just_pressed:
		try_place_bucket()

	var nearby_litter = find_nearby_litter()
	var nearby_bucket = find_nearby_bucket()
	# Nur ein Eimer mit Inhalt ist ein F-Ziel; ein leerer wird bloß angezeigt (siehe unten).
	var bucket_to_empty = nearby_bucket if nearby_bucket != null and nearby_bucket.count > 0 else null
	# Lampe im Haus: Rangfolge nach Müll und Eimer, vor dem Shop (Entscheidung 2026-10-14, siehe
	# docs/DECISIONS.md). Müll neben einer Lampe gewinnt, weil Aufheben die häufigste Aktion ist
	# und der Müll nicht warten soll; der Shop liegt weit von den Häusern, beide treffen sich
	# praktisch nie.
	var nearby_lamp = find_nearby_lamp()
	var near_shop = player.global_position.distance_to(shop_position) <= SHOP_INTERACT_RANGE
	var nearby_pet = find_nearby_pet() if followed_pet == null else null
	# Wegschicken verlangt seit dem 2026-09-23 ebenfalls Blickkontakt (Nutzer: "dass man da
	# auch drauf gucken muss ... dass das halt ein bisschen intuitiver wird"), aber ausdrücklich
	# KEINE Nähe: Ein folgendes Tier streift bis zu PET_FOLLOW_DISTANCE weit umher, mit einer
	# Nähebedingung müsste man warten, bis es zufällig herankommt. Eine eigene Variable statt
	# der Prüfung an zwei Stellen, damit Aufforderung und Tastendruck nie auseinanderlaufen.
	var pet_to_release = null
	if followed_pet != null and is_instance_valid(followed_pet.node) \
			and player_is_looking_at(followed_pet.node.global_position):
		pet_to_release = followed_pet

	# Reviewer-Nachprüfung Punkt 3: Liegt Müll UND ist man am Shop, gewinnt beim Tastendruck
	# immer der Müll (Rangfolge oben) - ohne diesen Zusatz würde die Shop-Zeile "F drücken
	# zum Einkaufen" etwas versprechen, das die Taste gerade nicht tut. Ein Text-Zusatz statt
	# optischer Abschwächung (kleiner/blasser), weil ein einzelnes Label nicht zwei Stile in
	# einer Zeile mischen kann, ohne auf RichTextLabel umzusteigen.
	var secondary_suffix = " (zuerst Müll aufheben)" if nearby_litter != null else ""
	# Der Eimer steht in der Rangfolge zwischen Müll und Shop: Aufheben bleibt vorn (häufigste
	# Aktion, und der Müll liegt meist neben dem Eimer, an dem er geworfen wurde), aber wer
	# gezielt einen Eimer anschaut, will ihn leeren und nicht zufällig im Shop landen, nur weil
	# der Eimer in SHOP_INTERACT_RANGE steht.
	var bucket_suffix = " (zuerst Müll aufheben)" if nearby_litter != null else ""
	if nearby_litter == null and bucket_to_empty != null:
		secondary_suffix = " (zuerst Eimer leeren)"

	var prompt_lines = []
	if nearby_litter != null:
		prompt_lines.append("🗑️ F drücken zum Aufheben")
	if bucket_to_empty != null:
		prompt_lines.append("🗑️ F drücken zum Leeren (%d/%d)%s" % [bucket_to_empty.count, BUCKET_CAPACITY, bucket_suffix])
	elif nearby_bucket != null:
		prompt_lines.append("🗑️ Mülleimer ist leer (0/%d)" % BUCKET_CAPACITY)
	if nearby_lamp != null:
		var lamp_suffix = ""
		if nearby_litter != null:
			lamp_suffix = " (zuerst Müll aufheben)"
		elif bucket_to_empty != null:
			lamp_suffix = " (zuerst Eimer leeren)"
		prompt_lines.append("💡 F drücken: Lampe %s%s" % ["ausschalten" if nearby_lamp.visible else "einschalten", lamp_suffix])
	if near_shop:
		prompt_lines.append("🏪 F drücken zum Einkaufen%s" % secondary_suffix)
	if pet_to_release != null:
		prompt_lines.append("🐾 B drücken, um %s wegzuschicken" % pet_to_release.name)
	elif nearby_pet != null:
		prompt_lines.append("🐾 B drücken, um %s zu rufen" % nearby_pet.name)

	if prompt_lines.is_empty():
		ui_shop_prompt.visible = false
		return
	ui_shop_prompt.visible = true
	ui_shop_prompt.text = "\n".join(prompt_lines)

	if f_just_pressed:
		if nearby_litter != null:
			nearby_litter.collect()
		elif bucket_to_empty != null:
			empty_bucket(bucket_to_empty)
		elif nearby_lamp != null:
			set_lamp_on(nearby_lamp, not nearby_lamp.visible)
			play_sound(SOUND_LAMP_SWITCH, 0.03)
		elif near_shop:
			open_shop()

	if b_just_pressed:
		if pet_to_release != null:
			release_pet()
			play_sound(SOUND_PET_RELEASE)
		elif nearby_pet != null:
			follow_pet(nearby_pet)
			play_sound(SOUND_PET_CALL)

func open_shop():
	shop_open = true
	player.input_enabled = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	ui_shop_prompt.visible = false
	refresh_shop_items()
	shop_panel.visible = true

func close_shop():
	shop_open = false
	player.input_enabled = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	shop_panel.visible = false

func refresh_shop_items():
	for child in shop_item_list.get_children():
		shop_item_list.remove_child(child)
		child.queue_free()

	for item in shop_items:
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)

		var info = Label.new()
		info.text = "%s — %s" % [item.name, item.desc]
		info.add_theme_font_size_override("font_size", 18)
		info.custom_minimum_size = Vector2(420, 0)
		info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(info)

		var button = Button.new()
		button.custom_minimum_size = Vector2(170, 40)
		if item.bought:
			button.text = "✓ Gekauft"
			button.disabled = true
		else:
			button.text = "%d 🚬 kaufen" % item.cost
			button.disabled = cigarette_collected < item.cost
			button.pressed.connect(buy_item.bind(item.id))
		row.add_child(button)

		shop_item_list.add_child(row)

	refresh_shop_goods()

## Reiter "Gegenstände": gleiche Zeilen wie bei den Fähigkeiten, nur ohne "Gekauft"-Zustand,
## weil man Gegenstände beliebig oft kauft.
func refresh_shop_goods():
	for child in shop_goods_list.get_children():
		shop_goods_list.remove_child(child)
		child.queue_free()

	for good in shop_goods:
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)

		var info = Label.new()
		info.text = "%s — Vorrat: %d (G: aufstellen)" % [good.name, bucket_stock]
		info.add_theme_font_size_override("font_size", 18)
		info.custom_minimum_size = Vector2(420, 0)
		info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(info)

		var button = Button.new()
		button.custom_minimum_size = Vector2(170, 40)
		button.text = "%d 🚬 kaufen" % good.cost
		button.disabled = cigarette_collected < good.cost
		button.pressed.connect(buy_good.bind(good.id))
		row.add_child(button)

		shop_goods_list.add_child(row)

func buy_good(good_id: String):
	for good in shop_goods:
		if good.id != good_id:
			continue
		if cigarette_collected < good.cost:
			return
		cigarette_collected -= good.cost
		match good_id:
			"trashcan":
				bucket_stock += 1
		play_sound(SOUND_BUY)
		update_ui()
		refresh_shop_items()
		save_game()
		return

func buy_item(item_id: String):
	for item in shop_items:
		if item.id != item_id or item.bought:
			continue
		if cigarette_collected < item.cost:
			return

		cigarette_collected -= item.cost
		item.bought = true
		apply_upgrade(item_id)
		play_sound(SOUND_BUY)
		update_ui()
		refresh_shop_items()
		save_game()
		return

func apply_upgrade(item_id: String):
	match item_id:
		"quiver":
			pickup_shape.shape.radius = 3.5
		"boots":
			# Playtest 2026-09-20: 1.5 war "viel zu krass" - der Sprint (SPRINT_MULTIPLIER 1.4)
			# stapelt obendrauf, mit 1.5 waren das 16,8 Einheiten pro Sekunde. 1.2 bleibt
			# spürbar, ohne die Welt an einem vorbeirauschen zu lassen. Beim selben Durchgang
			# ist auch SPEED von 8.0 auf 6.0 gefallen; mit beidem sind es jetzt 10,1.
			player.speed_multiplier = 1.2
		"magnet":
			pass  # wird in _process ausgewertet
		"gloves":
			value_per_cigarette = 2
		"balloon":
			# Der eigentliche Automatismus steckt in cigarette.gd (_on_area_entered prüft
			# auto_collect_enabled). Schon liegender Müll bekommt das Flag hier sofort
			# nachgereicht, sonst müsste man erst abwarten, bis neuer Müll nachkommt - neu
			# gespawnter Müll liest has_upgrade("balloon") ohnehin direkt in
			# spawn_single_cigarette().
			for node in get_tree().get_nodes_in_group("cigarette"):
				if is_instance_valid(node):
					node.auto_collect_enabled = true
			# Reviewer-Befund 7: area_entered feuert nur beim EINTRETEN in die PickupArea.
			# Müll, der beim Kauf schon drin liegt (typischerweise vom Magnet dorthin
			# gezogen), hätte das Flag zwar bekommen, aber nie erneut "eintreten" können und
			# wäre für immer dort liegen geblieben. Deshalb wird bereits überlappender Müll
			# hier einmalig direkt eingesammelt statt auf das nächste Area-Signal zu warten.
			# Reviewer-Nachprüfung: pickup_shape existiert erst nach setup_player() (siehe
			# CLAUDE.md, "Upgrades aus dem Spielstand wirken nicht") - mit diesem Zweig hängt
			# jetzt ein ZWEITES Upgrade (neben dem Köcher) an dieser Reihenfolge. In der
			# regulären Aufrufkette (apply_loaded_upgrades() nach setup_player(), buy_item()
			# nur bei existierendem Spieler) ist das immer erfüllt, die Absicherung hier ist
			# trotzdem billig und verhindert einen stillen Crash, falls das je nicht mehr gilt.
			if pickup_shape == null:
				return
			var pickup_area = pickup_shape.get_parent()
			for area in pickup_area.get_overlapping_areas():
				if area.is_in_group("cigarette"):
					area.collect()

func has_upgrade(item_id: String) -> bool:
	for item in shop_items:
		if item.id == item_id:
			return item.bought
	return false

## Reviewer-Befund 2026-09-20 (schwer): Ohne diese Kopplung zog der Magnet Müll bis auf 0,1 m
## an die Kapselmitte heran und ließ ihn dort liegen - ohne den Ballon sammelt niemand ihn dort
## automatisch ein, und manuell ist ein Haufen auf Brusthöhe kaum noch erreichbar (Blickwinkel
## 83-86° unter der Kamera-Achse). Der Haufen wuchs bis MAX_CIGARETTES, ab dem die Passanten
## nichts mehr werfen - die ganze Wegwerf-Inszenierung stirbt. Der Magnet wirkt deshalb jetzt
## nur noch zusammen mit dem Ballon: er zieht zusammen, die Automatik sammelt ein - das war
## vermutlich ohnehin die ursprüngliche Idee. Vom Nutzer am 2026-10-04 so belassen ("eigentlich
## ist es egal") - ohne Ballon tut der Magnet weiterhin nichts, das ist bekannt und gewollt.
func apply_magnet_pull(delta: float):
	if not has_upgrade("magnet") or not has_upgrade("balloon") or player == null:
		return
	for node in get_tree().get_nodes_in_group("cigarette"):
		if not is_instance_valid(node):
			continue
		# Fällt gerade aus der Hand eines Passanten - der Tween führt, nicht der Magnet
		if node.has_meta("falling"):
			continue
		var to_player = player.global_position - node.global_position
		var dist = to_player.length()
		if dist < MAGNET_RANGE and dist > 0.1:
			node.global_position += to_player.normalized() * MAGNET_PULL_SPEED * delta

## Kurzer Hinweis über der Aufforderungszeile (z.B. warum ein Eimer dort nicht stehen darf).
## Eigenes Label statt ui_shop_prompt: das wird jeden Frame von handle_interaction() überschrieben.
func show_notice(text: String):
	ui_notice_label.text = text
	ui_notice_label.modulate.a = 1.0
	ui_notice_label.visible = true
	if notice_tween != null and notice_tween.is_valid():
		notice_tween.kill()
	notice_tween = create_tween()
	notice_tween.tween_interval(2.0)
	notice_tween.tween_property(ui_notice_label, "modulate:a", 0.0, 0.5)
	notice_tween.tween_callback(func(): ui_notice_label.visible = false)

## Gibt einen Grund zurück, warum an dieser Stelle kein Eimer stehen darf, oder "" wenn frei.
## Gebäude, Shop, Teich, Gehege und Requisiten stehen mit block_radius in occupied_positions
## (Hügel mit 0.0 und damit außen vor - auf einem Hügel darf ein Eimer stehen, er bekommt seine
## Höhe aus get_hill_height_at()). Die eigenen Eimer stehen dort ebenfalls, werden aber vorher
## mit eigener Meldung geprüft.
func get_bucket_block_reason(pos: Vector3, check_trees: bool = true) -> String:
	var half = WORLD_SIZE / 2.0 - 2.0
	if abs(pos.x) > half or abs(pos.z) > half:
		return "Hier ist die Welt zu Ende."
	for bucket in placed_buckets:
		if Vector2(pos.x - bucket.pos.x, pos.z - bucket.pos.z).length() < BUCKET_MIN_SPACING:
			return "Hier steht schon ein Mülleimer."
	for occupied in occupied_positions:
		if occupied.block_radius <= 0.0:
			continue
		var offset = pos - occupied.pos
		offset.y = 0
		if offset.length() < occupied.block_radius + BUCKET_HALF_DIAGONAL * BUCKET_SCALE:
			return "Nicht auf Gebäuden, Shop, Teich oder Gehege."
	if not check_trees:
		return ""
	for tree in tree_positions:
		var offset = pos - tree.pos
		offset.y = 0
		if offset.length() < tree.radius:
			return "Ein Baum steht im Weg."
	return ""

## G: Eimer aus dem Vorrat vor dem Spieler aufstellen. Vorn ist die Blickrichtung des Spielers
## (reine Gier-Drehung, wie in player_is_looking_at()).
func try_place_bucket():
	if bucket_stock <= 0:
		show_notice("Kein Mülleimer im Vorrat (Shop, Reiter Gegenstände).")
		return
	var forward = -player.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var pos = player.global_position + forward * BUCKET_PLACE_DISTANCE
	pos.y = 0.0
	var reason = get_bucket_block_reason(pos)
	if reason != "":
		show_notice(reason)
		return
	bucket_stock -= 1
	spawn_bucket(pos, atan2(forward.x, forward.z) + PI, 0, 0)
	play_sound(SOUNDS_BIN_PLACE.pick_random())
	update_ui()
	save_game()

## Baut den Eimer in die Welt und trägt ihn als Laufhindernis ein. Gemeinsamer Weg für Aufstellen
## und Laden, damit beide dieselbe Kollision und denselben Radius bekommen.
func spawn_bucket(ground_pos: Vector3, y_rotation: float, count: int, value: int):
	ground_pos.y = get_hill_height_at(ground_pos)
	var node = BUCKET_MODEL.instantiate()
	node.scale = Vector3.ONE * BUCKET_SCALE
	node.position = ground_pos
	node.rotation.y = y_rotation
	add_child(node)
	# Werte in Modell-Einheiten, der Knoten skaliert die Kollisionsbox mit (CLAUDE.md,
	# "Kollisionsformen sind zu groß oder zu klein").
	add_box_collision(node, BUCKET_MODEL_SIZE)
	# Platzierungsradius 0: Deko darf neben dem Eimer wachsen, nur Laufende weichen aus.
	mark_occupied(ground_pos, 0.0, BUCKET_BLOCK_RADIUS)
	placed_buckets.append({
		"node": node,
		"pos": ground_pos,
		"count": count,
		"value": value,
		"occupied": occupied_positions.back(),
	})

## Entfernt alle aufgestellten Eimer samt Hindernis-Eintrag (nur für "Neues Spiel").
func clear_buckets():
	for bucket in placed_buckets:
		if is_instance_valid(bucket.node):
			bucket.node.queue_free()
		occupied_positions.erase(bucket.occupied)
	placed_buckets.clear()

## Liest den Spielstand zurück in die Welt - siehe Aufruf in _ready() für die Reihenfolge.
func restore_saved_buckets():
	for entry in pending_buckets:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		# JSON liefert Zahlen als float (CLAUDE.md, "Spielstand lädt, dann crasht das Spiel").
		var pos = Vector3(float(entry.get("x", 0.0)), 0.0, float(entry.get("z", 0.0)))
		# Seit dem Dorf-Umbau (2026-10-06) können alte Eimer in einem Haus, im Gehege oder im Shop
		# stehen. Der Nutzer (2026-10-14): ab damit ins Inventar. Der Inhalt wird gutgeschrieben, damit
		# nichts verloren geht. Bäume zählen hier nicht - sie sind pro Start neu gewürfelt.
		if get_bucket_block_reason(pos, false) != "":
			bucket_stock += 1
			cigarette_collected += maxi(int(entry.get("value", 0)), 0)
			continue
		spawn_bucket(pos, float(entry.get("rot", 0.0)),
				clampi(int(entry.get("count", 0)), 0, BUCKET_CAPACITY), maxi(int(entry.get("value", 0)), 0))
	pending_buckets = []

## Nächster Eimer in Reichweite UND Blickrichtung - dieselben Regeln wie beim Aufheben
## (find_nearby_litter()), auch dieselbe Reichweite, damit der Köcher auch hier gilt.
func find_nearby_bucket():
	if player == null or pickup_shape == null:
		return null
	var closest = null
	var closest_dist = pickup_shape.shape.radius
	for bucket in placed_buckets:
		var dist = player.global_position.distance_to(bucket.pos)
		if dist > closest_dist or not player_is_looking_at(bucket.pos):
			continue
		closest = bucket
		closest_dist = dist
	return closest

## F am Eimer: Inhalt gutschreiben, als hätte der Spieler ihn aufgehoben (value_per_cigarette,
## also die Greifzange, zählt mit; Level-Check wie in _on_cigarette_collected(); der Sound ist ein eigener, siehe unten).
## active_cigarettes bleibt unberührt: Müll im Eimer lag nie auf dem Boden und zählt nicht
## gegen MAX_CIGARETTES.
func empty_bucket(bucket):
	cigarette_collected += bucket.value * value_per_cigarette
	bucket.count = 0
	bucket.value = 0
	spawn_pickup_particles(bucket.pos + Vector3(0, 0.8, 0))
	# Nur das Metallklappern, kein Aufhebeton dazu: Beide gleichzeitig überlagerten sich
	# hörbar (Nutzer am 2026-10-04). Das Klappern sagt ohnehin schon „Eimer geleert".
	play_sound(SOUNDS_BIN_EMPTY.pick_random())
	player.play_pickup_gesture()
	update_ui()
	check_level_up()
	save_game()

## Wahl beim fälligen Wurf eines Passanten: Eimer oder Boden. n = nicht volle Eimer im Umkreis,
## Chance 1 - BUCKET_MISS_CHANCE^n. Gibt den nächsten nicht vollen Eimer zurück oder null.
func pick_bucket_for_drop(npc_pos: Vector3):
	var nearest = null
	var nearest_dist = INF
	var n = 0
	for bucket in placed_buckets:
		# Eimer im Shop-Platz sind für Passanten tabu, sonst lockt er sie in die Sperrzone.
		if is_in_shop_zone(bucket.pos) or bucket.count >= BUCKET_CAPACITY:
			continue
		var dist = Vector2(npc_pos.x - bucket.pos.x, npc_pos.z - bucket.pos.z).length()
		if dist > BUCKET_USE_RADIUS:
			continue
		n += 1
		if dist < nearest_dist:
			nearest = bucket
			nearest_dist = dist
	if n == 0 or randf() >= 1.0 - pow(BUCKET_MISS_CHANCE, n):
		return null
	return nearest

func setup_sky():
	# Echter Himmel + Umgebungslicht. Ohne das sind alle von der Sonne abgewandten Flächen pechschwarz.
	var world_env = WorldEnvironment.new()
	var env = Environment.new()

	var sky_material = ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.28, 0.5, 0.88)
	sky_material.sky_horizon_color = Color(0.72, 0.84, 0.95)
	sky_material.ground_bottom_color = Color(0.25, 0.4, 0.28)
	sky_material.ground_horizon_color = Color(0.68, 0.8, 0.92)
	sky_material.sun_angle_max = 12.0

	var sky = Sky.new()
	sky.sky_material = sky_material

	env.background_mode = Environment.BG_SKY
	env.sky = sky
	# Explizite Ambient-Farbe statt Himmel-Ambient: funktioniert zuverlässig in jedem Renderer
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.72, 0.85)
	env.ambient_light_energy = 0.55

	world_env.environment = env
	add_child(world_env)

	var light = DirectionalLight3D.new()
	light.rotation = Vector3(-PI/3.2, PI/4, 0)
	light.shadow_enabled = true
	add_child(light)

func setup_ground():
	var ground_body = StaticBody3D.new()
	add_child(ground_body)

	var shape = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = Vector3(WORLD_SIZE + 20, 1.0, WORLD_SIZE + 20)
	shape.shape = box_shape
	shape.position.y = -0.5
	ground_body.add_child(shape)

	var mesh = MeshInstance3D.new()
	var mesh_obj = BoxMesh.new()
	mesh_obj.size = Vector3(WORLD_SIZE + 20, 1.0, WORLD_SIZE + 20)
	mesh.position.y = -0.5
	mesh.mesh = mesh_obj
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.3, 0.75, 0.25)
	mat.roughness = 0.7
	mesh.set_surface_override_material(0, mat)
	ground_body.add_child(mesh)

## Legt die drei Audio-Busse an (zur Laufzeit statt in einem .tres, siehe CLAUDE.md: kein
## Handeditieren) und startet Musik und Ambiente. Die Busse hängen alle an Master.
func setup_sounds():
	for bus_name in BUS_BASE_DB:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx = AudioServer.get_bus_count() - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")
		apply_bus_volume(bus_name)

	# Loop im Code statt per Import-Einstellung: so steht es hier im Quelltext nachlesbar.
	for stream in [MUSIC_WORLD, MUSIC_SHOP, AMBIENT_LOOP]:
		stream.loop = true

	music_world_player = make_loop_player(MUSIC_WORLD, "Music")
	music_shop_player = make_loop_player(MUSIC_SHOP, "Music")
	make_loop_player(AMBIENT_LOOP, "Ambient")
	# Beide Musikstücke laufen dauerhaft mit, nur die Lautstärken werden gegeneinander geblendet -
	# so beginnt die Welt-Musik nach einem Shopbesuch nicht von vorn.
	update_music_blend(0.0)

func make_loop_player(stream: AudioStream, bus_name: String) -> AudioStreamPlayer:
	var audio_player = AudioStreamPlayer.new()
	audio_player.stream = stream
	audio_player.bus = bus_name
	add_child(audio_player)
	audio_player.play()
	return audio_player

## Reglerwert (0..1) und Grundpegel zusammen: 0 schaltet den Bus stumm, sonst linear -> dB
## auf den Grundpegel aufgeschlagen (Regler 100 % = Grundpegel).
func apply_bus_volume(bus_name: String):
	var idx = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var v = bus_volumes[bus_name]
	AudioServer.set_bus_mute(idx, v <= 0.001)
	AudioServer.set_bus_volume_db(idx, BUS_BASE_DB[bus_name] + linear_to_db(maxf(v, 0.001)))

## Blendet Welt- und Shop-Musik gegeneinander (gleichleistend: cos/sin), statt hart umzuschalten.
## Maßgeblich ist die Nähe zum Marktstand, nicht das geöffnete Shop-Panel.
func update_music_blend(delta: float):
	if music_world_player == null:
		return
	if player != null:
		var dist = Vector2(player.global_position.x - shop_position.x, player.global_position.z - shop_position.z).length()
		if dist <= SHOP_MUSIC_ENTER_RADIUS:
			shop_music_target = true
		elif dist >= SHOP_MUSIC_LEAVE_RADIUS:
			shop_music_target = false
	shop_music_blend = move_toward(shop_music_blend, 1.0 if shop_music_target else 0.0, delta / MUSIC_CROSSFADE_TIME)
	music_world_player.volume_db = linear_to_db(maxf(cos(shop_music_blend * PI / 2.0), 0.0001))
	music_shop_player.volume_db = linear_to_db(maxf(sin(shop_music_blend * PI / 2.0), 0.0001))

## Aufheben: zufällig einer von zwei Plucks, leicht verstimmt (siehe PICKUP_PITCH_SPREAD).
func play_pickup_sound():
	play_sound(SOUNDS_PICKUP.pick_random(), PICKUP_PITCH_SPREAD)

## Allgemeiner Effekt-Ton auf dem SFX-Bus. pitch_spread 0.06 = Tonhöhe zufällig ±6 %.
func play_sound(stream: AudioStream, pitch_spread: float = 0.0, volume_db: float = 0.0):
	var audio_player = AudioStreamPlayer.new()
	audio_player.bus = "SFX"
	audio_player.stream = stream
	audio_player.volume_db = volume_db
	audio_player.pitch_scale = 1.0 + randf_range(-pitch_spread, pitch_spread)
	add_child(audio_player)
	audio_player.play()
	audio_player.finished.connect(audio_player.queue_free)

## Wie play_sound(), aber verortet: nur in der Nähe zu hören (BIN_SOUND_MAX_DISTANCE).
func play_sound_3d(stream: AudioStream, pos: Vector3, pitch_spread: float = 0.05):
	var audio_player = AudioStreamPlayer3D.new()
	audio_player.bus = "SFX"
	audio_player.stream = stream
	audio_player.max_distance = BIN_SOUND_MAX_DISTANCE
	audio_player.unit_size = BIN_SOUND_UNIT_SIZE
	audio_player.pitch_scale = 1.0 + randf_range(-pitch_spread, pitch_spread)
	add_child(audio_player)
	audio_player.global_position = pos
	audio_player.play()
	audio_player.finished.connect(audio_player.queue_free)

func spawn_pickup_particles(pos: Vector3):
	var particles = GPUParticles3D.new()
	add_child(particles)
	particles.global_position = pos
	particles.amount = 14
	particles.lifetime = 0.6
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.emitting = true

	var mat = ParticleProcessMaterial.new()
	mat.direction = Vector3(0, 1, 0)
	mat.spread = 60.0
	mat.initial_velocity_min = 2.0
	mat.initial_velocity_max = 4.5
	mat.gravity = Vector3(0, -9.8, 0)
	mat.scale_min = 0.06
	mat.scale_max = 0.16
	mat.color = Color(1.0, 0.8, 0.2)
	particles.process_material = mat

	var particle_mesh = SphereMesh.new()
	particle_mesh.radius = 0.06
	particle_mesh.height = 0.12
	particles.draw_pass_1 = particle_mesh

	get_tree().create_timer(particles.lifetime + 0.3).timeout.connect(particles.queue_free)

func show_level_up_popup(title: String, level: int):
	var popup = Label.new()
	popup.text = "🎉 LEVEL %d\n%s" % [level, title]
	popup.add_theme_font_size_override("font_size", 48)
	popup.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.size = Vector2(500, 120)
	var viewport_size = get_viewport().get_visible_rect().size
	popup.position = Vector2(viewport_size.x / 2 - 250, viewport_size.y / 2 - 100)
	ui_canvas.add_child(popup)

	var tween = create_tween()
	popup.scale = Vector2(0.5, 0.5)
	popup.pivot_offset = Vector2(250, 60)
	tween.tween_property(popup, "scale", Vector2(1.2, 1.2), 0.3).set_trans(Tween.TRANS_BACK)
	tween.tween_property(popup, "scale", Vector2(1.0, 1.0), 0.15)
	tween.tween_interval(1.2)
	tween.tween_property(popup, "modulate:a", 0.0, 0.6)
	tween.tween_callback(popup.queue_free)

func check_level_up():
	var new_level = current_level
	for i in range(LEVEL_MILESTONES.size() - 1, -1, -1):
		if cigarette_collected >= LEVEL_MILESTONES[i]:
			new_level = i
			break
	if new_level > current_level:
		current_level = new_level
		show_level_up_popup(LEVEL_TITLES[current_level], current_level)
		play_sound(SOUND_LEVELUP)
		save_game()

## Liest nur die reinen Daten (Zigaretten, Level, Charakter, gekaufte Items) - noch ohne sie
## anzuwenden, da z.B. pickup_shape (für den Köcher) erst nach setup_player() existiert.
## apply_loaded_upgrades() muss danach separat aufgerufen werden.
func load_save_data() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var content = file.get_as_text()
	file.close()

	var json = JSON.new()
	if json.parse(content) != OK:
		return false
	var parsed = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		return false

	# JSON kennt keinen Unterschied zwischen Ganzzahl und Kommazahl - Godots JSON-Parser
	# liefert für Zahlen daher immer float zurück. Ohne int()-Cast wird z.B. selected_character
	# zu einem float, was später bei cycle_character()'s %-Operator (float % int) crasht.
	cigarette_collected = int(parsed.get("cigarette_collected", 0))
	current_level = int(parsed.get("current_level", 0))
	selected_character = int(parsed.get("selected_character", 0))
	value_per_cigarette = int(parsed.get("value_per_cigarette", 1))
	# clampi(), weil ein von Hand verbogener oder älterer Spielstand sonst mit einem Index
	# außerhalb von UI_SCALE_OPTIONS beim ersten apply_ui_scale() crashen würde.
	current_ui_scale_index = clampi(int(parsed.get("ui_scale_index", 0)), 0, UI_SCALE_OPTIONS.size() - 1)
	pending_bought_flags = parsed.get("shop_items_bought", [])
	# Lautstärke: alte Spielstände kennen die Schlüssel nicht -> Standard 1.0. float() wegen der
	# JSON-Zahlen, clampf() gegen von Hand verbogene Werte.
	for bus_name in bus_volumes:
		bus_volumes[bus_name] = clampf(float(parsed.get("volume_" + bus_name.to_lower(), 1.0)), 0.0, 1.0)
	# Mülleimer: alte Spielstände kennen die Schlüssel nicht - dann Vorrat 0, keine Eimer.
	bucket_stock = maxi(int(parsed.get("bucket_stock", 0)), 0)
	var saved_buckets = parsed.get("buckets", [])
	pending_buckets = saved_buckets if typeof(saved_buckets) == TYPE_ARRAY else []
	return true

## Wendet die geladenen Shop-Upgrades an - erst aufrufbar, nachdem der Spieler existiert.
func apply_loaded_upgrades():
	for i in range(min(pending_bought_flags.size(), shop_items.size())):
		if pending_bought_flags[i]:
			shop_items[i].bought = true
			apply_upgrade(shop_items[i].id)

func save_game():
	var save_data = {
		"cigarette_collected": cigarette_collected,
		"current_level": current_level,
		"selected_character": selected_character,
		"value_per_cigarette": value_per_cigarette,
		"ui_scale_index": current_ui_scale_index,
		"volume_music": bus_volumes["Music"],
		"volume_sfx": bus_volumes["SFX"],
		"volume_ambient": bus_volumes["Ambient"],
		"shop_items_bought": shop_items.map(func(item): return item.bought),
		# Eigene Schlüssel, nicht in shop_items_bought: Eimer kauft man mehrfach. Position nur als
		# x/z (die Höhe kommt beim Laden aus dem Gelände), Füllstand als Stückzahl plus Wert.
		"bucket_stock": bucket_stock,
		"buckets": placed_buckets.map(func(b): return {
			"x": b.pos.x, "z": b.pos.z, "rot": b.node.rotation.y, "count": b.count, "value": b.value,
		}),
	}
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()

## Setzt den Fortschritt zurück (für "Neues Spiel", wenn schon ein Spielstand existiert).
func reset_progress():
	cigarette_collected = 0
	current_level = 0
	value_per_cigarette = 1
	bucket_stock = 0
	clear_buckets()
	# Reviewer-Hinweis: item.bought muss VOR dem Neuauslegen unten (spawn_initial_cigarettes())
	# zurückgesetzt sein. auto_collect_enabled (Ladungsballon-Upgrade) braucht dadurch KEINEN
	# eigenen Reset hier - jeder frisch gespawnte Müll liest has_upgrade("balloon") in
	# spawn_single_cigarette() direkt neu aus, und der ist zu diesem Zeitpunkt schon false. Der
	# gesamte alte Müll wird ohnehin weiter unten gelöscht, es bleibt also nichts mit einem noch
	# gesetzten Flag übrig. Wer diese Funktion mal so "optimiert", dass liegender Müll bei
	# "Neues Spiel" erhalten bleibt, reißt genau diese Reihenfolge-Abhängigkeit auf.
	for item in shop_items:
		item.bought = false
	if pickup_shape != null:
		pickup_shape.shape.radius = PICKUP_RADIUS_BASE
	if player != null:
		player.speed_multiplier = 1.0
		# Ausdauer ist flüchtig (nicht Teil des Spielstands) - ohne Reset hier würde "Neues
		# Spiel" mit dem Vorrat und ggf. der Sperre aus der vorigen Sitzung starten, im
		# schlimmsten Fall leer und im Zwangs-Gehen.
		player.stamina = player.STAMINA_MAX
		player.stamina_locked = false
		player.stamina_regen_delay_timer = 0.0
	# Nach "Neues Spiel" lag der alte Müll sonst genau so herum wie vorher - aufgesammelt hat
	# man ihn ja nicht, nur den Zähler verloren. Also alles weg und den Grundbestand neu
	# auslegen, damit ein neues Spiel auch eine neue Welt ist.
	for litter in get_tree().get_nodes_in_group("litter"):
		litter.queue_free()
	active_cigarettes = 0
	spawn_initial_cigarettes()
	update_ui()

func update_ui():
	ui_label.text = "🚬 Zigaretten: %d" % cigarette_collected
	# Nur sichtbar, solange etwas im Vorrat liegt - sonst steht dauerhaft eine Null im HUD.
	ui_bucket_label.visible = bucket_stock > 0
	ui_bucket_label.text = "🗑️ Mülleimer im Vorrat: %d (G zum Aufstellen)" % bucket_stock
	var title = LEVEL_TITLES[current_level]
	if current_level + 1 < LEVEL_MILESTONES.size():
		var prev_milestone = LEVEL_MILESTONES[current_level]
		var next_milestone = LEVEL_MILESTONES[current_level + 1]
		ui_level_label.text = "Level %d: %s (nächstes Level: %d)" % [current_level, title, next_milestone]
		var progress = float(cigarette_collected - prev_milestone) / float(next_milestone - prev_milestone) * 100.0
		ui_progress.value = progress
	else:
		ui_level_label.text = "Level %d: %s (MAX LEVEL)" % [current_level, title]
		ui_progress.value = 100

# Beide HUD-Balken sind ProgressBar im Default-Theme, gleiche Größe, 27px übereinander -
# ohne Farbunterschied kaum zu unterscheiden. modulate reicht, kein eigenes Theme nötig.
const STAMINA_BAR_COLOR_NORMAL = Color(0.35, 0.75, 1.0) # kühles Blau, deutlich von Gold/Rot getrennt
const STAMINA_BAR_COLOR_LOCKED = Color(0.9, 0.25, 0.2) # rötlich: Zwangs-Gehen, sichtbar statt nur im F3-Overlay

## Nur sichtbar, solange der Vorrat nicht voll ist - ein Balken, der die meiste Zeit
## angezeigt würde, obwohl er nichts zu sagen hat, widerspricht GDD Abschnitt 7.
func update_stamina_bar():
	if player == null:
		return
	var ratio = player.stamina / player.STAMINA_MAX
	ui_stamina_bar.visible = ratio < 1.0
	ui_stamina_bar.value = ratio * 100.0
	# Rötlich im Zwangs-Gehen, sonst Blau - sonst erfährt man von der Sperre nur im
	# F3-Debug-Overlay, das im normalen Spiel aus ist.
	ui_stamina_bar.modulate = STAMINA_BAR_COLOR_LOCKED if player.stamina_locked else STAMINA_BAR_COLOR_NORMAL

func setup_ui():
	ui_canvas = CanvasLayer.new()
	add_child(ui_canvas)

	ui_label = Label.new()
	ui_label.text = "🚬 Zigaretten: 0"
	ui_label.add_theme_font_size_override("font_size", 36)
	ui_label.position = Vector2(30, 30)
	ui_canvas.add_child(ui_label)

	ui_level_label = Label.new()
	ui_level_label.text = "Level 0: Anfänger"
	ui_level_label.add_theme_font_size_override("font_size", 20)
	ui_level_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	ui_level_label.position = Vector2(30, 85)
	ui_canvas.add_child(ui_level_label)

	ui_progress = ProgressBar.new()
	ui_progress.position = Vector2(30, 118)
	ui_progress.size = Vector2(320, 18)
	ui_progress.show_percentage = false
	ui_progress.value = 0
	# Gold wie ui_level_label, damit der XP-Balken auf den ersten Blick vom Ausdauerbalken
	# darunter unterscheidbar ist (siehe STAMINA_BAR_COLOR_* an update_stamina_bar()).
	ui_progress.modulate = Color(1.0, 0.85, 0.3)
	ui_canvas.add_child(ui_progress)

	# Ausdauerbalken - gleiche Optik wie ui_progress, nur weiter unten und standardmäßig
	# unsichtbar. Nur sichtbar, wenn der Vorrat nicht voll ist (siehe update_stamina_bar()) -
	# GDD Abschnitt 7: Erkunden, nicht Zahlen anstarren.
	ui_stamina_bar = ProgressBar.new()
	ui_stamina_bar.position = Vector2(30, 145)
	ui_stamina_bar.size = Vector2(320, 18)
	ui_stamina_bar.show_percentage = false
	ui_stamina_bar.value = 100
	ui_stamina_bar.visible = false
	ui_stamina_bar.modulate = STAMINA_BAR_COLOR_NORMAL
	ui_canvas.add_child(ui_stamina_bar)

	# Unter dem (meist unsichtbaren) Ausdauerbalken bei y 145 bis 163.
	ui_bucket_label = Label.new()
	ui_bucket_label.add_theme_font_size_override("font_size", 18)
	ui_bucket_label.position = Vector2(30, 172)
	ui_bucket_label.visible = false
	ui_canvas.add_child(ui_bucket_label)

	# Einzeiler über der Aufforderungszeile, siehe show_notice().
	ui_notice_label = Label.new()
	ui_notice_label.add_theme_font_size_override("font_size", 22)
	ui_notice_label.add_theme_color_override("font_color", Color(1.0, 0.7, 0.55))
	ui_notice_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	ui_notice_label.offset_left = -400
	ui_notice_label.offset_right = 400
	ui_notice_label.offset_top = -180
	ui_notice_label.offset_bottom = -140
	ui_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui_notice_label.visible = false
	ui_canvas.add_child(ui_notice_label)

	ui_shop_prompt = Label.new()
	ui_shop_prompt.add_theme_font_size_override("font_size", 22)
	ui_shop_prompt.add_theme_color_override("font_color", Color(1.0, 1.0, 0.6))
	ui_shop_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	ui_shop_prompt.offset_left = -300
	ui_shop_prompt.offset_right = 300
	# Reviewer-Nachprüfung: War für eine Zeile bemessen (40px), handle_interaction() zeigt seit
	# der Aufheben-Umstellung aber bis zu zwei gestapelte Zeilen gleichzeitig (Müll + Shop/Tier).
	# Zwei Zeilen bei Schriftgröße 22 brauchen ca. 56-60px - der Kasten ist jetzt entsprechend höher.
	ui_shop_prompt.offset_top = -130
	ui_shop_prompt.offset_bottom = -70
	ui_shop_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui_shop_prompt.visible = false
	ui_canvas.add_child(ui_shop_prompt)

	build_shop_panel()
	build_start_menu()

## Startbildschirm - erscheint sofort beim Spielstart, friert den Spieler ein, bis "Spiel
## starten" gedrückt wird. Von hier aus sind Charakterauswahl und Einstellungen erreichbar,
## bevor man überhaupt in die Welt losläuft.
func build_start_menu():
	start_menu_panel = PanelContainer.new()
	start_menu_panel.set_anchors_preset(Control.PRESET_CENTER)
	start_menu_panel.offset_left = -260
	start_menu_panel.offset_right = 260
	start_menu_panel.offset_top = -200
	start_menu_panel.offset_bottom = 200
	start_menu_panel.visible = false
	ui_canvas.add_child(start_menu_panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	start_menu_panel.add_child(margin)

	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	margin.add_child(column)

	var title = Label.new()
	title.text = "🚬 Kippen-Sammler"
	title.add_theme_font_size_override("font_size", 32)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)

	var subtitle = Label.new()
	subtitle.text = "Sammle Zigarettenstummel, level auf und kauf dir Upgrades im Shop"
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD
	column.add_child(subtitle)

	var start_button = Button.new()
	start_button.text = "▶ Weiterspielen" if has_save_file else "▶ Spiel starten"
	start_button.custom_minimum_size = Vector2(0, 50)
	start_button.add_theme_font_size_override("font_size", 20)
	start_button.pressed.connect(start_game)
	column.add_child(start_button)

	if has_save_file:
		var new_game_button = Button.new()
		new_game_button.text = "Neues Spiel (Fortschritt löschen)"
		new_game_button.custom_minimum_size = Vector2(0, 34)
		new_game_button.pressed.connect(func():
			reset_progress()
			save_game()
			start_game()
		)
		column.add_child(new_game_button)

	var character_button = Button.new()
	character_button.text = "🧍 Charakter wählen"
	character_button.custom_minimum_size = Vector2(0, 40)
	character_button.pressed.connect(open_character_select)
	column.add_child(character_button)

	var settings_button = Button.new()
	settings_button.text = "⚙ Einstellungen"
	settings_button.custom_minimum_size = Vector2(0, 40)
	settings_button.pressed.connect(open_settings)
	column.add_child(settings_button)

	var quit_button = Button.new()
	quit_button.text = "Spiel beenden"
	quit_button.custom_minimum_size = Vector2(0, 38)
	quit_button.pressed.connect(func():
		save_game()
		get_tree().quit()
	)
	column.add_child(quit_button)

func show_start_menu():
	start_menu_open = true
	start_menu_panel.visible = true
	player.input_enabled = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func start_game():
	start_menu_open = false
	start_menu_panel.visible = false
	player.input_enabled = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

## F3 blendet ein Debug-Overlay ein/aus (wie in Minecraft) - FPS, Position, interne Zähler.
func setup_debug_overlay():
	debug_overlay = Label.new()
	debug_overlay.add_theme_font_size_override("font_size", 15)
	debug_overlay.add_theme_color_override("font_color", Color(0.5, 1.0, 0.5))
	debug_overlay.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	debug_overlay.add_theme_constant_override("shadow_offset_x", 1)
	debug_overlay.add_theme_constant_override("shadow_offset_y", 1)
	debug_overlay.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	debug_overlay.offset_left = -280
	debug_overlay.offset_right = -10
	debug_overlay.offset_top = 10
	debug_overlay.offset_bottom = 260
	debug_overlay.visible = false
	ui_canvas.add_child(debug_overlay)

func handle_debug_overlay_toggle():
	var pressed = Input.is_key_pressed(KEY_F3)
	var just_pressed = pressed and not f3_was_pressed
	f3_was_pressed = pressed
	if just_pressed:
		debug_overlay_visible = not debug_overlay_visible
		debug_overlay.visible = debug_overlay_visible

func update_debug_overlay():
	if not debug_overlay_visible or player == null:
		return
	var pos = player.global_position
	var view_mode = "Third-Person" if player.third_person else "First-Person"
	var bucket_fills = []
	for bucket in placed_buckets:
		bucket_fills.append(str(bucket.count))
	debug_overlay.text = "FPS: %d (%.1f ms)\nPosition: %.1f / %.1f / %.1f\nAnsicht: %s\nAktive Müllstücke: %d / %d\nLevel: %d | Wert-Multiplikator: %d\nPassanten: %d | Tiere: %d\nGerufenes Tier: %s\nAusdauer: %.1f / %.1f s%s\nDucken: %s\nMülleimer: %d (Vorrat %d) [%s]/%d" % [
		Engine.get_frames_per_second(),
		1000.0 / max(Engine.get_frames_per_second(), 1),
		pos.x, pos.y, pos.z,
		view_mode,
		active_cigarettes, MAX_CIGARETTES,
		current_level, value_per_cigarette,
		walking_npcs.size(), pets.size(),
		followed_pet.name if followed_pet != null else "-",
		player.stamina, player.STAMINA_MAX, " (Zwangs-Gehen)" if player.stamina_locked else "",
		"ja" if player.is_crouching else "nein",
		placed_buckets.size(), bucket_stock, ",".join(bucket_fills), BUCKET_CAPACITY,
	]

func build_shop_panel():
	shop_panel = PanelContainer.new()
	shop_panel.set_anchors_preset(Control.PRESET_CENTER)
	shop_panel.offset_left = -360
	shop_panel.offset_right = 360
	shop_panel.offset_top = -250
	shop_panel.offset_bottom = 250
	shop_panel.visible = false
	ui_canvas.add_child(shop_panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	shop_panel.add_child(margin)

	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)

	var title = Label.new()
	title.text = "🏪 Kippen-Shop"
	title.add_theme_font_size_override("font_size", 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)

	# Zwei Reiter wie im Einstellungsmenü (add_settings_tab()): "Fähigkeiten" sind die einmaligen
	# Upgrades aus shop_items, "Gegenstände" das, was man mehrfach kauft (shop_goods). Feste
	# Mindesthöhe, damit das Panel beim Reiterwechsel nicht springt.
	var shop_tabs = TabContainer.new()
	shop_tabs.custom_minimum_size = Vector2(0, 290)
	column.add_child(shop_tabs)

	shop_item_list = add_settings_tab(shop_tabs, "Fähigkeiten")
	shop_item_list.add_theme_constant_override("separation", 10)
	shop_goods_list = add_settings_tab(shop_tabs, "Gegenstände")
	shop_goods_list.add_theme_constant_override("separation", 10)

	var hint = Label.new()
	hint.text = "F zum Schließen"
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(hint)

	build_settings_panel()

## Die einzige Liste der Steuerung im Spiel, seit die Hinweiszeile aus dem HUD verschwunden
## ist. Sie ist vorerst reiner Text: Die Tasten selbst stehen weiterhin fest in player.gd
## (_physics_process, _input) und in handle_interaction()/handle_escape_key() hier. Sobald
## sie frei belegbar werden (TASKS.md, "Tastenbelegung im Einstellungsmenü änderbar"), wird
## diese Liste zur Quelle und die Tastenabfragen holen sich ihren Wert hier ab - deshalb
## steht sie schon jetzt an einer Stelle statt in zehn einzelnen Labels.
const CONTROL_BINDINGS = [
	["Bewegen", "W / A / S / D"],
	["Umschauen", "Maus"],
	["Springen", "Leertaste"],
	["Sprinten", "Shift halten"],
	["Ducken", "Strg halten"],
	["Ansicht wechseln", "V"],
	["Aufheben, Leeren, Lampe, Shop", "F"],
	["Mülleimer aufstellen", "G"],
	["Tier rufen / wegschicken", "B"],
	["Menü / zurück", "ESC"],
	["Debug-Infos", "F3"],
]

func build_settings_panel():
	settings_panel = PanelContainer.new()
	settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	settings_panel.offset_left = -290
	settings_panel.offset_right = 290
	settings_panel.offset_top = -250
	settings_panel.offset_bottom = 250
	settings_panel.visible = false
	ui_canvas.add_child(settings_panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	settings_panel.add_child(margin)

	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	margin.add_child(column)

	var title = Label.new()
	title.text = "⚙ Einstellungen"
	title.add_theme_font_size_override("font_size", 32)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)

	# Tabs statt einer einzigen langen Spalte: Bei UI-Größe 200 % stehen nur 540 Einheiten
	# Höhe zur Verfügung, und die Spalte war mit der UI-Größen-Zeile schon randvoll. Die
	# feste Höhe deckelt das Panel unabhängig davon, wie viel in einem Tab steht; was nicht
	# hineinpasst, scrollt (siehe add_settings_tab()). "Weiter spielen" und "Spiel beenden"
	# bleiben bewusst außerhalb der Tabs - die müssen immer erreichbar sein.
	var tabs = TabContainer.new()
	tabs.custom_minimum_size = Vector2(0, 260)
	column.add_child(tabs)

	var general = add_settings_tab(tabs, "Allgemein")

	var resolution_select = OptionButton.new()
	for res in RESOLUTIONS:
		resolution_select.add_item("%d × %d" % [res.x, res.y])
	resolution_select.selected = current_resolution_index
	resolution_select.item_selected.connect(_on_resolution_selected)
	general.add_child(make_settings_row("Auflösung", resolution_select))

	var ui_scale_select = OptionButton.new()
	for factor in UI_SCALE_OPTIONS:
		ui_scale_select.add_item("%d %%" % roundi(factor * 100.0))
	ui_scale_select.selected = current_ui_scale_index
	ui_scale_select.item_selected.connect(_on_ui_scale_selected)
	general.add_child(make_settings_row("UI-Größe", ui_scale_select))

	var fullscreen_check = CheckBox.new()
	fullscreen_check.text = "aktiviert"
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	general.add_child(make_settings_row("Vollbild", fullscreen_check))

	var vsync_check = CheckBox.new()
	vsync_check.text = "aktiviert"
	vsync_check.button_pressed = true
	vsync_check.toggled.connect(_on_vsync_toggled)
	general.add_child(make_settings_row("V-Sync", vsync_check))

	var sensitivity_slider = HSlider.new()
	sensitivity_slider.min_value = 0.5
	sensitivity_slider.max_value = 3.0
	sensitivity_slider.step = 0.1
	sensitivity_slider.value = 1.0
	sensitivity_slider.custom_minimum_size = Vector2(240, 0)
	sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	general.add_child(make_settings_row("Maus-Empfindlichkeit", sensitivity_slider))

	var fov_slider = HSlider.new()
	fov_slider.min_value = 60
	fov_slider.max_value = 110
	fov_slider.step = 1
	fov_slider.value = 75
	fov_slider.custom_minimum_size = Vector2(240, 0)
	fov_slider.value_changed.connect(_on_fov_changed)
	general.add_child(make_settings_row("Sichtfeld", fov_slider))

	var character_button = Button.new()
	character_button.text = "🧍 Charakter wählen"
	character_button.custom_minimum_size = Vector2(0, 40)
	character_button.pressed.connect(open_character_select)
	general.add_child(character_button)

	var sound_tab = add_settings_tab(tabs, "Ton")
	for entry in [["Music", "Musik"], ["SFX", "Effekte"], ["Ambient", "Ambiente"]]:
		var volume_slider = HSlider.new()
		volume_slider.min_value = 0.0
		volume_slider.max_value = 1.0
		volume_slider.step = 0.05
		volume_slider.value = bus_volumes[entry[0]]
		volume_slider.custom_minimum_size = Vector2(240, 0)
		volume_slider.value_changed.connect(_on_volume_changed.bind(entry[0]))
		# Gespeichert wird erst beim Loslassen, nicht bei jedem Zwischenwert während des Ziehens.
		volume_slider.drag_ended.connect(func(_changed): save_game())
		sound_tab.add_child(make_settings_row(entry[1], volume_slider))

	build_controls_tab(add_settings_tab(tabs, "Steuerung"))

	var close_button = Button.new()
	close_button.text = "Weiter spielen"
	close_button.custom_minimum_size = Vector2(0, 44)
	close_button.pressed.connect(close_settings)
	column.add_child(close_button)

	var quit_button = Button.new()
	quit_button.text = "Spiel beenden"
	quit_button.custom_minimum_size = Vector2(0, 38)
	quit_button.pressed.connect(func():
		save_game()
		get_tree().quit()
	)
	column.add_child(quit_button)

	build_character_panel()

## Legt einen Tab an und gibt die Spalte zurück, in die sein Inhalt kommt. Der Name des
## ScrollContainers ist zugleich die Tab-Beschriftung - so liest TabContainer sie aus.
## Gescrollt wird nur senkrecht; waagerechtes Scrollen würde Zeilen abschneiden, statt sie
## umbrechen zu lassen.
func add_settings_tab(tabs: TabContainer, tab_name: String) -> VBoxContainer:
	var scroll = ScrollContainer.new()
	scroll.name = tab_name
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)

	var inner = MarginContainer.new()
	inner.add_theme_constant_override("margin_left", 8)
	inner.add_theme_constant_override("margin_right", 14)
	inner.add_theme_constant_override("margin_top", 10)
	inner.add_theme_constant_override("margin_bottom", 10)
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(inner)

	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	inner.add_child(column)
	return column

## Zeigt die Steuerung, die vorher als Hinweiszeile im HUD stand. Zwei Spalten statt einer
## Textzeile, weil die Zeile bei UI-Größe 200 % aus dem Bild lief und sich nebenbei niemand
## neun Tastenbelegungen in einer Zeile merkt.
func build_controls_tab(column: VBoxContainer):
	var grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 10)
	column.add_child(grid)

	for binding in CONTROL_BINDINGS:
		var action_label = Label.new()
		action_label.text = binding[0]
		action_label.add_theme_font_size_override("font_size", 16)
		action_label.custom_minimum_size = Vector2(230, 0)
		grid.add_child(action_label)

		var key_label = Label.new()
		key_label.text = binding[1]
		key_label.add_theme_font_size_override("font_size", 16)
		# Gold wie die Level-Anzeige - hebt die Taste vom Namen der Aktion ab
		key_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		grid.add_child(key_label)

	var hint = Label.new()
	hint.text = "Tasten sind noch fest vergeben. Selbst belegen kommt später — hierher."
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD
	column.add_child(hint)

## Charakterauswahl: mit Pfeiltasten-Buttons durch alle 12 Modelle blättern, sofort live am
## Spieler angewendet, damit man die Wirkung direkt im Spiel sieht (am besten in Third-Person).
func build_character_panel():
	character_panel = PanelContainer.new()
	character_panel.set_anchors_preset(Control.PRESET_CENTER)
	character_panel.offset_left = -260
	character_panel.offset_right = 260
	character_panel.offset_top = -140
	character_panel.offset_bottom = 140
	character_panel.visible = false
	ui_canvas.add_child(character_panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	character_panel.add_child(margin)

	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 18)
	margin.add_child(column)

	var title = Label.new()
	title.text = "🧍 Charakter wählen"
	title.add_theme_font_size_override("font_size", 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)

	var nav_row = HBoxContainer.new()
	nav_row.alignment = BoxContainer.ALIGNMENT_CENTER
	nav_row.add_theme_constant_override("separation", 20)
	column.add_child(nav_row)

	var prev_button = Button.new()
	prev_button.text = "◀"
	prev_button.custom_minimum_size = Vector2(56, 56)
	prev_button.add_theme_font_size_override("font_size", 24)
	prev_button.pressed.connect(cycle_character.bind(-1))
	nav_row.add_child(prev_button)

	character_name_label = Label.new()
	character_name_label.custom_minimum_size = Vector2(240, 0)
	character_name_label.add_theme_font_size_override("font_size", 22)
	character_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	character_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nav_row.add_child(character_name_label)

	var next_button = Button.new()
	next_button.text = "▶"
	next_button.custom_minimum_size = Vector2(56, 56)
	next_button.add_theme_font_size_override("font_size", 24)
	next_button.pressed.connect(cycle_character.bind(1))
	nav_row.add_child(next_button)

	var hint = Label.new()
	hint.text = "Tipp: V für Third-Person, dann siehst du dich direkt"
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(hint)

	var done_button = Button.new()
	done_button.text = "Fertig"
	done_button.custom_minimum_size = Vector2(0, 40)
	done_button.pressed.connect(close_character_select)
	column.add_child(done_button)

func cycle_character(step: int):
	selected_character = (selected_character + step + CHARACTER_MODELS.size()) % CHARACTER_MODELS.size()
	attach_character_model(player, selected_character)
	update_character_label()

func update_character_label():
	character_name_label.text = "%s\n(%d / %d)" % [
		CHARACTER_NAMES[selected_character], selected_character + 1, CHARACTER_MODELS.size()
	]

## Erreichbar sowohl direkt vom Startmenü als auch über die Einstellungen im laufenden Spiel -
## close_character_select() erkennt anhand von settings_open, wohin es zurück soll.	
func open_character_select():
	settings_panel.visible = false
	start_menu_panel.visible = false
	character_open = true
	character_panel.visible = true
	update_character_label()

func close_character_select():
	character_open = false
	character_panel.visible = false
	save_game()
	if settings_open:
		settings_panel.visible = true
	else:
		start_menu_panel.visible = true

func make_settings_row(label_text: String, control: Control) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)

	var label = Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", 18)
	label.custom_minimum_size = Vector2(210, 0)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)

	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(control)
	return row

func _on_resolution_selected(index: int):
	current_resolution_index = index
	var res = RESOLUTIONS[index]
	# get_window() statt der rohen DisplayServer-Aufrufe - zuverlässiger für das aktuelle
	# Spielfenster, gerade beim Testen über den Godot-Editor (DEBUG-Fenster).
	var window = get_window()
	window.size = res
	var screen_size = DisplayServer.screen_get_size()
	window.position = (screen_size - res) / 2

## Skaliert die gesamte CanvasLayer-UI. Wirkt nur, weil window/stretch/mode in
## project.godot auf "canvas_items" steht - bei "disabled" bliebe der Faktor folgenlos.
func apply_ui_scale():
	get_window().content_scale_factor = UI_SCALE_OPTIONS[current_ui_scale_index]

func _on_ui_scale_selected(index: int):
	current_ui_scale_index = index
	apply_ui_scale()
	save_game()

func _on_fullscreen_toggled(enabled: bool):
	var mode = DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)

func _on_vsync_toggled(enabled: bool):
	var mode = DisplayServer.VSYNC_ENABLED if enabled else DisplayServer.VSYNC_DISABLED
	DisplayServer.window_set_vsync_mode(mode)

func _on_sensitivity_changed(value: float):
	if player != null:
		player.mouse_sensitivity = 0.003 * value

func _on_volume_changed(value: float, bus_name: String):
	bus_volumes[bus_name] = value
	apply_bus_volume(bus_name)

func _on_fov_changed(value: float):
	if player != null:
		player.get_node("Camera3D").fov = value

func open_settings():
	settings_open = true
	settings_panel.visible = true
	start_menu_panel.visible = false
	# Läuft das Startmenü noch, ist der Spieler schon eingefroren und die Maus schon sichtbar -
	# dann nichts daran ändern, sonst rappelt es beim Zurückgehen zum Startmenü.
	if not start_menu_open:
		player.input_enabled = false
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func close_settings():
	settings_open = false
	settings_panel.visible = false
	if start_menu_open:
		start_menu_panel.visible = true
	else:
		player.input_enabled = true
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func setup_player():
	player = PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 4, 0)

	var player_shape = player.get_node("CollisionShape3D")
	var capsule = CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = PLAYER_CAPSULE_HEIGHT
	player_shape.shape = capsule

	var pickup_area = player.get_node("PickupArea")
	pickup_shape = CollisionShape3D.new()
	pickup_area.add_child(pickup_shape)
	var sphere = SphereShape3D.new()
	sphere.radius = PICKUP_RADIUS_BASE
	pickup_shape.shape = sphere

	# Erst in den Szenenbaum, dann das Modell anhängen - sonst kann der AnimationPlayer
	# beim Start keine Animation abspielen
	add_child(player)
	attach_character_model(player, selected_character)

## Hängt ein Charaktermodell an den Spieler und verbindet dessen Animationen.
func attach_character_model(target_player: Node3D, character_index: int):
	if character_model_instance != null and is_instance_valid(character_model_instance):
		character_model_instance.queue_free()

	var model = CHARACTER_MODELS[clamp(character_index, 0, CHARACTER_MODELS.size() - 1)]
	character_model_instance = model.instantiate()
	character_model_instance.scale = Vector3.ONE * CHARACTER_SCALE
	# Modellursprung liegt an den Füßen, Kapselmitte ist der Spielerursprung
	character_model_instance.position.y = -PLAYER_CAPSULE_HEIGHT / 2
	# Die Modelle schauen entlang +Z, die Blickrichtung des Spielers ist -Z
	character_model_instance.rotation.y = PI
	target_player.add_child(character_model_instance)

	# Sichtebene 2: eigener Charakter, wird von der Ego-Kamera ausgeblendet
	for mesh_node in character_model_instance.find_children("*", "MeshInstance3D", true, false):
		mesh_node.layers = 2

	var animation_players = character_model_instance.find_children("*", "AnimationPlayer", true, false)
	if animation_players.size() > 0:
		target_player.set_animation_player(animation_players[0])

## Passanten laufen echte Wegpunkt-Ketten ab (dieselben, aus denen auch die sichtbaren
## Weg-Kacheln gebaut wurden) und werfen dabei ihre Kippen weg - so entsteht der Müll,
## den der Spieler aufsammelt. Jeder Weg wird hin- und zurückgelaufen (Pendelverkehr),
## nicht als geschlossener Kreis interpretiert.
## Laut GDD ist "sie werfen weg, du sammelst auf" die Pointe des Spiels. Technisch passierte
## das schon lange, nur unsichtbar - der Müll erschien lautlos am Boden, während der Passant
## unbeirrt weiterlief. Jetzt hält er an, macht eine erkennbare Armbewegung, der Müll fällt
## aus Handhöhe vor ihm zu Boden, und in Hörweite kommt ein Spruch dazu.
## Von den 32 Animationen der Charaktermodelle ist "interact-right" die einzige brauchbare
## Wegwerfgeste (nachgesehen, nicht geraten) - eine 0.67s lange Armbewegung nach vorn.
const NPC_DROP_ANIMATION = "interact-right"
const NPC_DROP_GESTURE_TIME = 0.67
## Aus den GLB-Dateien gemessen (nicht geschätzt): die Charaktermodelle sind je nach
## Variante 0.67 bis 0.78 Einheiten hoch, mit CHARACTER_SCALE also 1.34 bis 1.55 in der
## Welt. Handhöhe einer nach vorn ausgestreckten Wurfbewegung liegt bei rund 70% davon.
const NPC_DROP_HAND_HEIGHT = 0.95
const NPC_DROP_FALL_TIME = 0.45
## Sprüche nur in Sichtweite - sonst schweben über der halben Karte Texte herum
const NPC_COMMENT_RADIUS = 16.0
## Steht der Spieler direkt daneben, ist er sichtbar gemeint statt bloß zufällig dabei
const NPC_COMMENT_CONFRONT_RADIUS = 6.0
## 17 Passanten laufen auf der Karte. Bei 30-60 s pro Person kommen daraus rund 23 Stück Müll
## pro Minute zusammen.
##
## Die Zahl hat schon zweimal in die andere Richtung gezeigt und ist jetzt beim dritten Anlauf:
## Ursprünglich 6-15 s, also gut 100 Stück pro Minute - dagegen kam niemand an. Dann 60-120 s
## und damit 11 pro Minute, was die Gegenrichtung war: Dem Spieler ging der Müll aus. Der
## Nutzer am 2026-09-23, bei der Durchsicht der Liste: "Ich sage so, einmal in 30 Sekunden
## gefühlt so ein bisschen." Die 30 s sind deshalb der SCHNELLSTE Fall, nicht der mittlere,
## und die Spanne behält ihr 1:2-Verhältnis - so bleibt jeder einzelne Wurf ein Ereignis statt
## Dauerregen (Entscheidung "verdreckt wieder, aber langsam", siehe docs/DECISIONS.md).
## Vorschlag, im Spiel zu beurteilen.
const NPC_DROP_INTERVAL_MIN = 30.0
const NPC_DROP_INTERVAL_MAX = 60.0
const NPC_COMMENT_DURATION = 2.4
## Knapp über dem Kopf der größten Variante (1.55 Welt-Einheiten, s.o.) - hing vorher
## auf 2.1 und damit einen halben Körper zu hoch über den kleineren Figuren
const NPC_COMMENT_HEIGHT = 1.85

## Playtest 2026-09-22: "Es sieht so aus, als ob die auf Gleisen fahren würden." Ursache: alle
## Passanten auf derselben Route liefen exakt dieselbe Linie zu exakt demselben Punkt (0.6 m
## Toleranz). Nutzer-Entscheidung, Option A: Ziele nur noch ungefähr anlaufen (höhere Toleranz)
## UND jeder Passant bekommt eine eigene, einmalig gewürfelte seitliche Spur (lane_offset).
##
## 1.2 m: doppelt so groß wie vorher, spürbar über NPC_SEPARATION_RADIUS (1.0 m) - das
## "Ankommen" wird nicht von der Trennungskraft zweier sich begegnender Passanten dominiert -,
## aber klar unter der halben Wegbreite (PATH_TILE_SIZE 3.0 m / 2 = 1.5 m), damit niemand beim
## Herumrunden um den Wegpunkt sichtbar von der Kachel rutscht.
const NPC_ARRIVAL_TOLERANCE = 1.2
## Sperrzone um den Shop: Passanten laufen nicht hinein und werfen dort nichts weg (Playtest
## 2026-10-04 Abend: Passant blieb am linken Fass hängen). Gleich dem Rondell - die Fässer
## stehen bei ~2,5 m vom Mittelpunkt, also deutlich innerhalb. Siehe is_in_shop_zone().
const SHOP_NPC_ZONE_RADIUS = SHOP_ROUNDABOUT_RADIUS
## 0.15-0.6 m mit erzwungenem Vorzeichen (kein randf_range(-0.6, 0.6)): eine gleichverteilte
## Zufallszahl läge zu oft nahe 0 und würde den sichtbaren Effekt (zwei getrennte Spuren statt
## einer) verwässern. Obergrenze 0.6 m: mit eigenem Kapselradius (0.35 m, add_capsule_collision
## in spawn_walking_npc()) liegt der äußerste Rand eines Passanten bei 0.95 m von der
## Wegmitte - klar innerhalb der halben Wegbreite von 1.5 m (s.o.), mit Sicherheitsabstand zur
## sichtbaren Kachelkante.
const NPC_LANE_OFFSET_MIN = 0.15
const NPC_LANE_OFFSET_MAX = 0.6

## Der trockene Ton aus dem GDD: nicht bösartig, sondern vollkommen selbstverständlich.
## Das Wegwerfen ist für diese Leute kein Thema, sondern Alltag - genau daraus entsteht
## die Diskrepanz zum Aufwand des Einsammelns.
const NPC_DROP_LINES = [
	"Macht doch eh wer weg.",
	"Ist ja Natur, das verrottet.",
	"War schon dreckig hier.",
	"Einer geht noch.",
	"Dafür gibt's doch Leute.",
	"Bis ich einen Eimer finde…",
	"Regnet ja bald.",
	"Ist ja draußen.",
	"Die Vögel machen das auch.",
	"Kippen sind biologisch. Fast.",
	"Interessiert in zehn Jahren keinen.",
	"Hab ich nicht hingelegt, nur fallen gelassen.",
	"Dafür zahl ich Steuern.",
	"Einmal ist keinmal. Und zweimal auch nicht.",
]
## Wenn der Spieler direkt danebensteht - jetzt reden sie mit ihm, nicht vor sich hin
const NPC_DROP_LINES_CONFRONT = [
	"Was guckst du?",
	"Ist doch nur eine.",
	"Du sammelst das doch eh ein.",
	"Nicht mein Jahrhundert, nicht mein Problem.",
	"Extra für dich hingelegt.",
	"Nicht dafür.",
	"Bück dich, ist gut für den Rücken.",
	"Soll ich langsamer werfen, damit du nachkommst?",
	"Ohne mich hättest du ja nichts zu tun.",
	"Machst du das ehrenamtlich? Traurig.",
	"Such dir ein Hobby.",
	"Süß, wie du das sammelst.",
]

func setup_walking_npcs():
	for i in range(walking_routes.size()):
		spawn_walking_npc(walking_routes[i], i)

func spawn_walking_npc(route: Array, index: int):
	if route.size() < 2:
		return
	var model = CHARACTER_MODELS[(index * 5 + 1) % CHARACTER_MODELS.size()]
	var npc = model.instantiate()
	npc.scale = Vector3.ONE * CHARACTER_SCALE
	# Startet an zufälliger Stelle auf der Route, damit nicht alle am selben Punkt loslaufen
	var start_index = randi() % route.size()
	npc.position = route[start_index]
	add_child(npc)
	# Werte sind in Modell-Einheiten (VOR der npc.scale-Skalierung), da die Kollisionsform
	# als Kind des skalierten NPC-Nodes selbst mitskaliert wird - sonst wäre sie CHARACTER_SCALE-fach zu groß
	add_capsule_collision(npc, 0.35 / CHARACTER_SCALE, PLAYER_CAPSULE_HEIGHT / CHARACTER_SCALE)

	var anim_player = null
	var animation_players = npc.find_children("*", "AnimationPlayer", true, false)
	if animation_players.size() > 0:
		anim_player = animation_players[0]
		for anim_name in ["walk", "idle"]:
			if anim_player.has_animation(anim_name):
				anim_player.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR
		if anim_player.has_animation("walk"):
			anim_player.play("walk")

	walking_npcs.append({
		"node": npc,
		"anim": anim_player,
		"route": route,
		# Index in walking_routes - hält mit "route" Schritt, wenn update_walking_npcs() am
		# Streckenende auf eine andere Route wechselt. Nötig, um route_connections
		# nachzuschlagen (das Array selbst verrät nicht, an welcher Stelle es steht).
		"route_index": index,
		"target": min(start_index + 1, route.size() - 1),
		"direction": 1,
		"speed": randf_range(2.2, 3.4),
		# Eigene Spur quer zur Laufrichtung, einmalig gewürfelt und für die Lebensdauer des
		# Passanten fest - Begründung und Zahlen bei NPC_LANE_OFFSET_MIN/MAX.
		"lane_offset": randf_range(NPC_LANE_OFFSET_MIN, NPC_LANE_OFFSET_MAX) * (1.0 if randf() > 0.5 else -1.0),
		# Der erste Wurf ist über das ganze Intervall gestreut - ohne das werfen alle 17
		# Passanten in den ersten Sekunden nach dem Start fast gleichzeitig.
		"drop_timer": randf_range(NPC_DROP_INTERVAL_MIN * 0.25, NPC_DROP_INTERVAL_MAX),
		"state": "walking",
		"pause_timer": 0.0,
		"gesture_timer": 0.0,
		"comment_label": null,
		"face_target": Vector3.ZERO,
		# Nur im Zustand "to_bucket" belegt - der Eimer-Eintrag aus placed_buckets.
		"bucket": null,
		"bucket_timer": 0.0,
	})

func play_npc_animation(npc_data, anim_name: String):
	var anim_player = npc_data.anim
	if anim_player != null and anim_player.has_animation(anim_name):
		anim_player.play(anim_name)

func update_walking_npcs(delta: float):
	for npc_data in walking_npcs:
		var node = npc_data.node
		if not is_instance_valid(node):
			continue

		# An den Streckenenden bleiben Passanten kurz stehen (idle), statt sofort umzudrehen -
		# wirkt eher wie "ich bin am Ziel und mache kurz etwas" statt wie ewiges Pendeln.
		if npc_data.state == "paused":
			npc_data.pause_timer -= delta
			if npc_data.pause_timer <= 0.0:
				npc_data.state = "walking"
				play_npc_animation(npc_data, "walk")
			# Auch im Stehen auseinanderrücken (Playtest-Befund 2026-09-22: "wenn die stehen
			# bleiben, laufen die manchmal durcheinander"). Vorher brach die Schleife hier
			# sofort ab - ein pausierender Passant wich also niemandem mehr aus und blieb
			# stehen, wo ein anderer gerade hinlief. Ohne Laufrichtung greift in
			# get_npc_separation_push() automatisch die radiale Trennung statt des
			# tangentialen Ausweichens, und genau das ist hier richtig: Wer steht, soll
			# beiseitetreten, nicht losgehen.
			#
			# Bewusst NUR die Trennungskraft und mit gebremstem Tempo: Der Passant soll
			# merklich Platz machen, aber nicht seine Pause verlassen oder von der Wegkachel
			# rutschen. Kein Animationswechsel - er "tritt beiseite", er läuft nicht.
			var idle_push = get_npc_separation_push(npc_data, Vector3.ZERO)
			if idle_push.length() > 0.01:
				node.position += idle_push.normalized() * NPC_IDLE_SIDESTEP_SPEED * delta
			continue

		# Unterwegs zu einem Eimer: läuft sichtbar hin, wirft dort (Zustand "dropping" mit
		# Blick zum Eimer, das ist dieselbe Geste wie auf der Straße) und geht danach über den
		# normalen "walking"-Zweig weiter - der steuert das nächste Routenziel ohnehin von der
		# aktuellen Position aus an, eine eigene Rückkehr-Logik ist nicht nötig.
		if npc_data.state == "to_bucket":
			var bucket = npc_data.bucket
			npc_data.bucket_timer -= delta
			if bucket == null or not is_instance_valid(bucket.node) or bucket.count >= BUCKET_CAPACITY \
					or npc_data.bucket_timer <= 0.0:
				# Eimer weg (Neues Spiel), inzwischen voll (anderer Passant war schneller) oder
				# nicht erreichbar: aufgeben und weiterlaufen, es wird dann nichts geworfen.
				npc_data.state = "walking"
				npc_data.bucket = null
				continue
			var to_bucket = bucket.pos - node.position
			to_bucket.y = 0
			if to_bucket.length() <= NPC_BUCKET_THROW_DISTANCE:
				bucket.count += 1
				bucket.value += pick_litter_type().value
				play_sound_3d(SOUNDS_BIN_DROP.pick_random(), bucket.pos + Vector3(0, 0.4, 0))
				npc_data.state = "dropping"
				npc_data.gesture_timer = NPC_DROP_GESTURE_TIME
				npc_data.face_target = to_bucket.normalized()
				npc_data.bucket = null
				play_npc_animation(npc_data, NPC_DROP_ANIMATION)
				continue
			var bucket_dir = to_bucket.normalized()
			# allowed_pos = der Eimer selbst: sein eigener Sperrkreis darf den Passanten nicht
			# wegdrücken, alle anderen Hindernisse gelten weiter (siehe get_building_avoidance_push()).
			var bucket_push = get_building_avoidance_push(node.position, bucket.pos) \
					+ get_npc_separation_push(npc_data, bucket_dir)
			var bucket_combined = bucket_dir + bucket_push
			if bucket_combined.length() > 0.01:
				bucket_dir = bucket_combined.normalized()
			node.position += bucket_dir * npc_data.speed * delta
			face_direction(node, bucket_dir, delta)
			node.position.y = get_hill_height_at(node.position)
			continue

		# Während der Wegwerfgeste steht der Passant still - sonst wäre die Bewegung im
		# Weiterlaufen kaum zu erkennen, und genau das Erkennen ist der Zweck der Sache
		if npc_data.state == "dropping":
			# Zum Spieler drehen, falls er danebensteht - über face_direction() und damit
			# sanft. Ein hartes rotation.y = atan2(...) war schon einmal ein gemeldeter
			# Fehler ("als hätten die an beiden Seiten quasi den Kopf").
			if npc_data.face_target != Vector3.ZERO:
				face_direction(node, npc_data.face_target, delta)
			npc_data.gesture_timer -= delta
			if npc_data.gesture_timer <= 0.0:
				npc_data.state = "walking"
				npc_data.face_target = Vector3.ZERO
				play_npc_animation(npc_data, "walk")
			continue

		# Zielpunkt der Route, verschoben um die eigene Spur (lane_offset) quer zum aktuellen
		# Streckensegment (Start- zu Zielpunkt der Route, NICHT die Ist-Richtung des Passanten
		# zum Ziel - die würde sich während der Bewegung zum verschobenen Ziel leicht mitdrehen).
		# Ankunftsprüfung und Bewegung zielen konsequent auf denselben (verschobenen) Punkt,
		# sonst könnte der Versatz größer als die Toleranz sein und der Passant sein Ziel nie
		# erreichen - siehe Warnung bei NPC_LANE_OFFSET_MIN/MAX.
		var segment_start = npc_data.route[npc_data.target - npc_data.direction]
		var segment_dir = npc_data.route[npc_data.target] - segment_start
		segment_dir.y = 0
		var lane_vector = Vector3.ZERO
		if segment_dir.length() > 0.01:
			var lane_side = Vector3(-segment_dir.z, 0.0, segment_dir.x).normalized()
			lane_vector = lane_side * npc_data.lane_offset
		var effective_target = npc_data.route[npc_data.target] + lane_vector

		var to_target = effective_target - node.position
		to_target.y = 0

		if to_target.length() < NPC_ARRIVAL_TOLERANCE:
			# Am Ende der Route angekommen. Docken dort andere Routen an (build_route_connections()),
			# wechselt der Passant zufällig auf eine davon, statt (wie bisher) einfach umzudrehen -
			# Nutzer-Entscheidung 2026-09-22: "zufällig eine andere Route wählen, die dort anschließt,
			# statt umzudrehen". Ohne Anschlussroute (z.B. am Rondell, wo die Speichen enden, ohne
			# Teil einer eigenen Route zu sein) bleibt das alte Umdrehen der einzige Ausweg - diese
			# Wege sind offene Strecken, keine Schleifen.
			if npc_data.target == npc_data.route.size() - 1 or npc_data.target == 0:
				var arrived_end = "end" if npc_data.target == npc_data.route.size() - 1 else "start"
				var options = route_connections[npc_data.route_index][arrived_end]
				if options.size() > 0:
					var choice = options[randi() % options.size()]
					npc_data.route_index = choice.route
					npc_data.route = walking_routes[choice.route]
					if choice.end == "start":
						npc_data.direction = 1
						npc_data.target = min(1, npc_data.route.size() - 1)
					else:
						npc_data.direction = -1
						npc_data.target = max(npc_data.route.size() - 2, 0)
				else:
					npc_data.direction = -1 if npc_data.target == npc_data.route.size() - 1 else 1
					npc_data.target += npc_data.direction
				# Nicht mehr jedes Mal stehen bleiben, und wenn, dann unterschiedlich lang
				# (Playtest-Befund 2026-09-22: "die müssen auch nicht immer stehenbleiben,
				# oder unterschiedlich lang auch gerne"). Vorher pausierte JEDER Passant an
				# JEDEM Streckenende 3-8 s - bei 17 Passanten auf festen Strecken ergab das
				# ein gleichförmiges Muster, das man als Muster erkennt.
				#
				# Zwei Stufen statt einer breiten Spanne: Eine einzelne randf_range(1, 14)
				# würde mittlere Werte häufen und wäre damit wieder gleichförmig, nur mit
				# anderem Mittelwert. Kurz stehen ist der Normalfall ("kurz umsehen"), lange
				# Pausen sind die Ausnahme ("da steht jemand und macht etwas").
				if randf() < NPC_PAUSE_CHANCE:
					npc_data.state = "paused"
					if randf() < NPC_PAUSE_LONG_CHANCE:
						npc_data.pause_timer = randf_range(6.0, 14.0)
					else:
						npc_data.pause_timer = randf_range(1.0, 4.0)
					play_npc_animation(npc_data, "idle")
				continue
			npc_data.target += npc_data.direction
		else:
			var direction = to_target.normalized()
			# Passanten liefen bisher wie die Tiere (siehe "Tiere laufen durch Bäume", CLAUDE.md)
			# ungebremst durch Gebäude UND durch einander hindurch, weil ihre Bewegung genauso rein
			# über position += läuft, ohne dass sie selbst irgendetwas davon spüren. Zwei Kräfte
			# dagegen: dieselbe Gebäude-Ausweichkraft wie bei den Begleittieren, und eine
			# Trennungskraft untereinander nach Vorbild der Reh-Herde (update_shy_pet()).
			#
			# allowed_pos ist hier das eigene Wegziel, nicht die Spielerposition (Begleittiere
			# übergeben dort den Spieler, siehe update_pet_follow()). Der Gedanke ist derselbe:
			# Wohin ein Passant laufen SOLL, darf die Ausweichkraft ihn nicht hindern.
			#
			# Playtest-Befund 2026-09-22 ("Der Typ mit dem Bart hängt dennoch vor dem Shop"):
			# Ohne diese Klemmung war das eine geometrische Unmöglichkeit. Der Shop steht mit
			# Sperrradius 6,0 in occupied_positions, die erste Route endet aber bei
			# shop_position + SHOP_ROUNDABOUT_RADIUS, also 4,5 m vom Mittelpunkt - 1,5 m INNERHALB
			# des Sperrkreises. Die Wegkraft zog hinein, die Gebäudekraft drückte heraus, der
			# Passant stand bei ~5,5 m fest. Dasselbe droht bei jedem Haus, dessen Wegziel
			# innerhalb seines Sperrkreises liegt.
			#
			# Der Kern des Problems ist, dass occupied.radius ein PLATZIERUNGS-Sperrradius ist
			# ("hier darf keine Deko stehen") und kein Bauwerksmaß - für "hier darf niemand
			# hinlaufen" ist er zu groß. Solange das so bleibt, ist die Klemmung die Lösung:
			# Sie senkt den Radius genau dort, wo jemand hin darf, und lässt ihn sonst voll.
			# Durch den Shop läuft ein Passant deshalb weiterhin nicht.
			var push = get_building_avoidance_push(node.position, effective_target) + get_npc_separation_push(npc_data, direction)
			var combined = direction + push
			if combined.length() > 0.01:
				direction = combined.normalized()
			node.position += direction * npc_data.speed * delta
			# Charaktermodelle schauen entlang +Z
			face_direction(node, direction, delta)

		npc_data.drop_timer -= delta
		if npc_data.drop_timer <= 0.0:
			npc_data.drop_timer = randf_range(NPC_DROP_INTERVAL_MIN, NPC_DROP_INTERVAL_MAX)
			# Die Obergrenze ist ein Sicherheitsventil und darf nicht der Normalfall werden:
			# solange sie erreicht ist, wirft niemand mehr - genau daran war die ganze
			# Wegwerf-Inszenierung vorher unsichtbar.
			# Eimer in der Nähe haben Vorrang vor der Obergrenze: ein Wurf in den Eimer
			# legt nichts auf den Boden und zählt nicht gegen MAX_CIGARETTES.
			var target_bucket = pick_bucket_for_drop(node.position)
			if target_bucket != null:
				npc_data.state = "to_bucket"
				npc_data.bucket = target_bucket
				npc_data.bucket_timer = NPC_BUCKET_WALK_TIMEOUT
			elif active_cigarettes < MAX_CIGARETTES:
				start_npc_drop(npc_data)

		# Geländehöhe folgen, wie bei den Tieren (siehe update_pets()/get_hill_height_at()).
		# Kein eigener Modell-Offset nötig: Der Charakterursprung liegt an den Füßen (Y=0),
		# wie beim Spieler (setup_player()/attach_character_model()).
		node.position.y = get_hill_height_at(node.position)

## Der sichtbare Wegwerf-Moment: anhalten, Armbewegung, Müll fällt aus Handhöhe vor die
## eigenen Füße. Vorher landete er mit zufälligem Versatz irgendwo neben dem Passanten,
## ohne dass der überhaupt reagiert hätte.
func start_npc_drop(npc_data):
	var node = npc_data.node
	npc_data.state = "dropping"
	npc_data.gesture_timer = NPC_DROP_GESTURE_TIME
	play_npc_animation(npc_data, NPC_DROP_ANIMATION)

	var distance_to_player = INF
	if player != null and is_instance_valid(player):
		distance_to_player = node.position.distance_to(player.position)

	# Charaktermodelle schauen entlang +Z (siehe face_direction)
	var forward = Vector3(sin(node.rotation.y), 0, cos(node.rotation.y))

	# Steht der Spieler direkt daneben, wendet sich der Passant ihm zu - das Wegwerfen ist
	# dann sichtbar an ihn gerichtet statt beiläufig. Die Drehung selbst läuft über die
	# Dauer der Geste in update_walking_npcs(), nicht als harter Sprung in einem Frame.
	var confronting = distance_to_player <= NPC_COMMENT_CONFRONT_RADIUS
	if confronting:
		var to_player = player.position - node.position
		to_player.y = 0
		if to_player.length() > 0.01:
			npc_data.face_target = to_player.normalized()
			# Der Müll landet dort, wohin sich der Passant dreht - nicht dorthin,
			# wo er im Moment des Auslösens zufällig noch hinsah
			forward = npc_data.face_target

	var ground_pos = node.position + forward * randf_range(0.5, 1.1)
	var hand_pos = node.position + forward * 0.35 + Vector3(0, NPC_DROP_HAND_HEIGHT, 0)
	drop_litter_from_hand(ground_pos, hand_pos)

	# Früher nur in 60 % der Fälle, weil bei einem Wurf alle 6-15 s die halbe Karte voller
	# Texte hing. Jetzt wirft ein Passant nur noch alle 60-120 s - da soll jeder einzelne
	# Wurf ankommen, sonst bleibt der Zusammenhang "der Müll kommt von denen" unsichtbar.
	if distance_to_player <= NPC_COMMENT_RADIUS:
		show_npc_comment(npc_data, confronting)

## Erzeugt den Müll an seiner endgültigen Bodenposition und lässt ihn von Handhöhe
## dorthin fallen. Wird er im Flug eingesammelt, stirbt der Tween mit dem Node -
## er hängt an litter, nicht am Hauptknoten.
func drop_litter_from_hand(ground_pos: Vector3, hand_pos: Vector3):
	var litter = spawn_single_cigarette(ground_pos)
	if litter == null:
		return
	var final_position = litter.position
	litter.position = hand_pos
	# Solange der Müll fällt, lässt ihn der Magnet in Ruhe. Sonst schreiben beide im
	# selben Frame die Position - apply_magnet_pull() addiert, der Tween überschreibt,
	# und der Müll zappelt sichtbar zwischen beiden hin und her.
	litter.set_meta("falling", true)
	var tween = litter.create_tween()
	tween.tween_property(litter, "position", final_position, NPC_DROP_FALL_TIME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(litter.remove_meta.bind("falling"))

## Kurzer Spruch über dem Kopf. Bewusst nur dieser eine Moment und kein Dialogsystem -
## was NPCs sonst zu sagen haben, ist noch nicht entschieden (docs/TASKS.md).
func show_npc_comment(npc_data, confronting: bool):
	var node = npc_data.node
	# Ein zweiter Spruch, bevor der erste weg ist, würde sich überlagern
	if npc_data.comment_label != null and is_instance_valid(npc_data.comment_label):
		npc_data.comment_label.queue_free()

	var lines = NPC_DROP_LINES_CONFRONT if confronting else NPC_DROP_LINES
	var label = Label3D.new()
	label.text = lines[randi() % lines.size()]
	label.font_size = 44
	label.outline_size = 10
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	# Hängt am NPC, damit der Spruch mitläuft. Der NPC-Node ist CHARACTER_SCALE-fach
	# skaliert, deshalb Position und Größe in Modell-Einheiten gegenrechnen - sonst
	# schwebt der Text doppelt so hoch (derselbe Fallstrick wie bei den Kollisionsformen).
	# Die Höhe geht immer durch die Eltern-Transformation, die Gegenrechnung ist dort
	# also zwingend. Bei der Größe ist sie in beiden Fällen richtig: verwirft der
	# Billboard-Modus die Node-Skalierung, greift weder die x2 des Elters noch unsere
	# Hälfte; verwirft er sie nicht, heben sich beide auf.
	label.position = Vector3(0, NPC_COMMENT_HEIGHT / CHARACTER_SCALE, 0)
	label.scale = Vector3.ONE / CHARACTER_SCALE
	node.add_child(label)
	npc_data.comment_label = label

	var tween = label.create_tween()
	tween.tween_interval(NPC_COMMENT_DURATION)
	tween.tween_property(label, "modulate:a", 0.0, 0.4)
	tween.tween_callback(label.queue_free)

## Tiere haben je nach Art ein anderes Verhalten:
## - companion (Hund, Katze): halten sich beim Hof auf, können mit F gerufen werden und
##   folgen dann mit spielernaher Geschwindigkeit, statt hoffnungslos hinterherzuhinken.
## - shy (Reh): bleibt im Wald, sprintet weit weg (mit leichter Herden-Kohäsion) wenn Spieler
##   oder ein Passant zu nah kommt.
## - skittish (Hase): bleibt auf der Wiese, hopst nur kurz zur Seite bei Annäherung.
## - confined (Schwein): bleibt strikt im Gehege, kein Fluchtverhalten.
## - hunter (Fuchs): wandert normalerweise in seiner Zone, jagt aber jeden Hasen, der in
##   FOX_DETECT_RADIUS kommt (siehe update_hunting_fox) - dank Überschneidung mit dem
##   Hasen-Gebiet kommt das regelmäßig vor.
func setup_pets():
	# Der Vorgarten des ersten Hofhauses, nicht mehr die Hausmitte: dort steht jetzt ein
	# Gebäude mit Wänden, ein Tier in der Mitte säße im Haus.
	var yard = house_data[0].door_front + house_data[0].front * 3.0
	var house_pos = yard
	var side = Vector3(house_data[0].front.z, 0, -house_data[0].front.x)

	spawn_pet(yard + side * 1.5, 0, "Bello", "companion", house_pos, 5.0)
	spawn_pet(yard - side * 1.5 + house_data[0].front * 0.5, 1, "Minka", "companion", house_pos, 5.0)

	for i in range(4):
		var pos = random_point_in_circle(FOREST_ZONE_CENTER, FOREST_ZONE_RADIUS * 0.7)
		spawn_pet(pos, 4, "Reh %d" % (i + 1), "shy", FOREST_ZONE_CENTER, FOREST_ZONE_RADIUS * 0.7)

	for i in range(4):
		var pos = random_point_in_circle(MEADOW_ZONE_CENTER, MEADOW_ZONE_RADIUS * 0.8)
		spawn_pet(pos, 3, "Hase %d" % (i + 1), "skittish", MEADOW_ZONE_CENTER, MEADOW_ZONE_RADIUS * 0.8)

	for i in range(3):
		var pos = random_point_in_circle(pig_pen.center, pig_pen.zone_radius)
		spawn_pet(pos, 5, "Schwein %d" % (i + 1), "confined", pig_pen.center, pig_pen.zone_radius)

	spawn_pet(random_point_in_circle(FOX_ZONE_CENTER, FOX_ZONE_RADIUS * 0.7), 2, "Reinicke", "hunter",
			FOX_ZONE_CENTER, FOX_ZONE_RADIUS * 0.7)

func random_point_in_circle(center: Vector3, radius: float) -> Vector3:
	var angle = randf() * TAU
	var r = radius * sqrt(randf())
	return center + Vector3(cos(angle), 0, sin(angle)) * r

func spawn_pet(spawn_pos: Vector3, model_index: int, pet_name: String, behavior: String,
		zone_center: Vector3, wander_radius: float):
	var model = PET_MODELS[model_index]
	var pet_scale = PET_SCALES[model_index]
	var pet = model.instantiate()
	pet.scale = Vector3.ONE * pet_scale
	pet.position = spawn_pos + Vector3(0, PET_Y_OFFSETS[model_index] * pet_scale, 0)
	add_child(pet)
	# Feste Werte in Modell-Einheiten: alle Tiermodelle sind nahezu gleich groß aufgebaut
	# (siehe PET_SCALES-Kommentar), die Kollisionsform wird durch pet.scale automatisch
	# genauso art-gerecht mitskaliert wie das sichtbare Modell selbst.
	add_capsule_collision(pet, 0.45, 1.2)

	var animation_players = pet.find_children("*", "AnimationPlayer", true, false)
	var anim_player = animation_players[0] if animation_players.size() > 0 else null
	if anim_player != null:
		for anim_name in ["idle", "walk"]:
			if anim_player.has_animation(anim_name):
				anim_player.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR

	pets.append({
		"node": pet,
		"name": pet_name,
		"anim": anim_player,
		"target": spawn_pos,
		"state": "idle",
		"timer": randf_range(1.0, 3.0),
		"speed": randf_range(1.0, 1.8),
		"behavior": behavior,
		"zone_center": zone_center,
		"wander_radius": wander_radius,
		# Nur fürs Fuchs-jagt-Hase-Spiel genutzt (siehe update_hunting_fox) - bei allen anderen
		# Tieren bleiben diese Felder einfach ungenutzt auf null/0
		"carrying_pet": null,
		"caught_by": null,
		"hunt_timer": 0.0,
		# Nur für "companion" genutzt (siehe update_pet_follow) - hält die Hysterese zwischen
		# Aufschließen und freiem Umherstreifen fest, damit der Zweigwechsel nicht bei jedem
		# Frame um PET_FOLLOW_DISTANCE herum neu entscheidet.
		"catching_up": false,
		# Modell-Ursprungsversatz in Weltmaß (PET_Y_OFFSETS * pet_scale, siehe oben in dieser
		# Funktion) - update_pets() addiert ihn auf die Geländehöhe, damit Tiere weiter korrekt
		# auf dem Boden stehen (Fallstrick "Tiere schweben über dem Boden") UND den Hügeln
		# folgen, statt eins von beidem zu verlieren.
		"height_offset": PET_Y_OFFSETS[model_index] * pet_scale,
	})

## Manuelles Aufheben (Entscheidung 2026-09-20, siehe PICKUP_RADIUS_BASE/-ANGLE oben): nur
## Müll, der sowohl in Reichweite liegt ALS AUCH im Blickkegel liegt, lässt sich mit F aufheben.
##
## Reviewer-Befund 2026-09-20 (schwer): Die erste Fassung maß den Winkel ab der KAMERA in
## voller 3D - das verhielt sich in Ego- und V-Sicht völlig unterschiedlich. In Ego liegt sogar
## der äußerste Müll am Rand der Reichweite so weit unter der waagerechten Blickachse, dass er
## außerhalb jedes vernünftigen Kegels lag (nachgerechnet: 38° bei geradem Blick, nötig wären
## Neigungen bis ~50° kurz vor den Füßen) - mit geradem Blick ließ sich nichts aufheben. In
## V-Sicht dagegen sitzt die Kamera schräg hinter und über dem Charakter, wodurch derselbe
## Kegel bei geradem Blick den kompletten Nahbereich um die Füße mit abdeckt - der Blicktest
## war dort wirkungslos, praktisch wieder Automatik mit zusätzlichem Tastendruck.
##
## Fix: Blickrichtung ist die reine Gier-Drehung (Yaw) des SPIELERS, nicht die Kamera - die
## Kamera dreht nur lokal (Pitch, siehe player.gd), der Spieler-Node selbst trägt die Gier-
## Drehung, unabhängig von Kamerawinkel und Sichtmodus. Zusätzlich wird sowohl diese
## Blickrichtung als auch die Richtung zum Müll auf die Waagerechte projiziert (y = 0) - der
## Test fragt damit nur noch "dreht er sich zu der Kippe hin", nicht mehr "neigt er den Kopf
## exakt genug nach unten". Das macht das Verhalten in Ego- und V-Sicht identisch. Direkt unter/
## auf dem Spieler ist die waagerechte Richtung undefiniert (Nullvektor) - dort zählt "steht
## man drauf" statt "schaut man hin", der Winkeltest entfällt in diesem Fall.
##
## Reviewer-Nachprüfung (Vorschlag angenommen): Die Nullvektor-Ausnahme lag zunächst bei 5 cm -
## deutlich enger als die Spielerkapsel (Radius 0.32, siehe setup_player()). Dazwischen gäbe es
## einen Ring, in dem man sichtbar auf dem Müll steht, ihn aber nur mit passender Drehung
## aufheben könnte - das widerspricht "steht man drauf" oben. Die Ausnahme greift jetzt bis zum
## Kapselradius, deckt also die ganze Standfläche ab, nicht nur ihre Mitte.
##
## PICKUP_LOOK_ANGLE_MAX_DEG war für den alten (zu strengen) 3D-Test kalibriert; mit dem neuen,
## rein waagerechten Test schlage ich 40° vor (etwas großzügiger, weil ohne Kopf-Neigung schon
## das bloße Drehen zur Kippe hin reicht) - Vorschlag, keine Festlegung.
func find_nearby_litter():
	if player == null or pickup_shape == null:
		return null
	var reach = pickup_shape.shape.radius
	var closest = null
	var closest_dist = reach
	for node in get_tree().get_nodes_in_group("cigarette"):
		if not is_instance_valid(node):
			continue
		# Reviewer-Befund 8: mitten im Wurf hängender Müll ist kein gültiges Ziel - dieselbe
		# Bedingung, mit der auch apply_magnet_pull() fallenden Müll in Ruhe lässt.
		if node.has_meta("falling"):
			continue
		var dist = player.global_position.distance_to(node.global_position)
		if dist > closest_dist:
			continue
		if not player_is_looking_at(node.global_position):
			continue
		closest = node
		closest_dist = dist
	return closest

## Schaut der Spieler ungefähr auf diesen Punkt? Reine Gier-Drehung des Spielers, waagerecht
## projiziert - KEIN voller 3D-Winkel ab der Kamera. Genau das steckt hinter
## PICKUP_LOOK_ANGLE_MAX_DEG (reviewer-Befund 2026-09-20, "schwer"): Der 3D-Winkel war in Ego-
## und V-Sicht unterschiedlich streng und in Ego-Sicht bei waagerechtem Blick praktisch
## unerfüllbar, weil die Kamera dort im Kopf sitzt und in V-Sicht 3,2 m dahinter.
##
## Am 2026-09-23 aus find_nearby_litter() herausgezogen, weil jetzt auch Rufen und Wegschicken
## denselben Test brauchen (Nutzer: "dass man da auch drauf gucken muss ... dass das halt ein
## bisschen intuitiver wird"). Ein zweiter, eigener Winkeltest wäre genau die Art Doppelung,
## die später auseinanderläuft - siehe PET_FOLLOW_DISTANCE, wo das schon einmal passiert ist.
func player_is_looking_at(target_pos: Vector3) -> bool:
	if player == null:
		return false
	var to_target = target_pos - player.global_position
	to_target.y = 0.0
	# 0.32 = Kapselradius aus setup_player() - innerhalb der eigenen Standfläche zählt
	# "steht man drauf", nicht die Drehung (Vorschlag vom 2026-09-20, angenommen).
	if to_target.length() < 0.32:
		return true
	var forward = -player.global_transform.basis.z
	forward.y = 0.0
	return forward.normalized().angle_to(to_target) <= deg_to_rad(PICKUP_LOOK_ANGLE_MAX_DEG)

## Nur Hund und Katze (companion) lassen sich rufen - Reh, Hase, Schwein & Fuchs ignorieren F.
func find_nearby_pet():
	if player == null:
		return null
	var closest = null
	var closest_dist = PET_CALL_RANGE
	for pet_data in pets:
		if pet_data.behavior != "companion" or pet_data == followed_pet:
			continue
		if not is_instance_valid(pet_data.node):
			continue
		var dist = pet_data.node.global_position.distance_to(player.global_position)
		if dist >= closest_dist:
			continue
		# Seit dem 2026-09-23 muss man das Tier auch ANSEHEN, nicht nur danebenstehen -
		# derselbe Test wie beim Aufheben, damit sich B am Hund wie F an einer Kippe anfühlt.
		if not player_is_looking_at(pet_data.node.global_position):
			continue
		closest = pet_data
		closest_dist = dist
	return closest

func follow_pet(pet_data):
	# Ob ein Tier gerade gerufen ist, steht einzig in followed_pet (siehe update_pets()) - ein
	# eigener "follow"-Zustand in pet_data.state würde die Wander-State-Machine blockieren, die
	# update_pet_follow() beim freien Umherstreifen wiederverwendet (die kennt nur idle/walk/flee).
	#
	# state/timer/catching_up trotzdem aktiv zurücksetzen (reviewer-Befund 2026-09-20, "mittel"):
	# Traf der Ruf-Tastendruck das Tier mitten in einer Ruhepause (state idle, timer bis zu 6 s), passierte
	# vorher bis zu 6 s lang sichtbar nichts - eine Verschlechterung gegenüber main, wo das Tier
	# sofort losgelaufen ist. timer = 0.0 sorgt dafür, dass update_wandering_pet() im selben Frame
	# noch, in dem gerufen wird, sofort ein neues Ziel um den Spieler würfelt.
	pet_data.state = "idle"
	pet_data.timer = 0.0
	pet_data.catching_up = false
	followed_pet = pet_data

func release_pet():
	if followed_pet == null:
		return
	followed_pet.catching_up = false
	followed_pet.state = "idle"
	followed_pet.timer = randf_range(1.0, 3.0)
	# Wandert ab jetzt von der Stelle aus weiter, an der es losgelassen wurde
	followed_pet.zone_center = followed_pet.node.position
	followed_pet = null

func update_pets(delta: float):
	for pet_data in pets:
		if not is_instance_valid(pet_data.node):
			continue

		# Ein gefangener Hase wird komplett vom jagenden Fuchs bewegt (siehe update_hunting_fox) -
		# eigenes Verhalten pausiert währenddessen.
		if pet_data.state == "caught":
			continue

		if pet_data == followed_pet:
			update_pet_follow(pet_data, delta)
		elif pet_data.behavior == "hunter":
			update_hunting_fox(pet_data, delta)
		elif pet_data.behavior == "shy":
			update_shy_pet(pet_data, delta)
		elif pet_data.behavior == "skittish":
			update_skittish_pet(pet_data, delta)
		else:
			update_wandering_pet(pet_data, delta)

		# Geländehöhe folgen (seit 2026-09-23 nötig, siehe get_hill_height_at()) - alle
		# Bewegungsfunktionen oben lassen position.y unangetastet (sie rechnen nur in der
		# x/z-Ebene), deshalb reicht EIN Zugriff hier für Hund/Katze/Fuchs/Hase/Reh/Schwein
		# gleichermaßen. Der gefangene Hase ist über das "caught"-continue oben schon
		# ausgenommen - seine Höhe zieht update_hunting_fox() automatisch über
		# `prey.node.position = node.position + ...` an der Fuchsposition nach.
		pet_data.node.position.y = get_hill_height_at(pet_data.node.position) + pet_data.height_offset

## Dreht ein Node sanft zur Blickrichtung statt sie hart zu snappen - bei Flucht-/Trennungs-/
## Kohäsionskräften, die sich framegenau leicht ändern können, sah das bisherige harte
## node.rotation.y = atan2(...) wie ein Sekunden-Takt-Umdrehen aus (Feedback: sehen aus "als
## hätten die an beiden Seiten quasi den Kopf").
func face_direction(node: Node3D, direction: Vector3, delta: float):
	if direction.length() < 0.001:
		return
	var target_angle = atan2(direction.x, direction.z)
	node.rotation.y = lerp_angle(node.rotation.y, target_angle, clamp(delta * TURN_SPEED, 0.0, 1.0))

## Einfache Ausweich-Kraft von nahen Bäumen weg - Tiere bewegen sich per position += ohne echte
## Physik/Pathfinding, liefen dadurch beim Fliehen/Wandern schlicht durch Bäume hindurch
## (Feedback: "laufen gegen Bäume"). Kein echtes Pathfinding, aber genug um die meisten
## Kollisionen zu vermeiden.
func get_tree_avoidance_push(position: Vector3) -> Vector3:
	var push = Vector3.ZERO
	for tree in tree_positions:
		var to_pos = position - tree.pos
		to_pos.y = 0
		var dist = to_pos.length()
		var margin = tree.radius + 1.3
		if dist < margin and dist > 0.01:
			push += to_pos.normalized() * (margin - dist) * 2.0
	return push

## Wie get_tree_avoidance_push(), nur für Gebäude/Shop/Teich/Gehege - occupied_positions ist
## die Liste, die setup_map_layout() beim Platzieren der Häuser selbst schon pflegt, damit sich
## Deko nicht mit ihnen überlappt (siehe mark_occupied()). Erst relevant geworden, seit
## Begleittiere frei um den Spieler herumstreifen (update_pet_follow()) und dabei auch mal quer
## durchs Dorf laufen, statt wie bisher nur brav hinterherzutrotten oder in ihrer eigenen,
## hindernisfreien Heimatzone zu bleiben. NICHT in update_wandering_pet() fest eingebaut, siehe
## Kommentar dort - wird nur gezielt von update_pet_follow() übergeben.
##
## Gelesen wird block_radius, NICHT radius: Der Platzierungsradius beantwortet die Frage "darf
## hier ein Baum stehen", nicht "darf hier jemand langlaufen" - die Trennung der beiden steht
## bei mark_occupied(). Einträge mit block_radius 0.0 (Hügel, begehbar) fallen ganz heraus.
##
## allowed_pos (reviewer-Befund 2026-09-20, "schwer"): block_radius ist bei Gebäuden noch
## derselbe grobe Pauschalwert wie der Platzierungsradius (ein kleines Haus bekommt denselben
## 6-m-Kreis wie ein großes), KEIN gemessenes Bauwerksmaß. Ohne Korrektur drückt die Kraft ein
## gerufenes Begleittier aus genau den Bereichen heraus, in denen sich der Spieler selbst
## aufhält - dem Hof beim Rufen, dem Shop-Rondell. Deshalb wird der wirksame Sperrradius je
## Punkt nie größer gesetzt als der Abstand, den der Spieler selbst GERADE zu diesem Punkt hat:
## Wo der Spieler stehen darf, darf auch sein Begleittier hin. Steht der Spieler weiter weg als
## block_radius, ändert sich nichts am bisherigen Verhalten.
##
## allowed_pos ist deshalb bewusst OPTIONAL (Standard: ungeklemmt). Die Regel "wo der Spieler
## stehen darf, darf auch sein Tier hin" gilt nur für Begleittiere - die sind extra dafür da,
## dem Spieler nahe zu sein. Für Passanten (update_walking_npcs()) ist sie falsch: Ein Passant
## soll nicht durch den Shop laufen dürfen, nur weil der Spieler dort gerade einkauft. Wird
## allowed_pos weggelassen, bleibt der volle block_radius wirksam.
func get_building_avoidance_push(position: Vector3, allowed_pos = null) -> Vector3:
	var push = Vector3.ZERO
	for occupied in occupied_positions:
		if occupied.block_radius <= 0.0:
			continue
		var to_pos = position - occupied.pos
		to_pos.y = 0
		var dist = to_pos.length()
		var margin = occupied.block_radius
		if allowed_pos != null:
			var allowed_to_pos = allowed_pos - occupied.pos
			allowed_to_pos.y = 0
			margin = min(margin, allowed_to_pos.length())
		if dist < margin and dist > 0.01:
			push += to_pos.normalized() * (margin - dist) * 2.0
	return push

## Trennungskraft zwischen Passanten - Vorbild ist die Herdenkohäsion/-Trennung der Rehe
## (update_shy_pet()). Ohne sie liefen zwei Passanten, die sich auf derselben Route
## entgegenkommen (Pendelverkehr!), buchstäblich durcheinander hindurch: Sie spüren einander
## so wenig wie sie Gebäude spüren, siehe get_building_avoidance_push() oben.
##
## Radius 1.0 m (Gefühlswert, Vorschlag): klar über der eigentlichen Kontaktdistanz zweier
## Kapseln (2 x 0.35 m Radius, siehe add_capsule_collision() in spawn_walking_npc() - macht
## 0.7 m), damit sie sich schon ausweichen, bevor sich die Modelle sichtbar berühren, aber
## klar unter der Wegbreite (PATH_TILE_SIZE 3.0 m), damit sie dafür nicht von der sichtbaren
## Wegkachel rutschen. Stärke 1.5 ist ebenfalls ein Gefühlswert: genug, dass das Ausweichen im
## Vorbeigehen sichtbar wird, ohne die eigentliche Laufrichtung zu dominieren.
const NPC_SEPARATION_RADIUS = 1.0
const NPC_SEPARATION_STRENGTH = 1.5

## Playtest 2026-09-22: "wenn jemand vor denen ist, dann buggen die so rum und können nicht
## weiter" - Kopf-an-Kopf-Deadlock. Die radiale Trennung oben schiebt exakt entgegen der
## eigenen Laufrichtung, sobald zwei Passanten sich frontal nähern: A drückt B zurück, B
## drückt A zurück, die Zielkraft drückt beide sofort wieder vor - Zappeln auf der Stelle statt
## Bewegung. "Ungefähr voraus" wird über das Skalarprodukt der Richtung zum anderen Passanten
## gegen die eigene Laufrichtung geprüft, nicht nur über den Abstand. Schwelle 0.3 ≈ Kegel von
## ±72° um die eigene Laufrichtung - breit genug für echte Kollisionskurse (auch leicht
## schräge), lässt echte Seitenbegegnungen und Begegnungen von hinten in der radialen Logik:
## dort gibt es keinen Deadlock, niemand wird gegen die eigene Laufrichtung gedrückt.
const NPC_HEAD_ON_DOT_THRESHOLD = 0.3
# Tempo, mit dem ein PAUSIERENDER Passant beiseitetritt, wenn ihm jemand zu nahe kommt.
# Bewusst weit unter dem Gehtempo (SPEED = 6.0): Es soll nach Platzmachen aussehen, nicht
# danach, dass er seine Pause abbricht und losgeht. Größer gewählt wäre es ein Weglaufen,
# kleiner würde die Überlappung nicht sichtbar aufgelöst.
const NPC_IDLE_SIDESTEP_SPEED = 0.7
# Wie oft ein Passant am Streckenende überhaupt stehen bleibt. Vorher pausierte jeder an
# jedem Ende, das ergab ein erkennbares Muster. Knapp über der Hälfte heißt: Pausen bleiben
# der Normalfall, aber nicht die Regel.
const NPC_PAUSE_CHANCE = 0.55
# Anteil der Pausen, die lang ausfallen (6-14 s statt 1-4 s). Bewusst die Ausnahme - eine
# lange Pause liest sich als "da steht jemand und macht etwas", viele lange Pausen lesen
# sich als stehengebliebene Figuren.
const NPC_PAUSE_LONG_CHANCE = 0.25

func get_npc_separation_push(npc_data, direction: Vector3) -> Vector3:
	var push = Vector3.ZERO
	var node = npc_data.node
	for other in walking_npcs:
		if other == npc_data or not is_instance_valid(other.node):
			continue
		var to_other = node.position - other.node.position
		to_other.y = 0
		var dist = to_other.length()
		if dist < NPC_SEPARATION_RADIUS and dist > 0.01:
			var away = to_other.normalized()
			var strength = (NPC_SEPARATION_RADIUS - dist) * NPC_SEPARATION_STRENGTH
			# away zeigt von "other" zu "self". Liegt der andere ungefähr in meiner
			# Laufrichtung, zeigt away ungefähr ENTGEGEN meiner Laufrichtung (negatives
			# Skalarprodukt) - genau der Deadlock-Fall. Dann seitlich ausweichen statt
			# zurückweichen: Senkrechte zur eigenen Laufrichtung, nach demselben Muster wie
			# update_pet_follow()s Sackgassen-Ausweg (dort: Senkrechte zur Ausweichkraft).
			# Immer dieselbe Seite (Rechtsverkehr) statt pro Frame neu gewürfelt, sonst
			# zittert die Wahl statt sauber vorbeizugehen.
			if direction.length() > 0.01 and away.dot(direction) < -NPC_HEAD_ON_DOT_THRESHOLD:
				var tangent = Vector3(-direction.z, 0.0, direction.x).normalized()
				push += tangent * strength
			else:
				push += away * strength
	return push

## Liefert Position und Distanz der nächstgelegenen "Bedrohung" (Spieler oder ein Passant) -
## Rehe/Hasen sollen nicht nur vor dem Spieler wegrennen, sondern auch vor NPCs auf den Wegen.
func find_nearest_threat(from_pos: Vector3) -> Dictionary:
	var closest_pos = player.global_position
	var closest_dist = from_pos.distance_to(player.global_position)
	for npc_data in walking_npcs:
		if not is_instance_valid(npc_data.node):
			continue
		var dist = from_pos.distance_to(npc_data.node.position)
		if dist < closest_dist:
			closest_dist = dist
			closest_pos = npc_data.node.position
	return {"pos": closest_pos, "dist": closest_dist}

## Normales Wandern: Ruhepause, dann ein zufälliges Ziel innerhalb der eigenen Zone ansteuern.
## extra_push kommt optional von außen dazu (aktuell nur von update_pet_follow(): Gebäude-
## Ausweichkraft für frei umherstreifende Begleittiere). Absichtlich ein Parameter statt fest
## eingebaut: Dieselbe Funktion läuft auch für Schwein/Reh/Hase/Fuchs, deren Zonenmittelpunkt
## teils SELBST ein eingetragener "occupied"-Punkt ist (Schweinegehege, Hof-Haus der
## Begleittiere) - eine fest eingebaute Gebäude-Ausweichkraft würde z.B. das Schwein aus seinem
## eigenen Gehege drücken, weil dessen gesamter Wanderkreis innerhalb des Ausweichradius um
## pig_pen.center liegt.
func update_wandering_pet(pet_data, delta: float, extra_push: Vector3 = Vector3.ZERO):
	var node = pet_data.node
	pet_data.timer -= delta
	if pet_data.state == "idle":
		# Sicherheitsnetz (reviewer-Befund 2026-09-20, "mittel"): Kommt pet_data mit state ==
		# "idle" und einem noch nicht abgelaufenen Timer hier an - z.B. weil update_pet_follow()
		# gerade eben noch im Aufschließ-Zweig war, der die Animation jeden Frame auf "walk"
		# setzt -, griff vorher weder dieser Zweig (Timer > 0) noch der walk/flee-Zweig (State
		# passt nicht): keine Bewegung, aber die zuletzt gesetzte Walk-Animation lief einfach
		# weiter (gemessen: bis zu 5,57 s "Laufen" im Stehen). play_pet_animation() ist
		# idempotent (der Aufschließ-Zweig setzt "walk" ebenfalls jeden Frame neu), die
		# Absicherung hier kostet also nichts.
		play_pet_animation(pet_data, "idle")
		if pet_data.timer <= 0.0:
			pet_data.target = random_point_in_circle(pet_data.zone_center, pet_data.wander_radius)
			pet_data.state = "walk"
			play_pet_animation(pet_data, "walk")
	elif pet_data.state == "walk" or pet_data.state == "flee":
		pet_data.state = "walk"
		var to_target = pet_data.target - node.position
		to_target.y = 0
		if to_target.length() < 0.4:
			pet_data.state = "idle"
			pet_data.timer = randf_range(2.0, 6.0)
			play_pet_animation(pet_data, "idle")
		else:
			var direction = to_target.normalized()
			var push = get_tree_avoidance_push(node.position) + extra_push
			var combined = direction + push
			if combined.length() > 0.01:
				direction = combined.normalized()
				node.position += direction * pet_data.speed * delta
				face_direction(node, direction, delta)
			else:
				# Ausweichkraft hebt die Zielrichtung fast exakt auf (reviewer-Befund
				# 2026-09-20, "mittel"): ohne Sonderfall bliebe der Zustand für immer "walk",
				# das Tier stände unbeweglich mit laufender Walk-Animation da ("gegen eine
				# unsichtbare Wand"). Statt stur weiterzuversuchen: Ziel aufgeben wie beim
				# normalen Erreichen, kurz idlen, dann neu würfeln - vom nächsten Punkt aus
				# ist die Sackgasse in aller Regel weg.
				pet_data.state = "idle"
				pet_data.timer = randf_range(1.0, 2.0)
				play_pet_animation(pet_data, "idle")

## Reh-Verhalten: solange Spieler oder ein Passant nah ist, weit und schnell weglaufen (aber im
## Wald bleiben). Rehe ziehen sich dabei leicht zueinander (einfache Herden-Kohäsion), damit sie
## eher als Gruppe fliehen statt sich einzeln zu verstreuen.
func update_shy_pet(pet_data, delta: float):
	var node = pet_data.node
	var threat = find_nearest_threat(node.global_position)

	if threat.dist < DEER_FLEE_DISTANCE:
		var away = node.position - threat.pos
		away.y = 0
		if away.length() < 0.01:
			away = Vector3(1, 0, 0)
		var flee_target = node.position + away.normalized() * DEER_FLEE_HOP_DISTANCE

		# Kohäsion (zueinander ziehen) UND Trennung (bei zu geringem Abstand auseinanderdrücken) -
		# ohne die Trennung liefen fliehende Rehe ineinander/übereinander, weil sie ja keine
		# Kollision untereinander haben (per Video-Feedback bestätigt: "Rehe waren ineinander
		# gesteckt")
		var herd_center = Vector3.ZERO
		var herd_count = 0
		var separation = Vector3.ZERO
		for other in pets:
			if other == pet_data or other.behavior != "shy":
				continue
			if not is_instance_valid(other.node):
				continue
			if other.state == "flee":
				herd_center += other.node.position
				herd_count += 1
			var to_other = node.position - other.node.position
			to_other.y = 0
			var dist = to_other.length()
			if dist < 2.5 and dist > 0.01:
				separation += to_other.normalized() * (2.5 - dist)
		if herd_count > 0:
			var to_herd = (herd_center / herd_count) - flee_target
			to_herd.y = 0
			flee_target += to_herd * 0.25
		flee_target += separation

		var to_center = flee_target - pet_data.zone_center
		if to_center.length() > pet_data.wander_radius:
			flee_target = pet_data.zone_center + to_center.normalized() * pet_data.wander_radius

		var direction = flee_target - node.position
		direction.y = 0
		if direction.length() > 0.1:
			direction = direction.normalized()
			var push = get_tree_avoidance_push(node.position)
			if push.length() > 0.01:
				direction = (direction + push).normalized()
			node.position += direction * DEER_FLEE_SPEED * delta
			face_direction(node, direction, delta)
		play_pet_animation(pet_data, "walk")
		pet_data.state = "flee"
		pet_data.timer = randf_range(1.5, 3.0)
		return

	if pet_data.state == "flee":
		pet_data.state = "idle"
		pet_data.timer = randf_range(1.0, 2.0)
	update_wandering_pet(pet_data, delta)

## Hasen-Verhalten: nur ein kurzer Hopser zur Seite, wenn Spieler oder ein Passant zu nah kommt -
## viel kürzer und weniger dramatisch als die Reh-Flucht, danach geht's schnell zurück zum
## normalen Grasen.
func update_skittish_pet(pet_data, delta: float):
	var node = pet_data.node
	var threat = find_nearest_threat(node.global_position)

	if threat.dist < RABBIT_FLEE_DISTANCE:
		var away = node.position - threat.pos
		away.y = 0
		if away.length() < 0.01:
			away = Vector3(1, 0, 0)
		var flee_target = node.position + away.normalized() * RABBIT_HOP_DISTANCE
		var to_center = flee_target - pet_data.zone_center
		if to_center.length() > pet_data.wander_radius:
			flee_target = pet_data.zone_center + to_center.normalized() * pet_data.wander_radius

		var direction = flee_target - node.position
		direction.y = 0
		if direction.length() > 0.1:
			direction = direction.normalized()
			node.position += direction * RABBIT_FLEE_SPEED * delta
			face_direction(node, direction, delta)
		play_pet_animation(pet_data, "walk")
		pet_data.state = "flee"
		pet_data.timer = randf_range(0.4, 0.8)
		return

	if pet_data.state == "flee":
		pet_data.state = "idle"
		pet_data.timer = randf_range(0.5, 1.5)
	update_wandering_pet(pet_data, delta)

## Fuchs-jagt-Hase (Nutzer-Idee aus TODO.md): pirscht sich im normalen Wandern an, sobald ein
## Hase in FOX_DETECT_RADIUS ist ("chasing"). Bei Kontakt "klebt" der Hase am Fuchs ("caught",
## wird in update_pets() komplett übersprungen und stattdessen unten Frame für Frame an die
## Fuchsposition gepinnt), der Fuchs trägt ihn zurück in die eigene Zone ("carrying"), setzt
## ihn dort ab (Hase flieht kurz zurück in die Wiese), kurze Cooldown-Pause, dann wieder normales
## Wandern für beide.
func update_hunting_fox(pet_data, delta: float):
	var node = pet_data.node
	pet_data.hunt_timer = max(0.0, pet_data.hunt_timer - delta)

	if pet_data.state == "carrying":
		var prey = pet_data.carrying_pet
		if prey == null or not is_instance_valid(prey.node):
			pet_data.state = "idle"
			pet_data.carrying_pet = null
			return
		prey.node.position = node.position + Vector3(-0.4, 0, -0.4)
		prey.node.rotation.y = node.rotation.y
		var to_home = pet_data.zone_center - node.position
		to_home.y = 0
		if to_home.length() < 1.2:
			prey.state = "flee"
			prey.caught_by = null
			prey.timer = randf_range(1.0, 1.5)
			prey.zone_center = MEADOW_ZONE_CENTER
			prey.wander_radius = MEADOW_ZONE_RADIUS * 0.8
			pet_data.carrying_pet = null
			pet_data.state = "idle"
			pet_data.hunt_timer = FOX_HUNT_COOLDOWN
			play_pet_animation(pet_data, "idle")
			return
		var direction = to_home.normalized()
		node.position += direction * FOX_CHASE_SPEED * 0.7 * delta
		face_direction(node, direction, delta)
		play_pet_animation(pet_data, "walk")
		return

	if pet_data.state == "chasing":
		var prey = pet_data.carrying_pet
		if prey == null or not is_instance_valid(prey.node) or prey.state == "caught":
			pet_data.state = "idle"
			pet_data.carrying_pet = null
			return
		var to_prey = prey.node.position - node.position
		to_prey.y = 0
		var dist = to_prey.length()
		if dist < FOX_CATCH_DISTANCE:
			prey.state = "caught"
			prey.caught_by = pet_data
			pet_data.state = "carrying"
			play_pet_animation(pet_data, "idle")
		else:
			var direction = to_prey.normalized()
			node.position += direction * FOX_CHASE_SPEED * delta
			face_direction(node, direction, delta)
			play_pet_animation(pet_data, "walk")
		return

	if pet_data.hunt_timer <= 0.0:
		for other in pets:
			if other.behavior != "skittish" or other.state == "caught":
				continue
			if not is_instance_valid(other.node):
				continue
			if node.position.distance_to(other.node.position) < FOX_DETECT_RADIUS:
				pet_data.state = "chasing"
				pet_data.carrying_pet = other
				return

	update_wandering_pet(pet_data, delta)

## Läuft nicht mehr stur hinter dem Spieler her, sondern innerhalb von PET_FOLLOW_DISTANCE frei
## um ihn herum (dieselbe Wander-Logik wie ein Tier in seiner Heimatzone, update_wandering_pet() -
## nur dass sich das "Zonenzentrum" hier jeden Frame mit dem Spieler mitverschiebt statt fest zu
## sein). Erst wenn der Abstand den Radius sprengt - Spieler sprintet los, oder das Tier war
## gerade zu einem eigenen Wanderziel unterwegs, das jetzt zu weit weg liegt - schließt es
## gezielt mit COMPANION_FOLLOW_SPEED auf, statt weiter durch die Gegend zu bummeln.
##
## Hysterese über pet_data.catching_up (reviewer-Befund 2026-09-20, "schwer"): Aufschließen
## beginnt bei PET_FOLLOW_DISTANCE, endet aber erst bei PET_FOLLOW_RESUME_DISTANCE - ohne diesen
## Puffer kippte die Funktion sofort wieder zurück, sobald ein frisches Wanderziel den (inzwischen
## weitergelaufenen) Spieler erneut aus PET_FOLLOW_DISTANCE trug, und der Abstand pendelte sich
## bei ~5,9 m ein statt frei zu wandern. Beim Verlassen des Aufschließ-Zweigs werden state UND
## target hart zurückgesetzt: Ein Wanderziel, das beim Aufschließen weit hinter dem Spieler
## liegengeblieben war, blieb sonst gültig und wurde sofort wieder angelaufen - genau das war der
## Kern von Befund 1, nicht nur die fehlende Hysterese allein.
func update_pet_follow(pet_data, delta: float):
	var node = pet_data.node
	var player_pos = player.global_position
	var to_player = player_pos - node.position
	to_player.y = 0
	var dist = to_player.length()

	if dist > PET_FOLLOW_DISTANCE:
		pet_data.catching_up = true
	elif dist <= PET_FOLLOW_RESUME_DISTANCE and pet_data.catching_up:
		pet_data.catching_up = false
		# Sofort neu würfeln statt das alte (evtl. weit entfernte) Ziel weiterzuverfolgen -
		# timer = 0.0 lässt update_wandering_pet() im selben Frame noch ein frisches Ziel um
		# die aktuelle Spielerposition wählen.
		pet_data.state = "idle"
		pet_data.timer = 0.0

	if pet_data.catching_up:
		var direction = to_player.normalized()
		# Dieselben Ausweichkräfte wie beim freien Umherstreifen unten - beim Aufschließen quer
		# über die Karte sind Bäume und Häuser genauso im Weg wie beim gemütlichen Wandern.
		var push = get_tree_avoidance_push(node.position) + get_building_avoidance_push(node.position, player_pos)
		if push.length() > 0.01:
			var combined = direction + push
			if combined.length() > 0.01:
				direction = combined.normalized()
			else:
				# Sackgasse (reviewer-Nachprüfung 2026-09-20, "schwer"): Steht das Hindernis genau
				# zwischen Tier und Spieler, heben sich Zielrichtung und Ausweichkraft exakt auf
				# und normalized() liefert den Nullvektor. Der Wander-Zweig fängt das ab, indem er
				# das Ziel aufgibt - hier geht das nicht, das Ziel IST der Spieler. Ohne Ausweg
				# stand das Tier bis zu 30 s bewegungslos mit laufender Walk-Animation, oder es
				# vibrierte mit COMPANION_FOLLOW_SPEED auf der Stelle (gemessen: 270 m Weg bei 0 m
				# Versatz). In Walddichte traf das 69 % der Ausgangslagen.
				#
				# Ausweg: seitlich am Hindernis vorbei statt frontal dagegen. Die Senkrechte zur
				# Ausweichkraft zeigt tangential um das Hindernis herum - das Tier umrundet es und
				# hat danach wieder freie Sicht auf den Spieler. Bewusst immer dieselbe Seite
				# (nicht die zum Spieler nähere): Bei aufgehobenen Kräften sind beide Seiten
				# gleich gut, und eine Wahl, die jeden Frame neu ausgewürfelt wird, erzeugt genau
				# das Zittern, das dieser Zweig beseitigen soll.
				direction = Vector3(-push.z, 0.0, push.x).normalized()
		node.position += direction * COMPANION_FOLLOW_SPEED * delta
		face_direction(node, direction, delta)
		play_pet_animation(pet_data, "walk")
	else:
		# zone_center zeigt für die Dauer des Folgens auf den Spieler statt auf die Heimat-
		# Position - update_wandering_pet() braucht sonst keine Anpassung, sie kennt Idle/Walk/
		# Zielwahl bereits. Die Gebäude-Ausweichkraft kommt als extra_push dazu (siehe dortiger
		# Kommentar, warum sie nicht fest in update_wandering_pet() eingebaut ist).
		pet_data.zone_center = player_pos
		# Das Ziel wandert mit dem Spieler mit (Playtest-Befund 2026-09-22: "Die Haustiere
		# laufen manchmal noch selber aus dem Radius raus und sprinten dann wieder rein. Sie
		# sollten erst gar nicht selbständig hinauslaufen").
		#
		# Ursache: random_point_in_circle() würfelt EINMAL eine feste Weltposition, bis zu
		# wander_radius (5,0) vom Spieler entfernt. Danach steht sie still, während der Spieler
		# weiterläuft - schon ein paar Schritte genügen, und das selbstgewählte Ziel liegt
		# jenseits von PET_FOLLOW_DISTANCE (6,0). Das Tier lief also erst gemütlich hinaus und
		# dann mit Aufschließ-Tempo zurück, ohne dass der Spieler etwas getan hätte.
		#
		# Das Ziel wird deshalb jeden Frame auf den Radius um die AKTUELLE Spielerposition
		# zurückgeholt statt einmalig gesetzt. Richtung und Abstand bleiben erhalten, solange
		# das Ziel drin liegt; wandert der Spieler weg, rutscht das Ziel mit statt liegenzu-
		# bleiben. Damit verlässt das Tier den Radius nur noch, wenn der SPIELER ihm davonläuft
		# - und genau dafür ist der Aufschließ-Zweig da.
		var to_target = pet_data.target - player_pos
		to_target.y = 0.0
		if to_target.length() > pet_data.wander_radius:
			pet_data.target = player_pos + to_target.normalized() * pet_data.wander_radius
		update_wandering_pet(pet_data, delta, get_building_avoidance_push(node.position, player_pos))

func play_pet_animation(pet_data, anim_name: String):
	var anim_player = pet_data.anim
	if anim_player != null and anim_player.has_animation(anim_name):
		anim_player.play(anim_name)

func spawn_npc(pos: Vector3, model: PackedScene, facing: float = 0.0, animation: String = "idle"):
	var npc = model.instantiate()
	npc.scale = Vector3.ONE * CHARACTER_SCALE
	npc.position = pos
	npc.rotation.y = facing
	add_child(npc)
	add_capsule_collision(npc, 0.35 / CHARACTER_SCALE, PLAYER_CAPSULE_HEIGHT / CHARACTER_SCALE)

	var animation_players = npc.find_children("*", "AnimationPlayer", true, false)
	if animation_players.size() > 0:
		var anim_player = animation_players[0]
		if anim_player.has_animation(animation):
			var anim = anim_player.get_animation(animation)
			anim.loop_mode = Animation.LOOP_LINEAR
			anim_player.play(animation)
	return npc

func setup_decorations():
	setup_map_layout()
	setup_paths()
	setup_hill()
	setup_automatik_schild()
	setup_fence()
	setup_trees()
	setup_bushes()
	setup_houses()
	setup_shop()
	setup_pond()
	setup_pig_pen()
	setup_hermit_hut()
	setup_village_details()

## Auf Nutzerwunsch mehrere kleinere, organisch abgerundete Hügel statt eines einzelnen großen
## Doms - wirkt dynamischer/natürlicher (Feedback: "muss halt viel dynamischer sein") und lässt
## sich mit den jetzt deutlich mehr belegten Plätzen (7 statt 3 Häuser, Dorfstraße etc.) auch
## zuverlässiger unterbringen als ein einzelner 10-Einheiten-Koloss. Läuft VOR setup_trees()/
## setup_bushes(), damit die die Hügel schon kennen. Ein Hügel, für den keine freie Stelle
## gefunden wird, fällt einfach aus - kein Fehler, nur weniger Hügel.
func setup_hill():
	var hill_specs = [
		{"radius": 7.0, "peak": 2.6},
		{"radius": 5.0, "peak": 1.8},
		{"radius": 5.5, "peak": 2.1},
	]
	for spec in hill_specs:
		var hill_pos = find_free_hill_spot(spec.radius)
		if hill_pos == null:
			continue
		# Wird VOR build_hill_mesh() gewürfelt (statt darin, wie ursprünglich), weil er sonst
		# nach dem Bauen verlorenginge - get_hill_height_at() braucht ihn, um den wabbelnden
		# Rand für Tiere/Passanten exakt zurückzurechnen (siehe hill_terrain_data oben).
		var seed_offset = randf_range(0, TAU)
		var hill = MeshInstance3D.new()
		hill.mesh = build_hill_mesh(spec.radius, spec.peak, seed_offset)
		hill.position = hill_pos
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.32, 0.62, 0.28)
		mat.roughness = 0.85
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		hill.set_surface_override_material(0, mat)
		add_child(hill)
		hill.create_trimesh_collision()
		# block_radius 0.0: Hügel sind BEGEHBAR und bringen ihre eigene Kollision mit (die
		# create_trimesh_collision()-Zeile direkt darüber). Sie stehen hier nur, damit keine
		# Deko auf ihnen landet - als Laufhindernis gehören sie ausdrücklich nicht in die
		# Liste. Solange beide Bedeutungen ein Wert waren, schob die Ausweichkraft jedes Tier
		# vom Hügel weg; im Playtest am 2026-09-22 lief die Katze deshalb außen herum.
		mark_occupied(hill_pos, spec.radius + 2.0, 0.0)
		hill_terrain_data.append({
			"pos": hill_pos, "radius": spec.radius, "peak": spec.peak, "seed_offset": seed_offset,
		})

## Probeschild für die autonomen Läufe: Pfosten mit Brett und "Automatik läuft" auf einem
## zufällig gewählten Hügel. Muss NACH setup_hill() laufen (braucht hill_terrain_data). Ohne
## Hügel passiert nichts. Bewusst ohne Kollision, damit die Hügel-Trimesh unangetastet bleibt.
func setup_automatik_schild():
	if hill_terrain_data.is_empty():
		return
	var hill = hill_terrain_data[randi() % hill_terrain_data.size()]
	# Nicht auf den Gipfel, sondern ein Stück davon weg (45 % des Radius, innerhalb des
	# wabbelnden Rands, der bis mind. 0.92 * radius reicht).
	var angle = randf_range(0, TAU)
	var spot = hill.pos + Vector3(cos(angle), 0, sin(angle)) * hill.radius * 0.45
	# Fuß auf Geländehöhe; die Höhe kommt aus derselben Formel wie für Tiere.
	spot.y = get_hill_height_at(spot)

	var root = Node3D.new()
	root.position = spot
	# Brett zeigt zufällig in eine Richtung; Text steht auf beiden Seiten.
	root.rotation.y = randf_range(0, TAU)
	add_child(root)

	var wood = StandardMaterial3D.new()
	wood.albedo_color = Color(0.45, 0.30, 0.16)
	wood.roughness = 0.9

	const POLE_HEIGHT := 1.6
	var pole = MeshInstance3D.new()
	var pole_mesh = CylinderMesh.new()
	pole_mesh.top_radius = 0.05
	pole_mesh.bottom_radius = 0.05
	pole_mesh.height = POLE_HEIGHT
	pole.mesh = pole_mesh
	pole.material_override = wood
	# Etwas im Boden versenkt, damit am Hang kein Spalt unter dem Pfosten klafft.
	pole.position.y = POLE_HEIGHT / 2.0 - 0.2
	root.add_child(pole)

	const BOARD_SIZE := Vector3(1.2, 0.4, 0.06)
	var board = MeshInstance3D.new()
	var board_mesh = BoxMesh.new()
	board_mesh.size = BOARD_SIZE
	board.mesh = board_mesh
	var board_mat = StandardMaterial3D.new()
	board_mat.albedo_color = Color(0.85, 0.75, 0.55)
	board_mat.roughness = 0.9
	board.material_override = board_mat
	board.position.y = POLE_HEIGHT - 0.4
	root.add_child(board)

	# Zwei Labels Rücken an Rücken statt double_sided: von hinten wäre der Text sonst gespiegelt.
	for side in [1.0, -1.0]:
		var label = Label3D.new()
		label.text = "Automatik läuft"
		label.pixel_size = 0.004
		label.font_size = 64
		label.modulate = Color(0.1, 0.07, 0.03)
		label.outline_size = 0
		label.position = Vector3(0, board.position.y, side * (BOARD_SIZE.z / 2.0 + 0.005))
		if side < 0.0:
			label.rotation.y = PI
		root.add_child(label)

## is_placement_free() ist für punktförmige Deko (Bäume, Büsche) gedacht und prüft nur den
## Mittelpunkt gegen den Radius des JEWEILS ANDEREN Objekts - die eigene Ausdehnung des
## gesuchten Objekts fließt da gar nicht ein. Für einen breiten Hügel reicht das nicht (er
## landete dadurch mitten im Shop/Teich) - hier zählt der eigene radius überall mit. Die
## Ränder/Puffer sind bewusst knapper als im ersten Anlauf: mit 7 Häusern + Dorfstraße +
## Ring-Weg ist die Karte inzwischen so voll, dass die alten großzügigen Puffer (oft) gar
## keine freie Stelle mehr übrig ließen - der Hügel verschwand dadurch komplett.
func find_free_hill_spot(radius: float) -> Variant:
	var half = WORLD_SIZE / 2.0
	for attempt in range(400):
		var pos = random_world_position(6.0)
		if abs(pos.x) > half - radius - 4.0 or abs(pos.z) > half - radius - 4.0:
			continue
		if distance_to_path(pos) < PATH_CLEARANCE * 0.6 + radius:
			continue
		var blocked = false
		for occupied in occupied_positions:
			if pos.distance_to(occupied.pos) < occupied.radius + radius + 1.0:
				blocked = true
				break
		if blocked:
			continue
		if pos.distance_to(FOREST_ZONE_CENTER) < FOREST_ZONE_RADIUS + radius + 2.0:
			continue
		if pos.distance_to(MEADOW_ZONE_CENTER) < MEADOW_ZONE_RADIUS + radius + 2.0:
			continue
		if pos.distance_to(FOX_ZONE_CENTER) < FOX_ZONE_RADIUS + radius + 2.0:
			continue
		return pos
	return null

## Konzentrische Ringe um einen Mittelpunkt, Höhe fällt kosinus-förmig vom Zentrum zum Rand ab -
## ergibt eine abgerundete Kuppel statt eines spitzen Kegels. Leichte Wobble-Verzerrung wie beim
## See sorgt für einen organischeren, weniger perfekt-kreisrunden Umriss.
func build_hill_mesh(radius: float, peak_height: float, seed_offset: float) -> ArrayMesh:
	var rings = 10
	var segments = 24

	var ring_points = []
	for r in range(rings + 1):
		var t = float(r) / rings
		var ring_radius = radius * t
		var height = peak_height * cos(t * PI / 2.0)
		var row = []
		for s in range(segments):
			var angle = (float(s) / segments) * TAU
			var wobble = 1.0 + 0.08 * sin(angle * 4.0 + seed_offset)
			row.append(Vector3(cos(angle) * ring_radius * wobble, height, sin(angle) * ring_radius * wobble))
		ring_points.append(row)

	# Keine manuellen Normalen pro Dreieck mehr (ergab ein hässliches Karo-Schachbrettmuster,
	# weil jedes Dreieck flach schattiert wurde statt weich in seine Nachbarn überzugehen).
	# st.index() verschmilzt die identischen Eckpunkte benachbarter Dreiecke zu echten
	# gemeinsamen Vertices, generate_normals() mittelt darüber - ergibt eine runde Kuppel.
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in range(rings):
		for s in range(segments):
			var next_s = (s + 1) % segments
			var p1 = ring_points[r][s]
			var p2 = ring_points[r][next_s]
			var p3 = ring_points[r + 1][s]
			var p4 = ring_points[r + 1][next_s]
			st.add_vertex(p1)
			st.add_vertex(p3)
			st.add_vertex(p2)
			st.add_vertex(p2)
			st.add_vertex(p3)
			st.add_vertex(p4)
	st.index()
	st.generate_normals()
	return st.commit()

## Geländehöhe an einem Weltpunkt - die Umkehrung der Kosinus-Formel oben, für Tiere/Passanten,
## die sich per position += ohne echte Physik bewegen und sonst auf Spawn-Höhe blieben (seit
## Hügel keine Laufhindernisse mehr sind, liefen sie dadurch sichtbar MITTEN durch den Berg).
## Bewusst KEIN Raycast gegen die Hügel-Trimesh-Kollision: Bäume bekommen über
## create_trimesh_collision() ebenfalls Kollision auf der ganzen Blätterkrone, ein Tier
## darunter würde in den Wipfel gehoben. Die Formel kennt nur Hügel und ist daher genau.
## Überlappen sich zwei Hügel, zählt die größere Höhe; außerhalb aller Hügel bleibt es beim
## ebenen Boden (0.0).
func get_hill_height_at(position: Vector3) -> float:
	var height = 0.0
	for hill in hill_terrain_data:
		var offset = position - hill.pos
		var dist = Vector2(offset.x, offset.z).length()
		# Winkelkonvention wie in build_hill_mesh(): lokal x = cos(angle)*r, z = sin(angle)*r.
		var angle = atan2(offset.z, offset.x)
		var wobble = 1.0 + 0.08 * sin(angle * 4.0 + hill.seed_offset)
		var t = dist / (hill.radius * wobble)
		if t < 1.0:
			height = max(height, hill.peak * cos(t * PI / 2.0))
	return height

## Einzelne, abgelegene Hütte fernab von Wegen und anderen Gebäuden (siehe HERMIT_HUT_POS) -
## bewusst ohne Weganschluss, dafür mit einem einsamen Bewohner vor der Tür. Später ein guter
## Anker für eine kleine Quest. Gleicher Baukasten wie das Dorf (Nutzer: "alles in einem Stil").
func setup_hermit_hut():
	build_house(hermit_house)
	var spot = hermit_house.door_front + hermit_house.front * 2.0
	spawn_npc(spot, CHARACTER_MODELS[3], hermit_house.facing + PI, "idle")

## See mit unregelmäßigem Umriss (kein perfekter Kreis), sandigem Ufer und ein paar Büschen
## als Begrünung - rein optisch, keine eigene Kollision, der Boden darunter reicht.
func setup_pond():
	var shore_shape = build_organic_disc_mesh(POND_RADIUS * 1.22, 0.4)
	var shore = MeshInstance3D.new()
	shore.mesh = shore_shape
	shore.position = POND_CENTER + Vector3(0, 0.02, 0)
	var shore_mat = StandardMaterial3D.new()
	shore_mat.albedo_color = Color(0.78, 0.68, 0.5)
	shore_mat.roughness = 0.9
	shore_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	shore.set_surface_override_material(0, shore_mat)
	add_child(shore)

	var water_shape = build_organic_disc_mesh(POND_RADIUS, 0.35)
	var water = MeshInstance3D.new()
	water.mesh = water_shape
	water.position = POND_CENTER + Vector3(0, 0.06, 0)
	var water_mat = StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.15, 0.5, 0.8, 0.88)
	water_mat.roughness = 0.04
	water_mat.metallic = 0.4
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	water.set_surface_override_material(0, water_mat)
	add_child(water)

	# Ein paar Büsche als Schilf/Grün am Ufer verteilt
	for i in range(7):
		var angle = randf() * TAU
		var r = POND_RADIUS * randf_range(1.05, 1.3)
		var pos = POND_CENTER + Vector3(cos(angle), 0, sin(angle)) * r
		create_bush(pos)

## Baut eine flache, unregelmäßig geformte Kreisfläche (Seeufer/Wasser) statt eines
## perfekten Zylinders - wirkt organischer. wobble_strength ist der Anteil der Radius-
## Verzerrung (0.35 = Umriss schwankt um bis zu 35% um den Grundradius).
func build_organic_disc_mesh(base_radius: float, wobble_strength: float) -> ArrayMesh:
	var segments = 28
	var seed_offset = randf_range(0, TAU)
	var points = []
	for i in range(segments):
		var angle = (float(i) / segments) * TAU
		var wobble = 1.0 + wobble_strength * 0.5 * (sin(angle * 3.0 + seed_offset) + sin(angle * 5.0 - seed_offset))
		points.append(Vector3(cos(angle), 0, sin(angle)) * base_radius * wobble)

	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(segments):
		var next_i = (i + 1) % segments
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3.ZERO)
		st.set_normal(Vector3.UP)
		st.add_vertex(points[i])
		st.set_normal(Vector3.UP)
		st.add_vertex(points[next_i])
	return st.commit()

## Lage des Schweinegeheges und seine Sperrflächen. Der Rahmen (Position, Drehung) ist der des
## Nachbarhauses, damit das Gehege auf demselben Zellraster sitzt: Zelle (i, j) liegt dort bei
## x = (Hausbreite/2 + i + 0,5) * Zelle, z = (j + 0,5 - Tiefe/2) * Zelle, also rechts neben der
## Hauswand, deren Rückwand- und Fassadenlinie die Zaunreihen fortsetzen. Die Hauswand ist die
## vierte Gehegeseite. Sperrflächen wie bei Häusern, eine Kreisschar je Zelle: Passanten, Müll
## und Büsche halten Abstand zum Zaun UND zum Innenraum (die Schweine selbst laufen nicht über
## diese Liste, sondern über ihre Zone - siehe update_wandering_pet()).
## Zone: Kreis um die Gehegemitte. Das Gehege ist innen etwa 7,5 x 4,9 m; 2,0 m Radius lässt dem
## Schwein (Körper ~0,5 m) auch an der schmalen Seite Luft zum Zaun.
func layout_pig_pen():
	var host: Dictionary = house_data[PIG_PEN_HOST_HOUSE]
	var s = HOUSE_CELL
	var local_center = Vector3((host.w / 2.0 + PIG_PEN_CELLS_X / 2.0) * s, 0, 0)
	pig_pen = {
		"pos": host.pos, "facing": host.facing, "w": host.w,
		"center": host.pos + local_center.rotated(Vector3.UP, host.facing),
		"zone_radius": 2.0,
	}
	var block = s * 0.7071 + WALKER_HALF_WIDTH
	for i in range(PIG_PEN_CELLS_X):
		for j in range(PIG_PEN_CELLS_Z):
			var local = Vector3((host.w / 2.0 + i + 0.5) * s, 0, (j + 0.5 - PIG_PEN_CELLS_Z / 2.0) * s)
			mark_occupied(host.pos + local.rotated(Vector3.UP, host.facing), s * 0.7071 + 2.0, block)

## Baut das Gehege aus dem Zaun des Kits. Außenkanten: hinten (j = 0) zwei gerade Stücke, davon
## eines kaputt, vorn (j = letzte) ein gerades Stück und in der Mitte das Tor; rechts (i = letzte)
## und an den beiden Außenecken je ein Viertelbogen. Das Torblatt ist wie das Türblatt der Häuser
## aufgeschwenkt und ohne Kollision, sonst bliebe das Gehege für den Spieler verschlossen.
## Kollision: Pfosten und Latten (Trimesh wie bei den Hauswänden). Die Schweine bleiben nicht wegen
## des Zauns drin, sondern wegen ihrer Zone - der Zaun ist für den Spieler und die Optik da.
func setup_pig_pen():
	var root = Node3D.new()
	root.position = pig_pen.pos
	root.rotation.y = pig_pen.facing
	add_child(root)
	var s = HOUSE_CELL
	var last_i = PIG_PEN_CELLS_X - 1
	var last_j = PIG_PEN_CELLS_Z - 1
	for i in range(PIG_PEN_CELLS_X):
		for j in range(PIG_PEN_CELLS_Z):
			var center = Vector3((pig_pen.w / 2.0 + i + 0.5) * s, 0, (j + 0.5 - PIG_PEN_CELLS_Z / 2.0) * s)
			var is_back = j == 0
			var is_front = j == last_j
			var is_right = i == last_i
			if is_right and (is_back or is_front):
				# Außenecke: der Bogen hat seine Arme am +x- und am -z-Rand; vorn gespiegelt
				add_house_piece(root, PEN_FENCE_CURVED, center, 0.0 if is_back else deg_to_rad(-90), true)
			elif is_right:
				add_house_piece(root, PEN_FENCE, center, house_edge_yaw("right"), true)
			elif is_back:
				var model = PEN_FENCE_BROKEN if i == 1 else PEN_FENCE
				add_house_piece(root, model, center, house_edge_yaw("back"), true)
			elif is_front:
				if i == 1:
					add_house_piece(root, PEN_FENCE_GATE, center, house_edge_yaw("front"), true, true)
				else:
					add_house_piece(root, PEN_FENCE, center, house_edge_yaw("front"), true)

## Legt alle Gebäude-Positionen EINMAL fest, bevor irgendetwas gebaut wird. So können die Wege
## exakt zu den Gebäuden führen, statt unabhängig davon irgendwo in der Landschaft zu verlaufen.
## occupied_positions wird sofort befüllt, damit Bäume/Büsche (die später kommen) den Gebäuden
## schon aus dem Weg gehen, statt erst nachträglich als "belegt" markiert zu werden.
##
## Dorf (Playtest 2026-10-04, Abend): enger und "verwunschener", die Häuser stehen nicht mehr
## 11-15 m abseits, sondern HOUSE_SETBACK (4 m) von der Straßenmitte, die Tür zeigt zur Straße
## und ein kurzer Stichweg führt bis zu ihr (setup_paths). Damit das gehen kann, sind die
## Straßen im Dorf GERADE (add_organic_path ohne Wackeln) - eine gewackelte Straße würde zufällig
## durch ein Haus laufen, das 4 m daneben steht. Die Anschlusswege vom Shop dürfen weiter
## wackeln, sie enden an den Straßenenden und kommen den Häusern nicht nahe.
func setup_map_layout():
	shop_position = Vector3(6, 0, 6)

	# Kurze "Hofstraße": zwei Punkte, gerade Linie, Häuser stehen zu beiden Seiten.
	hof_spine = [Vector3(-24, 0, 22), Vector3(-24, 0, 38)]

	# "Dorfstraße": schlägt einen Bogen, der früher um das Schweine-Gehege führte (es stand bei
	# (-22, -28)). Das Gehege steht jetzt am Haus Dorf Nord 2, die Straße ist unverändert.
	dorf_spine = [
		Vector3(-32, 0, -16),
		Vector3(-30, 0, -25),
		Vector3(-30, 0, -38),
		Vector3(-12, 0, -38),
		Vector3(4, 0, -30),
	]

	# side: -1/+1 = links/rechts der Laufrichtung a->b (linke Normale = (-dir.z, dir.x)).
	# Stein und Holz gemischt: erste Material-Angabe trägt Ecken, Front und Seiten, die zweite
	# die Rückwand - von der Straße sieht man ein Haus, von hinten ein anderes Gesicht.
	# Jedes Haus bekommt von Hand einen eigenen Zuschnitt (Nutzer 2026-10-04, spät: "vielleicht
	# kann man die Häuser unterschiedlicher gestalten ... ein weiteres Stockwerk"). Von Hand statt
	# gewürfelt, damit das Dorf bei jedem Start gleich aussieht und man "sein" Dorf wiedererkennt.
	# Schlüssel (siehe build_house): floors, wall_front/wall_front2/wall_back/wall_back2 (Wand je
	# Zelle, Namen wie
	# in HOUSE_WALLS plus "banner_red"/"banner_green"), side_left/side_right (Hinterzelle),
	# roof ("gable"/"high"), dormer (Spalten mit Dachfenster), chimney (Spalte), lantern.
	# Kleine Fenster ("small", Schießscharten): nur in Rück- und Seitenwänden, nie in der Fassade,
	# und jede Rückwand trägt genau eines (Nutzer 2026-10-06: "bei manchen Häusern hast du sie, bei
	# manchen nicht"). Zweistöcker nur im Dorf; Hof und Einsiedlerhütte sind einstöckig.
	# Breiten 2-4: Eine 2 breite Haustür-Ecke liegt immer innerhalb der alten 3-breiten Fläche,
	# das Dorf wird dadurch nie enger.
	house_data = [
		# Hof, Westseite und Ostseite (beide einstöckig - Zweistöcker stehen nur im Dorf, Nutzer 2026-10-06)
		house_on_street(hof_spine[0], hof_spine[1], 0.5, 1, 4, 1, "stone", "wood", {
			"roof": "gable", "dormer": [1, 2], "chimney": 3,
			"wall_front": ["shutters", "door", "window", "shutters"],
			"wall_back": ["wall", "cross", "small", "wall"],
			"lantern": {"cell": 1, "side": 1},
		}),
		house_on_street(hof_spine[0], hof_spine[1], 0.4, -1, 3, 1, "wood", "stone", {
			"roof": "high", "chimney": 0,
			"wall_front": ["banner_red", "door", "banner_green"],
			"wall_back": ["wall", "small", "wall"],
		}),
		# Dorf: zwei Häuser westlich der Nord-Süd-Straße, dann drei nördlich bzw. südlich der
		# Ost-West-Straße
		house_on_street(dorf_spine[0], dorf_spine[1], 0.5, -1, 2, 1, "wood", "stone", {
			"roof": "gable",
			"wall_front": ["round", "door"], "wall_back": ["small", "wall"],
			"side_right": "window", "lantern": {"cell": 1, "side": -1},
		}),
		house_on_street(dorf_spine[1], dorf_spine[2], 0.55, -1, 3, 1, "stone", "wood", {
			"floors": 2, "roof": "gable", "dormer": [1], "chimney": 0,
			"wall_front": ["window", "door", "window"],
			"wall_front2": ["shutters", "shutters", "shutters"],
			"wall_back": ["small", "round", "wall"],
			"lantern": {"cell": 1, "side": -1},
		}),
		house_on_street(dorf_spine[2], dorf_spine[3], 0.22, -1, 3, 1, "wood", "stone", {
			"roof": "gable", "dormer": [1], "chimney": 2,
			"wall_front": ["window", "door", "round"],
			"wall_back": ["small", "cross", "wall"],
			"lantern": {"cell": 1, "side": 1},
		}),
		house_on_street(dorf_spine[2], dorf_spine[3], 0.78, -1, 2, 0, "stone", "wood", {
			"roof": "high", "chimney": 1,
			"wall_front": ["door", "shutters"], "wall_back": ["horizontal", "small"],
		}),
		house_on_street(dorf_spine[3], dorf_spine[4], 0.5, 1, 3, 1, "wood", "wood", {
			"floors": 2, "roof": "gable", "dormer": [1],
			"wall_front": ["shutters", "door", "shutters"],
			"wall_front2": ["window", "round", "window"],
			"wall_back": ["small", "diagonal", "wall"],
			"chimney": 2,
		}),
	]

	# Erster Wert: Platzierungssperre, pauschal und großzügig ("hier darf keine Deko hin").
	# Zweiter Wert: Laufhindernis, GEMESSEN - siehe building_block_radius().
	# Teich und Gehege brauchen keine Messung, ihr Radius ist selbst schon das Bauwerk: Der
	# Sandstrand um den Teich ist begehbar, das Wasser beginnt bei POND_RADIUS; der Zaun des
	# Geheges steht auf PIG_PEN_RADIUS. Die +2.0 darüber sind reiner Platzierungspuffer.
	mark_occupied(shop_position, 6.0, building_block_radius(SHOP_SCALE))
	for house in house_data:
		mark_house_occupied(house)
	mark_occupied(POND_CENTER, POND_RADIUS + 2.0, POND_RADIUS)
	layout_pig_pen()

	# Die Einsiedlerhütte steht für sich, ohne Weg (die Tür zeigt Richtung Kartenmitte).
	hermit_house = make_house_data(HERMIT_HUT_POS, deg_to_rad(-45), 2, 0, "stone", "wood", {
		"roof": "high", "chimney": 1,
		"wall_front": ["door", "shutters"], "wall_back": ["round", "small"],
		"lantern": {"cell": 0, "side": 1},
	})
	mark_house_occupied(hermit_house)
	# Brunnenplatz und Karren (setup_village_details): vor Hügeln und Bäumen reservieren, damit dort
	# nichts wächst. Radius 6 m Platzierungssperre, der Brunnen samt Bänken (bis 3,3 m) ist Hindernis.
	var plaza_spine_mid = dorf_spine[2].lerp(dorf_spine[3], 0.5)
	village_plaza_pos = plaza_spine_mid + VILLAGE_PLAZA_OFFSET
	mark_occupied(village_plaza_pos, 6.0, 3.4)
	village_cart_pos = plaza_spine_mid + Vector3(6.5, 0, 3.7)
	mark_occupied(village_cart_pos, 3.5, 1.9)
	# Möblierung zuordnen: nach Reihenfolge, die Einsiedlerhütte steht am Ende der Liste
	for i in range(house_data.size()):
		house_data[i]["furniture"] = HOUSE_FURNITURE[i]
	hermit_house["furniture"] = HOUSE_FURNITURE[house_data.size()]

## Ein Haus an einer geraden Straße (Strecke a->b): foot ist der Punkt auf der Straßenmitte, vor
## dem die Tür liegt; side wählt die Straßenseite. Das Haus wird so verschoben, dass seine
## TÜRZELLE (door_cell) auf dem Fußpunkt steht, nicht die Hausmitte - sonst säße die Tür bei
## jedem Haus woanders und der Stichweg liefe schräg.
func house_on_street(a: Vector3, b: Vector3, t: float, side: int, w: int, door_cell: int,
		main_mat: String, accent_mat: String, style: Dictionary = {}) -> Dictionary:
	var dir = (b - a).normalized()
	var away = Vector3(-dir.z, 0, dir.x) * float(side)
	var foot = a.lerp(b, t)
	var front = -away
	var facing = atan2(front.x, front.z)
	var x_dir = Vector3(cos(facing), 0, -sin(facing))
	var door_x = (door_cell + 0.5 - w / 2.0) * HOUSE_CELL
	var half_depth = HOUSE_DEPTH_CELLS * HOUSE_CELL / 2.0
	var center = foot - front * (HOUSE_SETBACK + half_depth) - x_dir * door_x
	var data = make_house_data(center, facing, w, door_cell, main_mat, accent_mat, style)
	data["foot"] = foot
	return data

## Alles, was Bau, Sperrflächen, Stichweg und Begleittiere über ein Haus wissen müssen.
## facing: Gierwinkel, bei dem die Vorderseite (lokal +z, dort liegt die Tür) in Richtung
## (sin, cos) zeigt - dieselbe Konvention wie bei den Figuren.
func make_house_data(center: Vector3, facing: float, w: int, door_cell: int,
		main_mat: String, accent_mat: String, style: Dictionary = {}) -> Dictionary:
	var front = Vector3(sin(facing), 0, cos(facing))
	var x_dir = Vector3(cos(facing), 0, -sin(facing))
	var door_x = (door_cell + 0.5 - w / 2.0) * HOUSE_CELL
	var half_depth = HOUSE_DEPTH_CELLS * HOUSE_CELL / 2.0
	return {
		"pos": center, "facing": facing, "w": w, "door": door_cell,
		"main": main_mat, "accent": accent_mat, "front": front,
		"style": style,
		# Mitte der Türschwelle auf der Frontfläche, am Boden
		"door_front": center + front * half_depth + x_dir * door_x,
	}

## Mittelpunkte aller Zellen eines Hauses in Weltkoordinaten (Zellen liegen lokal auf
## x = (i + 0.5 - w/2) * Zelle, z = (j + 0.5 - Tiefe/2) * Zelle).
func house_cell_centers(house: Dictionary) -> Array:
	var cells = []
	for i in range(house.w):
		for j in range(HOUSE_DEPTH_CELLS):
			var local = Vector3((i + 0.5 - house.w / 2.0) * HOUSE_CELL, 0,
					(j + 0.5 - HOUSE_DEPTH_CELLS / 2.0) * HOUSE_CELL)
			cells.append(house.pos + local.rotated(Vector3.UP, house.facing))
	return cells

## Das Haus ist ein Rechteck, occupied_positions kennt nur Kreise: eine Kreis pro Zelle, mit
## der halben Diagonale der Zelle (Kreis um das Quadrat, nicht darin - sonst schnitte er die
## Ecken ab, siehe building_block_radius()) plus Körperbreite des Laufenden. Der
## Platzierungsradius ist dasselbe großzügig mit 2 m Puffer: Bäume, Hügel und Büsche sollen
## nicht an der Wand kleben. Das Türloch bleibt gesperrt - Passanten laufen nicht ins Haus.
func mark_house_occupied(house: Dictionary):
	var block = HOUSE_CELL * 0.7071 + WALKER_HALF_WIDTH
	for cell in house_cell_centers(house):
		mark_occupied(cell, HOUSE_CELL * 0.7071 + 2.0, block)

## Wie weit ein Tier oder Passant um dieses Bauwerk herumlaufen muss - GEMESSEN statt pauschal.
## Bis zum 2026-09-23 stand hier für jedes Haus dieselbe 6.0, die eigentlich die
## Platzierungssperre ist ("hier darf kein Baum stehen"). Die ist absichtlich großzügig und
## kennt die Größe des Hauses gar nicht.
##
## Gerechnet wird mit der halben DIAGONALE, nicht der halben Breite: Die Modelle sind
## quadratisch, ein Kreis mit der halben Breite würde die vier Ecken abschneiden und ließe
## jemanden durch die Hausecke laufen. Dazu WALKER_HALF_WIDTH, damit nicht die Nasenspitze in
## der Wand steckt, sondern der ganze Körper davor bleibt.
## Seit dem Dorfumbau nur noch für den Shop (Gerüstmodell); die Dorfhäuser rechnen zellenweise
## in mark_house_occupied().
func building_block_radius(hut_scale: float) -> float:
	return hut_scale * STRUCTURE_HALF_DIAGONAL + WALKER_HALF_WIDTH

## Zwei Radien, weil die Liste zwei Fragen beantwortet, die nur MEISTENS dieselbe Antwort haben:
## - radius:       Platzierungssperre, "hier darf keine Deko hin" (is_placement_free(),
##                 find_free_hill_spot()). Pauschal vergeben - jedes Haus bekommt 6.0,
##                 unabhängig von seiner tatsächlichen Größe.
## - block_radius: Laufhindernis, "hier darf niemand durchlaufen"
##                 (get_building_avoidance_push()). 0.0 heißt: begehbar.
## Ohne dritten Parameter gilt block_radius = radius, also genau das Verhalten von vorher.
##
## Warum das überhaupt getrennt ist (2026-09-23): Bis dahin war es EIN Wert für beides, und das
## hat an einem Tag zweimal zugeschlagen. Hügel stehen mit radius + 2.0 in der Liste, damit
## keine Bäume auf ihnen wachsen - seit get_building_avoidance_push() dieselbe Liste als
## Laufhindernis liest, lief die Katze im Playtest außen um den Hügel herum statt darüber,
## obwohl Hügel begehbar sind und eigene Kollision haben. Und ein Passant blieb vor dem Shop
## stehen, weil sein Wegziel 1,5 m INNERHALB des 6-m-Platzierungskreises lag.
func mark_occupied(pos: Vector3, radius: float, block_radius: float = -1.0):
	occupied_positions.append({
		"pos": pos,
		"radius": radius,
		"block_radius": radius if block_radius < 0.0 else block_radius,
	})

## Der Weg hat Vorrang (Nutzer-Feedback): hof_spine/dorf_spine sind feste, durchgehende
## Wegpunkte - die Häuser stehen seitlich davon (siehe setup_map_layout), nie auf der Strecke.
## Ein kleines Rondell umrundet den Marktstand, davon gehen Speichen ab - zum Hof, zum Dorf und
## zum See. Ein äußerer Ring verbindet Hof -> See -> Wald-Rand -> Fuchs/Wiesen-Ecke -> Dorf
## direkt miteinander. Die Einsiedlerhütte bleibt bewusst ohne Weganschluss. walking_routes
## sammelt jede einzelne Wegpunkt-Kette, damit NPCs exakt auf den sichtbaren Kacheln laufen.
func setup_paths():
	build_shop_roundabout()

	var to_hof = shop_position + Vector3(-1, 0, 1).normalized() * SHOP_ROUNDABOUT_RADIUS
	var to_dorf = shop_position + Vector3(-1, 0, -1).normalized() * SHOP_ROUNDABOUT_RADIUS
	var to_lake = shop_position + Vector3(0.9, 0, 0.4).normalized() * SHOP_ROUNDABOUT_RADIUS

	var fox_corner = Vector3(20, 0, -38)

	# Route 0 endet am Rondell (= Start der Dorf-Speiche, dort wechseln Passanten per
	# build_route_connections() weiter) statt am Süd-Punkt: die Gerade vom Ursprung dorthin
	# schnitt quer durch den Platz und lief frontal ins linke Fass (Playtest 2026-10-04).
	walking_routes.append(add_organic_path(Vector3.ZERO, to_dorf, 1))
	walking_routes.append(add_organic_path(to_hof, hof_spine[0], 4))
	walking_routes.append(add_organic_path(hof_spine[0], hof_spine[1], 2, 0.0))
	walking_routes.append(add_organic_path(to_dorf, dorf_spine[0], 4))
	walking_routes.append(add_organic_path(to_lake, LAKE_WAYPOINT, 3))

	# Dorfstraße - die 5 Wegpunkte, neben denen die Dorf-Häuser stehen
	for i in range(dorf_spine.size() - 1):
		walking_routes.append(add_organic_path(dorf_spine[i], dorf_spine[i + 1], 2, 0.0))

	# Äußerer Ring - läuft über zusätzliche Randpunkte nah am Zaun entlang statt schnurstracks
	# quer durchs Zentrum zu schneiden. Streift See, Wald-Rand und die neue Fuchs-/Wiesen-Ecke.
	var ring_stops = [
		hof_spine[1],
		Vector3(-6, 0, 44),
		Vector3(28, 0, 42),
		Vector3(42, 0, 18),
		LAKE_WAYPOINT,
		Vector3(40, 0, -18),
		fox_corner,
		dorf_spine[4],
	]
	for i in range(ring_stops.size() - 1):
		walking_routes.append(add_organic_path(ring_stops[i], ring_stops[i + 1], 3))

	# Rückweg vom Dorf zum Hof - schließt die große Schleife direkt, ohne Zwischenpunkt (ein
	# zusätzlicher Wegpunkt hier lag frühernah genug an einem Dorf-Haus, um ihm in die Quere
	# zu kommen)
	walking_routes.append(add_organic_path(dorf_spine[0], hof_spine[0], 3))

	# Stichwege: von der Straßenmitte bis kurz vor die Tür (Playtest 2026-10-04: "der Weg
	# führt auch nicht zu den Häusern"). Bewusst KEINE walking_routes - Passanten gehen nicht
	# in Sackgassen, die Wege sind Kulisse (und Müll-Ablageorte, siehe pick_random_litter_position).
	# Das Ende liegt 0,6 m VOR der Türschwelle: die Kachel (2 m) reicht so bis in die Türöffnung.
	for house in house_data:
		add_path_segment(house.foot, house.door_front + house.front * 0.6, HOUSE_STUB_TILE_SCALE)

	# Stichweg zum Brunnenplatz (setup_village_details): wie die Hauswege, keine Route
	add_path_segment(dorf_spine[2].lerp(dorf_spine[3], 0.5), village_plaza_pos + Vector3(0, 0, -1.9), HOUSE_STUB_TILE_SCALE)

	build_route_connections()

## Toleranz für build_route_connections(): geteilte Wegpunkte wie hof_spine[0] sind oben
## buchstäblich derselbe Vector3 (an zwei/drei Routen als from_pos/to_pos übergeben), ein
## exakter Vergleich würde also reichen. Etwas Spielraum schadet trotzdem nicht und fängt ab,
## falls Wegpunkte sich mal nur noch annähern statt identisch zu sein.
const ROUTE_CONNECTION_TOLERANCE = 0.5

## Ermittelt für jedes Streckenende, welche andere(n) Route(n) dort andocken - Grundlage für
## den Routenwechsel in update_walking_npcs() (Nutzer-Entscheidung 2026-09-22: Passanten sollen
## am Streckenende zufällig auf eine anschließende Route wechseln statt stur umzudrehen). Einmal
## nach dem Aufbau aller walking_routes berechnet, danach über die Laufzeit unverändert - die
## Wege selbst ändern sich nie.
func build_route_connections():
	route_connections.clear()
	for i in range(walking_routes.size()):
		route_connections.append({"start": [], "end": []})
	for i in range(walking_routes.size()):
		var route_a = walking_routes[i]
		if route_a.size() < 2:
			continue
		var ends_a = {"start": route_a[0], "end": route_a[route_a.size() - 1]}
		for end_a in ends_a:
			for j in range(walking_routes.size()):
				if j == i:
					continue
				var route_b = walking_routes[j]
				if route_b.size() < 2:
					continue
				var ends_b = {"start": route_b[0], "end": route_b[route_b.size() - 1]}
				for end_b in ends_b:
					if ends_a[end_a].distance_to(ends_b[end_b]) < ROUTE_CONNECTION_TOLERANCE:
						route_connections[i][end_a].append({"route": j, "end": end_b})

## Kleiner Rundweg um den Marktstand, an den die Speichen andocken - wie ein Kreisverkehr.
func build_shop_roundabout():
	var segments = 12
	for i in range(segments):
		var angle = (float(i) / segments) * TAU
		var next_angle = (float(i + 1) / segments) * TAU
		var p1 = shop_position + Vector3(cos(angle), 0, sin(angle)) * SHOP_ROUNDABOUT_RADIUS
		var p2 = shop_position + Vector3(cos(next_angle), 0, sin(next_angle)) * SHOP_ROUNDABOUT_RADIUS
		add_path_segment(p1, p2)

## Baut einen Weg aus mehreren leicht seitlich verschobenen Teilstücken - wirkt organischer
## als eine schnurgerade Linie, endet aber immer exakt am Ziel. Gibt die Wegpunkt-Kette
## zurück (inklusive Start- und Endpunkt), damit NPCs sie später ablaufen können.
## wobble_scale 0.0 macht die Strecke gerade - für die Dorfstraßen, an denen Häuser stehen.
func add_organic_path(from_pos: Vector3, to_pos: Vector3, legs: int, wobble_scale: float = 1.0) -> Array:
	var direction = to_pos - from_pos
	var side = Vector3(-direction.z, 0, direction.x).normalized()
	var max_wobble = min(direction.length() / (legs * 2.5), 5.0) * wobble_scale

	var waypoints = [from_pos]
	var previous = from_pos
	for i in range(1, legs + 1):
		var t = float(i) / legs
		var point = from_pos.lerp(to_pos, t)
		if i < legs:
			point += side * randf_range(-max_wobble, max_wobble)
		add_path_segment(previous, point)
		waypoints.append(point)
		previous = point
	return waypoints

## tile_scale: Stichwege zu den Haustüren sind schmaler als die Straße.
func add_path_segment(from_pos: Vector3, to_pos: Vector3, tile_scale: float = PATH_SCALE):
	path_segments.append({"from": from_pos, "to": to_pos})

	var length = from_pos.distance_to(to_pos)
	if length < 0.01:
		return
	var direction = (to_pos - from_pos).normalized()
	# Deutliche Überlappung statt Kante an Kante: das Dirt-Patch-Modell ist unregelmäßig
	# geformt, bei exaktem Kachelabstand blieben sichtbare Lücken/Risse zwischen den Stücken
	# (per Video-Feedback bestätigt). Zufällige Rotation zusätzlich, damit sich nicht überall
	# exakt dieselbe Kontur wiederholt.
	var step = tile_scale * 0.55
	var tile_count = max(1, int(ceil(length / step)))

	for i in range(tile_count):
		var tile = PATCH_DIRT_MODEL.instantiate()
		tile.scale = Vector3.ONE * tile_scale
		# Kacheln liegen fast plan auf dem Boden, damit man nicht gegen die Kante läuft.
		# Die winzige Höhenstreuung verhindert Z-Fighting an Wegkreuzungen.
		var height = PATH_SURFACE_HEIGHT + randf_range(0.0, 0.01) - PATH_TILE_THICKNESS * tile_scale
		tile.position = from_pos + direction * ((i + 0.5) * step) + Vector3(0, height, 0)
		tile.rotation.y = randf_range(0, TAU)
		add_child(tile)

## Kürzester Abstand eines Punktes zum gesamten Wegenetz.
func distance_to_path(pos: Vector3) -> float:
	var shortest = INF
	for segment in path_segments:
		var closest = Geometry3D.get_closest_point_to_segment(pos, segment.from, segment.to)
		shortest = min(shortest, pos.distance_to(closest))
	return shortest

## Platziert ein Modell auf dem Boden und erzeugt Kollision aus dem echten Mesh.
## y_offset_units wird in Modell-Einheiten angegeben (vor Skalierung) - zum Stapeln von Bauteilen
## oder zum Ausgleichen mittig zentrierter Modelle.
func spawn_model(model: PackedScene, ground_pos: Vector3, model_scale: float,
		y_rotation: float = 0.0, with_collision: bool = true, y_offset_units: float = 0.0) -> Node3D:
	var instance = model.instantiate()
	instance.scale = Vector3.ONE * model_scale
	instance.position = ground_pos + Vector3(0, y_offset_units * model_scale, 0)
	instance.rotation.y = y_rotation
	add_child(instance)

	if with_collision:
		for mesh_node in instance.find_children("*", "MeshInstance3D", true, false):
			mesh_node.create_trimesh_collision()

	return instance

## NPCs und Tiere waren bisher rein optisch - man konnte einfach durchlaufen. Ein Kind-
## StaticBody3D blockt den Spieler physisch, wandert dabei einfach mit der Eltern-Position mit
## (die Figuren werden ohnehin nur per position += bewegt, nicht per move_and_slide).
func add_capsule_collision(target: Node3D, radius: float, height: float):
	var body = StaticBody3D.new()
	var shape = CollisionShape3D.new()
	var capsule = CapsuleShape3D.new()
	capsule.radius = radius
	capsule.height = height
	shape.shape = capsule
	shape.position.y = height / 2.0
	body.add_child(shape)
	target.add_child(body)

func add_cylinder_collision(target: Node3D, radius: float, height: float):
	var body = StaticBody3D.new()
	var shape = CollisionShape3D.new()
	var cylinder = CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = height
	shape.shape = cylinder
	shape.position.y = height / 2.0
	body.add_child(shape)
	target.add_child(body)

func add_box_collision(target: Node3D, size: Vector3):
	var body = StaticBody3D.new()
	var shape = CollisionShape3D.new()
	var box = BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position.y = size.y / 2.0
	body.add_child(shape)
	target.add_child(body)

func setup_fence():
	var half = WORLD_SIZE / 2 + 3
	var fence_body = StaticBody3D.new()
	add_child(fence_body)

	# Vier gerade Seiten (Quadrat) - eindeutig ausgerichtet, keine Rotations-Verwirrung
	create_fence_wall(fence_body, Vector3(-half, 0, -half), Vector3(half, 0, -half))
	create_fence_wall(fence_body, Vector3(half, 0, -half), Vector3(half, 0, half))
	create_fence_wall(fence_body, Vector3(half, 0, half), Vector3(-half, 0, half))
	create_fence_wall(fence_body, Vector3(-half, 0, half), Vector3(-half, 0, -half))

## Eigener, einfacher Holzzaun statt des Kenney-Fence-Modells: das Modell hat pro Kachel fest
## eingebaute Doppel-Pfosten samt Verbindungsbogen, die sich beim Aneinanderreihen trotz
## mehrerer Anläufe (Rotation, Stauchung, exakte Breite) nie zu einer durchgehenden Linie fügen
## wollten - der Grund: jede Kachel enthält bereits ZWEI eigene Pfosten (einen an jedem Rand,
## X ≈ ∓0.31 bis ∓0.54 in Modell-Einheiten, direkt aus der GLB-Vertexgeometrie vermessen) samt
## einem Seil, das nur die beiden EIGENEN Pfosten verbindet. Bei voller Kachelbreite oder
## Stauchung/Streckung landen die Pfosten benachbarter Kacheln nebeneinander statt ineinander.
## FENCE_POST_MERGE_STEP ist genau der Versatz, bei dem sich der rechte Pfosten einer Kachel
## exakt mit dem linken Pfosten der nächsten deckt - dann ergibt sich die gewünschte Kette aus
## Pfosten-Seil-Pfosten-Seil, ohne Doppelpfosten oder Lücken.
## Die Kachelzahl pro Wand wird so gewählt, dass die Gesamtlänge (äußere Pfostenkante zu
## äußerer Pfostenkante) möglichst genau der Wandlänge entspricht, und der unvermeidliche
## kleine Rest wird symmetrisch auf beide Ecken verteilt statt einseitig überstehen zu lassen -
## vorher landete der erste Pfosten je nach Wandlänge mal zu weit vor, mal zu weit hinter der
## eigentlichen Ecke, weil die Formel die Pfostenbreite an den Enden gar nicht berücksichtigte.
func create_fence_wall(fence_body: Node3D, from_pos: Vector3, to_pos: Vector3):
	var wall_length = from_pos.distance_to(to_pos)
	var direction = (to_pos - from_pos).normalized()
	# Dreht die X-Achse des Zaunmodells auf die Laufrichtung der Wand
	var model_angle = atan2(-direction.z, direction.x)
	var placement_step = FENCE_POST_MERGE_STEP * FENCE_SCALE
	var post_half_span = FENCE_POST_HALF_WIDTH * FENCE_SCALE

	var raw_count = (wall_length - 2.0 * post_half_span) / placement_step + 1.0
	var segment_count = max(1, int(round(raw_count)))
	var total_span = (segment_count - 1) * placement_step + 2.0 * post_half_span
	var start_offset = (wall_length - total_span) / 2.0

	for i in range(segment_count):
		var offset_along_wall = start_offset + post_half_span + i * placement_step
		var segment_pos = from_pos + direction * offset_along_wall
		spawn_model(FENCE_MODEL, segment_pos, FENCE_SCALE, model_angle, false)

	# Unsichtbare Barriere statt Kollision pro Zaunteil - deutlich performanter
	var mid_pos = (from_pos + to_pos) / 2
	var wall_angle = atan2(to_pos.z - from_pos.z, to_pos.x - from_pos.x)
	var barrier = CollisionShape3D.new()
	var barrier_box = BoxShape3D.new()
	barrier_box.size = Vector3(wall_length, 8, 0.6)
	barrier.shape = barrier_box
	barrier.position = mid_pos + Vector3(0, 4, 0)
	barrier.rotation.y = wall_angle
	fence_body.add_child(barrier)

## Bäume wachsen in Gruppen statt gleichmäßig verteilt. Ein großer, dichter Wald bei
## FOREST_ZONE_CENTER dient den Rehen als Rückzugsort, kleinere Gruppen lockern den Rest auf.
## Die Wiese (MEADOW_ZONE) bleibt bewusst baumfrei, damit sie offen für die Hasen ist.
func setup_trees():
	# Der Wald - nochmal deutlich dichter als der letzte Anlauf (Feedback: "das ist für mich
	# kein Wald, das ist sehr wenig"). Mehr Versuche als Zielzahl, weil is_placement_free()
	# einen Teil wegen Wegabstand ablehnt.
	for i in range(70):
		var offset = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * FOREST_ZONE_RADIUS
		var pos = FOREST_ZONE_CENTER + offset
		if is_placement_free(pos, PATH_CLEARANCE) and pos.distance_to(FOREST_ZONE_CENTER) < FOREST_ZONE_RADIUS:
			create_tree(pos)

	# Kleinere Wäldchen zur Auflockerung, fernab von Wiese und Gehege - auch hier mehr Bäume
	# pro Gruppe und zwei zusätzliche Gruppen
	var grove_centers = [
		Vector3(-14, 0, -12), Vector3(-8, 0, 20), Vector3(-30, 0, 4), Vector3(10, 0, 10),
		Vector3(-46, 0, -6), Vector3(20, 0, 22),
	]
	for center in grove_centers:
		var tree_count = randi_range(9, 15)
		for i in range(tree_count):
			var offset = Vector3(randf_range(-9, 9), 0, randf_range(-9, 9))
			var pos = center + offset
			if not is_placement_free(pos, PATH_CLEARANCE):
				continue
			if pos.distance_to(MEADOW_ZONE_CENTER) < MEADOW_ZONE_RADIUS + 4.0:
				continue
			create_tree(pos)

	# Verstreute Einzelbäume als Auflockerung, ebenfalls fern der Wiese
	for i in range(14):
		var pos = random_world_position(10.0)
		if pos.distance_to(MEADOW_ZONE_CENTER) < MEADOW_ZONE_RADIUS + 4.0:
			continue
		if is_placement_free(pos, PATH_CLEARANCE + 2.0):
			create_tree(pos)

## Merkt sich jeden gepflanzten Baum mit ungefährem Kollisionsradius - fliehende Tiere (siehe
## get_tree_avoidance_push) nutzen diese Liste, um nicht blind hindurchzulaufen, da sie sich
## per position += bewegen und dabei keine Physik-Kollision auswerten.
func create_tree(pos: Vector3):
	# Breitere Streuung als vorher - echte Riesen neben kleineren Bäumen, wirkt natürlicher
	# als eine gleichmäßige Baumreihe
	var variance = randf_range(0.7, 1.6)
	tree_positions.append({"pos": pos, "radius": 1.3 * variance})
	if randf() > 0.5:
		spawn_model(TREE_MODEL, pos, TREE_SCALE * variance, randf_range(0, TAU))
	else:
		spawn_model(TREE_HIGH_MODEL, pos, TREE_HIGH_SCALE * variance, randf_range(0, TAU))

func setup_bushes():
	# Grasbüschel dicht an den Wegrändern und verstreut auf der Wiese. Etwas mehr seitlicher
	# Abstand als früher - seit die Wegkacheln dichter/überlappend gesetzt werden (siehe
	# add_path_segment), reicht der alte, knappere Abstand nicht mehr sicher aus und Büschel
	# landeten sichtbar auf den Kacheln statt daneben.
	for segment in path_segments:
		var length = segment.from.distance_to(segment.to)
		var direction = (segment.to - segment.from).normalized()
		var side = Vector3(-direction.z, 0, direction.x)
		var count = int(length / 7.0)
		for i in range(count):
			var along = randf() * length
			var lateral = (PATH_TILE_SIZE * 1.1 + randf_range(0.3, 1.6)) * (1.0 if randf() > 0.5 else -1.0)
			var bush_pos = segment.from + direction * along + side * lateral
			# Die Stichwege enden an Hauswänden - ein Büschel ohne Kollision ragte sonst durch die Wand
			if not is_inside_obstacle(bush_pos):
				create_bush(bush_pos)

	for i in range(25):
		var pos = random_world_position(6.0)
		if is_placement_free(pos, 3.0):
			create_bush(pos)

	# Die Wiese ist reine Weidelandschaft ohne Bäume - dafür besonders viele Grasbüschel,
	# damit sie nicht leer wirkt und sich spürbar von den baumfreien Flächen anderswo abhebt
	for i in range(30):
		var pos = random_point_in_circle(MEADOW_ZONE_CENTER, MEADOW_ZONE_RADIUS * 0.95)
		if is_placement_free(pos, 2.0):
			create_bush(pos)

	# "Verwunschen" (Nutzer, 2026-10-04): Büschel dicht an den Hauswänden, an den Seiten und
	# hinten. Die Vorderseite bleibt frei, dort liegt der Stichweg.
	for house in house_data + [hermit_house]:
		for attempt in range(6):
			var local = Vector3.ZERO
			var half_w = house.w * HOUSE_CELL / 2.0
			var half_d = HOUSE_DEPTH_CELLS * HOUSE_CELL / 2.0
			var reach = randf_range(0.9, 1.6)
			if randf() < 0.5:
				local = Vector3((half_w + reach) * (1.0 if randf() > 0.5 else -1.0), 0, randf_range(-half_d, half_d))
			else:
				local = Vector3(randf_range(-half_w, half_w), 0, -(half_d + reach))
			var pos = house.pos + local.rotated(Vector3.UP, house.facing)
			if distance_to_path(pos) > PATH_TILE_SIZE * 0.5 + 0.8 and not is_inside_obstacle(pos):
				create_bush(pos)

func create_bush(pos: Vector3):
	# Büsche ohne Kollision - man soll durchlaufen können
	spawn_model(PLANT_MODEL, pos, BUSH_SCALE * randf_range(0.8, 1.2), randf_range(0, TAU), false)

func random_world_position(margin: float) -> Vector3:
	var limit = WORLD_SIZE / 2 - margin
	return Vector3(randf_range(-limit, limit), 0, randf_range(-limit, limit))

## Prüft, ob eine Position weit genug von Wegen und bereits belegten Plätzen (Häuser, Teich,
## Gehege - jeweils mit eigenem Radius) entfernt ist.
func is_placement_free(pos: Vector3, path_clearance: float) -> bool:
	if distance_to_path(pos) < path_clearance:
		return false
	for occupied in occupied_positions:
		if pos.distance_to(occupied.pos) < occupied.radius:
			return false
	return true

# --- Dorfdetails aus dem Fantasy Town Kit --------------------------------------------------
# Nutzer 2026-10-06: "Ist schön, aber Details fehlen." Alles aus Kit-Modellen, nichts aus
# Grundkörpern. Maße GEMESSEN (Vertexdaten, Transformkette), Modellmaß -> Spielmaß:
# stall-bench 0,26 x 0,23 x 0,94 (Länge entlang z), hedge 0,25 x 0,25 x 1,0 (Streifen am +x-Rand),
# fountain-round-detail 2,0 x 0,48 x 2,0, cart-high 0,89 x 0,54 x 1,34 (Rad-Achse entlang x),
# lantern 0,22 x 1,56 x 0,22, rock-wide 1,09 x 1,02 x 1,57, stall-stool 0,26 x 0,23 x 0,26.
const VILLAGE_BENCH = preload(KIT_DIR + "stall-bench.glb")
const VILLAGE_STOOL = preload(KIT_DIR + "stall-stool.glb")
const VILLAGE_HEDGE = preload(KIT_DIR + "hedge.glb")
const VILLAGE_FOUNTAIN = preload(KIT_DIR + "fountain-round-detail.glb")
const VILLAGE_CART = preload(KIT_DIR + "cart-high.glb")
const VILLAGE_ROCK_WIDE = preload(KIT_DIR + "rock-wide.glb")
const VILLAGE_ROCK_SMALL = preload(KIT_DIR + "rock-small.glb")
# Häuser (Index in house_data) mit Bank an der Fassade, mit Seite (+1/-1 von der Tür aus)
const VILLAGE_BENCH_HOUSES = {0: 1.0, 3: 1.0, 4: -1.0}
# Häuser mit niedriger Hecke zu beiden Seiten des Stichwegs
const VILLAGE_HEDGE_HOUSES = [1, 2, 5, 6]
# Brunnenplatz: 4,4 m südlich der Mitte der Dorfstraße zwischen dorf_spine[2] und [3] (auf der
# Seite ohne Häuser), ein kurzer Stichweg führt hin. Der Karren steht daneben am Straßenrand.
const VILLAGE_PLAZA_OFFSET = Vector3(0, 0, 4.4)
const VILLAGE_FOUNTAIN_SCALE = 1.5
var village_plaza_pos = Vector3.ZERO
var village_cart_pos = Vector3.ZERO

## Stellt ein Kit-Modell als Dekoration auf den Boden: Grundfläche mittig auf pos, Unterkante auf
## dem Gelände, gedreht um yaw. solid: "" ohne Kollision, "box" mit Quader, "cylinder" mit
## Zylinder (jeweils aus der gemessenen Bounding-Box, damit die Kollision zum Modell passt).
func add_village_prop(model: PackedScene, pos: Vector3, prop_scale: Vector3, yaw: float,
		solid: String = "") -> Node3D:
	var piece = model.instantiate()
	var bb = node_mesh_aabb(piece)
	var size = bb.size * prop_scale
	piece.scale = prop_scale
	piece.position = -Vector3((bb.position.x + bb.size.x / 2.0) * prop_scale.x, bb.position.y * prop_scale.y,
			(bb.position.z + bb.size.z / 2.0) * prop_scale.z)
	var pivot = Node3D.new()
	pivot.position = Vector3(pos.x, get_hill_height_at(pos), pos.z)
	pivot.rotation.y = yaw
	add_child(pivot)
	pivot.add_child(piece)
	if solid != "":
		var body = StaticBody3D.new()
		var shape = CollisionShape3D.new()
		if solid == "cylinder":
			var cyl = CylinderShape3D.new()
			cyl.radius = max(size.x, size.z) / 2.0 * 0.95
			cyl.height = size.y
			shape.shape = cyl
		else:
			var box = BoxShape3D.new()
			box.size = size
			shape.shape = box
		shape.position = Vector3(0, size.y / 2.0, 0)
		body.add_child(shape)
		pivot.add_child(body)
	return pivot

## Punkt in Hauskoordinaten (x entlang der Front, z nach vorn) in Weltkoordinaten.
func house_local_to_world(house: Dictionary, local: Vector3) -> Vector3:
	return house.pos + local.rotated(Vector3.UP, house.facing)

## Frei für ein Dekostück am Weg: nicht auf Weg oder Rand, nicht in Hindernissen (Bäume, Häuser,
## Teich), nicht an einem Hügel und nicht im Platz um den Shop.
func village_spot_free(pos: Vector3, path_clear: float) -> bool:
	if distance_to_path(pos) < path_clear:
		return false
	if is_inside_obstacle(pos) or is_in_shop_zone(pos):
		return false
	return get_hill_height_at(pos) < 0.02

func setup_village_details():
	# Laternen entlang der beiden geraden Straßen, abwechselnd links und rechts, 2,1 m neben der
	# Mitte (Wegkachel 3 m breit, Rand bei 1,5). Maßstab wie die Fassadenlaternen (0,45 Zellen
	# = 1,8 m). Feste Abstände statt Würfeln, damit das Dorf bei jedem Start gleich aussieht.
	var lantern_scale = 0.45 * HOUSE_CELL
	for spine in [hof_spine, dorf_spine]:
		var index = 0
		for s in range(spine.size() - 1):
			var a: Vector3 = spine[s]
			var b: Vector3 = spine[s + 1]
			var length = a.distance_to(b)
			var dir = (b - a).normalized()
			var normal = Vector3(-dir.z, 0, dir.x)
			var d = 3.5
			while d < length - 2.0:
				var side = 1.0 if index % 2 == 0 else -1.0
				index += 1
				var pos = a + dir * d + normal * side * 2.1
				# 1,9 m: weiter als die halbe Stichwegbreite (1,0) plus Rand, die Laterne soll
				# neben dem Weg stehen, nicht darauf
				if village_spot_free(pos, 1.9):
					var street_lantern = add_village_prop(HOUSE_LANTERN, pos, Vector3.ONE * lantern_scale, 0.0, "cylinder")
					add_lantern_light(street_lantern, Vector3(0, 1.5, 0))
					mark_occupied(pos, 0.6, 0.45)
				d += 8.0

	# Bänke an der Fassade: neben der Tür, in der Nachbarzelle, mit 0,75 m Luft zur Wand (die
	# Läden stehen 0,2 m ab). Länge 1,9 m entlang der Wand; der Stichweg (1 m Halbbreite) bleibt
	# frei, weil die Bank erst 1,47 m neben der Türmitte beginnt.
	for index in VILLAGE_BENCH_HOUSES:
		var house = house_data[index]
		var door_x = (house.door + 0.5 - house.w / 2.0) * HOUSE_CELL
		var local = Vector3(door_x + VILLAGE_BENCH_HOUSES[index] * HOUSE_CELL, 0,
				HOUSE_DEPTH_CELLS * HOUSE_CELL / 2.0 + 0.75)
		add_village_prop(VILLAGE_BENCH, house_local_to_world(house, local),
				Vector3.ONE * 2.0, house.facing + PI / 2.0, "box")

	# Vorgärten: niedrige Hecken (0,43 m breit, 0,6 hoch, 1,7 lang) beidseits des Stichwegs, von
	# 0,4 m vor der Wand bis 1,7 m vor die Straßenmitte - nicht auf den Weg.
	for index in VILLAGE_HEDGE_HOUSES:
		var house = house_data[index]
		var door_x = (house.door + 0.5 - house.w / 2.0) * HOUSE_CELL
		for side in [-1.0, 1.0]:
			var local = Vector3(door_x + side * 1.5, 0, HOUSE_DEPTH_CELLS * HOUSE_CELL / 2.0 + 0.4 + 0.85)
			add_village_prop(VILLAGE_HEDGE, house_local_to_world(house, local),
					Vector3(1.7, 2.4, 1.7), house.facing, "box")

	# Brunnenplatz am Dorf: Brunnen (3 m Durchmesser, 0,72 hoch), zwei Bänke seitlich mit Blick
	# zum Brunnen, zwei Laternen am Wegansatz. Der Platz wurde in setup_map_layout reserviert.
	var plaza = village_plaza_pos
	add_village_prop(VILLAGE_FOUNTAIN, plaza, Vector3.ONE * VILLAGE_FOUNTAIN_SCALE, 0.0, "cylinder")
	for side in [-1.0, 1.0]:
		add_village_prop(VILLAGE_BENCH, plaza + Vector3(side * 2.9, 0, 0), Vector3.ONE * 2.0, 0.0, "box")
		var plaza_lantern = add_village_prop(HOUSE_LANTERN, plaza + Vector3(side * 1.7, 0, -2.4),
				Vector3.ONE * lantern_scale, 0.0, "cylinder")
		add_lantern_light(plaza_lantern, Vector3(0, 1.5, 0))
	# Karren mit Heu am Straßenrand neben dem Platz, quer zur Straße
	add_village_prop(VILLAGE_CART, village_cart_pos, Vector3.ONE * 2.0, PI / 2.0 + 0.2, "box")

	# Einsiedlerhütte: Felsen am Rand und ein Hocker neben der Tür - die Hütte soll abgelegen
	# und gewachsen wirken, nicht gepflegt. Prüfung wie bei den Laternen, weil dort Bäume stehen
	# können (der Platz um die Hütte ist nicht reserviert).
	var hermit = hermit_house
	var rock_spots = [
		[Vector3(4.6, 0, -0.6), VILLAGE_ROCK_WIDE, 0.9, 0.3],
		[Vector3(-4.2, 0, -2.2), VILLAGE_ROCK_SMALL, 0.8, 1.9],
		[Vector3(3.9, 0, 3.6), VILLAGE_ROCK_SMALL, 0.55, 0.7],
	]
	for spot in rock_spots:
		var pos = house_local_to_world(hermit, spot[0])
		if village_spot_free(pos, 0.0):
			add_village_prop(spot[1], pos, Vector3.ONE * spot[2], spot[3], "box")
	var stool_pos = house_local_to_world(hermit, Vector3(-3.1, 0, 3.0))
	if village_spot_free(stool_pos, 0.0):
		add_village_prop(VILLAGE_STOOL, stool_pos, Vector3.ONE * 2.0, hermit.facing + 0.5)

## Die Dorfhäuser, jeweils dort wo setup_map_layout() sie festgelegt hat.
func setup_houses():
	for house in house_data:
		build_house(house)

## Baut ein Haus aus Kit-Modulen: Wände ringsum, ein oder zwei Geschosse, Dach, Bretterboden und
## Zierde (Kamin, Laterne, Banner), je nach Zuschnitt in house.style (siehe setup_map_layout).
## Alles hängt an einem eigenen Node3D mit der Haus-Drehung, damit die Teile in lokalen
## Zellkoordinaten sitzen (x entlang der Front, z = Tiefe, Front = +z) und nicht jedes einzeln
## gedreht werden muss. Zellen: i = 0...w-1 entlang der Front, j = 0 hinten, j = 1 vorn. Bei
## Tiefe 2 ist JEDE Zelle eine Randzelle.
##
## Obergeschoss: gleiche Wandteile, eine Zelle (= Geschoss, GEMESSEN 1,0 hoch) darüber, ohne
## Kollision - dort kommt niemand hin, und die Kollision des Erdgeschosses reicht bis 2,6 m.
## Zwischen den Geschossen liegt eine geschlossene Decke, damit man von unten durch ein
## Fenster nicht in das offene Dachgeschoss schaut. Innen begehbar ist es nicht (keine Treppe).
func build_house(house: Dictionary):
	# Eigene Layer für dieses Haus (Begründung bei house_light_bit); es gibt 20 Layer, bei 8 Häusern
	# bleibt reichlich übrig
	house_light_bit = 1 << (HOUSE_LIGHT_FIRST_LAYER - 1 + houses_built)
	houses_built += 1
	var root = Node3D.new()
	root.position = house.pos
	root.rotation.y = house.facing
	add_child(root)
	var w: int = house.w
	var s = HOUSE_CELL
	var floors: int = house.style.get("floors", 1)

	for i in range(w):
		for j in range(HOUSE_DEPTH_CELLS):
			var center = Vector3((i + 0.5 - w / 2.0) * s, 0, (j + 0.5 - HOUSE_DEPTH_CELLS / 2.0) * s)
			# Die Außenrichtungen dieser Zelle: Front/Rück je nach Reihe, Seiten an den Enden
			var edges = []
			if j == HOUSE_DEPTH_CELLS - 1: edges.append("front")
			if j == 0: edges.append("back")
			if i == 0: edges.append("left")
			if i == w - 1: edges.append("right")
			for level in range(floors):
				build_house_cell(root, house, i, j, center + Vector3(0, level * s, 0), edges, level)
			build_house_floor(root, w, i, j, center)

	build_house_interior(root, w, floors)
	for item in house.get("furniture", []):
		add_house_furniture(root, item, w)
	# Innenlicht: siehe add_house_lamp_light() - das Licht hängt an den Lampenmodellen in der
	# Möblierung (HOUSE_FURNITURE, "lampTable"/"lampFloor"), nicht mehr frei im Raum.
	build_house_roof(root, house)
	build_house_extras(root, house)

## Innenraum: hohl und begehbar statt des früheren dunklen Kerns. Nutzer 2026-10-06: "Jetzt ist
## eine schwarze Wand mitten in den Häusern? Warum? Ich will die ja eventuell auch von innen
## nutzen, da können eventuell ja auch Treppen und so rein." Der Kern (Commit 301ca53) war die
## Antwort auf "man sieht durch das Haus durch" und hat dafür den halben Raum zugemauert.
## Jetzt bleiben Wände, Fenster und Türloch offen; gegenüberliegende Fenster dürfen Durchblick
## geben, das ist bei einem echten Raum so. Der Raum bekommt:
## - Unterboden und Zwischendecken aus floorFull.glb (Furniture Kit) statt aus Quadern: eine
##   geschlossene Platte füllt die Fugen der Bretter (siehe build_house_floor) und deckt bei
##   Zweistöckern das Obergeschoss von unten ab.
## - Möbel aus dem Furniture Kit (add_house_furniture), je Haus von Hand gelegt.
## Die Kit-Materialien sind alle doppelseitig (GEMESSEN: cull_mode DISABLED), Wandinnenseiten
## und das Dach von unten sind also sichtbar - kein Ersatz nötig. Die Platte endet mitten in der
## Wandstärke (0,05 Zellen hinter der Innenfläche), damit ihre Kanten weder an der Außenfläche
## flackern noch als Spalt zur Wand stehen.
## Für später (Treppe): stairsOpen.glb (Furniture Kit, 1,82 x 1,34 x 0,79 im Modellmaß) oder
## stairs-wood.glb (Fantasy Kit) an eine Seitenwand; die Zwischendecke bräuchte dort ein Loch
## (zwei Platten statt einer) und das Obergeschoss Kollision.
func build_house_interior(root: Node3D, w: int, floors: int):
	var s = HOUSE_CELL
	var half_w = w * s / 2.0 - 0.05 * s
	var half_d = HOUSE_DEPTH_CELLS * s / 2.0 - 0.05 * s
	for level in range(floors):
		# Ebene 0: Unterboden mit Oberkante +2,5 cm; höhere Ebenen: dieselbe Platte als
		# Zwischendecke und Boden des Obergeschosses, mittig auf Geschosshöhe
		add_house_slab(root, Vector3(0, level * s, 0), Vector2(half_w * 2.0, half_d * 2.0))
		if level == floors - 1:
			# Decke unter dem Dach. Nutzer 2026-10-14: "Die Decken, da sind tatsächlich Schlitze
			# drin in den Mitten immer." Das war die Dachunterseite: Die beiden Dachhälften
			# stoßen am First in der Hausmitte aneinander und lassen von innen einen Spalt (und
			# das offene Dachgeschoss) sehen. Eine Platte knapp unter der Wandoberkante schließt
			# das Geschoss oben ab; die Dachhälften bleiben unverändert.
			add_house_slab(root, Vector3(0, (level + 1) * s - 0.03, 0), Vector2(half_w * 2.0, half_d * 2.0))
		if level > 0:
			for i in range(w):
				for j in range(HOUSE_DEPTH_CELLS):
					var center = Vector3((i + 0.5 - w / 2.0) * s, level * s,
							(j + 0.5 - HOUSE_DEPTH_CELLS / 2.0) * s)
					build_house_floor(root, w, i, j, center)

## Eine geschlossene Platte aus floorFull.glb (1 x 0,05 x 1 im Modell, Ursprung an der Ecke,
## GEMESSEN): in der Fläche auf size gestreckt, die Dicke bleibt 0,05 m. center ist die Mitte
## der Platte, auch in der Höhe.
func add_house_slab(root: Node3D, center: Vector3, size: Vector2):
	var slab = HOUSE_SLAB.instantiate()
	slab.scale = Vector3(size.x, 1.0, size.y)
	# Das Modell liegt bei x 0...1 und z -1...0: auf die Mitte schieben
	slab.position = center + Vector3(-size.x / 2.0, -0.025, size.y / 2.0)
	root.add_child(slab)
	add_to_house_light_layer(slab)

## Bounding-Box aller Meshes eines Knotens in dessen lokalem Raum, Transformkette
## mitgerechnet (die Kit-Modelle haben ihre Teile in Unterknoten).
func node_mesh_aabb(node: Node3D) -> AABB:
	var box = AABB()
	var first = true
	for mesh_node in node.find_children("*", "MeshInstance3D", true, false):
		var t = Transform3D.IDENTITY
		var cur: Node = mesh_node
		while cur != null and cur != node:
			t = cur.transform * t
			cur = cur.get_parent()
		var bb = t * mesh_node.get_aabb()
		box = bb if first else box.merge(bb)
		first = false
	return box

## Stellt ein Möbelstück in den Raum. Die Furniture-Kit-Modelle haben den Ursprung an einer
## Ecke der Grundfläche (GEMESSEN, z. B. Stuhl x 0...0,2 / z -0,2...0), deshalb wird die
## Bounding-Box zur Laufzeit gemessen und das Stück mit der Mitte seiner Grundfläche auf einen
## Pivot gesetzt, Unterkante auf y = 0. Modellvorderseite ist +z, Rückseite -z (an Bettköpfen,
## Stuhllehnen und Regalrücken zu sehen).
## item: {m: Modellname, wall: "back"|"front"|"left"|"right", a: Lage entlang der Wand in m ab
## Raummitte} für Stücke an der Wand (Rücken zur Wand, Blick in den Raum), oder
## {m, x, z, yaw} für freistehende Stücke (yaw in Grad). Optional y (Höhe über dem Boden, für
## Dinge auf einem Tisch) und level (Geschoss, Standard 0).
func add_house_furniture(root: Node3D, item: Dictionary, w: int):
	var def: Array = FURNITURE[item.m]
	var piece = def[0].instantiate()
	var bb = node_mesh_aabb(piece)
	var k = FURNITURE_SCALE * FURNITURE_SCALE_FACTOR.get(item.m, 1.0)
	var size = bb.size * k
	piece.scale = Vector3.ONE * k
	piece.position = -Vector3(bb.position.x + bb.size.x / 2.0, bb.position.y,
			bb.position.z + bb.size.z / 2.0) * k
	var hx = w * HOUSE_CELL / 2.0 - 0.1 * HOUSE_CELL
	var hz = HOUSE_DEPTH_CELLS * HOUSE_CELL / 2.0 - 0.1 * HOUSE_CELL
	var gap = 0.03
	var pos = Vector3.ZERO
	var yaw = 0.0
	match item.get("wall", ""):
		"back":
			pos = Vector3(item.a, 0, -hz + size.z / 2.0 + gap)
		"front":
			pos = Vector3(item.a, 0, hz - size.z / 2.0 - gap)
			yaw = 180.0
		"left":
			pos = Vector3(-hx + size.z / 2.0 + gap, 0, item.a)
			yaw = 90.0
		"right":
			pos = Vector3(hx - size.z / 2.0 - gap, 0, item.a)
			yaw = -90.0
		_:
			pos = Vector3(item.x, 0, item.z)
			yaw = item.get("yaw", 0.0)
	# Boden: Oberkante der höchsten Bretter (PATH_SURFACE_HEIGHT), je Geschoss eine Zelle höher
	pos.y = item.get("level", 0) * HOUSE_CELL + PATH_SURFACE_HEIGHT + item.get("y", 0.0)
	var pivot = Node3D.new()
	pivot.position = pos
	pivot.rotation.y = deg_to_rad(yaw)
	root.add_child(pivot)
	pivot.add_child(piece)
	add_to_house_light_layer(piece)
	if String(item.m).begins_with("lamp"):
		add_house_lamp_light(pivot, piece, w)
	# Kollision nur für große Stücke, nur im Erdgeschoss (oben kommt niemand hin), nicht für
	# Dinge auf einem Tisch
	if def[1] and item.get("level", 0) == 0 and not item.has("y"):
		var body = StaticBody3D.new()
		var shape = CollisionShape3D.new()
		var box = BoxShape3D.new()
		box.size = size
		shape.shape = box
		shape.position = Vector3(0, size.y / 2.0, 0)
		body.add_child(shape)
		pivot.add_child(body)

## Setzt die Layer des Hauses zusätzlich zu Layer 1 auf alle Meshes des Knotens (Wände, Böden,
## Platten, Möbel - alles, was die Lampe beleuchten soll). Gelände, Dach und Zierde bleiben auf
## Layer 1 und sind damit für die Lampe unsichtbar (siehe add_house_lamp_light).
func add_to_house_light_layer(node: Node):
	for mesh_node in node.find_children("*", "MeshInstance3D", true, false):
		mesh_node.layers |= house_light_bit

## Innenlicht: Im Haus kommt nur Umgebungslicht an (Dach und Wände halten die Sonne ab), mit dem
## kühlen Ambient-Blau wirken Möbel und Wände grau. Eine warme Lampe ohne Schatten (billig) je
## Lampenmodell. Farbe und Helligkeit stammen aus dem früheren freien Raumlicht, das dem Nutzer
## gefiel (2026-10-14). Die Reichweite endet knapp hinter der Wand; weil die Lampe nicht mehr in
## der Raummitte steht, kommt ein Teil ihres Abstands dazu.
##
## Lichtleck (Nutzer 2026-10-14: "Das Licht leckt leider auch nach draußen"): Ohne Schatten
## beleuchtet eine Omni-Lampe alles in Reichweite, auch den Rasen vor dem Haus (mit dunklem
## Test-Ambient als warmer Fleck an den Wänden zu sehen) und die Nachbarhäuser. Die Reichweite
## allein hilft nicht: Eine Lampe an der Rückwand braucht bis zur Vorderwand fast die ganze
## Hausbreite. Deshalb light_cull_mask: Die Lampe beleuchtet nur Layer 2 (der eigene Charakter,
## sonst stünde der Spieler im hellen Raum unbeleuchtet da) und die Layer ihres Hauses -
## Wände, Böden, Möbel (add_to_house_light_layer). Gelände, Dach und Nachbarhäuser liegen auf
## anderen Layern. Schatten wären die physikalische Lösung, kosten aber je Lampe eine Tiefenkarte.
##
## Schirm und Lichtquelle (Nutzer, zweiter Durchgang 2026-10-14: "das Licht kommt oben und unten
## raus, und der Schirm ist nicht wirklich erleuchtet, aber das Licht geht durch den Schirm
## durch"). Ursachen: (1) Die Lichtquelle saß bei 90 % der Modellhöhe, also am oberen Schirmrand
## statt in seiner Mitte. (2) Das Schirmmaterial "lamp" ist ein gewöhnliches graues Material,
## das von innen beleuchtet wird: Die Außenseite des Schirms liegt vom Licht abgewandt und bleibt
## dunkel, obwohl das Licht ohne Schatten ungehindert hindurchgeht. Jetzt sitzt das Licht in der
## GEMESSENEN Mitte der "lamp"-Flächen des Modells (Tischlampe Schirm 0,14...0,29, Stehlampe
## 0,14...0,86), und der Schirm bekommt ein eigenes, warm leuchtendes Material - ein Schirm, der
## selbst leuchtet, darf das Licht auch durchlassen. Beim Ausschalten (set_lamp_on) erlischt
## beides. Das Material wird je Lampe kopiert, damit nicht alle Lampen gemeinsam schalten.
## Lichtfleck an der Wand (Nutzer: "übelster Lichtfleck"): Die Nachttischlampe steht 0,15 m vor
## der Rückwand. Eine Lichtquelle so nah an einer Fläche erzeugt dort einen kleinen sehr hellen
## Fleck mit steilem Abfall. Dagegen: die Lichtquelle sitzt 0,3 m vor dem Schirm (LAMP_LIGHT_FORWARD, die Lampen stehen
## alle mit dem Rücken an der Wand, +z des Pivots zeigt in den Raum), der Abfall ist flacher
## (omni_attenuation) bei geringerer Energie, damit die mittlere Raumhelligkeit gleich bleibt
## (Nutzer: "drinnen so hell wie vorher, passt"), und es gibt kein Glanzlicht (light_specular).
func add_house_lamp_light(lamp_node: Node3D, piece: Node3D, w: int):
	var shade_center = Vector3.ZERO
	var glow_materials = []
	var shade_box = AABB()
	var first = true
	for mesh_node in piece.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = mesh_node.mesh
		for s in range(mesh.get_surface_count()):
			var mat = mesh.surface_get_material(s)
			if mat == null or mat.resource_name != "lamp":
				continue
			# Schirm: Eckpunkte über die Transformkette in den Raum des Lampenpivots rechnen
			var t = Transform3D.IDENTITY
			var cur: Node = mesh_node
			while cur != null and cur != lamp_node:
				t = cur.transform * t
				cur = cur.get_parent()
			for p in mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var q = t * p
				shade_box = AABB(q, Vector3.ZERO) if first else shade_box.expand(q)
				first = false
			var glow = mat.duplicate()
			glow.emission_enabled = true
			glow.emission = LAMP_GLOW_COLOR
			glow.emission_energy_multiplier = LAMP_GLOW_ENERGY
			mesh_node.set_surface_override_material(s, glow)
			glow_materials.append(glow)
	shade_center = shade_box.get_center()
	var light = OmniLight3D.new()
	light.position = shade_center + Vector3(0, 0, LAMP_LIGHT_FORWARD)
	light.light_color = Color(1.0, 0.82, 0.58)
	light.light_energy = LAMP_LIGHT_ENERGY
	light.omni_range = w * HOUSE_CELL / 2.0 + 0.6 + absf(lamp_node.position.x) * 0.5
	light.omni_attenuation = LAMP_LIGHT_ATTENUATION
	light.light_specular = 0.0
	light.light_cull_mask = 2 | house_light_bit
	light.set_meta("glow_materials", glow_materials)
	register_village_light(light, "indoor")
	lamp_node.add_child(light)

## Alle Lichter im Dorf (Hauslampen, Straßenlaternen) hängen in der Gruppe "village_lights" und
## tragen in der Meta "kind" ihre Art ("indoor" / "street"). Ein späterer Tag-Nacht-Rhythmus
## schaltet sie über set_village_lights(); den Rhythmus selbst gibt es noch nicht.
func register_village_light(light: Light3D, kind: String):
	light.add_to_group("village_lights")
	light.set_meta("kind", kind)

## Schaltet alle Dorflichter einer Art ein oder aus. kind "" = alle. Gruppen- und Handschalter
## (F an der Lampe, siehe handle_interaction) sind absichtlich gleichrangig: Wer zuletzt schaltet,
## gewinnt. Ein Tag-Nacht-Rhythmus schaltet also auch eine von Hand ausgeknipste Lampe wieder an.
## Das ist das Einfachere - ein "Spieler hat aus"-Merker bräuchte eine Regel, wann er verfällt.
func set_village_lights(on: bool, kind: String = ""):
	for light in get_tree().get_nodes_in_group("village_lights"):
		if kind == "" or light.get_meta("kind", "") == kind:
			set_lamp_on(light, on)

## Eine Lampe ein- oder ausschalten: Licht und, falls vorhanden, das Leuchten des Schirms.
func set_lamp_on(light: Light3D, on: bool):
	light.visible = on
	for glow in light.get_meta("glow_materials", []):
		glow.emission_enabled = on

## Nächste Hauslampe, die der Spieler ansehen, erreichen und "sehen" kann (F zum Schalten).
## Nur Lampen im Haus (kind "indoor"). Gleiche Regeln wie beim Aufheben (Blickkegel, Reichweite)
## plus: Höhenunterschied unter 2 m (die Lampen im Obergeschoss liegen 2,6 m höher und sind nicht
## erreichbar) und freie Sicht per Strahl - sonst ließe sich die Nachttischlampe von außen durch
## die Rückwand schalten (sie steht 0,15 m dahinter).
func find_nearby_lamp():
	if player == null:
		return null
	var closest = null
	var closest_dist = LAMP_SWITCH_RANGE
	var eye = player.global_position + Vector3(0, 1.0, 0)
	for light in get_tree().get_nodes_in_group("village_lights"):
		if not is_instance_valid(light) or light.get_meta("kind", "") != "indoor":
			continue
		var pos: Vector3 = light.global_position
		if absf(pos.y - player.global_position.y) > 2.0:
			continue
		var dist = Vector2(pos.x - player.global_position.x, pos.z - player.global_position.z).length()
		if dist > closest_dist or not player_is_looking_at(pos):
			continue
		var query = PhysicsRayQueryParameters3D.create(eye, pos)
		query.exclude = [player.get_rid()]
		if not get_world_3d().direct_space_state.intersect_ray(query).is_empty():
			continue
		closest = light
		closest_dist = dist
	return closest

## Straßenlaternen-Licht: nur VORBEREITET, standardmäßig aus (visible = false), bis es einen
## Tag-Nacht-Rhythmus gibt, der set_village_lights(true, "street") ruft. parent ist das Laternen-
## Modell (Pivot) oder, bei den Fassadenlaternen, das Haus.
func add_lantern_light(parent: Node3D, local_pos: Vector3):
	var light = OmniLight3D.new()
	light.position = local_pos
	light.light_color = Color(1.0, 0.8, 0.5)
	light.light_energy = 1.2
	light.omni_range = 6.0
	light.omni_attenuation = 1.2
	light.visible = false
	register_village_light(light, "street")
	parent.add_child(light)

## Bretterboden einer Zelle. Ursache für "durch die Bodendielen sieht man das Gras" (Nutzer
## 2026-10-04, spät): planks.glb ist KEINE Platte, sondern einzelne Bretter (GEMESSEN: Oberseiten
## auf 0,06 / 0,03 / 0,0 über dem Modellursprung, dazwischen Fugen). Das Modell wird nur in der
## Fläche skaliert (Dicke bleibt 1:1, höchstes Brett +3 cm wie die Wegkacheln); die Fugen füllt
## die durchgehende Platte aus build_house_interior().
## Nachtrag 2026-10-06 ("Dielen außen unter den Wänden sichtbar"): Das Brett ragte bis zum
## Zellrand, also bündig mit der Wandaußenfläche, und stand dort 3 cm über dem Gras. An den
## Außenkanten endet es jetzt an der Wandinnenfläche (0,1 Zellen vom Rand); zwischen zwei Zellen
## bleibt es bis zum Rand, damit die Bretter ohne Lücke aneinanderstoßen.
func build_house_floor(root: Node3D, w: int, i: int, j: int, center: Vector3):
	var s = HOUSE_CELL
	var lo_x = -0.5 + (0.1 if i == 0 else 0.0)
	var hi_x = 0.5 - (0.1 if i == w - 1 else 0.0)
	var lo_z = -0.5 + (0.1 if j == 0 else 0.0)
	var hi_z = 0.5 - (0.1 if j == HOUSE_DEPTH_CELLS - 1 else 0.0)
	var mid = Vector3((lo_x + hi_x) / 2.0, 0, (lo_z + hi_z) / 2.0) * s
	var planks = add_house_piece(root, HOUSE_FLOOR,
			center + mid + Vector3(0, PATH_SURFACE_HEIGHT - HOUSE_FLOOR_THICKNESS, 0), 0.0, false)
	planks.scale = Vector3((hi_x - lo_x) * s, 1.0, (hi_z - lo_z) * s)
	add_to_house_light_layer(planks)

## Gierwinkel eines Wandteils, dessen +x-Seite (die Außenseite) in die Hausrichtung zeigt.
## Hausrichtungen: rechts = +x, vorn = +z, links = -x, hinten = -z. Herleitung: Drehung um Y
## mit dem Winkel a schickt lokal +x nach (cos a, 0, -sin a).
func house_edge_yaw(edge: String) -> float:
	match edge:
		"right": return 0.0
		"front": return deg_to_rad(-90)
		"left": return deg_to_rad(180)
		_: return deg_to_rad(90)

## Name des Wandteils an einer Kante: "wall", "window" (Glas), "round", "shutters", "small",
## "cross", "horizontal", "diagonal", "door" oder "banner_red"/"banner_green" (glatte Wand mit
## Banner davor). Quelle sind die Listen im Zuschnitt des Hauses; fehlt ein Eintrag, ist es eine
## glatte Wand. Im Obergeschoss gibt es keine Tür - dort wird sie zum Fenster.
func house_wall_spec(house: Dictionary, edge: String, i: int, j: int, level: int) -> String:
	var style: Dictionary = house.style
	var spec = "wall"
	match edge:
		"front", "back":
			var key = "wall_" + edge
			if level > 0 and style.has(key + "2"):
				key += "2"
			var list: Array = style.get(key, [])
			if i < list.size():
				spec = list[i]
		"left":
			if j == 0: spec = style.get("side_left", "wall")
		"right":
			if j == 0: spec = style.get("side_right", "wall")
	# Die Tür steht immer in der Türzelle, egal was die Liste sagt - der Stichweg endet dort
	if level == 0 and edge == "front" and i == house.door:
		spec = "door"
	if level > 0 and spec == "door":
		spec = "window"
	return spec

# Eckteil-Drehung je Kantenpaar (Grad um Y), siehe build_house_cell
const CORNER_YAW = {
	"front,right": 0.0, "back,right": 90.0, "back,left": 180.0, "front,left": 270.0,
}

func build_house_cell(root: Node3D, house: Dictionary, i: int, j: int, center: Vector3,
		edges: Array, level: int):
	var s = HOUSE_CELL
	var collide = level == 0
	var specs = {}
	var plain = true
	for edge in edges:
		specs[edge] = house_wall_spec(house, edge, i, j, level)
		if specs[edge] != "wall" and not HOUSE_BANNERS.has(specs[edge]):
			plain = false

	# Eckzelle (zwei Außenkanten) mit glatten Wänden: ein Teil mit beiden Wänden und den
	# Eckpfosten (+x und +z-Wand, Drehung per Außenrichtungen). Soll eine der beiden Wände ein
	# Fenster oder Detail tragen, geht das nicht aus einem Stück - dann zwei Wände (die Enden
	# überlappen am Eck, beide gleiche Farbe) und ein einzelner Eckpfosten.
	var corner_key = ""
	if edges.size() == 2:
		corner_key = ",".join(edges)
		if not CORNER_YAW.has(corner_key):
			corner_key = ",".join([edges[1], edges[0]])
	if edges.size() == 2 and plain:
		add_to_house_light_layer(add_house_piece(root, HOUSE_WALLS[house.main].corner, center,
				deg_to_rad(CORNER_YAW[corner_key]), collide))
	else:
		for edge in edges:
			# Die Rückwand trägt das zweite Material (siehe setup_map_layout)
			var material: String = house.accent if edge == "back" else house.main
			var parts = HOUSE_WALLS[material]
			var spec = specs[edge]
			var model = parts.wall if HOUSE_BANNERS.has(spec) else parts[spec]
			var yaw = house_edge_yaw(edge)
			var pos = center
			# Die Steinwand mit Läden trägt ihre Läden auf der -x-Seite des Stücks, also INNEN
			# (GEMESSEN: wall-window-shutters x 0,325...0,5 bei Wand 0,4...0,5; die Holzvariante
			# hat gar keine abstehenden Läden). Nutzer 2026-10-06: "bei manchen Fenstern gehen
			# die Fensterläden nach innen auf". Das Stück wird deshalb um 180 Grad gedreht und um
			# 0,9 Zellen nach außen gesetzt, damit die Wand wieder auf 0,4...0,5 liegt und die
			# Läden davor abstehen. Die Spiegelung stört nicht, das Stück ist links-rechts symmetrisch.
			if spec == "shutters" and material == "stone":
				pos = center + Vector3(cos(yaw), 0, -sin(yaw)) * 0.9 * s
				yaw += PI
			add_to_house_light_layer(add_house_piece(root, model, pos, yaw, collide, spec == "door"))
	# Eckpfosten (Quader aus Stein) an JEDER Ecke, auch wo das fertige Eckstück sitzt. Nutzer
	# 2026-10-06: "die Pfosten an den Seiten sind immer nur an einer Seite von der Ecke". Ursache:
	# Das Eckstück hat nur Holzenden, den Steinpfosten (wall-corner-detail) gab es nur dort, wo
	# eine Wand ein Fenster trug - also an manchen Ecken und an anderen nicht.
	# Zweite Kante (Nutzer 2026-10-14: "das sind zwei Kanten und die sind irgendwie nur an einer"):
	# wall-corner-detail ist NICHT symmetrisch. GEMESSEN (Vertexdaten, Draufsicht): Die Eckquader
	# laufen voll an der +z-Außenfläche (x 0,37...0,5, 3 cm vorstehend), an der +x-Außenfläche
	# gibt es nur einen 2,5-cm-Stummel (z 0,475...0,5). Das Teil trägt den Pfosten also nur an
	# einer der beiden Kanten. Eine an der Diagonale x=z gespiegelte Hälfte legt die lange
	# Seite auch auf die +x-Fläche.
	# Flimmern an den Ecken (Nutzer 2026-10-14, zweiter Durchgang: "man sieht richtig, dass die
	# Modelle übereinander liegen und klitschen"): Original und gespiegelte Kopie als zwei
	# Instanzen liegen an Fasen, Blöcken und Kanten deckungsgleich übereinander (koplanar). Die
	# Tiefenprüfung kann das nicht entscheiden, und die gespiegelte Instanz (negative
	# Skalierung kehrt die Dreiecksrichtung um) wird zudem anders beleuchtet - hell/dunkel im
	# Wechsel. Deshalb jetzt EIN Netz aus beiden Hälften ohne die doppelten Flächen
	# (corner_post_mesh(), einmal gebaut).
	if edges.size() == 2:
		var post = MeshInstance3D.new()
		post.mesh = corner_post_mesh()
		post.scale = Vector3.ONE * HOUSE_CELL
		post.position = center
		post.rotation.y = deg_to_rad(CORNER_YAW[corner_key])
		root.add_child(post)
		add_to_house_light_layer(post)

	# Banner hängen AUSSEN: im Modell sitzt es bei x 0,375...0,425 (hinter der Wandaußenfläche
	# 0,5), also eine Achtelzelle nach außen schieben, dann liegt es bündig davor.
	for edge in edges:
		if HOUSE_BANNERS.has(specs[edge]):
			var yaw = house_edge_yaw(edge)
			var outward = Vector3(cos(yaw), 0, -sin(yaw))
			add_house_piece(root, HOUSE_BANNERS[specs[edge]], center + outward * 0.125 * s, yaw, false)

var corner_post_cache: ArrayMesh = null

## Der Eckpfosten für die +x/+z-Ecke als ein Netz: wall-corner-detail PLUS seine an der Diagonale
## x = z gespiegelte Hälfte, ohne die Flächen, die beide gemeinsam haben. GEMESSEN (Vertexdaten):
## Das Modell ist nicht symmetrisch (lange Fläche an +z, nur ein 2,5-cm-Stummel an +x), Original
## und Spiegelbild decken sich aber in den Fasen (Abschrägungen zwischen den Seiten), im
## Stummel/Langseiten-Paar und an Teilen der Innenpfosten. Ein Dreieck der einen Hälfte entfällt,
## wenn die andere Hälfte dieselbe Ebene (gleiche Richtung) an allen geprüften Stützpunkten des
## Dreiecks schon abdeckt. Bei identischen Flächen bleibt die des Originals, bei Stummel gegen
## Langseite die lange. Das Spiegelbild wird hier in die Vertexdaten gerechnet (x <-> z, zwei
## Ecken vertauscht, damit die Dreiecksrichtung stimmt), nicht über negative Skalierung.
func corner_post_mesh() -> ArrayMesh:
	if corner_post_cache != null:
		return corner_post_cache
	var template: Node = HOUSE_CORNER_POST.instantiate()
	var found = template.find_children("*", "MeshInstance3D", true, false)
	var src: MeshInstance3D = found[0] if found.size() > 0 else template
	var src_mesh: Mesh = src.mesh
	var arr = src_mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var tris_a = []
	var tris_b = []
	for k in range(idx.size() / 3):
		var i0 = idx[k * 3]
		var i1 = idx[k * 3 + 1]
		var i2 = idx[k * 3 + 2]
		var cross = (verts[i1] - verts[i0]).cross(verts[i2] - verts[i0])
		if cross.length() < 1e-7:
			continue  # Sliver ohne Fläche
		tris_a.append(corner_post_tri([verts[i0], verts[i1], verts[i2]],
				[norms[i0], norms[i1], norms[i2]], [uvs[i0], uvs[i1], uvs[i2]]))
		tris_b.append(corner_post_tri(
				[corner_post_swap(verts[i0]), corner_post_swap(verts[i2]), corner_post_swap(verts[i1])],
				[corner_post_swap(norms[i0]), corner_post_swap(norms[i2]), corner_post_swap(norms[i1])],
				[uvs[i0], uvs[i2], uvs[i1]]))
	var keep_b = []
	for tri in tris_b:
		if not corner_post_covered(tri, tris_a):
			keep_b.append(tri)
	var keep = []
	for tri in tris_a:
		if not corner_post_covered(tri, keep_b):
			keep.append(tri)
	keep.append_array(keep_b)
	var out_v = PackedVector3Array()
	var out_n = PackedVector3Array()
	var out_uv = PackedVector2Array()
	for tri in keep:
		for c in range(3):
			out_v.append(tri.p[c])
			out_n.append(tri.n[c])
			out_uv.append(tri.uv[c])
	var out = []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = out_v
	out[Mesh.ARRAY_NORMAL] = out_n
	out[Mesh.ARRAY_TEX_UV] = out_uv
	corner_post_cache = ArrayMesh.new()
	corner_post_cache.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	corner_post_cache.surface_set_material(0, src_mesh.surface_get_material(0))
	template.free()
	return corner_post_cache

func corner_post_swap(v: Vector3) -> Vector3:
	return Vector3(v.z, v.y, v.x)

func corner_post_tri(p: Array, n: Array, uv: Array) -> Dictionary:
	var fn = (p[1] - p[0]).cross(p[2] - p[0]).normalized()
	return {"p": p, "n": n, "uv": uv, "fn": fn}

## Liegt das Dreieck (an vier Stützpunkten im Inneren) vollständig auf Dreiecken der Liste, die
## in derselben Ebene und Richtung liegen?
func corner_post_covered(tri: Dictionary, others: Array) -> bool:
	var p: Array = tri.p
	var samples = [
		(p[0] + p[1] + p[2]) / 3.0,
		p[0] * 0.8 + p[1] * 0.1 + p[2] * 0.1,
		p[0] * 0.1 + p[1] * 0.8 + p[2] * 0.1,
		p[0] * 0.1 + p[1] * 0.1 + p[2] * 0.8,
	]
	for sample in samples:
		var hit = false
		for other in others:
			if tri.fn.dot(other.fn) < 0.999:
				continue
			if absf(other.fn.dot(sample - other.p[0])) > 0.0001:
				continue
			if corner_post_inside(sample, other.p):
				hit = true
				break
		if not hit:
			return false
	return true

func corner_post_inside(pt: Vector3, p: Array) -> bool:
	var v0: Vector3 = p[1] - p[0]
	var v1: Vector3 = p[2] - p[0]
	var v2: Vector3 = pt - p[0]
	var d00 = v0.dot(v0)
	var d01 = v0.dot(v1)
	var d11 = v1.dot(v1)
	var d20 = v2.dot(v0)
	var d21 = v2.dot(v1)
	var denom = d00 * d11 - d01 * d01
	if absf(denom) < 1e-12:
		return false
	var v = (d11 * d20 - d01 * d21) / denom
	var w = (d00 * d21 - d01 * d20) / denom
	return v >= -1e-5 and w >= -1e-5 and v + w <= 1.0 + 1e-5

## Ein Kit-Teil in Hauskoordinaten. Das Türblatt (Node "door" im Modell) wird aufgeschwenkt und
## bekommt KEINE Kollision: aufgeschwenkt ragt es 1 m in den Weg, und eine dünne Platte an der
## Türkante ist für die Kapsel eine Stolperkante. Die Wand mit dem Türloch hat Kollision.
func add_house_piece(parent: Node3D, model: PackedScene, local_pos: Vector3, yaw: float,
		with_collision: bool, open_door: bool = false) -> Node3D:
	var piece = model.instantiate()
	piece.scale = Vector3.ONE * HOUSE_CELL
	piece.position = local_pos
	piece.rotation.y = yaw
	parent.add_child(piece)
	if with_collision:
		for mesh_node in piece.find_children("*", "MeshInstance3D", true, false):
			if mesh_node.name == "door" or mesh_node.name == "gate":
				continue
			mesh_node.create_trimesh_collision()
	if open_door:
		var door = piece.find_child("door", true, false)
		if door == null:
			door = piece.find_child("gate", true, false)  # Gehegetor, gleiche Bauart wie das Türblatt
		if door != null:
			# Drehpunkt ist die Türkante, +90 schwenkt das Blatt nach außen (+x der Wand)
			door.rotation.y = deg_to_rad(HOUSE_DOOR_OPEN_ANGLE)
	return piece

## Dach: zwei Schrägstücke je Spalte, Rücken an Rücken (Ersatz für ein Firststück, das das Kit
## nicht hat), First entlang der Hausbreite. Es sitzt direkt auf dem obersten Geschoss und hat
## keine Kollision. An den Hausenden sitzen die Teile mit Zierleiste (-left/-right). Dachfenster
## ("dormer") nur auf der Vorderseite und nur in Mittelspalten, die Endteile haben keine
## Gaubenvariante.
func build_house_roof(root: Node3D, house: Dictionary):
	var s = HOUSE_CELL
	var w: int = house.w
	var style: Dictionary = house.style
	var kind: Dictionary = HOUSE_ROOFS[style.get("roof", "gable")]
	var dormers: Array = style.get("dormer", [])
	var base = Vector3(0, style.get("floors", 1) * s, 0)
	for i in range(w):
		var x = (i + 0.5 - w / 2.0) * s
		# hintere Reihe: Oberkante soll nach +z zeigen (lokal +x -> +z = -90 Grad),
		# vordere Reihe nach -z (+90 Grad)
		var back_model = kind.mid
		var front_model = kind.mid
		if i == 0:
			back_model = kind.right
			front_model = kind.left
		elif i == w - 1:
			back_model = kind.left
			front_model = kind.right
		elif dormers.has(i):
			front_model = kind.dormer
		add_house_piece(root, back_model, base + Vector3(x, 0, -s / 2.0), deg_to_rad(-90), false)
		add_house_piece(root, front_model, base + Vector3(x, 0, s / 2.0), deg_to_rad(90), false)

## Kamin und Laterne. Der Kamin sitzt auf der Rückseite des Daches in einer Spalte; seine Höhe
## ist so gerechnet, dass er 0,2 Zelleneinheiten über den First ragt und unten 0,1 im Dach
## steckt. Dachoberfläche an der Stelle x: Firsthöhe - (0,5 - x) * Steigung (beides GEMESSEN,
## siehe HOUSE_ROOFS). chimney.glb belegt x 0,213...0,425 und ist 1,0 hoch; skaliert mit h
## liegt seine Innenkante bei 0,213 * h, daraus folgt h in geschlossener Form.
func build_house_extras(root: Node3D, house: Dictionary):
	var s = HOUSE_CELL
	var w: int = house.w
	var style: Dictionary = house.style
	if style.has("chimney"):
		var kind: Dictionary = HOUSE_ROOFS[style.get("roof", "gable")]
		var h = (0.3 + 0.5 * kind.slope) / (1.0 + 0.213 * kind.slope)
		var x_low = 0.213 * h
		var base_y = kind.ridge - (0.5 - x_low) * kind.slope - 0.1
		var col: int = style.chimney
		var x = (col + 0.5 - w / 2.0) * s
		var chimney = add_house_piece(root, HOUSE_CHIMNEY,
				Vector3(x, (style.get("floors", 1) + base_y) * s, -s / 2.0), deg_to_rad(-90), false)
		chimney.scale = Vector3.ONE * h * s
	if style.has("lantern"):
		# Laterne (1,556 hoch, GEMESSEN) neben der Tür, 0,36 m vor der Wand, auf 0,45 verkleinert
		# (1,8 m) - in Zellmaßstab wäre sie 4 m hoch
		var lantern_cell: int = style.lantern.cell
		var side: float = float(style.lantern.side)
		var pos = Vector3((lantern_cell + 0.5 - w / 2.0) * s + side * 0.38 * s, 0,
				HOUSE_DEPTH_CELLS * s / 2.0 + 0.14 * s)
		var lantern = add_house_piece(root, HOUSE_LANTERN, pos, 0.0, false)
		lantern.scale = Vector3.ONE * 0.45 * s
		add_lantern_light(root, pos + Vector3(0, 1.5, 0))

const SHOP_ROOF_BASE = 0.55
const SHOP_BANNER_MODEL = preload(KIT_DIR + "banner-red.glb")
const SHOP_SIGN_PLANKS = preload(KIT_DIR + "planks.glb")
const SHOP_SIGN_POST = preload(KIT_DIR + "pillar-wood.glb")

func setup_shop():
	# Position kommt bereits aus setup_map_layout() - der Weg dorthin ist schon gebaut
	spawn_model(BUILDING_STRUCTURE_MODEL, shop_position, SHOP_SCALE, 0.0, true, 0.0)
	# building-roof.glb ist kein reines Dach: seine unteren 0,55 Einheiten sind ein eigener Pfosten-
	# Unterbau (GEMESSEN: Höhe 1,05, Traufe erst ab y = 0,60). Auf STRUCTURE_HEIGHT gesetzt stand
	# das Dach dadurch ein ganzes Zwischengeschoss (1,4 m) zu hoch (Playtest 2026-10-06: "Dach
	# eins runter"). Mit -0,55 sinkt der Unterbau in die Gerüstoberkante und die Traufe sitzt
	# genau auf ihr.
	spawn_model(BUILDING_ROOF_MODEL, shop_position, SHOP_SCALE, 0.0, false, STRUCTURE_HEIGHT - SHOP_ROOF_BASE)

	# Kein schwebendes "SHOP"-Label über dem Dach mehr (Playtest 2026-09-20): Der Laden soll
	# als Ort gefunden werden, nicht als Menüpunkt angeschrieben sein. Das Brettschild an der
	# Bude (build_shop_sign()) bleibt - das ist Teil der Welt statt UI im Raum.

	# Verkäufer hinter dem Tresen, dem Spieler zugewandt
	# z = -0,8: die Kasse (cash-register.glb, ausgelesen 0,85 x 0,85 x 0,59 um den Ursprung,
	# mal CHARACTER_SCALE) endet auf ihrer Rückseite bei Kasse.z - 0,8 = -0,4; dazu Kapselradius
	# 0,35 und 0,05 Luft. Vorher -1,2 (Playtest 2026-10-04: "ein bisschen näher an die Kasse").
	spawn_npc(shop_position + Vector3(0, 0, -0.8), EMPLOYEE_MODEL, 0.0)

	var register = CASH_REGISTER_MODEL.instantiate()
	register.scale = Vector3.ONE * CHARACTER_SCALE
	register.position = shop_position + Vector3(0, 0, 0.4)
	add_child(register)
	# War bisher reine Deko ohne Kollision - dadurch konnte man mitten durch den Tresen laufen.
	# Größe in Modell-Einheiten angegeben, da register.scale (CHARACTER_SCALE) sie mitskaliert.
	add_box_collision(register, Vector3(0.9, 1.1, 0.6) / CHARACTER_SCALE)

	build_shop_sign()
	setup_shop_decor()

## Kleines Hinweisschild DIREKT am Marktstand befestigt statt frei danebenstehend auf eigenen
## Pfosten (per Video-Feedback: sollte "von der Bude getragen" werden statt separat im Boden
## zu stecken) - hängt unter der Dachkante an der Vorderseite. Seit der Schwebetext über dem
## Dach weg ist (2026-09-20), ist dieses Brett die einzige Beschriftung am Laden.
func build_shop_sign():
	# Das alte Brett schwebte 0,5 m vor den Pfosten (z = 1,8, Pfostenfront bei 1,3) und trug ein
	# Emoji, das je nach Systemschrift nicht rendert. Danach Rahmen und Brett aus Quadern
	# (Nutzer 2026-10-06: "mit Grundkörpern gemacht ... wir sollten davon wegkommen"). Jetzt
	# Teile des Fantasy Town Kits: Bretter (planks.glb) als Schildfläche, Holzpfosten
	# (pillar-wood.glb) als Rahmen und Aufhängung, dazu zwei Kit-Banner. Nur die Schrift ist
	# Label3D. z = 1,42: vor der Pfostenfront (1,3), unter dem Dachüberstand (Traufe bis 1,52).
	var z = shop_position.z + 1.42
	var center = Vector3(shop_position.x, shop_position.y + 2.2, z)

	# Schildfläche: planks.glb ist 1 x 0,06 x 1 (GEMESSEN), die Bretter laufen längs z. Das Brett
	# wird hochkant gestellt (Drehung um x: Modell-y -> z, die Dicke zeigt nach vorn) und vorher
	# um 90 Grad um die eigene Achse gedreht, damit die Bretter waagerecht laufen. Breite 1,62,
	# Höhe 0,44; die Dicke von 0,06 liegt auf z 0...0,06, daher 0,03 zurückgeschoben.
	var board = Node3D.new()
	board.position = center + Vector3(0, 0, -0.03)
	board.rotation.x = PI / 2.0
	add_child(board)
	var planks = SHOP_SIGN_PLANKS.instantiate()
	planks.rotation.y = PI / 2.0
	planks.scale = Vector3(0.44, 1.0, 1.62)
	board.add_child(planks)

	# Rahmen aus Pfosten (pillar-wood: 0,16 x 1,0 x 0,16, Ursprung unten in der Mitte, GEMESSEN),
	# auf 0,45 verschlankt = 7 cm, also etwas dicker als das Brett. Außenmaß 1,8 x 0,62.
	var thick = 0.45
	var frame_w = 1.8
	var frame_h = 0.62
	for dy in [-1.0, 1.0]:
		# waagerecht: Drehung um z um 90 Grad legt +y nach -x, daher vom rechten Ende aus
		add_shop_sign_post(center + Vector3(frame_w / 2.0, dy * (frame_h / 2.0 - 0.036), 0),
				Vector3(thick, frame_w, thick), PI / 2.0)
	for dx in [-1.0, 1.0]:
		add_shop_sign_post(center + Vector3(dx * (frame_w / 2.0 - 0.036), -frame_h / 2.0, 0),
				Vector3(thick, frame_h, thick), 0.0)
	# Aufhängung bis in die Dachtraufe; was ins Dach ragt, verschwindet dort.
	for dx in [-1.0, 1.0]:
		add_shop_sign_post(center + Vector3(0.7 * dx, frame_h / 2.0 - 0.036, 0),
				Vector3(thick * 0.8, 0.5, thick * 0.8), 0.0)

	# Schrift auf Vorder- und Rückseite: der Laden wird auch von hinten umrundet.
	for facing in [1.0, -1.0]:
		var label = Label3D.new()
		label.text = "SHOP"
		label.font_size = 96
		label.pixel_size = 0.0055
		label.modulate = Color(0.16, 0.08, 0.04)
		label.outline_modulate = Color(1.0, 0.93, 0.75)
		label.outline_size = 10
		label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		label.position = center + Vector3(0, 0, 0.05 * facing)
		label.rotation.y = 0.0 if facing > 0.0 else PI
		add_child(label)

	# Banner (0,84 hoch, GEMESSEN; Stoffbahn in der YZ-Ebene bei x = 0,4 -> um 90 Grad gedreht
	# zeigt sie nach vorn). Maßstab 1,6 -> 1,35 m, Oberkante an der Traufe.
	var banner_scale = 1.6
	for side in [-1.0, 1.0]:
		var banner = SHOP_BANNER_MODEL.instantiate()
		banner.scale = Vector3.ONE * banner_scale
		banner.rotation.y = PI / 2.0
		banner.position = Vector3(shop_position.x + 1.45 * side, shop_position.y + 2.7 - banner_scale,
				z + 0.4 * banner_scale)
		add_child(banner)

## Ein Holzpfosten des Kits als Schildrahmen/Aufhängung. Der Ursprung liegt unten in der Mitte,
## die Länge geht in +y; roll dreht um z (PI/2 legt ihn waagerecht).
func add_shop_sign_post(pos: Vector3, post_scale: Vector3, roll: float):
	var post = SHOP_SIGN_POST.instantiate()
	post.position = pos
	post.scale = post_scale
	post.rotation.z = roll
	add_child(post)

## Ein paar Waren-Requisiten seitlich vom Marktstand - reine Deko, kein Gameplay.
## Jedes Objekt hat sein eigenes Größenverhältnis, da die Roh-Modelle stark variieren
## (Fass 0.68 hoch, Brot nur 0.04 hoch - eine gemeinsame Skalierung sah wie Kraut und Rüben aus).
func setup_shop_decor():
	# Brot, Apfel und Burger vor dem Tresen sind weg (Nutzer 2026-10-04: "diese komischen Items")
	for side in [-1.0, 1.0]:
		var barrel = place_food_prop(FOOD_BARREL, shop_position + Vector3(2.3 * side, 0, 0.9), 1.9, BARREL_BLOCK_RADIUS)
		# Bisher war das Fass nur für Passanten ein Hindernis, der Spieler lief hindurch.
		add_cylinder_collision(barrel, BARREL_MODEL_RADIUS, BARREL_MODEL_HEIGHT)

## block_radius > 0 trägt die Requisite als LAUFHINDERNIS ein - ohne Platzierungssperre, denn
## die liegt hier ohnehin schon im 6-m-Kreis um den Shop. Nur für Deko, die groß genug ist, dass
## man sie umlaufen würde: Im Playtest am 2026-09-22 lief ein Passant mitten durch ein Fass,
## weil Deko über place_food_prop()/spawn_model() entsteht und damit in keiner einzigen
## Hindernisliste auftaucht.
func place_food_prop(model: PackedScene, pos: Vector3, item_scale: float, block_radius: float = 0.0) -> Node3D:
	var prop = model.instantiate()
	prop.scale = Vector3.ONE * item_scale
	prop.position = pos
	prop.rotation.y = randf_range(0, TAU)
	add_child(prop)
	if block_radius > 0.0:
		mark_occupied(pos, 0.0, block_radius)
	return prop

## Der Grundbestand beim Start und nach "Neues Spiel". Alles Weitere entsteht ausschließlich
## dadurch, dass Passanten etwas wegwerfen - es gibt keinen Spawner mehr, der Müll aus dem
## Nichts nachlegt.
func spawn_initial_cigarettes():
	for i in range(INITIAL_LITTER_COUNT):
		spawn_single_cigarette()

## Müll landet meist dort, wo Leute langlaufen - also an den Wegen.
func random_cigarette_position() -> Vector3:
	# Neu würfeln statt verschieben: Schieben häufte alles am Zonenrand. 20 Versuche reichen weit
	# (die Zone ist ein kleiner Teil der Karte), die Schleife bricht trotzdem sicher ab.
	for attempt in range(20):
		var candidate = pick_random_litter_position()
		# Auch nicht in Hauswänden: Die Stichwege liegen neben den Häusern, und random_world_position
		# kennt keine Gebäude.
		if not is_in_shop_zone(candidate) and not is_inside_obstacle(candidate):
			return candidate
	return random_world_position(6.0)

## Liegt der Punkt in einem Laufhindernis (Haus, Shop, Teich, Gehege, Fass, Eimer)? Dieselbe
## Liste und derselbe Radius wie get_building_avoidance_push() - was Passanten umlaufen,
## ist auch keine Stelle für Müll oder Büschel.
func is_inside_obstacle(pos: Vector3) -> bool:
	for occupied in occupied_positions:
		if occupied.block_radius <= 0.0:
			continue
		if Vector2(pos.x - occupied.pos.x, pos.z - occupied.pos.z).length() < occupied.block_radius:
			return true
	return false

func is_in_shop_zone(pos: Vector3) -> bool:
	return Vector2(pos.x - shop_position.x, pos.z - shop_position.z).length() < SHOP_NPC_ZONE_RADIUS

func pick_random_litter_position() -> Vector3:
	if randf() < 0.8 and path_segments.size() > 0:
		var segment = path_segments[randi() % path_segments.size()]
		var direction = (segment.to - segment.from).normalized()
		var side = Vector3(-direction.z, 0, direction.x)
		var along = segment.from.lerp(segment.to, randf())
		return along + side * randf_range(-PATH_TILE_SIZE * 0.8, PATH_TILE_SIZE * 0.8)
	return random_world_position(6.0)

## Verschiedene Müll-Arten mit unterschiedlichem Wert - Kippen sind am häufigsten und am
## wenigsten wert, liegengebliebenes Essen ist seltener, dafür mehr wert. "weight" steuert
## die relative Häufigkeit beim Auswürfeln in pick_litter_type().
const LITTER_TYPES = [
	{"kind": "cigarette", "value": 1, "weight": 70},
	{"kind": "food", "model": LITTER_CAN, "item_scale": 1.3, "value": 3, "weight": 8},
	{"kind": "food", "model": LITTER_CANDY_WRAPPER, "item_scale": 1.4, "value": 3, "weight": 6},
	{"kind": "food", "model": LITTER_CHOCOLATE_WRAPPER, "item_scale": 1.4, "value": 3, "weight": 5},
	{"kind": "food", "model": LITTER_FRIES, "item_scale": 1.3, "value": 5, "weight": 4},
	{"kind": "food", "model": LITTER_BAG, "item_scale": 0.8, "value": 6, "weight": 2},
]

func pick_litter_type() -> Dictionary:
	if litter_weight_total <= 0.0:
		for entry in LITTER_TYPES:
			litter_weight_total += entry.weight
	var roll = randf() * litter_weight_total
	var accumulated = 0.0
	for entry in LITTER_TYPES:
		accumulated += entry.weight
		if roll <= accumulated:
			return entry
	return LITTER_TYPES[0]

## Gibt den erzeugten Müll zurück, damit Aufrufer ihn noch bewegen können -
## drop_litter_from_hand() lässt ihn von Handhöhe herunterfallen.
func spawn_single_cigarette(at_position = null) -> Area3D:
	var litter_type = pick_litter_type()
	var cigarette = CIGARETTE_SCENE.instantiate()
	var ground_pos = at_position if at_position != null else random_cigarette_position()
	# Wurf eines Passanten am Zonenrand: an den Rand schieben statt in den Platz.
	if is_in_shop_zone(ground_pos):
		var out = Vector3(ground_pos.x - shop_position.x, 0, ground_pos.z - shop_position.z)
		out = out.normalized() if out.length() > 0.01 else Vector3(0, 0, 1)
		ground_pos = shop_position + out * (SHOP_NPC_ZONE_RADIUS + 0.2)
	cigarette.value = litter_type.value
	# Frisch ausgelegter Müll übernimmt den aktuellen Stand des Ladungsballon-Upgrades direkt -
	# schon liegender Müll bekommt sein Flag stattdessen in apply_upgrade("balloon") nachgereicht.
	cigarette.auto_collect_enabled = has_upgrade("balloon")

	if litter_type.kind == "food":
		build_food_litter_visual(cigarette, ground_pos, litter_type.model, litter_type.item_scale)
	else:
		build_cigarette_visual(cigarette, ground_pos)

	cigarette.collected.connect(_on_cigarette_collected)
	# Gruppe, damit reset_progress() allen liegenden Müll wieder einsammeln kann, ohne eine
	# eigene Liste mitzuführen - die Nodes hängen sonst unsortiert zwischen Bäumen, Häusern
	# und Wegkacheln am Hauptknoten.
	cigarette.add_to_group("litter")
	add_child(cigarette)
	active_cigarettes += 1
	return cigarette

## Baut den klassischen Zigarettenstummel aus drei Zylindern (Filter/Papier/Asche) -
## das Standard-Sammelobjekt, das es am häufigsten gibt.
func build_cigarette_visual(cigarette: Area3D, ground_pos: Vector3):
	var radius = 0.028
	cigarette.position = Vector3(ground_pos.x, radius + PATH_SURFACE_HEIGHT, ground_pos.z)
	# Liegt flach auf dem Boden, nur zufällige Ausrichtung + leichte Kippe
	cigarette.rotation = Vector3(0, randf_range(-PI, PI), randf_range(-0.12, 0.12))

	# Kollisionsfläche etwas großzügiger als das Modell, damit das Aufsammeln sich gut anfühlt
	var cig_shape = cigarette.get_node("CollisionShape3D")
	var box_shape = BoxShape3D.new()
	box_shape.size = Vector3(0.34, radius * 3, radius * 3)
	cig_shape.shape = box_shape

	# Filter (beige, längster Teil - ein Stummel besteht größtenteils aus Filter)
	var filter_mesh = MeshInstance3D.new()
	var filter_cyl = CylinderMesh.new()
	filter_cyl.top_radius = radius
	filter_cyl.bottom_radius = radius
	filter_cyl.height = 0.18
	filter_cyl.radial_segments = 8
	filter_mesh.mesh = filter_cyl
	filter_mesh.rotation.z = PI / 2
	filter_mesh.position.x = -0.05
	var filter_mat = StandardMaterial3D.new()
	filter_mat.albedo_color = Color(0.88, 0.76, 0.52)
	filter_mat.roughness = 0.9
	filter_mesh.set_surface_override_material(0, filter_mat)
	cigarette.add_child(filter_mesh)

	# Kurzer Rest Zigarettenpapier, leicht vergilbt
	var paper_mesh = MeshInstance3D.new()
	var paper_cyl = CylinderMesh.new()
	paper_cyl.top_radius = radius * 0.95
	paper_cyl.bottom_radius = radius * 0.95
	paper_cyl.height = 0.1
	paper_cyl.radial_segments = 8
	paper_mesh.mesh = paper_cyl
	paper_mesh.rotation.z = PI / 2
	paper_mesh.position.x = 0.09
	var paper_mat = StandardMaterial3D.new()
	paper_mat.albedo_color = Color(0.93, 0.91, 0.84)
	paper_mat.roughness = 0.75
	paper_mesh.set_surface_override_material(0, paper_mat)
	cigarette.add_child(paper_mesh)

	# Verkohltes, zerdrücktes Ende
	var ash_mesh = MeshInstance3D.new()
	var ash_cyl = CylinderMesh.new()
	ash_cyl.top_radius = radius * 0.75
	ash_cyl.bottom_radius = radius * 0.95
	ash_cyl.height = 0.03
	ash_cyl.radial_segments = 8
	ash_mesh.mesh = ash_cyl
	ash_mesh.rotation.z = PI / 2
	ash_mesh.position.x = 0.155
	var ash_mat = StandardMaterial3D.new()
	ash_mat.albedo_color = Color(0.16, 0.14, 0.13)
	ash_mat.roughness = 1.0
	ash_mesh.set_surface_override_material(0, ash_mat)
	cigarette.add_child(ash_mesh)

## Anderer Müll (Dosen, Papier, Tüten) - seltener als Kippen, dafür mehr wert. Modelle
## kommen aus dem Food Kit, ganze Lebensmittel sind es bewusst nicht mehr.
func build_food_litter_visual(cigarette: Area3D, ground_pos: Vector3, model: PackedScene, item_scale: float):
	cigarette.position = Vector3(ground_pos.x, PATH_SURFACE_HEIGHT, ground_pos.z)
	cigarette.rotation.y = randf_range(-PI, PI)

	var cig_shape = cigarette.get_node("CollisionShape3D")
	var box_shape = BoxShape3D.new()
	box_shape.size = Vector3(0.5, 0.4, 0.5) * item_scale
	cig_shape.shape = box_shape
	cig_shape.position.y = 0.2 * item_scale

	var visual = model.instantiate()
	visual.scale = Vector3.ONE * item_scale
	cigarette.add_child(visual)

func _on_cigarette_collected(pos: Vector3, item_value: int):
	cigarette_collected += item_value * value_per_cigarette
	active_cigarettes -= 1
	spawn_pickup_particles(pos)
	play_pickup_sound()
	player.play_pickup_gesture()
	update_ui()
	check_level_up()
	if shop_open:
		refresh_shop_items()
