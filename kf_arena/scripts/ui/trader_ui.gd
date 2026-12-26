class_name TraderUI
extends PanelContainer

## PS3-tier KF2 Trader Pod Terminal with 3 Visual Tabs:
##   1. Weapon Shop (SVG Blueprints + Stat Bars + Signature/Off-Perk Badges)
##   2. Gunsmith Mod Bench (4 Tracks with SVG Icons + 3-Pip Bars + Before/After Stats)
##   3. Black Market Exchange (1,000 Cash -> 1 Vault Core instant persistence)

signal closed

var economy: EconomyManager = null
var player: PlayerController = null
var wave_director: WaveDirector = null

var _cash_lbl: Label = null
var _cores_lbl: Label = null
var _filter_cat: String = "all"
var _filter_btns: Dictionary = {}
var _active_tab: int = 0
var _tab_btns: Array[Button] = []
var _tab_views: Array[Control] = []

var _shop_grid: GridContainer = null
var _mod_list: VBoxContainer = null
var _util_box: VBoxContainer = null
var _wmd_grid: GridContainer = null
var _exchange_status: Label = null
var _exchange_preview: Label = null
var _skip_btn: Button = null
var _fill_ammo_btn: Button = null
var _repair_btn: Button = null

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	offset_left = 48; offset_right = -48; offset_top = 34; offset_bottom = -34
	add_theme_stylebox_override("panel", UIStyle.make_panel(Color(0.05, 0.075, 0.12, 0.97), UIStyle.ACCENT_CYAN, 2, 10, 18, 14))
	_build_ui()

func bind(p_econ: EconomyManager, p_player: PlayerController, p_wd: WaveDirector) -> void:
	economy = p_econ
	player = p_player
	wave_director = p_wd

func _build_ui() -> void:
	var root_vb := VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 12)
	add_child(root_vb)

	# === HEADER BAR ===
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	root_vb.add_child(top)

	var title := Label.new()
	title.text = "TRADER POD // 军火补给 · 改枪台 · 黑市兑换"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	top.add_child(title)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	top.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_cash.svg"), Vector2(22, 22)))
	_cash_lbl = Label.new()
	_cash_lbl.add_theme_font_size_override("font_size", 20)
	_cash_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
	top.add_child(_cash_lbl)

	top.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_core.svg"), Vector2(22, 22)))
	_cores_lbl = Label.new()
	_cores_lbl.add_theme_font_size_override("font_size", 18)
	_cores_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	top.add_child(_cores_lbl)

	var close_btn := Button.new()
	close_btn.text = "关闭 [B/Esc]"
	UIStyle.style_button(close_btn, UIStyle.ACCENT_CRIMSON, 13)
	close_btn.pressed.connect(func(): visible = false; closed.emit())
	top.add_child(close_btn)

	# === SUB-NAV + QUICK SERVICES ROW ===
	var nav_hb := HBoxContainer.new()
	nav_hb.add_theme_constant_override("separation", 8)
	root_vb.add_child(nav_hb)

	for idx in range(5):
		var labels := ["军火商店 (28武器)", "改枪工作台", "战术军备 (甲/雷)", "🚀 战略支援 WMD (6)", "黑市兑换 (1000:1)"]
		var b := Button.new()
		b.text = labels[idx]
		var icap: int = idx
		b.pressed.connect(func(): _switch_tab(icap))
		nav_hb.add_child(b)
		_tab_btns.append(b)

	var nsp := Control.new()
	nsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav_hb.add_child(nsp)

	_fill_ammo_btn = Button.new()
	UIStyle.style_button(_fill_ammo_btn, UIStyle.ACCENT_AMBER, 13)
	_fill_ammo_btn.pressed.connect(func():
		if economy != null: economy.fill_all_ammo(); refresh_all()
	)
	nav_hb.add_child(_fill_ammo_btn)

	_repair_btn = Button.new()
	UIStyle.style_button(_repair_btn, UIStyle.ACCENT_CYAN, 13)
	_repair_btn.pressed.connect(func():
		if economy != null: economy.repair_armor(); refresh_all()
	)
	nav_hb.add_child(_repair_btn)

	_skip_btn = Button.new()
	_skip_btn.text = "▶ 发起下一波 [Enter]"
	UIStyle.style_cta_button(_skip_btn, UIStyle.ACCENT_MINT, 14)
	_skip_btn.pressed.connect(func():
		if wave_director != null and (wave_director.state == WaveDirector.State.TRADER_INTERMISSION or (wave_director.is_td_mode and wave_director.state == WaveDirector.State.PREP)):
			wave_director.skip_intermission()
		visible = false
		closed.emit()
	)
	nav_hb.add_child(_skip_btn)

	# === CONTENT STACK ===
	var stack := Control.new()
	stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_child(stack)

	# View 0: Shop
	var shop_v := VBoxContainer.new()
	shop_v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shop_v.add_theme_constant_override("separation", 8)
	stack.add_child(shop_v)

	var f_row := HBoxContainer.new()
	f_row.add_theme_constant_override("separation", 6)
	shop_v.add_child(f_row)
	for fp in [["all", "全部(24)"], ["on_perk", "本职适配"], ["sidearm", "副手"], ["melee", "近战"], ["smg", "冲锋"], ["ar", "步枪"], ["shotgun", "霰弹"], ["sniper", "狙击"], ["launcher", "重武"]]:
		var fb := Button.new()
		fb.text = fp[1]
		var fid: String = fp[0]
		fb.pressed.connect(func(): _filter_cat = fid; refresh_all())
		f_row.add_child(fb)
		_filter_btns[fid] = fb

	var shop_scroll := ScrollContainer.new()
	shop_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shop_v.add_child(shop_scroll)
	_shop_grid = GridContainer.new()
	_shop_grid.columns = 2
	_shop_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shop_grid.add_theme_constant_override("h_separation", 10)
	_shop_grid.add_theme_constant_override("v_separation", 10)
	shop_scroll.add_child(_shop_grid)

	# View 1: Gunsmith Mod Bench
	var mod_scroll := ScrollContainer.new()
	mod_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.add_child(mod_scroll)
	_mod_list = VBoxContainer.new()
	_mod_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mod_list.add_theme_constant_override("separation", 12)
	mod_scroll.add_child(_mod_list)

	# View 2: Tactical Utility, Armor Plates & 5 Grenades!
	var util_scroll := ScrollContainer.new()
	util_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.add_child(util_scroll)
	_util_box = VBoxContainer.new()
	_util_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_util_box.add_theme_constant_override("separation", 12)
	util_scroll.add_child(_util_box)

	# View 3: V6 Tactical Support / CoD Killstreak WMD Ordnance!
	var wmd_v := VBoxContainer.new()
	wmd_v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wmd_v.add_theme_constant_override("separation", 10)
	stack.add_child(wmd_v)

	var wmd_hdr := PanelContainer.new()
	wmd_hdr.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_CRIMSON, UIStyle.BG_CARD, 4, 14, 10))
	wmd_v.add_child(wmd_hdr)
	var whl := Label.new()
	whl.text = "TACTICAL SUPPORT & WMD // 一次性大规模杀伤性武器（购买后自动装入 [4] [5] [6] 战术支援槽，也可通过连续击杀积分免费解锁！）"
	whl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	whl.add_theme_font_size_override("font_size", 14)
	whl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	wmd_hdr.add_child(whl)

	var wmd_scroll := ScrollContainer.new()
	wmd_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	wmd_v.add_child(wmd_scroll)
	_wmd_grid = GridContainer.new()
	_wmd_grid.columns = 2
	_wmd_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wmd_grid.add_theme_constant_override("h_separation", 12)
	_wmd_grid.add_theme_constant_override("v_separation", 12)
	wmd_scroll.add_child(_wmd_grid)

	# View 4: Black Market Exchange (1000:1)
	var ex_pc := PanelContainer.new()
	ex_pc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ex_pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_GOLD, UIStyle.BG_CARD, 5, 24, 20))
	stack.add_child(ex_pc)
	var ex_vb := VBoxContainer.new()
	ex_vb.add_theme_constant_override("separation", 16)
	ex_pc.add_child(ex_vb)

	var ex_h := HBoxContainer.new()
	ex_h.add_theme_constant_override("separation", 14)
	ex_vb.add_child(ex_h)
	ex_h.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_exchange.svg"), Vector2(52, 52)))
	var eh_vb := VBoxContainer.new()
	ex_h.add_child(eh_vb)
	var el1 := Label.new()
	el1.text = "BLACK MARKET CORE EXCHANGE // 1,000 CASH ➔ 1 ◆ VAULT CORE"
	el1.add_theme_font_size_override("font_size", 20)
	el1.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	eh_vb.add_child(el1)
	var el2 := Label.new()
	el2.text = "将多余局内现金即时转化为永久局外货币（受 Meta Vault「黑市结算汇率」加成，立即存档带出）。"
	el2.add_theme_font_size_override("font_size", 14)
	el2.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	eh_vb.add_child(el2)

	_exchange_preview = Label.new()
	_exchange_preview.add_theme_font_size_override("font_size", 16)
	_exchange_preview.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	ex_vb.add_child(_exchange_preview)

	var ex_btns := HBoxContainer.new()
	ex_btns.add_theme_constant_override("separation", 12)
	ex_vb.add_child(ex_btns)

	for pair in [[1000, "兑换 $1,000 ➔ +1 核心", UIStyle.ACCENT_GOLD], [5000, "兑换 $5,000 ➔ +5 核心", UIStyle.ACCENT_AMBER], [-1, "一键兑换全部整千现金", UIStyle.ACCENT_MINT]]:
		var b := Button.new()
		b.text = pair[1]
		b.custom_minimum_size = Vector2(220, 48)
		UIStyle.style_button(b, pair[2], 15)
		var amt: int = pair[0]
		b.pressed.connect(func():
			if economy != null:
				_do_exchange(economy.cash if amt < 0 else amt)
		)
		ex_btns.add_child(b)

	_exchange_status = Label.new()
	_exchange_status.add_theme_font_size_override("font_size", 15)
	_exchange_status.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
	ex_vb.add_child(_exchange_status)

	_tab_views = [shop_v, mod_scroll, util_scroll, wmd_v, ex_pc]
	_switch_tab(0)

func _switch_tab(idx: int) -> void:
	_active_tab = clampi(idx, 0, _tab_views.size() - 1)
	var cols := [UIStyle.ACCENT_CYAN, UIStyle.ACCENT_AMBER, UIStyle.ACCENT_MINT, UIStyle.ACCENT_CRIMSON, UIStyle.ACCENT_GOLD]
	for i in range(_tab_views.size()):
		_tab_views[i].visible = (i == _active_tab)
		UIStyle.style_nav_tab(_tab_btns[i], i == _active_tab, cols[i])

func _do_exchange(amount: int) -> void:
	if economy == null:
		return
	var sm := get_node_or_null("/root/SaveManager")
	var ex_lv := int(sm.get_meta_bonuses(economy.perk_id).get("exchange_meta_lv", 0)) if sm != null else 0
	var res := economy.convert_cash_to_cores(amount, ex_lv)
	if int(res["total_cores"]) > 0:
		if sm != null:
			sm.add_vault_cores(int(res["total_cores"]))
		if player != null:
			player.play_sfx("cash", -3.0)
		_exchange_status.text = "✓ 已兑换 $%d ➔ +%d 金库核心（含汇率加成 +%d）！" % [
			int(res["spent_cash"]), int(res["total_cores"]), int(res["bonus_cores"])
		]
	else:
		_exchange_status.text = "现金不足 $1,000，继续清剿波次赚取现金！"
	refresh_all()

func refresh_all() -> void:
	if economy == null:
		return
	var sm := get_node_or_null("/root/SaveManager")
	_cash_lbl.text = "$%d" % economy.cash
	_cores_lbl.text = "%d 核心" % (int(sm.vault_cores) if sm != null else 0)
	_fill_ammo_btn.text = "满弹 ($%d)" % economy.fill_all_ammo_cost()
	_repair_btn.text = "修甲 ($%d)" % economy.repair_armor_cost()
	var can_launch := (wave_director != null and (wave_director.state == WaveDirector.State.TRADER_INTERMISSION or (wave_director.is_td_mode and wave_director.state == WaveDirector.State.PREP)))
	_skip_btn.visible = can_launch
	if can_launch and wave_director != null:
		_skip_btn.text = "▶ 发起第 %d 波 [Enter]" % wave_director.get_upcoming_wave_number()

	for fid in _filter_btns.keys():
		UIStyle.style_button(_filter_btns[fid], UIStyle.ACCENT_AMBER if fid == _filter_cat else Color(0.32, 0.38, 0.48), 12)

	var ex_lv := int(sm.get_meta_bonuses(economy.perk_id).get("exchange_meta_lv", 0)) if sm != null else 0
	var prev := MetaCatalog.calculate_exchange_cores(economy.cash, ex_lv)
	_exchange_preview.text = "当前现金 $%d 可立即兑换：+%d 核心（汇率加成 +%d%%）" % [
		economy.cash, int(prev["total_cores"]), ex_lv * 5
	]
	_rebuild_shop()
	_rebuild_mods()
	_rebuild_utility()
	_rebuild_wmd()

func _rebuild_wmd() -> void:
	if _wmd_grid == null or economy == null:
		return
	for c in _wmd_grid.get_children():
		c.queue_free()

	for ks_id in KillstreakCatalog.KS_ORDER:
		var cfg := KillstreakCatalog.get_item(ks_id)
		var acc: Color = cfg["accent"]
		var price := economy.get_killstreak_price(ks_id)
		var owned_cnt := economy.get_wmd_charges(ks_id)
		var slot_idx := economy.wmd_slots.find(ks_id)
		var slot_tag := ("  [热键 %d]" % (slot_idx + 4)) if (slot_idx >= 0 and owned_cnt > 0) else ""

		var pc := PanelContainer.new()
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(acc, UIStyle.BG_CARD, 4, 14, 10))
		_wmd_grid.add_child(pc)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 6)
		pc.add_child(vb)

		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 10)
		vb.add_child(top)
		top.add_child(UIStyle.make_icon_rect(UIStyle.load_icon(String(cfg["icon_svg"])), Vector2(56, 56)))

		var ivb := VBoxContainer.new()
		ivb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(ivb)
		var nl := Label.new()
		nl.text = "T%d · %s%s" % [int(cfg["tier"]), String(cfg["name"]), slot_tag]
		nl.add_theme_font_size_override("font_size", 15)
		nl.add_theme_color_override("font_color", acc)
		ivb.add_child(nl)

		var dl := Label.new()
		dl.text = String(cfg["desc"])
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_size_override("font_size", 12)
		dl.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
		ivb.add_child(dl)

		var act := HBoxContainer.new()
		act.add_theme_constant_override("separation", 8)
		vb.add_child(act)
		act.add_child(UIStyle.make_pill("已携带 ×%d" % owned_cnt, UIStyle.ACCENT_MINT if owned_cnt > 0 else UIStyle.TEXT_MUTED, 11))
		act.add_child(UIStyle.make_pill("连杀 %d分 免费送" % int(cfg["score_req"]), UIStyle.ACCENT_GOLD, 11))

		var b := Button.new()
		b.text = "采购呼叫权限  $%d" % price
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = economy.cash < price
		UIStyle.style_button(b, acc, 13)
		var kcap: String = ks_id
		b.pressed.connect(func():
			if economy.buy_killstreak(kcap):
				if player != null: player.play_sfx("cash", -3.0)
				refresh_all()
		)
		act.add_child(b)

func _rebuild_utility() -> void:
	if _util_box == null or economy == null:
		return
	for c in _util_box.get_children():
		c.queue_free()

	# Section 1: Tactical Armor & Emergency Stimpacks
	var arm_pc := PanelContainer.new()
	arm_pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_CYAN, UIStyle.BG_CARD, 4, 16, 12))
	_util_box.add_child(arm_pc)
	var arm_vb := VBoxContainer.new()
	arm_vb.add_theme_constant_override("separation", 10)
	arm_pc.add_child(arm_vb)

	var ah := Label.new()
	ah.text = "ARMOR & FIELD SUPPORT // 战术护甲与应急强心剂（当前护甲：%d / %d，陶瓷过载上限 %d）" % [
		int(round(economy.armor)), int(round(economy.max_armor)), int(round(economy.max_armor * 1.30))
	]
	ah.add_theme_font_size_override("font_size", 15)
	ah.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	arm_vb.add_child(ah)

	var a_row := HBoxContainer.new()
	a_row.add_theme_constant_override("separation", 10)
	arm_vb.add_child(a_row)

	var b_plate := Button.new()
	b_plate.text = "补充 +25 战术护甲片\n$%d" % economy.get_armor_plate_price()
	b_plate.icon = UIStyle.load_icon("res://assets/ui/icons/ico_armor.svg")
	b_plate.expand_icon = true
	b_plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_plate.custom_minimum_size = Vector2(0, 56)
	b_plate.disabled = (economy.cash < economy.get_armor_plate_price() or economy.armor >= economy.max_armor - 0.1)
	UIStyle.style_button(b_plate, UIStyle.ACCENT_CYAN, 13)
	b_plate.pressed.connect(func():
		if economy.buy_armor_plate():
			if player != null: player.play_sfx("cash", -4.0)
			refresh_all()
	)
	a_row.add_child(b_plate)

	var b_over := Button.new()
	b_over.text = "装备 +30 过载陶瓷甲 (突破至130%%)\n$%d" % economy.get_overarmor_price()
	b_over.icon = UIStyle.load_icon("res://assets/ui/icons/ico_armor.svg")
	b_over.expand_icon = true
	b_over.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_over.custom_minimum_size = Vector2(0, 56)
	b_over.disabled = (economy.cash < economy.get_overarmor_price() or economy.armor >= economy.max_armor * 1.30 - 0.5)
	UIStyle.style_button(b_over, UIStyle.ACCENT_GOLD, 13)
	b_over.pressed.connect(func():
		if economy.buy_overarmor_ceramic():
			if player != null: player.play_sfx("cash", -4.0)
			refresh_all()
	)
	a_row.add_child(b_over)

	var b_stim := Button.new()
	b_stim.text = "注射 应急强心针 (重置[Q]冷却 +25HP)\n$%d" % economy.get_stimpack_price()
	b_stim.icon = UIStyle.load_icon("res://assets/ui/icons/ico_syringe.svg")
	b_stim.expand_icon = true
	b_stim.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_stim.custom_minimum_size = Vector2(0, 56)
	b_stim.disabled = (economy.cash < economy.get_stimpack_price())
	UIStyle.style_button(b_stim, UIStyle.ACCENT_MINT, 13)
	b_stim.pressed.connect(func():
		if economy.buy_emergency_stimpack():
			if player != null: player.apply_emergency_stimpack()
			refresh_all()
	)
	a_row.add_child(b_stim)

	# Section 2: Tactical Throwables ([G]) — Refill & Swap among 5 Grenade Types
	var g_pc := PanelContainer.new()
	g_pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_AMBER, UIStyle.BG_CARD, 4, 16, 12))
	_util_box.add_child(g_pc)
	var g_vb := VBoxContainer.new()
	g_vb.add_theme_constant_override("separation", 10)
	g_pc.add_child(g_vb)

	var g_top := HBoxContainer.new()
	g_top.add_theme_constant_override("separation", 10)
	g_vb.add_child(g_top)
	var gh := Label.new()
	gh.text = "THROWABLES [G] // 战术手榴弹补给与型号切换（当前携带：%d / %d）" % [economy.grenades, economy.max_grenades]
	gh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gh.add_theme_font_size_override("font_size", 15)
	gh.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
	g_top.add_child(gh)

	var b_g1 := Button.new()
	b_g1.text = "+1 枚 ($%d)" % economy.get_grenade_price()
	b_g1.disabled = (economy.grenades >= economy.max_grenades or economy.cash < economy.get_grenade_price())
	UIStyle.style_button(b_g1, UIStyle.ACCENT_AMBER, 13)
	b_g1.pressed.connect(func():
		if economy.buy_grenade():
			if player != null: player.play_sfx("cash", -4.0)
			refresh_all()
	)
	g_top.add_child(b_g1)

	var b_gall := Button.new()
	b_gall.text = "补满投掷物 ($%d)" % economy.fill_grenades_cost()
	b_gall.disabled = (economy.grenades >= economy.max_grenades or economy.cash < economy.get_grenade_price())
	UIStyle.style_button(b_gall, UIStyle.ACCENT_MINT, 13)
	b_gall.pressed.connect(func():
		if economy.fill_grenades() > 0:
			if player != null: player.play_sfx("cash", -4.0)
			refresh_all()
	)
	g_top.add_child(b_gall)

	var g_grid := GridContainer.new()
	g_grid.columns = 2
	g_grid.add_theme_constant_override("h_separation", 10)
	g_grid.add_theme_constant_override("v_separation", 8)
	g_vb.add_child(g_grid)

	for gid in UtilityCatalog.GRENADE_ORDER:
		var cfg := UtilityCatalog.get_grenade(gid)
		var gcol: Color = cfg["color"]
		var is_eq := (economy.grenade_type == gid)
		var cpc := PanelContainer.new()
		cpc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cpc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(gcol if is_eq else UIStyle.BORDER_SUBTLE, UIStyle.BG_CARD_HI if is_eq else UIStyle.BG_PANEL, 4 if is_eq else 2, 12, 8))
		g_grid.add_child(cpc)
		var chb := HBoxContainer.new()
		chb.add_theme_constant_override("separation", 10)
		cpc.add_child(chb)
		chb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_grenade.svg"), Vector2(36, 36)))
		var cvb := VBoxContainer.new()
		cvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chb.add_child(cvb)
		var cl1 := Label.new()
		cl1.text = "%s%s  ($%d/枚 · 半径 %.1fm)" % [("★ " if is_eq else ""), String(cfg["name"]), economy.get_grenade_price(gid), float(cfg["radius"])]
		cl1.add_theme_font_size_override("font_size", 14)
		cl1.add_theme_color_override("font_color", gcol if is_eq else Color.WHITE)
		cvb.add_child(cl1)
		var cl2 := Label.new()
		cl2.text = String(cfg["desc"])
		cl2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cl2.add_theme_font_size_override("font_size", 12)
		cl2.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
		cvb.add_child(cl2)

		var sw := Button.new()
		sw.text = "已装备" if is_eq else "切换"
		sw.disabled = is_eq
		UIStyle.style_button(sw, gcol, 12)
		var g_cap: String = gid
		sw.pressed.connect(func():
			economy.switch_grenade_type(g_cap)
			refresh_all()
		)
		chb.add_child(sw)

func _rebuild_shop() -> void:
	if _shop_grid == null or economy == null:
		return
	for c in _shop_grid.get_children():
		c.queue_free()

	for wid in WeaponCatalog.WEAPON_ORDER:
		var eff := economy.get_effective_stats(wid)
		var cat := String(eff["category"])
		var tier := String(eff["proficiency_tier"])
		if _filter_cat == "on_perk" and not (tier in ["signature", "on_perk", "hybrid"]):
			continue
		elif _filter_cat != "all" and _filter_cat != "on_perk" and cat != _filter_cat:
			continue

		var owned := economy.owned_weapons.has(wid)
		var price := economy.get_weapon_price(wid)
		var bcol := UIStyle.ACCENT_GOLD if tier == "signature" else (UIStyle.ACCENT_MINT if tier == "on_perk" else (UIStyle.ACCENT_PURPLE if tier == "hybrid" else (UIStyle.ACCENT_CRIMSON if tier == "off_perk_signature" else UIStyle.BORDER_SUBTLE)))

		var pc := PanelContainer.new()
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(bcol, UIStyle.BG_CARD, 4, 10, 8))
		_shop_grid.add_child(pc)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 6)
		pc.add_child(vb)

		var top_hb := HBoxContainer.new()
		top_hb.add_theme_constant_override("separation", 10)
		vb.add_child(top_hb)
		top_hb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/weapons/wpn_icon_%s.svg" % wid), Vector2(130, 56)))

		var ivb := VBoxContainer.new()
		ivb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_hb.add_child(ivb)
		var nl := Label.new()
		nl.text = "%s  [%s]" % [String(eff["name"]), cat.to_upper()]
		nl.add_theme_font_size_override("font_size", 15)
		nl.add_theme_color_override("font_color", Color.WHITE)
		ivb.add_child(nl)

		var tl := Label.new()
		tl.text = String(eff["tier_label"]) + (" · " + String(eff["penalty_note"]) if String(eff["penalty_note"]) != "" else "")
		tl.add_theme_font_size_override("font_size", 11)
		tl.add_theme_color_override("font_color", bcol if tier != "neutral" else UIStyle.TEXT_DIM)
		ivb.add_child(tl)

		var dmg_v := float(eff["damage"]) * float(eff["pellets"])
		var ammo_s := "∞无限挥砍" if String(eff["fire_mode"]) == "melee_slash" else ("弹匣 %d/%d" % [int(eff["mag_size"]), int(eff["max_reserve"])])
		var stat_l := Label.new()
		stat_l.text = "伤害 %.0f · 攻速 %.1f/s · %s · 爆头 ×%.2f" % [
			dmg_v, float(eff["fire_rate"]), ammo_s, float(eff["headshot_mult"])
		]
		stat_l.add_theme_font_size_override("font_size", 11)
		stat_l.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
		ivb.add_child(stat_l)

		# Action Row
		var act_hb := HBoxContainer.new()
		act_hb.add_theme_constant_override("separation", 6)
		vb.add_child(act_hb)
		if owned:
			var eq := Button.new()
			eq.text = "装备"
			eq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UIStyle.style_button(eq, UIStyle.ACCENT_CYAN, 12)
			eq.pressed.connect(func():
				economy.equip_weapon(wid)
				if player != null: player.switch_to_weapon(wid)
				refresh_all()
			)
			act_hb.add_child(eq)

			if String(eff["fire_mode"]) != "melee_slash":
				var am := Button.new()
				am.text = "+弹匣 $%d" % economy.get_ammo_mag_price(wid)
				am.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				UIStyle.style_button(am, UIStyle.ACCENT_AMBER, 12)
				am.pressed.connect(func(): economy.buy_ammo_mag(wid); refresh_all())
				act_hb.add_child(am)

			if economy.owned_weapons.size() > 1:
				var sl := Button.new()
				sl.text = "出售(75%)"
				UIStyle.style_button(sl, UIStyle.ACCENT_CRIMSON, 12)
				sl.pressed.connect(func():
					economy.sell_weapon(wid)
					if player != null and not economy.owned_weapons.has(player.current_weapon_id):
						player.switch_to_weapon(economy.get_first_owned_weapon())
					refresh_all()
				)
				act_hb.add_child(sl)
		else:
			var buy := Button.new()
			buy.text = "购买武器  $%d" % price
			buy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			buy.disabled = economy.cash < price
			UIStyle.style_button(buy, UIStyle.ACCENT_MINT, 13)
			buy.pressed.connect(func():
				if economy.buy_weapon(wid):
					if player != null:
						player.switch_to_weapon(wid)
						player.play_sfx("cash", -4.0)
					refresh_all()
			)
			act_hb.add_child(buy)

func _rebuild_mods() -> void:
	if _mod_list == null or economy == null:
		return
	for c in _mod_list.get_children():
		c.queue_free()

	var ico_map := {"barrel": "mod_barrel", "magazine": "mod_magazine", "optic": "mod_optic", "core_mod": "mod_core"}
	for wid in economy.owned_weapons.keys():
		var eff := economy.get_effective_stats(wid)
		var mods: Dictionary = economy.owned_weapons[wid]["mods"]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_AMBER, UIStyle.BG_CARD, 4, 14, 12))
		_mod_list.add_child(card)
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 10)
		card.add_child(vb)

		var head_hb := HBoxContainer.new()
		head_hb.add_theme_constant_override("separation", 12)
		vb.add_child(head_hb)
		head_hb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/weapons/wpn_icon_%s.svg" % wid), Vector2(126, 52)))
		var hvb := VBoxContainer.new()
		hvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head_hb.add_child(hvb)
		var hl1 := Label.new()
		hl1.text = "%s  —  %s" % [String(eff["name"]), String(eff["tier_label"])]
		hl1.add_theme_font_size_override("font_size", 16)
		hl1.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
		hvb.add_child(hl1)
		var hl2 := Label.new()
		hl2.text = "伤害 %.0f×%d  |  射速 %.1f/s  |  弹匣 %d/%d  |  换弹 %.2fs  |  爆头 ×%.2f" % [
			float(eff["damage"]), int(eff["pellets"]), float(eff["fire_rate"]),
			int(eff["mag_size"]), int(eff["max_reserve"]), float(eff["reload_time"]), float(eff["headshot_mult"]),
		]
		hl2.add_theme_font_size_override("font_size", 12)
		hl2.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
		hvb.add_child(hl2)

		var tracks_hb := HBoxContainer.new()
		tracks_hb.add_theme_constant_override("separation", 10)
		vb.add_child(tracks_hb)
		for track in ["barrel", "magazine", "optic", "core_mod"]:
			var tinfo: Dictionary = WeaponCatalog.MOD_TRACKS[track]
			var lv: int = int(mods.get(track, 0))
			var cost := WeaponCatalog.get_mod_upgrade_cost(track, lv, economy.get_trader_discount())
			var tpc := PanelContainer.new()
			tpc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tpc.add_theme_stylebox_override("panel", UIStyle.make_panel(UIStyle.BG_PANEL, UIStyle.ACCENT_GOLD if lv >= 3 else UIStyle.BORDER_SUBTLE, 1, 5, 8, 8))
			tracks_hb.add_child(tpc)
			var tvb := VBoxContainer.new()
			tvb.add_theme_constant_override("separation", 6)
			tpc.add_child(tvb)

			var th := HBoxContainer.new()
			th.add_theme_constant_override("separation", 6)
			tvb.add_child(th)
			th.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_%s.svg" % ico_map[track]), Vector2(24, 24)))
			var tn := Label.new()
			tn.text = "%s Lv.%d" % [String(tinfo["name"]), lv]
			tn.add_theme_font_size_override("font_size", 13)
			tn.add_theme_color_override("font_color", Color.WHITE)
			th.add_child(tn)

			tvb.add_child(UIStyle.make_pip_bar(lv, 3, UIStyle.ACCENT_GOLD, 8.0))

			var b := Button.new()
			b.text = "已满级" if cost <= 0 else "升级 $%d" % cost
			b.disabled = (cost <= 0 or economy.cash < cost)
			b.tooltip_text = String(tinfo["desc"])
			UIStyle.style_button(b, UIStyle.ACCENT_CYAN if cost > 0 else UIStyle.ACCENT_MINT, 12)
			var tk: String = track
			b.pressed.connect(func():
				if economy.upgrade_weapon_mod(wid, tk):
					if player != null: player.play_sfx("cash", -4.0)
					refresh_all()
			)
			tvb.add_child(b)

		# 5 Specialized Conversion Kits Row (龙息 / 纳米吸血 / 钨芯穿甲 / 超频加速)!
		var kit_row := HBoxContainer.new()
		kit_row.add_theme_constant_override("separation", 6)
		vb.add_child(kit_row)
		var kl := Label.new()
		kl.text = "特化套件："
		kl.add_theme_font_size_override("font_size", 12)
		kl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
		kit_row.add_child(kl)
		var cur_kit := String(mods.get("kit", "standard"))
		for kid in WeaponCatalog.CONVERSION_KIT_ORDER:
			var kinfo: Dictionary = WeaponCatalog.CONVERSION_KITS[kid]
			var kprice := WeaponCatalog.get_kit_price(kid, economy.get_trader_discount())
			var is_cur := (kid == cur_kit)
			var kb := Button.new()
			kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			kb.text = ("✓ " + String(kinfo["name"])) if is_cur else ("%s ($%d)" % [String(kinfo["name"]), kprice] if kprice > 0 else String(kinfo["name"]))
			kb.disabled = is_cur or (economy.cash < kprice)
			kb.tooltip_text = String(kinfo["desc"])
			var kcol: Color = kinfo["color"]
			UIStyle.style_button(kb, kcol if is_cur else Color(0.35, 0.42, 0.54), 11)
			if is_cur:
				kb.add_theme_stylebox_override("disabled", UIStyle.make_panel(Color(kcol.r * 0.28, kcol.g * 0.28, kcol.b * 0.28, 0.96), kcol, 2, 5, 10, 6))
				kb.add_theme_color_override("font_disabled_color", Color.WHITE)
			var kcap: String = kid
			kb.pressed.connect(func():
				if economy.install_conversion_kit(wid, kcap):
					if player != null: player.play_sfx("cash", -3.0)
					refresh_all()
			)
			kit_row.add_child(kb)
