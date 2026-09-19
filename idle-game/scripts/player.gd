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

@onready var camera = $Camera3D
@onready var pickup_area = $PickupArea

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var bob_time = 0.0
var third_person = false
var input_enabled = true
var speed_multiplier = 1.0
var animation_player: AnimationPlayer
var current_animation = ""

const LOOPING_ANIMATIONS = ["idle", "walk", "sprint", "fall"]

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
	elif is_moving:
		play_character_animation("sprint" if speed_multiplier > 1.2 else "walk")
	else:
		play_character_animation("idle")

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	camera.cull_mask = CULL_MASK_FIRST_PERSON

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
	# Schwerkraft wirkt immer, auch wenn die Steuerung pausiert ist
	if not is_on_floor():
		velocity.y -= gravity * delta

	var direction = Vector3.ZERO
	var current_speed = SPEED * speed_multiplier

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

	if direction.length() > 0:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed * 0.2)
		velocity.z = move_toward(velocity.z, 0, current_speed * 0.2)

	move_and_slide()

	var is_moving = direction.length() > 0 and is_on_floor()
	update_camera(delta, is_moving)
	update_animation_state(is_moving)

	pickup_area.global_position = global_position

func update_camera(delta, is_walking):
	if third_person:
		# Kamera kreist um den Charakter, steigt beim Nach-unten-Schauen
		var pitch = camera.rotation.x
		camera.position = Vector3(
			0,
			THIRD_PERSON_HEIGHT - sin(pitch) * THIRD_PERSON_DISTANCE,
			cos(pitch) * THIRD_PERSON_DISTANCE
		)
		return

	if is_walking:
		bob_time += delta * BOB_FREQUENCY
		camera.position.y = CAMERA_BASE_HEIGHT + sin(bob_time) * BOB_AMPLITUDE
		camera.position.x = cos(bob_time * 0.5) * BOB_AMPLITUDE * 0.5
		camera.position.z = 0.0
	else:
		bob_time = 0.0
		camera.position.y = lerp(camera.position.y, CAMERA_BASE_HEIGHT, delta * 8.0)
		camera.position.x = lerp(camera.position.x, 0.0, delta * 8.0)
		camera.position.z = lerp(camera.position.z, 0.0, delta * 8.0)
