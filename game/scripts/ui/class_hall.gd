extends Control

var _unit_idx: int = 0
var _selected_job_key: String = ""

var _nav_box: HBoxContainer
var _notice_label: Label
var _char_tabs: HBoxContainer
var _job_list_vbox: VBoxContainer
var _detail_vbox: VBoxContainer
var _action_bar: HBoxContainer


func _ready() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and not gs.roster.is_empty():
		_unit_idx = clampi(int(gs.selected_hub_unit_idx), 0, gs.roster.size() - 1)
		_selected_job_key = gs.roster[_unit_idx].job_key
	_build_ui()
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_go_hub()
		elif event.keycode == KEY_1:
			_go_char_page()
		elif event.keycode == KEY_3:
			_go_shop(_selected_job_key)
		elif event.keycode == KEY_TAB:
			var gs: Node = get_node_or_null("/root/GameState")
			if gs != null and gs.roster.size() > 0:
				_unit_idx = (_unit_idx + 1) % gs.roster.size()
				gs.selected_hub_unit_idx = _unit_idx
				_ensure_valid_selected_job(gs.roster[_unit_idx])
				_refresh()


func _go_hub() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.selected_hub_unit_idx = _unit_idx
		gs.change_scene_fast("res://scenes/hub.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/hub.tscn")


func _go_char_page() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.selected_hub_unit_idx = _unit_idx
		gs.change_scene_fast("res://scenes/character_page.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/character_page.tscn")


func _go_shop(job_filter: String = "") -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.selected_hub_unit_idx = _unit_idx
		gs.shop_initial_tab = 0
		gs.shop_filter_job_key = job_filter
		gs.change_scene_fast("res://scenes/armory_shop.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/armory_shop.tscn")


func _ensure_valid_selected_job(u: UnitData) -> void:
	if _selected_job_key == "" or not JobCatalog.can_unit_use_job(u.id, _selected_job_key):
		_selected_job_key = u.job_key


func _build_ui() -> void:
	UITheme.add_backdrop(self, "res://assets/art/bg_class_hall.svg", 0.16)

	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_vbox.offset_left = 18
	root_vbox.offset_right = -18
	root_vbox.offset_top = 12
	root_vbox.offset_bottom = -12
	root_vbox.add_theme_constant_override("separation", 10)
	add_child(root_vbox)

	# Top Bar with Unified Town Navigation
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
	title_box.add_child(UITheme.make_label("市民职业沙龙 · 职业介绍、专属武器树与技能路线图", 18, UITheme.TEXT_PRIMARY))
	_notice_label = UITheme.make_label("选择任意都市职业即可预览转职属性变化、专属武器成长路线，以及 JLv.1~4 完整技能路线图。", 12, UITheme.TEXT_SECONDARY)
	title_box.add_child(_notice_label)

	_nav_box = HBoxContainer.new()
	_nav_box.add_theme_constant_override("separation", 8)
	top_vbox.add_child(_nav_box)

	# Character Switcher Strip
	_char_tabs = HBoxContainer.new()
	_char_tabs.add_theme_constant_override("separation", 10)
	root_vbox.add_child(_char_tabs)

	# Main 2-column content
	var mid_hbox := HBoxContainer.new()
	mid_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_hbox.add_theme_constant_override("separation", 12)
	root_vbox.add_child(mid_hbox)

	# Left Column: Job Roster
	var left_panel := PanelContainer.new()
	left_panel.custom_minimum_size = Vector2(316, 0)
	left_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_PANEL, Color(0.26, 0.50, 0.80, 0.80), 8, 1, 0, 10, 10))
	mid_hbox.add_child(left_panel)

	var left_scroll := ScrollContainer.new()
	left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel.add_child(left_scroll)

	_job_list_vbox = VBoxContainer.new()
	_job_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_job_list_vbox.add_theme_constant_override("separation", 7)
	left_scroll.add_child(_job_list_vbox)

	# Right Column: Job Deep Dive + Skill Roadmap + Action Bar
	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_PANEL, Color(0.32, 0.62, 0.92, 0.85), 8, 1, 0, 14, 12))
	mid_hbox.add_child(right_panel)

	var right_outer := VBoxContainer.new()
	right_outer.add_theme_constant_override("separation", 10)
	right_panel.add_child(right_outer)

	var detail_scroll := ScrollContainer.new()
	detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_outer.add_child(detail_scroll)

	_detail_vbox = VBoxContainer.new()
	_detail_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_vbox.add_theme_constant_override("separation", 10)
	detail_scroll.add_child(_detail_vbox)

	var sep := HSeparator.new()
	right_outer.add_child(sep)

	_action_bar = HBoxContainer.new()
	_action_bar.add_theme_constant_override("separation", 12)
	right_outer.add_child(_action_bar)


func _clear(node: Node) -> void:
	for c in node.get_children():
		c.queue_free()


func _refresh() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null or gs.roster.is_empty():
		return
	_unit_idx = clampi(_unit_idx, 0, gs.roster.size() - 1)
	var u: UnitData = gs.roster[_unit_idx]
	_ensure_valid_selected_job(u)
	_notice_label.text = gs.last_notice

	_clear(_nav_box)
	UITheme.add_town_nav_buttons(_nav_box, "class_hall", gs, _unit_idx)

	_build_char_tabs(gs)
	_build_job_list(u)
	_build_job_detail(gs, u)


func _build_char_tabs(gs: Node) -> void:
	_clear(_char_tabs)
	for i in range(gs.roster.size()):
		var u: UnitData = gs.roster[i]
		var is_sel: bool = (i == _unit_idx)
		var prof: Dictionary = JobCatalog.get_character_profile(u.id)
		var accent: Color = prof.get("accent_color", UITheme.CYAN)

		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 56)
		var bg: Color = UITheme.BG_CARD_SELECTED if is_sel else UITheme.BG_CARD
		btn.add_theme_stylebox_override("normal", UITheme.make_panel(bg, accent if is_sel else Color(0.24, 0.34, 0.48, 0.65), 8, 2 if is_sel else 1, 4 if is_sel else 0, 10, 6))
		btn.add_theme_stylebox_override("hover", UITheme.make_panel(UITheme.BG_CARD_HOVER, accent, 8, 2, 4, 10, 6))
		btn.add_theme_stylebox_override("pressed", UITheme.make_panel(UITheme.BG_CARD_SELECTED, accent, 8, 2, 4, 10, 6))
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var cap_i: int = i
		btn.pressed.connect(func() -> void:
			_unit_idx = cap_i
			gs.selected_hub_unit_idx = cap_i
			_ensure_valid_selected_job(gs.roster[cap_i])
			_refresh()
		)

		var row := HBoxContainer.new()
		row.set_anchors_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 10
		row.offset_right = -10
		row.offset_top = 6
		row.offset_bottom = -6
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 10)
		btn.add_child(row)

		row.add_child(UITheme.make_framed_icon(u.portrait_path, Vector2(42, 42), accent, 6))

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_theme_constant_override("separation", 1)
		row.add_child(info)

		var n_lbl := UITheme.make_label("%s %s · Lv.%d" % [u.unit_name, u.get_gender_symbol(), u.level], 14, UITheme.TEXT_PRIMARY)
		n_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(n_lbl)
		var j_lbl := UITheme.make_label("%s (JLv.%d)" % [u.get_job_display_title(), u.get_job_level(u.job_key)], 12, accent.darkened(0.20) if is_sel else UITheme.TEXT_SECONDARY)
		j_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(j_lbl)

		var dp_badge := UITheme.make_badge("DP %d" % u.dp, UITheme.CYAN, 12)
		dp_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(dp_badge)

		_char_tabs.add_child(btn)


func _build_job_list(u: UnitData) -> void:
	_clear(_job_list_vbox)
	var jobs: Array[JobData] = JobCatalog.get_available_jobs_for_unit(u.id)

	var added_generic_header: bool = false
	for jd in jobs:
		if jd.is_exclusive:
			_job_list_vbox.add_child(UITheme.make_section_header("★ 角色专属职业", UITheme.GOLD))
		elif not added_generic_header:
			added_generic_header = true
			_job_list_vbox.add_child(UITheme.make_section_header("◆ 都市通用职业 (随角色特化)", UITheme.CYAN))

		var is_cur: bool = (u.job_key == jd.id)
		var is_sel: bool = (_selected_job_key == jd.id)
		var visited: bool = u.visited_jobs.has(jd.id)
		var jlv: int = u.get_job_level(jd.id)
		var jexp: int = u.get_job_exp(jd.id)
		var aff: Dictionary = JobCatalog.get_character_job_affinity(u.id, jd.id)
		var v_title: String = str(aff.get("variant_title", ""))

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 74)
		var bg_col: Color = UITheme.BG_CARD_SELECTED if is_sel else UITheme.BG_CARD
		var b_col: Color = jd.accent_color if is_sel else (UITheme.GOLD.darkened(0.15) if is_cur else Color(0.24, 0.34, 0.48, 0.60))
		btn.add_theme_stylebox_override("normal", UITheme.make_panel(bg_col, b_col, 7, 2 if is_sel else 1, 4 if (is_sel or is_cur) else 0, 8, 6))
		btn.add_theme_stylebox_override("hover", UITheme.make_panel(UITheme.BG_CARD_HOVER, jd.accent_color, 7, 2, 4, 8, 6))
		btn.add_theme_stylebox_override("pressed", UITheme.make_panel(UITheme.BG_CARD_SELECTED, jd.accent_color, 7, 2, 4, 8, 6))
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var cap_jid: String = jd.id
		btn.pressed.connect(func() -> void:
			_selected_job_key = cap_jid
			_refresh()
		)

		var row := HBoxContainer.new()
		row.set_anchors_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 10
		row.offset_right = -8
		row.offset_top = 7
		row.offset_bottom = -7
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 10)
		btn.add_child(row)

		row.add_child(UITheme.make_framed_icon(jd.icon_path, Vector2(54, 54), jd.accent_color, 8))

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_theme_constant_override("separation", 2)
		row.add_child(info)

		var top_r := HBoxContainer.new()
		top_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_r.add_theme_constant_override("separation", 5)
		info.add_child(top_r)

		var name_l := UITheme.make_label(jd.display_name, 15, UITheme.TEXT_PRIMARY)
		name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_r.add_child(name_l)
		if is_cur:
			top_r.add_child(UITheme.make_badge("当前", UITheme.GOLD, 10))
		elif u.mastered_jobs.has(jd.id):
			top_r.add_child(UITheme.make_badge("精通", UITheme.EMERALD, 10))

		var w_style: String = JobCatalog.get_job_weapon_style(jd.id)
		var sub_txt: String = ("%s · 专属%s" % [v_title, w_style]) if not jd.is_exclusive else ("%s · 专属%s" % [jd.role_tag, w_style])
		var sub_l := UITheme.make_label(sub_txt, 11, jd.accent_color.darkened(0.22))
		sub_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(sub_l)

		var lv_row := HBoxContainer.new()
		lv_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lv_row.add_theme_constant_override("separation", 6)
		info.add_child(lv_row)
		if visited:
			var jl_lbl := UITheme.make_label("JLv.%d" % jlv, 11, UITheme.CYAN)
			jl_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lv_row.add_child(jl_lbl)
			var pb := UITheme.make_progress_bar(jexp, UnitData.JOB_EXP_PER_LEVEL, jd.accent_color, 6)
			pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lv_row.add_child(pb)
		else:
			var un_lbl := UITheme.make_label("尚未就职 · 转职即开启 JLv.1", 11, UITheme.TEXT_MUTED)
			un_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lv_row.add_child(un_lbl)

		_job_list_vbox.add_child(btn)


func _format_affinity_bonuses(aff: Dictionary) -> String:
	var sb: Dictionary = aff.get("stat_bonus", {})
	var gb: Dictionary = aff.get("growth_bonus", {})
	var parts: PackedStringArray = []
	var stat_names: Dictionary = {"hp": "HP", "mp": "MP", "atk": "ATK", "def": "DEF", "spd": "SPD", "skl": "SKL", "hit": "命中", "crit": "暴击", "avo": "回避"}
	for k in ["hp", "mp", "atk", "def", "spd", "skl", "hit", "crit", "avo"]:
		var v: int = int(sb.get(k, 0))
		if v != 0:
			var suf: String = "%" if k in ["hit", "crit", "avo"] else ""
			parts.append("%s+%d%s" % [str(stat_names[k]), v, suf])
	var g_parts: PackedStringArray = []
	for gk in JobCatalog.STAT_KEYS:
		var gv: int = int(gb.get(gk, 0))
		if gv != 0:
			g_parts.append("%s成长+%d%%" % [gk.to_upper(), gv])
	var txt: String = "属性特化: " + (" ".join(parts) if not parts.is_empty() else "标准")
	if not g_parts.is_empty():
		txt += "  |  " + " ".join(g_parts)
	return txt


func _build_job_detail(gs: Node, u: UnitData) -> void:
	_clear(_detail_vbox)
	_clear(_action_bar)

	var jd: JobData = JobCatalog.get_job(_selected_job_key)
	if jd == null:
		return
	var is_cur: bool = (u.job_key == jd.id)
	var visited: bool = u.visited_jobs.has(jd.id)
	var cur_jlv: int = u.get_job_level(jd.id)
	var aff: Dictionary = JobCatalog.get_character_job_affinity(u.id, jd.id)

	# 1. Hero Header Banner
	var hero_card := PanelContainer.new()
	hero_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, jd.accent_color, 8, 1, 5, 12, 8))
	_detail_vbox.add_child(hero_card)

	var hero_hbox := HBoxContainer.new()
	hero_hbox.add_theme_constant_override("separation", 12)
	hero_card.add_child(hero_hbox)

	hero_hbox.add_child(UITheme.make_framed_icon(jd.icon_path, Vector2(74, 74), jd.accent_color, 10))

	var h_info := VBoxContainer.new()
	h_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_info.add_theme_constant_override("separation", 5)
	hero_hbox.add_child(h_info)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	h_info.add_child(title_row)
	title_row.add_child(UITheme.make_label(jd.display_name, 22, UITheme.TEXT_PRIMARY))
	if not jd.is_exclusive:
		title_row.add_child(UITheme.make_badge("%s特化：%s" % [u.unit_name, str(aff.get("variant_title", ""))], UITheme.GOLD, 12))
	else:
		title_row.add_child(UITheme.make_badge("个人招牌职业", UITheme.GOLD, 12))
	title_row.add_child(UITheme.make_badge(jd.role_tag, jd.accent_color, 11))
	title_row.add_child(UITheme.make_badge("专属武器：%s" % JobCatalog.get_job_weapon_style(jd.id), UITheme.VIOLET, 11))
	title_row.add_child(UITheme.make_badge("MOV %d · 射程 %d-%d" % [jd.move_range, jd.min_attack_range, jd.max_attack_range], UITheme.CYAN, 11))

	h_info.add_child(UITheme.make_label(jd.lore_text, 13, UITheme.TEXT_PRIMARY, true))

	# Character-Specific Specialization Box (highlights difference across characters!)
	if not jd.is_exclusive:
		var aff_card := PanelContainer.new()
		aff_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.soft_tint(UITheme.GOLD, 0.90), UITheme.GOLD, 8, 1, 4, 10, 7))
		h_info.add_child(aff_card)
		var aff_v := VBoxContainer.new()
		aff_v.add_theme_constant_override("separation", 3)
		aff_card.add_child(aff_v)
		aff_v.add_child(UITheme.make_label("◆ %s 就职风格【%s】：%s" % [u.unit_name, str(aff.get("variant_title", "")), str(aff.get("flavor_desc", ""))], 12, UITheme.GOLD.darkened(0.24), true))
		aff_v.add_child(UITheme.make_label(_format_affinity_bonuses(aff), 12, UITheme.EMERALD.darkened(0.20), true))

		# Show how the other 2 characters differ in this exact same generic job!
		var others: PackedStringArray = []
		for other_u in gs.roster:
			if other_u.id == u.id:
				continue
			var o_aff: Dictionary = JobCatalog.get_character_job_affinity(other_u.id, jd.id)
			others.append("%s→「%s」" % [other_u.unit_name, str(o_aff.get("variant_title", ""))])
		if not others.is_empty():
			aff_v.add_child(UITheme.make_label("同职业在其他干员身上的路线差异：" + "  |  ".join(others) + "（点击上方切换干员可即时对比属性）", 11, UITheme.TEXT_MUTED, true))

	# 2. Side-by-Side Stat & Growth Comparison
	var cmp_hbox := HBoxContainer.new()
	cmp_hbox.add_theme_constant_override("separation", 12)
	_detail_vbox.add_child(cmp_hbox)

	var cur_stats: Dictionary = u.get_stats_preview_for_job(u.job_key)
	var switch_weapon_plan: Dictionary = gs.get_weapon_after_job_switch(u, jd.id)
	var next_weapon_override: String = str(switch_weapon_plan.get("weapon_id", "")) if not is_cur else ""
	var next_stats: Dictionary = u.get_stats_preview_for_job(jd.id, next_weapon_override)
	var cur_growth: Dictionary = u.get_effective_growth_rates(u.job_key)
	var next_growth: Dictionary = u.get_effective_growth_rates(jd.id)

	# Left: Combat Stats Preview
	var st_panel := PanelContainer.new()
	st_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, Color(0.22, 0.44, 0.72, 0.72), 7, 1, 0, 12, 10))
	cmp_hbox.add_child(st_panel)
	var st_v := VBoxContainer.new()
	st_v.add_theme_constant_override("separation", 5)
	st_panel.add_child(st_v)
	st_v.add_child(UITheme.make_section_header("转职后属性预览" if not is_cur else "当前职业属性", UITheme.CYAN, "MOV %d · RNG %d-%d" % [int(next_stats["mov"]), int(next_stats["min_r"]), int(next_stats["max_r"])]))

	var s_meta: Array[Dictionary] = [
		{"k": "hp", "n": "HP", "max": 60.0, "c": UITheme.EMERALD},
		{"k": "mp", "n": "MP", "max": 40.0, "c": UITheme.CYAN},
		{"k": "atk", "n": "ATK", "max": 28.0, "c": UITheme.CRIMSON},
		{"k": "def", "n": "DEF", "max": 20.0, "c": Color(0.38, 0.68, 1.0)},
		{"k": "spd", "n": "SPD", "max": 24.0, "c": UITheme.GOLD},
		{"k": "skl", "n": "SKL", "max": 26.0, "c": UITheme.VIOLET},
	]
	for sm in s_meta:
		var k: String = str(sm["k"])
		var nv: int = int(next_stats[k])
		var cv: int = int(cur_stats[k])
		var diff: int = nv - cv
		var d_str: String = ""
		var d_col: Color = UITheme.TEXT_MUTED
		if not is_cur:
			if diff > 0:
				d_str = "+%d" % diff
				d_col = UITheme.EMERALD
			elif diff < 0:
				d_str = "%d" % diff
				d_col = UITheme.CRIMSON
			else:
				d_str = "±0"
		st_v.add_child(UITheme.make_stat_row(str(sm["n"]), "%d" % nv, clampf(float(nv) / float(sm["max"]), 0.05, 1.0), sm["c"], d_str, d_col, 36))

	# Right: Growth Rates Preview
	var gr_panel := PanelContainer.new()
	gr_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gr_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, Color(0.55, 0.44, 0.18, 0.72), 7, 1, 0, 12, 10))
	cmp_hbox.add_child(gr_panel)
	var gr_v := VBoxContainer.new()
	gr_v.add_theme_constant_override("separation", 5)
	gr_panel.add_child(gr_v)
	gr_v.add_child(UITheme.make_section_header("综合成长率预览 (角色体质 + 职业 + 适配)", UITheme.GOLD))

	for sm in s_meta:
		var k: String = str(sm["k"])
		var ng: int = int(next_growth[k])
		var cg: int = int(cur_growth[k])
		var diff: int = ng - cg
		var d_str: String = ""
		var d_col: Color = UITheme.TEXT_MUTED
		if not is_cur:
			if diff > 0:
				d_str = "+%d%%" % diff
				d_col = UITheme.EMERALD
			elif diff < 0:
				d_str = "%d%%" % diff
				d_col = UITheme.CRIMSON
			else:
				d_str = "±0%"
		gr_v.add_child(UITheme.make_stat_row(str(sm["n"]), "%d%%" % ng, clampf(float(ng) / 130.0, 0.08, 1.0), sm["c"], d_str, d_col, 36))

	# 2.5 Job-Bound Weapon Progression Strip (Like a Dragon T1 -> T2 -> T3 -> T4)
	var job_weapons: Array[ItemData] = ItemCatalog.get_weapons_for_job(jd.id, true)
	if not job_weapons.is_empty():
		var w_head_row := HBoxContainer.new()
		w_head_row.add_theme_constant_override("separation", 8)
		_detail_vbox.add_child(w_head_row)

		var w_sec := UITheme.make_section_header(
			"本职业专属武器路线 · %s（严格职业绑定）" % JobCatalog.get_job_weapon_style(jd.id),
			UITheme.VIOLET,
			"T1入门 → T2进阶 → T3专业"
		)
		w_sec.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		w_head_row.add_child(w_sec)

		var go_w_shop := Button.new()
		go_w_shop.text = "🛍 去百货选购【%s】武器 →" % jd.display_name
		UITheme.style_button(go_w_shop, jd.accent_color, false, 12, 12, 5)
		var cap_shop_jk: String = jd.id
		go_w_shop.pressed.connect(func() -> void: _go_shop(cap_shop_jk))
		w_head_row.add_child(go_w_shop)

		var w_row := HBoxContainer.new()
		w_row.add_theme_constant_override("separation", 6)
		_detail_vbox.add_child(w_row)

		for wi in range(job_weapons.size()):
			var wit: ItemData = job_weapons[wi]
			var is_equipped_here: bool = (u.weapon_id == wit.id)
			var inv_cnt: int = gs.equipment_inventory.count(wit.id)
			var tcol: Color = UITheme.tier_color(wit.gear_tier)
			var wcard := PanelContainer.new()
			wcard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var wbg: Color = UITheme.soft_tint(UITheme.EMERALD, 0.90) if is_equipped_here else UITheme.BG_CARD
			wcard.add_theme_stylebox_override("panel", UITheme.make_panel(wbg, UITheme.EMERALD if is_equipped_here else tcol, 8, 2 if is_equipped_here else 1, 3, 9, 7))
			w_row.add_child(wcard)

			var wv := VBoxContainer.new()
			wv.add_theme_constant_override("separation", 3)
			wcard.add_child(wv)

			var wt := HBoxContainer.new()
			wt.add_theme_constant_override("separation", 4)
			wv.add_child(wt)
			wt.add_child(UITheme.make_badge(ItemData.tier_label(wit.gear_tier), tcol, 10))
			if is_equipped_here:
				wt.add_child(UITheme.make_badge("已装备", UITheme.EMERALD, 10))
			elif inv_cnt > 0:
				wt.add_child(UITheme.make_badge("库存×%d" % inv_cnt, UITheme.GOLD, 10))
			elif wit.rarity == ItemData.Rarity.UNIQUE:
				wt.add_child(UITheme.make_badge("头目限定", UITheme.GOLD, 10))
			else:
				wt.add_child(UITheme.make_badge("%d经费" % wit.price, UITheme.TEXT_SECONDARY, 10))

			wv.add_child(UITheme.make_label(wit.display_name, 12, UITheme.TEXT_PRIMARY, true))
			wv.add_child(UITheme.make_label(ItemCatalog.format_item_stats_brief(wit), 11, UITheme.TEXT_SECONDARY, true))

			if wi < job_weapons.size() - 1:
				var warr := UITheme.make_label("▸", 16, tcol)
				warr.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				w_row.add_child(warr)

	# 3. Visual Job Skill Roadmap (JLv.1 -> JLv.2 -> JLv.3 -> JLv.4 Mastery)
	_detail_vbox.add_child(UITheme.make_section_header(
		"职业技能路线图 · SKILL ROADMAP (%s)" % ("当前 JLv.%d" % cur_jlv if visited else "尚未就职"),
		jd.accent_color,
		"学会的技能/特质可跨职业永久继承 | 当前 DP: %d" % u.dp
	))

	var roadmap_hbox := HBoxContainer.new()
	roadmap_hbox.add_theme_constant_override("separation", 6)
	_detail_vbox.add_child(roadmap_hbox)

	var eq_m_ids: Array[String] = []
	for m in u.masteries:
		eq_m_ids.append(m.id)

	var nodes: Array[Dictionary] = JobCatalog.get_roadmap_nodes(jd.id)
	for idx in range(nodes.size()):
		var nd: Dictionary = nodes[idx]
		var req_lv: int = int(nd["jlv"])
		var unlocked_stage: bool = visited and cur_jlv >= req_lv

		var stage_panel := PanelContainer.new()
		stage_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var st_border: Color = jd.accent_color if unlocked_stage else UITheme.BORDER_SOFT
		if req_lv == 4 and u.mastered_jobs.has(jd.id):
			st_border = UITheme.GOLD
		var st_bg: Color = UITheme.soft_tint(jd.accent_color, 0.93) if unlocked_stage else Color(0.965, 0.972, 0.985, 0.92)
		stage_panel.add_theme_stylebox_override("panel", UITheme.make_panel(st_bg, st_border, 10, 2 if unlocked_stage else 1, 0, 10, 8))
		roadmap_hbox.add_child(stage_panel)

		var sv := VBoxContainer.new()
		sv.add_theme_constant_override("separation", 7)
		stage_panel.add_child(sv)

		# Stage Header
		var sh := HBoxContainer.new()
		sh.add_theme_constant_override("separation", 6)
		sv.add_child(sh)
		sh.add_child(UITheme.make_badge("JLv.%d" % req_lv, UITheme.GOLD if req_lv == 4 else (jd.accent_color if unlocked_stage else UITheme.TEXT_MUTED), 11))
		var st_name := UITheme.make_label(str(nd["stage_name"]), 13, UITheme.TEXT_PRIMARY if unlocked_stage else UITheme.TEXT_SECONDARY)
		st_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sh.add_child(st_name)
		sh.add_child(UITheme.make_label("✓" if unlocked_stage else "🔒", 12, UITheme.EMERALD if unlocked_stage else UITheme.TEXT_MUTED))

		# Active Skills at this JLv
		for sk in nd["skills"]:
			var skill: SkillData = sk
			var learned: bool = u.learned_skill_ids.has(skill.id)
			var equipped: bool = u.equipped_skill_ids.has(skill.id)
			var can_learn: bool = gs.can_learn_skill(u, skill.id)

			var sk_card := PanelContainer.new()
			var sk_b: Color = UITheme.CYAN if learned else (UITheme.GOLD if can_learn else UITheme.BORDER_SOFT)
			sk_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, sk_b, 8, 1, 3, 8, 6))
			sv.add_child(sk_card)

			var sk_v := VBoxContainer.new()
			sk_v.add_theme_constant_override("separation", 3)
			sk_card.add_child(sk_v)

			var tag_r := HBoxContainer.new()
			tag_r.add_theme_constant_override("separation", 4)
			sk_v.add_child(tag_r)
			tag_r.add_child(UITheme.make_badge("主动", UITheme.CYAN, 10))
			tag_r.add_child(UITheme.make_badge("%dMP" % skill.mp_cost, UITheme.VIOLET, 10))
			if skill.aoe_radius > 0:
				tag_r.add_child(UITheme.make_badge("AOE", UITheme.AMBER, 10))

			sk_v.add_child(UITheme.make_label(skill.display_name, 13, UITheme.TEXT_PRIMARY))
			sk_v.add_child(UITheme.make_label("射程 %d-%d · %s" % [skill.min_range, skill.max_range, skill.description], 11, UITheme.TEXT_SECONDARY, true))

			var cap_sid: String = skill.id
			if learned:
				var b := Button.new()
				b.text = "★ 已装配（点击卸下）" if equipped else "✓ 已学会 · 点击装配"
				b.disabled = (not equipped) and u.equipped_skill_ids.size() >= u.max_skill_slots
				UITheme.style_button(b, UITheme.EMERALD if equipped else UITheme.CYAN, not equipped, 11, 8, 4)
				b.pressed.connect(func() -> void:
					if equipped:
						gs.unequip_skill(u, cap_sid)
					else:
						gs.equip_skill(u, cap_sid)
					_refresh()
				)
				sk_v.add_child(b)
			else:
				var b := Button.new()
				if unlocked_stage:
					b.text = "研习 (%d DP)" % skill.dp_cost
					b.disabled = not can_learn
					UITheme.style_button(b, UITheme.GOLD, can_learn, 11, 8, 4)
					b.pressed.connect(func() -> void:
						gs.learn_skill_with_dp(u, cap_sid)
						_refresh()
					)
				else:
					b.text = "需就职且 JLv.%d" % req_lv
					b.disabled = true
					UITheme.style_button(b, UITheme.TEXT_MUTED, false, 11, 8, 4)
				sk_v.add_child(b)

		# Passive Masteries at this JLv
		for m_obj in nd["masteries"]:
			var mas: MasteryData = m_obj
			var learned: bool = u.learned_mastery_ids.has(mas.id)
			var equipped: bool = eq_m_ids.has(mas.id)
			var can_learn: bool = gs.can_learn_mastery(u, mas.id)

			var m_card := PanelContainer.new()
			var m_b: Color = UITheme.EMERALD if learned else (UITheme.GOLD if can_learn else UITheme.BORDER_SOFT)
			m_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, m_b, 8, 1, 3, 8, 6))
			sv.add_child(m_card)

			var mv := VBoxContainer.new()
			mv.add_theme_constant_override("separation", 3)
			m_card.add_child(mv)

			var m_tag_r := HBoxContainer.new()
			m_tag_r.add_theme_constant_override("separation", 4)
			mv.add_child(m_tag_r)
			m_tag_r.add_child(UITheme.make_badge("被动心得", UITheme.EMERALD, 10))

			mv.add_child(UITheme.make_label(mas.display_name, 13, UITheme.TEXT_PRIMARY))
			mv.add_child(UITheme.make_label(mas.description, 11, UITheme.TEXT_SECONDARY, true))

			var cap_mid: String = mas.id
			if learned:
				var b := Button.new()
				b.text = "★ 已装配（点击卸下）" if equipped else "✓ 已学会 · 点击装配"
				b.disabled = (not equipped) and u.masteries.size() >= u.max_mastery_slots
				UITheme.style_button(b, UITheme.EMERALD, not equipped, 11, 8, 4)
				b.pressed.connect(func() -> void:
					if equipped:
						gs.unequip_mastery(u, cap_mid)
					else:
						gs.equip_mastery(u, cap_mid)
					_refresh()
				)
				mv.add_child(b)
			else:
				var b := Button.new()
				if unlocked_stage:
					b.text = "研习 (%d DP)" % mas.dp_cost
					b.disabled = not can_learn
					UITheme.style_button(b, UITheme.GOLD, can_learn, 11, 8, 4)
					b.pressed.connect(func() -> void:
						gs.learn_mastery_with_dp(u, cap_mid)
						_refresh()
					)
				else:
					b.text = "需就职且 JLv.%d" % req_lv
					b.disabled = true
					UITheme.style_button(b, UITheme.TEXT_MUTED, false, 11, 8, 4)
				mv.add_child(b)

		# JLv.4 Master Seal Reward
		var master_desc: String = str(nd.get("master_bonus_desc", ""))
		if master_desc != "":
			var ms_card := PanelContainer.new()
			var mastered: bool = u.mastered_jobs.has(jd.id)
			ms_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.soft_tint(UITheme.GOLD, 0.88), UITheme.GOLD, 8, 1, 3, 8, 8))
			sv.add_child(ms_card)
			var msv := VBoxContainer.new()
			msv.add_theme_constant_override("separation", 4)
			ms_card.add_child(msv)
			msv.add_child(UITheme.make_badge("★ 职业心得 · 永久生效", UITheme.GOLD, 10))
			msv.add_child(UITheme.make_label(master_desc, 12, UITheme.GOLD.darkened(0.22) if mastered else UITheme.TEXT_PRIMARY, true))
			msv.add_child(UITheme.make_label("★ 已达成精通，永久加成已入账！" if mastered else "提升本职业至 JLv.4 自动永久解锁（切职业仍保留）", 11, UITheme.EMERALD.darkened(0.18) if mastered else UITheme.TEXT_MUTED, true))

		# Arrow connector between stages
		if idx < nodes.size() - 1:
			var arr := UITheme.make_label("▸", 20, jd.accent_color if unlocked_stage else UITheme.TEXT_MUTED)
			arr.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			roadmap_hbox.add_child(arr)

	# 4. Bottom Action Bar (Change Class CTA + Weapon Plan Hint)
	var warn_text: String = "转职保留全部已学技能、职业等级与精通加成。"
	var warn_col: Color = UITheme.TEXT_SECONDARY
	if not is_cur:
		var plan_src: String = str(switch_weapon_plan.get("source", "keep"))
		var plan_wid: String = str(switch_weapon_plan.get("weapon_id", ""))
		var plan_ret_id: String = str(switch_weapon_plan.get("returned_weapon_id", ""))
		var plan_w: ItemData = ItemCatalog.get_item(plan_wid) if plan_wid != "" else null
		var plan_ret_w: ItemData = ItemCatalog.get_item(plan_ret_id) if plan_ret_id != "" else null
		if plan_src == "starter" and plan_w != null:
			if plan_ret_w != null:
				warn_text = "提示：武器与职业严格绑定！原武器【%s】将退回储物柜，并免费补发【%s】基础武器【%s】。" % [plan_ret_w.display_name, jd.display_name, plan_w.display_name]
			else:
				warn_text = "提示：转职将免费补发并装备【%s】基础武器【%s】。" % [jd.display_name, plan_w.display_name]
			warn_col = UITheme.EMERALD.darkened(0.15)
		elif plan_src == "inventory" and plan_w != null:
			if plan_ret_w != null:
				warn_text = "提示：原武器【%s】将退回储物柜，并自动换上储物柜中最强【%s】专属武器【%s】。" % [plan_ret_w.display_name, jd.display_name, plan_w.display_name]
			else:
				warn_text = "提示：转职后将自动从储物柜装备【%s】专属武器【%s】。" % [jd.display_name, plan_w.display_name]
			warn_col = UITheme.CYAN.darkened(0.15)

	var warn_lbl := UITheme.make_label(warn_text, 13, warn_col, true)
	warn_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	warn_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_action_bar.add_child(warn_lbl)

	var switch_btn := Button.new()
	switch_btn.custom_minimum_size = Vector2(260, 44)
	if is_cur:
		switch_btn.text = "✓ 当前已就职【%s】" % jd.display_name
		switch_btn.disabled = true
		UITheme.style_button(switch_btn, UITheme.EMERALD, false, 14, 16, 10)
	else:
		var target_title: String = u.get_job_display_title(jd.id)
		switch_btn.text = "✦ 立即转职 · %s" % target_title
		UITheme.style_button(switch_btn, jd.accent_color, true, 15, 18, 10)
		var cap_jid: String = jd.id
		switch_btn.pressed.connect(func() -> void:
			gs.switch_unit_job(u, cap_jid)
			_refresh()
		)
	_action_bar.add_child(switch_btn)
