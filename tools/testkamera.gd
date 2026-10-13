extends SceneTree
# Testkamera: lädt das Spiel, setzt eine Kamera in HAUSKOORDINATEN (x = entlang der Front,
# z = Tiefe, +z = Front/Tür) und speichert Bilder; gibt je Bild mittlere Helligkeit und das
# hellste Prozent aus ("LUM ..."), damit Licht-Änderungen vergleichbar sind.
# Braucht ein Fenster (kein --headless), Renderer gl_compatibility wie im Spiel. Aus game/:
#   godot --path . --resolution 1280x720 --script ../tools/testkamera.gd -- <plan.gd> <ausgabeordner>
# plan.gd: "extends RefCounted" mit  func shots() -> Array  aus Einträgen
#   {"name": "datei", "house": 0, "p": [x, y, z], "t": [x, y, z], "fov": 70.0}
# (house -1 = Weltkoordinaten, 0...6 = Index in house_data, 7 = Einsiedlerhütte), optional "lights"
# (true/false: Innenlampen schalten) und in plan.gd  func hook(main, shot, kamera)  für Zusätze
# (Spieler stellen, find_nearby_lamp() prüfen ...).
var main
var shots = []
var out_dir = ""
var frame = 0
var idx = 0
var cam: Camera3D
var plan
func _initialize():
	var args = OS.get_cmdline_user_args()
	plan = load(args[0]).new()
	shots = plan.shots()
	out_dir = args[1]
	var scene = load("res://scenes/main.tscn")
	main = scene.instantiate()
	root.add_child(main)
func house_of(i):
	if i < 0: return null
	if i >= main.house_data.size(): return main.hermit_house
	return main.house_data[i]
func _process(delta):
	frame += 1
	if frame == 5:
		main.ui_canvas.visible = false
		cam = Camera3D.new()
		cam.near = 0.03
		cam.far = 400
		root.add_child(cam)
	if frame < 10: return false
	if idx >= shots.size():
		quit()
		return true
	var s = shots[idx]
	if not s.has("_set"):
		s["_set"] = true
		var h = house_of(int(s.get("house", -1)))
		var p = Vector3(s.p[0], s.p[1], s.p[2])
		var t = Vector3(s.t[0], s.t[1], s.t[2])
		if h != null:
			var b = Basis(Vector3.UP, h.facing)
			p = h.pos + b * p
			t = h.pos + b * t
		cam.fov = s.get("fov", 70.0)
		cam.look_at_from_position(p, t)
		cam.make_current()
		if s.has("lights"):
			main.set_village_lights(bool(s.lights), "indoor")
		if plan.has_method("hook"):
			plan.hook(main, s, self)
		s["_wait"] = 6
		return false
	s["_wait"] -= 1
	if s["_wait"] > 0: return false
	var img = root.get_viewport().get_texture().get_image()
	img.save_png(out_dir + "/" + s.name + ".png")
	var sum = 0.0
	var vals = []
	for yy in range(0, img.get_height(), 4):
		for xx in range(0, img.get_width(), 4):
			var c = img.get_pixel(xx, yy)
			var l = 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			sum += l
			vals.append(l)
	vals.sort()
	print("LUM ", s.name, " mittel %.3f  p99 %.3f  max %.3f" % [sum / vals.size(), vals[int(vals.size() * 0.99)], vals[-1]])
	idx += 1
	return false
