class_name LobbyPerksPage
extends MarginContainer

## Dedicated Perks, Prestige & Skill Tree Screen (8 Classes, Lv.1->25, Prestige P0->P5):
##   - Left:   8 Visual Perk Selector Cards with SVG Crests, Prestige Stars, Level & XP Bar
##   - Center: Hero Banner, Interactive Prestige Ascension Card, 2x2 Core Traits,
##             and Signature Weapon Card with single-row Dual-Color Overlaid Bars!
##   - Right:  Interactive KF2-Style 5-Tier Skill Tree (Lv 3/7/12/18/25, 2 choices each)

signal perk_changed

var _rail_box: VBoxContainer = null
var _center_box: VBoxContainer = null
var _tree_box: VBoxContainer = null
var _tree_status_lbl: Label = null

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_theme_constant_override("margin_left", 24)
	add_theme_constant_override("margin_right", 24)
	add_theme_constant_override("margin_top", 14)
	add_theme_constant_override("margin_bottom", 16)
	_build_layout()

func _sm() -> Node:
	return get_node_or_null("/root/SaveManager")

func _build_layout() -> void:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 16)
	add_child(hb)

	# Left Rail: 8 Perks
	var left_scroll := ScrollContainer.new()
	left_scroll.custom_minimum_size = Vector2(268, 0)
	hb.add_child(left_scroll)
	_rail_box = VBoxContainer.new()
	_rail_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rail_box.add_theme_constant_override("separation", 6)
	left_scroll.add_child(_rail_box)

	# Center: Class Identity + Prestige + Signature Dual-Bar Comparison
	var mid_scroll := ScrollContainer.new()
	mid_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_scroll.size_flags_stretch_ratio = 1.08
	hb.add_child(mid_scroll)
	_center_box = VBoxContainer.new()
	_center_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_center_box.add_theme_constant_override("separation", 10)
	mid_scroll.add_child(_center_box)

	# Right: 5-Tier KF2 Skill Tree
	var right_pc := PanelContainer.new()
	right_pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_pc.size_flags_stretch_ratio = 1.12
	right_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(UIStyle.BG_PANEL, UIStyle.BORDER_SUBTLE, 1, 8, 14, 12))
	hb.add_child(right_pc)
	var r_vb := VBoxContainer.new()
	r_vb.add_theme_constant_override("separation", 8)
	right_pc.add_child(r_vb)

	var rh := HBoxContainer.new()
	r_vb.add_child(rh)
	var rt := Label.new()
	rt.text = "PERK SKILL TREE // 职业构筑天赋树"
	rt.add_theme_font_size_override("font_size", 16)
	rt.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	rt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rh.add_child(rt)
	_tree_status_lbl = Label.new()
	_tree_status_lbl.add_theme_font_size_override("font_size", 11)
	_tree_status_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
	rh.add_child(_tree_status_lbl)
	rh.add_child(UIStyle.make_pill("LV.3 / 7 / 12 / 18 / 25", UIStyle.ACCENT_GOLD, 11))

	var tree_scroll := ScrollContainer.new()
	tree_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_vb.add_child(tree_scroll)
	_tree_box = VBoxContainer.new()
	_tree_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tree_box.add_theme_constant_override("separation", 10)
	tree_scroll.add_child(_tree_box)

func refresh() -> void:
	var sm := _sm()
	var active_pid: String = String(sm.selected_perk) if sm != null else "medic"
	_rebuild_rail(active_pid)
	_rebuild_center(active_pid)
	_rebuild_tree(active_pid)

func _prestige_stars_str(rank: int) -> String:
	if rank <= 0:
		return ""
	var s := ""
	for _i in range(rank):
		s += "★"
	return " " + s

func _rebuild_rail(active_pid: String) -> void:
	var sm := _sm()
	for c in _rail_box.get_children():
		c.queue_free()

	for pid in PerkCatalog.PERK_ORDER:
		var perk := PerkCatalog.get_perk(pid)
		var pcol: Color = perk["color"]
		var lv: int = int(sm.get_perk_level(pid)) if sm != null else 1
		var pr: int = int(sm.get_perk_prestige(pid)) if sm != null else 0
		var xp: int = int(sm.get_perk_xp(pid)) if sm != null else 0
		var cur_req := PerkCatalog.xp_for_level(lv)
		var next_req := PerkCatalog.xp_for_level(mini(PerkCatalog.MAX_PERK_LEVEL, lv + 1))
		var xp_frac := 1.0 if lv >= PerkCatalog.MAX_PERK_LEVEL else clampf(float(xp - cur_req) / float(maxi(1, next_req - cur_req)), 0.0, 1.0)
		var is_sel := (pid == active_pid)

		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(
			pcol if is_sel else Color(0.26, 0.32, 0.42),
			UIStyle.BG_CARD_HI if is_sel else UIStyle.BG_CARD,
			5 if is_sel else 2, 8, 6
		))
		_rail_box.add_child(pc)

		var btn := Button.new()
		btn.flat = true
		btn.custom_minimum_size = Vector2(0, 62)
		btn.pressed.connect(func():
			var s := _sm()
			if s != null:
				s.selected_perk = pid
				s.write_save()
			perk_changed.emit()
			refresh()
		)
		pc.add_child(btn)

		var hb := HBoxContainer.new()
		hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_theme_constant_override("separation", 8)
		btn.add_child(hb)

		hb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/perks/perk_%s.svg" % pid), Vector2(46, 46)))
		var ivb := VBoxContainer.new()
		ivb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ivb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ivb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(ivb)

		var top_r := HBoxContainer.new()
		top_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ivb.add_child(top_r)
		var nl := Label.new()
		nl.text = String(perk["name"]) + _prestige_stars_str(pr)
		nl.add_theme_font_size_override("font_size", 14)
		nl.add_theme_color_override("font_color", pcol if is_sel else Color.WHITE)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_r.add_child(nl)
		var ll := Label.new()
		ll.text = "LV.%d" % lv
		ll.add_theme_font_size_override("font_size", 12)
		ll.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD if lv >= PerkCatalog.MAX_PERK_LEVEL else UIStyle.ACCENT_CYAN)
		top_r.add_child(ll)

		var en := Label.new()
		en.text = String(perk["name_en"]).to_upper()
		en.add_theme_font_size_override("font_size", 10)
		en.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
		ivb.add_child(en)

		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(0, 5)
		bar.show_percentage = false
		bar.max_value = 100.0
		bar.value = xp_frac * 100.0
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_theme_stylebox_override("background", UIStyle.make_bar_bg())
		bar.add_theme_stylebox_override("fill", UIStyle.make_bar_fill(pcol))
		ivb.add_child(bar)

func _rebuild_center(pid: String) -> void:
	var sm := _sm()
	for c in _center_box.get_children():
		c.queue_free()

	var perk := PerkCatalog.get_perk(pid)
	var pcol: Color = perk["color"]
	var lv: int = int(sm.get_perk_level(pid)) if sm != null else 1
	var pr: int = int(sm.get_perk_prestige(pid)) if sm != null else 0
	var xp: int = int(sm.get_perk_xp(pid)) if sm != null else 0
	var next_xp := PerkCatalog.xp_for_level(mini(PerkCatalog.MAX_PERK_LEVEL, lv + 1))
	var talents: Array = sm.get_selected_talents_array(pid) if sm != null else []
	var meta: Dictionary = sm.get_meta_bonuses(pid) if sm != null else {}
	var pmods := PerkCatalog.compute_perk_modifiers(pid, lv, talents, meta, pr)
	var pinfo := PerkCatalog.get_prestige_info(pr)

	# 1. Hero Identity Banner
	var hero := PanelContainer.new()
	hero.add_theme_stylebox_override("panel", UIStyle.make_accent_card(pcol, UIStyle.BG_CARD, 5, 14, 10))
	_center_box.add_child(hero)
	var hhb := HBoxContainer.new()
	hhb.add_theme_constant_override("separation", 12)
	hero.add_child(hhb)

	hhb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/perks/perk_%s.svg" % pid), Vector2(74, 74)))
	var hvb := VBoxContainer.new()
	hvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hvb.add_theme_constant_override("separation", 4)
	hhb.add_child(hvb)

	var t_row := HBoxContainer.new()
	hvb.add_child(t_row)
	var h_name := Label.new()
	h_name.text = "%s / %s" % [String(perk["name"]), String(perk["name_en"]).to_upper()]
	h_name.add_theme_font_size_override("font_size", 19)
	h_name.add_theme_color_override("font_color", pcol)
	h_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_row.add_child(h_name)
	t_row.add_child(UIStyle.make_pill("LV.%d/25 (%d/%d XP)" % [lv, xp, next_xp], UIStyle.ACCENT_GOLD, 11))

	var tag := Label.new()
	tag.text = String(perk["tagline"])
	tag.add_theme_font_size_override("font_size", 12)
	tag.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	hvb.add_child(tag)

	var sp_row := HBoxContainer.new()
	sp_row.add_theme_constant_override("separation", 6)
	hvb.add_child(sp_row)
	sp_row.add_child(UIStyle.make_pill("HP %d" % int(pmods["max_hp"]), UIStyle.ACCENT_MINT, 11))
	sp_row.add_child(UIStyle.make_pill("ARM %d" % int(pmods["max_armor"]), UIStyle.ACCENT_CYAN, 11))
	sp_row.add_child(UIStyle.make_pill("伤害 %d%%" % int(round(float(pmods["damage_mult"]) * 100.0)), UIStyle.ACCENT_GOLD, 11))
	sp_row.add_child(UIStyle.make_pill("装填 %d%%" % int(round(float(pmods["reload_speed_mult"]) * 100.0)), UIStyle.ACCENT_AMBER, 11))
	sp_row.add_child(UIStyle.make_pill("移速 %d%%" % int(round(float(pmods["move_speed_mult"]) * 100.0)), UIStyle.ACCENT_CYAN, 11))

	# 2. Prestige Ascension Panel (P0 -> P5 Grinder Loop!)
	var pr_pc := PanelContainer.new()
	pr_pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_GOLD, Color(0.095, 0.085, 0.055, 0.94), 4, 14, 10))
	_center_box.add_child(pr_pc)
	var pr_hb := HBoxContainer.new()
	pr_hb.add_theme_constant_override("separation", 12)
	pr_pc.add_child(pr_hb)

	var pr_vb := VBoxContainer.new()
	pr_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pr_vb.add_theme_constant_override("separation", 3)
	pr_hb.add_child(pr_vb)

	var stars_full := ""
	for i in range(PerkCatalog.MAX_PRESTIGE):
		stars_full += "★" if i < pr else "☆"
	var pr_t := Label.new()
	pr_t.text = "PRESTIGE 转生阶级：%s  (P%d / P%d)" % [stars_full, pr, PerkCatalog.MAX_PRESTIGE]
	pr_t.add_theme_font_size_override("font_size", 14)
	pr_t.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	pr_vb.add_child(pr_t)

	var pr_d := Label.new()
	var ms_arr: Array = pinfo["milestones"]
	var ms_txt := ("  |  " + " · ".join(ms_arr)) if not ms_arr.is_empty() else "  |  P1:+1雷 P2:副手枪管Lv1 P3:+15%OC P4:副手弹匣Lv1 P5:+15%爆头"
	pr_d.text = "当前转生常驻：+%d%% 经验 · +%d%% 全伤 · +$%d 初始金%s" % [
		int(round((float(pinfo["xp_mult"]) - 1.0) * 100.0)),
		int(round(float(pinfo["dmg_bonus"]) * 100.0)),
		int(pinfo["start_cash_bonus"]),
		ms_txt,
	]
	pr_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pr_d.add_theme_font_size_override("font_size", 11)
	pr_d.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	pr_vb.add_child(pr_d)

	var can_pr: bool = (sm != null and bool(sm.can_prestige_perk(pid)))
	var pr_btn := Button.new()
	if pr >= PerkCatalog.MAX_PRESTIGE:
		pr_btn.text = "★ 冠冕满转 MAX"
		pr_btn.disabled = true
		UIStyle.style_button(pr_btn, UIStyle.ACCENT_GOLD, 12)
	elif can_pr:
		pr_btn.text = "★ 职业转生 P%d➔P%d\n领 +%d◆核心" % [pr, pr + 1, int(pinfo["next_core_jackpot"])]
		UIStyle.style_cta_button(pr_btn, UIStyle.ACCENT_GOLD, 13)
		pr_btn.pressed.connect(func():
			var s := _sm()
			if s != null:
				var res: Dictionary = s.prestige_perk(pid)
				if bool(res.get("ok", false)):
					perk_changed.emit()
					refresh()
		)
	else:
		pr_btn.text = "满级 LV.25 可转生\n奖 +%d◆核心" % int(pinfo["next_core_jackpot"])
		pr_btn.disabled = true
		UIStyle.style_button(pr_btn, UIStyle.ACCENT_GOLD, 11)
	pr_btn.custom_minimum_size = Vector2(154, 46)
	pr_hb.add_child(pr_btn)

	# 3. Core Build Mechanics (2x2 Chip Grid)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_center_box.add_child(grid)
	var feat_idx := 1
	for feat in perk["core_features"]:
		var fpc := PanelContainer.new()
		fpc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fpc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(pcol * Color(1, 1, 1, 0.85), UIStyle.BG_PANEL, 4, 10, 7))
		grid.add_child(fpc)
		var fvb := VBoxContainer.new()
		fvb.add_theme_constant_override("separation", 2)
		fpc.add_child(fvb)
		var fh := Label.new()
		fh.text = "CORE TRAIT 0%d // 职业特色" % feat_idx
		fh.add_theme_font_size_override("font_size", 10)
		fh.add_theme_color_override("font_color", pcol)
		fvb.add_child(fh)
		var fl := Label.new()
		fl.text = String(feat)
		fl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fl.add_theme_font_size_override("font_size", 12)
		fl.add_theme_color_override("font_color", UIStyle.TEXT_MAIN)
		fvb.add_child(fl)
		feat_idx += 1

	# 4. Signature Sidearm Card with Single-Row Dual-Color Overlaid Bars!
	var sig_id := String(perk["signature_weapon"])
	var other_pid := "breacher" if pid != "breacher" else "medic"
	var init_mods := {"barrel": int(pmods["free_starter_barrel"]), "magazine": int(pmods["free_starter_mag"]), "optic": 0, "core_mod": 0, "kit": "standard"}
	var on_eff := WeaponCatalog.resolve_effective_weapon_stats(sig_id, pid, lv, talents, init_mods, meta, pr)
	var off_eff := WeaponCatalog.resolve_effective_weapon_stats(sig_id, other_pid, 1, [], {}, {}, 0)

	var sig_pc := PanelContainer.new()
	sig_pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_GOLD, UIStyle.BG_CARD, 4, 14, 10))
	_center_box.add_child(sig_pc)
	var svb := VBoxContainer.new()
	svb.add_theme_constant_override("separation", 6)
	sig_pc.add_child(svb)

	var shb := HBoxContainer.new()
	shb.add_theme_constant_override("separation", 12)
	svb.add_child(shb)
	shb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/weapons/wpn_icon_%s.svg" % sig_id), Vector2(148, 62)))

	var sit := VBoxContainer.new()
	sit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shb.add_child(sit)
	var st1 := Label.new()
	st1.text = "★ 第一波自带专属副手：%s" % String(on_eff["name"])
	st1.add_theme_font_size_override("font_size", 15)
	st1.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	sit.add_child(st1)
	var st2 := Label.new()
	st2.text = "⚠ 非本职受限：%s   |   蓝灰=非本职基线  金/绿突出=本职专精" % String(off_eff["penalty_note"])
	st2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st2.add_theme_font_size_override("font_size", 11)
	st2.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	sit.add_child(st2)

	# Single-Row Dual-Color Overlaid Bars: Off-Perk Baseline + Protruding On-Perk Bonus!
	var on_d := float(on_eff["damage"]) * float(on_eff["pellets"])
	var off_d := float(off_eff["damage"]) * float(off_eff["pellets"])
	var max_d := maxf(on_d, 110.0)
	svb.add_child(UIStyle.make_dual_bar_row(
		"伤害威力", off_d, on_d, max_d,
		"%.0f" % on_d, "(非本职 %.0f)" % off_d,
		Color(0.38, 0.50, 0.66), UIStyle.ACCENT_GOLD
	))

	if float(on_eff["heal_amount"]) > 0.0:
		var on_h := float(on_eff["heal_amount"])
		var off_h := float(off_eff["heal_amount"])
		svb.add_child(UIStyle.make_dual_bar_row(
			"治疗镖量", off_h, on_h, maxf(on_h, 70.0),
			"+%.0f HP" % on_h, "(非本职 +%.0f)" % off_h,
			Color(0.38, 0.50, 0.66), UIStyle.ACCENT_MINT
		))
	else:
		var on_r := float(on_eff["range"])
		var off_r := float(off_eff["range"])
		svb.add_child(UIStyle.make_dual_bar_row(
			"有效射程", off_r, on_r, maxf(on_r, 40.0),
			"%.1fm" % on_r, "(非本职 %.1fm)" % off_r,
			Color(0.38, 0.50, 0.66), UIStyle.ACCENT_CYAN
		))

	var on_fr := float(on_eff["fire_rate"])
	var off_fr := float(off_eff["fire_rate"])
	svb.add_child(UIStyle.make_dual_bar_row(
		"攻速/射速", off_fr, on_fr, maxf(on_fr, 12.0),
		"%.1f/s" % on_fr, "(非本职 %.1f)" % off_fr,
		Color(0.38, 0.50, 0.66), UIStyle.ACCENT_MINT
	))

func _rebuild_tree(pid: String) -> void:
	var sm := _sm()
	for c in _tree_box.get_children():
		c.queue_free()

	var perk := PerkCatalog.get_perk(pid)
	var pcol: Color = perk["color"]
	var lv: int = int(sm.get_perk_level(pid)) if sm != null else 1
	var unlocked_cnt := 0
	var picked_cnt := 0
	for t_chk in PerkCatalog.TALENT_TIERS:
		if lv >= t_chk:
			unlocked_cnt += 1
			if sm != null and String(sm.get_talent_choice(pid, t_chk)) != "":
				picked_cnt += 1
	if _tree_status_lbl != null:
		if unlocked_cnt == 0:
			_tree_status_lbl.text = "LV.3 解锁首层 · 点击即自动存档"
			_tree_status_lbl.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
		elif picked_cnt < unlocked_cnt:
			_tree_status_lbl.text = "⚠ 有 %d 层未装配！点击右侧卡片自动保存" % (unlocked_cnt - picked_cnt)
			_tree_status_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
		else:
			_tree_status_lbl.text = "✓ 已装配 %d/%d · 自动存档" % [picked_cnt, unlocked_cnt]
			_tree_status_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)

	for tier in PerkCatalog.TALENT_TIERS:
		var tier_cap: int = tier
		var unlocked := lv >= tier_cap
		var chosen: String = String(sm.get_talent_choice(pid, tier_cap)) if sm != null else ""

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		_tree_box.add_child(row)

		var badge := PanelContainer.new()
		badge.custom_minimum_size = Vector2(72, 74)
		badge.add_theme_stylebox_override("panel", UIStyle.make_panel(
			Color(pcol.r * 0.22, pcol.g * 0.22, pcol.b * 0.22, 0.92) if unlocked else Color(0.06, 0.08, 0.12, 0.8),
			pcol if unlocked else Color(0.24, 0.28, 0.36), 2 if unlocked else 1, 6, 4, 4
		))
		row.add_child(badge)
		var bvb := VBoxContainer.new()
		bvb.alignment = BoxContainer.ALIGNMENT_CENTER
		badge.add_child(bvb)
		var bl1 := Label.new()
		bl1.text = "LV.%d" % tier_cap
		bl1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bl1.add_theme_font_size_override("font_size", 15)
		bl1.add_theme_color_override("font_color", pcol if unlocked else UIStyle.TEXT_MUTED)
		bvb.add_child(bl1)
		var bl2 := Label.new()
		bl2.text = "已解锁" if unlocked else "未解锁"
		bl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bl2.add_theme_font_size_override("font_size", 11)
		bl2.add_theme_color_override("font_color", UIStyle.ACCENT_MINT if unlocked else UIStyle.TEXT_MUTED)
		bvb.add_child(bl2)

		for opt in perk["talents"][tier_cap]:
			var oid: String = String(opt["id"])
			var pid_cap: String = pid
			var is_picked := (chosen == oid)
			var is_active_pick := (is_picked and unlocked)
			var is_saved_locked := (is_picked and not unlocked)
			var card := PanelContainer.new()
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card.add_theme_stylebox_override("panel", UIStyle.make_accent_card(
				UIStyle.ACCENT_GOLD if is_active_pick else (Color(0.65, 0.54, 0.22) if is_saved_locked else (pcol * Color(1, 1, 1, 0.55) if unlocked else Color(0.22, 0.26, 0.34))),
				Color(0.20, 0.16, 0.055, 0.96) if is_active_pick else (UIStyle.BG_CARD if unlocked else Color(0.05, 0.07, 0.10, 0.72)),
				5 if is_active_pick else 2, 10, 8
			))
			row.add_child(card)

			var btn := Button.new()
			btn.flat = true
			btn.disabled = not unlocked
			btn.custom_minimum_size = Vector2(0, 64)
			btn.pressed.connect(func():
				var s := _sm()
				if s != null:
					s.set_perk_talent(pid_cap, tier_cap, oid)
				var cache := get_node_or_null("/root/AssetCache")
				if cache != null and cache.has_method("play_sfx"):
					cache.play_sfx("cash", -8.0, 1.15)
				perk_changed.emit()
				refresh()
			)
			card.add_child(btn)

			var cvb := VBoxContainer.new()
			cvb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			cvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cvb.add_theme_constant_override("separation", 3)
			btn.add_child(cvb)

			var head_r := HBoxContainer.new()
			head_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cvb.add_child(head_r)
			var ct := Label.new()
			ct.text = ("%s " % ("★" if is_picked else "◇")) + String(opt["name"])
			ct.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ct.add_theme_font_size_override("font_size", 14)
			ct.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD if is_active_pick else (Color.WHITE if unlocked else UIStyle.TEXT_MUTED))
			head_r.add_child(ct)
			if is_active_pick:
				head_r.add_child(UIStyle.make_pill("✓ 已装配", UIStyle.ACCENT_GOLD, 10))
			elif is_saved_locked:
				head_r.add_child(UIStyle.make_pill("已预存·LV.%d生效" % tier_cap, Color(0.70, 0.58, 0.25), 10))

			var cd := Label.new()
			cd.text = String(opt["desc"])
			cd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cd.add_theme_font_size_override("font_size", 12)
			cd.add_theme_color_override("font_color", Color(0.95, 0.92, 0.82) if is_active_pick else (UIStyle.TEXT_DIM if unlocked else UIStyle.TEXT_MUTED))
			cvb.add_child(cd)
