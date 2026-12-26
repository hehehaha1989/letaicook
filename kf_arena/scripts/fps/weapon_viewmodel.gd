class_name WeaponViewmodel
extends Node3D

## FPS viewmodel loader + procedural recoil, ADS, walk bob, reload dip,
## melee slash / parry guard / chainsaw grind animations, and zero-allocation cached VFX!

static var _unit_tracer_box: BoxMesh = null
static var _unit_spark_sphere: SphereMesh = null
static var _unshaded_mat_cache: Dictionary = {}

var _anchors: Dictionary = {}
var _current_id: String = ""
var _gun_node: Node3D = null
var _muzzle_light: OmniLight3D = null
var _muzzle_mesh: MeshInstance3D = null
var _flame_mesh: MeshInstance3D = null

var _hip_pos: Vector3 = Vector3(0.28, -0.24, -0.48)
var _ads_pos: Vector3 = Vector3(0.0, -0.15, -0.36)
var _parry_pos: Vector3 = Vector3(-0.04, -0.16, -0.42)
var _recoil_z: float = 0.0
var _recoil_rot: float = 0.0
var _reload_dip: float = 0.0
var _bob_phase: float = 0.0
var _flash_timer: float = 0.0
var _flame_timer: float = 0.0
var _swing_t: float = 0.0
var _swing_dir: float = 1.0
var _swing_heavy: bool = false
var _saw_vibe_t: float = 0.0

var is_ads: bool = false
var is_reloading: bool = false
var is_blocking: bool = false

func _ready() -> void:
	_load_anchors()
	position = _hip_pos
	_muzzle_light = OmniLight3D.new()
	_muzzle_light.light_color = Color(1.0, 0.78, 0.35)
	_muzzle_light.light_energy = 0.0
	_muzzle_light.omni_range = 4.5
	add_child(_muzzle_light)

	_muzzle_mesh = MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.065
	sph.height = 0.13
	_muzzle_mesh.mesh = sph
	var fmat := StandardMaterial3D.new()
	fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fmat.albedo_color = Color(1.0, 0.85, 0.35, 0.95)
	fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_muzzle_mesh.material_override = fmat
	_muzzle_mesh.visible = false
	add_child(_muzzle_mesh)

	_flame_mesh = MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.03
	cone.bottom_radius = 0.30
	cone.height = 1.6
	_flame_mesh.mesh = cone
	_flame_mesh.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	var flmat := StandardMaterial3D.new()
	flmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flmat.albedo_color = Color(1.0, 0.44, 0.08, 0.72)
	flmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_flame_mesh.material_override = flmat
	_flame_mesh.visible = false
	add_child(_flame_mesh)
	_build_armored_hand_rig()
	# Dedicated close-range specular fill light so FPS weapon metallic bevels pop crisply!
	var vm_fill := OmniLight3D.new()
	vm_fill.position = Vector3(-0.35, 0.32, 0.18)
	vm_fill.light_color = Color(0.86, 0.92, 1.0)
	vm_fill.light_energy = 0.72
	vm_fill.omni_range = 1.8
	add_child(vm_fill)

func _build_armored_hand_rig() -> void:
	var sleeve_mat := StandardMaterial3D.new()
	sleeve_mat.albedo_color = Color(0.14, 0.17, 0.22)
	sleeve_mat.metallic = 0.35
	sleeve_mat.roughness = 0.60
	var plate_mat := StandardMaterial3D.new()
	plate_mat.albedo_color = Color(0.28, 0.34, 0.42)
	plate_mat.metallic = 0.72
	plate_mat.roughness = 0.36
	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = Color(0.20, 0.86, 1.0)
	trim_mat.emission_enabled = true
	trim_mat.emission = Color(0.16, 0.85, 1.0)
	trim_mat.emission_energy_multiplier = 2.0

	var forearm := MeshInstance3D.new()
	var fbox := BoxMesh.new()
	fbox.size = Vector3(0.088, 0.085, 0.30)
	forearm.mesh = fbox
	forearm.material_override = sleeve_mat
	forearm.position = Vector3(0.035, -0.135, 0.16)
	forearm.rotation_degrees = Vector3(12.0, -8.0, 0.0)
	add_child(forearm)

	var cuff := MeshInstance3D.new()
	var cbox := BoxMesh.new()
	cbox.size = Vector3(0.096, 0.092, 0.07)
	cuff.mesh = cbox
	cuff.material_override = plate_mat
	cuff.position = Vector3(0.02, -0.11, 0.07)
	add_child(cuff)

	var led := MeshInstance3D.new()
	var lbox := BoxMesh.new()
	lbox.size = Vector3(0.099, 0.014, 0.045)
	led.mesh = lbox
	led.material_override = trim_mat
	led.position = Vector3(0.02, -0.075, 0.07)
	add_child(led)

	var glove := MeshInstance3D.new()
	var gbox := BoxMesh.new()
	gbox.size = Vector3(0.068, 0.082, 0.095)
	glove.mesh = gbox
	glove.material_override = plate_mat
	glove.position = Vector3(0.0, -0.08, 0.025)
	add_child(glove)

func _load_anchors() -> void:
	var path := "res://assets/generated/weapons/weapon_anchors.json"
	if not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		_anchors = parsed

func equip_model(weapon_id: String) -> void:
	if weapon_id == _current_id and _gun_node != null:
		return
	_current_id = weapon_id
	_swing_t = 0.0
	is_blocking = false
	if is_instance_valid(_gun_node):
		_gun_node.queue_free()
		_gun_node = null
	var path := "res://assets/generated/weapons/wpn_%s.glb" % weapon_id
	var cache := get_node_or_null("/root/AssetCache")
	var res: PackedScene = cache.get_packed(path) if (cache != null and cache.has_method("get_packed")) else (load(path) as PackedScene)
	if res != null:
		_gun_node = res.instantiate() as Node3D
		if weapon_id in ["katana_blade", "fire_axe"]:
			# Iconic upright first-person blade guard stance (KF2 / Ghostrunner style!)
			_gun_node.position = Vector3(-0.02, -0.04, -0.08)
			_gun_node.rotation_degrees = Vector3(54.0, -18.0, 14.0)
		elif weapon_id == "selfie_power_stick":
			# Comedic forward-tilted selfie stick showing glowing neon pink ring light & green step screen!
			_gun_node.position = Vector3(0.02, -0.06, -0.10)
			_gun_node.rotation_degrees = Vector3(32.0, -10.0, 6.0)
		elif weapon_id == "boombox_woofer":
			_gun_node.position = Vector3(0.06, -0.03, -0.08)
			_gun_node.rotation_degrees = Vector3(6.0, -14.0, -3.0)
			_gun_node.scale = Vector3.ONE * 0.85
		add_child(_gun_node)
	else:
		_gun_node = Node3D.new()
		add_child(_gun_node)
	var muzzle := get_muzzle_local_pos()
	_muzzle_light.position = muzzle
	_muzzle_mesh.position = muzzle
	_flame_mesh.position = muzzle + Vector3(0.0, 0.0, -0.82)

func equip_custom_glb(glb_path: String, tag_id: String) -> void:
	_current_id = "__custom_" + tag_id
	_swing_t = 0.0
	is_blocking = false
	if is_instance_valid(_gun_node):
		_gun_node.queue_free()
		_gun_node = null
	var cache := get_node_or_null("/root/AssetCache")
	var res: PackedScene = cache.get_packed(glb_path) if (cache != null and cache.has_method("get_packed")) else (load(glb_path) as PackedScene)
	if res != null:
		_gun_node = res.instantiate() as Node3D
		if tag_id == "valkyrie_rpg":
			_gun_node.position = Vector3(0.08, -0.04, -0.24)
			_gun_node.rotation_degrees = Vector3(4.0, -6.0, 0.0)
			_gun_node.scale = Vector3.ONE * 0.72
		else:
			_gun_node.position = Vector3(-0.04, -0.06, -0.12)
			_gun_node.rotation_degrees = Vector3(12.0, -14.0, 0.0)
		add_child(_gun_node)
	else:
		_gun_node = Node3D.new()
		add_child(_gun_node)

func clear_custom_glb() -> void:
	_current_id = ""

func get_muzzle_local_pos() -> Vector3:
	if _anchors.has(_current_id):
		var m: Array = _anchors[_current_id].get("muzzle_offset", [0.0, 0.04, -0.45])
		return Vector3(float(m[0]), float(m[1]), float(m[2]))
	return Vector3(0.0, 0.04, -0.45)

func get_muzzle_world_pos() -> Vector3:
	return to_global(get_muzzle_local_pos())

func kick(strength: float = 1.0, is_flame: bool = false, is_heal: bool = false) -> void:
	_recoil_z = minf(0.14, _recoil_z + 0.055 * strength)
	_recoil_rot = minf(0.26, _recoil_rot + 0.09 * strength)
	var col := Color(0.2, 1.0, 0.65) if is_heal else Color(1.0, 0.78, 0.28)
	_muzzle_light.light_color = col
	_muzzle_light.light_energy = 3.2
	(_muzzle_mesh.material_override as StandardMaterial3D).albedo_color = Color(col.r, col.g, col.b, 0.92)
	_flash_timer = 0.055
	_muzzle_mesh.visible = true
	if is_flame:
		_flame_timer = 0.14
		_flame_mesh.visible = true

func swing_melee(heavy: bool = false) -> void:
	_swing_t = 1.0
	_swing_heavy = heavy
	_swing_dir = -_swing_dir
	_muzzle_light.light_color = Color(1.0, 0.30, 0.42)
	_muzzle_light.light_energy = 1.8
	_flash_timer = 0.08

func pulse_chainsaw() -> void:
	_saw_vibe_t = 0.12
	_recoil_z = minf(0.06, _recoil_z + 0.025)
	_muzzle_light.light_color = Color(1.0, 0.54, 0.14)
	_muzzle_light.light_energy = 2.4
	_flash_timer = 0.06

func _process(delta: float) -> void:
	_recoil_z = lerpf(_recoil_z, 0.0, minf(1.0, delta * 14.0))
	_recoil_rot = lerpf(_recoil_rot, 0.0, minf(1.0, delta * 12.0))
	var target_dip := -0.22 if is_reloading else 0.0
	_reload_dip = lerpf(_reload_dip, target_dip, minf(1.0, delta * 10.0))

	var target := _parry_pos if is_blocking else (_ads_pos if (is_ads and not is_reloading) else _hip_pos)
	var bob := Vector3(sin(_bob_phase) * 0.008, absf(cos(_bob_phase)) * 0.007, 0.0)
	var swing_pos := Vector3.ZERO
	var swing_rot := Vector3.ZERO

	if _swing_t > 0.0:
		_swing_t = maxf(0.0, _swing_t - delta * (3.6 if _swing_heavy else 5.2))
		var arc := sin(_swing_t * PI)
		if _swing_heavy:
			swing_pos = Vector3(-0.08 * arc, -0.14 * arc, -0.26 * arc)
			swing_rot = Vector3(-1.05 * arc, 0.18 * _swing_dir * arc, -0.25 * _swing_dir * arc)
		else:
			swing_pos = Vector3(-0.34 * _swing_dir * arc, -0.06 * arc, -0.22 * arc)
			swing_rot = Vector3(-0.42 * arc, 0.85 * _swing_dir * arc, 0.65 * _swing_dir * arc)

	if _saw_vibe_t > 0.0:
		_saw_vibe_t -= delta
		swing_pos += Vector3(randf_range(-0.012, 0.012), randf_range(-0.012, 0.012), -0.08)

	var parry_rot := Vector3(0.18, 0.45, 0.95) if is_blocking else Vector3.ZERO
	position = position.lerp(target + bob + swing_pos + Vector3(0.0, _reload_dip, _recoil_z), minf(1.0, delta * 18.0))
	var desired_rot := Vector3(_recoil_rot + (_reload_dip * 2.2), 0.0, 0.0) + swing_rot + parry_rot
	rotation = rotation.lerp(desired_rot, minf(1.0, delta * 18.0))

	if _flash_timer > 0.0:
		_flash_timer -= delta
		if _flash_timer <= 0.0:
			_muzzle_mesh.visible = false
			_muzzle_light.light_energy = 0.0
	if _flame_timer > 0.0:
		_flame_timer -= delta
		if _flame_timer <= 0.0:
			_flame_mesh.visible = false

func add_walk_bob(speed_ratio: float, delta: float) -> void:
	if speed_ratio > 0.05:
		_bob_phase += delta * (7.5 + speed_ratio * 4.0)

static func _get_shared_tracer_box() -> BoxMesh:
	if _unit_tracer_box == null:
		_unit_tracer_box = BoxMesh.new()
		_unit_tracer_box.size = Vector3(0.026, 0.026, 1.0)
	return _unit_tracer_box

static func _get_shared_spark_sphere() -> SphereMesh:
	if _unit_spark_sphere == null:
		_unit_spark_sphere = SphereMesh.new()
		_unit_spark_sphere.radius = 0.09
		_unit_spark_sphere.height = 0.18
	return _unit_spark_sphere

static func _get_shared_unshaded_mat(color: Color) -> StandardMaterial3D:
	var key := color.to_html(false)
	if _unshaded_mat_cache.has(key):
		return _unshaded_mat_cache[key] as StandardMaterial3D
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	_unshaded_mat_cache[key] = mat
	return mat

static func spawn_tracer(tree_root: Node, from_pos: Vector3, to_pos: Vector3, color: Color = Color(1.0, 0.88, 0.45), dur: float = 0.065) -> void:
	if tree_root == null or DisplayServer.get_name() == "headless":
		return
	var dist := from_pos.distance_to(to_pos)
	if dist < 0.2:
		return
	var mesh_inst := MeshInstance3D.new()
	mesh_inst.mesh = _get_shared_tracer_box()
	mesh_inst.material_override = _get_shared_unshaded_mat(color)
	tree_root.add_child(mesh_inst)
	mesh_inst.global_position = (from_pos + to_pos) * 0.5
	mesh_inst.look_at(to_pos, Vector3.UP)
	mesh_inst.scale = Vector3(1.0, 1.0, dist)
	var tw := tree_root.create_tween()
	tw.tween_property(mesh_inst, "scale", Vector3(0.06, 0.06, dist), dur)
	tw.tween_callback(mesh_inst.queue_free)

static func spawn_lightning_arc(tree_root: Node, from_pos: Vector3, to_pos: Vector3, color: Color = Color(0.28, 0.92, 1.0)) -> void:
	if tree_root == null or DisplayServer.get_name() == "headless":
		return
	var p1 := from_pos.lerp(to_pos, 0.33) + Vector3(randf_range(-0.35, 0.35), randf_range(-0.28, 0.28), randf_range(-0.35, 0.35))
	var p2 := from_pos.lerp(to_pos, 0.67) + Vector3(randf_range(-0.35, 0.35), randf_range(-0.28, 0.28), randf_range(-0.35, 0.35))
	spawn_tracer(tree_root, from_pos, p1, color, 0.11)
	spawn_tracer(tree_root, p1, p2, color, 0.11)
	spawn_tracer(tree_root, p2, to_pos, color, 0.11)

static func spawn_impact_spark(tree_root: Node, pos: Vector3, color: Color = Color(1.0, 0.72, 0.22)) -> void:
	if tree_root == null or DisplayServer.get_name() == "headless":
		return
	var mi := MeshInstance3D.new()
	mi.mesh = _get_shared_spark_sphere()
	mi.material_override = _get_shared_unshaded_mat(color)
	tree_root.add_child(mi)
	mi.global_position = pos
	var tw := tree_root.create_tween()
	tw.tween_property(mi, "scale", Vector3.ONE * 2.2, 0.06)
	tw.tween_property(mi, "scale", Vector3.ONE * 0.05, 0.07)
	tw.tween_callback(mi.queue_free)
