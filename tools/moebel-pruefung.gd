extends SceneTree
# Möbelprüfung je Haus (läuft ohne Fenster): Fenstertreffer (Möbel vor Fensterzellen, Fensterbank
# der Holzwände), Überlappungen, Abstand Bett zu Tisch/Stuhl/Bank (unter 1 m wird gemeldet),
# Begehbarkeit mit der Spielerkapsel (Radius 0,32 m) von der Tür zu Raummitte und zu den großen
# Möbeln. Aus game/:
#   godot --headless --path . --script ../tools/moebel-pruefung.gd -- 0 1 2 3 4 5 6 7
# Argumente: Haus-Indizes (7 = Einsiedlerhütte). Zeilen mit ">>" sind Befunde. "Tisch x Stuhl"
# und Teppiche/Bücher sind gewollte Überlappungen. Fensterbank-Maße (0,13 m tief, 0,65...0,78 bzw.
# 0,52...0,65 m hoch) und Öffnungen (ab 0,65 m) stehen im Kopf von HOUSE_FURNITURE in main.gd.
var main
var frame = 0
const R = 0.32
func _initialize():
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
func house_root(h):
	for c in main.get_children():
		if c is Node3D and c.get_child_count() > 10 and c.position.is_equal_approx(h.pos) and absf(c.rotation.y - h.facing) < 1e-4:
			return c
	return null
func rect_dist(a: Rect2, b: Rect2) -> float:
	var dx = maxf(maxf(a.position.x - b.end.x, b.position.x - a.end.x), 0.0)
	var dy = maxf(maxf(a.position.y - b.end.y, b.position.y - a.end.y), 0.0)
	return sqrt(dx * dx + dy * dy)
func xz(bb: AABB) -> Rect2:
	return Rect2(bb.position.x, bb.position.z, bb.size.x, bb.size.z)
func _process(delta):
	frame += 1
	if frame < 5: return false
	var args = OS.get_cmdline_user_args()
	for a in args:
		var hi = int(a)
		var h = main.house_data[hi] if hi < main.house_data.size() else main.hermit_house
		var hr = house_root(h)
		var w: int = h.w
		var hx = w * 2.6 / 2.0 - 0.26
		var hz = 2.34
		var items = []
		var sills = []
		for c in hr.get_children():
			if c.get_child_count() == 0: continue
			var first = c.get_child(0)
			var nm = String(first.name) if c is Node3D and not (c is MeshInstance3D) else ""
			var sf = c.scene_file_path.get_file()
			if sf == "wall-wood-window-small.glb" or sf == "wall-wood-window-round.glb":
				var small = sf == "wall-wood-window-small.glb"
				var box = AABB(Vector3(0.35, 0.25 if small else 0.2, -0.13 if small else -0.11), Vector3(0.05, 0.05, 0.26 if small else 0.22))
				sills.append({"name": sf, "bb": c.transform * box})
			elif first.scene_file_path.contains("kenney_furniture_kit"):
				var piece = first
				var bb = (c.transform * piece.transform) * main.node_mesh_aabb(piece)
				if bb.size.length() < 0.05: continue
				items.append({"name": piece.scene_file_path.get_file().get_basename(), "bb": bb, "level": 1 if c.position.y > 1.3 else 0, "collide": c.get_child_count() > 2 and c.get_child(c.get_child_count() - 1) is StaticBody3D})
		print("##### Haus ", hi, " w=", w, " Tuer x=%.2f" % ((h.door + 0.5 - w / 2.0) * 2.6), " innen x +-%.2f z +-%.2f" % [hx, hz])
		for it in items:
			var b: AABB = it.bb
			print("  %-18s L%d  x %.2f..%.2f  z %.2f..%.2f  y %.2f..%.2f %s" % [it.name, it.level, b.position.x, b.end.x, b.position.z, b.end.z, b.position.y, b.end.y, "K" if it.collide else ""])
		for s in sills:
			var q: AABB = s.bb
			print("  Fensterbank ", s.name, " x %.2f..%.2f z %.2f..%.2f y %.2f..%.2f" % [q.position.x, q.end.x, q.position.z, q.end.z, q.position.y, q.end.y])
		# Fensteröffnungen aus den Wandlisten: Kiste vor der Fläche (0,2 m tief), Höhe 0,65...1,95 m
		var floors: int = h.style.get("floors", 1)
		var wins = []
		for lvl in range(floors):
			for i in range(w):
				for j in range(2):
					var cx = (i + 0.5 - w / 2.0) * 2.6
					var cz = (j + 0.5 - 1.0) * 2.6
					var es = []
					if j == 1: es.append("front")
					if j == 0: es.append("back")
					if i == 0: es.append("left")
					if i == w - 1: es.append("right")
					for e in es:
						var sp = main.house_wall_spec(h, e, i, j, lvl)
						if sp in ["window", "small", "round", "shutters"]:
							var y0 = 0.65 + 2.6 * lvl
							var bx = AABB()
							match e:
								"back": bx = AABB(Vector3(cx - 0.45, y0, -hz), Vector3(0.9, 1.3, 0.2))
								"front": bx = AABB(Vector3(cx - 0.45, y0, hz - 0.2), Vector3(0.9, 1.3, 0.2))
								"left": bx = AABB(Vector3(-hx, y0, cz - 0.45), Vector3(0.2, 1.3, 0.9))
								"right": bx = AABB(Vector3(hx - 0.2, y0, cz - 0.45), Vector3(0.2, 1.3, 0.9))
							wins.append({"name": e + ":" + sp + " L" + str(lvl), "bb": bx})
		for wn in wins:
			var wb: AABB = wn.bb
			print("  Fenster ", wn.name, " x %.2f..%.2f z %.2f..%.2f" % [wb.position.x, wb.end.x, wb.position.z, wb.end.z])
			for it in items:
				if overlap3(wb, it.bb, 0.0):
					print("  >> VOR FENSTER: ", wn.name, " <- ", it.name)
		# Fensterbank-Treffer
		for s in sills:
			for it in items:
				var sb: AABB = s.bb
				var ib: AABB = it.bb
				if overlap3(sb, ib, -0.04):
					print("  >> FENSTERBANK: ", s.name, " Sill x %.2f..%.2f z %.2f..%.2f y %.2f trifft %s (Etage %d)" % [sb.position.x, sb.end.x, sb.position.z, sb.end.z, sb.position.y, it.name, it.level])
		# Abstand Bett <-> Tisch/Stuehle/Schreibtisch
		for a1 in items:
			if not a1.name.begins_with("bed"): continue
			for b1 in items:
				if b1.level != a1.level: continue
				if b1.name.begins_with("table") or b1.name == "chair" or b1.name == "desk" or b1.name == "chairDesk" or b1.name == "bench":
					var d = rect_dist(xz(a1.bb), xz(b1.bb))
					if d < 1.0:
						print("  >> ABSTAND Bett-%s: %.2f m (%s)" % [b1.name, d, "L%d" % a1.level])
		# Ueberlappungen
		for i in range(items.size()):
			for j in range(i + 1, items.size()):
				var p = items[i]; var q = items[j]
				if p.level != q.level: continue
				var skip = false
				for nm in ["rug", "books"]:
					if p.name.begins_with(nm) or q.name.begins_with(nm): skip = true
				if skip: continue
				var bi: AABB = p.bb; var bj: AABB = q.bb
				if overlap3(bi, bj, 0.01):
					print("  >> UEBERLAPP: ", p.name, " x ", q.name)
		# Begehbarkeit: Raster 0.1 m
		var step = 0.1
		var nx = int(hx * 2.0 / step) + 1
		var nz = int(hz * 2.0 / step) + 1
		var blocked = {}
		var rects = []
		for it in items:
			if it.level == 0 and it.collide:
				rects.append(xz(it.bb).grow(R))
		for ix in range(nx):
			for iz in range(nz):
				var px = -hx + ix * step
				var pz = -hz + iz * step
				var bl = false
				if px < -hx + R - 0.001 or px > hx - R + 0.001 or pz < -hz + R - 0.001 or pz > hz - R + 0.001:
					bl = true
				for r in rects:
					if r.has_point(Vector2(px, pz)):
						bl = true
						break
				blocked[Vector2i(ix, iz)] = bl
		var door_x = (h.door + 0.5 - w / 2.0) * 2.6
		var start = Vector2i(int(round((door_x + hx) / step)), int(round((hz - R - 0.05 + hz) / step)))
		var reach = {}
		var queue = [start]
		if blocked.get(start, true):
			print("  >> Startpunkt blockiert! ", start)
		reach[start] = true
		while queue.size() > 0:
			var cur = queue.pop_front()
			for d in [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]:
				var n2 = cur + d
				if blocked.has(n2) and not blocked[n2] and not reach.has(n2):
					reach[n2] = true
					queue.append(n2)
		var targets = [["Raummitte", Vector2(0, 0)]]
		for it in items:
			if it.level != 0: continue
			if it.name.begins_with("lamp") or it.name.begins_with("cabinet") or it.name.begins_with("bed") or it.name.begins_with("book") or it.name.begins_with("desk") or it.name.begins_with("table") or it.name.begins_with("sideTable"):
				var r2 = xz(it.bb)
				# Punkt 0.5 m neben dem Moebel in Raumrichtung: probiere vier Seiten, eine muss erreichbar sein
				var okp = false
				var cands = [Vector2(r2.get_center().x, r2.end.y + 0.45), Vector2(r2.position.x - 0.45, r2.get_center().y), Vector2(r2.end.x + 0.45, r2.get_center().y), Vector2(r2.get_center().x, r2.position.y - 0.45)]
				for cpt in cands:
					var k = Vector2i(int(round((cpt.x + hx) / step)), int(round((cpt.y + hz) / step)))
					if reach.has(k): okp = true
				if not okp:
					print("  >> NICHT ERREICHBAR: ", it.name)
		for tg in targets:
			var k = Vector2i(int(round((tg[1].x + hx) / step)), int(round((tg[1].y + hz) / step)))
			if not reach.has(k):
				print("  >> NICHT ERREICHBAR: ", tg[0])
		# engste Stelle: Anteil erreichbarer Raumflaeche
		var free = 0
		for k in blocked: if not blocked[k]: free += 1
		print("  erreichbar: %d von %d freien Rasterpunkten" % [reach.size(), free])
	quit()
	return true
# Ueberlappung zweier Kisten; shrink > 0 schrumpft beide, < 0 vergroessert (Toleranz)
func overlap3(a: AABB, b: AABB, shrink: float) -> bool:
	for ax in range(3):
		var lo = maxf(a.position[ax], b.position[ax]) + shrink
		var hi = minf(a.end[ax], b.end[ax]) - shrink
		if lo >= hi:
			return false
	return true
