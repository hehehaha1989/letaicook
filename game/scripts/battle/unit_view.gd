class_name UnitView
extends Node3D

var unit_state: UnitState
var tile_size: float = 1.0

var _model_root: Node3D
var _ring_mesh: MeshInstance3D
var _ring_mat: StandardMaterial3D
var _select_ring: MeshInstance3D
var _select_mat: StandardMaterial3D
var _float_label: Label3D
var _is_selected: bool = false
var _is_targeted: bool = false
var _pulse_time: float = 0.0


func setup(p_state: UnitState, p_tile_size: float = 1.0) -> void:
	unit_state = p_state
	tile_size = p_tile_size
	_build_visuals()
	sync_from_state()


func _build_visuals() -> void:
	_model_root = Node3D.new()
	add_child(_model_root)

	var glb_path: String = "res://assets/generated/%s.glb" % unit_state.data.visual_key
	var gs: Node = get_node_or_null("/root/GameState")
	var packed: PackedScene = gs.get_cached_scene(glb_path) if gs != null else (load(glb_path) as PackedScene if ResourceLoader.exists(glb_path) else null)
	if packed != null:
		var inst: Node3D = packed.instantiate() as Node3D
		if inst != null:
			inst.scale = Vector3(0.88, 0.88, 0.88)
			_model_root.add_child(inst)
	if _model_root.get_child_count() == 0:
		var fallback := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.22
		cap.height = 0.72
		fallback.mesh = cap
		fallback.position = Vector3(0.0, 0.36, 0.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.25, 0.65, 1.0) if unit_state.is_ally() else Color(0.95, 0.25, 0.25)
		fallback.material_override = mat
		_model_root.add_child(fallback)

	# Team base disc at feet
	_ring_mesh = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.38
	cyl.bottom_radius = 0.38
	cyl.height = 0.024
	_ring_mesh.mesh = cyl
	_ring_mesh.position = Vector3(0.0, 0.014, 0.0)
	_ring_mat = StandardMaterial3D.new()
	_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring_mesh.material_override = _ring_mat
	add_child(_ring_mesh)

	# Selection / Target pulsing halo ring
	_select_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.39
	torus.outer_radius = 0.46
	_select_ring.mesh = torus
	_select_ring.position = Vector3(0.0, 0.04, 0.0)
	_select_mat = StandardMaterial3D.new()
	_select_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_select_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_select_mat.albedo_color = Color(0.25, 0.88, 1.0, 0.92)
	_select_ring.material_override = _select_mat
	_select_ring.visible = false
	add_child(_select_ring)

	# Floating combat text (damage / crit / miss / heal)
	_float_label = Label3D.new()
	_float_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_float_label.no_depth_test = true
	_float_label.font_size = 38
	_float_label.outline_size = 10
	_float_label.position = Vector3(0.0, 1.45, 0.0)
	_float_label.visible = false
	add_child(_float_label)


func _process(delta: float) -> void:
	if _select_ring != null and _select_ring.visible:
		_pulse_time += delta * 5.0
		var s: float = 1.0 + sin(_pulse_time) * 0.07
		_select_ring.scale = Vector3(s, 1.0, s)


func set_selection_visual(selected: bool, targeted: bool = false) -> void:
	_is_selected = selected
	_is_targeted = targeted
	if _select_ring == null:
		return
	if targeted:
		_select_ring.visible = true
		_select_mat.albedo_color = Color(1.0, 0.32, 0.25, 0.95)
	elif selected:
		_select_ring.visible = true
		_select_mat.albedo_color = Color(0.24, 0.90, 1.0, 0.95)
	else:
		_select_ring.visible = false


func get_bar_anchor_world() -> Vector3:
	return global_position + Vector3(0.0, 1.02, 0.0)


func grid_to_world(pos: Vector2i) -> Vector3:
	return Vector3(float(pos.x) * tile_size, 0.0, float(pos.y) * tile_size)


func sync_from_state() -> void:
	if unit_state == null:
		return
	visible = unit_state.is_alive()
	if not unit_state.is_alive():
		return

	position = grid_to_world(unit_state.grid_pos)
	var is_boss: bool = unit_state.data.unit_name.begins_with("BOSS")

	if unit_state.is_ally():
		_ring_mat.albedo_color = Color(0.32, 0.36, 0.44, 0.50) if unit_state.has_acted else Color(0.20, 0.72, 1.0, 0.85)
		_model_root.scale = Vector3.ONE * (0.91 if unit_state.has_acted else 1.0)
	else:
		if is_boss:
			_ring_mat.albedo_color = Color(1.0, 0.68, 0.16, 0.92)
			_model_root.scale = Vector3.ONE * 1.18
		else:
			_ring_mat.albedo_color = Color(0.45, 0.25, 0.25, 0.55) if unit_state.has_acted else Color(0.98, 0.24, 0.30, 0.85)
			_model_root.scale = Vector3.ONE


func animate_move(path: Array[Vector2i]) -> void:
	if path.size() <= 1:
		sync_from_state()
		return
	var tween := create_tween()
	for i in range(1, path.size()):
		var target_pos: Vector3 = grid_to_world(path[i])
		tween.tween_property(self, "position", target_pos, 0.095).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


func animate_attack_lunge(target_world: Vector3) -> void:
	var origin: Vector3 = position
	var dir: Vector3 = (target_world - origin)
	dir.y = 0.0
	if dir.length() > 0.01:
		dir = dir.normalized()
		var lunge: Vector3 = origin + dir * 0.38
		var tween := create_tween()
		tween.tween_property(self, "position", lunge, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "position", origin, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await tween.finished


func animate_hit_shake() -> void:
	var origin: Vector3 = _model_root.position
	var tween := create_tween()
	tween.tween_property(_model_root, "position", origin + Vector3(0.09, 0.0, 0.05), 0.04)
	tween.tween_property(_model_root, "position", origin + Vector3(-0.09, 0.0, -0.05), 0.04)
	tween.tween_property(_model_root, "position", origin, 0.05)


func show_floating_text(text: String, color: Color) -> void:
	_float_label.text = text
	_float_label.modulate = color
	_float_label.position = Vector3(0.0, 1.38, 0.0)
	_float_label.visible = true
	var tween := create_tween()
	tween.tween_property(_float_label, "position", Vector3(0.0, 2.02, 0.0), 0.52).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tween.finished
	_float_label.visible = false
