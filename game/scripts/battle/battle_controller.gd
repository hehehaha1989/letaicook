extends Node3D

enum PhaseState {
	IDLE,
	UNIT_SELECTED,
	ACTION_SELECT,
	SKILL_TARGET,
	ITEM_TARGET,
	FORECAST_CONFIRM,
	ANIMATING,
	ENEMY_PHASE,
	BATTLE_OVER,
}

enum ConfirmKind {
	BASIC_ATTACK,
	ACTIVE_SKILL,
	CONSUMABLE_ITEM,
}

const TILE_SIZE: float = 1.0

@onready var camera_rig: Node3D = $CameraRig
@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var hud: BattleHUD = $BattleHUD

var grid_map: GridMapData
var units: Array[UnitState] = []
var unit_views: Dictionary = {}
var rng := RandomNumberGenerator.new()

var _board_root: Node3D
var _highlight_root: Node3D
var _units_root: Node3D
var _cursor_mesh: MeshInstance3D

var _state: int = PhaseState.IDLE
var _turn_number: int = 1
var _selected_unit: UnitState = null
var _move_origin: Vector2i = Vector2i.ZERO
var _reachable_tiles: Dictionary = {}
var _attackable_enemies: Array[UnitState] = []
var _valid_target_tiles: Array[Vector2i] = []

var _confirm_kind: int = ConfirmKind.BASIC_ATTACK
var _pending_target: UnitState = null
var _pending_skill: SkillData = null
var _pending_item: ItemData = null
var _pending_target_tile: Vector2i = Vector2i.ZERO

var _hover_tile: Vector2i = Vector2i(-1, -1)
var _camera_zoom: float = 10.5
var _current_encounter: Dictionary = {}
var _reward_granted: bool = false


func _ready() -> void:
	rng.randomize()
	_board_root = Node3D.new()
	_highlight_root = Node3D.new()
	_units_root = Node3D.new()
	add_child(_board_root)
	add_child(_highlight_root)
	add_child(_units_root)

	_build_cursor()
	_connect_hud()
	_start_new_battle()


func _connect_hud() -> void:
	hud.end_turn_pressed.connect(_on_end_turn_pressed)
	hud.wait_pressed.connect(_on_wait_pressed)
	hud.cancel_pressed.connect(_on_cancel_pressed)
	hud.confirm_attack_pressed.connect(_on_confirm_action_pressed)
	hud.restart_pressed.connect(_start_new_battle)
	hud.return_to_hub_pressed.connect(_on_return_to_hub_pressed)
	hud.skills_menu_pressed.connect(_on_skills_menu_pressed)
	hud.items_menu_pressed.connect(_on_items_menu_pressed)
	hud.skill_selected.connect(_on_skill_selected)
	hud.item_selected.connect(_on_item_selected)
	hud.dungeon_continue_pressed.connect(_on_dungeon_continue_pressed)
	hud.dungeon_reload_checkpoint_pressed.connect(_on_dungeon_reload_checkpoint_pressed)
	hud.dungeon_retreat_pressed.connect(_on_dungeon_retreat_pressed)


func _build_cursor() -> void:
	_cursor_mesh = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(0.90, 0.90)
	_cursor_mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.92, 0.25, 0.45)
	_cursor_mesh.material_override = mat
	_cursor_mesh.visible = false
	add_child(_cursor_mesh)


func _start_new_battle() -> void:
	for child in _board_root.get_children():
		child.queue_free()
	for child in _highlight_root.get_children():
		child.queue_free()
	for child in _units_root.get_children():
		child.queue_free()
	unit_views.clear()

	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		var enc_id: String = "sub_enc_1"
		if gs.is_in_dungeon():
			enc_id = str(gs.active_dungeon.get("pending_encounter_id", "sub_enc_1"))
		if enc_id == "":
			enc_id = "sub_enc_1"
		_current_encounter = DungeonCatalog.build_encounter(enc_id)
		grid_map = _current_encounter["map"]
		units = []
		var spawns: Array = _current_encounter["ally_spawns"]
		var party_st: Array = gs.active_dungeon.get("party_state", []) if gs.is_in_dungeon() else []
		for i in range(gs.roster.size()):
			var ud: UnitData = gs.roster[i]
			var spawn_pos: Vector2i = spawns[i] if i < spawns.size() else Vector2i(0, i)
			var carry_hp: int = -1
			var carry_mp: int = -1
			for ps in party_st:
				if str(ps.get("id", "")) == ud.id:
					carry_hp = int(ps.get("hp", -1))
					carry_mp = int(ps.get("mp", -1))
					break
			units.append(UnitState.new(ud, spawn_pos, carry_hp, carry_mp))
		var enemies: Array[UnitState] = _current_encounter["enemies"]
		for e in enemies:
			units.append(e)
	else:
		grid_map = RosterFactory.create_demo_map()
		units = RosterFactory.create_demo_units()
		_current_encounter = {
			"id": "demo",
			"title": "街区清剿",
			"reward_credits": 250,
			"reward_exp": 60,
			"reward_job_exp": 50,
			"victory_bp": 20,
			"defeat_bp": 10,
			"is_boss": false,
			"boss_drop_ids": [],
		}

	_reward_granted = false
	_turn_number = 1
	_selected_unit = null
	_pending_target = null
	_pending_skill = null
	_pending_item = null
	_state = PhaseState.IDLE

	_build_board_meshes()
	_spawn_unit_views()

	var buff_labels: PackedStringArray = []
	if gs != null and gs.is_in_dungeon():
		var pending_buffs: Array[Dictionary] = gs.consume_dungeon_next_battle_buffs()
		for b in pending_buffs:
			buff_labels.append(str(b.get("label", "增益")))
			var turns: int = int(b.get("turns", 3))
			for u in units:
				if not u.is_ally() or not u.is_alive():
					continue
				if int(b.get("atk_up", 0)) > 0:
					u.apply_status("atk_up", int(b["atk_up"]), turns)
				if int(b.get("def_up", 0)) > 0:
					u.apply_status("def_up", int(b["def_up"]), turns)
				if int(b.get("spd_up", 0)) > 0:
					u.apply_status("spd_up", int(b["spd_up"]), turns)
				if int(b.get("shield", 0)) > 0:
					u.shield += int(b["shield"])
				var uv: UnitView = unit_views.get(u)
				if uv != null:
					uv.sync_from_state()

	camera_rig.position = Vector3(float(grid_map.width - 1) * 0.5, 0.0, float(grid_map.height - 1) * 0.5)
	camera.position = Vector3(0.0, _camera_zoom, _camera_zoom * 0.85)
	camera.look_at(camera_rig.position, Vector3.UP)

	hud.hide_result()
	hud.hide_forecast()
	hud.hide_sub_menu()
	hud.show_unit(null)
	hud.set_action_buttons(false, false)
	hud.set_phase(_turn_number, true)
	var buff_txt: String = " | 已生效迷宫增益: " + ", ".join(buff_labels) if not buff_labels.is_empty() else ""
	hud.set_log("【%s】第 1 回合开始！点击我方单位移动、攻击或使用技能/道具%s。" % [str(_current_encounter.get("title", "遭遇战")), buff_txt])


func _build_board_meshes() -> void:
	var floor_scene: PackedScene = load("res://assets/generated/tile_floor.glb") as PackedScene if ResourceLoader.exists("res://assets/generated/tile_floor.glb") else null
	var cover_scene: PackedScene = load("res://assets/generated/tile_cover.glb") as PackedScene if ResourceLoader.exists("res://assets/generated/tile_cover.glb") else null
	var wall_scene: PackedScene = load("res://assets/generated/tile_wall.glb") as PackedScene if ResourceLoader.exists("res://assets/generated/tile_wall.glb") else null

	for y in range(grid_map.height):
		for x in range(grid_map.width):
			var pos := Vector2i(x, y)
			var t: int = grid_map.get_terrain(pos)
			var tile_node: Node3D = null
			if t == GridMapData.Terrain.TERRAIN_PLAIN and floor_scene != null:
				tile_node = floor_scene.instantiate() as Node3D
			elif t == GridMapData.Terrain.TERRAIN_COVER and cover_scene != null:
				tile_node = cover_scene.instantiate() as Node3D
			elif t == GridMapData.Terrain.TERRAIN_WALL and wall_scene != null:
				tile_node = wall_scene.instantiate() as Node3D

			if tile_node == null:
				tile_node = _make_fallback_tile(t)
			tile_node.position = Vector3(float(x) * TILE_SIZE, 0.0, float(y) * TILE_SIZE)
			_board_root.add_child(tile_node)


func _make_fallback_tile(t: int) -> Node3D:
	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	var mat := StandardMaterial3D.new()
	if t == GridMapData.Terrain.TERRAIN_WALL:
		box.size = Vector3(0.9, 1.3, 0.9)
		mesh_inst.position = Vector3(0.0, 0.65, 0.0)
		mat.albedo_color = Color(0.14, 0.16, 0.20)
	elif t == GridMapData.Terrain.TERRAIN_COVER:
		box.size = Vector3(0.92, 0.45, 0.5)
		mesh_inst.position = Vector3(0.0, 0.22, 0.0)
		mat.albedo_color = Color(0.32, 0.40, 0.48)
	else:
		box.size = Vector3(0.94, 0.14, 0.94)
		mesh_inst.position = Vector3(0.0, -0.07, 0.0)
		mat.albedo_color = Color(0.22, 0.25, 0.30)
	mesh_inst.mesh = box
	mesh_inst.material_override = mat
	return mesh_inst


func _spawn_unit_views() -> void:
	for u in units:
		var view := UnitView.new()
		_units_root.add_child(view)
		view.setup(u, TILE_SIZE)
		unit_views[u] = view


func _process(delta: float) -> void:
	_update_camera(delta)
	_update_hover_tile()


func _update_camera(delta: float) -> void:
	var move_vec := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move_vec.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move_vec.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move_vec.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move_vec.x += 1.0

	if move_vec.length() > 0.01:
		move_vec = move_vec.normalized()
		var basis := camera_rig.global_transform.basis
		var forward := Vector3(basis.z.x, 0.0, basis.z.z).normalized()
		var right := Vector3(basis.x.x, 0.0, basis.x.z).normalized()
		camera_rig.position += (right * move_vec.x + forward * move_vec.y) * 7.5 * delta

	if Input.is_key_pressed(KEY_Q):
		camera_rig.rotate_y(1.6 * delta)
	if Input.is_key_pressed(KEY_E):
		camera_rig.rotate_y(-1.6 * delta)


func _update_hover_tile() -> void:
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var ray_origin: Vector3 = camera.project_ray_origin(mouse_pos)
	var ray_dir: Vector3 = camera.project_ray_normal(mouse_pos)
	var ground_plane := Plane(Vector3.UP, 0.0)
	var hit_variant: Variant = ground_plane.intersects_ray(ray_origin, ray_dir)
	if hit_variant == null:
		_cursor_mesh.visible = false
		_hover_tile = Vector2i(-1, -1)
		return

	var hit: Vector3 = hit_variant
	var gx: int = roundi(hit.x / TILE_SIZE)
	var gy: int = roundi(hit.z / TILE_SIZE)
	var gp := Vector2i(gx, gy)
	if not grid_map.in_bounds(gp):
		_cursor_mesh.visible = false
		_hover_tile = Vector2i(-1, -1)
		return

	if gp != _hover_tile:
		_hover_tile = gp
		_cursor_mesh.position = Vector3(float(gp.x) * TILE_SIZE, 0.02, float(gp.y) * TILE_SIZE)
		_cursor_mesh.visible = true
		hud.set_terrain_text(grid_map.get_terrain_name(gp))
		if _state == PhaseState.SKILL_TARGET and _pending_skill != null and _pending_skill.aoe_radius > 0:
			_show_selection_highlights()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_camera_zoom = clampf(_camera_zoom - 1.0, 5.5, 18.0)
			camera.position = Vector3(0.0, _camera_zoom, _camera_zoom * 0.85)
			camera.look_at(camera_rig.position, Vector3.UP)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_camera_zoom = clampf(_camera_zoom + 1.0, 5.5, 18.0)
			camera.position = Vector3(0.0, _camera_zoom, _camera_zoom * 0.85)
			camera.look_at(camera_rig.position, Vector3.UP)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			_handle_left_click()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			_on_cancel_pressed()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_on_cancel_pressed()


func _clear_highlights() -> void:
	for child in _highlight_root.get_children():
		child.queue_free()


func _add_tile_highlight(pos: Vector2i, color: Color) -> void:
	var mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(0.86, 0.86)
	mi.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	mi.material_override = mat
	mi.position = Vector3(float(pos.x) * TILE_SIZE, 0.014, float(pos.y) * TILE_SIZE)
	_highlight_root.add_child(mi)


func _show_selection_highlights() -> void:
	_clear_highlights()
	if _selected_unit == null:
		return

	if _state == PhaseState.SKILL_TARGET:
		var is_ally_skill: bool = (_pending_skill != null and (_pending_skill.target_type == SkillData.TargetType.ALLY_SINGLE or _pending_skill.target_type == SkillData.TargetType.ALLY_ALL or _pending_skill.target_type == SkillData.TargetType.SELF))
		var base_col: Color = Color(0.20, 0.90, 0.45, 0.45) if is_ally_skill else Color(0.85, 0.35, 0.95, 0.40)
		for tp in _valid_target_tiles:
			_add_tile_highlight(tp, base_col)
		if _pending_skill != null and _pending_skill.aoe_radius > 0 and _valid_target_tiles.has(_hover_tile):
			for ap in CombatResolver.get_skill_aoe_tiles(_hover_tile, _pending_skill.aoe_radius, grid_map):
				_add_tile_highlight(ap, Color(1.0, 0.55, 0.15, 0.55))
		return

	if _state == PhaseState.ITEM_TARGET:
		for tp in _valid_target_tiles:
			_add_tile_highlight(tp, Color(0.25, 0.92, 0.55, 0.48))
		return

	if _state == PhaseState.UNIT_SELECTED:
		for pos_key in _reachable_tiles.keys():
			var pos: Vector2i = pos_key
			_add_tile_highlight(pos, Color(0.20, 0.58, 1.0, 0.36))
	for enemy in _attackable_enemies:
		_add_tile_highlight(enemy.grid_pos, Color(1.0, 0.25, 0.25, 0.48))


func _find_ally_at_tile(pos: Vector2i, include_dead: bool) -> UnitState:
	for u in units:
		if u.is_ally() and u.grid_pos == pos:
			if include_dead or u.is_alive():
				return u
	return null


func _handle_left_click() -> void:
	if _state == PhaseState.ANIMATING or _state == PhaseState.ENEMY_PHASE or _state == PhaseState.BATTLE_OVER:
		return
	if not grid_map.in_bounds(_hover_tile):
		return

	var clicked_unit: UnitState = grid_map.get_unit_at(_hover_tile, units)

	if _state == PhaseState.IDLE:
		if clicked_unit != null:
			hud.show_unit(clicked_unit)
			if clicked_unit.is_ally() and not clicked_unit.has_acted:
				_select_unit(clicked_unit)
		return

	if _state == PhaseState.UNIT_SELECTED:
		if clicked_unit != null and not clicked_unit.is_ally() and _attackable_enemies.has(clicked_unit):
			_open_basic_forecast(clicked_unit)
			return
		if clicked_unit != null and clicked_unit.is_ally() and not clicked_unit.has_acted and clicked_unit != _selected_unit:
			_select_unit(clicked_unit)
			return
		if _reachable_tiles.has(_hover_tile):
			_preview_move_to(_hover_tile)
			return
		return

	if _state == PhaseState.ACTION_SELECT:
		if clicked_unit != null and not clicked_unit.is_ally() and _attackable_enemies.has(clicked_unit):
			_open_basic_forecast(clicked_unit)
			return
		if _hover_tile == _selected_unit.grid_pos:
			_on_wait_pressed()
		return

	if _state == PhaseState.SKILL_TARGET:
		if _valid_target_tiles.has(_hover_tile):
			_open_skill_forecast(_hover_tile)
		return

	if _state == PhaseState.ITEM_TARGET:
		if _valid_target_tiles.has(_hover_tile):
			var tgt: UnitState = _find_ally_at_tile(_hover_tile, _pending_item != null and _pending_item.revive)
			if tgt != null:
				_open_item_forecast(tgt)
		return

	if _state == PhaseState.FORECAST_CONFIRM:
		if _confirm_kind == ConfirmKind.BASIC_ATTACK and clicked_unit == _pending_target:
			_on_confirm_action_pressed()
		elif _confirm_kind == ConfirmKind.ACTIVE_SKILL and _hover_tile == _pending_target_tile:
			_on_confirm_action_pressed()
		else:
			_on_cancel_pressed()


func _select_unit(u: UnitState) -> void:
	_selected_unit = u
	_move_origin = u.grid_pos
	_state = PhaseState.UNIT_SELECTED
	_reachable_tiles = grid_map.get_reachable_tiles(u, units)
	_attackable_enemies = grid_map.get_attackable_enemies_from(u.grid_pos, u, units)
	hud.show_unit(u)
	hud.hide_sub_menu()
	hud.set_action_buttons(true, true)
	_show_selection_highlights()


func _preview_move_to(target_pos: Vector2i) -> void:
	var path: Array[Vector2i] = grid_map.get_shortest_path(_move_origin, target_pos, _selected_unit, units)
	_state = PhaseState.ANIMATING
	_clear_highlights()
	hud.hide_sub_menu()
	_selected_unit.grid_pos = target_pos
	var view: UnitView = unit_views[_selected_unit]
	await view.animate_move(path)
	view.sync_from_state()

	_state = PhaseState.ACTION_SELECT
	_attackable_enemies = grid_map.get_attackable_enemies_from(_selected_unit.grid_pos, _selected_unit, units)
	hud.set_action_buttons(true, true)
	_show_selection_highlights()
	if _attackable_enemies.size() > 0:
		hud.set_log("点击红色敌人普攻，或选择右下角「技能」「道具」「待机」。")
	else:
		hud.set_log("可选择「技能」「道具」「待机」，或右键撤销移动。")


func _on_skills_menu_pressed() -> void:
	if _selected_unit == null or (_state != PhaseState.UNIT_SELECTED and _state != PhaseState.ACTION_SELECT):
		return
	hud.show_skills_menu(_selected_unit)


func _on_items_menu_pressed() -> void:
	if _selected_unit == null or (_state != PhaseState.UNIT_SELECTED and _state != PhaseState.ACTION_SELECT):
		return
	var gs: Node = get_node_or_null("/root/GameState")
	hud.show_items_menu(gs)


func _on_skill_selected(skill_id: String) -> void:
	if _selected_unit == null:
		return
	var sk: SkillData = SkillCatalog.get_skill(skill_id)
	if sk == null or not CombatResolver.can_use_skill(_selected_unit, sk):
		return
	_pending_skill = sk
	hud.hide_sub_menu()

	if sk.target_type == SkillData.TargetType.SELF or sk.target_type == SkillData.TargetType.ALLY_ALL:
		_open_skill_forecast(_selected_unit.grid_pos)
		return

	_valid_target_tiles = CombatResolver.get_skill_target_tiles(_selected_unit, sk, grid_map, units)
	if _valid_target_tiles.is_empty():
		hud.set_log("【%s】射程内没有有效目标！" % sk.display_name)
		return
	_state = PhaseState.SKILL_TARGET
	_show_selection_highlights()
	hud.set_action_buttons(false, true)
	hud.set_log("请点击高亮目标格施放【%s】（右键取消）。" % sk.display_name)


func _on_item_selected(item_id: String) -> void:
	if _selected_unit == null:
		return
	var it: ItemData = ItemCatalog.get_item(item_id)
	if it == null:
		return
	_pending_item = it
	hud.hide_sub_menu()

	if it.aoe_allies:
		_open_item_forecast(_selected_unit)
		return

	_valid_target_tiles = []
	for u in units:
		if not u.is_ally():
			continue
		if not u.is_alive() and not it.revive:
			continue
		if GridMapData.manhattan(_selected_unit.grid_pos, u.grid_pos) <= 2:
			_valid_target_tiles.append(u.grid_pos)
	if _valid_target_tiles.is_empty():
		hud.set_log("周围 2 格内没有可使用【%s】的队友！" % it.display_name)
		return
	_state = PhaseState.ITEM_TARGET
	_show_selection_highlights()
	hud.set_action_buttons(false, true)
	hud.set_log("请点击 2 格内的高亮我方单位使用【%s】。" % it.display_name)


func _open_basic_forecast(target: UnitState) -> void:
	_confirm_kind = ConfirmKind.BASIC_ATTACK
	_pending_target = target
	_pending_target_tile = target.grid_pos
	_state = PhaseState.FORECAST_CONFIRM
	hud.hide_sub_menu()
	var fc: Dictionary = CombatResolver.compute_forecast(_selected_unit, target, grid_map)
	hud.show_forecast(_selected_unit, target, fc)
	hud.set_action_buttons(false, true)


func _open_skill_forecast(target_tile: Vector2i) -> void:
	_confirm_kind = ConfirmKind.ACTIVE_SKILL
	_pending_target_tile = target_tile
	_state = PhaseState.FORECAST_CONFIRM
	var fc: Dictionary = CombatResolver.compute_skill_forecast(_selected_unit, _pending_skill, target_tile, units, grid_map)
	hud.show_skill_forecast(_selected_unit, _pending_skill, fc)
	hud.set_action_buttons(false, true)


func _open_item_forecast(target: UnitState) -> void:
	_confirm_kind = ConfirmKind.CONSUMABLE_ITEM
	_pending_target = target
	_pending_target_tile = target.grid_pos
	_state = PhaseState.FORECAST_CONFIRM
	hud.show_item_forecast(_selected_unit, _pending_item, target)
	hud.set_action_buttons(false, true)


func _on_confirm_action_pressed() -> void:
	if _state != PhaseState.FORECAST_CONFIRM or _selected_unit == null:
		return
	hud.hide_forecast()
	hud.hide_sub_menu()
	hud.set_action_buttons(false, false)
	_clear_highlights()
	_state = PhaseState.ANIMATING

	var actor: UnitState = _selected_unit
	actor.has_acted = true

	var res: Dictionary = {}
	if _confirm_kind == ConfirmKind.BASIC_ATTACK and _pending_target != null:
		res = CombatResolver.resolve_combat(actor, _pending_target, grid_map, rng)
	elif _confirm_kind == ConfirmKind.ACTIVE_SKILL and _pending_skill != null:
		res = CombatResolver.resolve_skill(actor, _pending_skill, _pending_target_tile, units, grid_map, rng)
	elif _confirm_kind == ConfirmKind.CONSUMABLE_ITEM and _pending_item != null:
		var gs: Node = get_node_or_null("/root/GameState")
		if gs != null:
			gs.consume_item(_pending_item.id)
		res = CombatResolver.resolve_consumable(actor, _pending_item, _pending_target, units)

	await _play_action_sequence(res, actor)

	_selected_unit = null
	_pending_target = null
	_pending_skill = null
	_pending_item = null
	if _check_battle_end():
		return

	_state = PhaseState.IDLE
	_auto_end_turn_if_all_acted()


func _play_action_sequence(res: Dictionary, actor: UnitState) -> void:
	var steps: Array = res.get("steps", [])
	var log_parts: PackedStringArray = []
	for step in steps:
		var s_atk: UnitState = step["attacker"]
		var s_def: UnitState = step["defender"]
		var atk_view: UnitView = unit_views[s_atk]
		var def_view: UnitView = unit_views[s_def]
		var kind: String = str(step.get("kind", "damage"))

		if kind == "damage":
			await atk_view.animate_attack_lunge(def_view.position)
			if bool(step["hit"]):
				var dmg: int = int(step["damage"])
				var is_crit: bool = bool(step["crit"])
				var tag: String = "暴击! -%d" % dmg if is_crit else "-%d" % dmg
				var col: Color = Color(1.0, 0.85, 0.20) if is_crit else Color(1.0, 0.35, 0.35)
				def_view.sync_from_state()
				await def_view.show_floating_text(tag, col)
				log_parts.append("%s %s %s (%d)" % [s_atk.data.unit_name, "暴击" if is_crit else "命中", s_def.data.unit_name, dmg])
			else:
				await def_view.show_floating_text("MISS", Color(0.75, 0.82, 0.90))
				log_parts.append("%s 攻击 %s 未命中" % [s_atk.data.unit_name, s_def.data.unit_name])
		else:
			def_view.sync_from_state()
			var h_amt: int = int(step.get("heal", 0))
			var mp_amt: int = int(step.get("mp_gain", 0))
			var sh_amt: int = int(step.get("shield_gain", 0))
			var f_parts: PackedStringArray = []
			if kind == "revive":
				f_parts.append("复苏 +%dHP" % h_amt)
			elif h_amt > 0:
				f_parts.append("+%dHP" % h_amt)
			if mp_amt > 0:
				f_parts.append("+%dMP" % mp_amt)
			if sh_amt > 0:
				f_parts.append("盾+%d" % sh_amt)
			if f_parts.is_empty():
				f_parts.append("强化!")
			var tag_str: String = " ".join(f_parts)
			await def_view.show_floating_text(tag_str, Color(0.35, 0.95, 0.55))
			log_parts.append("%s → %s (%s)" % [s_atk.data.unit_name, s_def.data.unit_name, tag_str])

		atk_view.sync_from_state()
		def_view.sync_from_state()

	if bool(res.get("refreshed_attacker", false)):
		var m_name: String = str(res["refresh_mastery_name"])
		var atk_view: UnitView = unit_views[actor]
		atk_view.sync_from_state()
		await atk_view.show_floating_text("再行动!", Color(0.25, 0.95, 0.90))
		log_parts.append("触发【%s】再行动!" % m_name)

	if not log_parts.is_empty():
		hud.set_log(" | ".join(log_parts))


func _on_wait_pressed() -> void:
	if _selected_unit == null:
		return
	if _state != PhaseState.ACTION_SELECT and _state != PhaseState.UNIT_SELECTED:
		return
	_selected_unit.has_acted = true
	_selected_unit.restore_mp(2)
	var view: UnitView = unit_views[_selected_unit]
	view.sync_from_state()
	hud.set_log("%s 待机整备，回复 +2 MP。" % _selected_unit.data.unit_name)
	_selected_unit = null
	_pending_target = null
	_clear_highlights()
	hud.hide_forecast()
	hud.hide_sub_menu()
	hud.set_action_buttons(false, false)
	_state = PhaseState.IDLE
	_auto_end_turn_if_all_acted()


func _on_cancel_pressed() -> void:
	hud.hide_sub_menu()
	if _state == PhaseState.FORECAST_CONFIRM:
		hud.hide_forecast()
		_pending_target = null
		_pending_skill = null
		_pending_item = null
		_state = PhaseState.ACTION_SELECT if _selected_unit.grid_pos != _move_origin else PhaseState.UNIT_SELECTED
		hud.set_action_buttons(true, true)
		_show_selection_highlights()
		return

	if _state == PhaseState.SKILL_TARGET or _state == PhaseState.ITEM_TARGET:
		_pending_skill = null
		_pending_item = null
		_state = PhaseState.ACTION_SELECT if _selected_unit.grid_pos != _move_origin else PhaseState.UNIT_SELECTED
		hud.set_action_buttons(true, true)
		_show_selection_highlights()
		return

	if _state == PhaseState.ACTION_SELECT and _selected_unit != null:
		_selected_unit.grid_pos = _move_origin
		var view: UnitView = unit_views[_selected_unit]
		view.sync_from_state()
		_state = PhaseState.UNIT_SELECTED
		_attackable_enemies = grid_map.get_attackable_enemies_from(_selected_unit.grid_pos, _selected_unit, units)
		hud.set_action_buttons(true, true)
		_show_selection_highlights()
		return

	if _state == PhaseState.UNIT_SELECTED:
		_selected_unit = null
		_clear_highlights()
		hud.set_action_buttons(false, false)
		_state = PhaseState.IDLE


func _auto_end_turn_if_all_acted() -> void:
	for u in units:
		if u.is_alive() and u.is_ally() and not u.has_acted:
			return
	_start_enemy_phase()


func _on_end_turn_pressed() -> void:
	if _state == PhaseState.ANIMATING or _state == PhaseState.ENEMY_PHASE or _state == PhaseState.BATTLE_OVER:
		return
	_selected_unit = null
	_pending_target = null
	_pending_skill = null
	_pending_item = null
	_clear_highlights()
	hud.hide_forecast()
	hud.hide_sub_menu()
	hud.set_action_buttons(false, false)
	_start_enemy_phase()


func _start_enemy_phase() -> void:
	_state = PhaseState.ENEMY_PHASE
	hud.set_phase(_turn_number, false)
	hud.set_log("敌方回合行动中...")

	for u in units:
		if not u.is_alive() or u.is_ally():
			continue
		u.reset_turn()
		u.apply_turn_start_regen()
		u.tick_statuses()
		var ev: UnitView = unit_views[u]
		ev.sync_from_state()

	for u in units:
		if _state == PhaseState.BATTLE_OVER:
			return
		if not u.is_alive() or u.is_ally():
			continue

		var decision: Dictionary = EnemyAI.decide_action(u, units, grid_map)
		var move_to: Vector2i = decision["move_to"]
		var target: UnitState = decision["target"]
		var chosen_skill: SkillData = decision.get("skill", null)
		var target_tile: Vector2i = decision.get("target_tile", move_to)

		if move_to != u.grid_pos:
			var path: Array[Vector2i] = grid_map.get_shortest_path(u.grid_pos, move_to, u, units)
			u.grid_pos = move_to
			var view: UnitView = unit_views[u]
			await view.animate_move(path)
			view.sync_from_state()

		if chosen_skill != null and target != null:
			var s_fc: Dictionary = CombatResolver.compute_skill_forecast(u, chosen_skill, target_tile, units, grid_map)
			hud.show_skill_forecast(u, chosen_skill, s_fc, false)
			await get_tree().create_timer(0.80).timeout
			var res: Dictionary = CombatResolver.resolve_skill(u, chosen_skill, target_tile, units, grid_map, rng)
			await _play_action_sequence(res, u)
			hud.hide_forecast()
			if _check_battle_end():
				return
		elif target != null and target.is_alive():
			var fc: Dictionary = CombatResolver.compute_forecast(u, target, grid_map)
			hud.show_forecast(u, target, fc, false)
			await get_tree().create_timer(0.80).timeout
			var res: Dictionary = CombatResolver.resolve_combat(u, target, grid_map, rng)
			await _play_action_sequence(res, u)
			hud.hide_forecast()
			if _check_battle_end():
				return

		u.has_acted = true
		var u_view: UnitView = unit_views[u]
		u_view.sync_from_state()
		await get_tree().create_timer(0.18).timeout

	_turn_number += 1
	for u in units:
		if u.is_ally():
			u.reset_turn()
			if u.is_alive():
				u.apply_turn_start_regen()
				u.tick_statuses()
			var view: UnitView = unit_views[u]
			view.sync_from_state()

	_state = PhaseState.IDLE
	hud.set_phase(_turn_number, true)
	hud.set_log("第 %d 回合 — 我方行动（全员自动回复 MP 并更新状态）。" % _turn_number)


func _check_battle_end() -> bool:
	var allies_alive: int = 0
	var enemies_alive: int = 0
	for u in units:
		if u.is_alive():
			if u.is_ally():
				allies_alive += 1
			else:
				enemies_alive += 1

	var gs: Node = get_node_or_null("/root/GameState")
	var in_dng: bool = (gs != null and gs.is_in_dungeon())

	if enemies_alive == 0:
		_state = PhaseState.BATTLE_OVER
		var outcome: Dictionary = {}
		if not _reward_granted:
			_reward_granted = true
			if gs != null:
				outcome = gs.record_dungeon_battle_victory(units, _current_encounter)
		hud.show_result(true, _turn_number, in_dng, outcome)
		return true

	if allies_alive == 0:
		_state = PhaseState.BATTLE_OVER
		var outcome: Dictionary = {}
		if not _reward_granted:
			_reward_granted = true
			if gs != null:
				outcome = gs.record_battle_defeat(_current_encounter)
		hud.show_result(false, _turn_number, in_dng, outcome)
		return true

	return false


func _on_dungeon_continue_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/dungeon.tscn")


func _on_dungeon_reload_checkpoint_pressed() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.restore_dungeon_checkpoint()
	get_tree().change_scene_to_file("res://scenes/dungeon.tscn")


func _on_dungeon_retreat_pressed() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and gs.is_in_dungeon():
		gs.exit_dungeon(true)
	get_tree().change_scene_to_file("res://scenes/hub.tscn")


func _on_return_to_hub_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/hub.tscn")
