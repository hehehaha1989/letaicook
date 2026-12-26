class_name ArenaBuilder
extends Node3D

## Data-Driven Multi-Arena 3D Loader (V5):
## Loads any map from MapCatalog (foundry_atrium 84x84m, cryo_vault 92x92m, skybridge_transit 108x68m),
## builds exact StaticBody3D colliders, per-map lighting rigs, spawn gates, pickups, and interactive jump pads!

var map_id: String = "foundry_atrium"
var map_cfg: Dictionary = {}
var layout_data: Dictionary = {}
var spawn_gates: Array[Dictionary] = []
var trader_pos: Vector3 = Vector3(0.0, 0.0, -34.5)
var trader_radius: float = 4.8
var player_spawn: Vector3 = Vector3(0.0, 1.0, 17.0)
var pickup_nodes: Array[Dictionary] = []
var jump_pad_nodes: Array[Dictionary] = []

func build_arena(p_map_id: String = "foundry_atrium") -> void:
	map_id = p_map_id
	map_cfg = MapCatalog.get_map(map_id)
	_load_layout()
	_setup_environment_and_lights()
	_instantiate_map_meshes()
	_build_colliders()
	_instantiate_trader_and_gates()
	_instantiate_pickups()
	_instantiate_jump_pads()

func _load_layout() -> void:
	var path: String = String(map_cfg.get("layout_json", "res://assets/generated/map/arena_layout.json"))
	if not FileAccess.file_exists(path):
		path = "res://assets/generated/map/arena_layout.json"
	if not FileAccess.file_exists(path):
		push_error("Missing arena layout JSON at " + path)
		return
	var f := FileAccess.open(path, FileAccess.READ)
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		layout_data = parsed
	var ps: Array = layout_data.get("player_spawn", [0.0, 1.0, 16.0])
	player_spawn = Vector3(float(ps[0]), float(ps[1]), float(ps[2]))
	var tp: Dictionary = layout_data.get("trader_pod", {})
	var tpos: Array = tp.get("pos", [0.0, 0.0, -34.5])
	trader_pos = Vector3(float(tpos[0]), float(tpos[1]), float(tpos[2]))
	trader_radius = float(tp.get("interact_radius", 4.8))

func _arr_to_color(arr: Array, fallback: Color) -> Color:
	if arr.size() >= 3:
		return Color(float(arr[0]), float(arr[1]), float(arr[2]))
	return fallback

func _setup_environment_and_lights() -> void:
	var lcfg: Dictionary = layout_data.get("lighting", {})
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = _arr_to_color(lcfg.get("bg", []), Color(0.08, 0.10, 0.15))
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = _arr_to_color(lcfg.get("ambient", []), Color(0.50, 0.56, 0.68))
	env.ambient_light_energy = float(lcfg.get("ambient_energy", 0.80))
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.24
	env.glow_bloom = 0.05
	env.fog_enabled = true
	env.fog_light_color = _arr_to_color(lcfg.get("fog", []), Color(0.09, 0.12, 0.17))
	env.fog_density = float(lcfg.get("fog_density", 0.0045))
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	var srot: Array = lcfg.get("sun_rot", [-52.0, 32.0, 0.0])
	sun.rotation_degrees = Vector3(float(srot[0]), float(srot[1]), float(srot[2]))
	sun.light_color = _arr_to_color(lcfg.get("sun_color", []), Color(1.0, 0.90, 0.76))
	sun.light_energy = float(lcfg.get("sun_energy", 1.18))
	sun.shadow_enabled = true
	add_child(sun)

	var pt_lights: Array = lcfg.get("lights", [])
	for ldef in pt_lights:
		var ol := OmniLight3D.new()
		var p: Array = ldef.get("pos", [0.0, 4.0, 0.0])
		ol.position = Vector3(float(p[0]), float(p[1]), float(p[2]))
		ol.light_color = _arr_to_color(ldef.get("color", []), Color(0.22, 0.88, 1.0))
		ol.light_energy = float(ldef.get("energy", 3.0))
		ol.omni_range = float(ldef.get("range", 24.0))
		add_child(ol)

func _spawn_glb(path: String, node_name: String) -> Node3D:
	var cache := get_node_or_null("/root/AssetCache")
	var res: PackedScene = cache.get_packed(path) if (cache != null and cache.has_method("get_packed")) else (load(path) as PackedScene)
	if res != null:
		var inst := res.instantiate() as Node3D
		inst.name = node_name
		add_child(inst)
		return inst
	push_error("Failed to load GLB: " + path)
	var fallback := Node3D.new()
	fallback.name = node_name
	add_child(fallback)
	return fallback

func _instantiate_map_meshes() -> void:
	var shell_path: String = String(map_cfg.get("shell_glb", "res://assets/generated/map/arena_shell.glb"))
	var props_path: String = String(map_cfg.get("props_glb", "res://assets/generated/map/arena_cover_props.glb"))
	_spawn_glb(shell_path, "ArenaShell")
	_spawn_glb(props_path, "ArenaCoverProps")

func _build_colliders() -> void:
	var static_root := StaticBody3D.new()
	static_root.name = "ArenaColliders"
	static_root.collision_layer = 1
	static_root.collision_mask = 0
	add_child(static_root)

	# Dynamic ground slab sized from map bounds
	var b: Dictionary = layout_data.get("bounds", {"min_x": -42.0, "max_x": 42.0, "min_z": -42.0, "max_z": 42.0})
	var span_x: float = maxf(60.0, float(b.get("max_x", 42.0)) - float(b.get("min_x", -42.0)) + 8.0)
	var span_z: float = maxf(60.0, float(b.get("max_z", 42.0)) - float(b.get("min_z", -42.0)) + 8.0)
	var floor_cs := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(span_x, 1.0, span_z)
	floor_cs.shape = floor_box
	floor_cs.position = Vector3(0.0, -0.5, 0.0)
	static_root.add_child(floor_cs)

	var boxes: Array = layout_data.get("box_colliders", [])
	for bx in boxes:
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		var sz: Array = bx["size"]
		var ctr: Array = bx["center"]
		shape.size = Vector3(float(sz[0]), float(sz[1]), float(sz[2]))
		cs.shape = shape
		cs.position = Vector3(float(ctr[0]), float(ctr[1]), float(ctr[2]))
		cs.name = "Col_" + String(bx["name"])
		static_root.add_child(cs)

	var ramps: Array = layout_data.get("ramps", [])
	for r in ramps:
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		var sz: Array = r["size"]
		var ctr: Array = r["center"]
		var rot: Array = r["rot_deg"]
		shape.size = Vector3(float(sz[0]), float(sz[1]), float(sz[2]))
		cs.shape = shape
		cs.position = Vector3(float(ctr[0]), float(ctr[1]), float(ctr[2]))
		cs.rotation_degrees = Vector3(float(rot[0]), float(rot[1]), float(rot[2]))
		cs.name = "Col_" + String(r["name"])
		static_root.add_child(cs)

func _instantiate_trader_and_gates() -> void:
	var pod := _spawn_glb("res://assets/generated/map/arena_trader_pod.glb", "TraderPod")
	pod.position = trader_pos

	var gates: Array = layout_data.get("spawn_gates", [])
	spawn_gates.clear()
	for g in gates:
		var p: Array = g["pos"]
		var pos := Vector3(float(p[0]), float(p[1]), float(p[2]))
		var yaw: float = float(g["facing_yaw"])
		var gate_node := _spawn_glb("res://assets/generated/map/arena_spawn_gate.glb", "Gate_" + String(g["id"]))
		gate_node.position = pos
		gate_node.rotation.y = yaw
		spawn_gates.append({"id": String(g["id"]), "pos": pos, "facing_yaw": yaw, "node": gate_node})

func _instantiate_pickups() -> void:
	var pads: Array = layout_data.get("pickup_pads", [])
	pickup_nodes.clear()
	for pad in pads:
		var p: Array = pad["pos"]
		var pos := Vector3(float(p[0]), float(p[1]), float(p[2]))
		var ptype := String(pad["type"])
		var glb := "res://assets/generated/map/pickup_ammo.glb" if ptype == "ammo" else "res://assets/generated/map/pickup_medkit.glb"
		var node := _spawn_glb(glb, "Pickup_" + String(pad["id"]))
		node.position = pos
		pickup_nodes.append({
			"id": String(pad["id"]),
			"type": ptype,
			"pos": pos,
			"active": true,
			"node": node,
		})

func _instantiate_jump_pads() -> void:
	var jpads: Array = layout_data.get("jump_pads", [])
	jump_pad_nodes.clear()
	for jp in jpads:
		var p: Array = jp["pos"]
		var v: Array = jp["vel"]
		var pos := Vector3(float(p[0]), float(p[1]), float(p[2]))
		var vel := Vector3(float(v[0]), float(v[1]), float(v[2]))
		var node := _spawn_glb("res://assets/generated/map/jump_pad.glb", "JumpPad_" + String(jp["id"]))
		node.position = pos
		jump_pad_nodes.append({
			"id": String(jp["id"]),
			"pos": pos,
			"vel": vel,
			"cd": 0.0,
			"node": node,
		})

func respawn_all_pickups() -> void:
	for p in pickup_nodes:
		p["active"] = true
		if is_instance_valid(p["node"]):
			(p["node"] as Node3D).visible = true

func get_spawn_positions() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for g in spawn_gates:
		var forward := Vector3(sin(float(g["facing_yaw"])), 0.0, cos(float(g["facing_yaw"])))
		out.append((g["pos"] as Vector3) + forward * 1.6 + Vector3(0.0, 0.15, 0.0))
	return out

func get_quadrant_label(pos: Vector3) -> String:
	var quads: Array = layout_data.get("quadrants", [])
	for q in quads:
		if q.has("min_y") and pos.y < float(q["min_y"]): continue
		if q.has("max_y") and pos.y > float(q["max_y"]): continue
		if q.has("min_x") and pos.x < float(q["min_x"]): continue
		if q.has("max_x") and pos.x > float(q["max_x"]): continue
		if q.has("min_z") and pos.z < float(q["min_z"]): continue
		if q.has("max_z") and pos.z > float(q["max_z"]): continue
		return String(q.get("label", "ARENA SECTOR"))
	return String(map_cfg.get("name_en", "ARENA SECTOR"))

func get_nearest_ramp_approach(from_pos: Vector3, target_pos: Vector3) -> Vector3:
	var ramps: Array = layout_data.get("ramps", [])
	if ramps.is_empty():
		return target_pos
	var best_pt := target_pos
	var best_score := 999999.0
	for r in ramps:
		var bp: Array = r["bottom_pos"]
		var tp: Array = r["top_pos"]
		var bvec := Vector3(float(bp[0]), float(bp[1]), float(bp[2]))
		var tvec := Vector3(float(tp[0]), float(tp[1]), float(tp[2]))
		var score := from_pos.distance_to(bvec) + tvec.distance_to(target_pos) * 0.65
		if score < best_score:
			best_score = score
			best_pt = bvec if from_pos.distance_to(bvec) > 3.2 else tvec
	return best_pt
