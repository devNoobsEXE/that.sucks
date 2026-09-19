extends CharacterBody3D

const SPEED = 8.0
const JUMP_VELOCITY = 5.0

var mouse_sensitivity = 0.003
const BOB_FREQUENCY = 7.0
const BOB_AMPLITUDE = 0.06
const CAMERA_BASE_HEIGHT = 0.85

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

const CROUCH_CAMERA_HEIGHT = 0.5
# ~0.15s bis zur Zielhöhe - ein harter Sprung beim Ducken wirkt wie ein Ruck.
const CROUCH_CAMERA_LERP_SPEED = 20.0
# Geduckt schleicht man, man marschiert nicht - Kopfwackeln also schwächer und langsamer.
const CROUCH_BOB_FREQUENCY_FACTOR = 0.5
const CROUCH_BOB_AMPLITUDE_FACTOR = 0.5

# Höhe, auf die die Kapsel beim Ducken schrumpft, plus der Versatz nach unten, der die
# Unterkante am Boden hält (siehe update_crouch_collision()). Ohne den Versatz schrumpft die
# Kapsel symmetrisch um ihre Mitte, die Unterkante hebt sich um die halbe Höhendifferenz an -
# der Spieler würde beim Ducken kurz über dem Boden schweben.
const CROUCH_CAPSULE_HEIGHT = 0.9
const CROUCH_SHAPE_OFFSET_Y = -0.25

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

const LOOPING_ANIMATIONS = ["idle", "walk", "sprint", "fall", "crouch"]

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
	animation_player.play(anim_name)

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
		velocity.y -= gravity * delta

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
	update_stamina(delta, sprint_key_held, direction.length() > 0, was_on_floor)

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

	var is_moving = direction.length() > 0 and is_on_floor()
	update_camera_height(delta)
	update_camera(delta, is_moving)
	update_animation_state(is_moving)
	update_crouch_collision()

	pickup_area.global_position = global_position

## Sprint kostet Ausdauer, aber nur beim tatsächlichen Sprinten (Taste gehalten, Spieler
## bewegt sich wirklich, steht am Boden) - im Stehen die Taste halten oder in der Luft
## sprinten kostet nichts. Regeneration setzt erst STAMINA_REGEN_DELAY nach dem Loslassen
## der Taste ein, und bei leerem Vorrat gibt's Zwangs-Gehen, bis STAMINA_SPRINT_UNLOCK_RATIO
## wieder erreicht ist.
func update_stamina(delta: float, sprint_key_held: bool, wants_to_move: bool, on_floor: bool):
	var actually_sprinting = sprint_key_held and wants_to_move and on_floor and not stamina_locked

	if sprint_key_held:
		stamina_regen_delay_timer = STAMINA_REGEN_DELAY
	else:
		stamina_regen_delay_timer = max(stamina_regen_delay_timer - delta, 0.0)

	if actually_sprinting:
		stamina = max(stamina - STAMINA_DRAIN_PER_SECOND * delta, 0.0)
	elif stamina_regen_delay_timer <= 0.0:
		stamina = min(stamina + STAMINA_REGEN_PER_SECOND * delta, STAMINA_MAX)

	if stamina <= 0.0:
		stamina_locked = true
	elif stamina_locked and stamina >= STAMINA_MAX * STAMINA_SPRINT_UNLOCK_RATIO:
		stamina_locked = false

	is_sprinting = actually_sprinting

## Passt die Spielerkapsel ans Ducken an, siehe Kommentar an CROUCH_CAPSULE_HEIGHT.
func update_crouch_collision():
	if not (collision_shape.shape is CapsuleShape3D):
		return
	if is_crouching:
		collision_shape.shape.height = CROUCH_CAPSULE_HEIGHT
		collision_shape.position.y = standing_shape_offset_y + CROUCH_SHAPE_OFFSET_Y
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
