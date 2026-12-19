class_name WeaponTurntable3D
extends SubViewportContainer

## Live 3D Studio Weapon Showcase rendered inside a SubViewport.
## Displays any of the 18 Blender .glb weapons hovering over the glowing hangar_pedestal.glb
## with dramatic key + cyan + amber rim lighting, auto-spin, and optional mouse-drag orbit!

var interactive_orbit: bool = true
var auto_spin_speed: float = 0.55

var _viewport: SubViewport = null
var _world_root: Node3D = null
var _pivot: Node3D = null
var _weapon_node: Node3D = null
var _camera: Camera3D = null
var _rim_light: OmniLight3D = null
var _current_wid: String = ""

var _dragging: bool = false
var _yaw: float = 0.72
var _pitch: float = -0.16
var _dist: float = 2.05
var _bob_t: float = 0.0

func _ready() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_STOP if interactive_orbit else Control.MOUSE_FILTER_IGNORE

	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.transparent_bg = false
	_viewport.msaa_3d = Viewport.MSAA_2X
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_viewport)

	_world_root = Node3D.new()
	_viewport.add_child(_world_root)

	# Dramatic foundry studio environment
	var wenv := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.055, 0.075, 0.115)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.52, 0.62, 0.78)
	env.ambient_light_energy = 0.95
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.20
	env.glow_bloom = 0.04
	wenv.environment = env
	_world_root.add_child(wenv)

	# Subtle industrial hangar floor plate so turntable sits in a grounded 3D room
	var floor_mi := MeshInstance3D.new()
	var fmesh := CylinderMesh.new()
	fmesh.top_radius = 4.6
	fmesh.bottom_radius = 4.6
	fmesh.height = 0.06
	floor_mi.mesh = fmesh
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.08, 0.10, 0.14)
	fmat.metallic = 0.55
	fmat.roughness = 0.48
	floor_mi.material_override = fmat
	floor_mi.position = Vector3(0.0, -0.52, 0.0)
	_world_root.add_child(floor_mi)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-42.0, 35.0, 0.0)
	key.light_color = Color(1.0, 0.94, 0.86)
	key.light_energy = 1.65
	_world_root.add_child(key)

	var fill := OmniLight3D.new()
	fill.position = Vector3(-2.1, 1.1, 1.6)
	fill.light_color = Color(0.24, 0.84, 1.0)
	fill.light_energy = 1.85
	fill.omni_range = 9.0
	_world_root.add_child(fill)

	_rim_light = OmniLight3D.new()
	_rim_light.position = Vector3(2.1, 0.8, -1.8)
	_rim_light.light_color = Color(1.0, 0.58, 0.18)
	_rim_light.light_energy = 2.0
	_rim_light.omni_range = 9.0
	_world_root.add_child(_rim_light)

	# Glowing hangar pedestal
	var ped_res := _load_scene("res://assets/generated/map/hangar_pedestal.glb")
	if ped_res != null:
		var ped := ped_res.instantiate() as Node3D
		ped.position = Vector3(0.0, -0.34, 0.0)
		ped.scale = Vector3(0.62, 0.62, 0.62)
		_world_root.add_child(ped)

	_pivot = Node3D.new()
	_pivot.position = Vector3(0.0, 0.10, 0.0)
	_world_root.add_child(_pivot)

	_camera = Camera3D.new()
	_camera.fov = 38.0
	_world_root.add_child(_camera)
	_update_camera()

func _load_scene(path: String) -> PackedScene:
	var cache := get_node_or_null("/root/AssetCache")
	if cache != null and cache.has_method("get_packed"):
		return cache.get_packed(path)
	var r = load(path)
	return r as PackedScene if r is PackedScene else null

func set_weapon(weapon_id: String, accent_color: Color = UIStyle.ACCENT_AMBER) -> void:
	if _rim_light != null:
		_rim_light.light_color = accent_color
	if weapon_id == _current_wid and is_instance_valid(_weapon_node):
		return
	_current_wid = weapon_id
	if is_instance_valid(_weapon_node):
		_weapon_node.queue_free()
		_weapon_node = null
	var res := _load_scene("res://assets/generated/weapons/wpn_%s.glb" % weapon_id)
	if res == null:
		return
	_weapon_node = res.instantiate() as Node3D
	# Center & scale weapons nicely by length/category so pistols and RPGs both fill the stage cleanly
	var cfg := WeaponCatalog.get_weapon(weapon_id)
	var cat := String(cfg.get("category", "sidearm"))
	var sc := 1.25
	var z_off := 0.24
	_dist = 2.05
	if cat == "sidearm":
		sc = 1.65
		z_off = 0.15
		_dist = 1.72
	elif cat == "smg":
		sc = 1.38
		z_off = 0.22
		_dist = 1.92
	elif cat == "melee":
		sc = 1.15
		z_off = 0.24
		_dist = 2.15
		_weapon_node.rotation_degrees = Vector3(-18.0, 0.0, 22.0)
	elif cat == "sniper" or cat == "launcher":
		sc = 1.08
		z_off = 0.32
		_dist = 2.35
	_weapon_node.scale = Vector3.ONE * sc
	_weapon_node.position = Vector3(0.0, 0.04, z_off)
	_pivot.add_child(_weapon_node)
	_update_camera()

func _gui_input(event: InputEvent) -> void:
	if not interactive_orbit:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_dist = clampf(_dist - 0.12, 0.85, 2.3)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_dist = clampf(_dist + 0.12, 0.85, 2.3)
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		_yaw -= mm.relative.x * 0.011
		_pitch = clampf(_pitch - mm.relative.y * 0.008, -0.75, 0.45)

func _process(delta: float) -> void:
	_bob_t += delta
	if _pivot != null:
		_pivot.position.y = 0.10 + sin(_bob_t * 1.8) * 0.028
	if not _dragging:
		_yaw += delta * auto_spin_speed
	_update_camera()

func _update_camera() -> void:
	if _camera == null:
		return
	var target := Vector3(0.0, 0.06, 0.0)
	var offset := Vector3(
		sin(_yaw) * cos(_pitch) * _dist,
		-sin(_pitch) * _dist + 0.16,
		cos(_yaw) * cos(_pitch) * _dist
	)
	_camera.position = target + offset
	_camera.look_at(target, Vector3.UP)
