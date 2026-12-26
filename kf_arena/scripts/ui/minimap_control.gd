class_name MinimapControl
extends Control

## Real-time tactical top-down minimap drawn directly from ArenaBuilder layout JSON.

var arena_builder: ArenaBuilder = null
var player: PlayerController = null
var wave_director: WaveDirector = null
var td_manager: TowerDefenseManager = null
var killstreak_mgr: KillstreakManager = null
var _pulse: float = 0.0
var _redraw_accum: float = 0.0

func _ready() -> void:
	custom_minimum_size = Vector2(186, 186)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func bind(p_builder: ArenaBuilder, p_player: PlayerController, p_wd: WaveDirector = null, p_td: TowerDefenseManager = null, p_ks: KillstreakManager = null) -> void:
	arena_builder = p_builder
	player = p_player
	wave_director = p_wd
	td_manager = p_td
	killstreak_mgr = p_ks

func _process(delta: float) -> void:
	_pulse += delta * 4.0
	_redraw_accum += delta
	if _redraw_accum >= 0.033:
		_redraw_accum = 0.0
		queue_redraw()

func _world_to_map(world_pos: Vector3) -> Vector2:
	var pad := 10.0
	var inner := size - Vector2(pad * 2.0, pad * 2.0)
	var min_x := -28.0
	var max_x := 28.0
	var min_z := -28.0
	var max_z := 28.0
	if arena_builder != null and arena_builder.layout_data.has("bounds"):
		var b: Dictionary = arena_builder.layout_data["bounds"]
		min_x = float(b.get("min_x", -28.0))
		max_x = float(b.get("max_x", 28.0))
		min_z = float(b.get("min_z", -28.0))
		max_z = float(b.get("max_z", 28.0))
	var nx := clampf((world_pos.x - min_x) / maxf(1.0, max_x - min_x), 0.0, 1.0)
	var nz := clampf((world_pos.z - min_z) / maxf(1.0, max_z - min_z), 0.0, 1.0)
	return Vector2(pad + nx * inner.x, pad + nz * inner.y)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.08, 0.12, 0.90), true)
	draw_rect(Rect2(Vector2.ZERO, size), UIStyle.ACCENT_CYAN * Color(1, 1, 1, 0.55), false, 2.0)

	if arena_builder == null:
		return
	var bnd: Dictionary = arena_builder.layout_data.get("bounds", {"min_x": -42.0, "max_x": 42.0, "min_z": -42.0, "max_z": 42.0})
	var span_x := maxf(1.0, float(bnd.get("max_x", 42.0)) - float(bnd.get("min_x", -42.0)))
	var span_z := maxf(1.0, float(bnd.get("max_z", 42.0)) - float(bnd.get("min_z", -42.0)))
	var scale_x := (size.x - 20.0) / span_x
	var scale_z := (size.y - 20.0) / span_z

	# Draw static layout colliders
	var boxes: Array = arena_builder.layout_data.get("box_colliders", [])
	for b in boxes:
		if not bool(b.get("minimap", false)):
			continue
		var ctr: Array = b["center"]
		var sz: Array = b["size"]
		var mp := _world_to_map(Vector3(float(ctr[0]), 0.0, float(ctr[2])))
		var mw := maxf(2.0, float(sz[0]) * scale_x)
		var mh := maxf(2.0, float(sz[2]) * scale_z)
		var kind := String(b.get("kind", "cover"))
		var col := Color(0.24, 0.30, 0.38, 0.9)
		if kind == "platform":
			col = Color(0.18, 0.34, 0.48, 0.72)
		elif kind == "wall":
			col = Color(0.32, 0.36, 0.44, 0.95)
		elif kind == "pillar":
			col = Color(0.42, 0.44, 0.50, 0.95)
		draw_rect(Rect2(mp - Vector2(mw, mh) * 0.5, Vector2(mw, mh)), col, true)

	# Ramps
	for r in arena_builder.layout_data.get("ramps", []):
		var tp: Array = r["top_pos"]
		var bp: Array = r["bottom_pos"]
		var p1 := _world_to_map(Vector3(float(bp[0]), 0.0, float(bp[2])))
		var p2 := _world_to_map(Vector3(float(tp[0]), 0.0, float(tp[2])))
		draw_line(p1, p2, UIStyle.ACCENT_AMBER * Color(1, 1, 1, 0.8), 4.0)

	# V6 Aegis TD Dual Lanes, 14 Build Pads & Aegis Fusion Core!
	if td_manager != null:
		for ln in arena_builder.layout_data.get("lanes", []):
			var wps: Array = ln.get("waypoints", [])
			var lcol_arr: Array = ln.get("color", [0.2, 0.9, 1.0])
			var lcol := Color(float(lcol_arr[0]), float(lcol_arr[1]), float(lcol_arr[2]), 0.65)
			for wi in range(wps.size() - 1):
				var a: Array = wps[wi]
				var b2: Array = wps[wi + 1]
				draw_line(_world_to_map(Vector3(float(a[0]), 0, float(a[2]))), _world_to_map(Vector3(float(b2[0]), 0, float(b2[2]))), lcol, 3.0)
		for pid in td_manager.pad_order:
			var pinfo: Dictionary = td_manager.pads[pid]
			var pp := _world_to_map(pinfo["pos"] as Vector3)
			var tw: DefenseTower = pinfo["tower"]
			if is_instance_valid(tw):
				var tcol: Color = tw.stats["accent"]
				draw_rect(Rect2(pp - Vector2(3.5, 3.5), Vector2(7.0, 7.0)), tcol, true)
			else:
				draw_arc(pp, 3.0, 0.0, TAU, 10, Color(0.35, 0.86, 1.0, 0.72), 1.4)
		var cp := _world_to_map(td_manager.core_pos)
		draw_arc(cp, 6.5 + sin(_pulse) * 1.2, 0.0, TAU, 16, UIStyle.ACCENT_CYAN, 2.0)
		draw_circle(cp, 4.5, UIStyle.ACCENT_GOLD)

	# V6 Active Attack Chopper Gunship marker
	if killstreak_mgr != null and not killstreak_mgr.active_chopper.is_empty():
		var croot = killstreak_mgr.active_chopper.get("root")
		if is_instance_valid(croot) and croot is Node3D:
			var chp := _world_to_map((croot as Node3D).global_position)
			draw_arc(chp, 5.5, 0.0, TAU, 12, UIStyle.ACCENT_CYAN, 1.8)
			draw_line(chp - Vector2(5, 0), chp + Vector2(5, 0), Color.WHITE, 1.6)
			draw_line(chp - Vector2(0, 5), chp + Vector2(0, 5), Color.WHITE, 1.6)

	# Spawn Gates: pulse ACTIVE sector breach gates bright crimson with radar ring; dim inactive gates!
	var active_gates: Array = wave_director.active_gate_ids if wave_director != null else []
	for g in arena_builder.spawn_gates:
		var gp := _world_to_map(g["pos"] as Vector3)
		var is_active := active_gates.is_empty() or active_gates.has(String(g["id"]))
		if is_active:
			var ring_r := 6.0 + (sin(_pulse * 1.6) * 0.5 + 0.5) * 4.5
			draw_arc(gp, ring_r, 0.0, TAU, 16, UIStyle.ACCENT_CRIMSON * Color(1, 1, 1, 0.72), 1.8)
			draw_circle(gp, 4.2, UIStyle.ACCENT_CRIMSON)
		else:
			draw_circle(gp, 2.6, Color(0.32, 0.36, 0.44, 0.75))

	# Active pickups
	for pad in arena_builder.pickup_nodes:
		if not bool(pad["active"]):
			continue
		var pp := _world_to_map(pad["pos"] as Vector3)
		var pcol := UIStyle.ACCENT_AMBER if String(pad["type"]) == "ammo" else UIStyle.ACCENT_MINT
		draw_circle(pp, 2.8 + sin(_pulse) * 0.7, pcol)

	# Jump Pads (violet kinetic rings)
	for jp in arena_builder.jump_pad_nodes:
		var jpos := _world_to_map(jp["pos"] as Vector3)
		draw_arc(jpos, 3.8 + sin(_pulse * 1.4) * 0.8, 0.0, TAU, 12, Color(0.72, 0.36, 1.0, 0.85), 1.6)

	# Friendly Deployable Sentry Turrets (amber triangles + faint fire-arc ring!)
	if is_inside_tree():
		for t in get_tree().get_nodes_in_group("turrets"):
			if not is_instance_valid(t) or not (t is Node3D):
				continue
			var tp := _world_to_map((t as Node3D).global_position)
			draw_arc(tp, 14.0, 0.0, TAU, 16, UIStyle.ACCENT_AMBER * Color(1, 1, 1, 0.22), 1.0)
			var tpts := PackedVector2Array([
				tp + Vector2(0, -5),
				tp + Vector2(4.5, 4),
				tp + Vector2(-4.5, 4),
			])
			draw_colored_polygon(tpts, UIStyle.ACCENT_AMBER)

	# Trader Pod icon (cyan diamond)
	var tpos := _world_to_map(arena_builder.trader_pos)
	var pts := PackedVector2Array([
		tpos + Vector2(0, -6),
		tpos + Vector2(6, 0),
		tpos + Vector2(0, 6),
		tpos + Vector2(-6, 0),
	])
	draw_colored_polygon(pts, UIStyle.ACCENT_CYAN)

	# Enemies
	if is_inside_tree():
		for e in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(e):
				continue
			var ep := _world_to_map(e.global_position)
			var is_heavy: bool = String(e.get("role")) in ["heavy", "boss"]
			var ecol: Color = UIStyle.ACCENT_GOLD if String(e.get("role")) == "boss" else (UIStyle.ACCENT_AMBER if is_heavy else UIStyle.ACCENT_CRIMSON)
			draw_circle(ep, 4.5 if is_heavy else 2.8, ecol)

	# Player FOV cone + directional arrow
	if is_instance_valid(player):
		var pp := _world_to_map(player.global_position)
		var fwd := -player.transform.basis.z
		var angle := atan2(fwd.z, fwd.x)
		var cone_len := 24.0
		var fov_half := deg_to_rad(28.0)
		var cone_pts := PackedVector2Array([
			pp,
			pp + Vector2(cos(angle - fov_half), sin(angle - fov_half)) * cone_len,
			pp + Vector2(cos(angle + fov_half), sin(angle + fov_half)) * cone_len,
		])
		draw_colored_polygon(cone_pts, Color(0.24, 0.90, 1.0, 0.22))
		var arrow_pts := PackedVector2Array([
			pp + Vector2(cos(angle), sin(angle)) * 7.0,
			pp + Vector2(cos(angle + 2.35), sin(angle + 2.35)) * 5.0,
			pp + Vector2(cos(angle - 2.35), sin(angle - 2.35)) * 5.0,
		])
		draw_colored_polygon(arrow_pts, Color.WHITE)
