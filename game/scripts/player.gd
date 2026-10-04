extends CharacterBody3D

# Playtest 2026-09-20: 8.0 ließ die Welt klein wirken, der Nutzer wollte drosseln. 6.0 ist
# ein Viertel langsamer; Sprint (1,4) und Laufschuhe (1,2) stapeln weiterhin darauf.
const SPEED = 6.0

## Sprung: Der Nutzer wollte den Aufstieg halbiert (er fühlte sich schwebend an), die
## Sprunghöhe aber behalten. Beides zusammen geht nur, wenn Absprung UND Schwerkraft
## steigen: bei gleicher Höhe verhalten sich Zeit und Absprung umgekehrt, also v verdoppeln
## und g vervierfachen. Wer hier einen der beiden Werte allein anfasst, verschiebt
## zwangsläufig auch den anderen.
##
## ACHTUNG beim Nachrechnen: Die Schulformeln Flugzeit = 2·v/g und Höhe = v²/(2·g) gelten
## hier NICHT. Erstens ist die Schwerkraft seit der Fall-Bremse unsymmetrisch (siehe
## GRAVITY_MULTIPLIER_* unten), zweitens bekommt der Absprungframe noch keine Schwerkraft
## ab - der Spieler ist in diesem Frame ja noch am Boden, die Abfrage oben in
## _physics_process() überspringt sie. Das schenkt dem Sprung einen vollen Frame Anstieg.
## Gemessen wird deshalb simuliert, in genau dieser Reihenfolge und bei 60 Hz; die Werte
## stehen unten am Fall-Multiplikator.
const JUMP_VELOCITY = 10.0
## Eigene Schwerkraft nur für den Spieler statt physics/3d/default_gravity im Projekt
## anzufassen - die gilt für jeden künftigen RigidBody (fallender Müll, Ragdolls, was auch
## immer noch kommt), und der soll nicht mitschweren, nur weil der Sprung knackiger werden
## sollte.
##
## Auf- und Abstieg haben bewusst UNTERSCHIEDLICHE Werte. Der Nutzer wollte nach dem ersten
## Blick den schnellen Aufstieg behalten, aber langsamer fallen ("das Hochspringen ist gut,
## runterfallen etwas langsamer"). Das ist die Umkehrung des üblichen Kniffs, bei dem Figuren
## schneller fallen als sie steigen - hier ist es Absicht, nicht ein vertauschtes
## Vorzeichen.
##
## Gemessen bei 60 Hz in der Reihenfolge dieses Skripts (Absprungframe ohne Schwerkraft):
##
##            vorher (v=5, g=9,8)   jetzt (v=10, auf 39,2 / ab 19,6)
##   Aufstieg      0,517 s                    0,267 s
##   Abstieg       0,533 s                    0,367 s
##   Flugzeit      1,050 s                    0,633 s
##   Höhe          1,318 m                    1,360 m
##
## Die Höhe steigt minimal, statt exakt gleich zu bleiben - das ist der geschenkte
## Absprungframe von oben, nicht ein Rechenfehler. Rein stetig gerechnet wären es 1,276 m.
## Der Abstiegswert gilt auch fürs Herunterfallen von Hügeln und Kanten - dort merkt man ihn
## am deutlichsten, weil kein Absprung davor liegt.
const GRAVITY_MULTIPLIER_RISING = 4.0
const GRAVITY_MULTIPLIER_FALLING = 2.0

var mouse_sensitivity = 0.003
const BOB_FREQUENCY = 7.0
const BOB_AMPLITUDE = 0.06
## Playtest 2026-09-19: "man ist wirklich viel größer als alle anderen" - die Kamera saß
## 15 cm über dem eigenen Schädel (stehend), geduckt sogar 30 cm über der Kapsel-Oberkante.
## 0.85 war nie gemessen, sondern geschätzt.
##
## Nachgemessen an der GLB-Geometrie von character-male-a.glb (per Wegwerfskript, siehe
## Commit-Beschreibung), weil das colormap.png der Charaktere eine reine Farbpalette ohne
## gezeichnetes Gesicht ist (kein Foto-Auge zum Nachschlagen) - die Augen existieren aber
## sehr wohl als echte 3D-Geometrie im head-mesh, erkennbar an ihrer blaugrauen/weißen
## Vertexfarbe (Iris/Lidweiß) statt der warmen Hautfarbe drumherum:
##   Augen-Vertex-Wolke (Kugelsegment aus 82 Vertices) y = [0.435, 0.531] Modell-Einheiten,
##   Mittelpunkt 0.4832. Identisch bei character-male-e nachgemessen (2. Stichprobe, exakt
##   dieselben Werte) - beide Male ohne Kopfbedeckung; bei Modellen mit Kappe/Kapuze
##   verunreinigen deren Stoff-/Fellfarben dieselbe Blau-Heuristik, deshalb keine 13-fache
##   Stichprobe. Das "head"-Bone sitzt bei allen vier stichprobenartig geprüften Modellen
##   (male-a, male-c, female-a, character-employee) exakt gleich (0.34325) - das Grundskelett
##   und damit vermutlich auch die Augenposition sind über die ganze Charakterreihe hinweg
##   geteilt, nur Frisur/Kopfbedeckung variieren obendrauf.
##   Weltmaß: 0.4832 * CHARACTER_SCALE(2.0) = 0.9664 m ab Boden. Der Spieler-Ursprung liegt
##   bei stehender Kapsel PLAYER_CAPSULE_HEIGHT/2 = 0.7 m über dem Boden (Kapselmitte ==
##   Spielerursprung, siehe setup_player() in main.gd) - camera.position.y wird direkt darauf
##   addiert, also: 0.9664 - 0.7 = 0.2664.
## Die Augen dieses sehr blockig-großköpfigen Charaktermodells sitzen damit bei nur ~72 % der
## Gesamtfigurgröße (Kopf allein ist fast die Hälfte der Körperhöhe) statt der ~93 % eines
## real proportionierten Menschen - kein Rechenfehler, sondern die tatsächliche Anatomie
## dieses Low-Poly-Modells.
const CAMERA_BASE_HEIGHT = 0.266

const THIRD_PERSON_DISTANCE = 3.2
const THIRD_PERSON_HEIGHT = 1.3
# Sichtebene 2 enthält den eigenen Charakter - in Ego-Sicht ausgeblendet, sonst sieht man sich von innen
const CULL_MASK_FIRST_PERSON = 1048573
const CULL_MASK_THIRD_PERSON = 1048575

# Sprint: eigene Konstante statt speed_multiplier zu überschreiben - der gehört den
# Laufschuhen (apply_upgrade("boots") in main.gd). Beide stapeln sich multiplikativ,
# siehe current_speed in _physics_process().
const SPRINT_MULTIPLIER = 1.4
# Ducken bremst deutlich statt nur "etwas": Sobald Tiere sich nur geduckt näher heranlassen
# (GDD Abschnitt 5, "Ducken trifft auf scheue Tiere"), würde kostenloses Ducken zum neuen
# Normalzustand - man würde die Hocke einfach dauerhaft halten. Erst die spürbare
# Langsamkeit macht Anschleichen zu einer echten Entscheidung.
const CROUCH_MULTIPLIER = 0.45

const STAMINA_MAX = 8.0
const STAMINA_DRAIN_PER_SECOND = 1.0
const STAMINA_REGEN_PER_SECOND = 0.6
# Regeneration setzt erst nach dieser Pause nach dem Loslassen der Sprint-Taste ein - ohne
# sie würde sich der Vorrat beim kurzen Antippen fast ständig wieder auffüllen.
const STAMINA_REGEN_DELAY = 0.8
# Bei leerem Vorrat gibt's Zwangs-Gehen, bis wieder ein Viertel da ist - ohne diese Schwelle
# entsteht Stotter-Sprinten (Taste halten, Sprint schaltet jeden Frame kurz ab und wieder an).
const STAMINA_SPRINT_UNLOCK_RATIO = 0.25

## Wie CAMERA_BASE_HEIGHT gemessen statt geschätzt: Die "crouch"-Animation senkt das
## head-Bone tatsächlich ab (per AnimationPlayer.seek() ausgelesen, an vier verschiedenen
## Modellen identisch: male-a, male-c, female-a, character-employee) - idle y=0.34325,
## crouch y=0.256989, Delta 0.086261 Modell-Einheiten = 0.172522 m bei CHARACTER_SCALE.
## Dieser gemessene Kamerahub wird von der neuen CAMERA_BASE_HEIGHT abgezogen statt (wie
## vorher) eine eigene, unabhängig geschätzte Zahl zu verdrahten:
##   0.266 - 0.172522 = 0.093 (gerundet)
## Ergebnis geduckt: Kamera bei 0.7 + 0.093 = 0.793 m Welthöhe, satte 10,7 cm UNTER der
## geduckten Kapsel-Oberkante (0.9 m, CROUCH_CAPSULE_HEIGHT) - vorher lag sie 30 cm DARÜBER.
## Der Kamerahub beim Ducken fällt dadurch kleiner aus als vorher (0.173 statt 0.35 m) - das
## ist eine Folge des echten Messwerts, keine gewollte Abschwächung des Duckens. Die
## Kollisionskapsel schrumpft weiterhin um 0.5 m, nur die Kamera hebt sich nicht mehr so
## deutlich davon ab. Nebeneffekt geprüft: Die Schwelle des vorbestehenden `V`-Sicht-Fehlers
## (Kamera taucht beim Aufwärtsblick unter den Boden) wird dadurch beim Ducken nicht
## schlimmer, sondern minimal entschärft - crouch_drop in update_camera() fällt jetzt kleiner
## aus (0.173 statt 0.35), die dritte-Person-Kamera sitzt geduckt also höher als vorher.
const CROUCH_CAMERA_HEIGHT = 0.093
# ~0.15s bis zur Zielhöhe - ein harter Sprung beim Ducken wirkt wie ein Ruck.
const CROUCH_CAMERA_LERP_SPEED = 20.0
# Geduckt schleicht man, man marschiert nicht - Kopfwackeln also schwächer und langsamer.
const CROUCH_BOB_FREQUENCY_FACTOR = 0.5
const CROUCH_BOB_AMPLITUDE_FACTOR = 0.5

# Höhe, auf die die Kapsel beim Ducken schrumpft. Der Versatz nach unten, der die Unterkante
# am Boden hält, wird in update_crouch_collision() aus dieser Höhe und der Stehhöhe
# hergeleitet statt als eigene Konstante hingeschrieben - er ist exakt die halbe
# Höhendifferenz (Godot schrumpft die Kapsel sonst symmetrisch um ihre Mitte, die Unterkante
# hebt sich um die halbe Differenz an, der Spieler würde beim Ducken kurz über dem Boden
# schweben). Eine separate Konstante hätte diese Abhängigkeit verdeckt und wäre bei einer
# Änderung von CROUCH_CAPSULE_HEIGHT stillschweigend falsch geworden.
const CROUCH_CAPSULE_HEIGHT = 0.9

@onready var camera = $Camera3D
@onready var pickup_area = $PickupArea
@onready var collision_shape: CollisionShape3D = $CollisionShape3D

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var bob_time = 0.0
var third_person = false
var input_enabled = true
var speed_multiplier = 1.0
var animation_player: AnimationPlayer
var current_animation = ""

# Stehhöhe/Versatz der Kapsel kommen aus main.gd's setup_player() - die Kapselform wird dort
# gesetzt, bevor der Spieler in den Baum kommt, _ready() liest hier also einen fertigen Wert
# aus statt PLAYER_CAPSULE_HEIGHT (main.gd) hier ein zweites Mal fest zu verdrahten.
var standing_capsule_height = 0.0
var standing_shape_offset_y = 0.0
var camera_height = CAMERA_BASE_HEIGHT

var stamina = STAMINA_MAX
var stamina_locked = false
var stamina_regen_delay_timer = 0.0
var is_sprinting = false
var is_crouching = false

const FOOTSTEP_SOUNDS = [
	preload("res://assets/kenney_impact_sounds/Audio/footstep_grass_000.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/footstep_grass_001.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/footstep_grass_002.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/footstep_grass_003.ogg"),
	preload("res://assets/kenney_impact_sounds/Audio/footstep_grass_004.ogg"),
]
## Meter pro Schritt: 1,8 m ergibt bei Gehtempo 6 m/s gut 3 Schritte pro Sekunde, im Sprint
## (8,4 m/s) etwa 4,7 - VORSCHLAG, im Spiel nicht gehört. Leise (-14 dB), geduckt noch -6 dB.
const STEP_LENGTH = 1.8
const FOOTSTEP_DB = -14.0
const FOOTSTEP_CROUCH_DB = -6.0
var step_distance = 0.0
var footstep_player: AudioStreamPlayer

const LOOPING_ANIMATIONS =["idle", "walk", "sprint", "fall", "crouch"]

## Die Sprunggeste ist im Modell 0,50 s lang, die Fallschleife 0,33 s (aus den GLB-Daten
## gelesen, nicht geschätzt). Der Aufstieg dauert nur noch 0,255 s - die Geste käme also
## nur zur Hälfte, bevor der Zustand nach "fall" wechselt. Doppeltes Abspieltempo bringt sie
## wieder zur Deckung mit der Flugbahn. Die Fallschleife bleibt bei einfachem Tempo: Sie
## läuft in 0,333 s einmal durch und der Abstieg dauert 0,361 s - das passt von selbst,
## und beim längeren Fall von einem Hügel wiederholt sie sich, dafür ist sie eine Schleife.
const ANIMATION_SPEEDS = {"jump": 2.0}

func set_animation_player(player_node: AnimationPlayer):
	animation_player = player_node
	# glTF-Animationen laufen standardmäßig einmal durch - Dauerzustände müssen loopen
	for anim_name in LOOPING_ANIMATIONS:
		if animation_player.has_animation(anim_name):
			animation_player.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR
	play_character_animation("idle")

func play_character_animation(anim_name: String):
	if animation_player == null or current_animation == anim_name:
		return
	if not animation_player.has_animation(anim_name):
		return
	current_animation = anim_name
	animation_player.play(anim_name, -1, ANIMATION_SPEEDS.get(anim_name, 1.0))

## Einmalige Geste, danach zurück in den Dauerzustand
func play_pickup_gesture():
	if animation_player == null or not animation_player.has_animation("pick-up"):
		return
	animation_player.play("pick-up")
	current_animation = "pick-up"

func update_animation_state(is_moving: bool):
	# Eine laufende Aufsammel-Geste nicht unterbrechen
	if current_animation == "pick-up" and animation_player != null and animation_player.is_playing():
		return

	if not is_on_floor():
		play_character_animation("jump" if velocity.y > 0.5 else "fall")
	elif is_crouching:
		# Dauerpose, auch in Bewegung - unter den 32 Modellanimationen gibt es keinen eigenen
		# Duck-Lauf-Zyklus (nachgesehen, nicht geraten). In V-Sicht rutscht der Charakter beim
		# Vorwärtsducken deshalb sichtbar über den Boden - laut Auftrag bewusst in Kauf genommen.
		play_character_animation("crouch")
	elif is_moving:
		# Ersetzt den bisherigen speed_multiplier > 1.2 - Check: der spielte mit gekauften
		# Laufschuhen die Sprint-Animation dauerhaft, auch im reinen Schritttempo.
		play_character_animation("sprint" if is_sprinting else "walk")
	else:
		play_character_animation("idle")

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	camera.cull_mask = CULL_MASK_FIRST_PERSON
	if collision_shape.shape is CapsuleShape3D:
		standing_capsule_height = collision_shape.shape.height
		standing_shape_offset_y = collision_shape.position.y
	# player.tscn hat als Node-Default noch y=0.85 stehen (der alte, ungemessene Wert) - ohne
	# diese Zeile stünde die Kamera für den allerersten Frame dort, bevor update_camera() sie
	# erstmals auf camera_height korrigiert. Kein Tscn-Edit nötig, das hier reicht.
	camera.position.y = camera_height

func _input(event):
	if not input_enabled:
		return

	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)

	# ESC wird vom Hauptskript behandelt (öffnet die Einstellungen)
	if event is InputEventKey and event.pressed and not event.is_echo():
		if event.keycode == KEY_V:
			toggle_view_mode()

func toggle_view_mode():
	third_person = not third_person
	camera.cull_mask = CULL_MASK_THIRD_PERSON if third_person else CULL_MASK_FIRST_PERSON

func _process(_delta):
	if not input_enabled:
		return
	if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
		if Input.is_action_pressed("ui_accept"):
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta):
	# Schwerkraft wirkt immer, auch wenn die Steuerung pausiert ist. Einmal ausgewertet,
	# weil die Stamina-Logik weiter unten auch wissen muss, ob wir (noch) am Boden waren.
	var was_on_floor = is_on_floor()
	if not was_on_floor:
		# Am Scheitelpunkt (velocity.y == 0) gilt bereits der Fallwert - der Umschlag liegt
		# damit genau dort, wo der Aufstieg endet, und nicht einen Frame daneben.
		var rising = velocity.y > 0.0
		var multiplier = GRAVITY_MULTIPLIER_RISING if rising else GRAVITY_MULTIPLIER_FALLING
		velocity.y -= gravity * multiplier * delta

	var direction = Vector3.ZERO
	var sprint_key_held = false
	var crouch_key_held = false

	if input_enabled:
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = JUMP_VELOCITY

		var input_dir = Vector2.ZERO
		if Input.is_key_pressed(KEY_W):
			input_dir.y -= 1
		if Input.is_key_pressed(KEY_S):
			input_dir.y += 1
		if Input.is_key_pressed(KEY_A):
			input_dir.x -= 1
		if Input.is_key_pressed(KEY_D):
			input_dir.x += 1

		direction = (transform.basis * Vector3(input_dir.normalized().x, 0, input_dir.normalized().y))

		# Roh über is_key_pressed statt einer Toggle-Action: beide Tasten werden gehalten,
		# nicht umgeschaltet - ein Umschalt-Zustand könnte einen unter einem Vorsprung
		# geduckt festsetzen, wenn man vergisst, ihn wieder zu lösen.
		sprint_key_held = Input.is_key_pressed(KEY_SHIFT)
		crouch_key_held = Input.is_key_pressed(KEY_CTRL)

	is_crouching = crouch_key_held

	# Sprint-Zustand für Tempo (und Animation): Taste gehalten + Bewegungswunsch + nicht
	# gesperrt - bewusst OHNE on_floor. Ein Sprint, der in der Luft gratis ist, macht
	# Springen zum Kosten-Halbierer (Hüpf-Exploit); ein Sprint, der in der Luft das Tempo
	# verliert, lässt es beim Sprintsprung mitten in der Flugbahn einbrechen und beim
	# Aufsetzen zurückschnappen (is_on_floor() flackert an Hügelkanten zusätzlich bei
	# Sprinttempo). Muss VOR move_and_slide() stehen, weil current_speed daraus die
	# velocity setzt, die move_and_slide() erst verarbeitet - die Ausdauerkosten dagegen
	# brauchen das Ergebnis von move_and_slide() und werden deshalb weiter unten,
	# nach dem Aufruf, verbucht (siehe update_stamina()).
	is_sprinting = sprint_key_held and direction.length() > 0 and not stamina_locked

	var current_speed = SPEED * speed_multiplier
	if is_sprinting:
		current_speed *= SPRINT_MULTIPLIER
	if is_crouching:
		current_speed *= CROUCH_MULTIPLIER

	if direction.length() > 0:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed * 0.2)
		velocity.z = move_toward(velocity.z, 0, current_speed * 0.2)

	move_and_slide()

	# Erst jetzt steht fest, ob der Sprintwunsch von oben auch zu echtem Vorankommen
	# geführt hat - Shift+W gegen eine Hauswand oder die Zaunbarriere kostet damit nichts
	# mehr, obwohl 0 m/s Fortschritt herauskommen.
	var actually_moving = Vector2(velocity.x, velocity.z).length() > 0.01
	update_stamina(delta, sprint_key_held, actually_moving)

	var is_moving = direction.length() > 0 and is_on_floor()
	update_camera_height(delta)
	update_camera(delta, is_moving)
	update_animation_state(is_moving)
	update_crouch_collision()
	update_footsteps(delta, is_moving)

	pickup_area.global_position = global_position

## Schritte laufen über die zurückgelegte Strecke, nicht über einen Zeitgeber: Gehen, Sprint
## (SPRINT_MULTIPLIER) und Ducken ergeben so von selbst den passenden Takt. Gezählt wird die
## tatsächliche waagerechte Geschwindigkeit nach move_and_slide() - gegen eine Wand laufen
## macht keine Schritte. is_moving (Eingabe + am Boden) hält Luft und Ausrollen heraus.
func update_footsteps(delta: float, is_moving: bool):
	if not is_moving or not input_enabled:
		# Nach dem Stehen soll der erste Schritt nicht sofort fallen, sondern nach halber Strecke.
		step_distance = STEP_LENGTH * 0.5
		return
	step_distance += Vector2(velocity.x, velocity.z).length() * delta
	if step_distance < STEP_LENGTH:
		return
	step_distance = 0.0
	if footstep_player == null:
		footstep_player = AudioStreamPlayer.new()
		footstep_player.bus = "SFX"
		add_child(footstep_player)
	footstep_player.stream = FOOTSTEP_SOUNDS.pick_random()
	footstep_player.volume_db = FOOTSTEP_DB + (FOOTSTEP_CROUCH_DB if is_crouching else 0.0)
	footstep_player.pitch_scale = randf_range(0.92, 1.08)
	footstep_player.play()

## Ausdauerkosten hängen an der tatsächlichen waagerechten Bewegung NACH move_and_slide(),
## nicht am Eingabewunsch davor (siehe Aufruf in _physics_process()) - im Stehen die Taste
## halten oder gegen eine Wand sprinten kostet damit nichts. Für die Tempoberechnung zählt
## weiterhin der Eingabewunsch (is_sprinting, weiter oben gesetzt); zwei getrennte Signale
## für denselben Tastendruck, weil das eine vor, das andere erst nach move_and_slide()
## feststeht. Bewusst OHNE on_floor-Bedingung, siehe Kommentar an is_sprinting oben - wer im
## Sprung sprintet, zahlt weiter dafür. Regeneration setzt erst STAMINA_REGEN_DELAY nach dem
## Ende des Verbrauchs ein, und bei leerem Vorrat gibt's Zwangs-Gehen, bis
## STAMINA_SPRINT_UNLOCK_RATIO wieder erreicht ist.
func update_stamina(delta: float, sprint_key_held: bool, actually_moving: bool):
	var draining = sprint_key_held and actually_moving and not stamina_locked

	# Der Regenerations-Timer darf nur laufen, solange auch wirklich verbraucht wird - nicht
	# schon, wenn die Taste nur gehalten wird. Sonst hält eine dauerhaft gedrückte Shift-Taste
	# bei leerem Vorrat (stamina_locked, draining also false) den Timer für immer auf
	# STAMINA_REGEN_DELAY fest, weil sprint_key_held weiterhin true ist - die Regeneration
	# griffe nie, das Zwangs-Gehen wäre dauerhaft statt nur ein Zyklus (regenerieren bis 25%,
	# kurz sprinten, wieder gesperrt). Das Stotter-Sprinten, gegen das
	# STAMINA_SPRINT_UNLOCK_RATIO weiter unten gebaut ist, flackert pro Frame; dieser Zyklus
	# hier läuft über Sekunden - beides unterschiedliche Probleme, beide gewollt gelöst.
	if draining:
		stamina_regen_delay_timer = STAMINA_REGEN_DELAY
	else:
		stamina_regen_delay_timer = max(stamina_regen_delay_timer - delta, 0.0)

	if draining:
		stamina = max(stamina - STAMINA_DRAIN_PER_SECOND * delta, 0.0)
	elif stamina_regen_delay_timer <= 0.0:
		stamina = min(stamina + STAMINA_REGEN_PER_SECOND * delta, STAMINA_MAX)

	if stamina <= 0.0:
		stamina_locked = true
	elif stamina_locked and stamina >= STAMINA_MAX * STAMINA_SPRINT_UNLOCK_RATIO:
		stamina_locked = false

## Passt die Spielerkapsel ans Ducken an, siehe Kommentar an CROUCH_CAPSULE_HEIGHT.
func update_crouch_collision():
	if not (collision_shape.shape is CapsuleShape3D):
		return
	# standing_capsule_height wird in _ready() aus der von main.gd:setup_player() gesetzten
	# Form gelesen und ist nur 0.0, wenn diese Zuweisung fehlschlägt oder die Reihenfolge
	# dort verändert wurde (siehe Kommentar dort). Ohne diesen Ausstieg würde hier jeden
	# Frame ungeprüft eine Kapselhöhe von 0 geschrieben - der Spieler stünde ohne Kollision
	# da, und weil der Wert laufend neu gesetzt wird, hilft auch kein späteres Korrigieren.
	if standing_capsule_height <= 0.0:
		return
	if is_crouching:
		collision_shape.shape.height = CROUCH_CAPSULE_HEIGHT
		# Halbe Höhendifferenz nach unten, damit die Unterkante am Boden bleibt statt sich
		# beim Schrumpfen um die Kapselmitte anzuheben - siehe Kommentar an
		# CROUCH_CAPSULE_HEIGHT. Godot klemmt CapsuleShape3D.height zudem stillschweigend auf
		# mindestens 2 * radius (hier 0.64) - ein Duckwert darunter würde diese Rechnung
		# unsichtbar verfälschen.
		collision_shape.position.y = standing_shape_offset_y + (standing_capsule_height - CROUCH_CAPSULE_HEIGHT) * -0.5
	else:
		collision_shape.shape.height = standing_capsule_height
		collision_shape.position.y = standing_shape_offset_y

func update_camera_height(delta):
	var target_height = CROUCH_CAMERA_HEIGHT if is_crouching else CAMERA_BASE_HEIGHT
	camera_height = lerp(camera_height, target_height, delta * CROUCH_CAMERA_LERP_SPEED)

func update_camera(delta, is_walking):
	if third_person:
		# Kamera kreist um den Charakter, steigt beim Nach-unten-Schauen. Derselbe gelerpte
		# Höhenunterschied wie in Ego-Sicht wird abgezogen, damit sich Ducken in beiden
		# Sichten konsistent anfühlt (V-Sicht hängt sonst nicht an camera_height).
		var pitch = camera.rotation.x
		var crouch_drop = CAMERA_BASE_HEIGHT - camera_height
		camera.position = Vector3(
			0,
			THIRD_PERSON_HEIGHT - crouch_drop - sin(pitch) * THIRD_PERSON_DISTANCE,
			cos(pitch) * THIRD_PERSON_DISTANCE
		)
		return

	# Geduckt schleicht man, man marschiert nicht - Kopfwackeln wird schwächer und langsamer
	var bob_frequency = BOB_FREQUENCY * (CROUCH_BOB_FREQUENCY_FACTOR if is_crouching else 1.0)
	var bob_amplitude = BOB_AMPLITUDE * (CROUCH_BOB_AMPLITUDE_FACTOR if is_crouching else 1.0)

	if is_walking:
		bob_time += delta * bob_frequency
		camera.position.y = camera_height + sin(bob_time) * bob_amplitude
		camera.position.x = cos(bob_time * 0.5) * bob_amplitude * 0.5
		camera.position.z = 0.0
	else:
		bob_time = 0.0
		camera.position.y = lerp(camera.position.y, camera_height, delta * 8.0)
		camera.position.x = lerp(camera.position.x, 0.0, delta * 8.0)
		camera.position.z = lerp(camera.position.z, 0.0, delta * 8.0)
