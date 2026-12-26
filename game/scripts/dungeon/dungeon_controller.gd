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
var _level_up_overlay: LevelUpOverlay


func _flush_pending_level_ups() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and _level_up_overlay != null and gs.has_pending_level_ups():
		var recs: Array[Dictionary] = gs.pop_pending_level_up_records()
		if not recs.is_empty():
			_level_up_overlay.show_records(recs)


func _ready() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	if not gs.is_in_dungeon():
		gs.start_dungeon("dungeon_subway")
	run_state = gs.active_dungeon
	dungeon_def = DungeonCatalog.get_dungeon_def(str(run_state.get("dungeon_id", "dungeon_subway")))

	_build_ui()
	_level_up_overlay = LevelUpOverlay.new()
	add_child(_level_up_overlay)
	_refresh_ui()
	_flush_pending_level_ups()

	var banner: String = str(gs.last_notice)
	if banner != "":
		_log_label.text = banner


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.95, 0.965, 0.985, 1.0)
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
	top_bar.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, UITheme.BORDER_SOFT, 12, 1, 4, 14, 8))
	main_vbox.add_child(top_bar)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 12)
	top_bar.add_child(top_hbox)

	_header_label = UITheme.make_label("", 15, UITheme.TEXT_PRIMARY)
	_header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(_header_label)

	_stats_label = UITheme.make_label("", 13, UITheme.GOLD.darkened(0.18))
	top_hbox.add_child(_stats_label)

	var item_btn := Button.new()
	item_btn.text = "🎒 使用补给"
	UITheme.style_button(item_btn, UITheme.EMERALD, false, 13, 12, 6)
	item_btn.pressed.connect(func() -> void: _open_modal(DungeonModal.ITEM_USE))
	top_hbox.add_child(item_btn)

	_extract_btn = Button.new()
	_extract_btn.text = "↩ 返回街区"
	UITheme.style_button(_extract_btn, UITheme.GOLD, false, 13, 12, 6)
	_extract_btn.pressed.connect(_on_extract_pressed)
	top_hbox.add_child(_extract_btn)

	# Log strip
	var log_panel := PanelContainer.new()
	log_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, UITheme.BORDER_SOFT, 10, 1, 3, 12, 5))
	main_vbox.add_child(log_panel)
	_log_label = UITheme.make_label("WASD / 方向键或点击格子移动。图例: [出]入口 [战]对抗 [箱]补给箱 [安]休息站 [汤]钱汤 [奇]奇遇 [商]流动摊 [讯]导览屏 [王]头目", 12, UITheme.TEXT_SECONDARY)
	log_panel.add_child(_log_label)

	# Middle split
	var mid_hbox := HBoxContainer.new()
	mid_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_hbox.add_theme_constant_override("separation", 14)
	main_vbox.add_child(mid_hbox)

	var map_panel := PanelContainer.new()
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.size_flags_stretch_ratio = 2.1
	map_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color(0.92, 0.94, 0.97, 1.0), UITheme.BORDER_SOFT, 12, 1, 0, 10, 10))
	mid_hbox.add_child(map_panel)

	_map_view = DungeonMapView.new()
	_map_view.controller = self
	_map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_panel.add_child(_map_view)

	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.custom_minimum_size = Vector2(360, 0)
	right_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_PANEL, UITheme.BORDER_SOFT, 12, 1, 0, 12, 10))
	mid_hbox.add_child(right_panel)

	var right_vbox := VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 10)
	right_panel.add_child(right_vbox)

	var squad_title := UITheme.make_label("探索小队状态（连战保留 HP / MP）", 14, UITheme.CYAN.darkened(0.20))
	right_vbox.add_child(squad_title)

	_party_box = VBoxContainer.new()
	_party_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_party_box.add_theme_constant_override("separation", 8)
	right_vbox.add_child(_party_box)

	_buff_banner_label = UITheme.make_label("", 12, UITheme.EMERALD.darkened(0.18), true)
	_buff_banner_label.visible = false
	right_vbox.add_child(_buff_banner_label)

	var legend_lbl := UITheme.make_label("图例: [出]返回 [战]对抗 [箱]补给箱 [安]休息站 [汤]钱汤 [奇]奇遇 [商]流动摊 [讯]导览屏 [王]头目\n操作: WASD/方向键或点击移动 | E/空格再次交互当前格", 12, UITheme.TEXT_SECONDARY, true)
	right_vbox.add_child(legend_lbl)

	# Modal overlay
	_modal_backdrop = ColorRect.new()
	_modal_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_backdrop.color = Color(0.14, 0.20, 0.30, 0.45)
	_modal_backdrop.visible = false
	add_child(_modal_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_backdrop.add_child(center)

	var modal_panel := PanelContainer.new()
	modal_panel.custom_minimum_size = Vector2(720, 440)
	modal_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color(0.996, 0.994, 0.988, 1.0), UITheme.CYAN, 14, 2, 0, 18, 16))
	center.add_child(modal_panel)

	var m_vbox := VBoxContainer.new()
	m_vbox.add_theme_constant_override("separation", 12)
	modal_panel.add_child(m_vbox)

	var m_head := HBoxContainer.new()
	m_vbox.add_child(m_head)

	_modal_title = UITheme.make_label("", 18, UITheme.TEXT_PRIMARY)
	_modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_head.add_child(_modal_title)

	var close_btn := Button.new()
	close_btn.text = "✕ 关闭 (ESC)"
	UITheme.style_button(close_btn, UITheme.CRIMSON, false, 13, 12, 6)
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
		_flush_pending_level_ups()
		return true

	if ch == "E" and not cleared.has(tk):
		var enc_id: String = str(encounters.get(tk, "sub_enc_1"))
		run_state["pending_encounter_id"] = enc_id
		run_state["pending_encounter_tile"] = tk
		run_state["pending_is_boss"] = false
		gs.save_to_disk()
		gs.change_scene_fast("res://scenes/battle.tscn")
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

	var rec_lv: int = int(dungeon_def.get("recommended_level", 1))
	_header_label.text = "⚔ %s (%s · 推荐 Lv.%d)  |  战斗 %d/%d  ·  宝箱 %d/%d  ·  奇遇 %d/%d" % [
		str(dungeon_def.get("title", "")),
		str(dungeon_def.get("difficulty", "")),
		rec_lv,
		cleared_cnt,
		total_enc,
		opened_cnt,
		total_chests,
		resolved_cnt,
		total_events,
	]
	_stats_label.text = "经费 %d  |  本次战利品: +%d经费 / 全员各+%dBP" % [
		gs.credits,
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
		var prof: Dictionary = JobCatalog.get_character_profile(u.id)
		var accent: Color = prof.get("accent_color", UITheme.CYAN)
		var alive: bool = cur_hp > 0

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, accent if alive else UITheme.CRIMSON, 8, 1, 4, 10, 8))
		_party_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		row.add_child(UITheme.make_framed_icon(u.portrait_path, Vector2(56, 56), accent if alive else UITheme.CRIMSON, 7))

		var info_v := VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 4)
		row.add_child(info_v)

		var head_r := HBoxContainer.new()
		head_r.add_theme_constant_override("separation", 5)
		info_v.add_child(head_r)
		head_r.add_child(UITheme.make_label(u.unit_name, 14, UITheme.TEXT_PRIMARY if alive else UITheme.CRIMSON))
		head_r.add_child(UITheme.make_badge("Lv.%d" % u.level, UITheme.GOLD, 10))
		head_r.add_child(UITheme.make_badge("%s J%d" % [u.job_name, u.get_job_level(u.job_key)], accent, 10))

		var hp_col: Color = UITheme.EMERALD if float(cur_hp) / maxf(1.0, float(max_hp)) > 0.35 else UITheme.CRIMSON
		info_v.add_child(UITheme.make_stat_row("HP", "%d/%d" % [cur_hp, max_hp], float(cur_hp) / maxf(1.0, float(max_hp)), hp_col, "", hp_col, 26))
		info_v.add_child(UITheme.make_stat_row("MP", "%d/%d" % [cur_mp, max_mp], float(cur_mp) / maxf(1.0, float(max_mp)), UITheme.CYAN, "", UITheme.CYAN, 26))

		var res_r := HBoxContainer.new()
		res_r.add_theme_constant_override("separation", 6)
		info_v.add_child(res_r)
		res_r.add_child(UITheme.make_badge("BP %d" % u.bp, UITheme.EMERALD, 10))
		res_r.add_child(UITheme.make_badge("DP %d" % u.dp, UITheme.CYAN, 10))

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
			_modal_title.text = "💾 街区休息站 — 休整与补给"
			var desc_card := PanelContainer.new()
			desc_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.soft_tint(UITheme.CYAN, 0.90), UITheme.CYAN.lightened(0.35), 10, 1, 4, 14, 12))
			_modal_body.add_child(desc_card)
			var desc := UITheme.make_label(
				"休息站已激活！全队 HP 与 MP 已恢复至 100%，并已保存当前进度。\n你可以调整队伍装备/职业、或先返回街区保留全部战利品、经验与 BP。",
				14, UITheme.TEXT_PRIMARY, true
			)
			desc_card.add_child(desc)

			var prep_btn := Button.new()
			prep_btn.text = "队员整备（换装 / 切换职业 / 装配技能）"
			prep_btn.custom_minimum_size = Vector2(0, 44)
			UITheme.style_button(prep_btn, UITheme.CYAN, true, 14, 16, 10)
			prep_btn.pressed.connect(func() -> void: _open_modal(DungeonModal.PREP_MODAL))
			_modal_body.add_child(prep_btn)

			var extract_btn := Button.new()
			extract_btn.text = "安全返回街区（带走全部战利品并推进 1 时段）"
			extract_btn.custom_minimum_size = Vector2(0, 42)
			UITheme.style_button(extract_btn, UITheme.GOLD, false, 14, 16, 10)
			extract_btn.pressed.connect(_on_extract_pressed)
			_modal_body.add_child(extract_btn)

			var cont_btn := Button.new()
			cont_btn.text = "继续探索本街区"
			cont_btn.custom_minimum_size = Vector2(0, 40)
			UITheme.style_button(cont_btn, UITheme.EMERALD, false, 14, 16, 8)
			cont_btn.pressed.connect(_close_modal)
			_modal_body.add_child(cont_btn)

		DungeonModal.HOT_SPRING:
			_modal_title.text = "♨ 社区钱汤 · 暖水歇脚点"
			var hs_card := PanelContainer.new()
			hs_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.soft_tint(UITheme.EMERALD, 0.90), UITheme.EMERALD.lightened(0.35), 10, 1, 4, 14, 12))
			_modal_body.add_child(hs_card)
			var hs_desc := UITheme.make_label(
				"街区角落藏着一间口碑很好的老式社区钱汤！\n\n"
				+ "效果：全队立即恢复 100% HP 与 MP（倒地队友复苏并恢复 50%），\n"
				+ "且下场对抗获得【♨ 温泉暖身：DEF +2、护盾 +6（持续3回合）】！\n"
				+ "（注：每处钱汤每次探索仅可使用 1 次）",
				14, UITheme.TEXT_PRIMARY, true
			)
			hs_card.add_child(hs_desc)

			var soak_btn := Button.new()
			soak_btn.text = "♨ 全员泡汤休整并领取增益"
			soak_btn.custom_minimum_size = Vector2(0, 46)
			UITheme.style_button(soak_btn, UITheme.EMERALD, true, 14, 16, 10)
			soak_btn.pressed.connect(func() -> void:
				gs.use_dungeon_hot_spring(_pending_poi_tile_key)
				_log_label.text = gs.last_notice
				_close_modal()
				_refresh_ui()
			)
			_modal_body.add_child(soak_btn)

			var skip_btn := Button.new()
			skip_btn.text = "先留着，稍后再来泡"
			UITheme.style_button(skip_btn, UITheme.CYAN, false, 13, 14, 8)
			skip_btn.pressed.connect(_close_modal)
			_modal_body.add_child(skip_btn)

		DungeonModal.RANDOM_EVENT:
			var ev: Dictionary = DungeonEventCatalog.get_event(_pending_event_id)
			_modal_title.text = "✨ 街区奇遇 — %s" % str(ev.get("title", "未知事件"))

			var story_card := PanelContainer.new()
			story_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.soft_tint(UITheme.VIOLET, 0.92), UITheme.VIOLET.lightened(0.30), 10, 1, 4, 16, 14))
			_modal_body.add_child(story_card)

			var story_v := VBoxContainer.new()
			story_v.add_theme_constant_override("separation", 6)
			story_card.add_child(story_v)

			var ev_desc := UITheme.make_label(str(ev.get("description", "")), 15, UITheme.TEXT_PRIMARY, true)
			story_v.add_child(ev_desc)

			var ev_hint := UITheme.make_label("提示：所有选项均为正面收益；曾选择过的选项会自动高亮标明已知效果。", 12, UITheme.TEXT_SECONDARY, true)
			story_v.add_child(ev_hint)

			for ch_dict in ev.get("choices", []):
				var ch_id: String = str(ch_dict.get("id", ""))
				var ch_label: String = str(ch_dict.get("label", ""))
				var known: bool = gs.has_discovered_event_choice(_pending_event_id, ch_id)
				var btn := Button.new()
				btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
				btn.custom_minimum_size = Vector2(0, 62)
				if known:
					btn.text = "✓ %s\n【已知效果】%s" % [ch_label, str(ch_dict.get("effect_summary", ""))]
					UITheme.style_button(btn, UITheme.CYAN, false, 14, 16, 10)
					var sb_known := UITheme.make_panel(UITheme.soft_tint(UITheme.CYAN, 0.90), UITheme.CYAN, 10, 1, 4, 16, 10)
					btn.add_theme_stylebox_override("normal", sb_known)
				else:
					btn.text = "? %s\n【未知效果 · 首次抉择】" % ch_label
					UITheme.style_button(btn, UITheme.VIOLET, false, 14, 16, 10)
					var sb_unk := UITheme.make_panel(UITheme.soft_tint(UITheme.VIOLET, 0.92), UITheme.VIOLET.lightened(0.15), 10, 1, 4, 16, 10)
					btn.add_theme_stylebox_override("normal", sb_unk)
				var cap_ev: String = _pending_event_id
				var cap_ch: String = ch_id
				btn.pressed.connect(func() -> void:
					_last_event_result = gs.apply_dungeon_event_choice(_pending_poi_tile_key, cap_ev, cap_ch)
					_log_label.text = gs.last_notice
					_open_modal(DungeonModal.EVENT_RESULT)
					_refresh_ui()
					_flush_pending_level_ups()
				)
				_modal_body.add_child(btn)

		DungeonModal.EVENT_RESULT:
			_modal_title.text = "✨ 奇遇收获"
			var res_card := PanelContainer.new()
			res_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.soft_tint(UITheme.EMERALD, 0.90), UITheme.EMERALD, 10, 1, 4, 16, 14))
			_modal_body.add_child(res_card)

			var res_v := VBoxContainer.new()
			res_v.add_theme_constant_override("separation", 8)
			res_card.add_child(res_v)

			res_v.add_child(UITheme.make_label("你选择了：【%s】" % str(_last_event_result.get("choice_label", "")), 15, UITheme.TEXT_PRIMARY, true))
			res_v.add_child(UITheme.make_label("实际效果：%s" % str(_last_event_result.get("effect_summary", "")), 14, UITheme.EMERALD.darkened(0.24), true))
			var details: Array = _last_event_result.get("details", [])
			if not details.is_empty():
				res_v.add_child(UITheme.make_label("明细：" + "、".join(details), 13, UITheme.TEXT_PRIMARY, true))
			res_v.add_child(UITheme.make_label("系统已记住此选项的效果，下次再遇到同一事件时会直接为你高亮标出！", 12, UITheme.TEXT_SECONDARY, true))

			var ok_btn := Button.new()
			ok_btn.text = "继续探索"
			ok_btn.custom_minimum_size = Vector2(0, 44)
			UITheme.style_button(ok_btn, UITheme.EMERALD, true, 14, 16, 10)
			ok_btn.pressed.connect(_close_modal)
			_modal_body.add_child(ok_btn)

		DungeonModal.MERCHANT:
			_modal_title.text = "🛒 流动小摊 — 8折应急补给（当前经费: %d）" % gs.credits
			var m_tip := UITheme.make_label("流动摊主就在街区转角摆摊，全商品均按商店街 8 折出售（支持现场补充饮品与稀缺装备）。", 13, UITheme.EMERALD.darkened(0.22), true)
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
				var is_equip: bool = (it.item_type != ItemData.ItemType.CONSUMABLE)
				var item_card := PanelContainer.new()
				item_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, UITheme.tier_color(it.gear_tier) if is_equip else UITheme.BORDER_SOFT, 8, 1, 3 if is_equip else 0, 12, 8))
				_modal_body.add_child(item_card)

				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 10)
				item_card.add_child(row)

				var lv := VBoxContainer.new()
				lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lv.add_theme_constant_override("separation", 4)
				row.add_child(lv)

				var hr := HFlowContainer.new()
				hr.add_theme_constant_override("h_separation", 5)
				hr.add_theme_constant_override("v_separation", 3)
				lv.add_child(hr)
				hr.add_child(UITheme.make_badge("8折", UITheme.EMERALD, 10))
				if is_equip:
					hr.add_child(UITheme.make_badge(ItemData.tier_label(it.gear_tier), UITheme.tier_color(it.gear_tier), 10))
					if it.item_type == ItemData.ItemType.WEAPON and it.required_job_key != "":
						var rj: JobData = JobCatalog.get_job(it.required_job_key)
						hr.add_child(UITheme.make_badge("职业：%s" % (rj.display_name if rj != null else it.required_job_key), rj.accent_color if rj != null else UITheme.CYAN, 10))
					elif it.item_type == ItemData.ItemType.ARMOR or it.item_type == ItemData.ItemType.ACCESSORY:
						hr.add_child(UITheme.make_badge(ItemData.gender_label(it.gender_req), UITheme.gender_color(it.gender_req), 10))
				hr.add_child(UITheme.make_label(it.display_name, 14, UITheme.TEXT_PRIMARY))
				if it.item_type == ItemData.ItemType.CONSUMABLE:
					hr.add_child(UITheme.make_badge("持有:%d" % gs.get_consumable_count(iid), UITheme.EMERALD, 10))

				lv.add_child(UITheme.make_label(ItemCatalog.format_item_stats_brief(it) if is_equip else it.description, 12, UITheme.TEXT_SECONDARY, true))

				if is_equip:
					var pinfo: Dictionary = ItemCatalog.get_party_equip_info(gs.roster, it)
					var eq_now: Array = pinfo.get("equip_now", [])
					var pf := HFlowContainer.new()
					pf.add_theme_constant_override("h_separation", 5)
					pf.add_theme_constant_override("v_separation", 3)
					lv.add_child(pf)
					if not eq_now.is_empty():
						pf.add_child(UITheme.make_label("队伍可装：", 11, UITheme.TEXT_SECONDARY))
						for pe in eq_now:
							var pu: UnitData = pe["unit"]
							var pcmp: Dictionary = pe["comparison"]
							var tag_s: String = "%s%s %s" % [pu.unit_name, pu.get_gender_symbol(), "已装" if bool(pcmp["is_same_item"]) else str(pcmp["arrow"])]
							pf.add_child(UITheme.make_badge(tag_s, UITheme.trend_color(str(pcmp["trend"])), 10))
						var first_cmp: Dictionary = eq_now[0]["comparison"]
						var fpills: Array = first_cmp.get("summary_pills", [])
						if not fpills.is_empty() and not bool(first_cmp["is_same_item"]):
							lv.add_child(UITheme.make_delta_pills_row(fpills, 6))
					else:
						pf.add_child(UITheme.make_badge("当前无人可直接装备", UITheme.TEXT_MUTED, 10))

				var b := Button.new()
				if bought and it.item_type != ItemData.ItemType.CONSUMABLE:
					b.text = "已售罄"
					b.disabled = true
				else:
					b.text = "购买 (%d 经费)" % price
					b.disabled = gs.credits < price
				UITheme.style_button(b, UITheme.GOLD, not b.disabled, 13, 12, 6)
				var cap_idx: int = idx
				b.pressed.connect(func() -> void:
					gs.buy_from_dungeon_merchant(_pending_poi_tile_key, cap_idx)
					_log_label.text = gs.last_notice
					_refresh_ui()
				)
				row.add_child(b)

			var leave_btn := Button.new()
			leave_btn.text = "离开小摊，继续探索"
			UITheme.style_button(leave_btn, UITheme.CYAN, false, 13, 14, 8)
			leave_btn.pressed.connect(_close_modal)
			_modal_body.add_child(leave_btn)

		DungeonModal.TERMINAL_RESULT:
			_modal_title.text = "📡 街区导览屏 — 全图迷雾已破除！"
			var t_card := PanelContainer.new()
			t_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.soft_tint(UITheme.CYAN, 0.90), UITheme.CYAN, 10, 1, 4, 16, 14))
			_modal_body.add_child(t_card)
			var t_lbl := UITheme.make_label(
				"已读取街区导览屏信息！本区所有路线、补给箱、钱汤与头目位置已全部标亮（可直接点击任意已探明道路自动寻路）。\n\n"
				+ "额外收获：全员各 +%d BP  |  全员 +%d 职业EXP & DP" % [
					int(_last_terminal_result.get("bp_gained", 25)),
					int(_last_terminal_result.get("job_exp_gained", 20)),
				],
				14, UITheme.TEXT_PRIMARY, true
			)
			t_card.add_child(t_lbl)

			var ok_btn := Button.new()
			ok_btn.text = "太爽了，继续探索"
			ok_btn.custom_minimum_size = Vector2(0, 44)
			UITheme.style_button(ok_btn, UITheme.CYAN, true, 14, 16, 8)
			ok_btn.pressed.connect(_close_modal)
			_modal_body.add_child(ok_btn)

		DungeonModal.BOSS_CONFIRM:
			var drops: Array = dungeon_def.get("boss_drop_ids", [])
			var drop_names: PackedStringArray = []
			for did in drops:
				var it: ItemData = ItemCatalog.get_item(str(did))
				if it != null:
					drop_names.append(it.display_name)
			var tk_b: String = DungeonCatalog.tile_key(_pending_boss_tile)
			var b_enc_id: String = str(dungeon_def.get("encounters", {}).get(tk_b, "sub_boss"))
			var b_enc: Dictionary = DungeonCatalog.build_encounter(b_enc_id)
			var b_rec_lv: int = int(b_enc.get("recommended_level", int(dungeon_def.get("recommended_level", 1)) + 2))
			var b_danger: Dictionary = DungeonCatalog.get_level_danger_info(b_rec_lv, gs.get_squad_avg_level())

			_modal_title.text = "⚠ 头目区域提示 — %s (推荐 Lv.%d · %s)" % [
				str(dungeon_def.get("boss_name", "头目")), b_rec_lv, str(b_danger["label"])
			]
			var warn_card := PanelContainer.new()
			warn_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.soft_tint(UITheme.CRIMSON, 0.92), UITheme.CRIMSON, 10, 1, 4, 16, 14))
			_modal_body.add_child(warn_card)
			var warn := UITheme.make_label(
				"前方发现强敌：%s（推荐 Lv.%d，当前小队均级 Lv.%.1f）！\n\n" % [str(dungeon_def.get("boss_name", "头目")), b_rec_lv, gs.get_squad_avg_level()]
				+ "击败头目必掉限定装备：%s\n" % ", ".join(drop_names)
				+ "战利品预览：胜利全员各 +%d BP / 战败保底全员各 +%d BP（可回到休息站调整战术）。" % [
					int(b_enc.get("victory_bp", 90)), int(b_enc.get("defeat_bp", 45))
				],
				14, UITheme.TEXT_PRIMARY, true
			)
			warn_card.add_child(warn)

			var go_btn := Button.new()
			go_btn.text = "⚔ 迎战头目！"
			go_btn.custom_minimum_size = Vector2(0, 46)
			UITheme.style_button(go_btn, UITheme.CRIMSON, true, 15, 18, 10)
			go_btn.pressed.connect(func() -> void:
				var tk: String = DungeonCatalog.tile_key(_pending_boss_tile)
				var encounters: Dictionary = dungeon_def.get("encounters", {})
				run_state["pending_encounter_id"] = str(encounters.get(tk, "sub_boss"))
				run_state["pending_encounter_tile"] = tk
				run_state["pending_is_boss"] = true
				gs.save_to_disk()
				gs.change_scene_fast("res://scenes/battle.tscn")
			)
			_modal_body.add_child(go_btn)

			var back_btn := Button.new()
			back_btn.text = "暂不进入，先准备一下"
			UITheme.style_button(back_btn, UITheme.CYAN, false, 13, 14, 8)
			back_btn.pressed.connect(_close_modal)
			_modal_body.add_child(back_btn)

		DungeonModal.ITEM_USE:
			_modal_title.text = "🎒 随身补给使用"
			var tabs := HBoxContainer.new()
			tabs.add_theme_constant_override("separation", 8)
			_modal_body.add_child(tabs)
			for i in range(gs.roster.size()):
				var u: UnitData = gs.roster[i]
				var b := Button.new()
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				b.text = ("▶ " if i == _prep_unit_idx else "") + u.unit_name
				UITheme.style_button(b, UITheme.CYAN, i == _prep_unit_idx, 13, 12, 7)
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
				var card := PanelContainer.new()
				card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, UITheme.BORDER_SOFT, 8, 1, 0, 12, 8))
				_modal_body.add_child(card)
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 10)
				card.add_child(row)
				var lbl := UITheme.make_label("%s (x%d) — %s" % [it.display_name, qty, it.description], 13, UITheme.TEXT_PRIMARY, true)
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row.add_child(lbl)
				var use_btn := Button.new()
				use_btn.text = "对 %s 使用" % target_u.unit_name if not it.aoe_allies else "全队使用"
				UITheme.style_button(use_btn, UITheme.EMERALD, true, 13, 12, 6)
				var cap_id: String = iid
				use_btn.pressed.connect(func() -> void:
					gs.use_consumable_in_dungeon(cap_id, target_u.id)
					_refresh_ui()
				)
				row.add_child(use_btn)
			if not any_item:
				var empty_lbl := UITheme.make_label("当前背包无消耗品补给。可在商店街【便利店与户外装备店】或流动小摊购买！", 13, UITheme.TEXT_SECONDARY, true)
				_modal_body.add_child(empty_lbl)

		DungeonModal.PREP_MODAL:
			_modal_title.text = "🔧 休息站整备 — 切换职业 / 装备"
			var tabs := HBoxContainer.new()
			tabs.add_theme_constant_override("separation", 8)
			_modal_body.add_child(tabs)
			for i in range(gs.roster.size()):
				var u: UnitData = gs.roster[i]
				var b := Button.new()
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				b.text = ("▶ " if i == _prep_unit_idx else "") + "%s (%s)" % [u.unit_name, u.job_name]
				UITheme.style_button(b, UITheme.CYAN, i == _prep_unit_idx, 13, 10, 7)
				var idx: int = i
				b.pressed.connect(func() -> void:
					_prep_unit_idx = idx
					_rebuild_modal_body()
				)
				tabs.add_child(b)

			var u: UnitData = gs.roster[_prep_unit_idx]
			var job_lbl := UITheme.make_label("切换职业（当前: %s JLv.%d）:" % [u.job_name, u.get_job_level(u.job_key)], 14, UITheme.CYAN.darkened(0.22))
			_modal_body.add_child(job_lbl)

			var j_grid := GridContainer.new()
			j_grid.columns = 4
			j_grid.add_theme_constant_override("h_separation", 8)
			j_grid.add_theme_constant_override("v_separation", 8)
			_modal_body.add_child(j_grid)
			for jd in JobCatalog.get_available_jobs_for_unit(u.id):
				if jd.is_promoted() and not u.visited_jobs.has(jd.id):
					continue
				var jb := Button.new()
				jb.text = "%s%s (JLv.%d)" % ["👑" if jd.is_promoted() else "", jd.display_name, u.get_job_level(jd.id)]
				var is_cur: bool = (u.job_key == jd.id)
				jb.disabled = is_cur
				UITheme.style_button(jb, UITheme.GOLD if jd.is_promoted() else UITheme.CYAN, is_cur, 12, 8, 6)
				var jid: String = jd.id
				jb.pressed.connect(func() -> void:
					gs.switch_unit_job(u, jid)
					_refresh_ui()
				)
				j_grid.add_child(jb)

			var gear_lbl := UITheme.make_label("当前背包装备更换（%s %s · 限【%s】武器 / %s或通用服饰配饰）:" % [u.unit_name, u.get_gender_symbol(), u.job_name, u.get_gender_label()], 14, UITheme.GOLD.darkened(0.22))
			_modal_body.add_child(gear_lbl)

			for eq_id in gs.equipment_inventory:
				var it: ItemData = ItemCatalog.get_item(eq_id)
				if it == null:
					continue
				var cmp: Dictionary = ItemCatalog.compare_equip_for_unit(u, it)
				var can_eq: bool = bool(cmp["can_equip"])
				var eq_card := PanelContainer.new()
				eq_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, UITheme.tier_color(it.gear_tier) if can_eq else UITheme.BORDER_SOFT, 8, 1, 3 if can_eq else 0, 12, 8))
				_modal_body.add_child(eq_card)
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 10)
				eq_card.add_child(row)

				var lv := VBoxContainer.new()
				lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lv.add_theme_constant_override("separation", 3)
				row.add_child(lv)

				var hr := HFlowContainer.new()
				hr.add_theme_constant_override("h_separation", 5)
				hr.add_theme_constant_override("v_separation", 3)
				lv.add_child(hr)
				hr.add_child(UITheme.make_badge(ItemData.tier_label(it.gear_tier), UITheme.tier_color(it.gear_tier), 10))
				if it.item_type == ItemData.ItemType.WEAPON and it.required_job_key != "":
					var rj: JobData = JobCatalog.get_job(it.required_job_key)
					hr.add_child(UITheme.make_badge("职业：%s" % (rj.display_name if rj != null else it.required_job_key), UITheme.CYAN if can_eq else UITheme.CRIMSON, 10))
				elif it.item_type == ItemData.ItemType.ARMOR or it.item_type == ItemData.ItemType.ACCESSORY:
					hr.add_child(UITheme.make_badge(ItemData.gender_label(it.gender_req), UITheme.gender_color(it.gender_req) if can_eq else UITheme.CRIMSON, 10))
				hr.add_child(UITheme.make_label(it.display_name, 13, UITheme.TEXT_PRIMARY if can_eq else UITheme.TEXT_MUTED))
				if can_eq and not bool(cmp["is_same_item"]):
					hr.add_child(UITheme.make_badge(str(cmp["arrow"]), UITheme.trend_color(str(cmp["trend"])), 10))

				lv.add_child(UITheme.make_label(ItemCatalog.format_item_stats_brief(it), 11, UITheme.TEXT_SECONDARY, true))
				if can_eq and not bool(cmp["is_same_item"]):
					var pills: Array = cmp.get("summary_pills", [])
					if not pills.is_empty():
						lv.add_child(UITheme.make_delta_pills_row(pills, 6))

				var eq_btn := Button.new()
				eq_btn.text = ("装备 " + str(cmp["arrow"])) if (can_eq and str(cmp["arrow"]) != "=") else ("装备" if can_eq else str(cmp["reason"]))
				eq_btn.disabled = not can_eq
				UITheme.style_button(eq_btn, UITheme.EMERALD if (can_eq and str(cmp["trend"]) in ["up", "mixed_up"]) else UITheme.GOLD, can_eq, 12, 12, 6)
				var cap_eq: String = eq_id
				eq_btn.pressed.connect(func() -> void:
					gs.equip_item(u, cap_eq)
					_refresh_ui()
				)
				row.add_child(eq_btn)

			var back_btn := Button.new()
			back_btn.text = "返回休息站菜单"
			UITheme.style_button(back_btn, UITheme.CYAN, false, 13, 14, 8)
			back_btn.pressed.connect(func() -> void: _open_modal(DungeonModal.SAFEROOM))
			_modal_body.add_child(back_btn)


func _on_extract_pressed() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.exit_dungeon(true)
		gs.change_scene_fast("res://scenes/hub.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/hub.tscn")
