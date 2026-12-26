extends Control

enum RightTab {
	LOADOUT = 0,
	EQUIPMENT = 1,
}

var _unit_idx: int = 0
var _right_tab: int = RightTab.LOADOUT

var _nav_box: HBoxContainer
var _top_stats_box: HBoxContainer
var _notice_label: Label
var _roster_list: VBoxContainer
var _center_vbox: VBoxContainer
var _right_tabs_box: HBoxContainer
var _right_body: VBoxContainer


func _ready() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		_unit_idx = clampi(int(gs.selected_hub_unit_idx), 0, maxi(0, gs.roster.size() - 1))
		if int(gs.character_initial_tab) == RightTab.EQUIPMENT:
			_right_tab = RightTab.EQUIPMENT
			gs.character_initial_tab = RightTab.LOADOUT
	_build_ui()
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_go_hub()
		elif event.keycode == KEY_2:
			_go_class_hall()
		elif event.keycode == KEY_3:
			_go_shop()
		elif event.keycode == KEY_TAB:
			var gs: Node = get_node_or_null("/root/GameState")
			if gs != null and gs.roster.size() > 0:
				_unit_idx = (_unit_idx + 1) % gs.roster.size()
				gs.selected_hub_unit_idx = _unit_idx
				_refresh()


func _go_hub() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.selected_hub_unit_idx = _unit_idx
		gs.change_scene_fast("res://scenes/hub.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/hub.tscn")


func _go_class_hall() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.selected_hub_unit_idx = _unit_idx
		gs.change_scene_fast("res://scenes/class_hall.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/class_hall.tscn")


func _go_shop(tab: int = 0, job_filter: String = "") -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.selected_hub_unit_idx = _unit_idx
		gs.shop_initial_tab = tab
		gs.shop_filter_job_key = job_filter
		gs.change_scene_fast("res://scenes/armory_shop.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/armory_shop.tscn")


func _build_ui() -> void:
	UITheme.add_backdrop(self, "res://assets/art/bg_roster.svg", 0.18)

	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_vbox.offset_left = 18
	root_vbox.offset_right = -18
	root_vbox.offset_top = 14
	root_vbox.offset_bottom = -14
	root_vbox.add_theme_constant_override("separation", 10)
	add_child(root_vbox)

	# Top Bar with Unified Navigation
	var top_panel := PanelContainer.new()
	top_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, UITheme.BORDER_SOFT, 12, 1, 4, 14, 8))
	root_vbox.add_child(top_panel)

	var top_vbox := VBoxContainer.new()
	top_vbox.add_theme_constant_override("separation", 6)
	top_panel.add_child(top_vbox)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 12)
	top_vbox.add_child(top_row)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 0)
	top_row.add_child(title_box)

	title_box.add_child(UITheme.make_label("社团活动室 · 同伴档案与装扮", 18, UITheme.TEXT_PRIMARY))
	_notice_label = UITheme.make_label("", 12, UITheme.TEXT_SECONDARY)
	title_box.add_child(_notice_label)

	_top_stats_box = HBoxContainer.new()
	_top_stats_box.add_theme_constant_override("separation", 8)
	top_row.add_child(_top_stats_box)

	_nav_box = HBoxContainer.new()
	_nav_box.add_theme_constant_override("separation", 8)
	top_vbox.add_child(_nav_box)

	# Main 3-column split
	var main_hbox := HBoxContainer.new()
	main_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_hbox.add_theme_constant_override("separation", 12)
	root_vbox.add_child(main_hbox)

	# Left column: Roster selector
	var left_panel := PanelContainer.new()
	left_panel.custom_minimum_size = Vector2(236, 0)
	left_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_PANEL, Color(0.24, 0.44, 0.72, 0.75), 8, 1, 0, 10, 10))
	main_hbox.add_child(left_panel)

	var left_outer := VBoxContainer.new()
	left_outer.add_theme_constant_override("separation", 8)
	left_panel.add_child(left_outer)
	left_outer.add_child(UITheme.make_section_header("出战干员 [TAB]", UITheme.CYAN))

	_roster_list = VBoxContainer.new()
	_roster_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_roster_list.add_theme_constant_override("separation", 8)
	left_outer.add_child(_roster_list)

	# Center column: Portrait + Stats + Growth Rates
	var center_panel := PanelContainer.new()
	center_panel.custom_minimum_size = Vector2(468, 0)
	center_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_PANEL, Color(0.26, 0.56, 0.88, 0.85), 8, 1, 0, 12, 10))
	main_hbox.add_child(center_panel)

	var center_scroll := ScrollContainer.new()
	center_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	center_panel.add_child(center_scroll)

	_center_vbox = VBoxContainer.new()
	_center_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_center_vbox.add_theme_constant_override("separation", 10)
	center_scroll.add_child(_center_vbox)

	# Right column: Loadout / Equipment
	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_PANEL, Color(0.24, 0.48, 0.78, 0.80), 8, 1, 0, 14, 12))
	main_hbox.add_child(right_panel)

	var right_outer := VBoxContainer.new()
	right_outer.add_theme_constant_override("separation", 10)
	right_panel.add_child(right_outer)

	_right_tabs_box = HBoxContainer.new()
	_right_tabs_box.add_theme_constant_override("separation", 8)
	right_outer.add_child(_right_tabs_box)

	var right_scroll := ScrollContainer.new()
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_outer.add_child(right_scroll)

	var right_margin := MarginContainer.new()
	right_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_margin.add_theme_constant_override("margin_right", 10)
	right_scroll.add_child(right_margin)

	_right_body = VBoxContainer.new()
	_right_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_body.add_theme_constant_override("separation", 8)
	right_margin.add_child(_right_body)


func _clear(node: Node) -> void:
	for c in node.get_children():
		c.queue_free()


func _refresh() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null or gs.roster.is_empty():
		return
	_unit_idx = clampi(_unit_idx, 0, gs.roster.size() - 1)
	var u: UnitData = gs.roster[_unit_idx]

	_notice_label.text = gs.last_notice

	_clear(_top_stats_box)
	_top_stats_box.add_child(UITheme.make_badge("经费 %d" % gs.credits, UITheme.GOLD, 13))
	_top_stats_box.add_child(UITheme.make_badge("%s DP: %d" % [u.unit_name, u.dp], UITheme.CYAN, 13))
	_top_stats_box.add_child(UITheme.make_badge("%s BP: %d" % [u.unit_name, u.bp], UITheme.EMERALD, 13))

	_clear(_nav_box)
	UITheme.add_town_nav_buttons(_nav_box, "character", gs, _unit_idx)

	_build_roster_list(gs)
	_build_center_profile(u)
	_build_right_panel(gs, u)


func _build_roster_list(gs: Node) -> void:
	_clear(_roster_list)
	for i in range(gs.roster.size()):
		var u: UnitData = gs.roster[i]
		var is_sel: bool = (i == _unit_idx)
		var prof: Dictionary = JobCatalog.get_character_profile(u.id)
		var accent: Color = prof.get("accent_color", UITheme.CYAN)
		var jd: JobData = JobCatalog.get_job(u.job_key)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 92)
		var bg_col: Color = UITheme.BG_CARD_SELECTED if is_sel else UITheme.BG_CARD
		var border_col: Color = accent if is_sel else Color(0.24, 0.34, 0.48, 0.65)
		btn.add_theme_stylebox_override("normal", UITheme.make_panel(bg_col, border_col, 8, 2 if is_sel else 1, 4 if is_sel else 0, 8, 8))
		btn.add_theme_stylebox_override("hover", UITheme.make_panel(UITheme.BG_CARD_HOVER, accent, 8, 2, 4, 8, 8))
		btn.add_theme_stylebox_override("pressed", UITheme.make_panel(UITheme.BG_CARD_SELECTED, accent, 8, 2, 4, 8, 8))
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var cap_i: int = i
		btn.pressed.connect(func() -> void:
			_unit_idx = cap_i
			gs.selected_hub_unit_idx = cap_i
			_refresh()
		)

		var row := HBoxContainer.new()
		row.set_anchors_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 10
		row.offset_right = -8
		row.offset_top = 8
		row.offset_bottom = -8
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 10)
		btn.add_child(row)

		row.add_child(UITheme.make_framed_icon(u.portrait_path, Vector2(64, 64), accent if is_sel else Color(0.32, 0.46, 0.64), 8))

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_theme_constant_override("separation", 3)
		row.add_child(info)

		var top_l := HBoxContainer.new()
		top_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_l.add_theme_constant_override("separation", 6)
		info.add_child(top_l)
		var name_l := UITheme.make_label("%s %s" % [u.unit_name, u.get_gender_symbol()], 16, UITheme.TEXT_PRIMARY)
		name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_l.add_child(name_l)
		var lv_l := UITheme.make_label("Lv.%d" % u.level, 13, accent)
		lv_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_l.add_child(lv_l)

		var job_l := UITheme.make_label("%s (JLv.%d)" % [jd.display_name if jd != null else u.job_name, u.get_job_level(u.job_key)], 12, UITheme.TEXT_SECONDARY)
		job_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(job_l)

		var res_l := UITheme.make_label("DP %d  ·  BP %d" % [u.dp, u.bp], 12, UITheme.EMERALD)
		res_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(res_l)

		_roster_list.add_child(btn)


func _build_center_profile(u: UnitData) -> void:
	_clear(_center_vbox)
	var prof: Dictionary = JobCatalog.get_character_profile(u.id)
	var accent: Color = prof.get("accent_color", UITheme.CYAN)
	var jd: JobData = JobCatalog.get_job(u.job_key)
	var aff: Dictionary = JobCatalog.get_character_job_affinity(u.id, u.job_key)

	# Portrait + Identity Banner
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	_center_vbox.add_child(head)

	head.add_child(UITheme.make_framed_icon(u.portrait_path, Vector2(114, 114), accent, 10))

	var id_box := VBoxContainer.new()
	id_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	id_box.add_theme_constant_override("separation", 5)
	head.add_child(id_box)

	var code_row := HBoxContainer.new()
	code_row.add_theme_constant_override("separation", 6)
	id_box.add_child(code_row)
	code_row.add_child(UITheme.make_badge(str(prof.get("codename", "AGENT")), accent, 11))
	code_row.add_child(UITheme.make_badge("%s %s" % [u.get_gender_symbol(), u.get_gender_label()], UITheme.gender_color(u.gender), 11))
	code_row.add_child(UITheme.make_badge(str(prof.get("title", "")), Color(0.55, 0.72, 0.90), 11))

	id_box.add_child(UITheme.make_label(u.unit_name, 24, UITheme.TEXT_PRIMARY))

	var job_row := HBoxContainer.new()
	job_row.add_theme_constant_override("separation", 8)
	id_box.add_child(job_row)
	if jd != null and jd.icon_path != "":
		job_row.add_child(UITheme.make_framed_icon(jd.icon_path, Vector2(30, 30), jd.accent_color, 8))
	var j_lbl := UITheme.make_label(u.get_job_display_title(), 14, jd.accent_color.darkened(0.20) if jd != null else UITheme.CYAN)
	j_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	job_row.add_child(j_lbl)

	# Dual EXP Bars
	var exp_row := HBoxContainer.new()
	exp_row.add_theme_constant_override("separation", 8)
	id_box.add_child(exp_row)
	exp_row.add_child(UITheme.make_label("Lv.%d" % u.level, 13, UITheme.GOLD))
	exp_row.add_child(UITheme.make_progress_bar(u.exp, UnitData.EXP_PER_LEVEL, UITheme.GOLD, 8))
	exp_row.add_child(UITheme.make_label("%d/%d" % [u.exp, UnitData.EXP_PER_LEVEL], 11, UITheme.TEXT_MUTED))

	var jexp_row := HBoxContainer.new()
	jexp_row.add_theme_constant_override("separation", 8)
	id_box.add_child(jexp_row)
	var cur_jlv: int = u.get_job_level(u.job_key)
	var cur_jexp: int = u.get_job_exp(u.job_key)
	var jneed: int = u.get_job_exp_needed()
	jexp_row.add_child(UITheme.make_label("JLv.%d/%d" % [cur_jlv, JobData.MAX_JOB_LEVEL], 13, UITheme.GOLD if cur_jlv >= JobData.MAX_JOB_LEVEL else UITheme.CYAN))
	jexp_row.add_child(UITheme.make_progress_bar(cur_jexp if cur_jlv < JobData.MAX_JOB_LEVEL else 1, maxi(1, jneed), UITheme.GOLD if cur_jlv >= JobData.MAX_JOB_LEVEL else UITheme.CYAN, 8))
	jexp_row.add_child(UITheme.make_label("MAX" if cur_jlv >= JobData.MAX_JOB_LEVEL else "%d/%d" % [cur_jexp, jneed], 11, UITheme.TEXT_MUTED))

	# Personal Trait & Generic Job Flavor Box
	var trait_card := PanelContainer.new()
	trait_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.soft_tint(accent, 0.92), accent, 10, 1, 4, 12, 8))
	_center_vbox.add_child(trait_card)
	var trait_v := VBoxContainer.new()
	trait_v.add_theme_constant_override("separation", 4)
	trait_card.add_child(trait_v)
	trait_v.add_child(UITheme.make_label("★ 角色天赋 · %s" % str(prof.get("trait_name", "")), 13, accent.darkened(0.22)))
	trait_v.add_child(UITheme.make_label(str(prof.get("trait_desc", "")), 12, UITheme.TEXT_SECONDARY, true))
	if jd != null and not jd.is_exclusive:
		trait_v.add_child(UITheme.make_label("◆ 当前通用职业特化【%s】：%s" % [str(aff.get("variant_title", "")), str(aff.get("flavor_desc", ""))], 12, UITheme.GOLD.darkened(0.22), true))

	# Combat Stats Bars
	_center_vbox.add_child(UITheme.make_section_header("综合战力属性", UITheme.CYAN, "MOV %d · RNG %d-%d" % [u.get_eff_move_range(), u.get_eff_min_range(), u.get_eff_max_range()]))
	var stat_card := PanelContainer.new()
	stat_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, Color(0.20, 0.34, 0.52, 0.70), 6, 1, 0, 12, 10))
	_center_vbox.add_child(stat_card)
	var stat_v := VBoxContainer.new()
	stat_v.add_theme_constant_override("separation", 6)
	stat_card.add_child(stat_v)

	stat_v.add_child(UITheme.make_stat_row("HP 生命", "%d" % u.get_eff_max_hp(), clampf(float(u.get_eff_max_hp()) / 60.0, 0.05, 1.0), UITheme.EMERALD))
	stat_v.add_child(UITheme.make_stat_row("MP 灵能", "%d" % u.get_eff_max_mp(), clampf(float(u.get_eff_max_mp()) / 40.0, 0.05, 1.0), UITheme.CYAN))
	stat_v.add_child(UITheme.make_stat_row("ATK 攻击", "%d" % u.get_eff_atk(), clampf(float(u.get_eff_atk()) / 28.0, 0.05, 1.0), UITheme.CRIMSON))
	stat_v.add_child(UITheme.make_stat_row("DEF 防御", "%d" % u.get_eff_def(), clampf(float(u.get_eff_def()) / 20.0, 0.05, 1.0), Color(0.38, 0.68, 1.0)))
	stat_v.add_child(UITheme.make_stat_row("SPD 速度", "%d" % u.get_eff_spd(), clampf(float(u.get_eff_spd()) / 24.0, 0.05, 1.0), UITheme.GOLD))
	stat_v.add_child(UITheme.make_stat_row("SKL 技巧", "%d" % u.get_eff_skl(), clampf(float(u.get_eff_skl()) / 26.0, 0.05, 1.0), UITheme.VIOLET))

	var sub_pills := HBoxContainer.new()
	sub_pills.add_theme_constant_override("separation", 6)
	stat_v.add_child(sub_pills)
	sub_pills.add_child(UITheme.make_badge("命中修正 +%d%%" % u.get_item_hit_bonus(), UITheme.CYAN, 11))
	sub_pills.add_child(UITheme.make_badge("暴击修正 +%d%%" % u.get_item_crit_bonus(), UITheme.AMBER, 11))
	sub_pills.add_child(UITheme.make_badge("回避修正 +%d%%" % u.get_item_avo_bonus(), UITheme.EMERALD, 11))

	# Growth Rates Section (Personal + Job + Character-Job Affinity)
	_center_vbox.add_child(UITheme.make_section_header("升级属性成长率 (角色体质 + 当前职业)", UITheme.GOLD))
	var g_card := PanelContainer.new()
	g_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, Color(0.55, 0.45, 0.22, 0.65), 6, 1, 0, 12, 10))
	_center_vbox.add_child(g_card)
	var g_grid := GridContainer.new()
	g_grid.columns = 2
	g_grid.add_theme_constant_override("h_separation", 14)
	g_grid.add_theme_constant_override("v_separation", 6)
	g_card.add_child(g_grid)

	var eff_rates: Dictionary = u.get_effective_growth_rates()
	var base_rates: Dictionary = prof.get("base_growth_rates", {})
	var g_defs: Array[Dictionary] = [
		{"k": "hp", "n": "HP", "c": UITheme.EMERALD},
		{"k": "mp", "n": "MP", "c": UITheme.CYAN},
		{"k": "atk", "n": "ATK", "c": UITheme.CRIMSON},
		{"k": "def", "n": "DEF", "c": Color(0.38, 0.68, 1.0)},
		{"k": "spd", "n": "SPD", "c": UITheme.GOLD},
		{"k": "skl", "n": "SKL", "c": UITheme.VIOLET},
	]
	for gd in g_defs:
		var k: String = str(gd["k"])
		var tot_r: int = int(eff_rates.get(k, 60))
		var base_r: int = int(base_rates.get(k, 60))
		var diff_r: int = tot_r - base_r
		var d_txt: String = ""
		var d_col: Color = UITheme.EMERALD
		if diff_r > 0:
			d_txt = "(+%d%%)" % diff_r
		elif diff_r < 0:
			d_txt = "(%d%%)" % diff_r
			d_col = UITheme.CRIMSON
		var r_row := UITheme.make_stat_row(str(gd["n"]), "%d%%" % tot_r, clampf(float(tot_r) / 130.0, 0.1, 1.0), gd["c"], d_txt, d_col, 28, 36, 40)
		r_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g_grid.add_child(r_row)


func _build_right_panel(gs: Node, u: UnitData) -> void:
	_clear(_right_tabs_box)
	var tab_defs: Array[Dictionary] = [
		{"t": RightTab.LOADOUT, "lbl": "技能与特质装配 (跨职业继承)", "c": UITheme.CYAN},
		{"t": RightTab.EQUIPMENT, "lbl": "武器 · 防具 · 饰品整备", "c": UITheme.VIOLET},
	]
	for td in tab_defs:
		var t_val: int = int(td["t"])
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.text = ("▸ " if _right_tab == t_val else "") + str(td["lbl"])
		UITheme.style_button(b, td["c"], _right_tab == t_val, 14, 14, 8)
		b.pressed.connect(func() -> void:
			_right_tab = t_val
			_refresh()
		)
		_right_tabs_box.add_child(b)

	_clear(_right_body)
	if _right_tab == RightTab.LOADOUT:
		_build_loadout_tab(gs, u)
	else:
		_build_equipment_tab(gs, u)


func _build_loadout_tab(gs: Node, u: UnitData) -> void:
	# High-DP Slot Expansion strip
	var exp_row := HBoxContainer.new()
	exp_row.add_theme_constant_override("separation", 10)
	_right_body.add_child(exp_row)

	var sk_cost: int = u.get_slot_expand_dp_cost(true)
	var sk_btn := Button.new()
	sk_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sk_btn.text = "扩容主动技能栏 (%d/%d) · %s" % [u.max_skill_slots, UnitData.MAX_SLOT_CAP, ("%d DP" % sk_cost) if sk_cost > 0 else "已满"]
	sk_btn.disabled = sk_cost <= 0 or u.dp < sk_cost
	UITheme.style_button(sk_btn, UITheme.CYAN, false, 13, 12, 7)
	sk_btn.pressed.connect(func() -> void:
		gs.expand_unit_slots(u, true)
		_refresh()
	)
	exp_row.add_child(sk_btn)

	var m_cost: int = u.get_slot_expand_dp_cost(false)
	var m_btn := Button.new()
	m_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_btn.text = "扩容被动特质栏 (%d/%d) · %s" % [u.max_mastery_slots, UnitData.MAX_SLOT_CAP, ("%d DP" % m_cost) if m_cost > 0 else "已满"]
	m_btn.disabled = m_cost <= 0 or u.dp < m_cost
	UITheme.style_button(m_btn, UITheme.EMERALD, false, 13, 12, 7)
	m_btn.pressed.connect(func() -> void:
		gs.expand_unit_slots(u, false)
		_refresh()
	)
	exp_row.add_child(m_btn)

	# Active Skills
	_right_body.add_child(UITheme.make_section_header("已学会主动技能（可跨职业自由装配）", UITheme.CYAN, "已装备 %d / %d" % [u.equipped_skill_ids.size(), u.max_skill_slots]))
	for sid in u.learned_skill_ids:
		var sk: SkillData = SkillCatalog.get_skill(sid)
		if sk == null:
			continue
		var is_eq: bool = u.equipped_skill_ids.has(sid)
		var origin_job: JobData = JobCatalog.get_job(sk.job_key)
		var card := PanelContainer.new()
		var card_col: Color = UITheme.BG_CARD_SELECTED if is_eq else UITheme.BG_CARD
		var b_col: Color = UITheme.CYAN if is_eq else Color(0.24, 0.34, 0.48, 0.65)
		card.add_theme_stylebox_override("panel", UITheme.make_panel(card_col, b_col, 6, 1, 4 if is_eq else 0, 12, 8))
		_right_body.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var left_v := VBoxContainer.new()
		left_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left_v.add_theme_constant_override("separation", 3)
		row.add_child(left_v)

		var head_r := HBoxContainer.new()
		head_r.add_theme_constant_override("separation", 6)
		left_v.add_child(head_r)
		head_r.add_child(UITheme.make_label(("★ " if is_eq else "○ ") + sk.display_name, 14, UITheme.TEXT_PRIMARY))
		head_r.add_child(UITheme.make_badge("%d MP" % sk.mp_cost, UITheme.CYAN, 11))
		head_r.add_child(UITheme.make_badge("射程 %d-%d" % [sk.min_range, sk.max_range], Color(0.55, 0.72, 0.90), 11))
		if sk.aoe_radius > 0:
			head_r.add_child(UITheme.make_badge("AOE 半径%d" % sk.aoe_radius, UITheme.AMBER, 11))
		if origin_job != null:
			head_r.add_child(UITheme.make_badge(origin_job.display_name, origin_job.accent_color, 11))

		left_v.add_child(UITheme.make_label(sk.description, 12, UITheme.TEXT_SECONDARY, true))

		var eq_btn := Button.new()
		eq_btn.text = "卸下" if is_eq else "装配"
		eq_btn.custom_minimum_size = Vector2(72, 34)
		eq_btn.disabled = (not is_eq) and u.equipped_skill_ids.size() >= u.max_skill_slots
		UITheme.style_button(eq_btn, UITheme.CRIMSON if is_eq else UITheme.CYAN, not is_eq, 13, 10, 6)
		var cap_sid: String = sid
		eq_btn.pressed.connect(func() -> void:
			if is_eq:
				gs.unequip_skill(u, cap_sid)
			else:
				gs.equip_skill(u, cap_sid)
			_refresh()
		)
		row.add_child(eq_btn)

	# Passive Masteries + Troubleshooter Synergy Set Showcase!
	var active_syns: Array[Dictionary] = u.get_active_synergies()
	var tag_counts: Dictionary = SynergyCatalog.count_tags(u.get_all_active_masteries())
	_right_body.add_child(UITheme.make_section_header(
		"✦ 特质共鸣套装（Troubleshooter 风格跨职构筑）",
		UITheme.GOLD,
		"已激活 %d 套" % active_syns.size()
	))
	var syn_card := PanelContainer.new()
	syn_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.soft_tint(UITheme.GOLD, 0.91), UITheme.GOLD if not active_syns.is_empty() else UITheme.BORDER_SOFT, 8, 1, 4, 12, 8))
	_right_body.add_child(syn_card)
	var syn_v := VBoxContainer.new()
	syn_v.add_theme_constant_override("separation", 5)
	syn_card.add_child(syn_v)
	if not tag_counts.is_empty():
		var tflow := HFlowContainer.new()
		tflow.add_theme_constant_override("h_separation", 6)
		tflow.add_theme_constant_override("v_separation", 4)
		syn_v.add_child(tflow)
		tflow.add_child(UITheme.make_label("当前特质标签：", 11, UITheme.TEXT_SECONDARY))
		for tk in tag_counts.keys():
			var cnt: int = int(tag_counts[tk])
			tflow.add_child(UITheme.make_badge("%s ×%d" % [SynergyCatalog.get_tag_label(str(tk)), cnt], SynergyCatalog.get_tag_color(str(tk)), 10))
	if active_syns.is_empty():
		syn_v.add_child(UITheme.make_label("装配 2 个相同标签特质（如壁垒×2）或黄金跨职双系组合（壁垒+斗志 / 疾风+精准 / 医护+声望 / 数码+爆破）即可自动激活免费套装共鸣！", 11, UITheme.TEXT_SECONDARY, true))
	else:
		for syn in active_syns:
			var sc_row := HBoxContainer.new()
			sc_row.add_theme_constant_override("separation", 8)
			syn_v.add_child(sc_row)
			var s_badge := UITheme.make_badge(str(syn["name"]) + " · " + str(syn["req_text"]), syn["accent"], 11)
			s_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			sc_row.add_child(s_badge)
			var s_desc := UITheme.make_label(str(syn["desc"]), 11, UITheme.TEXT_PRIMARY, true)
			s_desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			s_desc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			sc_row.add_child(s_desc)

	_right_body.add_child(UITheme.make_section_header("已学会被动特质", UITheme.EMERALD, "已装配 %d / %d" % [u.masteries.size(), u.max_mastery_slots]))
	var eq_m_ids: Array[String] = []
	for m in u.masteries:
		eq_m_ids.append(m.id)

	for mid in u.learned_mastery_ids:
		var m: MasteryData = MasteryCatalog.get_mastery(mid)
		if m == null:
			continue
		var is_eq: bool = eq_m_ids.has(mid)
		var origin_job: JobData = JobCatalog.get_job(m.job_key)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD_SELECTED if is_eq else UITheme.BG_CARD, UITheme.EMERALD if is_eq else Color(0.24, 0.34, 0.48, 0.65), 6, 1, 4 if is_eq else 0, 12, 8))
		_right_body.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var left_v := VBoxContainer.new()
		left_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left_v.add_theme_constant_override("separation", 3)
		row.add_child(left_v)

		var head_r := HFlowContainer.new()
		head_r.add_theme_constant_override("h_separation", 5)
		head_r.add_theme_constant_override("v_separation", 3)
		left_v.add_child(head_r)
		head_r.add_child(UITheme.make_label(("★ " if is_eq else "○ ") + m.display_name, 14, UITheme.TEXT_PRIMARY))
		if origin_job != null:
			head_r.add_child(UITheme.make_badge(origin_job.display_name, origin_job.accent_color, 11))
		for tg in m.tags:
			head_r.add_child(UITheme.make_badge(SynergyCatalog.get_tag_label(tg), SynergyCatalog.get_tag_color(tg), 10))
		left_v.add_child(UITheme.make_label(m.description, 12, UITheme.TEXT_SECONDARY, true))

		var eq_btn := Button.new()
		eq_btn.text = "卸下" if is_eq else "装配"
		eq_btn.custom_minimum_size = Vector2(72, 34)
		eq_btn.disabled = (not is_eq) and u.masteries.size() >= u.max_mastery_slots
		UITheme.style_button(eq_btn, UITheme.CRIMSON if is_eq else UITheme.EMERALD, not is_eq, 13, 10, 6)
		var cap_mid: String = mid
		eq_btn.pressed.connect(func() -> void:
			if is_eq:
				gs.unequip_mastery(u, cap_mid)
			else:
				gs.equip_mastery(u, cap_mid)
			_refresh()
		)
		row.add_child(eq_btn)

	var cta_btn := Button.new()
	cta_btn.text = "✦ 想学习更多都市职业技能与心得？前往【市民职业沙龙】查看技能路线图 →"
	UITheme.style_button(cta_btn, UITheme.CRIMSON, false, 13, 14, 10)
	cta_btn.pressed.connect(_go_class_hall)
	_right_body.add_child(cta_btn)


func _rarity_color(rarity: int) -> Color:
	match rarity:
		ItemData.Rarity.RARE:
			return UITheme.CYAN
		ItemData.Rarity.UNIQUE:
			return UITheme.GOLD
	return Color(0.58, 0.68, 0.80)


func _build_equipment_tab(gs: Node, u: UnitData) -> void:
	var jd: JobData = JobCatalog.get_job(u.job_key)
	var job_lbl: String = jd.display_name if jd != null else u.job_name
	var w_style: String = JobCatalog.get_job_weapon_style(u.job_key)
	_right_body.add_child(UITheme.make_section_header(
		"当前已穿戴装备",
		UITheme.VIOLET,
		"武器限【%s · %s】 | 服饰配饰：%s/通用" % [job_lbl, w_style, u.get_gender_symbol() + u.get_gender_label()]
	))

	# Quick Shop Navigation Strip (1-click jump with pre-filtered job or gender!)
	var q_row := HBoxContainer.new()
	q_row.add_theme_constant_override("separation", 8)
	_right_body.add_child(q_row)

	var shop_w_btn := Button.new()
	shop_w_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_w_btn.text = "🛍 选购【%s】专属武器 →" % w_style
	UITheme.style_button(shop_w_btn, jd.accent_color if jd != null else UITheme.CYAN, true, 12, 12, 7)
	shop_w_btn.pressed.connect(func() -> void: _go_shop(0, JobCatalog.get_weapon_family_for_job(u.job_key)))
	q_row.add_child(shop_w_btn)

	var shop_g_btn := Button.new()
	shop_g_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_g_btn.text = "🧥 选购%s服饰与配饰 →" % u.get_gender_symbol()
	UITheme.style_button(shop_g_btn, UITheme.gender_color(u.gender), false, 12, 12, 7)
	shop_g_btn.pressed.connect(func() -> void: _go_shop(1, ""))
	q_row.add_child(shop_g_btn)

	var slots: Array[Dictionary] = [
		{"type": ItemData.ItemType.WEAPON, "label": "职业武器", "id": u.weapon_id},
		{"type": ItemData.ItemType.ARMOR, "label": "服饰槽位", "id": u.armor_id},
		{"type": ItemData.ItemType.ACCESSORY, "label": "配饰槽位", "id": u.accessory_id},
	]
	for sl in slots:
		var iid: String = str(sl["id"])
		var it: ItemData = ItemCatalog.get_item(iid) if iid != "" else null
		var col: Color = _rarity_color(it.rarity) if it != null else Color(0.28, 0.36, 0.48)

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, col, 6, 1, 4, 12, 8))
		_right_body.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var lv := VBoxContainer.new()
		lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lv.add_theme_constant_override("separation", 3)
		row.add_child(lv)

		var hr := HFlowContainer.new()
		hr.add_theme_constant_override("h_separation", 6)
		hr.add_theme_constant_override("v_separation", 3)
		lv.add_child(hr)
		hr.add_child(UITheme.make_badge(str(sl["label"]), col, 11))
		if it != null:
			hr.add_child(UITheme.make_badge(ItemData.tier_label(it.gear_tier), UITheme.tier_color(it.gear_tier), 11))
			hr.add_child(UITheme.make_badge(ItemCatalog.get_rarity_tag(it.rarity), col, 11))
			if it.item_type == ItemData.ItemType.WEAPON and it.required_job_key != "":
				var rj: JobData = JobCatalog.get_job(it.required_job_key)
				hr.add_child(UITheme.make_badge("职业：%s" % (rj.display_name if rj != null else it.required_job_key), rj.accent_color if rj != null else UITheme.CYAN, 11))
			elif it.item_type == ItemData.ItemType.ARMOR or it.item_type == ItemData.ItemType.ACCESSORY:
				hr.add_child(UITheme.make_badge(ItemData.gender_label(it.gender_req), UITheme.gender_color(it.gender_req), 11))
			hr.add_child(UITheme.make_label(it.display_name, 14, UITheme.TEXT_PRIMARY))
			lv.add_child(UITheme.make_label(ItemCatalog.format_item_stats_brief(it), 12, UITheme.TEXT_SECONDARY, true))
		else:
			hr.add_child(UITheme.make_label("（未装备）", 14, UITheme.TEXT_MUTED))

		if it != null:
			var un_btn := Button.new()
			un_btn.text = "卸下"
			UITheme.style_button(un_btn, UITheme.CRIMSON, false, 13, 12, 6)
			var cap_t: int = int(sl["type"])
			un_btn.pressed.connect(func() -> void:
				gs.unequip_item(u, cap_t)
				_refresh()
			)
			row.add_child(un_btn)

	_right_body.add_child(UITheme.make_section_header("小队装备仓库（自动按 ↑ 提升排序）", UITheme.GOLD, "库存 %d 件" % gs.equipment_inventory.size()))
	if gs.equipment_inventory.is_empty():
		var empty_c := PanelContainer.new()
		empty_c.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, Color(0.24, 0.32, 0.44, 0.55), 6, 1, 0, 14, 12))
		empty_c.add_child(UITheme.make_label("仓库暂无闲置装备。点击上方前往【商店街装备百货】购买，或开启迷宫宝箱与击败头目获取传世限定装备！", 13, UITheme.TEXT_MUTED, true))
		_right_body.add_child(empty_c)
		return

	var seen_counts: Dictionary = {}
	for eq_id in gs.equipment_inventory:
		seen_counts[eq_id] = int(seen_counts.get(eq_id, 0)) + 1

	# Sort warehouse: equippable items first, then higher net_score upgrades first!
	var sorted_ids: Array[String] = []
	for k in seen_counts.keys():
		sorted_ids.append(str(k))
	sorted_ids.sort_custom(func(a_id: String, b_id: String) -> bool:
		var a_it: ItemData = ItemCatalog.get_item(a_id)
		var b_it: ItemData = ItemCatalog.get_item(b_id)
		var a_cmp: Dictionary = ItemCatalog.compare_equip_for_unit(u, a_it)
		var b_cmp: Dictionary = ItemCatalog.compare_equip_for_unit(u, b_it)
		var a_ok: int = 1 if bool(a_cmp["can_equip"]) else 0
		var b_ok: int = 1 if bool(b_cmp["can_equip"]) else 0
		if a_ok != b_ok:
			return a_ok > b_ok
		var a_net: int = int(a_cmp["net_score"])
		var b_net: int = int(b_cmp["net_score"])
		if a_net != b_net:
			return a_net > b_net
		return (a_it.gear_tier if a_it != null else 0) > (b_it.gear_tier if b_it != null else 0)
	)

	for eq_id in sorted_ids:
		var it: ItemData = ItemCatalog.get_item(eq_id)
		if it == null:
			continue
		var cmp: Dictionary = ItemCatalog.compare_equip_for_unit(u, it)
		var can_eq: bool = bool(cmp["can_equip"])
		var col: Color = _rarity_color(it.rarity)

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, col if can_eq else Color(0.25, 0.28, 0.35, 0.55), 6, 1, 3, 12, 8))
		_right_body.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var lv := VBoxContainer.new()
		lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lv.add_theme_constant_override("separation", 4)
		row.add_child(lv)

		var hr := HFlowContainer.new()
		hr.add_theme_constant_override("h_separation", 6)
		hr.add_theme_constant_override("v_separation", 3)
		lv.add_child(hr)
		hr.add_child(UITheme.make_badge(ItemData.tier_label(it.gear_tier), UITheme.tier_color(it.gear_tier), 11))
		hr.add_child(UITheme.make_badge(ItemCatalog.get_rarity_tag(it.rarity), col, 11))
		if it.item_type == ItemData.ItemType.WEAPON and it.required_job_key != "":
			var rj: JobData = JobCatalog.get_job(it.required_job_key)
			hr.add_child(UITheme.make_badge("职业：%s" % (rj.display_name if rj != null else it.required_job_key), UITheme.CYAN if can_eq else UITheme.CRIMSON, 11))
		elif it.item_type == ItemData.ItemType.ARMOR or it.item_type == ItemData.ItemType.ACCESSORY:
			hr.add_child(UITheme.make_badge(ItemData.gender_label(it.gender_req), UITheme.gender_color(it.gender_req) if can_eq else UITheme.CRIMSON, 11))
		hr.add_child(UITheme.make_label("%s  x%d" % [it.display_name, int(seen_counts[eq_id])], 14, UITheme.TEXT_PRIMARY if can_eq else UITheme.TEXT_MUTED))
		if can_eq:
			var arr_txt: String = "同款" if bool(cmp["is_same_item"]) else str(cmp["arrow"])
			hr.add_child(UITheme.make_badge(arr_txt, UITheme.trend_color(str(cmp["trend"])), 11))

		lv.add_child(UITheme.make_label(ItemCatalog.format_item_stats_brief(it), 12, UITheme.TEXT_SECONDARY, true))
		if can_eq and not bool(cmp["is_same_item"]):
			var pills: Array = cmp.get("summary_pills", [])
			if not pills.is_empty():
				lv.add_child(UITheme.make_delta_pills_row(pills, 7))

		var eq_btn := Button.new()
		if can_eq:
			var arr_s: String = str(cmp["arrow"])
			eq_btn.text = "装备 %s" % arr_s if arr_s != "=" else "装备"
			eq_btn.disabled = false
			var btn_col: Color = UITheme.EMERALD if str(cmp["trend"]) in ["up", "mixed_up"] else col
			UITheme.style_button(eq_btn, btn_col, true, 12, 12, 6)
		else:
			eq_btn.text = str(cmp["reason"])
			eq_btn.disabled = true
			UITheme.style_button(eq_btn, UITheme.TEXT_MUTED, false, 11, 10, 6)
		var cap_id: String = it.id
		eq_btn.pressed.connect(func() -> void:
			gs.equip_item(u, cap_id)
			_refresh()
		)
		row.add_child(eq_btn)
