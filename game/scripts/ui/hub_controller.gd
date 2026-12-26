extends Control

enum ModalMode {
	NONE,
	TRAINING_GYM,
	PART_TIME,
	SUPPLY_SHOP,
	DUNGEON_BRIEF,
	CALENDAR_BOUNTY,
}

enum ShopTab {
	CONSUMABLES = 0,
	WEAPONS = 1,
	ARMOR_ACC = 2,
}

var _selected_unit_idx: int = 0
var _modal_mode: int = ModalMode.NONE
var _shop_tab: int = ShopTab.CONSUMABLES
var _selected_dungeon_id: String = "dungeon_subway"

var _time_badge: PanelContainer
var _credits_badge: PanelContainer
var _progress_badge: PanelContainer
var _top_pills_box: HBoxContainer
var _resume_dng_btn: Button
var _notice_label: Label

var _pin_layer: Control
var _squad_strip: HBoxContainer

var _modal_backdrop: ColorRect
var _modal_title: Label
var _modal_banner: TextureRect
var _modal_body: VBoxContainer
var _bounty_nav_btn: Button
var _level_up_overlay: LevelUpOverlay


func _ready() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and not gs.roster.is_empty():
		_selected_unit_idx = clampi(int(gs.selected_hub_unit_idx), 0, gs.roster.size() - 1)
	_build_ui()
	_level_up_overlay = LevelUpOverlay.new()
	add_child(_level_up_overlay)
	_refresh_all()
	_flush_pending_level_ups()


func _flush_pending_level_ups() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and _level_up_overlay != null and gs.has_pending_level_ups():
		var recs: Array[Dictionary] = gs.pop_pending_level_up_records()
		if not recs.is_empty():
			_level_up_overlay.show_records(recs)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if _modal_mode != ModalMode.NONE and event.keycode == KEY_ESCAPE:
			_close_modal()
		elif _modal_mode == ModalMode.NONE:
			match event.keycode:
				KEY_1:
					_open_character_page(_selected_unit_idx)
				KEY_2:
					_open_class_hall(_selected_unit_idx)
				KEY_3:
					_open_armory_shop(_selected_unit_idx)
				KEY_4:
					_open_modal(ModalMode.TRAINING_GYM)
				KEY_5:
					_open_modal(ModalMode.PART_TIME)
				KEY_6:
					_open_modal(ModalMode.CALENDAR_BOUNTY)


func _open_character_page(unit_idx: int = -1, open_equip_tab: bool = false) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		if unit_idx >= 0:
			gs.selected_hub_unit_idx = unit_idx
		gs.character_initial_tab = 1 if open_equip_tab else 0
		gs.change_scene_fast("res://scenes/character_page.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/character_page.tscn")


func _open_class_hall(unit_idx: int = -1) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		if unit_idx >= 0:
			gs.selected_hub_unit_idx = unit_idx
		gs.change_scene_fast("res://scenes/class_hall.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/class_hall.tscn")


func _open_armory_shop(unit_idx: int = -1, job_filter: String = "") -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		if unit_idx >= 0:
			gs.selected_hub_unit_idx = unit_idx
		gs.shop_initial_tab = 0
		gs.shop_filter_job_key = JobCatalog.get_weapon_family_for_job(job_filter) if job_filter != "" else ""
		gs.change_scene_fast("res://scenes/armory_shop.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/armory_shop.tscn")


func _build_ui() -> void:
	UITheme.add_backdrop(self, "res://assets/art/city_map.svg", 0.04)

	_pin_layer = Control.new()
	_pin_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pin_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_pin_layer)

	# Top HUD Bar (Airy Sunlit Galgame Ribbon)
	var top_bar := PanelContainer.new()
	top_bar.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, UITheme.BORDER_SOFT, 12, 1, 4, 14, 8))
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 16
	top_bar.offset_right = -16
	top_bar.offset_top = 12
	top_bar.offset_bottom = 62
	add_child(top_bar)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 10)
	top_bar.add_child(top_hbox)

	var title_lbl := UITheme.make_label("晴空物语", 16, UITheme.TEXT_PRIMARY)
	top_hbox.add_child(title_lbl)

	_top_pills_box = HBoxContainer.new()
	_top_pills_box.add_theme_constant_override("separation", 6)
	_top_pills_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(_top_pills_box)

	var nav_char := Button.new()
	nav_char.text = "档案 [1]"
	UITheme.style_button(nav_char, UITheme.CYAN, false, 12, 9, 5)
	nav_char.pressed.connect(func() -> void: _open_character_page(_selected_unit_idx))
	top_hbox.add_child(nav_char)

	var nav_class := Button.new()
	nav_class.text = "✦ 职业 [2]"
	UITheme.style_button(nav_class, UITheme.CRIMSON, true, 12, 10, 5)
	nav_class.pressed.connect(func() -> void: _open_class_hall(_selected_unit_idx))
	top_hbox.add_child(nav_class)

	var nav_shop := Button.new()
	nav_shop.text = "🛍 百货 [3]"
	UITheme.style_button(nav_shop, UITheme.VIOLET, true, 12, 10, 5)
	nav_shop.pressed.connect(func() -> void: _open_armory_shop(_selected_unit_idx))
	top_hbox.add_child(nav_shop)

	var nav_dojo := Button.new()
	nav_dojo.text = "道馆 [4]"
	UITheme.style_button(nav_dojo, UITheme.EMERALD, false, 12, 9, 5)
	nav_dojo.pressed.connect(func() -> void: _open_modal(ModalMode.TRAINING_GYM))
	top_hbox.add_child(nav_dojo)

	_bounty_nav_btn = Button.new()
	_bounty_nav_btn.text = "📋 日程 [6]"
	UITheme.style_button(_bounty_nav_btn, UITheme.GOLD, true, 12, 10, 5)
	_bounty_nav_btn.pressed.connect(func() -> void: _open_modal(ModalMode.CALENDAR_BOUNTY))
	top_hbox.add_child(_bounty_nav_btn)

	_resume_dng_btn = Button.new()
	_resume_dng_btn.text = "▶ 继续探索"
	_resume_dng_btn.visible = false
	UITheme.style_button(_resume_dng_btn, UITheme.CRIMSON, true, 13, 12, 6)
	_resume_dng_btn.pressed.connect(func() -> void:
		var gs: Node = get_node_or_null("/root/GameState")
		if gs != null:
			gs.change_scene_fast("res://scenes/dungeon.tscn")
		else:
			get_tree().change_scene_to_file("res://scenes/dungeon.tscn")
	)
	top_hbox.add_child(_resume_dng_btn)

	var reset_btn := Button.new()
	reset_btn.text = "重置"
	UITheme.style_button(reset_btn, Color(0.55, 0.62, 0.72), false, 12, 9, 5)
	reset_btn.pressed.connect(_on_reset_pressed)
	top_hbox.add_child(reset_btn)

	# Sleek Galgame Notice Strip
	var notice_panel := PanelContainer.new()
	notice_panel.add_theme_stylebox_override("panel", UITheme.make_panel(Color(1.0, 0.996, 0.985, 0.90), UITheme.BORDER_SOFT, 10, 1, 4, 12, 5))
	notice_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	notice_panel.offset_left = 16
	notice_panel.offset_right = -16
	notice_panel.offset_top = 68
	notice_panel.offset_bottom = 98
	add_child(notice_panel)

	_notice_label = UITheme.make_label("", 12, UITheme.TEXT_SECONDARY)
	notice_panel.add_child(_notice_label)

	# Bottom Squad Strip
	var bottom_panel := PanelContainer.new()
	bottom_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, UITheme.BORDER_SOFT, 14, 1, 0, 12, 10))
	bottom_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_panel.offset_left = 16
	bottom_panel.offset_right = -16
	bottom_panel.offset_top = -124
	bottom_panel.offset_bottom = -12
	add_child(bottom_panel)

	_squad_strip = HBoxContainer.new()
	_squad_strip.add_theme_constant_override("separation", 12)
	bottom_panel.add_child(_squad_strip)

	# Modal Overlay (Soft Warm Translucent Dim)
	_modal_backdrop = ColorRect.new()
	_modal_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_backdrop.color = Color(0.14, 0.20, 0.30, 0.45)
	_modal_backdrop.visible = false
	add_child(_modal_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_backdrop.add_child(center)

	var modal_panel := PanelContainer.new()
	modal_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, UITheme.CYAN, 14, 2, 0, 18, 16))
	modal_panel.custom_minimum_size = Vector2(920, 560)
	center.add_child(modal_panel)

	var modal_outer := VBoxContainer.new()
	modal_outer.add_theme_constant_override("separation", 10)
	modal_panel.add_child(modal_outer)

	var header_hbox := HBoxContainer.new()
	header_hbox.add_theme_constant_override("separation", 10)
	modal_outer.add_child(header_hbox)

	_modal_title = UITheme.make_label("", 19, UITheme.TEXT_PRIMARY)
	_modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_child(_modal_title)

	var close_btn := Button.new()
	close_btn.text = "✕ 关闭 (ESC)"
	UITheme.style_button(close_btn, UITheme.CRIMSON, false, 13, 12, 6)
	close_btn.pressed.connect(_close_modal)
	header_hbox.add_child(close_btn)

	# Atmospheric Banner Strip inside Modal (Dojo / Armory art!)
	_modal_banner = TextureRect.new()
	_modal_banner.custom_minimum_size = Vector2(0, 104)
	_modal_banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_modal_banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_modal_banner.visible = false
	modal_outer.add_child(_modal_banner)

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

	_clear_children(_top_pills_box)
	var wd: Dictionary = gs.get_weekday_info()
	var wi: Dictionary = gs.get_weather_info()
	var mi: Dictionary = gs.get_morale_info()
	_top_pills_box.add_child(UITheme.make_badge(gs.get_time_string(), wd["accent"], 11))
	_top_pills_box.add_child(UITheme.make_badge("%s %s" % [str(wi["icon"]), str(wi["name"])], wi["accent"], 11))
	_top_pills_box.add_child(UITheme.make_badge(str(mi["label"]), mi["color"], 11))
	_top_pills_box.add_child(UITheme.make_badge("经费 %d" % gs.credits, UITheme.GOLD, 11))

	if _bounty_nav_btn != null:
		var claimable: int = gs.get_claimable_bounty_count()
		_bounty_nav_btn.text = ("📋 领奖(%d) [6]" % claimable) if claimable > 0 else "📋 日程 [6]"
		UITheme.style_button(_bounty_nav_btn, UITheme.CRIMSON if claimable > 0 else UITheme.GOLD, true, 12, 10, 5)

	_resume_dng_btn.visible = gs.is_in_dungeon()
	_notice_label.text = "▸ " + gs.last_notice

	_rebuild_map_pins(gs)
	_rebuild_squad_strip(gs)
	if _modal_mode != ModalMode.NONE:
		_rebuild_modal_content(gs)


func _add_map_pin(title: String, subtitle: String, tag_text: String, tag_col: Color, anchor_pos: Vector2, accent: Color, callback: Callable) -> void:
	var btn := Button.new()
	btn.anchor_left = anchor_pos.x
	btn.anchor_top = anchor_pos.y
	btn.anchor_right = anchor_pos.x
	btn.anchor_bottom = anchor_pos.y
	btn.grow_horizontal = Control.GROW_DIRECTION_BOTH
	btn.grow_vertical = Control.GROW_DIRECTION_BOTH
	btn.custom_minimum_size = Vector2(228, 66)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var bg_n := Color(1.0, 0.996, 0.988, 0.93)
	var bg_h := UITheme.soft_tint(accent, 0.88)
	btn.add_theme_stylebox_override("normal", UITheme.make_panel(bg_n, Color(accent.r, accent.g, accent.b, 0.72), 12, 1, 5, 12, 8))
	btn.add_theme_stylebox_override("hover", UITheme.make_panel(bg_h, accent, 12, 2, 6, 12, 8))
	btn.add_theme_stylebox_override("pressed", UITheme.make_panel(bg_n, accent, 12, 2, 6, 12, 8))
	btn.pressed.connect(callback)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 14
	vbox.offset_right = -10
	vbox.offset_top = 7
	vbox.offset_bottom = -7
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 3)
	btn.add_child(vbox)

	var top_r := HBoxContainer.new()
	top_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_r.add_theme_constant_override("separation", 6)
	vbox.add_child(top_r)

	var t_lbl := UITheme.make_label(title, 14, UITheme.TEXT_PRIMARY)
	t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_r.add_child(t_lbl)

	if tag_text != "":
		top_r.add_child(UITheme.make_badge(tag_text, tag_col, 10))

	var s_lbl := UITheme.make_label(subtitle, 11, UITheme.TEXT_SECONDARY)
	s_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(s_lbl)

	_pin_layer.add_child(btn)


func _rebuild_map_pins(gs: Node) -> void:
	_clear_children(_pin_layer)

	_add_map_pin(
		"🏠 社团活动室",
		"同伴档案 · 成长率 · 装备与跨职技能",
		"专属页", UITheme.CYAN,
		Vector2(0.17, 0.28), UITheme.CYAN,
		func() -> void: _open_character_page(_selected_unit_idx)
	)
	_add_map_pin(
		"✦ 市民职业沙龙",
		"30大职业分叉进阶树 · JLv.1~10 路线图",
		"30职业", UITheme.CRIMSON,
		Vector2(0.43, 0.25), UITheme.CRIMSON,
		func() -> void: _open_class_hall(_selected_unit_idx)
	)
	_add_map_pin(
		"🥋 综合健身道馆",
		"个人 BP 永久强化 · 独立通胀 · 演练",
		"周二85折" if int(gs.get_weekday_info().get("bp_discount_pct", 0)) > 0 else "成长", UITheme.EMERALD,
		Vector2(0.18, 0.50), UITheme.EMERALD,
		func() -> void: _open_modal(ModalMode.TRAINING_GYM)
	)
	var claim_n: int = gs.get_claimable_bounty_count()
	_add_map_pin(
		"📋 晴空日程与委托板",
		"%s · 茶话会提振士气 · 限时悬赏" % str(gs.get_weekday_info()["title"]),
		("可领 %d 奖!" % claim_n) if claim_n > 0 else str(gs.get_weekday_info()["short"]),
		UITheme.CRIMSON if claim_n > 0 else UITheme.GOLD,
		Vector2(0.18, 0.70), UITheme.GOLD,
		func() -> void: _open_modal(ModalMode.CALENDAR_BOUNTY)
	)
	_add_map_pin(
		"🛍 商店街装备百货",
		"10职业武器系(T1→T4) · 男女服饰 · ↑↓对比",
		"85折特卖" if bool(gs.get_time_slot_info().get("evening_deals", false)) else "商店页", UITheme.VIOLET,
		Vector2(0.45, 0.45), UITheme.VIOLET,
		func() -> void: _open_armory_shop(_selected_unit_idx)
	)
	_add_map_pin(
		"☕ 中心商业广场",
		"兼职打工 · 赚取经费与双轨经验",
		"经费加成" if (int(gs.get_time_slot_info().get("part_time_credits_pct", 0)) + int(gs.get_weekday_info().get("part_time_credits_pct", 0))) > 0 else "打工", UITheme.GOLD,
		Vector2(0.44, 0.66), UITheme.GOLD,
		func() -> void: _open_modal(ModalMode.PART_TIME)
	)

	var dungeon_pins: Dictionary = {
		"dungeon_subway": Vector2(0.77, 0.26),
		"dungeon_warehouse": Vector2(0.81, 0.47),
		"dungeon_tower": Vector2(0.76, 0.67),
	}
	var avg_lv: float = gs.get_squad_avg_level()
	for d_info in DungeonCatalog.get_all_dungeons():
		var did: String = str(d_info["id"])
		var pos: Vector2 = dungeon_pins.get(did, Vector2(0.78, 0.48))
		var is_done: bool = gs.completed_dungeon_ids.has(did)
		var rec_lv: int = int(d_info.get("recommended_level", 1))
		var danger: Dictionary = DungeonCatalog.get_level_danger_info(rec_lv, avg_lv)
		var enc_cnt: int = d_info.get("encounters", {}).size()
		var done_str: String = " [已首通]" if is_done else ""
		var title_txt: String = "⚔ %s %s%s" % [str(d_info["title"]), str(d_info["difficulty"]), done_str]
		var sub_txt: String = "%d场连战 · 全员Boss胜+%dBP · %s" % [enc_cnt, int(d_info["victory_bp_preview"]), str(danger["label"])]
		_add_map_pin(
			title_txt,
			sub_txt,
			"推荐 Lv.%d" % rec_lv,
			danger["color"],
			pos,
			UITheme.CRIMSON,
			func() -> void:
				_selected_dungeon_id = did
				_open_modal(ModalMode.DUNGEON_BRIEF)
		)


func _rebuild_squad_strip(gs: Node) -> void:
	_clear_children(_squad_strip)
	for i in range(gs.roster.size()):
		var u: UnitData = gs.roster[i]
		var prof: Dictionary = JobCatalog.get_character_profile(u.id)
		var accent: Color = prof.get("accent_color", UITheme.CYAN)
		var jd: JobData = JobCatalog.get_job(u.job_key)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, accent.darkened(0.1), 8, 1, 4, 10, 8))
		_squad_strip.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		row.add_child(UITheme.make_framed_icon(u.portrait_path, Vector2(74, 74), accent, 8))

		var mid := VBoxContainer.new()
		mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mid.add_theme_constant_override("separation", 3)
		row.add_child(mid)

		var top_r := HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 6)
		mid.add_child(top_r)
		top_r.add_child(UITheme.make_label("%s %s" % [u.unit_name, u.get_gender_symbol()], 16, UITheme.TEXT_PRIMARY))
		top_r.add_child(UITheme.make_badge("Lv.%d" % u.level, UITheme.GOLD, 11))
		top_r.add_child(UITheme.make_badge("%s JLv.%d" % [jd.display_name if jd != null else u.job_name, u.get_job_level(u.job_key)], jd.accent_color if jd != null else UITheme.CYAN, 11))

		var eq_w: ItemData = ItemCatalog.get_item(u.weapon_id) if u.weapon_id != "" else null
		var stats_lbl := UITheme.make_label("HP%d MP%d ATK%d DEF%d SPD%d · %s" % [
			u.get_eff_max_hp(), u.get_eff_max_mp(), u.get_eff_atk(), u.get_eff_def(), u.get_eff_spd(),
			eq_w.display_name if eq_w != null else "空手"
		], 11, UITheme.TEXT_SECONDARY)
		stats_lbl.clip_text = true
		stats_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		stats_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mid.add_child(stats_lbl)

		var res_r := HBoxContainer.new()
		res_r.add_theme_constant_override("separation", 5)
		mid.add_child(res_r)
		res_r.add_child(UITheme.make_badge("BP %d" % u.bp, UITheme.EMERALD, 10))
		res_r.add_child(UITheme.make_badge("DP %d" % u.dp, UITheme.CYAN, 10))
		res_r.add_child(UITheme.make_badge("技 %d/%d" % [u.equipped_skill_ids.size(), u.max_skill_slots], UITheme.VIOLET, 10))

		var btns_v := VBoxContainer.new()
		btns_v.add_theme_constant_override("separation", 3)
		btns_v.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(btns_v)

		var cap_i: int = i
		var cap_jk: String = u.job_key
		var b_char := Button.new()
		b_char.text = "档案"
		UITheme.style_button(b_char, UITheme.CYAN, false, 11, 8, 2)
		b_char.pressed.connect(func() -> void: _open_character_page(cap_i))
		btns_v.add_child(b_char)

		var b_cls := Button.new()
		b_cls.text = "转职"
		UITheme.style_button(b_cls, UITheme.GOLD, false, 11, 8, 2)
		b_cls.pressed.connect(func() -> void: _open_class_hall(cap_i))
		btns_v.add_child(b_cls)

		var b_shop := Button.new()
		b_shop.text = "购装"
		UITheme.style_button(b_shop, UITheme.VIOLET, false, 11, 8, 2)
		b_shop.pressed.connect(func() -> void: _open_armory_shop(cap_i, cap_jk))
		btns_v.add_child(b_shop)


func _open_modal(mode: int) -> void:
	_modal_mode = mode
	_modal_backdrop.visible = true
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		_rebuild_modal_content(gs)


func _close_modal() -> void:
	_modal_mode = ModalMode.NONE
	_modal_backdrop.visible = false


func _set_modal_banner(img_path: String) -> void:
	var tex: Texture2D = UITheme.get_texture(img_path)
	if tex != null:
		_modal_banner.texture = tex
		_modal_banner.visible = true
	else:
		_modal_banner.visible = false


func _add_agent_selector(gs: Node) -> UnitData:
	if _selected_unit_idx >= gs.roster.size():
		_selected_unit_idx = 0
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 10)
	_modal_body.add_child(tabs)

	for i in range(gs.roster.size()):
		var u: UnitData = gs.roster[i]
		var is_sel: bool = (i == _selected_unit_idx)
		var prof: Dictionary = JobCatalog.get_character_profile(u.id)
		var accent: Color = prof.get("accent_color", UITheme.CYAN)
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.text = "%s%s (Lv.%d · 个人BP: %d · 强化%d次)" % [
			"▸ " if is_sel else "", u.unit_name, u.level, u.bp, u.bp_upgrades_count
		]
		UITheme.style_button(btn, accent, is_sel, 13, 12, 8)
		var idx: int = i
		btn.pressed.connect(func() -> void:
			_selected_unit_idx = idx
			gs.selected_hub_unit_idx = idx
			_refresh_all()
		)
		tabs.add_child(btn)

	return gs.roster[_selected_unit_idx]


func _rebuild_modal_content(gs: Node) -> void:
	_clear_children(_modal_body)

	match _modal_mode:
		ModalMode.TRAINING_GYM:
			_set_modal_banner("res://assets/art/bg_dojo.svg")
			var u: UnitData = _add_agent_selector(gs)
			_modal_title.text = "🥋 综合健身道馆 — 个人 BP 永久属性突破（独立通胀）"

			# Personal BP Status Banner
			var bp_card := PanelContainer.new()
			bp_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, UITheme.EMERALD, 10, 1, 4, 14, 10))
			_modal_body.add_child(bp_card)
			var bp_row := HBoxContainer.new()
			bp_row.add_theme_constant_override("separation", 12)
			bp_card.add_child(bp_row)
			bp_row.add_child(UITheme.make_framed_icon(u.portrait_path, Vector2(60, 60), UITheme.EMERALD, 10))
			var bp_info := VBoxContainer.new()
			bp_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bp_info.add_theme_constant_override("separation", 4)
			bp_row.add_child(bp_info)
			var b_head := HBoxContainer.new()
			b_head.add_theme_constant_override("separation", 8)
			bp_info.add_child(b_head)
			b_head.add_child(UITheme.make_label("%s · %s" % [u.unit_name, u.get_job_display_title()], 16, UITheme.TEXT_PRIMARY))
			b_head.add_child(UITheme.make_badge("可用个人 BP: %d" % u.bp, UITheme.EMERALD, 13))
			b_head.add_child(UITheme.make_badge("当前通胀度: %d 次" % u.bp_upgrades_count, UITheme.GOLD, 12))
			bp_info.add_child(UITheme.make_label("单次强化效果：HP/MP 每次永久 +3，ATK/DEF/SPD/SKL 每次永久 +1。每位伙伴拥有独立 BP 钱包与独立通胀计数，强化 %s 绝不会抬高其他同伴的强化消耗！" % u.unit_name, 12, UITheme.TEXT_SECONDARY, true))

			var grid := GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 12)
			grid.add_theme_constant_override("v_separation", 10)
			_modal_body.add_child(grid)

			var bp_opts: Array[Dictionary] = [
				{"key": "hp", "stat": "HP", "title": "有氧体能", "cur": u.get_eff_max_hp(), "max": 65.0, "col": UITheme.EMERALD},
				{"key": "mp", "stat": "MP", "title": "专注冥想", "cur": u.get_eff_max_mp(), "max": 45.0, "col": UITheme.CYAN},
				{"key": "atk", "stat": "ATK", "title": "力量器械", "cur": u.get_eff_atk(), "max": 30.0, "col": UITheme.CRIMSON},
				{"key": "def", "stat": "DEF", "title": "核心抗击", "cur": u.get_eff_def(), "max": 22.0, "col": Color(0.24, 0.56, 0.88)},
				{"key": "spd", "stat": "SPD", "title": "敏捷折返", "cur": u.get_eff_spd(), "max": 26.0, "col": UITheme.GOLD},
				{"key": "skl", "stat": "SKL", "title": "精准反应", "cur": u.get_eff_skl(), "max": 28.0, "col": UITheme.VIOLET},
			]
			for opt in bp_opts:
				var k: String = str(opt["key"])
				var stat_lbl: String = str(opt["stat"])
				var gain: int = gs.get_bp_training_gain(k)
				var cur_val: int = int(opt["cur"])
				var cost: int = gs.get_bp_training_cost(u, k)
				var slv: int = u.get_bp_stat_level(k)
				var total_gained: int = slv * gain
				var col: Color = opt["col"]
				var can_buy: bool = u.bp >= cost

				var sc := PanelContainer.new()
				sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sc.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, col if can_buy else UITheme.BORDER_SOFT, 10, 1, 4, 12, 8))
				grid.add_child(sc)

				var sv := VBoxContainer.new()
				sv.add_theme_constant_override("separation", 6)
				sc.add_child(sv)

				var sr := HBoxContainer.new()
				sr.add_theme_constant_override("separation", 6)
				sv.add_child(sr)
				var tl := UITheme.make_label("%s · %s" % [str(opt["title"]), stat_lbl], 14, UITheme.TEXT_PRIMARY)
				tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sr.add_child(tl)
				sr.add_child(UITheme.make_badge("每次 %s +%d" % [stat_lbl, gain], col, 11))
				var hist_txt: String = "已练 %d次 (累计+%d)" % [slv, total_gained] if slv > 0 else "未强化"
				sr.add_child(UITheme.make_badge(hist_txt, UITheme.TEXT_SECONDARY, 11))

				sv.add_child(UITheme.make_stat_row("强化预览", "%d→%d" % [cur_val, cur_val + gain], clampf(float(cur_val) / float(opt["max"]), 0.06, 1.0), col, "+%d" % gain, col, 58, 56, 32))

				var b := Button.new()
				b.text = "✦ 消耗 %d BP · 永久 %s +%d" % [cost, stat_lbl, gain]
				b.disabled = not can_buy
				UITheme.style_button(b, col, can_buy, 13, 10, 6)
				b.pressed.connect(func() -> void:
					gs.train_unit_with_bp(u, k)
					_refresh_all()
				)
				sv.add_child(b)

			var drill_btn := Button.new()
			var drill_pct: int = int(gs.get_time_slot_info().get("drill_exp_pct", 0))
			var drill_tag: String = "（☀白天加成 +%d%%!）" % drill_pct if drill_pct > 0 else ""
			drill_btn.text = "🎯 社团模拟切磋%s（+60 EXP / +50 职EXP & DP · 耗1时段）— 60 经费 (当前 %d)" % [drill_tag, gs.credits]
			drill_btn.disabled = gs.credits < 60
			UITheme.style_button(drill_btn, UITheme.CYAN, false, 13, 14, 9)
			drill_btn.pressed.connect(func() -> void:
				gs.drill_unit_with_credits(u)
				_refresh_all()
				_flush_pending_level_ups()
			)
			_modal_body.add_child(drill_btn)

		ModalMode.PART_TIME:
			_set_modal_banner("")
			var pt_bonus: int = int(gs.get_time_slot_info().get("part_time_credits_pct", 0)) + int(gs.get_weekday_info().get("part_time_credits_pct", 0))
			var pt_head_note: String = "【当前经费加成 +%d%%！】" % pt_bonus if pt_bonus > 0 else ""
			_modal_title.text = "☕ 中心商业广场 — 兼职打工 %s" % pt_head_note
			var u: UnitData = _add_agent_selector(gs)
			_modal_body.add_child(UITheme.make_label("当前带队伙伴：%s（消耗 1 时段，全员同步获取 EXP、当前职业 EXP 与 DP；升级时自动弹出属性变动页！）" % u.unit_name, 13, UITheme.GOLD.darkened(0.15), true))

			for job in gs.get_part_time_jobs():
				var jid: String = str(job["id"])
				var eff_cred: int = int(round(float(job["credits"]) * (1.0 + float(pt_bonus) / 100.0)))
				var card := PanelContainer.new()
				card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, UITheme.GOLD, 10, 1, 4, 14, 10))
				_modal_body.add_child(card)
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 12)
				card.add_child(row)

				var lv := VBoxContainer.new()
				lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lv.add_theme_constant_override("separation", 4)
				row.add_child(lv)

				var hr := HBoxContainer.new()
				hr.add_theme_constant_override("separation", 6)
				lv.add_child(hr)
				hr.add_child(UITheme.make_label(str(job["title"]), 15, UITheme.TEXT_PRIMARY))
				hr.add_child(UITheme.make_badge("+%d 经费" % eff_cred, UITheme.GOLD, 11))
				hr.add_child(UITheme.make_badge("+%d EXP / +%d 职EXP" % [int(job["exp"]), int(job["job_exp"])], UITheme.CYAN, 11))
				lv.add_child(UITheme.make_label(str(job["desc"]), 12, UITheme.TEXT_SECONDARY, true))

				var btn := Button.new()
				btn.text = "开始打工 (-1时段)"
				UITheme.style_button(btn, UITheme.GOLD, true, 13, 16, 8)
				btn.pressed.connect(func() -> void:
					gs.do_part_time_job(jid, u)
					_refresh_all()
					_flush_pending_level_ups()
				)
				row.add_child(btn)

		ModalMode.CALENDAR_BOUNTY:
			_set_modal_banner("")
			var wd: Dictionary = gs.get_weekday_info()
			var ts: Dictionary = gs.get_time_slot_info()
			var wi: Dictionary = gs.get_weather_info()
			var mi: Dictionary = gs.get_morale_info()
			_modal_title.text = "📋 晴空周历 · 都市行动日程与限时委托（%s）" % gs.get_time_string()

			# 1. Today's Active Environment & Squad Morale Card
			var env_card := PanelContainer.new()
			env_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, wd["accent"], 10, 1, 5, 14, 10))
			_modal_body.add_child(env_card)
			var ev := VBoxContainer.new()
			ev.add_theme_constant_override("separation", 6)
			env_card.add_child(ev)

			var er1 := HFlowContainer.new()
			er1.add_theme_constant_override("h_separation", 8)
			er1.add_theme_constant_override("v_separation", 4)
			ev.add_child(er1)
			er1.add_child(UITheme.make_badge("今日主题：%s · %s" % [str(wd["short"]), str(wd["title"])], wd["accent"], 12))
			er1.add_child(UITheme.make_badge("当前时段：%s %s（%s）" % [str(ts["icon"]), str(ts["name"]), str(ts["tag"])], ts["accent"], 12))
			er1.add_child(UITheme.make_badge("天气：%s %s" % [str(wi["icon"]), str(wi["name"])], wi["accent"], 12))
			er1.add_child(UITheme.make_badge("小队士气：%s (连轴 %d/3)" % [str(mi["label"]), gs.consecutive_work_slots], mi["color"], 12))

			ev.add_child(UITheme.make_label("▸ %s  |  %s  |  %s" % [str(wd["desc"]), str(wi["desc"]), str(mi["desc"])], 12, UITheme.TEXT_SECONDARY, true))

			# Action Strip: Club Tea Party + Sunday Free Picnic + Rest Until Tomorrow
			var act_row := HBoxContainer.new()
			act_row.add_theme_constant_override("separation", 10)
			ev.add_child(act_row)

			var tea_btn := Button.new()
			var tea_pct: int = int(ts.get("tea_dp_pct", 0))
			var tea_dp: int = int(round(30.0 * (1.0 + float(tea_pct) / 100.0)))
			tea_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tea_btn.text = "🍰 社团茶话会（耗1时段 · 士气→干劲十足 · 全员+%dDP/+20EXP/+25职EXP）" % tea_dp
			UITheme.style_button(tea_btn, UITheme.EMERALD, true, 12, 12, 8)
			var focus_u: UnitData = gs.roster[_selected_unit_idx] if not gs.roster.is_empty() else null
			tea_btn.pressed.connect(func() -> void:
				gs.host_club_tea_party(focus_u)
				_refresh_all()
				_flush_pending_level_ups()
			)
			act_row.add_child(tea_btn)

			if gs.can_do_sunday_picnic():
				var pic_btn := Button.new()
				pic_btn.text = "🌸 周日免费晴空野餐 (+20DP +便当)"
				UITheme.style_button(pic_btn, UITheme.CRIMSON, true, 12, 12, 8)
				pic_btn.pressed.connect(func() -> void:
					gs.do_sunday_picnic()
					_refresh_all()
				)
				act_row.add_child(pic_btn)

			var rest_btn := Button.new()
			rest_btn.text = "🛌 休整至次日清晨"
			UITheme.style_button(rest_btn, UITheme.CYAN, false, 12, 12, 8)
			rest_btn.pressed.connect(func() -> void:
				gs.rest_until_next_day()
				_refresh_all()
			)
			act_row.add_child(rest_btn)

			# 2. 7-Day Weekly Schedule Strip
			_modal_body.add_child(UITheme.make_section_header("晴空七日都市节律（提前规划每天的最优行动！）", UITheme.CYAN))
			var week_row := HBoxContainer.new()
			week_row.add_theme_constant_override("separation", 6)
			_modal_body.add_child(week_row)
			var cur_widx: int = int(wd["index"])
			for w_item in CalendarCatalog.WEEKDAYS:
				var is_today: bool = int(w_item["index"]) == cur_widx
				var wc := PanelContainer.new()
				wc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var wbg: Color = UITheme.soft_tint(w_item["accent"], 0.86) if is_today else UITheme.BG_CARD
				wc.add_theme_stylebox_override("panel", UITheme.make_panel(wbg, w_item["accent"] if is_today else UITheme.BORDER_SOFT, 8, 2 if is_today else 1, 0, 7, 6))
				week_row.add_child(wc)
				var wv := VBoxContainer.new()
				wv.add_theme_constant_override("separation", 2)
				wc.add_child(wv)
				wv.add_child(UITheme.make_label(("▸ " if is_today else "") + str(w_item["short"]), 12, w_item["accent"] if is_today else UITheme.TEXT_PRIMARY))
				wv.add_child(UITheme.make_label(str(w_item["title"]), 11, UITheme.TEXT_PRIMARY, true))
				wv.add_child(UITheme.make_label(str(w_item["desc"]), 10, UITheme.TEXT_SECONDARY, true))

			# 3. Active Timed Urban Bounties
			_modal_body.add_child(UITheme.make_section_header("限时都市委托板（逾期自动轮换新委托，绝不卡死存档）", UITheme.GOLD))
			for b in gs.active_bounties:
				var buid: String = str(b.get("uid", ""))
				var prog_v: int = int(b.get("progress", 0))
				var tgt_v: int = int(b.get("target", 1))
				var rem_days: int = maxi(0, int(b.get("deadline_day", gs.day)) - gs.day)
				var ready: bool = prog_v >= tgt_v
				var bc := PanelContainer.new()
				bc.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.soft_tint(UITheme.EMERALD, 0.90) if ready else UITheme.BG_CARD, UITheme.EMERALD if ready else UITheme.GOLD, 10, 2 if ready else 1, 4, 14, 10))
				_modal_body.add_child(bc)
				var br := HBoxContainer.new()
				br.add_theme_constant_override("separation", 12)
				bc.add_child(br)
				var blv := VBoxContainer.new()
				blv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				blv.add_theme_constant_override("separation", 4)
				br.add_child(blv)

				var bh := HFlowContainer.new()
				bh.add_theme_constant_override("h_separation", 6)
				blv.add_child(bh)
				bh.add_child(UITheme.make_label("📌 " + str(b.get("title", "")), 15, UITheme.TEXT_PRIMARY))
				bh.add_child(UITheme.make_badge("进度 %d / %d" % [prog_v, tgt_v], UITheme.EMERALD if ready else UITheme.CYAN, 11))
				bh.add_child(UITheme.make_badge("剩 %d 天截止" % rem_days, UITheme.CRIMSON if rem_days <= 1 else UITheme.GOLD, 11))

				blv.add_child(UITheme.make_label(str(b.get("desc", "")), 12, UITheme.TEXT_SECONDARY, true))
				var rew_it: ItemData = ItemCatalog.get_item(str(b.get("reward_item_id", "")))
				var rew_txt: String = "赏金：+%d 经费 · 全员各 +%d BP / +%d DP" % [int(b.get("reward_credits", 0)), int(b.get("reward_bp", 0)), int(b.get("reward_dp", 0))]
				if rew_it != null:
					rew_txt += " · 附赠【%s】" % rew_it.display_name
				blv.add_child(UITheme.make_label(rew_txt, 12, UITheme.GOLD.darkened(0.20), true))

				var cbtn := Button.new()
				cbtn.text = "✦ 领取赏金" if ready else "进行中 (%d/%d)" % [prog_v, tgt_v]
				cbtn.disabled = not ready
				UITheme.style_button(cbtn, UITheme.EMERALD if ready else UITheme.TEXT_MUTED, ready, 13, 14, 8)
				cbtn.pressed.connect(func() -> void:
					gs.claim_bounty(buid)
					_refresh_all()
				)
				br.add_child(cbtn)

		ModalMode.SUPPLY_SHOP:
			_set_modal_banner("res://assets/art/bg_armory.svg")
			_modal_title.text = "🛍 商店街百货与药房（活动经费：%d）" % gs.credits
			var shop_tabs := HBoxContainer.new()
			shop_tabs.add_theme_constant_override("separation", 8)
			_modal_body.add_child(shop_tabs)
			for st_def in [
				{"t": ShopTab.CONSUMABLES, "lbl": "便利店饮品与医药补给", "c": UITheme.EMERALD},
				{"t": ShopTab.WEAPONS, "lbl": "专业运动与职场器材", "c": UITheme.CYAN},
				{"t": ShopTab.ARMOR_ACC, "lbl": "日常服饰与随身配饰", "c": UITheme.VIOLET},
			]:
				var cap_t: int = int(st_def["t"])
				var sb := Button.new()
				sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sb.text = ("▸ " if _shop_tab == cap_t else "") + str(st_def["lbl"])
				UITheme.style_button(sb, st_def["c"], _shop_tab == cap_t, 13, 12, 8)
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
				var rcol: Color = UITheme.GOLD if it.rarity == ItemData.Rarity.UNIQUE else (UITheme.CYAN if it.rarity == ItemData.Rarity.RARE else Color(0.50, 0.62, 0.78))
				var card := PanelContainer.new()
				card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, rcol, 10, 1, 4, 12, 8))
				_modal_body.add_child(card)

				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 10)
				card.add_child(row)

				var lv := VBoxContainer.new()
				lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lv.add_theme_constant_override("separation", 3)
				row.add_child(lv)

				var hr := HBoxContainer.new()
				hr.add_theme_constant_override("separation", 6)
				lv.add_child(hr)
				hr.add_child(UITheme.make_badge(ItemCatalog.get_rarity_tag(it.rarity), rcol, 11))
				if it.item_type == ItemData.ItemType.WEAPON and it.required_job_key != "":
					var rj: JobData = JobCatalog.get_job(it.required_job_key)
					hr.add_child(UITheme.make_badge("职业：%s" % (rj.display_name if rj != null else it.required_job_key), rj.accent_color if rj != null else UITheme.CYAN, 11))
				elif it.item_type == ItemData.ItemType.ARMOR or it.item_type == ItemData.ItemType.ACCESSORY:
					hr.add_child(UITheme.make_badge(ItemData.gender_label(it.gender_req), UITheme.gender_color(it.gender_req), 11))
				hr.add_child(UITheme.make_label(it.display_name, 14, UITheme.TEXT_PRIMARY))
				if it.item_type == ItemData.ItemType.CONSUMABLE:
					hr.add_child(UITheme.make_badge("持有 %d" % gs.get_consumable_count(it.id), UITheme.EMERALD, 11))
				else:
					var cnt: int = gs.equipment_inventory.count(it.id)
					if cnt > 0:
						hr.add_child(UITheme.make_badge("储物柜 %d" % cnt, UITheme.GOLD, 11))
				lv.add_child(UITheme.make_label(it.description, 12, UITheme.TEXT_SECONDARY, true))

				var buy_btn := Button.new()
				buy_btn.text = "购买 · %d 经费" % it.price
				buy_btn.disabled = gs.credits < it.price
				UITheme.style_button(buy_btn, UITheme.GOLD, gs.credits >= it.price, 13, 12, 7)
				var cap_iid: String = it.id
				buy_btn.pressed.connect(func() -> void:
					gs.buy_item(cap_iid)
					_refresh_all()
				)
				row.add_child(buy_btn)

		ModalMode.DUNGEON_BRIEF:
			_set_modal_banner("")
			var d_def: Dictionary = DungeonCatalog.get_dungeon_def(_selected_dungeon_id)
			var is_done: bool = gs.completed_dungeon_ids.has(_selected_dungeon_id)
			var rec_lv: int = int(d_def.get("recommended_level", 1))
			var avg_lv: float = gs.get_squad_avg_level()
			var danger: Dictionary = DungeonCatalog.get_level_danger_info(rec_lv, avg_lv)
			var poi: Dictionary = DungeonCatalog.count_poi_tiles(d_def)

			_modal_title.text = "🗺 街区探索简报 — %s (%s)" % [str(d_def["title"]), str(d_def["difficulty"])]

			# Recommended Level + Status Strip
			var badge_row := HBoxContainer.new()
			badge_row.add_theme_constant_override("separation", 8)
			_modal_body.add_child(badge_row)
			badge_row.add_child(UITheme.make_badge("推荐等级 Lv.%d" % rec_lv, danger["color"], 13))
			badge_row.add_child(UITheme.make_badge("当前小队均级 Lv.%.1f · %s" % [avg_lv, str(danger["label"])], danger["color"], 13))
			badge_row.add_child(UITheme.make_badge("已首通 · 可重复逛街刷BP" if is_done else "待探索街区", UITheme.EMERALD if is_done else UITheme.CRIMSON, 12))

			var desc_card := PanelContainer.new()
			desc_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, UITheme.BORDER_SOFT, 10, 1, 4, 14, 12))
			_modal_body.add_child(desc_card)
			var dv := VBoxContainer.new()
			dv.add_theme_constant_override("separation", 8)
			desc_card.add_child(dv)
			dv.add_child(UITheme.make_label(str(d_def["description"]), 14, UITheme.TEXT_PRIMARY, true))
			dv.add_child(UITheme.make_label("街头对抗：%d 场（压轴头目：%s）  |  补给箱：%d  |  休息站：%d" % [
				d_def.get("encounters", {}).size(), str(d_def.get("boss_name", "")), d_def.get("chests", {}).size(), int(poi.get("R", 0))
			], 13, UITheme.CYAN.darkened(0.15)))
			dv.add_child(UITheme.make_label("沿途地点：社区钱汤 %d 处  |  街区奇遇 %d 处  |  8折流动摊 %d 位  |  导览屏 %d 台" % [
				int(poi.get("H", 0)), int(poi.get("?", 0)), int(poi.get("M", 0)), int(poi.get("T", 0))
			], 13, UITheme.TEXT_SECONDARY))
			dv.add_child(UITheme.make_label("个人 BP 产出：头目胜利全员各 +%d BP / 落败保底全员各 +%d BP（普通遭遇战另计全员各 +40~108 BP！）" % [
				int(d_def["victory_bp_preview"]), int(d_def["defeat_bp_preview"])
			], 13, UITheme.EMERALD.darkened(0.15), true))

			# Boss Drops Showcase
			_modal_body.add_child(UITheme.make_section_header("压轴头目必掉限定纪念装备", UITheme.GOLD))
			for did in d_def.get("boss_drop_ids", []):
				var dit: ItemData = ItemCatalog.get_item(str(did))
				if dit == null:
					continue
				var dc := PanelContainer.new()
				dc.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.soft_tint(UITheme.GOLD, 0.90), UITheme.GOLD, 8, 1, 4, 12, 8))
				_modal_body.add_child(dc)
				var dcv := VBoxContainer.new()
				dcv.add_theme_constant_override("separation", 3)
				dc.add_child(dcv)
				var d_head := HBoxContainer.new()
				d_head.add_theme_constant_override("separation", 6)
				dcv.add_child(d_head)
				d_head.add_child(UITheme.make_label("★ %s" % dit.display_name, 14, UITheme.GOLD.darkened(0.22)))
				if dit.item_type == ItemData.ItemType.WEAPON and dit.required_job_key != "":
					var drj: JobData = JobCatalog.get_job(dit.required_job_key)
					d_head.add_child(UITheme.make_badge("限职业：%s" % (drj.display_name if drj != null else dit.required_job_key), drj.accent_color if drj != null else UITheme.CYAN, 11))
				elif dit.item_type == ItemData.ItemType.ARMOR or dit.item_type == ItemData.ItemType.ACCESSORY:
					d_head.add_child(UITheme.make_badge(ItemData.gender_label(dit.gender_req), UITheme.gender_color(dit.gender_req), 11))
				dcv.add_child(UITheme.make_label(dit.description, 12, UITheme.TEXT_PRIMARY, true))

			var deploy_btn := Button.new()
			deploy_btn.text = "✦ 出发探索街区 (START EXPLORING)"
			deploy_btn.custom_minimum_size = Vector2(0, 50)
			UITheme.style_button(deploy_btn, UITheme.CRIMSON, true, 16, 20, 12)
			deploy_btn.pressed.connect(func() -> void:
				gs.start_dungeon(_selected_dungeon_id)
				gs.change_scene_fast("res://scenes/dungeon.tscn")
			)
			_modal_body.add_child(deploy_btn)


func _on_reset_pressed() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	gs.reset_to_defaults(true)
	_selected_unit_idx = 0
	_close_modal()
	_refresh_all()
