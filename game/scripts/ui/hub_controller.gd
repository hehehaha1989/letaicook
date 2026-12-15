extends Control

enum ModalMode {
	NONE,
	SQUAD_HQ,
	TRAINING_GYM,
	PART_TIME,
	SUPPLY_SHOP,
	DUNGEON_BRIEF,
}

enum HqTab {
	JOBS = 0,
	DP_LEARN = 1,
	EQUIPMENT = 2,
}

enum ShopTab {
	CONSUMABLES = 0,
	WEAPONS = 1,
	ARMOR_ACC = 2,
}

var _selected_unit_idx: int = 0
var _modal_mode: int = ModalMode.NONE
var _hq_tab: int = HqTab.JOBS
var _shop_tab: int = ShopTab.CONSUMABLES
var _selected_dungeon_id: String = "dungeon_subway"

var _time_label: Label
var _credits_label: Label
var _bp_label: Label
var _progress_label: Label
var _resume_dng_btn: Button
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

	var tint := ColorRect.new()
	tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	tint.color = Color(0.03, 0.05, 0.09, 0.28)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint)

	_pin_layer = Control.new()
	_pin_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pin_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_pin_layer)

	# Top HUD Bar
	var top_bar := PanelContainer.new()
	top_bar.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.08, 0.13, 0.92), Color(0.28, 0.62, 0.92, 0.92)))
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 16
	top_bar.offset_right = -16
	top_bar.offset_top = 12
	top_bar.offset_bottom = 60
	add_child(top_bar)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 14)
	top_bar.add_child(top_hbox)

	_time_label = Label.new()
	_time_label.modulate = Color(0.55, 0.90, 1.0)
	top_hbox.add_child(_time_label)

	var title_lbl := Label.new()
	title_lbl.text = "PROJECT VIGIL · 都市行动地图"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(title_lbl)

	_credits_label = Label.new()
	_credits_label.modulate = Color(1.0, 0.86, 0.34)
	top_hbox.add_child(_credits_label)

	_bp_label = Label.new()
	_bp_label.modulate = Color(0.45, 0.95, 0.72)
	top_hbox.add_child(_bp_label)

	_progress_label = Label.new()
	_progress_label.modulate = Color(0.75, 0.88, 1.0)
	top_hbox.add_child(_progress_label)

	_resume_dng_btn = Button.new()
	_resume_dng_btn.text = "继续迷宫"
	_resume_dng_btn.visible = false
	_resume_dng_btn.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/dungeon.tscn")
	)
	top_hbox.add_child(_resume_dng_btn)

	var reset_btn := Button.new()
	reset_btn.text = "重置存档"
	reset_btn.pressed.connect(_on_reset_pressed)
	top_hbox.add_child(reset_btn)

	# Notice strip
	var notice_panel := PanelContainer.new()
	notice_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.08, 0.13, 0.80), Color(0.24, 0.44, 0.68, 0.65), 1))
	notice_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	notice_panel.offset_left = 16
	notice_panel.offset_right = -16
	notice_panel.offset_top = 66
	notice_panel.offset_bottom = 102
	add_child(notice_panel)

	_notice_label = Label.new()
	_notice_label.modulate = Color(0.86, 0.94, 0.82)
	notice_panel.add_child(_notice_label)

	# Bottom Squad Strip
	var bottom_panel := PanelContainer.new()
	bottom_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.08, 0.13, 0.92), Color(0.28, 0.62, 0.92, 0.90)))
	bottom_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_panel.offset_left = 16
	bottom_panel.offset_right = -16
	bottom_panel.offset_top = -108
	bottom_panel.offset_bottom = -12
	add_child(bottom_panel)

	_squad_strip = HBoxContainer.new()
	_squad_strip.add_theme_constant_override("separation", 12)
	bottom_panel.add_child(_squad_strip)

	# Modal Overlay
	_modal_backdrop = ColorRect.new()
	_modal_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_backdrop.color = Color(0.02, 0.03, 0.06, 0.75)
	_modal_backdrop.visible = false
	add_child(_modal_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_backdrop.add_child(center)

	var modal_panel := PanelContainer.new()
	modal_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.09, 0.11, 0.16, 0.98), Color(0.32, 0.68, 0.95, 0.95), 2))
	modal_panel.custom_minimum_size = Vector2(840, 520)
	center.add_child(modal_panel)

	var modal_outer := VBoxContainer.new()
	modal_outer.add_theme_constant_override("separation", 10)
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
	_modal_body.add_theme_constant_override("separation", 8)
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
	_bp_label.text = "BP (战历点): %d" % gs.bp
	_progress_label.text = "已攻克迷宫: %d / 3" % gs.completed_dungeon_ids.size()
	_resume_dng_btn.visible = gs.is_in_dungeon()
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

	_add_map_pin(
		"🏢 事务所总部\n（转职 / DP学技能扩栏 / 装备）",
		Vector2(0.18, 0.30),
		Color(0.08, 0.16, 0.28, 0.92),
		Color(0.32, 0.72, 1.0, 0.95),
		func() -> void: _open_modal(ModalMode.SQUAD_HQ)
	)
	_add_map_pin(
		"🏋 特训道场\n（BP永久属性成长 / 演练）",
		Vector2(0.22, 0.56),
		Color(0.08, 0.22, 0.22, 0.92),
		Color(0.24, 0.88, 0.78, 0.95),
		func() -> void: _open_modal(ModalMode.TRAINING_GYM)
	)
	_add_map_pin(
		"💼 商业街广场\n（打工赚信用点 & 职业EXP）",
		Vector2(0.45, 0.63),
		Color(0.24, 0.18, 0.08, 0.92),
		Color(0.96, 0.72, 0.24, 0.95),
		func() -> void: _open_modal(ModalMode.PART_TIME)
	)
	_add_map_pin(
		"🛒 军火与补给商行\n（信用点买补剂 & 武器防具饰品）",
		Vector2(0.46, 0.33),
		Color(0.18, 0.11, 0.26, 0.92),
		Color(0.76, 0.45, 0.98, 0.95),
		func() -> void: _open_modal(ModalMode.SUPPLY_SHOP)
	)

	var dungeon_pins: Dictionary = {
		"dungeon_subway": Vector2(0.73, 0.25),
		"dungeon_warehouse": Vector2(0.79, 0.48),
		"dungeon_tower": Vector2(0.71, 0.69),
	}
	for d_info in DungeonCatalog.get_all_dungeons():
		var did: String = str(d_info["id"])
		var pos: Vector2 = dungeon_pins.get(did, Vector2(0.75, 0.50))
		var is_done: bool = gs.completed_dungeon_ids.has(did)
		var done_tag: String = " [已首通]" if is_done else ""
		var enc_cnt: int = d_info.get("encounters", {}).size()
		var label_txt: String = "⚔ 迷宫 · %s %s%s\n%d场连战 | Boss胜+%dBP / 败+%dBP" % [
			str(d_info["title"]),
			str(d_info["difficulty"]),
			done_tag,
			enc_cnt,
			int(d_info["victory_bp_preview"]),
			int(d_info["defeat_bp_preview"]),
		]
		_add_map_pin(
			label_txt,
			pos,
			Color(0.34, 0.07, 0.10, 0.94),
			Color(1.0, 0.30, 0.32, 0.98),
			func() -> void:
				_selected_dungeon_id = did
				_open_modal(ModalMode.DUNGEON_BRIEF)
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
		info.text = "%s (%s JLv.%d)  Lv.%d\nHP %d | MP %d | ATK %d | DP %d\n主动技 %d/%d | 特质 %d/%d" % [
			u.unit_name, u.job_name, u.get_job_level(u.job_key), u.level,
			u.get_eff_max_hp(), u.get_eff_max_mp(), u.get_eff_atk(), u.dp,
			u.equipped_skill_ids.size(), u.max_skill_slots, u.masteries.size(), u.max_mastery_slots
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
		btn.text = "%s (%s JLv.%d | DP:%d)" % [u.unit_name, u.job_name, u.get_job_level(u.job_key), u.dp]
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
	portrait.custom_minimum_size = Vector2(88, 88)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if u.portrait_path != "" and ResourceLoader.exists(u.portrait_path):
		portrait.texture = load(u.portrait_path) as Texture2D
	row.add_child(portrait)

	var min_r: int = u.get_eff_min_range()
	var max_r: int = u.get_eff_max_range()
	var rng_str: String = "%d" % min_r if min_r == max_r else "%d-%d" % [min_r, max_r]
	var w_item: ItemData = ItemCatalog.get_item(u.weapon_id) if u.weapon_id != "" else null
	var a_item: ItemData = ItemCatalog.get_item(u.armor_id) if u.armor_id != "" else null
	var acc_item: ItemData = ItemCatalog.get_item(u.accessory_id) if u.accessory_id != "" else null

	var lbl := Label.new()
	lbl.text = (
		"%s — %s [Lv.%d (%d/100) | 职业Lv.%d (%d/%d) | 个人DP: %d]\n" % [
			u.unit_name, u.job_name, u.level, u.exp, u.get_job_level(u.job_key), u.get_job_exp(u.job_key), UnitData.JOB_EXP_PER_LEVEL, u.dp
		]
		+ "HP: %d  MP: %d  ATK: %d  DEF: %d  SPD: %d  SKL: %d  MOV: %d  RNG: %s\n" % [
			u.get_eff_max_hp(), u.get_eff_max_mp(), u.get_eff_atk(), u.get_eff_def(), u.get_eff_spd(), u.get_eff_skl(), u.get_eff_move_range(), rng_str
		]
		+ "武器: %s  |  防具: %s  |  饰品: %s" % [
			w_item.display_name if w_item != null else "空手",
			a_item.display_name if a_item != null else "无",
			acc_item.display_name if acc_item != null else "无",
		]
	)
	row.add_child(lbl)


func _rebuild_modal_content(gs: Node) -> void:
	_clear_children(_modal_body)

	match _modal_mode:
		ModalMode.SQUAD_HQ:
			_modal_title.text = "🏢 事务所总部 — 转职 / DP技能研习与栏位 / 装备整备"
			var u: UnitData = _add_agent_selector(gs)
			_add_agent_header(u)

			var sub_tabs := HBoxContainer.new()
			sub_tabs.add_theme_constant_override("separation", 8)
			_modal_body.add_child(sub_tabs)
			var tab_defs: Array[Dictionary] = [
				{"t": HqTab.JOBS, "lbl": "职业转职（专属+通用）"},
				{"t": HqTab.DP_LEARN, "lbl": "DP研习技能/特质与扩栏 (DP:%d)" % u.dp},
				{"t": HqTab.EQUIPMENT, "lbl": "武器/防具/饰品整备"},
			]
			for td in tab_defs:
				var tb := Button.new()
				tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				tb.text = ("● " if _hq_tab == int(td["t"]) else "") + str(td["lbl"])
				var t_val: int = int(td["t"])
				tb.pressed.connect(func() -> void:
					_hq_tab = t_val
					_refresh_all()
				)
				sub_tabs.add_child(tb)

			match _hq_tab:
				HqTab.JOBS:
					_build_hq_jobs_tab(gs, u)
				HqTab.DP_LEARN:
					_build_hq_dp_tab(gs, u)
				HqTab.EQUIPMENT:
					_build_hq_equip_tab(gs, u)

		ModalMode.TRAINING_GYM:
			_modal_title.text = "🏋 特训道场 — BP局外永久属性强化 (当前 BP: %d)" % gs.bp
			var u: UnitData = _add_agent_selector(gs)
			_add_agent_header(u)

			var bp_cost: int = gs.get_bp_training_cost(u, "hp")
			var info_lbl := Label.new()
			info_lbl.modulate = Color(0.55, 0.95, 0.78)
			info_lbl.text = "%s 当前强化次数: %d 次 | 本次永久属性特训消耗: %d BP（战斗胜利多给、战败也给保底 BP）" % [
				u.unit_name, u.bp_upgrades_count, bp_cost
			]
			_modal_body.add_child(info_lbl)

			var grid := GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 10)
			grid.add_theme_constant_override("v_separation", 10)
			_modal_body.add_child(grid)

			var bp_opts: Array[Dictionary] = [
				{"key": "hp", "label": "体能特训: 基础 HP +3 (%d BP)" % bp_cost},
				{"key": "mp", "label": "灵能特训: 基础 MP +3 (%d BP)" % bp_cost},
				{"key": "atk", "label": "火力特训: 基础 ATK +1 (%d BP)" % bp_cost},
				{"key": "def", "label": "抗击特训: 基础 DEF +1 (%d BP)" % bp_cost},
				{"key": "spd", "label": "机动特训: 基础 SPD +1 (%d BP)" % bp_cost},
				{"key": "skl", "label": "技巧特训: 基础 SKL +1 (%d BP)" % bp_cost},
			]
			for opt in bp_opts:
				var k: String = str(opt["key"])
				var b := Button.new()
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				b.text = str(opt["label"])
				b.disabled = gs.bp < bp_cost
				b.pressed.connect(func() -> void:
					gs.train_unit_with_bp(u, k)
					_refresh_all()
				)
				grid.add_child(b)

			var drill_btn := Button.new()
			drill_btn.text = "战术模拟演练: +60 EXP, +50 职业EXP & DP [推进1时段] (60 信用点 | 当前 %d)" % gs.credits
			drill_btn.disabled = gs.credits < 60
			drill_btn.pressed.connect(func() -> void:
				gs.drill_unit_with_credits(u)
				_refresh_all()
			)
			_modal_body.add_child(drill_btn)

		ModalMode.PART_TIME:
			_modal_title.text = "💼 商业街广场 — 兼职打工（赚取信用点 + 角色/职业经验与 DP）"
			var u: UnitData = _add_agent_selector(gs)
			var tip := Label.new()
			tip.text = "当前带队干员: %s（打工推进 1 时段，全员获得 EXP、当前职业 EXP 与 DP）" % u.unit_name
			tip.modulate = Color(0.95, 0.85, 0.50)
			_modal_body.add_child(tip)

			for job in gs.get_part_time_jobs():
				var jid: String = str(job["id"])
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 12)
				var lbl := Label.new()
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				lbl.text = "%s  (+%d 信用点 | 全员 +%d EXP / +%d 职业EXP)\n%s" % [
					str(job["title"]), int(job["credits"]), int(job["exp"]), int(job["job_exp"]), str(job["desc"])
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

		ModalMode.SUPPLY_SHOP:
			_modal_title.text = "🛒 军火与补给商行（当前信用点: %d | 装备无强化等级）" % gs.credits
			var shop_tabs := HBoxContainer.new()
			shop_tabs.add_theme_constant_override("separation", 8)
			_modal_body.add_child(shop_tabs)
			for st_def in [
				{"t": ShopTab.CONSUMABLES, "lbl": "恢复补剂道具"},
				{"t": ShopTab.WEAPONS, "lbl": "各类职业武器"},
				{"t": ShopTab.ARMOR_ACC, "lbl": "通用防具与饰品"},
			]:
				var sb := Button.new()
				sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sb.text = ("● " if _shop_tab == int(st_def["t"]) else "") + str(st_def["lbl"])
				var cap_t: int = int(st_def["t"])
				sb.pressed.connect(func() -> void:
					_shop_tab = cap_t
					_refresh_all()
				)
				shop_tabs.add_child(sb)

			var items: Array[ItemData] = []
			if _shop_tab == ShopTab.CONSUMABLES:
				items = ItemCatalog.get_shop_consumables()
			elif _shop_tab == ShopTab.WEAPONS:
				items = ItemCatalog.get_shop_weapons()
			else:
				items = ItemCatalog.get_shop_armor_and_accessories()

			for it in items:
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 10)
				var owned_str: String = ""
				if it.item_type == ItemData.ItemType.CONSUMABLE:
					owned_str = " [持有: %d]" % gs.get_consumable_count(it.id)
				else:
					var cnt: int = gs.equipment_inventory.count(it.id)
					if cnt > 0:
						owned_str = " [仓库: %d]" % cnt
				var lbl := Label.new()
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lbl.text = "[%s] %s%s — %s" % [ItemCatalog.get_rarity_tag(it.rarity), it.display_name, owned_str, it.description]
				row.add_child(lbl)

				var buy_btn := Button.new()
				buy_btn.text = "购买 (%d 信用点)" % it.price
				buy_btn.disabled = gs.credits < it.price
				var cap_iid: String = it.id
				buy_btn.pressed.connect(func() -> void:
					gs.buy_item(cap_iid)
					_refresh_all()
				)
				row.add_child(buy_btn)
				_modal_body.add_child(row)

		ModalMode.DUNGEON_BRIEF:
			var d_def: Dictionary = DungeonCatalog.get_dungeon_def(_selected_dungeon_id)
			var is_done: bool = gs.completed_dungeon_ids.has(_selected_dungeon_id)
			var drops: Array = d_def.get("boss_drop_ids", [])
			var drop_labels: PackedStringArray = []
			for did in drops:
				var dit: ItemData = ItemCatalog.get_item(str(did))
				if dit != null:
					drop_labels.append("%s (%s)" % [dit.display_name, dit.description])

			var poi: Dictionary = DungeonCatalog.count_poi_tiles(d_def)
			_modal_title.text = "⚔ 迷宫作战简报 — %s (%s)" % [str(d_def["title"]), str(d_def["difficulty"])]
			var brief := Label.new()
			brief.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			brief.text = (
				"攻克状态: %s\n\n" % ("已击败 Boss（可重复刷取 BP / 信用点 / DP）" if is_done else "未攻克区域")
				+ "迷宫结构: %s\n\n" % str(d_def["description"])
				+ "战斗: %d 场（含 Boss【%s】）  |  宝箱: %d 个  |  安全屋: %d 处\n" % [
					d_def.get("encounters", {}).size(), str(d_def.get("boss_name", "")), d_def.get("chests", {}).size(), int(poi.get("R", 0))
				]
				+ "特色地点: 温泉 %d 处  |  随机奇遇 %d 处  |  8折游商 %d 位  |  侦察终端 %d 台\n" % [
					int(poi.get("H", 0)), int(poi.get("?", 0)), int(poi.get("M", 0)), int(poi.get("T", 0))
				]
				+ "BP 结算: Boss 胜 +%d BP / 战败保底 +%d BP（各遭遇战另计 BP）\n\n" % [
					int(d_def["victory_bp_preview"]), int(d_def["defeat_bp_preview"])
				]
				+ "Boss 唯一装备掉落:\n• " + "\n• ".join(drop_labels)
			)
			_modal_body.add_child(brief)

			var deploy_btn := Button.new()
			deploy_btn.text = "进入 2D 迷宫探索 (ENTER DUNGEON)"
			deploy_btn.custom_minimum_size = Vector2(0, 48)
			deploy_btn.add_theme_stylebox_override("normal", _make_pin_style(Color(0.50, 0.10, 0.14, 0.96), Color(1.0, 0.34, 0.34, 1.0)))
			deploy_btn.add_theme_stylebox_override("hover", _make_pin_style(Color(0.65, 0.14, 0.18, 0.98), Color(1.0, 0.48, 0.48, 1.0)))
			deploy_btn.pressed.connect(func() -> void:
				gs.start_dungeon(_selected_dungeon_id)
				get_tree().change_scene_to_file("res://scenes/dungeon.tscn")
			)
			_modal_body.add_child(deploy_btn)


func _build_hq_jobs_tab(gs: Node, u: UnitData) -> void:
	var note := Label.new()
	note.modulate = Color(0.75, 0.92, 1.0)
	note.text = "转职规则: 每人有1个专属职业 + 5个都市通用职业。切换职业保留所有已学技能与职业等级；不适配的武器自动退回仓库。"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_modal_body.add_child(note)

	for jd in JobCatalog.get_available_jobs_for_unit(u.id):
		var is_cur: bool = (u.job_key == jd.id)
		var visited: bool = u.visited_jobs.has(jd.id)
		var jlv: int = u.get_job_level(jd.id)
		var jexp: int = u.get_job_exp(jd.id)
		var tag: String = "专属" if jd.is_exclusive else "通用"
		var wcat: String = JobData.category_label(jd.weapon_category)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.text = "[%s|%s] %s (%s) — %s\n加值: HP+%d MP+%d ATK+%d DEF+%d SPD+%d SKL+%d | MOV:%d RNG:%d-%d" % [
			tag, wcat, jd.display_name,
			("JLv.%d (%d/%d)" % [jlv, jexp, UnitData.JOB_EXP_PER_LEVEL]) if visited else "未就职",
			jd.description,
			jd.bonus_hp, jd.bonus_mp, jd.bonus_atk, jd.bonus_def, jd.bonus_spd, jd.bonus_skl,
			jd.move_range, jd.min_attack_range, jd.max_attack_range
		]
		row.add_child(lbl)

		var btn := Button.new()
		btn.text = "当前职业" if is_cur else "转职"
		btn.disabled = is_cur
		var jid: String = jd.id
		btn.pressed.connect(func() -> void:
			gs.switch_unit_job(u, jid)
			_refresh_all()
		)
		row.add_child(btn)
		_modal_body.add_child(row)


func _build_hq_dp_tab(gs: Node, u: UnitData) -> void:
	# Slot expansion row (High DP)
	var slot_row := HBoxContainer.new()
	slot_row.add_theme_constant_override("separation", 10)
	_modal_body.add_child(slot_row)

	var sk_cost: int = u.get_slot_expand_dp_cost(true)
	var sk_exp_btn := Button.new()
	sk_exp_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sk_exp_btn.text = "扩容主动技能栏 (%d/%d) — %s" % [u.max_skill_slots, UnitData.MAX_SLOT_CAP, ("消耗 %d DP" % sk_cost) if sk_cost > 0 else "已满"]
	sk_exp_btn.disabled = sk_cost <= 0 or u.dp < sk_cost
	sk_exp_btn.pressed.connect(func() -> void:
		gs.expand_unit_slots(u, true)
		_refresh_all()
	)
	slot_row.add_child(sk_exp_btn)

	var m_cost: int = u.get_slot_expand_dp_cost(false)
	var m_exp_btn := Button.new()
	m_exp_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_exp_btn.text = "扩容被动特质栏 (%d/%d) — %s" % [u.max_mastery_slots, UnitData.MAX_SLOT_CAP, ("消耗 %d DP" % m_cost) if m_cost > 0 else "已满"]
	m_exp_btn.disabled = m_cost <= 0 or u.dp < m_cost
	m_exp_btn.pressed.connect(func() -> void:
		gs.expand_unit_slots(u, false)
		_refresh_all()
	)
	slot_row.add_child(m_exp_btn)

	# Equipped Skills & Masteries
	var eq_sk_lbl := Label.new()
	eq_sk_lbl.modulate = Color(0.65, 0.90, 1.0)
	eq_sk_lbl.text = "已装备主动技能 (%d / %d) — 可跨职业继承:" % [u.equipped_skill_ids.size(), u.max_skill_slots]
	_modal_body.add_child(eq_sk_lbl)

	for sid in u.learned_skill_ids:
		var s: SkillData = SkillCatalog.get_skill(sid)
		if s == null:
			continue
		var is_eq: bool = u.equipped_skill_ids.has(sid)
		var row := HBoxContainer.new()
		var l := Label.new()
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.text = "%s [%s | %dMP] %s" % ["★" if is_eq else "○", s.display_name, s.mp_cost, s.description]
		row.add_child(l)
		var b := Button.new()
		b.text = "卸下" if is_eq else "装配"
		b.disabled = (not is_eq) and u.equipped_skill_ids.size() >= u.max_skill_slots
		var cap_sid: String = sid
		b.pressed.connect(func() -> void:
			if is_eq:
				gs.unequip_skill(u, cap_sid)
			else:
				gs.equip_skill(u, cap_sid)
			_refresh_all()
		)
		row.add_child(b)
		_modal_body.add_child(row)

	var eq_m_lbl := Label.new()
	eq_m_lbl.modulate = Color(0.75, 0.95, 0.72)
	eq_m_lbl.text = "已装配被动特质 (%d / %d):" % [u.masteries.size(), u.max_mastery_slots]
	_modal_body.add_child(eq_m_lbl)

	var eq_m_ids: Array[String] = []
	for m in u.masteries:
		eq_m_ids.append(m.id)
	for mid in u.learned_mastery_ids:
		var m: MasteryData = MasteryCatalog.get_mastery(mid)
		if m == null:
			continue
		var is_eq: bool = eq_m_ids.has(mid)
		var row := HBoxContainer.new()
		var l := Label.new()
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.text = "%s [%s] %s" % ["★" if is_eq else "○", m.display_name, m.description]
		row.add_child(l)
		var b := Button.new()
		b.text = "卸下" if is_eq else "装配"
		b.disabled = (not is_eq) and u.masteries.size() >= u.max_mastery_slots
		var cap_mid: String = mid
		b.pressed.connect(func() -> void:
			if is_eq:
				gs.unequip_mastery(u, cap_mid)
			else:
				gs.equip_mastery(u, cap_mid)
			_refresh_all()
		)
		row.add_child(b)
		_modal_body.add_child(row)

	# Learn new skills & masteries from visited jobs using DP
	var learn_lbl := Label.new()
	learn_lbl.modulate = Color(1.0, 0.86, 0.42)
	learn_lbl.text = "DP 技能研习（已转职过的职业均可低 DP 学习；技能学会后永久跨职业可用）:"
	_modal_body.add_child(learn_lbl)

	for jkey in u.visited_jobs:
		var jd: JobData = JobCatalog.get_job(jkey)
		if jd == null:
			continue
		var cur_jlv: int = u.get_job_level(jkey)
		for s in SkillCatalog.get_skills_for_job(jkey):
			if u.learned_skill_ids.has(s.id):
				continue
			var row := HBoxContainer.new()
			var l := Label.new()
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			l.text = "[%s JLv.%d | 主动 | %dMP] %s — %s" % [jd.display_name, s.unlock_job_lv, s.mp_cost, s.display_name, s.description]
			row.add_child(l)
			var b := Button.new()
			if cur_jlv < s.unlock_job_lv:
				b.text = "需 JLv.%d" % s.unlock_job_lv
				b.disabled = true
			else:
				b.text = "研习 (%d DP)" % s.dp_cost
				b.disabled = u.dp < s.dp_cost
			var cap_sid: String = s.id
			b.pressed.connect(func() -> void:
				gs.learn_skill_with_dp(u, cap_sid)
				_refresh_all()
			)
			row.add_child(b)
			_modal_body.add_child(row)

		for m in MasteryCatalog.get_masteries_for_job(jkey):
			if u.learned_mastery_ids.has(m.id):
				continue
			var row := HBoxContainer.new()
			var l := Label.new()
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			l.text = "[%s JLv.%d | 被动] %s — %s" % [jd.display_name, m.unlock_job_lv, m.display_name, m.description]
			row.add_child(l)
			var b := Button.new()
			if cur_jlv < m.unlock_job_lv:
				b.text = "需 JLv.%d" % m.unlock_job_lv
				b.disabled = true
			else:
				b.text = "研习 (%d DP)" % m.dp_cost
				b.disabled = u.dp < m.dp_cost
			var cap_mid: String = m.id
			b.pressed.connect(func() -> void:
				gs.learn_mastery_with_dp(u, cap_mid)
				_refresh_all()
			)
			row.add_child(b)
			_modal_body.add_child(row)


func _build_hq_equip_tab(gs: Node, u: UnitData) -> void:
	var jd: JobData = JobCatalog.get_job(u.job_key)
	var cat_name: String = JobData.category_label(jd.weapon_category) if jd != null else "全部"
	var cur_lbl := Label.new()
	cur_lbl.modulate = Color(0.65, 0.90, 1.0)
	cur_lbl.text = "%s 当前职业【%s】仅可装备【%s】类武器；防具与饰品全职业通用。" % [u.unit_name, u.job_name, cat_name]
	_modal_body.add_child(cur_lbl)

	var slots: Array[Dictionary] = [
		{"type": ItemData.ItemType.WEAPON, "name": "武器", "id": u.weapon_id},
		{"type": ItemData.ItemType.ARMOR, "name": "防具", "id": u.armor_id},
		{"type": ItemData.ItemType.ACCESSORY, "name": "饰品", "id": u.accessory_id},
	]
	for sl in slots:
		var sid: String = str(sl["id"])
		var it: ItemData = ItemCatalog.get_item(sid) if sid != "" else null
		var row := HBoxContainer.new()
		var l := Label.new()
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.text = "%s槽: %s" % [str(sl["name"]), ("%s — %s" % [it.display_name, it.description]) if it != null else "（空）"]
		row.add_child(l)
		if it != null:
			var b := Button.new()
			b.text = "卸下"
			var stype: int = int(sl["type"])
			b.pressed.connect(func() -> void:
				gs.unequip_item(u, stype)
				_refresh_all()
			)
			row.add_child(b)
		_modal_body.add_child(row)

	var inv_lbl := Label.new()
	inv_lbl.modulate = Color(1.0, 0.88, 0.45)
	inv_lbl.text = "装备仓库（点击装配给 %s）:" % u.unit_name
	_modal_body.add_child(inv_lbl)

	if gs.equipment_inventory.is_empty():
		var empty_l := Label.new()
		empty_l.text = "仓库暂无闲置装备。可前往【军火与补给商行】购买或探索迷宫宝箱/击败 Boss 获取！"
		_modal_body.add_child(empty_l)
		return

	var seen: Dictionary = {}
	for eq_id in gs.equipment_inventory:
		if seen.has(eq_id):
			continue
		seen[eq_id] = true
		var cnt: int = gs.equipment_inventory.count(eq_id)
		var it: ItemData = ItemCatalog.get_item(eq_id)
		if it == null:
			continue
		var can_eq: bool = gs.can_unit_equip_item(u, eq_id)
		var row := HBoxContainer.new()
		var l := Label.new()
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.text = "[%s] %s (x%d) — %s" % [ItemCatalog.get_rarity_tag(it.rarity), it.display_name, cnt, it.description]
		row.add_child(l)
		var b := Button.new()
		b.text = "装配" if can_eq else "职业武器不匹配"
		b.disabled = not can_eq
		var cap_id: String = eq_id
		b.pressed.connect(func() -> void:
			gs.equip_item(u, cap_id)
			_refresh_all()
		)
		row.add_child(b)
		_modal_body.add_child(row)


func _on_reset_pressed() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.reset_to_defaults(true)
		_selected_unit_idx = 0
		_close_modal()
		_refresh_all()
