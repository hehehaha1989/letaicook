class_name TowerCommandUI
extends Control

## Zero-Friction Dual-Mode Tower Command Overlay (V6):
##   - [F] Field Ops Quick Popup: Build/Upgrade/Branch/Target/Sell aimed pad without leaving FPS flow!
##   - [Tab] Tactical Overhead Command Bar: Full-map click-to-manage pads + Global Overclock + Next Wave!

signal closed
signal exit_tactical_requested
signal next_wave_requested
signal open_trader_requested

var td_mgr: TowerDefenseManager = null
var economy: EconomyManager = null
var wave_director: WaveDirector = null

var _top_bar: PanelContainer = null
var _top_info_lbl: Label = null
var _overclock_btn: Button = null
var _next_wave_btn: Button = null

var _pad_panel: PanelContainer = null
var _pad_title_lbl: Label = null
var _pad_content_vb: VBoxContainer = null
var _active_pad_id: String = ""
var _is_overhead_mode: bool = false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()

func bind(p_td: TowerDefenseManager, p_econ: EconomyManager, p_wd: WaveDirector) -> void:
	td_mgr = p_td
	economy = p_econ
	wave_director = p_wd

func _build_ui() -> void:
	# Top Bar (visible in [Tab] Tactical Overhead Command View)
	_top_bar = PanelContainer.new()
	_top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_top_bar.offset_left = 20; _top_bar.offset_right = -20; _top_bar.offset_top = 14; _top_bar.offset_bottom = 72
	_top_bar.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_CYAN, Color(0.05, 0.08, 0.13, 0.94), 4, 16, 10))
	_top_bar.visible = false
	add_child(_top_bar)

	var thb := HBoxContainer.new()
	thb.add_theme_constant_override("separation", 12)
	_top_bar.add_child(thb)

	var ttitle := Label.new()
	ttitle.text = "🛰 TACTICAL COMMAND // 战术俯瞰指挥沙盘（左键点选地图任意基座）"
	ttitle.add_theme_font_size_override("font_size", 16)
	ttitle.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	thb.add_child(ttitle)

	_top_info_lbl = Label.new()
	_top_info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_top_info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_top_info_lbl.add_theme_font_size_override("font_size", 15)
	_top_info_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	thb.add_child(_top_info_lbl)

	_overclock_btn = Button.new()
	_overclock_btn.text = "⚡ 全塔超频 ($260)"
	UIStyle.style_button(_overclock_btn, UIStyle.ACCENT_AMBER, 13)
	_overclock_btn.pressed.connect(func():
		if td_mgr != null and td_mgr.global_overclock_all_towers(260):
			refresh_ui()
	)
	thb.add_child(_overclock_btn)

	var tr_btn := Button.new()
	tr_btn.text = "🛒 军火/WMD [B]"
	UIStyle.style_button(tr_btn, UIStyle.ACCENT_GOLD, 13)
	tr_btn.pressed.connect(func(): open_trader_requested.emit())
	thb.add_child(tr_btn)

	_next_wave_btn = Button.new()
	_next_wave_btn.text = "▶ 发起下一波 [Enter]"
	UIStyle.style_cta_button(_next_wave_btn, UIStyle.ACCENT_MINT, 13)
	_next_wave_btn.pressed.connect(func(): next_wave_requested.emit())
	thb.add_child(_next_wave_btn)

	var back_btn := Button.new()
	back_btn.text = "返回第一人称 [Tab]"
	UIStyle.style_button(back_btn, UIStyle.ACCENT_CYAN, 13)
	back_btn.pressed.connect(func(): exit_tactical_requested.emit())
	thb.add_child(back_btn)

	# Pad Action Card (anchored Bottom-Center in overhead mode, Center in [F] field ops!)
	_pad_panel = PanelContainer.new()
	_pad_panel.custom_minimum_size = Vector2(760, 290)
	_pad_panel.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_GOLD, Color(0.05, 0.08, 0.13, 0.96), 4, 16, 12))
	_pad_panel.visible = false
	add_child(_pad_panel)

	var pvb := VBoxContainer.new()
	pvb.add_theme_constant_override("separation", 10)
	_pad_panel.add_child(pvb)

	var phb := HBoxContainer.new()
	pvb.add_child(phb)
	_pad_title_lbl = Label.new()
	_pad_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pad_title_lbl.add_theme_font_size_override("font_size", 17)
	_pad_title_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	phb.add_child(_pad_title_lbl)

	var pclose := Button.new()
	pclose.text = "关闭 [F / Esc]"
	UIStyle.style_button(pclose, UIStyle.ACCENT_CRIMSON, 12)
	pclose.pressed.connect(func(): close_pad_panel())
	phb.add_child(pclose)

	_pad_content_vb = VBoxContainer.new()
	_pad_content_vb.add_theme_constant_override("separation", 8)
	pvb.add_child(_pad_content_vb)

func open_for_pad(pad_id: String, overhead_mode: bool) -> void:
	_active_pad_id = pad_id
	_is_overhead_mode = overhead_mode
	visible = true
	_top_bar.visible = overhead_mode
	_pad_panel.visible = (pad_id != "")
	_position_pad_panel()
	refresh_ui()

func set_overhead_only() -> void:
	_is_overhead_mode = true
	_active_pad_id = ""
	visible = true
	_top_bar.visible = true
	_pad_panel.visible = false
	refresh_ui()

func close_pad_panel() -> void:
	_active_pad_id = ""
	_pad_panel.visible = false
	if not _is_overhead_mode:
		visible = false
		closed.emit()

func close_all() -> void:
	_active_pad_id = ""
	_is_overhead_mode = false
	_top_bar.visible = false
	_pad_panel.visible = false
	visible = false

func _position_pad_panel() -> void:
	if _pad_panel == null:
		return
	var vp := get_viewport_rect().size
	var w := minf(840.0, vp.x - 40.0)
	var h := 320.0
	_pad_panel.size = Vector2(w, h)
	if _is_overhead_mode:
		_pad_panel.position = Vector2((vp.x - w) * 0.5, vp.y - h - 22.0)
	else:
		_pad_panel.position = Vector2((vp.x - w) * 0.5, (vp.y - h) * 0.5)

func refresh_ui() -> void:
	if td_mgr == null or economy == null:
		return
	if _top_bar.visible:
		var can_start := (wave_director != null and (wave_director.state == WaveDirector.State.TRADER_INTERMISSION or wave_director.state == WaveDirector.State.PREP))
		var intel := ("  |  " + wave_director.get_next_wave_intel_summary()) if can_start else ""
		_top_info_lbl.text = "🛡 核心 %d/%d  |  💰 $%d  |  🗼 %d/14%s" % [
			td_mgr.core_hp, TowerDefenseManager.MAX_CORE_HP, economy.cash, td_mgr.get_built_tower_count(), intel
		]
		_overclock_btn.disabled = (economy.cash < 260 or td_mgr.get_built_tower_count() <= 0)
		_next_wave_btn.visible = can_start
		if can_start:
			_next_wave_btn.text = "▶ 发起第 %d 波 [Enter]" % wave_director.get_upcoming_wave_number()

	if _active_pad_id == "" or not td_mgr.pads.has(_active_pad_id):
		return

	var info: Dictionary = td_mgr.pads[_active_pad_id]
	var tw: DefenseTower = info["tower"]
	for c in _pad_content_vb.get_children():
		c.queue_free()

	if not is_instance_valid(tw):
		_pad_title_lbl.text = "基座 [%s · %s] — 选择建造辅助防御塔 (现金 $%d)" % [_active_pad_id, String(info["label"]), economy.cash]
		var grid := GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		_pad_content_vb.add_child(grid)
		var hotkey_i := 1
		for tid in TowerCatalog.TOWER_ORDER:
			var cfg := TowerCatalog.get_tower(tid)
			var cost := int(cfg["base_cost"])
			var acc: Color = cfg["accent"]
			var card := PanelContainer.new()
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card.add_theme_stylebox_override("panel", UIStyle.make_accent_card(acc, UIStyle.BG_CARD, 4, 8, 6))
			grid.add_child(card)
			var cvb := VBoxContainer.new()
			cvb.add_theme_constant_override("separation", 4)
			card.add_child(cvb)
			var top := HBoxContainer.new()
			top.add_theme_constant_override("separation", 6)
			cvb.add_child(top)
			top.add_child(UIStyle.make_icon_rect(UIStyle.load_icon(String(cfg["icon_svg"])), Vector2(40, 40)))
			var ivb := VBoxContainer.new()
			ivb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			top.add_child(ivb)
			var nl := Label.new()
			nl.text = "[%d] %s" % [hotkey_i, String(cfg["name"])]
			nl.add_theme_font_size_override("font_size", 13)
			nl.add_theme_color_override("font_color", acc)
			ivb.add_child(nl)
			var rl := Label.new()
			rl.text = "%s · 射程 %.0fm" % [String(cfg["role_tag"]), float(cfg["range"])]
			rl.add_theme_font_size_override("font_size", 10)
			rl.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
			ivb.add_child(rl)

			var dl := Label.new()
			dl.text = String(cfg["desc"])
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			dl.add_theme_font_size_override("font_size", 10)
			dl.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
			cvb.add_child(dl)

			var btn := Button.new()
			btn.text = "建造  $%d" % cost
			btn.disabled = economy.cash < cost
			UIStyle.style_button(btn, acc, 12)
			var t_cap: String = tid
			var p_cap: String = _active_pad_id
			btn.pressed.connect(func():
				if td_mgr.build_tower_on_pad(p_cap, t_cap):
					refresh_ui()
					if not _is_overhead_mode:
						close_pad_panel()
			)
			cvb.add_child(btn)
			hotkey_i += 1
	else:
		var st := tw.stats
		var acc: Color = st["accent"]
		var b_suf := (" · ★" + String(st["branch_name"])) if tw.branch_key != "" else ""
		_pad_title_lbl.text = "[%s] %s  Lv.%d/3%s  (累计击杀 %d · 现金 $%d)" % [_active_pad_id, String(st["name"]), tw.level, b_suf, tw.kills, economy.cash]

		var head_hb := HBoxContainer.new()
		head_hb.add_theme_constant_override("separation", 12)
		_pad_content_vb.add_child(head_hb)
		head_hb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon(String(st["icon_svg"])), Vector2(56, 56)))
		var stat_vb := VBoxContainer.new()
		stat_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head_hb.add_child(stat_vb)
		var sl1 := Label.new()
		sl1.text = "射程 %.0fm  |  伤害 %.0f  |  攻速 %.1f/s  |  目标优先级：%s" % [
			float(st["range"]), float(st["damage"]), float(st["fire_rate"]),
			String(TowerCatalog.TARGET_MODE_LABELS.get(tw.target_mode, tw.target_mode)),
		]
		sl1.add_theme_font_size_override("font_size", 13)
		sl1.add_theme_color_override("font_color", Color.WHITE)
		stat_vb.add_child(sl1)
		var sl2 := Label.new()
		sl2.text = String(st["desc"])
		sl2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sl2.add_theme_font_size_override("font_size", 11)
		sl2.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
		stat_vb.add_child(sl2)

		var p_cap := _active_pad_id
		# Upgrade / Kingdom Rush T3 Branching Row
		if tw.level == 1:
			var up_cost := TowerCatalog.get_upgrade_cost(tw.tower_id, 1)
			var up_btn := Button.new()
			up_btn.text = "⬆ 升级至 Lv.2  ($%d)  —  +45%%威力 / +18%%攻速 / +2.2m射程" % up_cost
			up_btn.disabled = economy.cash < up_cost
			UIStyle.style_cta_button(up_btn, UIStyle.ACCENT_MINT, 14)
			up_btn.pressed.connect(func():
				if td_mgr.upgrade_tower_on_pad(p_cap):
					refresh_ui()
			)
			_pad_content_vb.add_child(up_btn)
		elif tw.level == 2:
			var up_cost := TowerCatalog.get_upgrade_cost(tw.tower_id, 2)
			var br_hb := HBoxContainer.new()
			br_hb.add_theme_constant_override("separation", 10)
			_pad_content_vb.add_child(br_hb)
			for bkey in ["a", "b"]:
				var br: Dictionary = st["branches"][bkey]
				var bpc := PanelContainer.new()
				bpc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				bpc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_GOLD if bkey == "a" else UIStyle.ACCENT_CYAN, UIStyle.BG_CARD, 4, 10, 8))
				br_hb.add_child(bpc)
				var bvb := VBoxContainer.new()
				bvb.add_theme_constant_override("separation", 4)
				bpc.add_child(bvb)
				var bn := Label.new()
				bn.text = "★ T3 分支 %s：%s" % [bkey.to_upper(), String(br["name"])]
				bn.add_theme_font_size_override("font_size", 14)
				bn.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD if bkey == "a" else UIStyle.ACCENT_CYAN)
				bvb.add_child(bn)
				var bd := Label.new()
				bd.text = String(br["desc"])
				bd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				bd.size_flags_vertical = Control.SIZE_EXPAND_FILL
				bd.add_theme_font_size_override("font_size", 11)
				bd.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
				bvb.add_child(bd)
				var bb := Button.new()
				bb.text = "进阶 %s  ($%d)" % [String(br["name"]), up_cost]
				bb.disabled = economy.cash < up_cost
				UIStyle.style_button(bb, UIStyle.ACCENT_GOLD if bkey == "a" else UIStyle.ACCENT_CYAN, 13)
				var bk_cap: String = bkey
				bb.pressed.connect(func():
					if td_mgr.upgrade_tower_on_pad(p_cap, bk_cap):
						refresh_ui()
				)
				bvb.add_child(bb)
		else:
			var max_l := Label.new()
			max_l.text = "★ 已达最高阶专精 · [%s]" % String(st.get("branch_name", "MAX"))
			max_l.add_theme_font_size_override("font_size", 14)
			max_l.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
			_pad_content_vb.add_child(max_l)

		# Footer Utilities: Bloons Target Priority + Sell (80%)
		var util_hb := HBoxContainer.new()
		util_hb.add_theme_constant_override("separation", 10)
		_pad_content_vb.add_child(util_hb)
		if tw.tower_id != "beacon":
			var tgt_btn := Button.new()
			tgt_btn.text = "🎯 切换索敌优先级：%s" % String(TowerCatalog.TARGET_MODE_LABELS.get(tw.target_mode, tw.target_mode))
			tgt_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UIStyle.style_button(tgt_btn, UIStyle.ACCENT_CYAN, 13)
			tgt_btn.pressed.connect(func():
				td_mgr.cycle_pad_target_mode(p_cap)
				refresh_ui()
			)
			util_hb.add_child(tgt_btn)

		var sell_btn := Button.new()
		sell_btn.text = "♻ 拆除并返还 80%% ($%d)" % tw.get_sell_refund()
		UIStyle.style_button(sell_btn, UIStyle.ACCENT_CRIMSON, 13)
		sell_btn.pressed.connect(func():
			td_mgr.sell_tower_on_pad(p_cap)
			refresh_ui()
		)
		util_hb.add_child(sell_btn)

func _input(event: InputEvent) -> void:
	if not visible:
		return
	# In [Tab] Overhead Command Mode, left-clicking anywhere outside UI panels picks a 3D pad!
	if _is_overhead_mode and event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		if _top_bar.visible and _top_bar.get_global_rect().has_point(mb.position):
			return
		if _pad_panel.visible and _pad_panel.get_global_rect().has_point(mb.position):
			return
		if td_mgr != null:
			var picked := td_mgr.pick_pad_at_screen_pos(mb.position)
			if picked != "":
				open_for_pad(picked, true)
				get_viewport().set_input_as_handled()
	# Quick 1..6 build hotkeys when an empty pad is open!
	elif _pad_panel.visible and _active_pad_id != "" and event is InputEventKey and event.pressed and not event.echo:
		var kc := (event as InputEventKey).keycode
		if kc >= KEY_1 and kc <= KEY_6 and td_mgr != null and td_mgr.pads.has(_active_pad_id):
			if not is_instance_valid(td_mgr.pads[_active_pad_id]["tower"]):
				var idx := kc - KEY_1
				if idx < TowerCatalog.TOWER_ORDER.size():
					if td_mgr.build_tower_on_pad(_active_pad_id, TowerCatalog.TOWER_ORDER[idx]):
						refresh_ui()
						if not _is_overhead_mode:
							close_pad_panel()
						get_viewport().set_input_as_handled()
