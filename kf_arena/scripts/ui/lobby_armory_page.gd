class_name LobbyArmoryPage
extends MarginContainer

## Dedicated 24-Weapon 3D Armory & Gunsmith Preview Page:
##   - Top Filter Bar: ALL(24) / SIDEARM / MELEE / SMG / AR / SHOTGUN / SNIPER / SPECIAL
##   - Left:  2-Column Visual Blueprint Grid (SVG Weapon Silhouette + Price + Tier Badge)
##   - Right: Live Interactive 3D Weapon Turntable (drag orbit + zoom),
##            8-Class Compatibility Strip, SINGLE-ROW DUAL-COLOR OVERLAID STAT BARS
##            (base/off-perk vs active class + Gunsmith protruding bonus!),
##            and Interactive 4-Track + 5-Conversion-Kit Gunsmith Simulator!

var _filter_cat: String = "all"
var _selected_wid: String = "med_dart_pistol"
var _sim_mods: Dictionary = {"barrel": 0, "magazine": 0, "optic": 0, "core_mod": 0, "kit": "standard"}

var _filter_btns: Dictionary = {}
var _grid_box: GridContainer = null
var _turntable: WeaponTurntable3D = null
var _wpn_title_lbl: Label = null
var _wpn_sub_lbl: Label = null
var _synergy_row: HBoxContainer = null
var _stats_box: VBoxContainer = null
var _mod_sim_row: HBoxContainer = null
var _kit_sim_row: HBoxContainer = null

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
	var root_vb := VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 10)
	add_child(root_vb)

	# Category Filter Bar (28 weapons across 7 categories)
	var fhb := HBoxContainer.new()
	fhb.add_theme_constant_override("separation", 6)
	root_vb.add_child(fhb)
	for fpair in [
		["all", "ALL (28)"],
		["sidearm", "副手 (11)"],
		["melee", "近战 MELEE (3)"],
		["smg", "冲锋 (2)"],
		["ar", "步枪/机枪 (5)"],
		["shotgun", "霰弹 (2)"],
		["sniper", "狙击 (2)"],
		["launcher", "重武 SPECIAL (3)"],
	]:
		var b := Button.new()
		b.text = fpair[1]
		var fid: String = fpair[0]
		b.pressed.connect(func(): _filter_cat = fid; refresh())
		fhb.add_child(b)
		_filter_btns[fid] = b

	var main_hb := HBoxContainer.new()
	main_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_hb.add_theme_constant_override("separation", 14)
	root_vb.add_child(main_hb)

	# Left: 2-Column Visual Weapon Card Grid
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(530, 0)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 0.92
	main_hb.add_child(scroll)

	_grid_box = GridContainer.new()
	_grid_box.columns = 2
	_grid_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid_box.add_theme_constant_override("h_separation", 8)
	_grid_box.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_grid_box)

	# Right: 3D Turntable + Dual-Color Overlaid Bars + Gunsmith Simulator
	var right_vb := VBoxContainer.new()
	right_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vb.size_flags_stretch_ratio = 1.18
	right_vb.add_theme_constant_override("separation", 8)
	main_hb.add_child(right_vb)

	# 3D Showcase Frame
	var stage_pc := PanelContainer.new()
	stage_pc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_pc.custom_minimum_size = Vector2(0, 240)
	stage_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(Color(0.04, 0.06, 0.09, 0.96), UIStyle.ACCENT_CYAN * Color(1, 1, 1, 0.6), 2, 8, 2, 2))
	right_vb.add_child(stage_pc)

	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_pc.add_child(overlay)

	_turntable = WeaponTurntable3D.new()
	_turntable.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_turntable.interactive_orbit = true
	_turntable.auto_spin_speed = 0.55
	overlay.add_child(_turntable)

	var top_ov := PanelContainer.new()
	top_ov.position = Vector2(12, 12)
	top_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_ov.add_theme_stylebox_override("panel", UIStyle.make_panel(Color(0.04, 0.07, 0.11, 0.82), UIStyle.BORDER_SUBTLE, 1, 5, 10, 6))
	overlay.add_child(top_ov)
	var tov_vb := VBoxContainer.new()
	tov_vb.add_theme_constant_override("separation", 2)
	top_ov.add_child(tov_vb)
	_wpn_title_lbl = Label.new()
	_wpn_title_lbl.add_theme_font_size_override("font_size", 19)
	_wpn_title_lbl.add_theme_color_override("font_color", Color.WHITE)
	tov_vb.add_child(_wpn_title_lbl)
	_wpn_sub_lbl = Label.new()
	_wpn_sub_lbl.add_theme_font_size_override("font_size", 11)
	_wpn_sub_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	tov_vb.add_child(_wpn_sub_lbl)

	# 8-Class Compatibility Crest Strip
	var syn_pc := PanelContainer.new()
	syn_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(UIStyle.BG_CARD, UIStyle.BORDER_SUBTLE, 1, 6, 10, 6))
	right_vb.add_child(syn_pc)
	var syn_hb := HBoxContainer.new()
	syn_hb.add_theme_constant_override("separation", 8)
	syn_pc.add_child(syn_hb)
	var syn_l := Label.new()
	syn_l.text = "10职业适配："
	syn_l.add_theme_font_size_override("font_size", 11)
	syn_l.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	syn_hb.add_child(syn_l)
	_synergy_row = HBoxContainer.new()
	_synergy_row.add_theme_constant_override("separation", 5)
	_synergy_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	syn_hb.add_child(_synergy_row)

	# Dual-Color Stat Bars Card
	var st_pc := PanelContainer.new()
	st_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(UIStyle.BG_CARD, UIStyle.BORDER_SUBTLE, 1, 6, 14, 9))
	right_vb.add_child(st_pc)
	_stats_box = VBoxContainer.new()
	_stats_box.add_theme_constant_override("separation", 5)
	st_pc.add_child(_stats_box)

	# Interactive Gunsmith Mod + Conversion Kit Simulator
	var mod_pc := PanelContainer.new()
	mod_pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_AMBER, UIStyle.BG_CARD, 4, 12, 8))
	right_vb.add_child(mod_pc)
	var m_vb := VBoxContainer.new()
	m_vb.add_theme_constant_override("separation", 6)
	mod_pc.add_child(m_vb)
	var m_top := HBoxContainer.new()
	m_vb.add_child(m_top)
	var ml := Label.new()
	ml.text = "GUNSMITH SIMULATOR // 4轨强化 + 5种特化改装套件预览"
	ml.add_theme_font_size_override("font_size", 12)
	ml.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
	ml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_top.add_child(ml)
	var rst := Button.new()
	rst.text = "重置"
	UIStyle.style_button(rst, Color(0.45, 0.52, 0.62), 11)
	rst.pressed.connect(func():
		_sim_mods = {"barrel": 0, "magazine": 0, "optic": 0, "core_mod": 0, "kit": "standard"}
		_refresh_inspector()
	)
	m_top.add_child(rst)

	_mod_sim_row = HBoxContainer.new()
	_mod_sim_row.add_theme_constant_override("separation", 6)
	m_vb.add_child(_mod_sim_row)

	_kit_sim_row = HBoxContainer.new()
	_kit_sim_row.add_theme_constant_override("separation", 6)
	m_vb.add_child(_kit_sim_row)

func refresh() -> void:
	for fid in _filter_btns.keys():
		UIStyle.style_button(_filter_btns[fid], UIStyle.ACCENT_AMBER if fid == _filter_cat else Color(0.32, 0.38, 0.48), 11)
	_rebuild_grid()
	_refresh_inspector()

func _tier_color(tier: String) -> Color:
	match tier:
		"signature": return UIStyle.ACCENT_GOLD
		"on_perk": return UIStyle.ACCENT_MINT
		"hybrid": return UIStyle.ACCENT_PURPLE
		"off_perk_signature": return UIStyle.ACCENT_CRIMSON
		_: return UIStyle.BORDER_SUBTLE

func _rebuild_grid() -> void:
	var sm := _sm()
	var pid: String = String(sm.selected_perk) if sm != null else "medic"
	var lv: int = int(sm.get_perk_level(pid)) if sm != null else 1
	var pr: int = int(sm.get_perk_prestige(pid)) if sm != null else 0
	var talents: Array = sm.get_selected_talents_array(pid) if sm != null else []
	var meta: Dictionary = sm.get_meta_bonuses(pid) if sm != null else {}

	for c in _grid_box.get_children():
		c.queue_free()

	for wid in WeaponCatalog.WEAPON_ORDER:
		var eff := WeaponCatalog.resolve_effective_weapon_stats(wid, pid, lv, talents, {}, meta, pr)
		if _filter_cat != "all" and String(eff["category"]) != _filter_cat:
			continue
		var tier := String(eff["proficiency_tier"])
		var tcol := _tier_color(tier)
		var is_sel := (wid == _selected_wid)

		var pc := PanelContainer.new()
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(
			UIStyle.ACCENT_CYAN if is_sel else tcol,
			UIStyle.BG_CARD_HI if is_sel else UIStyle.BG_CARD,
			4 if is_sel else 2, 8, 6
		))
		_grid_box.add_child(pc)

		var btn := Button.new()
		btn.flat = true
		btn.custom_minimum_size = Vector2(0, 108)
		btn.pressed.connect(func():
			_selected_wid = wid
			_sim_mods = {"barrel": 0, "magazine": 0, "optic": 0, "core_mod": 0, "kit": "standard"}
			refresh()
		)
		pc.add_child(btn)

		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 3)
		btn.add_child(vb)

		var top_r := HBoxContainer.new()
		top_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(top_r)
		var nl := Label.new()
		nl.text = String(eff["name"])
		nl.add_theme_font_size_override("font_size", 13)
		nl.add_theme_color_override("font_color", Color.WHITE if is_sel else UIStyle.TEXT_MAIN)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_r.add_child(nl)
		var pl := Label.new()
		pl.text = "$%d" % int(eff["price"])
		pl.add_theme_font_size_override("font_size", 12)
		pl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
		top_r.add_child(pl)

		var ic := UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/weapons/wpn_icon_%s.svg" % wid), Vector2(0, 56))
		ic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_child(ic)

		var bot_r := HBoxContainer.new()
		bot_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(bot_r)
		var cl := Label.new()
		cl.text = String(eff["category"]).to_upper()
		cl.add_theme_font_size_override("font_size", 10)
		cl.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
		cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bot_r.add_child(cl)
		var tl := Label.new()
		tl.text = String(eff["tier_label"])
		tl.add_theme_font_size_override("font_size", 10)
		tl.add_theme_color_override("font_color", tcol if tier != "neutral" else UIStyle.TEXT_DIM)
		bot_r.add_child(tl)

func _refresh_inspector() -> void:
	var sm := _sm()
	var pid: String = String(sm.selected_perk) if sm != null else "medic"
	var lv: int = int(sm.get_perk_level(pid)) if sm != null else 1
	var pr: int = int(sm.get_perk_prestige(pid)) if sm != null else 0
	var talents: Array = sm.get_selected_talents_array(pid) if sm != null else []
	var meta: Dictionary = sm.get_meta_bonuses(pid) if sm != null else {}

	var raw_w := WeaponCatalog.get_weapon(_selected_wid)
	var sig_p := String(raw_w.get("signature_perk", ""))
	# Reference Baseline = Off-Perk Lv.1 (no mods) so Dual-Color bars clearly show protruding Class+Mod bonuses on ONE line!
	var ref_pid := _pick_neutral_ref_perk(raw_w)
	var ref_eff := WeaponCatalog.resolve_effective_weapon_stats(_selected_wid, ref_pid, 1, [], {}, {}, 0)
	var mod_eff := WeaponCatalog.resolve_effective_weapon_stats(_selected_wid, pid, lv, talents, _sim_mods, meta, pr)

	var tier := String(mod_eff["proficiency_tier"])
	var tcol := _tier_color(tier) if tier != "neutral" else UIStyle.ACCENT_CYAN
	var perk_name := String(PerkCatalog.get_perk(pid)["name"])

	_turntable.set_weapon(_selected_wid, tcol)
	_wpn_title_lbl.text = "%s   [$%d]" % [String(mod_eff["name"]), int(mod_eff["price"])]
	var slot_txt: String = String({"secondary": "[1] 副手", "primary": "[2] 主手", "special": "[3] 特殊"}.get(String(mod_eff["slot"]), ""))
	_wpn_sub_lbl.text = "%s · %s · %s (%s)  |  拖拽旋转 3D 模型" % [slot_txt, String(mod_eff["category"]).to_upper(), String(mod_eff["tier_label"]), perk_name]

	# Rebuild 8-class compatibility strip
	for c in _synergy_row.get_children():
		c.queue_free()
	var pref_ps: Array = raw_w.get("preferred_perks", [])
	for cpid in PerkCatalog.PERK_ORDER:
		var perk := PerkCatalog.get_perk(cpid)
		var is_sig := (sig_p == cpid)
		var is_pref := pref_ps.has(cpid)
		var is_hybrid := (cpid == "freelancer" and not is_sig)
		var is_pen := (sig_p != "" and sig_p != cpid and not is_hybrid)
		var border := UIStyle.ACCENT_GOLD if is_sig else (UIStyle.ACCENT_MINT if is_pref else (UIStyle.ACCENT_PURPLE if is_hybrid else (UIStyle.ACCENT_CRIMSON if is_pen else Color(0.22, 0.26, 0.34))))
		var pill := PanelContainer.new()
		pill.add_theme_stylebox_override("panel", UIStyle.make_panel(
			Color(border.r * 0.16, border.g * 0.16, border.b * 0.16, 0.9), border,
			2 if (cpid == pid or is_sig) else 1, 4, 4, 3
		))
		pill.tooltip_text = "%s：%s" % [String(perk["name"]), "★专属满性能" if is_sig else ("◆职业适配+10%" if is_pref else ("◈佣兵跨职通才" if is_hybrid else ("⚠非专属受限" if is_pen else "通用可用")))]
		var phb := HBoxContainer.new()
		phb.add_theme_constant_override("separation", 2)
		pill.add_child(phb)
		phb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/perks/perk_%s.svg" % cpid), Vector2(20, 20)))
		var st := Label.new()
		st.text = "★" if is_sig else ("◆" if is_pref else ("◈" if is_hybrid else ("⚠" if is_pen else "·")))
		st.add_theme_font_size_override("font_size", 11)
		st.add_theme_color_override("font_color", border)
		phb.add_child(st)
		_synergy_row.add_child(pill)

	# Single-Row Dual-Color Overlaid Stat Bars (Base/Off-Perk vs Active Perk + Mods!)
	for c in _stats_box.get_children():
		c.queue_free()

	var leg_hb := HBoxContainer.new()
	leg_hb.add_theme_constant_override("separation", 10)
	_stats_box.add_child(leg_hb)
	var leg_l := Label.new()
	leg_l.text = "双色叠加数值对比（当前职业：%s · LV.%d）" % [perk_name, lv]
	leg_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	leg_l.add_theme_font_size_override("font_size", 11)
	leg_l.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	leg_hb.add_child(leg_l)
	leg_hb.add_child(UIStyle.make_pill("■ 非本职/基准", Color(0.42, 0.58, 0.78), 10))
	leg_hb.add_child(UIStyle.make_pill("■ 本职/改枪突出", UIStyle.ACCENT_GOLD, 10))
	if tier == "off_perk_signature":
		leg_hb.add_child(UIStyle.make_pill("■ 非本职衰减", UIStyle.ACCENT_CRIMSON, 10))

	var r_dmg := float(ref_eff["damage"]) * float(ref_eff["pellets"])
	var m_dmg := float(mod_eff["damage"]) * float(mod_eff["pellets"])
	var d_dmg := _fmt_delta(m_dmg - r_dmg, 0)
	var dmg_lbl := "%.0f×%d" % [float(mod_eff["damage"]), int(mod_eff["pellets"])] if int(mod_eff["pellets"]) > 1 else "%.0f" % m_dmg
	_stats_box.add_child(UIStyle.make_dual_bar_row("单发伤害", r_dmg, m_dmg, maxf(420.0, m_dmg), dmg_lbl, d_dmg, Color(0.36, 0.54, 0.74), UIStyle.ACCENT_GOLD))

	var r_fr := float(ref_eff["fire_rate"])
	var m_fr := float(mod_eff["fire_rate"])
	_stats_box.add_child(UIStyle.make_dual_bar_row("攻速/射速", r_fr, m_fr, maxf(18.0, m_fr), "%.1f /s" % m_fr, _fmt_delta(m_fr - r_fr, 1), Color(0.36, 0.54, 0.74), UIStyle.ACCENT_CYAN))

	if String(mod_eff["fire_mode"]) == "melee_slash":
		var r_rng := float(ref_eff["range"])
		var m_rng := float(mod_eff["range"])
		_stats_box.add_child(UIStyle.make_dual_bar_row("挥砍距离", r_rng, m_rng, 6.0, "%.1fm (∞无限)" % m_rng, _fmt_delta(m_rng - r_rng, 1), Color(0.36, 0.54, 0.74), UIStyle.ACCENT_MINT))
	else:
		var r_mag := float(ref_eff["mag_size"])
		var m_mag := float(mod_eff["mag_size"])
		_stats_box.add_child(UIStyle.make_dual_bar_row("弹匣容量", r_mag, m_mag, maxf(120.0, m_mag), "%d / %d" % [int(m_mag), int(mod_eff["max_reserve"])], _fmt_delta(m_mag - r_mag, 0), Color(0.36, 0.54, 0.74), UIStyle.ACCENT_MINT))

	var r_hs := float(ref_eff["headshot_mult"])
	var m_hs := float(mod_eff["headshot_mult"])
	_stats_box.add_child(UIStyle.make_dual_bar_row("爆头倍率", r_hs, m_hs, 3.4, "×%.2f" % m_hs, _fmt_delta(m_hs - r_hs, 2), Color(0.36, 0.54, 0.74), UIStyle.ACCENT_GOLD))

	if String(mod_eff["fire_mode"]) != "melee_slash":
		var r_rl := float(ref_eff["reload_time"])
		var m_rl := float(mod_eff["reload_time"])
		var d_rl := ("(%.2fs)" % (m_rl - r_rl)) if absf(m_rl - r_rl) >= 0.03 else ""
		_stats_box.add_child(UIStyle.make_dual_bar_row("换弹速度", r_rl, m_rl, 3.8, "%.2fs" % m_rl, d_rl, Color(0.36, 0.54, 0.74), UIStyle.ACCENT_MINT, UIStyle.ACCENT_CRIMSON, false))

	if float(mod_eff["blast_radius"]) > 0.0:
		_stats_box.add_child(UIStyle.make_dual_bar_row("爆炸半径", float(ref_eff["blast_radius"]), float(mod_eff["blast_radius"]), 11.0, "%.1fm" % float(mod_eff["blast_radius"]), _fmt_delta(float(mod_eff["blast_radius"]) - float(ref_eff["blast_radius"]), 1), Color(0.36, 0.54, 0.74), UIStyle.ACCENT_AMBER))
	elif float(mod_eff["heal_amount"]) > 0.0:
		_stats_box.add_child(UIStyle.make_dual_bar_row("治疗镖量", float(ref_eff["heal_amount"]), float(mod_eff["heal_amount"]), 80.0, "+%.0f HP" % float(mod_eff["heal_amount"]), _fmt_delta(float(mod_eff["heal_amount"]) - float(ref_eff["heal_amount"]), 0), Color(0.36, 0.54, 0.74), UIStyle.ACCENT_MINT))
	else:
		_stats_box.add_child(UIStyle.make_dual_bar_row("穿透/清群", float(ref_eff["penetration"]), float(mod_eff["penetration"]), 8.0, "%.1f" % float(mod_eff["penetration"]), _fmt_delta(float(mod_eff["penetration"]) - float(ref_eff["penetration"]), 1), Color(0.36, 0.54, 0.74), UIStyle.ACCENT_PURPLE))

	if String(mod_eff["penalty_note"]) != "":
		var pl := Label.new()
		pl.text = "⚠ 当前职业惩罚：%s" % String(mod_eff["penalty_note"])
		pl.add_theme_font_size_override("font_size", 11)
		pl.add_theme_color_override("font_color", UIStyle.ACCENT_CRIMSON)
		_stats_box.add_child(pl)

	# 4-Track Mod Simulator Buttons
	for c in _mod_sim_row.get_children():
		c.queue_free()
	var ico_map := {"barrel": "mod_barrel", "magazine": "mod_magazine", "optic": "mod_optic", "core_mod": "mod_core"}
	var short_names := {"barrel": "枪管/刃口", "magazine": "扩容/动力", "optic": "精密/平衡", "core_mod": "机核超频"}
	for track in ["barrel", "magazine", "optic", "core_mod"]:
		var tinfo: Dictionary = WeaponCatalog.MOD_TRACKS[track]
		var clv: int = int(_sim_mods.get(track, 0))
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.text = "%s\nLv.%d/3" % [String(short_names[track]), clv]
		b.icon = UIStyle.load_icon("res://assets/ui/icons/ico_%s.svg" % ico_map[track])
		b.expand_icon = true
		b.custom_minimum_size = Vector2(0, 42)
		b.tooltip_text = String(tinfo["desc"])
		UIStyle.style_button(b, UIStyle.ACCENT_GOLD if clv > 0 else Color(0.35, 0.42, 0.54), 11)
		var tk: String = track
		b.pressed.connect(func():
			_sim_mods[tk] = (int(_sim_mods[tk]) + 1) % 4
			_refresh_inspector()
		)
		_mod_sim_row.add_child(b)

	# 5-Conversion-Kit Simulator Row!
	for c in _kit_sim_row.get_children():
		c.queue_free()
	var cur_kit := String(_sim_mods.get("kit", "standard"))
	for kid in WeaponCatalog.CONVERSION_KIT_ORDER:
		var kinfo: Dictionary = WeaponCatalog.CONVERSION_KITS[kid]
		var is_k := (kid == cur_kit)
		var kb := Button.new()
		kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kb.text = String(kinfo["name"]) + ("" if int(kinfo["price"]) == 0 else " $%d" % int(kinfo["price"]))
		kb.tooltip_text = String(kinfo["desc"])
		UIStyle.style_button(kb, kinfo["color"] if is_k else Color(0.30, 0.36, 0.46), 11)
		var kcap: String = kid
		kb.pressed.connect(func():
			_sim_mods["kit"] = kcap
			_refresh_inspector()
		)
		_kit_sim_row.add_child(kb)

func _pick_neutral_ref_perk(raw_w: Dictionary) -> String:
	var sig_p := String(raw_w.get("signature_perk", ""))
	var pref_ps: Array = raw_w.get("preferred_perks", [])
	for cand in ["medic", "breacher", "marksman", "demo", "pyro", "phantom", "berserker", "engineer", "strider"]:
		if cand != sig_p and not pref_ps.has(cand):
			return cand
	return "medic" if sig_p != "medic" else "breacher"

func _fmt_delta(diff: float, decimals: int) -> String:
	if absf(diff) < (0.5 if decimals == 0 else 0.02):
		return ""
	var sign_s := "+" if diff > 0.0 else ""
	if decimals == 0:
		return "(%s%.0f)" % [sign_s, diff]
	elif decimals == 1:
		return "(%s%.1f)" % [sign_s, diff]
	return "(%s%.2f)" % [sign_s, diff]
