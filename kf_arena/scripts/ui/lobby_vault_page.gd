class_name LobbyVaultPage
extends MarginContainer

## Dedicated Permanent Meta Vault (局外成长研究所 — ZERO overlap with Perk Passives!):
##   - Top Banner: Glowing Vault Core Counter, 1000:1 Cash->Core Flow, Cumulative Stat Pills
##   - Left:  2x4 Global Hardware Modules (baseline HP/Cash/Reload/Ammo/Armor/Speed/Discount/Exchange, Lv 0->10)
##   - Right: 8 Unique Class Tactical Relics (1 signature mechanic amplifier per class, Lv 0->5 — zero duplicate HP/Cash/Reload!)

signal vault_changed

var _cores_big_lbl: Label = null
var _summary_pills: HBoxContainer = null
var _global_grid: GridContainer = null
var _relic_list: VBoxContainer = null
var _career_card_lbl: Label = null

const GLOBAL_ICON_MAP: Dictionary = {
	"meta_hp": "hp",
	"meta_start_cash": "cash",
	"meta_reload": "reload",
	"meta_reserve_ammo": "ammo",
	"meta_armor": "armor",
	"meta_move_speed": "speed",
	"meta_trader_discount": "discount",
	"meta_exchange_rate": "exchange",
}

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
	root_vb.add_theme_constant_override("separation", 12)
	add_child(root_vb)

	# Top Vault Banner
	var banner := PanelContainer.new()
	banner.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_GOLD, UIStyle.BG_CARD, 5, 16, 12))
	root_vb.add_child(banner)
	var bhb := HBoxContainer.new()
	bhb.add_theme_constant_override("separation", 16)
	banner.add_child(bhb)

	bhb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_core.svg"), Vector2(54, 54)))
	var bvb := VBoxContainer.new()
	bvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bhb.add_child(bvb)

	var top_line := HBoxContainer.new()
	top_line.add_theme_constant_override("separation", 12)
	bvb.add_child(top_line)
	_cores_big_lbl = Label.new()
	_cores_big_lbl.add_theme_font_size_override("font_size", 22)
	_cores_big_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	top_line.add_child(_cores_big_lbl)
	top_line.add_child(UIStyle.make_pill("$1,000 局内现金 ➔ 1 ◆ 金库核心", UIStyle.ACCENT_MINT, 12))
	top_line.add_child(UIStyle.make_pill("满级转生(P1~P5)最高再奖 +162 ◆ 核心!", UIStyle.ACCENT_GOLD, 11))

	_summary_pills = HBoxContainer.new()
	_summary_pills.add_theme_constant_override("separation", 6)
	bvb.add_child(_summary_pills)

	# Main Split: Left 2x4 Global Hardware Modules | Right 8 Unique Class Tactical Relics
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 16)
	root_vb.add_child(split)

	var left_vb := VBoxContainer.new()
	left_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vb.size_flags_stretch_ratio = 1.32
	left_vb.add_theme_constant_override("separation", 8)
	split.add_child(left_vb)

	var lh := Label.new()
	lh.text = "GLOBAL HARDWARE MODULES // 全局通用底盘强化（全职业共享，Lv.0→Lv.10）"
	lh.add_theme_font_size_override("font_size", 14)
	lh.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	left_vb.add_child(lh)

	var g_scroll := ScrollContainer.new()
	g_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vb.add_child(g_scroll)
	_global_grid = GridContainer.new()
	_global_grid.columns = 2
	_global_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_global_grid.add_theme_constant_override("h_separation", 10)
	_global_grid.add_theme_constant_override("v_separation", 10)
	g_scroll.add_child(_global_grid)

	# Right: 8 Unique Class Tactical Relics (Zero overlap with Global Hardware!)
	var right_pc := PanelContainer.new()
	right_pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_pc.size_flags_stretch_ratio = 1.08
	right_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(UIStyle.BG_PANEL, UIStyle.BORDER_SUBTLE, 1, 8, 14, 12))
	split.add_child(right_pc)
	var r_vb := VBoxContainer.new()
	r_vb.add_theme_constant_override("separation", 8)
	right_pc.add_child(r_vb)

	var rh := HBoxContainer.new()
	r_vb.add_child(rh)
	var rhl := Label.new()
	rhl.text = "CLASS TACTICAL RELICS // 10大职业独有机制圣物（零重复）"
	rhl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rhl.add_theme_font_size_override("font_size", 14)
	rhl.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
	rh.add_child(rhl)
	rh.add_child(UIStyle.make_pill("LV.0→5", UIStyle.ACCENT_GOLD, 11))

	var relic_scroll := ScrollContainer.new()
	relic_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_vb.add_child(relic_scroll)
	_relic_list = VBoxContainer.new()
	_relic_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_relic_list.add_theme_constant_override("separation", 8)
	relic_scroll.add_child(_relic_list)

	var tel_pc := PanelContainer.new()
	tel_pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_CYAN, UIStyle.BG_CARD, 4, 12, 8))
	r_vb.add_child(tel_pc)
	_career_card_lbl = Label.new()
	_career_card_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_career_card_lbl.add_theme_font_size_override("font_size", 11)
	_career_card_lbl.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	tel_pc.add_child(_career_card_lbl)

func refresh() -> void:
	var sm := _sm()
	var active_pid: String = String(sm.selected_perk) if sm != null else "medic"
	var cores: int = int(sm.vault_cores) if sm != null else 4
	_cores_big_lbl.text = "VAULT CORES: ◆ %d" % cores
	if _career_card_lbl != null and sm != null:
		var total_global := 0
		for gid in MetaCatalog.GLOBAL_ORDER:
			total_global += int(sm.global_meta_levels.get(gid, 0))
		var total_relics := 0
		var total_prestige := 0
		for pid in PerkCatalog.PERK_ORDER:
			total_relics += int(sm.get_class_relic_level(pid))
			total_prestige += int(sm.get_perk_prestige(pid))
		_career_card_lbl.text = (
			"累计部署：%d 场  |  累计消灭：%d 台  |  最高波次：W%d  |  总转生：★%d\n"
			+ "全局强化：%d / 80   |   职业圣物：%d / 50   |   局内按 [B] 或撤离自动 1000:1 兑核"
		) % [int(sm.total_runs), int(sm.total_kills), int(sm.best_wave), total_prestige, total_global, total_relics]

	for c in _summary_pills.get_children():
		c.queue_free()
	var meta: Dictionary = sm.get_meta_bonuses(active_pid) if sm != null else {}
	_summary_pills.add_child(UIStyle.make_pill("+%d HP" % int(meta.get("bonus_hp", 0)), UIStyle.ACCENT_MINT, 11))
	_summary_pills.add_child(UIStyle.make_pill("+$%d 初始金" % int(meta.get("bonus_start_cash", 0)), UIStyle.ACCENT_GOLD, 11))
	_summary_pills.add_child(UIStyle.make_pill("+%.1f%% 换弹" % (float(meta.get("reload_speed_bonus", 0)) * 100.0), UIStyle.ACCENT_CYAN, 11))
	_summary_pills.add_child(UIStyle.make_pill("+%.0f%% 备弹" % (float(meta.get("reserve_ammo_bonus", 0)) * 100.0), UIStyle.ACCENT_AMBER, 11))
	_summary_pills.add_child(UIStyle.make_pill("+%d 护甲" % int(meta.get("bonus_armor", 0)), UIStyle.ACCENT_CYAN, 11))
	_summary_pills.add_child(UIStyle.make_pill("-%.1f%% 折扣" % (float(meta.get("trader_discount", 0)) * 100.0), UIStyle.ACCENT_MINT, 11))

	_rebuild_global_grid(cores)
	_rebuild_relics_list(cores, active_pid)

func _rebuild_global_grid(cores: int) -> void:
	var sm := _sm()
	for c in _global_grid.get_children():
		c.queue_free()
	var g_all := MetaCatalog.get_global_upgrades()
	for gid in MetaCatalog.GLOBAL_ORDER:
		var info: Dictionary = g_all[gid]
		var cur: int = int(sm.global_meta_levels.get(gid, 0)) if sm != null else 0
		var max_lv: int = int(info["max_lv"])
		var cost := MetaCatalog.get_upgrade_cost(info, cur)
		var maxed := (cost <= 0)
		var can_buy := (not maxed and cores >= cost)

		var pc := PanelContainer.new()
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(
			UIStyle.ACCENT_MINT if maxed else (UIStyle.ACCENT_GOLD if can_buy else UIStyle.BORDER_SUBTLE),
			UIStyle.BG_CARD, 4, 12, 10
		))
		_global_grid.add_child(pc)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 8)
		pc.add_child(vb)

		var top_hb := HBoxContainer.new()
		top_hb.add_theme_constant_override("separation", 10)
		vb.add_child(top_hb)
		top_hb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_%s.svg" % GLOBAL_ICON_MAP.get(gid, "core")), Vector2(36, 36)))

		var tvb := VBoxContainer.new()
		tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_hb.add_child(tvb)
		var nl := Label.new()
		nl.text = "%s   LV.%d / %d" % [String(info["name"]), cur, max_lv]
		nl.add_theme_font_size_override("font_size", 15)
		nl.add_theme_color_override("font_color", Color.WHITE)
		tvb.add_child(nl)
		var dl := Label.new()
		dl.text = String(info["desc"])
		dl.add_theme_font_size_override("font_size", 12)
		dl.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
		tvb.add_child(dl)

		var btn := Button.new()
		btn.text = "MAX" if maxed else "◆ %d 升级" % cost
		btn.disabled = not can_buy
		UIStyle.style_button(btn, UIStyle.ACCENT_GOLD if can_buy else UIStyle.ACCENT_MINT, 13)
		var id_cap: String = gid
		btn.pressed.connect(func():
			var s := _sm()
			if s != null and s.upgrade_global_meta(id_cap):
				vault_changed.emit()
				refresh()
		)
		top_hb.add_child(btn)

		vb.add_child(UIStyle.make_pip_bar(cur, max_lv, UIStyle.ACCENT_GOLD if not maxed else UIStyle.ACCENT_MINT, 9.0))

func _rebuild_relics_list(cores: int, active_pid: String) -> void:
	var sm := _sm()
	for c in _relic_list.get_children():
		c.queue_free()

	for pid in PerkCatalog.PERK_ORDER:
		var perk := PerkCatalog.get_perk(pid)
		var pcol: Color = perk["color"]
		var info := MetaCatalog.get_class_relic(pid)
		var cur := int(sm.get_class_relic_level(pid)) if sm != null else 0
		var max_lv := int(info["max_lv"])
		var cost := MetaCatalog.get_upgrade_cost(info, cur)
		var maxed := (cost <= 0)
		var can_buy := (not maxed and cores >= cost)
		var is_cur_class := (pid == active_pid)

		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(
			pcol if (is_cur_class or not maxed) else UIStyle.ACCENT_MINT,
			UIStyle.BG_CARD_HI if is_cur_class else UIStyle.BG_CARD,
			5 if is_cur_class else 3, 10, 8
		))
		_relic_list.add_child(pc)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 6)
		pc.add_child(vb)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		vb.add_child(hb)

		hb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/perks/perk_%s.svg" % pid), Vector2(38, 38)))

		var ivb := VBoxContainer.new()
		ivb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(ivb)

		var l1 := Label.new()
		l1.text = "【%s】%s  LV.%d / %d" % [String(perk["name"]), String(info["name"]), cur, max_lv]
		l1.add_theme_font_size_override("font_size", 13)
		l1.add_theme_color_override("font_color", pcol if is_cur_class else Color.WHITE)
		ivb.add_child(l1)

		var l2 := Label.new()
		l2.text = String(info["desc"])
		l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l2.add_theme_font_size_override("font_size", 11)
		l2.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
		ivb.add_child(l2)

		var btn := Button.new()
		btn.text = "MAX" if maxed else "◆ %d" % cost
		btn.disabled = not can_buy
		UIStyle.style_button(btn, pcol if can_buy else UIStyle.ACCENT_MINT, 12)
		var pcap: String = pid
		btn.pressed.connect(func():
			var s := _sm()
			if s != null and s.upgrade_class_relic(pcap):
				vault_changed.emit()
				refresh()
		)
		hb.add_child(btn)

		vb.add_child(UIStyle.make_pip_bar(cur, max_lv, pcol, 7.0))
