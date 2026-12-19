class_name ArenaBuilder
extends Node3D

## Loads arena_layout.json and all 6 map GLBs, creates exact StaticBody3D colliders
## for floor, walls, cover, elevated East Catwalk, and both walkable ramps, plus lighting.

var layout_data: Dictionary = {}
var spawn_gates: Array[Dictionary] = []
var trader_pos: Vector3 = Vector3(0.0, 0.0, -21.5)
var trader_radius: float = 4.4
var player_spawn: Vector3 = Vector3(0.0, 1.0, 10.0)
var pickup_nodes: Array[Dictionary] = []

func build_arena() -> void:
	_load_layout()
	_setup_environment_and_lights()
	_instantiate_map_meshes()
	_build_colliders()
	_instantiate_trader_and_gates()
	_instantiate_pickups()

func _load_layout() -> void:
	var path := "res://assets/generated/map/arena_layout.json"
	if not FileAccess.file_exists(path):
		push_error("Missing arena_layout.json at " + path)
		return
	var f := FileAccess.open(path, FileAccess.READ)
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		layout_data = parsed
	var ps: Array = layout_data.get("player_spawn", [0.0, 1.0, 10.0])
	player_spawn = Vector3(float(ps[0]), float(ps[1]), float(ps[2]))
	var tp: Dictionary = layout_data.get("trader_pod", {})
	var tpos: Array = tp.get("pos", [0.0, 0.0, -21.5])
	trader_pos = Vector3(float(tpos[0]), float(tpos[1]), float(tpos[2]))
	trader_radius = float(tp.get("interact_radius", 4.4))

func _setup_environment_and_lights() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.08, 0.10, 0.15)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.50, 0.56, 0.68)
	env.ambient_light_energy = 0.78
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.24
	env.glow_bloom = 0.05
	env.fog_enabled = true
	env.fog_light_color = Color(0.09, 0.12, 0.17)
	env.fog_density = 0.0065
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, 32.0, 0.0)
	sun.light_color = Color(1.0, 0.90, 0.76)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

	var reactor_light := OmniLight3D.new()
	reactor_light.position = Vector3(0.0, 3.8, 0.0)
	reactor_light.light_color = Color(0.22, 0.88, 1.0)
	reactor_light.light_energy = 3.2
	reactor_light.omni_range = 18.0
	add_child(reactor_light)

	var trader_light := OmniLight3D.new()
	trader_light.position = trader_pos + Vector3(0.0, 3.6, 1.8)
	trader_light.light_color = Color(0.22, 0.95, 0.88)
	trader_light.light_energy = 2.8
	trader_light.omni_range = 13.0
	add_child(trader_light)

	var furnace_light := OmniLight3D.new()
	furnace_light.position = Vector3(-21.0, 3.4, 0.0)
	furnace_light.light_color = Color(1.0, 0.45, 0.14)
	furnace_light.light_energy = 3.4
	furnace_light.omni_range = 20.0
	add_child(furnace_light)

	var catwalk_light := OmniLight3D.new()
	catwalk_light.position = Vector3(18.5, 6.8, 0.0)
	catwalk_light.light_color = Color(0.88, 0.92, 1.0)
	catwalk_light.light_energy = 2.4
	catwalk_light.omni_range = 20.0
	add_child(catwalk_light)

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
	_spawn_glb("res://assets/generated/map/arena_shell.glb", "ArenaShell")
	_spawn_glb("res://assets/generated/map/arena_cover_props.glb", "ArenaCoverProps")

func _build_colliders() -> void:
	var static_root := StaticBody3D.new()
	static_root.name = "ArenaColliders"
	static_root.collision_layer = 1
	static_root.collision_mask = 0
	add_child(static_root)

	# Main ground plane slab (top at Y = 0)
	var floor_cs := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(60.0, 1.0, 60.0)
	floor_cs.shape = floor_box
	floor_cs.position = Vector3(0.0, -0.5, 0.0)
	static_root.add_child(floor_cs)

	var boxes: Array = layout_data.get("box_colliders", [])
	for b in boxes:
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		var sz: Array = b["size"]
		var ctr: Array = b["center"]
		shape.size = Vector3(float(sz[0]), float(sz[1]), float(sz[2]))
		cs.shape = shape
		cs.position = Vector3(float(ctr[0]), float(ctr[1]), float(ctr[2]))
		cs.name = "Col_" + String(b["name"])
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
