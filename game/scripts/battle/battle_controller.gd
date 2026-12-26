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
var _danger_root: Node3D
var _highlight_root: Node3D
var _path_root: Node3D
var _units_root: Node3D
var _cursor_mesh: MeshInstance3D

var _state: int = PhaseState.IDLE
var _turn_number: int = 1
var _selected_unit: UnitState = null
var _inspected_enemy: UnitState = null
var _move_origin: Vector2i = Vector2i.ZERO
var _reachable_tiles: Dictionary = {}
var _attackable_enemies: Array[UnitState] = []
var _valid_target_tiles: Array[Vector2i] = []

var _confirm_kind: int = ConfirmKind.BASIC_ATTACK
var _pending_target: UnitState = null
var _pending_skill: SkillData = null
var _hovered_dock_skill: SkillData = null
var _pending_item: ItemData = null
var _pending_target_tile: Vector2i = Vector2i.ZERO

var _show_danger_zone: bool = false
var _hover_tile: Vector2i = Vector2i(-1, -1)
var _camera_zoom: float = 10.5
var _current_encounter: Dictionary = {}
var _reward_granted: bool = false
var _pending_defeat_outcome: Dictionary = {}
var _rewind_stack: Array[Dictionary] = []
const MAX_REWIND_STEPS: int = 30


func _ready() -> void:
	rng.randomize()
	_board_root = Node3D.new()
	_danger_root = Node3D.new()
	_highlight_root = Node3D.new()
	_path_root = Node3D.new()
	_units_root = Node3D.new()
	add_child(_board_root)
	add_child(_danger_root)
	add_child(_highlight_root)
	add_child(_path_root)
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
	hud.basic_attack_mode_pressed.connect(_on_basic_attack_mode_pressed)
	hud.items_menu_pressed.connect(_on_items_menu_pressed)
	hud.skill_selected.connect(_on_skill_selected)
	hud.skill_hovered.connect(_on_skill_hovered)
	hud.skill_unhovered.connect(_on_skill_unhovered)
	hud.item_selected.connect(_on_item_selected)
	hud.danger_toggle_pressed.connect(_on_danger_toggle_pressed)
	hud.rewind_pressed.connect(_on_rewind_pressed)
	hud.dungeon_continue_pressed.connect(_on_dungeon_continue_pressed)
	hud.dungeon_reload_checkpoint_pressed.connect(_on_dungeon_reload_checkpoint_pressed)
	hud.dungeon_retreat_pressed.connect(_on_dungeon_retreat_pressed)


func _build_cursor() -> void:
	_cursor_mesh = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(0.92, 0.92)
	_cursor_mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.90, 0.28, 0.42)
	_cursor_mesh.material_override = mat
	_cursor_mesh.visible = false
	add_child(_cursor_mesh)


func _start_new_battle() -> void:
	for r_node in [_board_root, _danger_root, _highlight_root, _path_root, _units_root]:
		for child in r_node.get_children():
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
			"recommended_level": 1,
			"reward_credits": 250,
			"reward_exp": 60,
			"reward_job_exp": 50,
			"victory_bp": 40,
			"defeat_bp": 20,
			"is_boss": false,
			"boss_drop_ids": [],
		}

	_reward_granted = false
	_pending_defeat_outcome = {}
	_rewind_stack.clear()
	_turn_number = 1
	_selected_unit = null
	_inspected_enemy = null
	_pending_target = null
	_pending_skill = null
	_hovered_dock_skill = null
	_pending_item = null
	_show_danger_zone = false
	_state = PhaseState.IDLE

	_build_board_meshes()
	_spawn_unit_views()

	var buff_labels: PackedStringArray = []
	if gs != null:
		var cal_mods: Dictionary = gs.get_battle_calendar_modifiers()
		for t in cal_mods.get("tags", []):
			buff_labels.append(str(t))
		var s_sh: int = int(cal_mods.get("start_shield", 0))
		var s_mp_d: int = int(cal_mods.get("start_mp_delta", 0))
		for u in units:
			if not u.is_ally() or not u.is_alive():
				continue
			u.battle_weather_mods = cal_mods
			if s_sh > 0:
				u.shield += s_sh
			if s_mp_d < 0:
				u.mp = maxi(0, u.mp + s_mp_d)
			var uv0: UnitView = unit_views.get(u)
			if uv0 != null:
				uv0.sync_from_state()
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

	var avg_lv: float = gs.get_squad_avg_level() if gs != null else 1.0
	var rec_lv: int = int(_current_encounter.get("recommended_level", 1))
	hud.set_encounter_header(str(_current_encounter.get("title", "遭遇战")), rec_lv, avg_lv)
	hud.set_danger_button_active(false)
	hud.set_rewind_count(0, true)
	hud.hide_result()
	hud.hide_forecast()
	hud.hide_sub_menu()
	hud.show_unit(null)
	hud.show_action_dock(null, "", false, false)
	hud.clear_on_grid_previews()
	hud.set_phase(_turn_number, true)
	var buff_txt: String = " | 迷宫增益: " + ", ".join(buff_labels) if not buff_labels.is_empty() else ""
	hud.set_log("点击我方成员查看移动+攻击范围，悬停敌人即时预览血条！[R]危险范围 [Z]悔棋回溯 [Tab]切换成员%s" % buff_txt)


func _build_board_meshes() -> void:
	# Batched MultiMesh board builder using cached GLB meshes (<2ms vs 80x GLB scene instantiations!)
	var gs: Node = get_node_or_null("/root/GameState")
	var terrain_positions: Dictionary = {
		GridMapData.Terrain.TERRAIN_PLAIN: [],
		GridMapData.Terrain.TERRAIN_COVER: [],
		GridMapData.Terrain.TERRAIN_WALL: [],
	}
	for y in range(grid_map.height):
		for x in range(grid_map.width):
			var pos := Vector2i(x, y)
			var t: int = grid_map.get_terrain(pos)
			if terrain_positions.has(t):
				terrain_positions[t].append(Vector3(float(x) * TILE_SIZE, 0.0, float(y) * TILE_SIZE))

	var glb_paths: Dictionary = {
		GridMapData.Terrain.TERRAIN_PLAIN: "res://assets/generated/tile_floor.glb",
		GridMapData.Terrain.TERRAIN_COVER: "res://assets/generated/tile_cover.glb",
		GridMapData.Terrain.TERRAIN_WALL: "res://assets/generated/tile_wall.glb",
	}

	for t_key in terrain_positions.keys():
		var positions: Array = terrain_positions[t_key]
		if positions.is_empty():
			continue
		var specs: Array[Dictionary] = []
		if gs != null:
			specs = gs.get_cached_tile_meshes(str(glb_paths[t_key]))
		if not specs.is_empty():
			for spec in specs:
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = spec["mesh"]
				mm.instance_count = positions.size()
				var base_xform: Transform3D = spec["transform"]
				for i in range(positions.size()):
					var world_xform := Transform3D(Basis.IDENTITY, positions[i]) * base_xform
					mm.set_instance_transform(i, world_xform)
				var mmi := MultiMeshInstance3D.new()
				mmi.multimesh = mm
				if spec["material"] != null:
					mmi.material_override = spec["material"]
				_board_root.add_child(mmi)
		else:
			for p in positions:
				var tile_node: Node3D = _make_fallback_tile(t_key)
				tile_node.position = p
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
	_update_unit_plates()


func _update_unit_plates() -> void:
	if camera == null or hud == null:
		return
	var entries: Array[Dictionary] = []
	for u in units:
		if not u.is_alive():
			continue
		var uv: UnitView = unit_views.get(u)
		if uv == null:
			continue
		var anchor_w: Vector3 = uv.get_bar_anchor_world()
		if camera.is_position_behind(anchor_w):
			continue
		var screen_p: Vector2 = camera.unproject_position(anchor_w)
		entries.append({"unit": u, "pos": screen_p})
	hud.update_unit_plates(entries)


func _update_camera(delta: float) -> void:
	var move_vec := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		if _state == PhaseState.IDLE or _state == PhaseState.ENEMY_PHASE or _state == PhaseState.ANIMATING:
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
		_cursor_mesh.position = Vector3(float(gp.x) * TILE_SIZE, 0.025, float(gp.y) * TILE_SIZE)
		_cursor_mesh.visible = true
		hud.set_terrain_text(grid_map.get_terrain_name(gp))
		_on_hover_tile_changed(gp)


func _on_hover_tile_changed(gp: Vector2i) -> void:
	if _state == PhaseState.ANIMATING or _state == PhaseState.ENEMY_PHASE or _state == PhaseState.BATTLE_OVER:
		return

	if _state == PhaseState.UNIT_SELECTED or _state == PhaseState.ACTION_SELECT:
		_update_move_path_and_hover_preview(gp)
	elif _state == PhaseState.SKILL_TARGET:
		_show_selection_highlights()
		_update_skill_hover_preview(gp)
	elif _state == PhaseState.IDLE:
		var u_at: UnitState = grid_map.get_unit_at(gp, units)
		if u_at != null:
			hud.show_unit(u_at)


func _update_move_path_and_hover_preview(gp: Vector2i) -> void:
	_clear_node(_path_root)
	if _selected_unit == null:
		hud.clear_on_grid_previews()
		return

	# Check if hovering an attackable enemy -> INSTANT FIRE EMBLEM ON-GRID HP BAR PREVIEW!
	var hovered_unit: UnitState = grid_map.get_unit_at(gp, units)
	if hovered_unit != null and not hovered_unit.is_ally() and _attackable_enemies.has(hovered_unit):
		var fc: Dictionary = CombatResolver.compute_forecast(_selected_unit, hovered_unit, grid_map)
		_push_basic_forecast_to_grid(_selected_unit, hovered_unit, fc)
		_set_unit_selection_rings(_selected_unit, [hovered_unit])
		return

	hud.clear_on_grid_previews()
	_set_unit_selection_rings(_selected_unit, [])

	# If UNIT_SELECTED and hovering a reachable move tile -> draw movement path + preview attack range from that tile!
	if _state == PhaseState.UNIT_SELECTED and _reachable_tiles.has(gp) and gp != _selected_unit.grid_pos:
		var path: Array[Vector2i] = grid_map.get_shortest_path(_move_origin, gp, _selected_unit, units)
		for p in path:
			_add_tile_mesh(_path_root, p, Color(0.32, 0.94, 1.0, 0.65), 0.44, 0.024)
		# Preview tiles attackable from this hovered destination!
		for atk_t in grid_map.get_attackable_tiles_from(gp, _selected_unit):
			var occ: UnitState = grid_map.get_unit_at(atk_t, units)
			var col: Color = Color(1.0, 0.22, 0.22, 0.72) if (occ != null and not occ.is_ally()) else Color(1.0, 0.45, 0.25, 0.36)
			_add_tile_mesh(_path_root, atk_t, col, 0.86, 0.021)


func _update_skill_hover_preview(gp: Vector2i) -> void:
	if _selected_unit == null or _pending_skill == null:
		hud.clear_on_grid_previews()
		return
	if not _valid_target_tiles.has(gp):
		hud.clear_on_grid_previews()
		_set_unit_selection_rings(_selected_unit, [])
		return
	var fc: Dictionary = CombatResolver.compute_skill_forecast(_selected_unit, _pending_skill, gp, units, grid_map)
	_push_skill_forecast_to_grid(_selected_unit, fc)


func _push_basic_forecast_to_grid(attacker: UnitState, defender: UnitState, fc: Dictionary) -> void:
	var previews: Dictionary = {}
	var atk_hits: int = 2 if bool(fc["attacker_double"]) else 1
	var atk_each: int = int(fc["attacker_damage"])
	previews[defender] = {
		"dmg": atk_each * atk_hits,
		"per_hit": atk_each,
		"hits": atk_hits,
		"hit": int(fc["attacker_hit"]),
		"crit": int(fc["attacker_crit"]),
		"is_counter": false,
	}
	if bool(fc["defender_can_counter"]):
		var def_hits: int = 2 if bool(fc["defender_double"]) else 1
		var def_each: int = int(fc["defender_damage"])
		previews[attacker] = {
			"dmg": def_each * def_hits,
			"per_hit": def_each,
			"hits": def_hits,
			"hit": int(fc["defender_hit"]),
			"crit": int(fc["defender_crit"]),
			"is_counter": true,
		}
	hud.set_on_grid_previews(previews)


func _push_skill_forecast_to_grid(caster: UnitState, fc: Dictionary) -> void:
	var previews: Dictionary = {}
	var targeted_units: Array[UnitState] = []
	for e in fc.get("entries", []):
		var t: UnitState = e["target"]
		targeted_units.append(t)
		var k: String = str(e.get("kind", "damage"))
		if k == "damage":
			var hits: int = int(e["hits"])
			var dmg_each: int = int(e["damage"])
			previews[t] = {
				"dmg": dmg_each * hits,
				"per_hit": dmg_each,
				"hits": hits,
				"hit": int(e["hit"]),
				"crit": int(e["crit"]),
				"is_counter": false,
			}
		elif k == "heal" or k == "revive":
			previews[t] = {
				"heal": int(e["heal"]),
				"label": ("复苏 +%d" if k == "revive" else "+%d HP") % int(e["heal"]),
			}
		else:
			previews[t] = {
				"heal": int(e.get("heal", 0)),
				"shield_gain": int(e.get("shield", 0)),
				"label": "✦ 强化" + (" 盾+%d" % int(e.get("shield", 0)) if int(e.get("shield", 0)) > 0 else ""),
			}
	if bool(fc.get("can_counter", false)):
		previews[caster] = {
			"dmg": int(fc["counter_damage"]),
			"per_hit": int(fc["counter_damage"]),
			"hits": 1,
			"hit": int(fc["counter_hit"]),
			"crit": int(fc["counter_crit"]),
			"is_counter": true,
		}
	hud.set_on_grid_previews(previews)
	_set_unit_selection_rings(caster, targeted_units)


func _set_unit_selection_rings(selected: UnitState, targets: Array[UnitState]) -> void:
	for u in unit_views.keys():
		var uv: UnitView = unit_views[u]
		if uv == null:
			continue
		uv.set_selection_visual(u == selected, targets.has(u))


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
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				_on_cancel_pressed()
			KEY_R:
				_on_danger_toggle_pressed()
			KEY_Z, KEY_BACKSPACE:
				_on_rewind_pressed()
			KEY_SPACE, KEY_ENTER:
				if _state == PhaseState.FORECAST_CONFIRM:
					_on_confirm_action_pressed()
			KEY_TAB:
				if _state == PhaseState.IDLE or _state == PhaseState.UNIT_SELECTED:
					_cycle_next_ready_ally()
			KEY_1:
				if _selected_unit != null and (_state == PhaseState.UNIT_SELECTED or _state == PhaseState.ACTION_SELECT or _state == PhaseState.SKILL_TARGET):
					_on_basic_attack_mode_pressed()
			KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
				if _selected_unit != null and (_state == PhaseState.UNIT_SELECTED or _state == PhaseState.ACTION_SELECT or _state == PhaseState.SKILL_TARGET):
					var sk_idx: int = int(event.keycode) - int(KEY_2)
					var sks: Array[SkillData] = _selected_unit.data.get_equipped_skills()
					if sk_idx >= 0 and sk_idx < sks.size():
						_on_skill_selected(sks[sk_idx].id)
			KEY_I:
				if _selected_unit != null and (_state == PhaseState.UNIT_SELECTED or _state == PhaseState.ACTION_SELECT):
					_on_items_menu_pressed()
			KEY_W:
				if _selected_unit != null and (_state == PhaseState.UNIT_SELECTED or _state == PhaseState.ACTION_SELECT):
					_on_wait_pressed()


func _cycle_next_ready_ally() -> void:
	var ready: Array[UnitState] = []
	for u in units:
		if u.is_alive() and u.is_ally() and not u.has_acted:
			ready.append(u)
	if ready.is_empty():
		return
	var next_idx: int = 0
	if _selected_unit != null:
		var cur_idx: int = ready.find(_selected_unit)
		if cur_idx >= 0:
			next_idx = (cur_idx + 1) % ready.size()
	_select_unit(ready[next_idx])


func _clear_node(node: Node) -> void:
	for child in node.get_children():
		child.queue_free()


func _clear_highlights() -> void:
	_clear_node(_highlight_root)
	_clear_node(_path_root)


func _add_tile_mesh(parent: Node3D, pos: Vector2i, color: Color, tile_w: float = 0.88, y_pos: float = 0.015) -> void:
	var mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(tile_w, tile_w)
	mi.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	mi.material_override = mat
	mi.position = Vector3(float(pos.x) * TILE_SIZE, y_pos, float(pos.y) * TILE_SIZE)
	parent.add_child(mi)


func _rebuild_danger_zone() -> void:
	_clear_node(_danger_root)
	if not _show_danger_zone:
		return
	var danger: Dictionary = CombatResolver.compute_enemy_danger_tiles(units, grid_map)
	for pos_key in danger.keys():
		var cnt: int = int(danger[pos_key])
		var alpha: float = clampf(0.24 + float(cnt) * 0.08, 0.24, 0.52)
		_add_tile_mesh(_danger_root, pos_key, Color(0.95, 0.14, 0.32, alpha), 0.92, 0.010)


func _on_danger_toggle_pressed() -> void:
	_show_danger_zone = not _show_danger_zone
	hud.set_danger_button_active(_show_danger_zone)
	_rebuild_danger_zone()


func _show_selection_highlights() -> void:
	_clear_highlights()

	# Individual inspected enemy threat reach in IDLE
	if _selected_unit == null:
		if _inspected_enemy != null and _inspected_enemy.is_alive():
			var e_reach: Dictionary = grid_map.get_reachable_tiles(_inspected_enemy, units)
			for rp in e_reach.keys():
				_add_tile_mesh(_highlight_root, rp, Color(0.95, 0.42, 0.16, 0.28), 0.86, 0.014)
			for tp in CombatResolver.get_unit_threat_tiles(_inspected_enemy, units, grid_map):
				if not e_reach.has(tp):
					_add_tile_mesh(_highlight_root, tp, Color(1.0, 0.18, 0.28, 0.34), 0.86, 0.014)
		return

	# Hovered skill button in bottom dock -> immediate full skill range preview!
	var preview_sk: SkillData = _pending_skill if _state == PhaseState.SKILL_TARGET else _hovered_dock_skill
	if preview_sk != null:
		var is_ally_skill: bool = (
			preview_sk.target_type == SkillData.TargetType.ALLY_SINGLE
			or preview_sk.target_type == SkillData.TargetType.ALLY_ALL
			or preview_sk.target_type == SkillData.TargetType.SELF
		)
		var range_col: Color = Color(0.18, 0.86, 0.55, 0.22) if is_ally_skill else Color(0.68, 0.32, 0.98, 0.22)
		var target_col: Color = Color(0.20, 0.96, 0.56, 0.56) if is_ally_skill else Color(0.92, 0.32, 1.0, 0.54)

		# 1) Full geometric cast radius so player immediately sees skill reach
		for y in range(grid_map.height):
			for x in range(grid_map.width):
				var p := Vector2i(x, y)
				var d: int = GridMapData.manhattan(_selected_unit.grid_pos, p)
				if d >= preview_sk.min_range and d <= preview_sk.max_range and grid_map.get_terrain(p) != GridMapData.Terrain.TERRAIN_WALL:
					_add_tile_mesh(_highlight_root, p, range_col, 0.86, 0.014)

		# 2) Valid target tiles brighter on top
		var v_tiles: Array[Vector2i] = _valid_target_tiles if _state == PhaseState.SKILL_TARGET else CombatResolver.get_skill_target_tiles(_selected_unit, preview_sk, grid_map, units)
		for tp in v_tiles:
			_add_tile_mesh(_highlight_root, tp, target_col, 0.88, 0.017)

		# 3) AOE blast splash radius around hovered tile (or confirmed tile)
		if preview_sk.aoe_radius > 0:
			var center_t: Vector2i = _pending_target_tile if _state == PhaseState.FORECAST_CONFIRM else _hover_tile
			if v_tiles.has(center_t):
				for ap in CombatResolver.get_skill_aoe_tiles(center_t, preview_sk.aoe_radius, grid_map):
					_add_tile_mesh(_highlight_root, ap, Color(1.0, 0.56, 0.14, 0.62), 0.90, 0.020)
		return

	if _state == PhaseState.ITEM_TARGET:
		for tp in _valid_target_tiles:
			_add_tile_mesh(_highlight_root, tp, Color(0.24, 0.95, 0.58, 0.52), 0.88, 0.016)
		return

	if _state == PhaseState.UNIT_SELECTED:
		# Classic Fire Emblem Blue Move + Red Outer Attack Reach!
		var min_r: int = _selected_unit.data.get_eff_min_range()
		var max_r: int = _selected_unit.data.get_eff_max_range()
		var outer_attack: Dictionary = {}
		for pos_key in _reachable_tiles.keys():
			var pos: Vector2i = pos_key
			_add_tile_mesh(_highlight_root, pos, Color(0.18, 0.58, 1.0, 0.38), 0.88, 0.014)
			for dy in range(-max_r, max_r + 1):
				for dx in range(-max_r, max_r + 1):
					var dist: int = absi(dx) + absi(dy)
					if dist < min_r or dist > max_r:
						continue
					var at := Vector2i(pos.x + dx, pos.y + dy)
					if grid_map.in_bounds(at) and grid_map.get_terrain(at) != GridMapData.Terrain.TERRAIN_WALL and not _reachable_tiles.has(at):
						outer_attack[at] = true
		for at_pos in outer_attack.keys():
			_add_tile_mesh(_highlight_root, at_pos, Color(0.96, 0.24, 0.30, 0.30), 0.88, 0.014)
	elif _state == PhaseState.ACTION_SELECT:
		# Show exact basic attack range tiles from current position!
		for at_t in grid_map.get_attackable_tiles_from(_selected_unit.grid_pos, _selected_unit):
			_add_tile_mesh(_highlight_root, at_t, Color(1.0, 0.28, 0.32, 0.32), 0.86, 0.014)

	# Bright highlight on currently attackable enemies
	for enemy in _attackable_enemies:
		_add_tile_mesh(_highlight_root, enemy.grid_pos, Color(1.0, 0.20, 0.22, 0.62), 0.90, 0.018)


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
				_inspected_enemy = null
				_select_unit(clicked_unit)
			elif not clicked_unit.is_ally():
				_inspected_enemy = clicked_unit if _inspected_enemy != clicked_unit else null
				_show_selection_highlights()
				if _inspected_enemy != null:
					hud.set_log("已显示【%s】的移动与攻击威胁范围（再次点击取消）。" % clicked_unit.data.unit_name)
		else:
			_inspected_enemy = null
			_clear_highlights()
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
	_inspected_enemy = null
	_pending_skill = null
	_hovered_dock_skill = null
	_move_origin = u.grid_pos
	_state = PhaseState.UNIT_SELECTED
	_reachable_tiles = grid_map.get_reachable_tiles(u, units)
	_attackable_enemies = grid_map.get_attackable_enemies_from(u.grid_pos, u, units)
	hud.show_unit(u)
	hud.hide_sub_menu()
	hud.hide_forecast()
	hud.clear_on_grid_previews()
	hud.show_action_dock(u, "", true, true)
	_set_unit_selection_rings(u, [])
	_show_selection_highlights()
	hud.set_log("【%s】蓝格=移动范围，红边=最大攻击触及；悬停技能按钮可预览技能范围！" % u.data.unit_name)


func _preview_move_to(target_pos: Vector2i) -> void:
	var path: Array[Vector2i] = grid_map.get_shortest_path(_move_origin, target_pos, _selected_unit, units)
	_state = PhaseState.ANIMATING
	_clear_highlights()
	hud.hide_sub_menu()
	hud.clear_on_grid_previews()
	_selected_unit.grid_pos = target_pos
	var view: UnitView = unit_views[_selected_unit]
	await view.animate_move(path)
	view.sync_from_state()

	_state = PhaseState.ACTION_SELECT
	_attackable_enemies = grid_map.get_attackable_enemies_from(_selected_unit.grid_pos, _selected_unit, units)
	hud.show_action_dock(_selected_unit, "", true, true)
	_set_unit_selection_rings(_selected_unit, [])
	_show_selection_highlights()
	if _attackable_enemies.size() > 0:
		hud.set_log("悬停/点击红格敌人即时预览血条扣血，或点击下方技能栏释放主动技！（右键撤回移动）")
	else:
		hud.set_log("可选择下方技能栏、道具、待机，或右键撤回移动。")


func _on_basic_attack_mode_pressed() -> void:
	if _selected_unit == null:
		return
	_pending_skill = null
	_hovered_dock_skill = null
	hud.hide_sub_menu()
	hud.hide_forecast()
	hud.clear_on_grid_previews()
	_state = PhaseState.ACTION_SELECT if _selected_unit.grid_pos != _move_origin else PhaseState.UNIT_SELECTED
	hud.show_action_dock(_selected_unit, "", true, true)
	_show_selection_highlights()


func _on_skill_hovered(skill_id: String) -> void:
	if _selected_unit == null or (_state != PhaseState.UNIT_SELECTED and _state != PhaseState.ACTION_SELECT):
		return
	_hovered_dock_skill = SkillCatalog.get_skill(skill_id)
	_show_selection_highlights()
	if _hovered_dock_skill != null:
		hud.set_log("技能预览【%s】：%s（射程 %d-%d%s）" % [
			_hovered_dock_skill.display_name,
			_hovered_dock_skill.description,
			_hovered_dock_skill.min_range,
			_hovered_dock_skill.max_range,
			" · AOE半径%d" % _hovered_dock_skill.aoe_radius if _hovered_dock_skill.aoe_radius > 0 else ""
		])


func _on_skill_unhovered() -> void:
	if _hovered_dock_skill != null:
		_hovered_dock_skill = null
		if _state == PhaseState.UNIT_SELECTED or _state == PhaseState.ACTION_SELECT:
			_show_selection_highlights()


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
	_hovered_dock_skill = null
	hud.hide_sub_menu()

	if sk.target_type == SkillData.TargetType.SELF or sk.target_type == SkillData.TargetType.ALLY_ALL:
		_open_skill_forecast(_selected_unit.grid_pos)
		return

	_valid_target_tiles = CombatResolver.get_skill_target_tiles(_selected_unit, sk, grid_map, units)
	if _valid_target_tiles.is_empty():
		_pending_skill = null
		hud.set_log("【%s】当前射程 (%d-%d) 内没有有效目标！可先移动后再施放。" % [sk.display_name, sk.min_range, sk.max_range])
		return
	_state = PhaseState.SKILL_TARGET
	hud.show_action_dock(_selected_unit, sk.id, true, true)
	_show_selection_highlights()
	hud.set_log("已选定【%s】：悬停高亮格可直接在敌人血条预览伤害与 AOE 波及范围，点击确认！" % sk.display_name)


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
	hud.show_action_dock(_selected_unit, "", true, false)
	hud.set_log("请点击 2 格内的高亮我方单位使用【%s】。" % it.display_name)


func _open_basic_forecast(target: UnitState) -> void:
	_confirm_kind = ConfirmKind.BASIC_ATTACK
	_pending_target = target
	_pending_target_tile = target.grid_pos
	_state = PhaseState.FORECAST_CONFIRM
	hud.hide_sub_menu()
	var fc: Dictionary = CombatResolver.compute_forecast(_selected_unit, target, grid_map)
	hud.show_forecast(_selected_unit, target, fc)
	_push_basic_forecast_to_grid(_selected_unit, target, fc)
	_set_unit_selection_rings(_selected_unit, [target])
	hud.show_action_dock(_selected_unit, "", true, false)


func _open_skill_forecast(target_tile: Vector2i) -> void:
	_confirm_kind = ConfirmKind.ACTIVE_SKILL
	_pending_target_tile = target_tile
	_state = PhaseState.FORECAST_CONFIRM
	var fc: Dictionary = CombatResolver.compute_skill_forecast(_selected_unit, _pending_skill, target_tile, units, grid_map)
	hud.show_skill_forecast(_selected_unit, _pending_skill, fc)
	_push_skill_forecast_to_grid(_selected_unit, fc)
	_show_selection_highlights()
	hud.show_action_dock(_selected_unit, _pending_skill.id, true, false)


func _open_item_forecast(target: UnitState) -> void:
	_confirm_kind = ConfirmKind.CONSUMABLE_ITEM
	_pending_target = target
	_pending_target_tile = target.grid_pos
	_state = PhaseState.FORECAST_CONFIRM
	hud.show_item_forecast(_selected_unit, _pending_item, target)
	hud.set_on_grid_previews({target: {"heal": _pending_item.heal_hp, "label": "+%d HP" % _pending_item.heal_hp}})
	hud.show_action_dock(_selected_unit, "", true, false)


func _push_rewind_snapshot(label: String) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	var u_snaps: Array[Dictionary] = []
	for u in units:
		u_snaps.append({
			"hp": u.hp,
			"mp": u.mp,
			"shield": u.shield,
			"grid_pos": u.grid_pos,
			"has_acted": u.has_acted,
			"refreshed_this_turn": u.refreshed_this_turn,
			"status_effects": u.status_effects.duplicate(true),
		})
	_rewind_stack.append({
		"turn_number": _turn_number,
		"label": label,
		"units": u_snaps,
		"consumables": gs.consumables.duplicate(true) if gs != null else {},
	})
	while _rewind_stack.size() > MAX_REWIND_STEPS:
		_rewind_stack.pop_front()
	hud.set_rewind_count(_rewind_stack.size(), true)


func _on_rewind_pressed() -> void:
	if _state == PhaseState.ANIMATING or _state == PhaseState.ENEMY_PHASE:
		return
	if _state == PhaseState.BATTLE_OVER and _reward_granted:
		return
	if _rewind_stack.is_empty():
		hud.set_log("暂无可回溯的操作记录。")
		return

	var snap: Dictionary = _rewind_stack.pop_back()
	_turn_number = int(snap.get("turn_number", 1))
	var u_snaps: Array = snap.get("units", [])
	for i in range(mini(units.size(), u_snaps.size())):
		var u: UnitState = units[i]
		var s: Dictionary = u_snaps[i]
		u.hp = int(s["hp"])
		u.mp = int(s["mp"])
		u.shield = int(s["shield"])
		u.grid_pos = s["grid_pos"]
		u.has_acted = bool(s["has_acted"])
		u.refreshed_this_turn = bool(s["refreshed_this_turn"])
		u.status_effects.clear()
		for st_e in s["status_effects"]:
			u.status_effects.append(st_e.duplicate(true))
		var uv: UnitView = unit_views.get(u)
		if uv != null:
			uv.sync_from_state()

	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and snap.has("consumables"):
		gs.consumables = (snap["consumables"] as Dictionary).duplicate(true)

	_selected_unit = null
	_inspected_enemy = null
	_pending_target = null
	_pending_skill = null
	_hovered_dock_skill = null
	_pending_item = null
	_pending_defeat_outcome = {}
	_set_unit_selection_rings(null, [])
	_clear_highlights()
	hud.hide_result()
	hud.hide_forecast()
	hud.hide_sub_menu()
	hud.clear_on_grid_previews()
	hud.show_action_dock(null, "", false, false)
	hud.set_phase(_turn_number, true)
	hud.set_rewind_count(_rewind_stack.size(), true)
	_rebuild_danger_zone()
	_state = PhaseState.IDLE
	hud.set_log("↩ 已悔棋回溯至：【%s】（剩余可回溯 %d 步）" % [str(snap.get("label", "上一步")), _rewind_stack.size()])


func _on_confirm_action_pressed() -> void:
	if _state != PhaseState.FORECAST_CONFIRM or _selected_unit == null:
		return

	# Save rewind snapshot BEFORE committing action (with unit at pre-move origin so full turn action can be undone!)
	var committed_pos: Vector2i = _selected_unit.grid_pos
	_selected_unit.grid_pos = _move_origin
	var snap_label: String = "第%d回合 · %s行动前" % [_turn_number, _selected_unit.data.unit_name]
	_push_rewind_snapshot(snap_label)
	_selected_unit.grid_pos = committed_pos

	hud.hide_forecast()
	hud.hide_sub_menu()
	hud.clear_on_grid_previews()
	hud.show_action_dock(null, "", false, false)
	hud.set_rewind_count(_rewind_stack.size(), false)
	_set_unit_selection_rings(null, [])
	_clear_highlights()
	_state = PhaseState.ANIMATING

	var actor: UnitState = _selected_unit
	actor.has_acted = true

	# Snapshot pre-combat HP/shield so multi-hit animations update HP step-by-step instead of vanishing on Hit 1!
	var pre_hp: Dictionary = {}
	var pre_sh: Dictionary = {}
	for u in units:
		pre_hp[u] = u.hp
		pre_sh[u] = u.shield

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

	await _play_action_sequence(res, actor, pre_hp, pre_sh)

	_selected_unit = null
	_pending_target = null
	_pending_skill = null
	_pending_item = null
	_rebuild_danger_zone()
	if _check_battle_end():
		return

	_state = PhaseState.IDLE
	hud.set_rewind_count(_rewind_stack.size(), true)
	_auto_end_turn_if_all_acted()


func _play_action_sequence(res: Dictionary, actor: UnitState, pre_hp: Dictionary = {}, pre_sh: Dictionary = {}) -> void:
	# Save final resolved HP/shield, then temporarily restore pre-combat visual HP so each hit animates honestly!
	var final_hp: Dictionary = {}
	var final_sh: Dictionary = {}
	for u in units:
		final_hp[u] = u.hp
		final_sh[u] = u.shield
		if pre_hp.has(u):
			u.hp = int(pre_hp[u])
			u.shield = int(pre_sh[u])
			var uv_pre: UnitView = unit_views.get(u)
			if uv_pre != null:
				uv_pre.sync_from_state()

	var steps: Array = res.get("steps", [])
	var log_parts: PackedStringArray = []
	for step in steps:
		var s_atk: UnitState = step["attacker"]
		var s_def: UnitState = step["defender"]
		var atk_view: UnitView = unit_views[s_atk]
		var def_view: UnitView = unit_views[s_def]
		var kind: String = str(step.get("kind", "damage"))

		if kind == "damage":
			# Never execute a redundant strike if the defender already reached 0 HP on an earlier hit!
			if s_def.hp <= 0:
				continue
			await atk_view.animate_attack_lunge(def_view.position)
			if step.has("target_hp_after"):
				s_def.hp = int(step["target_hp_after"])
			if step.has("target_shield_after"):
				s_def.shield = int(step["target_shield_after"])
			if step.has("attacker_hp_after"):
				s_atk.hp = int(step["attacker_hp_after"])

			if bool(step["hit"]):
				var dmg: int = int(step["damage"])
				var is_crit: bool = bool(step["crit"])
				var tag: String = "暴击! -%d" % dmg if is_crit else "-%d" % dmg
				var col: Color = Color(1.0, 0.85, 0.20) if is_crit else Color(1.0, 0.35, 0.35)
				def_view.animate_hit_shake()
				# Keep visible briefly while floating text pops if killed, then hide cleanly
				var was_killed: bool = s_def.hp <= 0
				if not was_killed:
					def_view.sync_from_state()
				await def_view.show_floating_text(tag, col)
				def_view.sync_from_state()
				log_parts.append("%s %s %s (%d)" % [s_atk.data.unit_name, "暴击" if is_crit else "命中", s_def.data.unit_name, dmg])
			else:
				await def_view.show_floating_text("MISS", Color(0.75, 0.82, 0.90))
				log_parts.append("%s 攻击 %s 未命中" % [s_atk.data.unit_name, s_def.data.unit_name])
		else:
			if final_hp.has(s_def):
				s_def.hp = int(final_hp[s_def])
				s_def.shield = int(final_sh[s_def])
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
			await def_view.show_floating_text(tag_str, Color(0.20, 0.78, 0.48))
			log_parts.append("%s → %s (%s)" % [s_atk.data.unit_name, s_def.data.unit_name, tag_str])

		atk_view.sync_from_state()
		def_view.sync_from_state()

	# Restore exact final state for all units after animation completes
	for u in units:
		u.hp = int(final_hp[u])
		u.shield = int(final_sh[u])
		var uv_fin: UnitView = unit_views.get(u)
		if uv_fin != null:
			uv_fin.sync_from_state()

	if bool(res.get("refreshed_attacker", false)):
		var m_name: String = str(res["refresh_mastery_name"])
		var atk_view: UnitView = unit_views[actor]
		atk_view.sync_from_state()
		await atk_view.show_floating_text("再行动!", Color(0.18, 0.72, 0.92))
		log_parts.append("触发【%s】再行动!" % m_name)

	if not log_parts.is_empty():
		hud.set_log(" | ".join(log_parts))


func _on_wait_pressed() -> void:
	if _selected_unit == null:
		return
	if _state != PhaseState.ACTION_SELECT and _state != PhaseState.UNIT_SELECTED:
		return
	var wait_pos: Vector2i = _selected_unit.grid_pos
	_selected_unit.grid_pos = _move_origin
	_push_rewind_snapshot("第%d回合 · %s待机前" % [_turn_number, _selected_unit.data.unit_name])
	_selected_unit.grid_pos = wait_pos

	_selected_unit.has_acted = true
	_selected_unit.restore_mp(2)
	var view: UnitView = unit_views[_selected_unit]
	view.sync_from_state()
	hud.set_log("%s 待机整备，回复 +2 MP。" % _selected_unit.data.unit_name)
	_selected_unit = null
	_pending_target = null
	_pending_skill = null
	_hovered_dock_skill = null
	_set_unit_selection_rings(null, [])
	_clear_highlights()
	hud.hide_forecast()
	hud.hide_sub_menu()
	hud.clear_on_grid_previews()
	hud.show_action_dock(null, "", false, false)
	_state = PhaseState.IDLE
	hud.set_rewind_count(_rewind_stack.size(), true)
	_auto_end_turn_if_all_acted()


func _on_cancel_pressed() -> void:
	hud.hide_sub_menu()
	hud.clear_on_grid_previews()
	_hovered_dock_skill = null
	if _state == PhaseState.FORECAST_CONFIRM:
		hud.hide_forecast()
		_pending_target = null
		_pending_skill = null
		_pending_item = null
		_state = PhaseState.ACTION_SELECT if _selected_unit.grid_pos != _move_origin else PhaseState.UNIT_SELECTED
		hud.show_action_dock(_selected_unit, "", true, true)
		_set_unit_selection_rings(_selected_unit, [])
		_show_selection_highlights()
		return

	if _state == PhaseState.SKILL_TARGET or _state == PhaseState.ITEM_TARGET:
		_pending_skill = null
		_pending_item = null
		_state = PhaseState.ACTION_SELECT if _selected_unit.grid_pos != _move_origin else PhaseState.UNIT_SELECTED
		hud.show_action_dock(_selected_unit, "", true, true)
		_set_unit_selection_rings(_selected_unit, [])
		_show_selection_highlights()
		return

	if _state == PhaseState.ACTION_SELECT and _selected_unit != null:
		_selected_unit.grid_pos = _move_origin
		var view: UnitView = unit_views[_selected_unit]
		view.sync_from_state()
		_state = PhaseState.UNIT_SELECTED
		_attackable_enemies = grid_map.get_attackable_enemies_from(_selected_unit.grid_pos, _selected_unit, units)
		hud.show_action_dock(_selected_unit, "", true, true)
		_set_unit_selection_rings(_selected_unit, [])
		_show_selection_highlights()
		return

	if _state == PhaseState.UNIT_SELECTED:
		_selected_unit = null
		_set_unit_selection_rings(null, [])
		_clear_highlights()
		hud.show_action_dock(null, "", false, false)
		_state = PhaseState.IDLE


func _auto_end_turn_if_all_acted() -> void:
	for u in units:
		if u.is_alive() and u.is_ally() and not u.has_acted:
			return
	_start_enemy_phase()


func _on_end_turn_pressed() -> void:
	if _state == PhaseState.ANIMATING or _state == PhaseState.ENEMY_PHASE or _state == PhaseState.BATTLE_OVER:
		return
	_push_rewind_snapshot("第%d回合 · 结束回合前" % _turn_number)
	_selected_unit = null
	_inspected_enemy = null
	_pending_target = null
	_pending_skill = null
	_hovered_dock_skill = null
	_pending_item = null
	_set_unit_selection_rings(null, [])
	_clear_highlights()
	hud.hide_forecast()
	hud.hide_sub_menu()
	hud.clear_on_grid_previews()
	hud.show_action_dock(null, "", false, false)
	hud.set_rewind_count(_rewind_stack.size(), false)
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
			_push_skill_forecast_to_grid(u, s_fc)
			await get_tree().create_timer(0.65).timeout
			hud.clear_on_grid_previews()
			var e_pre_hp: Dictionary = {}
			var e_pre_sh: Dictionary = {}
			for uu in units:
				e_pre_hp[uu] = uu.hp
				e_pre_sh[uu] = uu.shield
			var res: Dictionary = CombatResolver.resolve_skill(u, chosen_skill, target_tile, units, grid_map, rng)
			await _play_action_sequence(res, u, e_pre_hp, e_pre_sh)
			hud.hide_forecast()
			if _check_battle_end():
				return
		elif target != null and target.is_alive():
			var fc: Dictionary = CombatResolver.compute_forecast(u, target, grid_map)
			hud.show_forecast(u, target, fc, false)
			_push_basic_forecast_to_grid(u, target, fc)
			await get_tree().create_timer(0.65).timeout
			hud.clear_on_grid_previews()
			var e_pre_hp: Dictionary = {}
			var e_pre_sh: Dictionary = {}
			for uu in units:
				e_pre_hp[uu] = uu.hp
				e_pre_sh[uu] = uu.shield
			var res: Dictionary = CombatResolver.resolve_combat(u, target, grid_map, rng)
			await _play_action_sequence(res, u, e_pre_hp, e_pre_sh)
			hud.hide_forecast()
			if _check_battle_end():
				return

		u.has_acted = true
		var u_view: UnitView = unit_views[u]
		u_view.sync_from_state()
		await get_tree().create_timer(0.14).timeout

	_turn_number += 1
	for u in units:
		if u.is_ally():
			u.reset_turn()
			if u.is_alive():
				u.apply_turn_start_regen()
				u.tick_statuses()
			var view: UnitView = unit_views[u]
			view.sync_from_state()

	_set_unit_selection_rings(null, [])
	_rebuild_danger_zone()
	_state = PhaseState.IDLE
	hud.set_phase(_turn_number, true)
	hud.set_rewind_count(_rewind_stack.size(), true)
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
		hud.clear_on_grid_previews()
		var outcome: Dictionary = {}
		if not _reward_granted:
			_reward_granted = true
			if gs != null:
				outcome = gs.record_dungeon_battle_victory(units, _current_encounter)
				var lv_recs: Array[Dictionary] = gs.pop_pending_level_up_records()
				if not lv_recs.is_empty():
					hud.show_level_up_records(lv_recs)
		hud.show_result(true, _turn_number, in_dng, outcome)
		return true

	if allies_alive == 0:
		_state = PhaseState.BATTLE_OVER
		hud.clear_on_grid_previews()
		# Preview defeat fallback rewards without committing yet so player can Rewind without duplicating rewards!
		var exp_preview: int = maxi(15, int(int(_current_encounter.get("reward_exp", 40)) / 3))
		var jexp_preview: int = maxi(15, int(int(_current_encounter.get("reward_job_exp", 40)) / 3))
		_pending_defeat_outcome = {
			"bp_gained": int(_current_encounter.get("defeat_bp", 20)),
			"exp_gained": exp_preview,
			"job_exp_gained": jexp_preview,
			"dp_gained": maxi(1, int(exp_preview / 10)) + maxi(1, int(jexp_preview / 8)),
			"level_ups": [],
		}
		var can_rw: bool = not _rewind_stack.is_empty()
		hud.set_rewind_count(_rewind_stack.size(), can_rw)
		hud.show_result(false, _turn_number, in_dng, _pending_defeat_outcome, can_rw)
		return true

	return false


func _commit_pending_defeat_if_needed() -> void:
	if _state == PhaseState.BATTLE_OVER and not _reward_granted and not _pending_defeat_outcome.is_empty():
		_reward_granted = true
		var gs: Node = get_node_or_null("/root/GameState")
		if gs != null:
			gs.record_battle_defeat(_current_encounter)


func _on_dungeon_continue_pressed() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.change_scene_fast("res://scenes/dungeon.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/dungeon.tscn")


func _on_dungeon_reload_checkpoint_pressed() -> void:
	_commit_pending_defeat_if_needed()
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.restore_dungeon_checkpoint()
		gs.change_scene_fast("res://scenes/dungeon.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/dungeon.tscn")


func _on_dungeon_retreat_pressed() -> void:
	_commit_pending_defeat_if_needed()
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		if gs.is_in_dungeon():
			gs.exit_dungeon(true)
		gs.change_scene_fast("res://scenes/hub.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/hub.tscn")


func _on_return_to_hub_pressed() -> void:
	_commit_pending_defeat_if_needed()
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.change_scene_fast("res://scenes/hub.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/hub.tscn")
