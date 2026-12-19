class_name LobbyDeployPage
extends MarginContainer

## Online Co-Op Style Ready Room (Killing Floor 2 x Payday 2):
##   - Left:  4-Slot Squad Roster (Player 1 with SVG Perk Crest + Starter Blueprint + Meta Rating, Slots 2-4 Standby)
##   - Center: Live 3D Foundry Hangar Turntable showcasing selected class's signature weapon
##   - Right: Operation Briefing (Arena Intel, Enemy Threat Icons, Difficulty & Mode Cards, DEPLOY CTA)

signal deploy_requested
signal open_perks_requested
signal open_armory_requested

var _turntable: WeaponTurntable3D = null
var _squad_box: VBoxContainer = null
var _weapon_banner_lbl: Label = null
var _weapon_sub_lbl: Label = null
var _diff_btns: Dictionary = {}
var _mode_btns: Dictionary = {}
var _preload_lbl: Label = null

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_theme_constant_override("margin_left", 24)
	add_theme_constant_override("margin_right", 24)
	add_theme_constant_override("margin_top", 16)
	add_theme_constant_override("margin_bottom", 18)
	_build_ui()

func _sm() -> Node:
	return get_node_or_null("/root/SaveManager")

func _build_ui() -> void:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 18)
	add_child(hb)

	# === LEFT COLUMN: 4-Slot Co-Op Squad Roster ===
	var left_vb := VBoxContainer.new()
	left_vb.custom_minimum_size = Vector2(360, 0)
	left_vb.add_theme_constant_override("separation", 10)
	hb.add_child(left_vb)

	var sq_head := PanelContainer.new()
	sq_head.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_CYAN, UIStyle.BG_PANEL, 4, 12, 8))
	left_vb.add_child(sq_head)
	var sq_hb := HBoxContainer.new()
	sq_head.add_child(sq_hb)
	var sq_title := Label.new()
	sq_title.text = "STRIKE SQUAD // 联机战备小队"
	sq_title.add_theme_font_size_override("font_size", 15)
	sq_title.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	sq_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sq_hb.add_child(sq_title)
	sq_hb.add_child(UIStyle.make_pill("1 / 4 READY", UIStyle.ACCENT_MINT, 11))

	_squad_box = VBoxContainer.new()
	_squad_box.add_theme_constant_override("separation", 8)
	_squad_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vb.add_child(_squad_box)

	# Quick shortcut bar under squad
	var quick_hb := HBoxContainer.new()
	quick_hb.add_theme_constant_override("separation", 8)
	left_vb.add_child(quick_hb)
	var b_perk := Button.new()
	b_perk.text = "切换职业 / 天赋"
	b_perk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_button(b_perk, UIStyle.ACCENT_AMBER, 13)
	b_perk.pressed.connect(func(): open_perks_requested.emit())
	quick_hb.add_child(b_perk)

	var b_arm := Button.new()
	b_arm.text = "检视 3D 军械库"
	b_arm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_button(b_arm, UIStyle.ACCENT_CYAN, 13)
	b_arm.pressed.connect(func(): open_armory_requested.emit())
	quick_hb.add_child(b_arm)

	# === CENTER COLUMN: Live 3D Hangar Weapon Stage ===
	var center_pc := PanelContainer.new()
	center_pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(Color(0.04, 0.06, 0.09, 0.96), UIStyle.BORDER_SUBTLE, 2, 8, 2, 2))
	hb.add_child(center_pc)

	var stage_overlay := Control.new()
	stage_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center_pc.add_child(stage_overlay)

	_turntable = WeaponTurntable3D.new()
	_turntable.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_turntable.interactive_orbit = true
	_turntable.auto_spin_speed = 0.42
	stage_overlay.add_child(_turntable)

	# Floating top-left badge over 3D hangar
	var tag_pc := PanelContainer.new()
	tag_pc.position = Vector2(14, 14)
	tag_pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(Color(0.04, 0.07, 0.11, 0.80), UIStyle.ACCENT_AMBER, 1, 5, 10, 6))
	stage_overlay.add_child(tag_pc)
	var tag_vb := VBoxContainer.new()
	tag_vb.add_theme_constant_override("separation", 2)
	tag_pc.add_child(tag_vb)
	var k_lbl := Label.new()
	k_lbl.text = "HANGAR BAY 04 · 专属开局配枪展示（左键拖拽旋转 / 滚轮缩放）"
	k_lbl.add_theme_font_size_override("font_size", 11)
	k_lbl.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	tag_vb.add_child(k_lbl)
	_weapon_banner_lbl = Label.new()
	_weapon_banner_lbl.add_theme_font_size_override("font_size", 20)
	_weapon_banner_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	tag_vb.add_child(_weapon_banner_lbl)
	_weapon_sub_lbl = Label.new()
	_weapon_sub_lbl.add_theme_font_size_override("font_size", 12)
	_weapon_sub_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	tag_vb.add_child(_weapon_sub_lbl)

	# === RIGHT COLUMN: Mission Briefing & Deploy CTA ===
	var right_vb := VBoxContainer.new()
	right_vb.custom_minimum_size = Vector2(380, 0)
	right_vb.add_theme_constant_override("separation", 10)
	hb.add_child(right_vb)

	# Arena Briefing Card
	var map_pc := PanelContainer.new()
	map_pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_AMBER, UIStyle.BG_CARD, 4, 14, 12))
	right_vb.add_child(map_pc)
	var map_vb := VBoxContainer.new()
	map_vb.add_theme_constant_override("separation", 6)
	map_pc.add_child(map_vb)

	var map_h := Label.new()
	map_h.text = "OPERATION: THERMAL FOUNDRY"
	map_h.add_theme_font_size_override("font_size", 17)
	map_h.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
	map_vb.add_child(map_h)

	var map_meta := HBoxContainer.new()
	map_meta.add_theme_constant_override("separation", 6)
	map_vb.add_child(map_meta)
	map_meta.add_child(UIStyle.make_pill("56×56m 双层中庭", UIStyle.ACCENT_CYAN, 11))
	map_meta.add_child(UIStyle.make_pill("6 破拆闸门", UIStyle.ACCENT_CRIMSON, 11))
	map_meta.add_child(UIStyle.make_pill("东侧高架天桥", UIStyle.ACCENT_GOLD, 11))

	var th_lbl := Label.new()
	th_lbl.text = "侦测敌方机核类型："
	th_lbl.add_theme_font_size_override("font_size", 12)
	th_lbl.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	map_vb.add_child(th_lbl)

	var th_row := HBoxContainer.new()
	th_row.add_theme_constant_override("separation", 6)
	map_vb.add_child(th_row)
	for eid in ["drone_swarmer", "riot_walker", "plasma_spitter", "cloak_stalker", "furnace_charger", "colossus_boss"]:
		var ecfg := EnemyCatalog.get_enemy(eid)
		var ic := UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/enemies/enemy_icon_%s.svg" % eid), Vector2(46, 46))
		ic.tooltip_text = "%s (HP %.0f · $%d)" % [String(ecfg["name"]), float(ecfg["hp"]), int(ecfg["cash"])]
		th_row.add_child(ic)

	# Difficulty Selector Card
	var diff_pc := PanelContainer.new()
	diff_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(UIStyle.BG_CARD, UIStyle.BORDER_SUBTLE, 1, 6, 12, 10))
	right_vb.add_child(diff_pc)
	var diff_vb := VBoxContainer.new()
	diff_vb.add_theme_constant_override("separation", 8)
	diff_pc.add_child(diff_vb)

	var dl := Label.new()
	dl.text = "DIFFICULTY // 作战难度"
	dl.add_theme_font_size_override("font_size", 13)
	dl.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	diff_vb.add_child(dl)

	var d_row := HBoxContainer.new()
	d_row.add_theme_constant_override("separation", 6)
	diff_vb.add_child(d_row)
	for dpair in [["standard", "标准\n1.0× 收益", UIStyle.ACCENT_MINT], ["hard", "硬核\n1.2× 收益", UIStyle.ACCENT_AMBER], ["suicidal", "绝境\n1.5× 收益", UIStyle.ACCENT_CRIMSON]]:
		var b := Button.new()
		b.text = dpair[1]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var did: String = dpair[0]
		b.pressed.connect(func(): _select_diff(did))
		d_row.add_child(b)
		_diff_btns[did] = {"btn": b, "col": dpair[2]}

	var ml := Label.new()
	ml.text = "MISSION LENGTH // 波次长度"
	ml.add_theme_font_size_override("font_size", 13)
	ml.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	diff_vb.add_child(ml)

	var m_row := HBoxContainer.new()
	m_row.add_theme_constant_override("separation", 8)
	diff_vb.add_child(m_row)
	for mpair in [["standard_5w", "标准 5 波 + 巨神 Boss"], ["endless", "无尽清剿 Endless"]]:
		var b := Button.new()
		b.text = mpair[1]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var mid: String = mpair[0]
		b.pressed.connect(func(): _select_mode(mid))
		m_row.add_child(b)
		_mode_btns[mid] = b

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vb.add_child(spacer)

	# Preload status indicator
	_preload_lbl = Label.new()
	_preload_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_preload_lbl.add_theme_font_size_override("font_size", 11)
	_preload_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
	right_vb.add_child(_preload_lbl)

	# Big Tactile Deploy CTA
	var deploy_btn := Button.new()
	deploy_btn.text = "▶  READY · DEPLOY TO FOUNDRY"
	deploy_btn.custom_minimum_size = Vector2(0, 62)
	UIStyle.style_cta_button(deploy_btn, UIStyle.ACCENT_AMBER, 19)
	deploy_btn.pressed.connect(func(): deploy_requested.emit())
	right_vb.add_child(deploy_btn)

func _select_diff(did: String) -> void:
	var sm := _sm()
	if sm != null:
		sm.selected_difficulty = did
		sm.write_save()
	refresh()

func _select_mode(mid: String) -> void:
	var sm := _sm()
	if sm != null:
		sm.selected_mode = mid
		sm.write_save()
	refresh()

func _process(_delta: float) -> void:
	var cache := get_node_or_null("/root/AssetCache")
	if cache != null and _preload_lbl != null:
		var prog: float = float(cache.get_preload_progress())
		if prog >= 0.99:
			_preload_lbl.text = "● 3D 场地与 24 武器缓存就绪 · 秒进战斗"
			_preload_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
		else:
			_preload_lbl.text = "◌ 后台预热 3D 资产中... %d%%" % int(round(prog * 100.0))
			_preload_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)

func refresh() -> void:
	var sm := _sm()
	var pid: String = String(sm.selected_perk) if sm != null else "medic"
	var lv: int = int(sm.get_perk_level(pid)) if sm != null else 1
	var pr: int = int(sm.get_perk_prestige(pid)) if sm != null else 0
	var diff: String = String(sm.selected_difficulty) if sm != null else "standard"
	var mode: String = String(sm.selected_mode) if sm != null else "standard_5w"
	var talents: Array = sm.get_selected_talents_array(pid) if sm != null else []
	var meta: Dictionary = sm.get_meta_bonuses(pid) if sm != null else {}

	var perk := PerkCatalog.get_perk(pid)
	var pcol: Color = perk["color"]
	var sig_id := String(perk["signature_weapon"])
	var pmods := PerkCatalog.compute_perk_modifiers(pid, lv, talents, meta, pr)
	var init_mods := {"barrel": int(pmods["free_starter_barrel"]), "magazine": int(pmods["free_starter_mag"]), "optic": 0, "core_mod": 0, "kit": "standard"}
	var sig_eff := WeaponCatalog.resolve_effective_weapon_stats(sig_id, pid, lv, talents, init_mods, meta, pr)

	_turntable.set_weapon(sig_id, pcol)
	_weapon_banner_lbl.text = "%s  [★ %s 专属]" % [String(sig_eff["name"]), String(perk["name"])]
	var ammo_sub := "∞无限挥砍" if String(sig_eff["fire_mode"]) == "melee_slash" else ("弹匣 %d/%d" % [int(sig_eff["mag_size"]), int(sig_eff["max_reserve"])])
	_weapon_sub_lbl.text = "伤害 %.0f×%d  ·  攻速 %.1f/s  ·  %s  ·  爆头 ×%.2f" % [
		float(sig_eff["damage"]), int(sig_eff["pellets"]), float(sig_eff["fire_rate"]),
		ammo_sub, float(sig_eff["headshot_mult"]),
	]

	# Rebuild 4-slot Co-Op Squad Roster
	for c in _squad_box.get_children():
		c.queue_free()

	# Slot 1: Player (Active, detailed visual card)
	var p1 := PanelContainer.new()
	p1.add_theme_stylebox_override("panel", UIStyle.make_accent_card(pcol, UIStyle.BG_CARD_HI, 5, 12, 10))
	_squad_box.add_child(p1)
	var p1_vb := VBoxContainer.new()
	p1_vb.add_theme_constant_override("separation", 8)
	p1.add_child(p1_vb)

	var p1_top := HBoxContainer.new()
	p1_top.add_theme_constant_override("separation", 10)
	p1_vb.add_child(p1_top)
	p1_top.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/perks/perk_%s.svg" % pid), Vector2(56, 56)))

	var p1_info := VBoxContainer.new()
	p1_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p1_top.add_child(p1_info)
	var p1_name := Label.new()
	p1_name.text = "OPERATOR 01  [YOU]"
	p1_name.add_theme_font_size_override("font_size", 15)
	p1_name.add_theme_color_override("font_color", Color.WHITE)
	p1_info.add_child(p1_name)
	var p1_role := Label.new()
	var pr_tag := ("  ★P%d" % pr) if pr > 0 else ""
	p1_role.text = "%s · LV.%d/25%s" % [String(perk["name"]), lv, pr_tag]
	p1_role.add_theme_font_size_override("font_size", 14)
	p1_role.add_theme_color_override("font_color", pcol)
	p1_info.add_child(p1_role)
	var pills := HBoxContainer.new()
	pills.add_theme_constant_override("separation", 6)
	p1_info.add_child(pills)
	pills.add_child(UIStyle.make_pill("HP %d" % int(pmods["max_hp"]), UIStyle.ACCENT_MINT, 11))
	pills.add_child(UIStyle.make_pill("ARM %d" % int(pmods["max_armor"]), UIStyle.ACCENT_CYAN, 11))
	pills.add_child(UIStyle.make_pill("$%d" % (450 + int(meta.get("bonus_start_cash", 0)) + int(pmods["start_cash_bonus"])), UIStyle.ACCENT_GOLD, 11))

	var wpn_row := HBoxContainer.new()
	wpn_row.add_theme_constant_override("separation", 8)
	p1_vb.add_child(wpn_row)
	wpn_row.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/weapons/wpn_icon_%s.svg" % sig_id), Vector2(124, 52)))
	var wpn_meta := VBoxContainer.new()
	wpn_meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wpn_row.add_child(wpn_meta)
	var wl1 := Label.new()
	wl1.text = String(sig_eff["name"])
	wl1.add_theme_font_size_override("font_size", 13)
	wl1.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	wpn_meta.add_child(wl1)
	var wl2 := Label.new()
	wl2.text = "已装配天赋：%d / 5" % talents.size()
	wl2.add_theme_font_size_override("font_size", 12)
	wl2.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	wpn_meta.add_child(wl2)

	# Slots 2-4: Online Co-Op Lobby Standby Slots
	for slot_num in range(2, 5):
		var spc := PanelContainer.new()
		spc.add_theme_stylebox_override("panel", UIStyle.make_panel(Color(0.06, 0.08, 0.12, 0.65), Color(0.20, 0.25, 0.34, 0.55), 1, 5, 12, 10))
		_squad_box.add_child(spc)
		var shb := HBoxContainer.new()
		spc.add_child(shb)
		var sl := Label.new()
		sl.text = "SQUAD SLOT 0%d  —  OPEN / SOLO STANDBY" % slot_num
		sl.add_theme_font_size_override("font_size", 13)
		sl.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		shb.add_child(sl)
		shb.add_child(UIStyle.make_pill("STANDBY", Color(0.45, 0.52, 0.62), 10))

	# Quick 8-Perk Crest Switcher (4x2 grid in Ready Room!)
	var q_pc := PanelContainer.new()
	q_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(UIStyle.BG_PANEL, UIStyle.BORDER_SUBTLE, 1, 6, 10, 8))
	_squad_box.add_child(q_pc)
	var q_vb := VBoxContainer.new()
	q_vb.add_theme_constant_override("separation", 6)
	q_pc.add_child(q_vb)
	var ql := Label.new()
	ql.text = "QUICK PERK SELECT // 快速切换 8 大出战职业"
	ql.add_theme_font_size_override("font_size", 11)
	ql.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	q_vb.add_child(ql)
	var q_grid := GridContainer.new()
	q_grid.columns = 4
	q_grid.add_theme_constant_override("h_separation", 6)
	q_grid.add_theme_constant_override("v_separation", 6)
	q_vb.add_child(q_grid)
	for qpid in PerkCatalog.PERK_ORDER:
		var qpk := PerkCatalog.get_perk(qpid)
		var qb := Button.new()
		qb.icon = UIStyle.load_icon("res://assets/ui/perks/perk_%s.svg" % qpid)
		qb.expand_icon = true
		qb.custom_minimum_size = Vector2(44, 42)
		qb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var qpr := int(sm.get_perk_prestige(qpid)) if sm != null else 0
		qb.tooltip_text = "%s (LV.%d%s)" % [String(qpk["name"]), int(sm.get_perk_level(qpid)) if sm != null else 1, (" ★P%d" % qpr) if qpr > 0 else ""]
		UIStyle.style_button(qb, qpk["color"] if qpid == pid else Color(0.28, 0.34, 0.44), 11)
		var p_cap: String = qpid
		qb.pressed.connect(func():
			var s := _sm()
			if s != null:
				s.selected_perk = p_cap
				s.write_save()
			refresh()
		)
		q_grid.add_child(qb)

	# Style Difficulty & Mode toggles
	for did in _diff_btns.keys():
		var info: Dictionary = _diff_btns[did]
		var btn: Button = info["btn"]
		var col: Color = info["col"]
		UIStyle.style_button(btn, col if did == diff else Color(0.32, 0.38, 0.48), 12)
	for mid in _mode_btns.keys():
		var btn: Button = _mode_btns[mid]
		UIStyle.style_button(btn, UIStyle.ACCENT_CYAN if mid == mode else Color(0.32, 0.38, 0.48), 13)
