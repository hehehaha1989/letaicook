class_name UnitView
extends Node3D

var unit_state: UnitState
var tile_size: float = 1.0

var _model_root: Node3D
var _ring_mesh: MeshInstance3D
var _ring_mat: StandardMaterial3D
var _hp_label: Label3D
var _float_label: Label3D


func setup(p_state: UnitState, p_tile_size: float = 1.0) -> void:
	unit_state = p_state
	tile_size = p_tile_size
	_build_visuals()
	sync_from_state()


func _build_visuals() -> void:
	_model_root = Node3D.new()
	add_child(_model_root)

	var glb_path: String = "res://assets/generated/%s.glb" % unit_state.data.visual_key
	if ResourceLoader.exists(glb_path):
		var packed: PackedScene = load(glb_path) as PackedScene
		if packed != null:
			var inst: Node3D = packed.instantiate() as Node3D
			if inst != null:
				inst.scale = Vector3(0.85, 0.85, 0.85)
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

	# Team indicator ring at feet
	_ring_mesh = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.38
	cyl.bottom_radius = 0.38
	cyl.height = 0.025
	_ring_mesh.mesh = cyl
	_ring_mesh.position = Vector3(0.0, 0.015, 0.0)
	_ring_mat = StandardMaterial3D.new()
	_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring_mesh.material_override = _ring_mat
	add_child(_ring_mesh)

	# Billboard HP & Name label
	_hp_label = Label3D.new()
	_hp_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_hp_label.no_depth_test = true
	_hp_label.font_size = 28
	_hp_label.outline_size = 6
	_hp_label.position = Vector3(0.0, 1.15, 0.0)
	add_child(_hp_label)

	# Floating combat text
	_float_label = Label3D.new()
	_float_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_float_label.no_depth_test = true
	_float_label.font_size = 34
	_float_label.outline_size = 8
	_float_label.position = Vector3(0.0, 1.45, 0.0)
	_float_label.visible = false
	add_child(_float_label)


func grid_to_world(pos: Vector2i) -> Vector3:
	return Vector3(float(pos.x) * tile_size, 0.0, float(pos.y) * tile_size)


func sync_from_state() -> void:
	if unit_state == null:
		return
	visible = unit_state.is_alive()
	if not unit_state.is_alive():
		return

	position = grid_to_world(unit_state.grid_pos)
	var max_hp_v: int = unit_state.data.get_eff_max_hp()
	var max_mp_v: int = unit_state.data.get_eff_max_mp()
	var tags: String = unit_state.get_status_tags()
	if tags != "":
		_hp_label.text = "%s\nHP %d/%d | MP %d/%d\n[%s]" % [unit_state.data.unit_name, unit_state.hp, max_hp_v, unit_state.mp, max_mp_v, tags]
	else:
		_hp_label.text = "%s\nHP %d/%d | MP %d/%d" % [unit_state.data.unit_name, unit_state.hp, max_hp_v, unit_state.mp, max_mp_v]

	if unit_state.is_ally():
		_hp_label.modulate = Color(0.85, 0.94, 1.0)
		_ring_mat.albedo_color = Color(0.35, 0.38, 0.45, 0.55) if unit_state.has_acted else Color(0.20, 0.65, 1.0, 0.85)
		_model_root.scale = Vector3.ONE * (0.92 if unit_state.has_acted else 1.0)
	else:
		_hp_label.modulate = Color(1.0, 0.85, 0.85)
		_ring_mat.albedo_color = Color(0.45, 0.25, 0.25, 0.55) if unit_state.has_acted else Color(1.0, 0.25, 0.25, 0.85)
		_model_root.scale = Vector3.ONE


func animate_move(path: Array[Vector2i]) -> void:
	if path.size() <= 1:
		sync_from_state()
		return
	var tween := create_tween()
	for i in range(1, path.size()):
		var target_pos: Vector3 = grid_to_world(path[i])
		tween.tween_property(self, "position", target_pos, 0.11).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


func animate_attack_lunge(target_world: Vector3) -> void:
	var origin: Vector3 = position
	var dir: Vector3 = (target_world - origin)
	dir.y = 0.0
	if dir.length() > 0.01:
		dir = dir.normalized()
		var lunge: Vector3 = origin + dir * 0.35
		var tween := create_tween()
		tween.tween_property(self, "position", lunge, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "position", origin, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await tween.finished


func show_floating_text(text: String, color: Color) -> void:
	_float_label.text = text
	_float_label.modulate = color
	_float_label.position = Vector3(0.0, 1.35, 0.0)
	_float_label.visible = true
	var tween := create_tween()
	tween.tween_property(_float_label, "position", Vector3(0.0, 1.95, 0.0), 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tween.finished
	_float_label.visible = false
