extends Control

enum ModalMode {
	NONE,
	SQUAD_HQ,
	TRAINING_GYM,
	PART_TIME,
	BLACK_MARKET,
	MISSION_BRIEF,
}

var _selected_unit_idx: int = 0
var _modal_mode: int = ModalMode.NONE
var _selected_mission_id: String = "mission_01"

var _time_label: Label
var _credits_label: Label
var _progress_label: Label
var _notice_label: Label

var _pin_layer: Control
var _squad_strip: HBoxContainer

var _modal_backdrop: ColorRect
var _modal_title: Label
var _modal_body: VBoxContainer


func _ready() -> void:
	_build_ui()
	_refresh_all()


func _unhandled_input(event: InputEvent) -> void:
	if _modal_mode != ModalMode.NONE and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_close_modal()


func _make_panel_style(bg_color: Color, border_color: Color, border_w: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


func _make_pin_style(bg_color: Color, border_color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _build_ui() -> void:
	# 1. Fullscreen 2D City Map Illustration
	var map_bg := TextureRect.new()
	map_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	map_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if ResourceLoader.exists("res://assets/art/city_map.jpg"):
		map_bg.texture = load("res://assets/art/city_map.jpg") as Texture2D
	else:
		var fallback := ColorRect.new()
		fallback.color = Color(0.07, 0.10, 0.16, 1.0)
		fallback.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(fallback)
	add_child(map_bg)

	# Subtle dark vignette for UI legibility
	var tint := ColorRect.new()
	tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	tint.color = Color(0.03, 0.05, 0.09, 0.28)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint)

	# 2. Interactive Map Pins Layer
	_pin_layer = Control.new()
	_pin_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pin_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_pin_layer)

	# 3. Top HUD Bar
	var top_bar := PanelContainer.new()
	top_bar.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.08, 0.13, 0.90), Color(0.28, 0.62, 0.92, 0.92)))
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 16
	top_bar.offset_right = -16
	top_bar.offset_top = 12
	top_bar.offset_bottom = 60
	add_child(top_bar)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 18)
	top_bar.add_child(top_hbox)

	_time_label = Label.new()
	_time_label.modulate = Color(0.55, 0.90, 1.0)
	top_hbox.add_child(_time_label)

	var title_lbl := Label.new()
	title_lbl.text = "PROJECT VIGIL · 城区行动地图"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(title_lbl)

	_credits_label = Label.new()
	_credits_label.modulate = Color(1.0, 0.86, 0.34)
	top_hbox.add_child(_credits_label)

	_progress_label = Label.new()
	_progress_label.modulate = Color(0.75, 0.88, 1.0)
	top_hbox.add_child(_progress_label)

	var reset_btn := Button.new()
	reset_btn.text = "重置存档"
	reset_btn.pressed.connect(_on_reset_pressed)
	top_hbox.add_child(reset_btn)

	# Notice strip under top bar
	var notice_panel := PanelContainer.new()
	notice_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.08, 0.13, 0.78), Color(0.24, 0.44, 0.68, 0.65), 1))
	notice_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	notice_panel.offset_left = 16
	notice_panel.offset_right = -16
	notice_panel.offset_top = 66
	notice_panel.offset_bottom = 102
	add_child(notice_panel)

	_notice_label = Label.new()
	_notice_label.modulate = Color(0.86, 0.94, 0.82)
	notice_panel.add_child(_notice_label)

	# 4. Bottom Squad Strip
	var bottom_panel := PanelContainer.new()
	bottom_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.08, 0.13, 0.90), Color(0.28, 0.62, 0.92, 0.90)))
	bottom_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_panel.offset_left = 16
	bottom_panel.offset_right = -16
	bottom_panel.offset_top = -102
	bottom_panel.offset_bottom = -12
	add_child(bottom_panel)

	_squad_strip = HBoxContainer.new()
	_squad_strip.add_theme_constant_override("separation", 12)
	bottom_panel.add_child(_squad_strip)

	# 5. Modal Overlay
	_modal_backdrop = ColorRect.new()
	_modal_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_backdrop.color = Color(0.02, 0.03, 0.06, 0.72)
	_modal_backdrop.visible = false
	add_child(_modal_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_backdrop.add_child(center)

	var modal_panel := PanelContainer.new()
	modal_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.09, 0.11, 0.16, 0.98), Color(0.32, 0.68, 0.95, 0.95), 2))
	modal_panel.custom_minimum_size = Vector2(760, 480)
	center.add_child(modal_panel)

	var modal_outer := VBoxContainer.new()
	modal_outer.add_theme_constant_override("separation", 12)
	modal_panel.add_child(modal_outer)

	var header_hbox := HBoxContainer.new()
	modal_outer.add_child(header_hbox)

	_modal_title = Label.new()
	_modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_title.modulate = Color(0.75, 0.92, 1.0)
	header_hbox.add_child(_modal_title)

	var close_btn := Button.new()
	close_btn.text = "关闭 (ESC)"
	close_btn.pressed.connect(_close_modal)
	header_hbox.add_child(close_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	modal_outer.add_child(scroll)

	_modal_body = VBoxContainer.new()
	_modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_body.add_theme_constant_override("separation", 10)
	scroll.add_child(_modal_body)


func _clear_children(node: Node) -> void:
	for child in node.get_children():
		child.queue_free()


func _refresh_all() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return

	_time_label.text = gs.get_time_string()
	_credits_label.text = "信用点: %d" % gs.credits
	_progress_label.text = "已肃清区域: %d / 3" % gs.completed_mission_ids.size()
	_notice_label.text = "终端提示: " + gs.last_notice

	_rebuild_map_pins(gs)
	_rebuild_squad_strip(gs)
	if _modal_mode != ModalMode.NONE:
		_rebuild_modal_content(gs)


func _add_map_pin(text: String, anchor_pos: Vector2, bg_color: Color, border_color: Color, callback: Callable) -> void:
	var btn := Button.new()
	btn.text = text
	btn.anchor_left = anchor_pos.x
	btn.anchor_top = anchor_pos.y
	btn.anchor_right = anchor_pos.x
	btn.anchor_bottom = anchor_pos.y
	btn.grow_horizontal = Control.GROW_DIRECTION_BOTH
	btn.grow_vertical = Control.GROW_DIRECTION_BOTH

	var normal_sb := _make_pin_style(bg_color, border_color)
	var hover_sb := _make_pin_style(bg_color.lightened(0.14), border_color.lightened(0.18))
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", hover_sb)
	btn.pressed.connect(callback)
	_pin_layer.add_child(btn)


func _rebuild_map_pins(gs: Node) -> void:
	_clear_children(_pin_layer)

	# 4 Utility & Growth Locations
	_add_map_pin(
		"🏢 事务所总部\n（队伍整备 / 特质装配）",
		Vector2(0.18, 0.30),
		Color(0.08, 0.16, 0.28, 0.92),
		Color(0.32, 0.72, 1.0, 0.95),
		func() -> void: _open_modal(ModalMode.SQUAD_HQ)
	)
	_add_map_pin(
		"🏋 特训道场\n（属性强化 / 经验演练）",
		Vector2(0.22, 0.56),
		Color(0.08, 0.22, 0.22, 0.92),
		Color(0.24, 0.88, 0.78, 0.95),
		func() -> void: _open_modal(ModalMode.TRAINING_GYM)
	)
	_add_map_pin(
		"💼 商业街广场\n（打工赚取信用点）",
		Vector2(0.45, 0.63),
		Color(0.24, 0.18, 0.08, 0.92),
		Color(0.96, 0.72, 0.24, 0.95),
		func() -> void: _open_modal(ModalMode.PART_TIME)
	)
	_add_map_pin(
		"🛒 黑市商店\n（购买特质芯片）",
		Vector2(0.46, 0.33),
		Color(0.18, 0.11, 0.26, 0.92),
		Color(0.76, 0.45, 0.98, 0.95),
		func() -> void: _open_modal(ModalMode.BLACK_MARKET)
	)

	# 3 Distinct Combat Hotspots (Crimson Red)
	var mission_pins: Dictionary = {
		"mission_01": Vector2(0.72, 0.25),
		"mission_02": Vector2(0.79, 0.48),
		"mission_03": Vector2(0.70, 0.69),
	}
	for m_info in MissionCatalog.get_all_missions():
		var mid: String = str(m_info["id"])
		var pos: Vector2 = mission_pins.get(mid, Vector2(0.75, 0.50))
		var is_done: bool = gs.completed_mission_ids.has(mid)
		var done_tag: String = " [已肃清]" if is_done else ""
		var label_txt: String = "⚔ 出击 · %s %s%s\n奖励 +%d 信用点 / +%d EXP" % [
			str(m_info["title"]),
			str(m_info["difficulty"]),
			done_tag,
			int(m_info["reward_credits"]),
			int(m_info["reward_exp"]),
		]
		_add_map_pin(
			label_txt,
			pos,
			Color(0.34, 0.07, 0.10, 0.94),
			Color(1.0, 0.30, 0.32, 0.98),
			func() -> void:
				_selected_mission_id = mid
				gs.current_mission_id = mid
				_open_modal(ModalMode.MISSION_BRIEF)
		)


func _rebuild_squad_strip(gs: Node) -> void:
	_clear_children(_squad_strip)
	for i in range(gs.roster.size()):
		var u: UnitData = gs.roster[i]
		var card_btn := Button.new()
		card_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var is_sel: bool = (i == _selected_unit_idx)
		card_btn.add_theme_stylebox_override(
			"normal",
			_make_panel_style(
				Color(0.12, 0.16, 0.24, 0.95) if is_sel else Color(0.08, 0.11, 0.17, 0.90),
				Color(0.36, 0.78, 1.0, 0.98) if is_sel else Color(0.25, 0.42, 0.65, 0.75),
				2 if is_sel else 1
			)
		)
		var idx: int = i
		card_btn.pressed.connect(func() -> void:
			_selected_unit_idx = idx
			_open_modal(ModalMode.SQUAD_HQ)
		)

		var hbox := HBoxContainer.new()
		hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_theme_constant_override("separation", 10)
		card_btn.add_child(hbox)

		var portrait := TextureRect.new()
		portrait.custom_minimum_size = Vector2(58, 58)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if u.portrait_path != "" and ResourceLoader.exists(u.portrait_path):
			portrait.texture = load(u.portrait_path) as Texture2D
		hbox.add_child(portrait)

		var info := Label.new()
		info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.text = "%s (%s)  Lv.%d\nEXP %d/100 | HP %d  ATK %d  SPD %d\n特质 %d/%d" % [
			u.unit_name, u.job_name, u.level, u.exp, u.max_hp, u.atk, u.spd, u.masteries.size(), GameStateData.MAX_MASTERY_SLOTS
		]
		hbox.add_child(info)

		_squad_strip.add_child(card_btn)


func _open_modal(mode: int) -> void:
	_modal_mode = mode
	_modal_backdrop.visible = true
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		_rebuild_modal_content(gs)


func _close_modal() -> void:
	_modal_mode = ModalMode.NONE
	_modal_backdrop.visible = false


func _add_agent_selector(gs: Node) -> UnitData:
	if _selected_unit_idx >= gs.roster.size():
		_selected_unit_idx = 0
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	_modal_body.add_child(tabs)

	for i in range(gs.roster.size()):
		var u: UnitData = gs.roster[i]
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.text = ("%s (%s Lv.%d)" % [u.unit_name, u.job_name, u.level])
		if i == _selected_unit_idx:
			btn.text = "▶ " + btn.text
		var idx: int = i
		btn.pressed.connect(func() -> void:
			_selected_unit_idx = idx
			_refresh_all()
		)
		tabs.add_child(btn)

	return gs.roster[_selected_unit_idx]


func _add_agent_header(u: UnitData) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	_modal_body.add_child(row)

	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(92, 92)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if u.portrait_path != "" and ResourceLoader.exists(u.portrait_path):
		portrait.texture = load(u.portrait_path) as Texture2D
	row.add_child(portrait)

	var rng_str: String = "%d" % u.min_attack_range if u.min_attack_range == u.max_attack_range else "%d-%d" % [u.min_attack_range, u.max_attack_range]
	var lbl := Label.new()
	lbl.text = (
		"%s — %s   [Lv.%d | EXP %d/100]\n" % [u.unit_name, u.job_name, u.level, u.exp]
		+ "HP: %d   ATK: %d   DEF: %d\n" % [u.max_hp, u.atk, u.def]
		+ "SPD: %d   SKL: %d   MOV: %d   RNG: %s" % [u.spd, u.skl, u.move_range, rng_str]
	)
	row.add_child(lbl)


func _rebuild_modal_content(gs: Node) -> void:
	_clear_children(_modal_body)

	match _modal_mode:
		ModalMode.SQUAD_HQ:
			_modal_title.text = "🏢 事务所总部 — 队伍整备与特质装配"
			var u: UnitData = _add_agent_selector(gs)
			_add_agent_header(u)

			var eq_lbl := Label.new()
			eq_lbl.text = "已装配特质 (%d / %d):" % [u.masteries.size(), GameStateData.MAX_MASTERY_SLOTS]
			eq_lbl.modulate = Color(0.60, 0.88, 1.0)
			_modal_body.add_child(eq_lbl)

			var equipped_ids: Array[String] = []
			for m in u.masteries:
				equipped_ids.append(m.id)
				var r := HBoxContainer.new()
				var l := Label.new()
				l.text = "[%s] %s" % [m.display_name, m.description]
				l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				r.add_child(l)
				var b := Button.new()
				b.text = "卸下"
				var mid: String = m.id
				b.pressed.connect(func() -> void:
					gs.unequip_mastery(u, mid)
					_refresh_all()
				)
				r.add_child(b)
				_modal_body.add_child(r)

			var inv_lbl := Label.new()
			inv_lbl.text = "特质仓库 (可装配给 %s):" % u.unit_name
			inv_lbl.modulate = Color(0.70, 0.95, 0.75)
			_modal_body.add_child(inv_lbl)

			var slots_full: bool = u.masteries.size() >= GameStateData.MAX_MASTERY_SLOTS
			for mid in gs.unlocked_mastery_ids:
				if equipped_ids.has(mid):
					continue
				var m: MasteryData = MasteryCatalog.get_mastery(mid)
				if m == null:
					continue
				var r := HBoxContainer.new()
				var l := Label.new()
				l.text = "[%s] %s" % [m.display_name, m.description]
				l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				r.add_child(l)
				var b := Button.new()
				b.text = "装配"
				b.disabled = slots_full
				var cap_mid: String = mid
				b.pressed.connect(func() -> void:
					gs.equip_mastery(u, cap_mid)
					_refresh_all()
				)
				r.add_child(b)
				_modal_body.add_child(r)

		ModalMode.TRAINING_GYM:
			_modal_title.text = "🏋 特训道场 — 属性强化与实战演练"
			var u: UnitData = _add_agent_selector(gs)
			_add_agent_header(u)

			var grid := GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 10)
			grid.add_theme_constant_override("v_separation", 10)
			_modal_body.add_child(grid)

			var train_options: Array[Dictionary] = [
				{"key": "hp", "label": "体能强化: 最大 HP +3 (100 信用点)"},
				{"key": "atk", "label": "火力强化: ATK +1 (120 信用点)"},
				{"key": "def", "label": "抗击强化: DEF +1 (110 信用点)"},
				{"key": "spd", "label": "机动强化: SPD +1 (120 信用点)"},
				{"key": "skl", "label": "技巧强化: SKL +1 (110 信用点)"},
				{"key": "drill", "label": "实战模拟演练: +60 EXP [推进1时段] (60 信用点)"},
			]
			for opt in train_options:
				var k: String = str(opt["key"])
				var cost: int = gs.get_training_cost(k)
				var b := Button.new()
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				b.text = str(opt["label"])
				b.disabled = gs.credits < cost
				b.pressed.connect(func() -> void:
					gs.train_unit(u, k)
					_refresh_all()
				)
				grid.add_child(b)

		ModalMode.PART_TIME:
			_modal_title.text = "💼 商业街广场 — 兼职打工（推进 1 时段）"
			var u: UnitData = _add_agent_selector(gs)
			var tip := Label.new()
			tip.text = "当前带队干员: %s（部分兼职会为带队干员提供额外属性奖励）" % u.unit_name
			tip.modulate = Color(0.95, 0.85, 0.50)
			_modal_body.add_child(tip)

			for job in gs.get_part_time_jobs():
				var jid: String = str(job["id"])
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 12)
				var lbl := Label.new()
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				lbl.text = "%s  (+%d 信用点 | 全员 +%d EXP)\n%s" % [
					str(job["title"]), int(job["credits"]), int(job["exp"]), str(job["desc"])
				]
				row.add_child(lbl)
				var btn := Button.new()
				btn.text = "开始打工"
				btn.pressed.connect(func() -> void:
					gs.do_part_time_job(jid, u)
					_refresh_all()
				)
				row.add_child(btn)
				_modal_body.add_child(row)

		ModalMode.BLACK_MARKET:
			_modal_title.text = "🛒 黑市商店 — 特质芯片采购（当前信用点: %d）" % gs.credits
			var any_left: bool = false
			for entry in MasteryCatalog.get_shop_entries():
				var sid: String = str(entry["id"])
				if gs.unlocked_mastery_ids.has(sid):
					continue
				any_left = true
				var sm: MasteryData = entry["data"]
				var cost: int = int(entry["cost"])
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 12)
				var lbl := Label.new()
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lbl.text = "[%s] %s" % [sm.display_name, sm.description]
				row.add_child(lbl)
				var buy_btn := Button.new()
				buy_btn.text = "购买 (%d 信用点)" % cost
				buy_btn.disabled = gs.credits < cost
				buy_btn.pressed.connect(func() -> void:
					gs.buy_mastery(sid)
					_refresh_all()
				)
				row.add_child(buy_btn)
				_modal_body.add_child(row)
			if not any_left:
				var done_lbl := Label.new()
				done_lbl.text = "黑市全部特质芯片已采购完毕！前往【事务所总部】为干员装配吧。"
				_modal_body.add_child(done_lbl)

		ModalMode.MISSION_BRIEF:
			var m_data: Dictionary = MissionCatalog.build_mission(_selected_mission_id)
			var enemies: Array = m_data["enemies"]
			var is_done: bool = gs.completed_mission_ids.has(_selected_mission_id)
			_modal_title.text = "⚔ 作战简报 — %s (%s)" % [str(m_data["title"]), str(m_data["difficulty"])]

			var brief := Label.new()
			brief.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			brief.text = (
				"任务状态: %s\n\n" % ("已肃清（可重复刷取信用点与经验）" if is_done else "未肃清（高危出击点）")
				+ "情报摘要: %s\n\n" % str(m_data["description"])
				+ "敌方兵力: %d 名武装单位\n" % enemies.size()
				+ "通关报酬: +%d 信用点  |  全员 +%d EXP（推进 1 时段）" % [int(m_data["reward_credits"]), int(m_data["reward_exp"])]
			)
			_modal_body.add_child(brief)

			var deploy_btn := Button.new()
			deploy_btn.text = "立即出击 (DEPLOY)"
			deploy_btn.custom_minimum_size = Vector2(0, 48)
			deploy_btn.add_theme_stylebox_override("normal", _make_pin_style(Color(0.50, 0.10, 0.14, 0.96), Color(1.0, 0.34, 0.34, 1.0)))
			deploy_btn.add_theme_stylebox_override("hover", _make_pin_style(Color(0.65, 0.14, 0.18, 0.98), Color(1.0, 0.48, 0.48, 1.0)))
			deploy_btn.pressed.connect(func() -> void:
				gs.current_mission_id = _selected_mission_id
				get_tree().change_scene_to_file("res://scenes/battle.tscn")
			)
			_modal_body.add_child(deploy_btn)


func _on_reset_pressed() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.reset_to_defaults(true)
		_selected_unit_idx = 0
		_close_modal()
		_refresh_all()
