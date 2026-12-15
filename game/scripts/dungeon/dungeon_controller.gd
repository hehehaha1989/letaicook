extends Control

class DungeonMapView extends Control:
	var controller: Node = null
	var tile_size: float = 44.0
	var offset_px: Vector2 = Vector2.ZERO

	func _draw() -> void:
		if controller == null:
			return
		var def: Dictionary = controller.dungeon_def
		var run: Dictionary = controller.run_state
		if def.is_empty() or run.is_empty():
			return
		var layout: Array = def.get("layout", [])
		var h: int = layout.size()
		var w: int = str(layout[0]).length() if h > 0 else 0
		if w == 0 or h == 0:
			return

		var pad: float = 24.0
		tile_size = floorf(minf((size.x - pad * 2.0) / float(w), (size.y - pad * 2.0) / float(h)))
		tile_size = clampf(tile_size, 28.0, 56.0)
		offset_px = Vector2((size.x - float(w) * tile_size) * 0.5, (size.y - float(h) * tile_size) * 0.5)

		var p_arr: Array = run.get("player_pos", [1, 1])
		var p_pos := Vector2i(int(p_arr[0]), int(p_arr[1]))
		var revealed: Array = run.get("revealed_tiles", [])
		var cleared: Array = run.get("cleared_encounters", [])
		var opened: Array = run.get("opened_chests", [])
		var used_springs: Array = run.get("used_springs", [])
		var resolved_events: Array = run.get("resolved_events", [])
		var used_terminals: Array = run.get("used_terminals", [])
		var theme_col: Color = def.get("theme_color", Color(0.18, 0.22, 0.28))

		for y in range(h):
			for x in range(w):
				var pos := Vector2i(x, y)
				var tk: String = DungeonCatalog.tile_key(pos)
				var rect := Rect2(offset_px + Vector2(float(x) * tile_size, float(y) * tile_size), Vector2(tile_size - 2.0, tile_size - 2.0))
				if not revealed.has(tk):
					draw_rect(rect, Color(0.03, 0.04, 0.06, 0.96))
					continue

				var ch: String = DungeonCatalog.get_tile_char(def, pos)
				var in_sight: bool = (absi(pos.x - p_pos.x) + absi(pos.y - p_pos.y)) <= 3
				var dim: float = 1.0 if in_sight else 0.52

				if ch == "#":
					draw_rect(rect, Color(0.09, 0.11, 0.15).darkened(1.0 - dim * 0.6))
					draw_rect(rect.grow(-3.0), theme_col.darkened(0.35), false, 1.5)
					continue

				var floor_col: Color = theme_col.lightened(0.12 if in_sight else -0.18)
				draw_rect(rect, floor_col)
				draw_rect(rect, Color(0.35, 0.45, 0.60, 0.30 * dim), false, 1.0)

				var font: Font = ThemeDB.fallback_font
				var center: Vector2 = rect.get_center()
				var badge: String = ""
				var badge_col: Color = Color.WHITE

				if ch == "S":
					draw_rect(rect.grow(-4.0), Color(0.16, 0.68, 0.44, 0.45 * dim))
					badge = "出"
					badge_col = Color(0.55, 1.0, 0.72, dim)
				elif ch == "R":
					draw_rect(rect.grow(-4.0), Color(0.14, 0.62, 0.85, 0.45 * dim))
					badge = "安"
					badge_col = Color(0.50, 0.94, 1.0, dim)
				elif ch == "H":
					if not used_springs.has(tk):
						draw_rect(rect.grow(-4.0), Color(0.22, 0.78, 0.68, 0.50 * dim))
						badge = "汤"
						badge_col = Color(0.55, 1.0, 0.88, dim)
					else:
						badge = "枯"
						badge_col = Color(0.55, 0.60, 0.65, 0.6 * dim)
				elif ch == "?":
					if not resolved_events.has(tk):
						draw_rect(rect.grow(-4.0), Color(0.68, 0.36, 0.95, 0.52 * dim))
						badge = "奇"
						badge_col = Color(0.95, 0.75, 1.0, dim)
					else:
						badge = "完"
						badge_col = Color(0.55, 0.58, 0.64, 0.6 * dim)
				elif ch == "M":
					draw_rect(rect.grow(-4.0), Color(0.18, 0.68, 0.34, 0.52 * dim))
					badge = "商"
					badge_col = Color(0.62, 1.0, 0.55, dim)
				elif ch == "T":
					if not used_terminals.has(tk):
						draw_rect(rect.grow(-4.0), Color(0.16, 0.76, 0.92, 0.52 * dim))
						badge = "讯"
						badge_col = Color(0.60, 0.95, 1.0, dim)
					else:
						badge = "通"
						badge_col = Color(0.55, 0.62, 0.68, 0.6 * dim)
				elif ch == "C":
					if not opened.has(tk):
						draw_rect(rect.grow(-4.0), Color(0.85, 0.64, 0.15, 0.55 * dim))
						badge = "箱"
						badge_col = Color(1.0, 0.88, 0.35, dim)
					else:
						badge = "空"
						badge_col = Color(0.55, 0.58, 0.62, 0.6 * dim)
				elif ch == "E":
					if not cleared.has(tk):
						draw_rect(rect.grow(-4.0), Color(0.85, 0.20, 0.24, 0.55 * dim))
						badge = "战"
						badge_col = Color(1.0, 0.48, 0.48, dim)
				elif ch == "B":
					if not cleared.has(tk):
						draw_rect(rect.grow(-3.0), Color(0.75, 0.10, 0.25, 0.75 * dim))
						draw_rect(rect.grow(-3.0), Color(1.0, 0.78, 0.24, dim), false, 2.0)
						badge = "王"
						badge_col = Color(1.0, 0.86, 0.30, dim)

				if badge != "" and pos != p_pos:
					draw_string(font, center + Vector2(-8, 6), badge, HORIZONTAL_ALIGNMENT_CENTER, -1, 16, badge_col)

				if pos == p_pos:
					draw_circle(center, tile_size * 0.34, Color(0.20, 0.72, 1.0, 0.92))
					draw_circle(center, tile_size * 0.36, Color(0.85, 0.97, 1.0, 1.0), false, 2.0)
					draw_string(font, center + Vector2(-7, 6), "队", HORIZONTAL_ALIGNMENT_CENTER, -1, 15, Color.WHITE)

	func _gui_input(event: InputEvent) -> void:
		if controller == null:
			return
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var mb := event as InputEventMouseButton
			var rel: Vector2 = mb.position - offset_px
			var gx: int = int(floorf(rel.x / tile_size))
			var gy: int = int(floorf(rel.y / tile_size))
			controller._on_map_tile_clicked(Vector2i(gx, gy))


enum DungeonModal {
	NONE,
	SAFEROOM,
	BOSS_CONFIRM,
	ITEM_USE,
	PREP_MODAL,
	HOT_SPRING,
	RANDOM_EVENT,
	EVENT_RESULT,
	MERCHANT,
	TERMINAL_RESULT,
}

var dungeon_def: Dictionary = {}
var run_state: Dictionary = {}

var _map_view: DungeonMapView
var _header_label: Label
var _stats_label: Label
var _log_label: Label
var _party_box: VBoxContainer
var _buff_banner_label: Label
var _extract_btn: Button

var _modal_backdrop: ColorRect
var _modal_title: Label
var _modal_body: VBoxContainer
var _modal_mode: int = DungeonModal.NONE
var _pending_boss_tile: Vector2i = Vector2i.ZERO
var _pending_poi_tile_key: String = ""
var _pending_event_id: String = ""
var _last_event_result: Dictionary = {}
var _last_terminal_result: Dictionary = {}
var _is_walking: bool = false
var _prep_unit_idx: int = 0


func _ready() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	if not gs.is_in_dungeon():
		gs.start_dungeon("dungeon_subway")
	run_state = gs.active_dungeon
	dungeon_def = DungeonCatalog.get_dungeon_def(str(run_state.get("dungeon_id", "dungeon_subway")))

	_build_ui()
	_refresh_ui()

	var banner: String = str(gs.last_notice)
	if banner != "":
		_log_label.text = banner


func _make_panel_style(bg_col: Color, border_col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.05, 0.07, 0.11, 1.0)
	add_child(bg)

	var main_vbox := VBoxContainer.new()
	main_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_vbox.offset_left = 16
	main_vbox.offset_right = -16
	main_vbox.offset_top = 12
	main_vbox.offset_bottom = -12
	main_vbox.add_theme_constant_override("separation", 10)
	add_child(main_vbox)

	# Top bar
	var top_bar := PanelContainer.new()
	top_bar.add_theme_stylebox_override("panel", _make_panel_style(Color(0.08, 0.11, 0.16, 0.96), Color(0.30, 0.65, 0.95)))
	main_vbox.add_child(top_bar)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 16)
	top_bar.add_child(top_hbox)

	_header_label = Label.new()
	_header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(_header_label)

	_stats_label = Label.new()
	_stats_label.modulate = Color(1.0, 0.88, 0.42)
	top_hbox.add_child(_stats_label)

	var item_btn := Button.new()
	item_btn.text = "使用补剂"
	item_btn.pressed.connect(func() -> void: _open_modal(DungeonModal.ITEM_USE))
	top_hbox.add_child(item_btn)

	_extract_btn = Button.new()
	_extract_btn.text = "撤离回城"
	_extract_btn.pressed.connect(_on_extract_pressed)
	top_hbox.add_child(_extract_btn)

	# Log strip
	_log_label = Label.new()
	_log_label.modulate = Color(0.75, 0.95, 0.82)
	_log_label.text = "WASD / 方向键或点击格子移动。图例: [出]入口 [战]战斗 [箱]宝箱 [安]安全屋 [汤]温泉 [奇]奇遇 [商]游商 [讯]侦察 [王]Boss"
	main_vbox.add_child(_log_label)

	# Middle split
	var mid_hbox := HBoxContainer.new()
	mid_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_hbox.add_theme_constant_override("separation", 14)
	main_vbox.add_child(mid_hbox)

	var map_panel := PanelContainer.new()
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.size_flags_stretch_ratio = 2.1
	map_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.04, 0.05, 0.08, 0.98), Color(0.24, 0.48, 0.72)))
	mid_hbox.add_child(map_panel)

	_map_view = DungeonMapView.new()
	_map_view.controller = self
	_map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_panel.add_child(_map_view)

	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.custom_minimum_size = Vector2(360, 0)
	right_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.08, 0.10, 0.15, 0.95), Color(0.28, 0.56, 0.86)))
	mid_hbox.add_child(right_panel)

	var right_vbox := VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 10)
	right_panel.add_child(right_vbox)

	var squad_title := Label.new()
	squad_title.text = "探索小队状态（连战保留 HP / MP）"
	squad_title.modulate = Color(0.65, 0.90, 1.0)
	right_vbox.add_child(squad_title)

	_party_box = VBoxContainer.new()
	_party_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_party_box.add_theme_constant_override("separation", 8)
	right_vbox.add_child(_party_box)

	_buff_banner_label = Label.new()
	_buff_banner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_buff_banner_label.modulate = Color(0.45, 0.96, 0.78)
	_buff_banner_label.visible = false
	right_vbox.add_child(_buff_banner_label)

	var legend_lbl := Label.new()
	legend_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legend_lbl.modulate = Color(0.75, 0.80, 0.88)
	legend_lbl.text = "图例: [出]撤离 [战]遭遇 [箱]宝箱 [安]安全屋 [汤]温泉 [奇]奇遇 [商]游商 [讯]侦察终端 [王]Boss\n操作: WASD/方向键或点击移动 | E/空格再次交互当前格"
	right_vbox.add_child(legend_lbl)

	# Modal overlay
	_modal_backdrop = ColorRect.new()
	_modal_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_backdrop.color = Color(0.02, 0.03, 0.05, 0.74)
	_modal_backdrop.visible = false
	add_child(_modal_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_backdrop.add_child(center)

	var modal_panel := PanelContainer.new()
	modal_panel.custom_minimum_size = Vector2(700, 440)
	modal_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.09, 0.11, 0.16, 0.98), Color(0.32, 0.70, 0.98)))
	center.add_child(modal_panel)

	var m_vbox := VBoxContainer.new()
	m_vbox.add_theme_constant_override("separation", 12)
	modal_panel.add_child(m_vbox)

	var m_head := HBoxContainer.new()
	m_vbox.add_child(m_head)

	_modal_title = Label.new()
	_modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_title.modulate = Color(0.75, 0.92, 1.0)
	m_head.add_child(_modal_title)

	var close_btn := Button.new()
	close_btn.text = "关闭 (ESC)"
	close_btn.pressed.connect(_close_modal)
	m_head.add_child(close_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m_vbox.add_child(scroll)

	_modal_body = VBoxContainer.new()
	_modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_body.add_theme_constant_override("separation", 10)
	scroll.add_child(_modal_body)


func _unhandled_input(event: InputEvent) -> void:
	if _modal_mode != DungeonModal.NONE:
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			_close_modal()
		return
	if _is_walking:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var delta := Vector2i.ZERO
		match event.keycode:
			KEY_W, KEY_UP:
				delta = Vector2i(0, -1)
			KEY_S, KEY_DOWN:
				delta = Vector2i(0, 1)
			KEY_A, KEY_LEFT:
				delta = Vector2i(-1, 0)
			KEY_D, KEY_RIGHT:
				delta = Vector2i(1, 0)
			KEY_E, KEY_SPACE:
				_interact_current_tile()
				return
		if delta != Vector2i.ZERO:
			_try_step_direction(delta)


func _get_player_pos() -> Vector2i:
	var arr: Array = run_state.get("player_pos", [1, 1])
	return Vector2i(int(arr[0]), int(arr[1]))


func _set_player_pos(pos: Vector2i) -> void:
	run_state["player_pos"] = [pos.x, pos.y]
	var revealed: Array = run_state.get("revealed_tiles", [])
	for tk in DungeonCatalog.get_revealed_around(dungeon_def, pos, 2):
		if not revealed.has(tk):
			revealed.append(tk)
	run_state["revealed_tiles"] = revealed


func _try_step_direction(delta: Vector2i) -> void:
	var target: Vector2i = _get_player_pos() + delta
	if not DungeonCatalog.is_walkable(dungeon_def, target):
		return
	_set_player_pos(target)
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.save_to_disk()
	_refresh_ui()
	_handle_tile_entry(target)


func _on_map_tile_clicked(target: Vector2i) -> void:
	if _modal_mode != DungeonModal.NONE or _is_walking:
		return
	var cur: Vector2i = _get_player_pos()
	if target == cur:
		_interact_current_tile()
		return
	var revealed: Array = run_state.get("revealed_tiles", [])
	if not revealed.has(DungeonCatalog.tile_key(target)):
		return
	if not DungeonCatalog.is_walkable(dungeon_def, target):
		return

	var path: Array[Vector2i] = _bfs_path(cur, target, revealed)
	if path.size() <= 1:
		return

	_is_walking = true
	for i in range(1, path.size()):
		if _modal_mode != DungeonModal.NONE:
			break
		_set_player_pos(path[i])
		_refresh_ui()
		var stopped: bool = _handle_tile_entry(path[i])
		if stopped:
			break
		await get_tree().create_timer(0.08).timeout
	_is_walking = false
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.save_to_disk()


func _bfs_path(from_pos: Vector2i, to_pos: Vector2i, revealed: Array) -> Array[Vector2i]:
	var q: Array[Vector2i] = [from_pos]
	var parent: Dictionary = {}
	var seen: Dictionary = {from_pos: true}
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	var found: bool = false
	var head: int = 0
	while head < q.size():
		var cur: Vector2i = q[head]
		head += 1
		if cur == to_pos:
			found = true
			break
		for d in dirs:
			var nxt: Vector2i = cur + d
			if seen.has(nxt):
				continue
			if not DungeonCatalog.is_walkable(dungeon_def, nxt):
				continue
			if not revealed.has(DungeonCatalog.tile_key(nxt)):
				continue
			seen[nxt] = true
			parent[nxt] = cur
			q.append(nxt)
	var path: Array[Vector2i] = []
	if not found:
		return path
	var step: Vector2i = to_pos
	var rev: Array[Vector2i] = []
	while true:
		rev.append(step)
		if step == from_pos:
			break
		step = parent[step]
	for i in range(rev.size() - 1, -1, -1):
		path.append(rev[i])
	return path


func _interact_current_tile() -> void:
	_handle_tile_entry(_get_player_pos(), true)


func _handle_tile_entry(pos: Vector2i, explicit: bool = false) -> bool:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return false
	var ch: String = DungeonCatalog.get_tile_char(dungeon_def, pos)
	var tk: String = DungeonCatalog.tile_key(pos)
	var cleared: Array = run_state.get("cleared_encounters", [])
	var opened: Array = run_state.get("opened_chests", [])
	var used_springs: Array = run_state.get("used_springs", [])
	var resolved_events: Array = run_state.get("resolved_events", [])
	var used_terminals: Array = run_state.get("used_terminals", [])
	var encounters: Dictionary = dungeon_def.get("encounters", {})
	var chests: Dictionary = dungeon_def.get("chests", {})

	if ch == "C" and not opened.has(tk):
		var chest: Dictionary = chests.get(tk, {})
		opened.append(tk)
		run_state["opened_chests"] = opened
		var c_gain: int = int(chest.get("credits", 100))
		gs.credits += c_gain
		run_state["earned_credits"] = int(run_state.get("earned_credits", 0)) + c_gain
		var loot_names: PackedStringArray = ["+%d 信用点" % c_gain]
		for iid in chest.get("items", []):
			var item_id: String = str(iid)
			gs.add_consumable(item_id, 1)
			var it: ItemData = ItemCatalog.get_item(item_id)
			if it != null:
				loot_names.append(it.display_name)
		var eq_id: String = str(chest.get("equip_id", ""))
		if eq_id != "":
			gs.equipment_inventory.append(eq_id)
			var eq: ItemData = ItemCatalog.get_item(eq_id)
			if eq != null:
				loot_names.append("装备【%s】" % eq.display_name)
		var msg: String = "开启宝箱！获得: " + ", ".join(loot_names)
		_log_label.text = msg
		gs.last_notice = msg
		gs.save_to_disk()
		_refresh_ui()
		return true

	if ch == "R":
		gs.heal_dungeon_party_full()
		gs.save_dungeon_checkpoint()
		_log_label.text = "抵达安全屋存档点：全队 HP/MP 已完全恢复并复苏阵亡队友！"
		_open_modal(DungeonModal.SAFEROOM)
		_refresh_ui()
		return true

	if ch == "H" and not used_springs.has(tk):
		_pending_poi_tile_key = tk
		_open_modal(DungeonModal.HOT_SPRING)
		return true

	if ch == "?" and not resolved_events.has(tk):
		var tile_events: Dictionary = run_state.get("tile_events", {})
		_pending_poi_tile_key = tk
		_pending_event_id = str(tile_events.get(tk, "vending_machine"))
		_open_modal(DungeonModal.RANDOM_EVENT)
		return true

	if ch == "M":
		_pending_poi_tile_key = tk
		_open_modal(DungeonModal.MERCHANT)
		return true

	if ch == "T" and not used_terminals.has(tk):
		_pending_poi_tile_key = tk
		_last_terminal_result = gs.activate_dungeon_recon_terminal(tk)
		_log_label.text = gs.last_notice
		_open_modal(DungeonModal.TERMINAL_RESULT)
		_refresh_ui()
		return true

	if ch == "E" and not cleared.has(tk):
		var enc_id: String = str(encounters.get(tk, "sub_enc_1"))
		run_state["pending_encounter_id"] = enc_id
		run_state["pending_encounter_tile"] = tk
		run_state["pending_is_boss"] = false
		gs.save_to_disk()
		get_tree().change_scene_to_file("res://scenes/battle.tscn")
		return true

	if ch == "B" and not cleared.has(tk):
		_pending_boss_tile = pos
		_open_modal(DungeonModal.BOSS_CONFIRM)
		return true

	if ch == "S" and explicit:
		_on_extract_pressed()
		return true

	return false


func _refresh_ui() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	var total_enc: int = dungeon_def.get("encounters", {}).size()
	var cleared_cnt: int = run_state.get("cleared_encounters", []).size()
	var total_chests: int = dungeon_def.get("chests", {}).size()
	var opened_cnt: int = run_state.get("opened_chests", []).size()
	var total_events: int = run_state.get("tile_events", {}).size()
	var resolved_cnt: int = run_state.get("resolved_events", []).size()

	_header_label.text = "迷宫 · %s (%s) | 战斗 %d/%d | 宝箱 %d/%d | 奇遇 %d/%d" % [
		str(dungeon_def.get("title", "")),
		str(dungeon_def.get("difficulty", "")),
		cleared_cnt,
		total_enc,
		opened_cnt,
		total_chests,
		resolved_cnt,
		total_events,
	]
	_stats_label.text = "信用点: %d | BP: %d | 战利品: +%d信用点 / +%d BP" % [
		gs.credits,
		gs.bp,
		int(run_state.get("earned_credits", 0)),
		int(run_state.get("earned_bp", 0)),
	]

	for child in _party_box.get_children():
		child.queue_free()

	var p_states: Array = run_state.get("party_state", [])
	for i in range(gs.roster.size()):
		var u: UnitData = gs.roster[i]
		var st: Dictionary = {}
		for ps in p_states:
			if str(ps.get("id", "")) == u.id:
				st = ps
				break
		var cur_hp: int = int(st.get("hp", u.get_eff_max_hp()))
		var cur_mp: int = int(st.get("mp", u.get_eff_max_mp()))
		var max_hp: int = u.get_eff_max_hp()
		var max_mp: int = u.get_eff_max_mp()

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.11, 0.14, 0.21, 0.95), Color(0.26, 0.50, 0.78)))
		_party_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var portrait := TextureRect.new()
		portrait.custom_minimum_size = Vector2(52, 52)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if u.portrait_path != "" and ResourceLoader.exists(u.portrait_path):
			portrait.texture = load(u.portrait_path) as Texture2D
		row.add_child(portrait)

		var info := Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var job_lv: int = u.get_job_level(u.job_key)
		info.text = "%s (%s JLv.%d | Lv.%d)\nHP: %d/%d   MP: %d/%d   DP: %d" % [
			u.unit_name, u.job_name, job_lv, u.level, cur_hp, max_hp, cur_mp, max_mp, u.dp
		]
		if cur_hp <= 0:
			info.modulate = Color(1.0, 0.50, 0.50)
		row.add_child(info)

	var buffs: Array = run_state.get("next_battle_buffs", [])
	if buffs.is_empty():
		_buff_banner_label.visible = false
	else:
		var b_labels: PackedStringArray = []
		for b in buffs:
			b_labels.append(str(b.get("label", "强化")))
		_buff_banner_label.text = "下场战斗生效增益: " + " | ".join(b_labels)
		_buff_banner_label.visible = true

	_map_view.queue_redraw()
	if _modal_mode != DungeonModal.NONE:
		_rebuild_modal_body()


func _open_modal(mode: int) -> void:
	_modal_mode = mode
	_modal_backdrop.visible = true
	_rebuild_modal_body()


func _close_modal() -> void:
	_modal_mode = DungeonModal.NONE
	_modal_backdrop.visible = false


func _rebuild_modal_body() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	for c in _modal_body.get_children():
		c.queue_free()

	match _modal_mode:
		DungeonModal.SAFEROOM:
			_modal_title.text = "💾 安全屋存档点 — 休整与补给"
			var desc := Label.new()
			desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc.text = "安全屋已激活！全队 HP 与 MP 已恢复至 100%%，并已保存当前迷宫存档点。\n你可以调整队伍装备/技能、或安全撤离保留所有已获得的战利品、经验与 BP。"
			_modal_body.add_child(desc)

			var prep_btn := Button.new()
			prep_btn.text = "队员整备（换装 / 切换职业 / 装配技能）"
			prep_btn.pressed.connect(func() -> void: _open_modal(DungeonModal.PREP_MODAL))
			_modal_body.add_child(prep_btn)

			var extract_btn := Button.new()
			extract_btn.text = "安全撤离回城（带走全部战利品并推进 1 时段）"
			extract_btn.pressed.connect(_on_extract_pressed)
			_modal_body.add_child(extract_btn)

			var cont_btn := Button.new()
			cont_btn.text = "继续深入迷宫"
			cont_btn.pressed.connect(_close_modal)
			_modal_body.add_child(cont_btn)

		DungeonModal.HOT_SPRING:
			_modal_title.text = "♨ 地下秘汤 · 霓虹钱汤（恢复泉点）"
			var hs_desc := Label.new()
			hs_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			hs_desc.text = (
				"迷宫深处竟然藏着一处仍在循环供热的隐秘温泉浴池！\n\n"
				+ "效果：全队立即恢复 100%% HP 与 MP（阵亡队友复苏并恢复 50%%），\n"
				+ "且下场战斗获得【♨ 温泉暖身：DEF +2、护盾 +6（持续3回合）】！\n"
				+ "（注：每处温泉仅可使用 1 次）"
			)
			_modal_body.add_child(hs_desc)

			var soak_btn := Button.new()
			soak_btn.text = "♨ 全员泡汤休整并领取增益"
			soak_btn.custom_minimum_size = Vector2(0, 44)
			soak_btn.pressed.connect(func() -> void:
				gs.use_dungeon_hot_spring(_pending_poi_tile_key)
				_log_label.text = gs.last_notice
				_close_modal()
				_refresh_ui()
			)
			_modal_body.add_child(soak_btn)

			var skip_btn := Button.new()
			skip_btn.text = "先留着，稍后再来泡"
			skip_btn.pressed.connect(_close_modal)
			_modal_body.add_child(skip_btn)

		DungeonModal.RANDOM_EVENT:
			var ev: Dictionary = DungeonEventCatalog.get_event(_pending_event_id)
			_modal_title.text = "🎲 随机奇遇 — %s" % str(ev.get("title", "未知事件"))

			var ev_desc := Label.new()
			ev_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ev_desc.text = str(ev.get("description", "")) + "\n\n（所有选项均为正面收益；过去曾选择过的选项会自动标明已知效果！）"
			_modal_body.add_child(ev_desc)

			for ch_dict in ev.get("choices", []):
				var ch_id: String = str(ch_dict.get("id", ""))
				var ch_label: String = str(ch_dict.get("label", ""))
				var known: bool = gs.has_discovered_event_choice(_pending_event_id, ch_id)
				var btn := Button.new()
				btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
				btn.custom_minimum_size = Vector2(0, 54)
				if known:
					btn.text = "✓ %s\n【已知效果】%s" % [ch_label, str(ch_dict.get("effect_summary", ""))]
					btn.add_theme_stylebox_override("normal", _make_panel_style(Color(0.10, 0.22, 0.28, 0.96), Color(0.35, 0.88, 0.96)))
				else:
					btn.text = "? %s\n【未知效果 · 首次抉择】" % ch_label
					btn.add_theme_stylebox_override("normal", _make_panel_style(Color(0.14, 0.12, 0.22, 0.96), Color(0.70, 0.50, 0.95)))
				var cap_ev: String = _pending_event_id
				var cap_ch: String = ch_id
				btn.pressed.connect(func() -> void:
					_last_event_result = gs.apply_dungeon_event_choice(_pending_poi_tile_key, cap_ev, cap_ch)
					_log_label.text = gs.last_notice
					_open_modal(DungeonModal.EVENT_RESULT)
					_refresh_ui()
				)
				_modal_body.add_child(btn)

		DungeonModal.EVENT_RESULT:
			_modal_title.text = "✨ 奇遇收获"
			var res_lbl := Label.new()
			res_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			var details: Array = _last_event_result.get("details", [])
			res_lbl.text = (
				"你选择了：【%s】\n\n" % str(_last_event_result.get("choice_label", ""))
				+ "实际效果：%s\n\n" % str(_last_event_result.get("effect_summary", ""))
				+ ("明细：" + "、".join(details) + "\n\n" if not details.is_empty() else "")
				+ "系统已记住此选项的效果，下次在其他迷宫遇到同一事件时将直接为你高亮标出！"
			)
			_modal_body.add_child(res_lbl)

			var ok_btn := Button.new()
			ok_btn.text = "继续探索"
			ok_btn.pressed.connect(_close_modal)
			_modal_body.add_child(ok_btn)

		DungeonModal.MERCHANT:
			_modal_title.text = "🛒 地下游商 — 8折黑市急需补给（当前信用点: %d）" % gs.credits
			var m_tip := Label.new()
			m_tip.modulate = Color(0.65, 0.95, 0.72)
			m_tip.text = "游商直接深入迷宫一线做生意，全商品均按城内 8 折出售（支持现场补充补剂与稀缺装备）。"
			_modal_body.add_child(m_tip)

			var stocks: Dictionary = run_state.get("merchant_stocks", {})
			var list: Array = stocks.get(_pending_poi_tile_key, [])
			for idx in range(list.size()):
				var entry: Dictionary = list[idx]
				var iid: String = str(entry.get("item_id", ""))
				var price: int = int(entry.get("price", 0))
				var bought: bool = bool(entry.get("bought", false))
				var it: ItemData = ItemCatalog.get_item(iid)
				if it == null:
					continue
				var row := HBoxContainer.new()
				var owned_txt: String = ""
				if it.item_type == ItemData.ItemType.CONSUMABLE:
					owned_txt = " [持有:%d]" % gs.get_consumable_count(iid)
				var lbl := Label.new()
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lbl.text = "[8折|%s] %s%s — %s" % [ItemCatalog.get_rarity_tag(it.rarity), it.display_name, owned_txt, it.description]
				row.add_child(lbl)

				var b := Button.new()
				if bought and it.item_type != ItemData.ItemType.CONSUMABLE:
					b.text = "已售罄"
					b.disabled = true
				else:
					b.text = "购买 (%d 信用点)" % price
					b.disabled = gs.credits < price
				var cap_idx: int = idx
				b.pressed.connect(func() -> void:
					gs.buy_from_dungeon_merchant(_pending_poi_tile_key, cap_idx)
					_log_label.text = gs.last_notice
					_refresh_ui()
				)
				row.add_child(b)
				_modal_body.add_child(row)

			var leave_btn := Button.new()
			leave_btn.text = "离开游商，继续探索"
			leave_btn.pressed.connect(_close_modal)
			_modal_body.add_child(leave_btn)

		DungeonModal.TERMINAL_RESULT:
			_modal_title.text = "📡 城区侦察终端 — 全图迷雾已破除！"
			var t_lbl := Label.new()
			t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			t_lbl.text = (
				"成功骇入该区监控终端！本层所有墙壁、通道、宝箱、温泉与 Boss 位置已全部标亮（可直接点击任意已探明道路自动寻路）。\n\n"
				+ "额外收获：+%d BP  |  全员 +%d 职业EXP & DP" % [
					int(_last_terminal_result.get("bp_gained", 10)),
					int(_last_terminal_result.get("job_exp_gained", 20)),
				]
			)
			_modal_body.add_child(t_lbl)

			var ok_btn := Button.new()
			ok_btn.text = "太爽了，继续探索"
			ok_btn.pressed.connect(_close_modal)
			_modal_body.add_child(ok_btn)

		DungeonModal.BOSS_CONFIRM:
			var drops: Array = dungeon_def.get("boss_drop_ids", [])
			var drop_names: PackedStringArray = []
			for did in drops:
				var it: ItemData = ItemCatalog.get_item(str(did))
				if it != null:
					drop_names.append(it.display_name)
			_modal_title.text = "💀 Boss 区域警告 — %s" % str(dungeon_def.get("boss_name", "Boss"))
			var warn := Label.new()
			warn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			warn.text = (
				"前方检测到高危首领反应：%s！\n\n" % str(dungeon_def.get("boss_name", "Boss"))
				+ "击败 Boss 必掉唯一装备: %s\n" % ", ".join(drop_names)
				+ "提示: 即使挑战失败，也可获得中等保底 BP 并回到安全屋调整战术。"
			)
			_modal_body.add_child(warn)

			var go_btn := Button.new()
			go_btn.text = "迎战 Boss！"
			go_btn.pressed.connect(func() -> void:
				var tk: String = DungeonCatalog.tile_key(_pending_boss_tile)
				var encounters: Dictionary = dungeon_def.get("encounters", {})
				run_state["pending_encounter_id"] = str(encounters.get(tk, "sub_boss"))
				run_state["pending_encounter_tile"] = tk
				run_state["pending_is_boss"] = true
				gs.save_to_disk()
				get_tree().change_scene_to_file("res://scenes/battle.tscn")
			)
			_modal_body.add_child(go_btn)

			var back_btn := Button.new()
			back_btn.text = "暂不进入，先准备一下"
			back_btn.pressed.connect(_close_modal)
			_modal_body.add_child(back_btn)

		DungeonModal.ITEM_USE:
			_modal_title.text = "🎒 迷宫补剂使用"
			var tabs := HBoxContainer.new()
			_modal_body.add_child(tabs)
			for i in range(gs.roster.size()):
				var u: UnitData = gs.roster[i]
				var b := Button.new()
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				b.text = ("▶ " if i == _prep_unit_idx else "") + u.unit_name
				var idx: int = i
				b.pressed.connect(func() -> void:
					_prep_unit_idx = idx
					_rebuild_modal_body()
				)
				tabs.add_child(b)

			var target_u: UnitData = gs.roster[_prep_unit_idx]
			var any_item: bool = false
			for iid in ItemCatalog.SHOP_CONSUMABLE_IDS:
				var qty: int = gs.get_consumable_count(iid)
				if qty <= 0:
					continue
				any_item = true
				var it: ItemData = ItemCatalog.get_item(iid)
				var row := HBoxContainer.new()
				var lbl := Label.new()
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lbl.text = "%s (x%d) — %s" % [it.display_name, qty, it.description]
				row.add_child(lbl)
				var use_btn := Button.new()
				use_btn.text = "对 %s 使用" % target_u.unit_name if not it.aoe_allies else "全队使用"
				var cap_id: String = iid
				use_btn.pressed.connect(func() -> void:
					gs.use_consumable_in_dungeon(cap_id, target_u.id)
					_refresh_ui()
				)
				row.add_child(use_btn)
				_modal_body.add_child(row)
			if not any_item:
				var empty_lbl := Label.new()
				empty_lbl.text = "当前背包无消耗品补剂。可在城内【军火与补给商行】或迷宫游商处购买！"
				_modal_body.add_child(empty_lbl)

		DungeonModal.PREP_MODAL:
			_modal_title.text = "🔧 安全屋整备 — 切换职业 / 装备 / 技能"
			var tabs := HBoxContainer.new()
			_modal_body.add_child(tabs)
			for i in range(gs.roster.size()):
				var u: UnitData = gs.roster[i]
				var b := Button.new()
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				b.text = ("▶ " if i == _prep_unit_idx else "") + "%s (%s)" % [u.unit_name, u.job_name]
				var idx: int = i
				b.pressed.connect(func() -> void:
					_prep_unit_idx = idx
					_rebuild_modal_body()
				)
				tabs.add_child(b)

			var u: UnitData = gs.roster[_prep_unit_idx]
			var job_lbl := Label.new()
			job_lbl.text = "切换职业（当前: %s JLv.%d）:" % [u.job_name, u.get_job_level(u.job_key)]
			job_lbl.modulate = Color(0.65, 0.90, 1.0)
			_modal_body.add_child(job_lbl)

			var j_grid := GridContainer.new()
			j_grid.columns = 4
			_modal_body.add_child(j_grid)
			for jd in JobCatalog.get_available_jobs_for_unit(u.id):
				var jb := Button.new()
				jb.text = "%s (JLv.%d)" % [jd.display_name, u.get_job_level(jd.id)]
				jb.disabled = (u.job_key == jd.id)
				var jid: String = jd.id
				jb.pressed.connect(func() -> void:
					gs.switch_unit_job(u, jid)
					_refresh_ui()
				)
				j_grid.add_child(jb)

			var gear_lbl := Label.new()
			gear_lbl.text = "当前装备与背包更换:"
			gear_lbl.modulate = Color(1.0, 0.88, 0.45)
			_modal_body.add_child(gear_lbl)

			for eq_id in gs.equipment_inventory:
				var it: ItemData = ItemCatalog.get_item(eq_id)
				if it == null:
					continue
				var row := HBoxContainer.new()
				var lbl := Label.new()
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lbl.text = "%s — %s" % [it.display_name, it.description]
				row.add_child(lbl)
				var eq_btn := Button.new()
				eq_btn.text = "装备"
				eq_btn.disabled = not gs.can_unit_equip_item(u, eq_id)
				var cap_eq: String = eq_id
				eq_btn.pressed.connect(func() -> void:
					gs.equip_item(u, cap_eq)
					_refresh_ui()
				)
				row.add_child(eq_btn)
				_modal_body.add_child(row)

			var back_btn := Button.new()
			back_btn.text = "返回安全屋菜单"
			back_btn.pressed.connect(func() -> void: _open_modal(DungeonModal.SAFEROOM))
			_modal_body.add_child(back_btn)


func _on_extract_pressed() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.exit_dungeon(true)
	get_tree().change_scene_to_file("res://scenes/hub.tscn")
