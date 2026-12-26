extends Control

enum ShopTab {
	WEAPONS = 0,
	ARMORS = 1,
	ACCESSORIES = 2,
	CONSUMABLES = 3,
	SELL = 4,
}

var _unit_idx: int = 0
var _shop_tab: int = ShopTab.WEAPONS
var _job_filter: String = "" # "" = all, "__PARTY__" = current party jobs, or specific job_key
var _gender_filter: int = -1 # -1 = all, 0 = ANY, 1 = MALE, 2 = FEMALE, -2 = compatible with selected unit
var _focused_item_id: String = ""

var _nav_box: HBoxContainer
var _top_stats_box: HBoxContainer
var _notice_label: Label
var _tab_row: HBoxContainer
var _filter_flow: HFlowContainer
var _item_list_vbox: VBoxContainer
var _right_vbox: VBoxContainer


func _ready() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and not gs.roster.is_empty():
		_unit_idx = clampi(int(gs.selected_hub_unit_idx), 0, gs.roster.size() - 1)
		if int(gs.shop_initial_tab) >= 0 and int(gs.shop_initial_tab) <= ShopTab.SELL:
			_shop_tab = int(gs.shop_initial_tab)
			gs.shop_initial_tab = ShopTab.WEAPONS
		if str(gs.shop_filter_job_key) != "":
			_shop_tab = ShopTab.WEAPONS
			_job_filter = str(gs.shop_filter_job_key)
			gs.shop_filter_job_key = ""
	_build_ui()
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var gs: Node = get_node_or_null("/root/GameState")
		match event.keycode:
			KEY_ESCAPE:
				_go_scene("res://scenes/hub.tscn")
			KEY_1:
				_go_scene("res://scenes/character_page.tscn")
			KEY_2:
				_go_scene("res://scenes/class_hall.tscn")
			KEY_TAB:
				if gs != null and gs.roster.size() > 0:
					_unit_idx = (_unit_idx + 1) % gs.roster.size()
					gs.selected_hub_unit_idx = _unit_idx
					_refresh()


func _go_scene(path: String) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.selected_hub_unit_idx = _unit_idx
		gs.change_scene_fast(path)
	else:
		get_tree().change_scene_to_file(path)


func _build_ui() -> void:
	UITheme.add_backdrop(self, "res://assets/art/bg_armory.svg", 0.20)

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
	top_row.add_theme_constant_override("separation", 10)
	top_vbox.add_child(top_row)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 1)
	top_row.add_child(title_box)
	title_box.add_child(UITheme.make_label("🛍 商店街装备百货 · 10大职业武器系(T1→T4)与男女服饰", 18, UITheme.TEXT_PRIMARY))
	_notice_label = UITheme.make_label("进阶子职业无缝继承母职业武器系！周一补剂8折、黄昏精选85折；对比已装备自动标注 ↑ / ↓！", 12, UITheme.TEXT_SECONDARY)
	title_box.add_child(_notice_label)

	_top_stats_box = HBoxContainer.new()
	_top_stats_box.add_theme_constant_override("separation", 8)
	top_row.add_child(_top_stats_box)

	_nav_box = HBoxContainer.new()
	_nav_box.add_theme_constant_override("separation", 8)
	top_vbox.add_child(_nav_box)

	# Category Tabs
	_tab_row = HBoxContainer.new()
	_tab_row.add_theme_constant_override("separation", 8)
	root_vbox.add_child(_tab_row)

	# Main 2-column content
	var mid_hbox := HBoxContainer.new()
	mid_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_hbox.add_theme_constant_override("separation", 12)
	root_vbox.add_child(mid_hbox)

	# Left column: Filter bar + Scrollable Shop Items
	var left_panel := PanelContainer.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 1.65
	left_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_PANEL, Color(0.28, 0.48, 0.78, 0.78), 10, 1, 0, 12, 10))
	mid_hbox.add_child(left_panel)

	var left_vbox := VBoxContainer.new()
	left_vbox.add_theme_constant_override("separation", 8)
	left_panel.add_child(left_vbox)

	_filter_flow = HFlowContainer.new()
	_filter_flow.add_theme_constant_override("h_separation", 6)
	_filter_flow.add_theme_constant_override("v_separation", 6)
	left_vbox.add_child(_filter_flow)

	var item_scroll := ScrollContainer.new()
	item_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	item_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_vbox.add_child(item_scroll)

	var item_margin := MarginContainer.new()
	item_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item_margin.add_theme_constant_override("margin_right", 10)
	item_scroll.add_child(item_margin)

	_item_list_vbox = VBoxContainer.new()
	_item_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_item_list_vbox.add_theme_constant_override("separation", 8)
	item_margin.add_child(_item_list_vbox)

	# Right column: Party Selector + Live Comparison Inspector
	var right_panel := PanelContainer.new()
	right_panel.custom_minimum_size = Vector2(396, 0)
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_stretch_ratio = 1.0
	right_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_PANEL, Color(0.45, 0.36, 0.78, 0.80), 10, 1, 0, 12, 10))
	mid_hbox.add_child(right_panel)

	var right_scroll := ScrollContainer.new()
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_panel.add_child(right_scroll)

	var right_margin := MarginContainer.new()
	right_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_margin.add_theme_constant_override("margin_right", 10)
	right_scroll.add_child(right_margin)

	_right_vbox = VBoxContainer.new()
	_right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_vbox.add_theme_constant_override("separation", 7)
	right_margin.add_child(_right_vbox)


func _clear(node: Node) -> void:
	for c in node.get_children():
		c.queue_free()


func _refresh() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null or gs.roster.is_empty():
		return
	_unit_idx = clampi(_unit_idx, 0, gs.roster.size() - 1)
	var sel_u: UnitData = gs.roster[_unit_idx]

	_notice_label.text = "▸ " + gs.last_notice

	_clear(_top_stats_box)
	_top_stats_box.add_child(UITheme.make_badge("活动经费 %d" % gs.credits, UITheme.GOLD, 13))
	_top_stats_box.add_child(UITheme.make_badge("储物柜 %d 件" % gs.equipment_inventory.size(), UITheme.VIOLET, 13))
	if int(gs.get_weekday_info().get("consumable_discount_pct", 0)) > 0:
		_top_stats_box.add_child(UITheme.make_badge("周一补剂8折", UITheme.EMERALD, 12))
	if bool(gs.get_time_slot_info().get("evening_deals", false)):
		_top_stats_box.add_child(UITheme.make_badge("🌇黄昏特卖85折", UITheme.AMBER, 12))

	_clear(_nav_box)
	UITheme.add_town_nav_buttons(_nav_box, "armory_shop", gs, _unit_idx)

	_build_tabs(gs)
	_build_filters(gs, sel_u)
	var items: Array[ItemData] = _get_filtered_items(gs, sel_u)
	_ensure_valid_focus(items)
	_build_item_list(gs, sel_u, items)
	_build_right_inspector(gs, sel_u)


func _build_tabs(gs: Node) -> void:
	_clear(_tab_row)
	var tabs: Array[Dictionary] = [
		{"t": ShopTab.WEAPONS, "lbl": "⚔ 职业专属武器 (%d)" % ItemCatalog.SHOP_WEAPON_IDS.size(), "c": UITheme.CYAN},
		{"t": ShopTab.ARMORS, "lbl": "🧥 服饰 · 男/女/通用 (%d)" % ItemCatalog.SHOP_ARMOR_IDS.size(), "c": UITheme.CRIMSON},
		{"t": ShopTab.ACCESSORIES, "lbl": "💍 配饰 · 男/女/通用 (%d)" % ItemCatalog.SHOP_ACCESSORY_IDS.size(), "c": UITheme.VIOLET},
		{"t": ShopTab.CONSUMABLES, "lbl": "🥤 饮品与补给 (%d)" % ItemCatalog.SHOP_CONSUMABLE_IDS.size(), "c": UITheme.EMERALD},
		{"t": ShopTab.SELL, "lbl": "💰 出售闲置 (%d)" % gs.equipment_inventory.size(), "c": UITheme.GOLD},
	]
	for td in tabs:
		var t_val: int = int(td["t"])
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.text = ("▸ " if _shop_tab == t_val else "") + str(td["lbl"])
		UITheme.style_button(b, td["c"], _shop_tab == t_val, 13, 10, 7)
		b.pressed.connect(func() -> void:
			_shop_tab = t_val
			_focused_item_id = ""
			_refresh()
		)
		_tab_row.add_child(b)


func _build_filters(gs: Node, sel_u: UnitData) -> void:
	_clear(_filter_flow)
	if _shop_tab == ShopTab.WEAPONS:
		var party_fams: Dictionary = {}
		for u in gs.roster:
			party_fams[JobCatalog.get_weapon_family_for_job(u.job_key)] = true

		var base_opts: Array[Dictionary] = [
			{"k": "", "lbl": "全部10大武器系", "c": UITheme.CYAN},
			{"k": "__PARTY__", "lbl": "★ 当前队伍可用", "c": UITheme.GOLD},
		]
		for opt in base_opts:
			var k: String = str(opt["k"])
			var b := Button.new()
			b.text = str(opt["lbl"])
			UITheme.style_button(b, opt["c"], _job_filter == k, 12, 10, 4)
			b.pressed.connect(func() -> void:
				_job_filter = k
				_focused_item_id = ""
				_refresh()
			)
			_filter_flow.add_child(b)

		for jd in JobCatalog.get_all_base_jobs():
			var in_party: bool = party_fams.has(jd.id)
			var b := Button.new()
			b.text = ("● " if in_party else "") + jd.display_name + "系"
			UITheme.style_button(b, jd.accent_color, _job_filter == jd.id, 12, 9, 4)
			var cap_jk: String = jd.id
			b.pressed.connect(func() -> void:
				_job_filter = cap_jk
				_focused_item_id = ""
				_refresh()
			)
			_filter_flow.add_child(b)

	elif _shop_tab == ShopTab.ARMORS or _shop_tab == ShopTab.ACCESSORIES:
		var g_opts: Array[Dictionary] = [
			{"v": -1, "lbl": "全部服饰/配饰", "c": UITheme.VIOLET},
			{"v": -2, "lbl": "★ %s(%s)可穿戴" % [sel_u.unit_name, sel_u.get_gender_symbol()], "c": UITheme.GOLD},
			{"v": ItemData.GenderReq.ANY, "lbl": "男女通用", "c": UITheme.EMERALD},
			{"v": ItemData.GenderReq.MALE, "lbl": "♂ 仅限男性", "c": UITheme.gender_color(ItemData.GenderReq.MALE)},
			{"v": ItemData.GenderReq.FEMALE, "lbl": "♀ 仅限女性", "c": UITheme.gender_color(ItemData.GenderReq.FEMALE)},
		]
		for opt in g_opts:
			var gv: int = int(opt["v"])
			var b := Button.new()
			b.text = str(opt["lbl"])
			UITheme.style_button(b, opt["c"], _gender_filter == gv, 12, 10, 4)
			b.pressed.connect(func() -> void:
				_gender_filter = gv
				_focused_item_id = ""
				_refresh()
			)
			_filter_flow.add_child(b)


func _get_filtered_items(gs: Node, sel_u: UnitData) -> Array[ItemData]:
	var out: Array[ItemData] = []
	match _shop_tab:
		ShopTab.WEAPONS:
			if _job_filter == "":
				out = ItemCatalog.get_shop_weapons()
			elif _job_filter == "__PARTY__":
				var party_fams: Dictionary = {}
				for u in gs.roster:
					party_fams[JobCatalog.get_weapon_family_for_job(u.job_key)] = true
				for it in ItemCatalog.get_shop_weapons():
					if party_fams.has(JobCatalog.get_weapon_family_for_job(it.required_job_key)):
						out.append(it)
			else:
				out = ItemCatalog.get_shop_weapons(_job_filter)
		ShopTab.ARMORS:
			for it in ItemCatalog.get_shop_armors():
				if _gender_filter == -1:
					out.append(it)
				elif _gender_filter == -2:
					if gs.can_unit_equip_item(sel_u, it.id):
						out.append(it)
				elif it.gender_req == _gender_filter:
					out.append(it)
		ShopTab.ACCESSORIES:
			for it in ItemCatalog.get_shop_accessories():
				if _gender_filter == -1:
					out.append(it)
				elif _gender_filter == -2:
					if gs.can_unit_equip_item(sel_u, it.id):
						out.append(it)
				elif it.gender_req == _gender_filter:
					out.append(it)
		ShopTab.CONSUMABLES:
			out = ItemCatalog.get_shop_consumables()
		ShopTab.SELL:
			var seen: Dictionary = {}
			for eq_id in gs.equipment_inventory:
				if not seen.has(eq_id):
					seen[eq_id] = true
					var it: ItemData = ItemCatalog.get_item(str(eq_id))
					if it != null:
						out.append(it)
	return out


func _ensure_valid_focus(items: Array[ItemData]) -> void:
	if items.is_empty():
		_focused_item_id = ""
		return
	for it in items:
		if it.id == _focused_item_id:
			return
	_focused_item_id = items[0].id


func _build_item_list(gs: Node, sel_u: UnitData, items: Array[ItemData]) -> void:
	_clear(_item_list_vbox)
	if items.is_empty():
		var empty_card := PanelContainer.new()
		empty_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, UITheme.BORDER_SOFT, 8, 1, 0, 14, 14))
		var empty_msg: String = "储物柜中暂无闲置装备可出售。" if _shop_tab == ShopTab.SELL else "当前筛选条件下暂无商品，请切换筛选标签查看。"
		empty_card.add_child(UITheme.make_label(empty_msg, 13, UITheme.TEXT_MUTED, true))
		_item_list_vbox.add_child(empty_card)
		return

	var last_job_group: String = ""
	for it in items:
		# Visual section divider per job when showing multiple jobs in Weapons tab
		if _shop_tab == ShopTab.WEAPONS and (_job_filter == "" or _job_filter == "__PARTY__"):
			if it.required_job_key != last_job_group:
				last_job_group = it.required_job_key
				var gj: JobData = JobCatalog.get_job(last_job_group)
				if gj != null:
					var active_holders: PackedStringArray = []
					for ru in gs.roster:
						if JobCatalog.get_weapon_family_for_job(ru.job_key) == gj.id:
							active_holders.append(ru.unit_name)
					var right_hint: String = ("当前可用：" + " / ".join(active_holders)) if not active_holders.is_empty() else ("武器系：" + JobCatalog.get_job_weapon_style(gj.id))
					_item_list_vbox.add_child(UITheme.make_section_header(
						"%s系 · %s（T1→T4 · 含进阶子职业）" % [gj.display_name, JobCatalog.get_job_weapon_style(gj.id)],
						gj.accent_color,
						right_hint
					))

		_add_shop_item_card(gs, sel_u, it)


func _add_shop_item_card(gs: Node, sel_u: UnitData, it: ItemData) -> void:
	var is_focused: bool = (_focused_item_id == it.id)
	var is_equip: bool = (it.item_type != ItemData.ItemType.CONSUMABLE)
	var tcol: Color = UITheme.tier_color(it.gear_tier) if is_equip else UITheme.EMERALD
	var border_col: Color = UITheme.CYAN if is_focused else Color(tcol.r, tcol.g, tcol.b, 0.55)
	var bg_col: Color = UITheme.BG_CARD_SELECTED if is_focused else UITheme.BG_CARD

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UITheme.make_panel(bg_col, border_col, 9, 2 if is_focused else 1, 5, 12, 9))
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	var cap_focus_id: String = it.id
	card.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if _focused_item_id != cap_focus_id:
				_focused_item_id = cap_focus_id
				_refresh()
	)
	_item_list_vbox.add_child(card)

	var main_row := HBoxContainer.new()
	main_row.add_theme_constant_override("separation", 12)
	card.add_child(main_row)

	var left_v := VBoxContainer.new()
	left_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_v.add_theme_constant_override("separation", 5)
	main_row.add_child(left_v)

	# Line 1: Badges + Name + Owned count
	var head_r := HFlowContainer.new()
	head_r.add_theme_constant_override("h_separation", 6)
	head_r.add_theme_constant_override("v_separation", 4)
	left_v.add_child(head_r)

	if is_equip:
		head_r.add_child(UITheme.make_badge(ItemData.tier_label(it.gear_tier), tcol, 11))
		head_r.add_child(UITheme.make_badge(ItemCatalog.get_rarity_tag(it.rarity), UITheme.rarity_color(it.rarity), 11))
		if it.item_type == ItemData.ItemType.WEAPON and it.required_job_key != "":
			var req_j: JobData = JobCatalog.get_job(it.required_job_key)
			var jcol: Color = req_j.accent_color if req_j != null else UITheme.CYAN
			var jname: String = req_j.display_name if req_j != null else it.required_job_key
			head_r.add_child(UITheme.make_badge("职业：%s" % jname, jcol, 11))
		elif it.item_type == ItemData.ItemType.ARMOR or it.item_type == ItemData.ItemType.ACCESSORY:
			head_r.add_child(UITheme.make_badge(ItemData.gender_label(it.gender_req), UITheme.gender_color(it.gender_req), 11))
	else:
		head_r.add_child(UITheme.make_badge("补给品", UITheme.EMERALD, 11))

	head_r.add_child(UITheme.make_label(it.display_name, 15, UITheme.TEXT_PRIMARY))

	if it.item_type == ItemData.ItemType.CONSUMABLE:
		head_r.add_child(UITheme.make_badge("持有 %d" % gs.get_consumable_count(it.id), UITheme.EMERALD, 11))
	else:
		var cnt: int = gs.equipment_inventory.count(it.id)
		if cnt > 0:
			head_r.add_child(UITheme.make_badge("库存 %d" % cnt, UITheme.GOLD, 11))

	# Line 2: Stats brief + description
	var stats_text: String = ItemCatalog.format_item_stats_brief(it) if is_equip else it.description
	left_v.add_child(UITheme.make_label(stats_text, 12, UITheme.TEXT_PRIMARY if is_equip else UITheme.TEXT_SECONDARY, true))

	# Line 3: Party Eligibility & Per-Character ↑ / ↓ Comparison!
	var party_info: Dictionary = {}
	var best_equip_target: UnitData = null
	var best_equip_cmp: Dictionary = {}
	if is_equip:
		party_info = ItemCatalog.get_party_equip_info(gs.roster, it)
		var equip_now: Array = party_info.get("equip_now", [])
		var switch_units: Array = party_info.get("switch_job_units", [])

		var party_flow := HFlowContainer.new()
		party_flow.add_theme_constant_override("h_separation", 6)
		party_flow.add_theme_constant_override("v_separation", 4)
		left_v.add_child(party_flow)

		if not equip_now.is_empty():
			party_flow.add_child(UITheme.make_label("队伍可装备：", 12, UITheme.TEXT_SECONDARY))
			for entry in equip_now:
				var eu: UnitData = entry["unit"]
				var cmp: Dictionary = entry["comparison"]
				var arrow_str: String = str(cmp["arrow"])
				var trend: String = str(cmp["trend"])
				var b_col: Color = UITheme.trend_color(trend)
				var tag_txt: String = "%s%s %s" % [eu.unit_name, eu.get_gender_symbol(), "已装备" if bool(cmp["is_same_item"]) else arrow_str]
				party_flow.add_child(UITheme.make_badge(tag_txt, b_col, 11))
				if eu.id == sel_u.id:
					best_equip_target = eu
					best_equip_cmp = cmp
			# If selected unit cannot equip, default quick-equip target to first eligible party member
			if best_equip_target == null:
				best_equip_target = equip_now[0]["unit"]
				best_equip_cmp = equip_now[0]["comparison"]
		else:
			if it.item_type == ItemData.ItemType.WEAPON:
				var req_j: JobData = party_info.get("job_data", null)
				var jn: String = req_j.display_name if req_j != null else it.required_job_key
				var sw_names: PackedStringArray = []
				for su in switch_units:
					sw_names.append(su.unit_name)
				var hint_txt: String = "当前无人就职【%s】" % jn
				if not sw_names.is_empty():
					hint_txt += "（%s 转职后可装备）" % "/".join(sw_names)
				party_flow.add_child(UITheme.make_badge(hint_txt, UITheme.TEXT_MUTED, 11))
			else:
				party_flow.add_child(UITheme.make_badge("当前队伍无人符合性别要求", UITheme.CRIMSON, 11))

		# Line 4: Explicit stat delta pills (↑ / ↓) for the comparison target!
		if best_equip_target != null and not best_equip_cmp.is_empty():
			var pills: Array = best_equip_cmp.get("summary_pills", [])
			var delta_row := HBoxContainer.new()
			delta_row.add_theme_constant_override("separation", 6)
			left_v.add_child(delta_row)
			var prefix_lbl := UITheme.make_label("对比%s当前：" % best_equip_target.unit_name, 11, UITheme.TEXT_SECONDARY)
			prefix_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			delta_row.add_child(prefix_lbl)
			if bool(best_equip_cmp["is_same_item"]):
				delta_row.add_child(UITheme.make_badge("= 已装备同款", UITheme.TEXT_MUTED, 11))
			elif pills.is_empty():
				delta_row.add_child(UITheme.make_badge("= 数值持平", UITheme.TEXT_MUTED, 11))
			else:
				var pills_flow := UITheme.make_delta_pills_row(pills, 7)
				pills_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				delta_row.add_child(pills_flow)

	# Right Actions Column
	var act_v := VBoxContainer.new()
	act_v.alignment = BoxContainer.ALIGNMENT_CENTER
	act_v.custom_minimum_size = Vector2(158, 0)
	act_v.add_theme_constant_override("separation", 5)
	main_row.add_child(act_v)

	var cap_iid: String = it.id
	if _shop_tab == ShopTab.SELL:
		var sell_p: int = it.get_sell_price()
		if sell_p <= 0:
			var prot := UITheme.make_badge("限定纪念品 · 不可出售", UITheme.GOLD, 11)
			act_v.add_child(prot)
		else:
			var sell_btn := Button.new()
			sell_btn.text = "出售 +%d 经费" % sell_p
			UITheme.style_button(sell_btn, UITheme.GOLD, true, 12, 10, 6)
			sell_btn.pressed.connect(func() -> void:
				gs.sell_item(cap_iid)
				_refresh()
			)
			act_v.add_child(sell_btn)
		if is_equip and best_equip_target != null and not bool(best_equip_cmp.get("is_same_item", false)):
			var eq_btn := Button.new()
			eq_btn.text = "给%s装备" % best_equip_target.unit_name
			UITheme.style_button(eq_btn, UITheme.CYAN, false, 12, 10, 5)
			var cap_u: UnitData = best_equip_target
			eq_btn.pressed.connect(func() -> void:
				gs.equip_item(cap_u, cap_iid)
				_refresh()
			)
			act_v.add_child(eq_btn)
	else:
		var eff_price: int = gs.get_effective_item_price(it.id)
		var is_disc: bool = (eff_price > 0 and eff_price < it.price)
		if is_disc:
			var d_tag: String = "🌇黄昏85折" if gs.is_evening_deal(it.id) else "周一8折"
			act_v.add_child(UITheme.make_badge("%s (原%d)" % [d_tag, it.price], UITheme.CRIMSON, 10))
		var can_afford: bool = gs.credits >= eff_price
		if is_equip and best_equip_target != null:
			var b_eq := Button.new()
			var arrow_s: String = str(best_equip_cmp.get("arrow", ""))
			var is_up: bool = str(best_equip_cmp.get("trend", "")) in ["up", "mixed_up"]
			var btn_col: Color = UITheme.EMERALD if is_up else UITheme.GOLD
			b_eq.text = "购并装 %s%s · %d" % [best_equip_target.unit_name, (" " + arrow_s) if arrow_s != "=" else "", eff_price]
			b_eq.disabled = not can_afford
			UITheme.style_button(b_eq, btn_col, can_afford, 12, 10, 6)
			var cap_u: UnitData = best_equip_target
			b_eq.pressed.connect(func() -> void:
				_focused_item_id = cap_iid
				gs.buy_and_equip_item(cap_iid, cap_u)
				_refresh()
			)
			act_v.add_child(b_eq)

			var b_store := Button.new()
			b_store.text = "仅存库 (%d 经费)" % eff_price
			b_store.disabled = not can_afford
			UITheme.style_button(b_store, UITheme.CYAN, false, 11, 8, 4)
			b_store.pressed.connect(func() -> void:
				_focused_item_id = cap_iid
				gs.buy_item(cap_iid)
				_refresh()
			)
			act_v.add_child(b_store)
		else:
			var buy_btn := Button.new()
			buy_btn.text = "购买 · %d 经费" % eff_price
			buy_btn.disabled = not can_afford
			UITheme.style_button(buy_btn, UITheme.GOLD, can_afford, 13, 12, 7)
			buy_btn.pressed.connect(func() -> void:
				_focused_item_id = cap_iid
				gs.buy_item(cap_iid)
				_refresh()
			)
			act_v.add_child(buy_btn)


func _build_right_inspector(gs: Node, sel_u: UnitData) -> void:
	_clear(_right_vbox)
	var focused_it: ItemData = ItemCatalog.get_item(_focused_item_id) if _focused_item_id != "" else null

	# 1. Party Selector Cards (showing immediate eligibility + ↑/↓ for focused item)
	_right_vbox.add_child(UITheme.make_section_header("队伍对比对象 [TAB切换]", UITheme.CYAN))
	for i in range(gs.roster.size()):
		var u: UnitData = gs.roster[i]
		var is_sel: bool = (i == _unit_idx)
		var prof: Dictionary = JobCatalog.get_character_profile(u.id)
		var accent: Color = prof.get("accent_color", UITheme.CYAN)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 52)
		btn.add_theme_stylebox_override("normal", UITheme.make_panel(UITheme.BG_CARD_SELECTED if is_sel else UITheme.BG_CARD, accent if is_sel else UITheme.BORDER_SOFT, 8, 2 if is_sel else 1, 4 if is_sel else 0, 8, 6))
		btn.add_theme_stylebox_override("hover", UITheme.make_panel(UITheme.BG_CARD_HOVER, accent, 8, 2, 4, 8, 6))
		btn.add_theme_stylebox_override("pressed", UITheme.make_panel(UITheme.BG_CARD_SELECTED, accent, 8, 2, 4, 8, 6))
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
		row.offset_right = -10
		row.offset_top = 6
		row.offset_bottom = -6
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 8)
		btn.add_child(row)

		row.add_child(UITheme.make_framed_icon(u.portrait_path, Vector2(38, 38), accent, 6))

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_theme_constant_override("separation", 2)
		row.add_child(info)

		var l1 := UITheme.make_label("%s %s · Lv.%d" % [u.unit_name, u.get_gender_symbol(), u.level], 14, UITheme.TEXT_PRIMARY)
		l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(l1)
		var l2 := UITheme.make_label("%s (JLv.%d)" % [u.job_name, u.get_job_level(u.job_key)], 11, accent.darkened(0.20))
		l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(l2)

		if focused_it != null and focused_it.item_type != ItemData.ItemType.CONSUMABLE:
			var cmp: Dictionary = ItemCatalog.compare_equip_for_unit(u, focused_it)
			if bool(cmp["can_equip"]):
				var status_txt: String = "已装" if bool(cmp["is_same_item"]) else ("可装 " + str(cmp["arrow"]))
				var st_col: Color = UITheme.TEXT_MUTED if bool(cmp["is_same_item"]) else UITheme.trend_color(str(cmp["trend"]))
				var badge := UITheme.make_badge(status_txt, st_col, 11)
				badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(badge)
			else:
				var badge := UITheme.make_badge(str(cmp["reason"]), UITheme.TEXT_MUTED, 10)
				badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(badge)

		_right_vbox.add_child(btn)

	# 2. Focused Item Side-by-Side Comparison Card
	if focused_it != null and focused_it.item_type != ItemData.ItemType.CONSUMABLE:
		var cmp: Dictionary = ItemCatalog.compare_equip_for_unit(sel_u, focused_it)
		var cur_it: ItemData = cmp.get("current_item", null)
		var can_eq: bool = bool(cmp["can_equip"])

		_right_vbox.add_child(UITheme.make_section_header(
			"数值对比 · %s (%s)" % [sel_u.unit_name, ItemData.type_label(focused_it.item_type)],
			UITheme.trend_color(str(cmp["trend"])) if can_eq else UITheme.TEXT_MUTED,
			"综合 " + str(cmp["arrow"]) if can_eq else str(cmp["reason"])
		))

		var cmp_card := PanelContainer.new()
		var c_border: Color = UITheme.trend_color(str(cmp["trend"])) if can_eq else UITheme.BORDER_SOFT
		cmp_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, c_border, 9, 1, 4, 12, 10))
		_right_vbox.add_child(cmp_card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 6)
		cmp_card.add_child(cv)

		cv.add_child(UITheme.make_label("当前装备：%s" % (cur_it.display_name if cur_it != null else "（空槽位）"), 12, UITheme.TEXT_SECONDARY))
		cv.add_child(UITheme.make_label("选中商品：%s (%s)" % [focused_it.display_name, ItemData.tier_label(focused_it.gear_tier)], 13, UITheme.TEXT_PRIMARY))

		if not can_eq:
			cv.add_child(UITheme.make_badge("⚠ %s 无法装备：%s" % [sel_u.unit_name, str(cmp["reason"])], UITheme.CRIMSON, 12))
			if focused_it.item_type == ItemData.ItemType.WEAPON and focused_it.required_job_key != "" and JobCatalog.can_unit_use_job(sel_u.id, focused_it.required_job_key):
				var req_j: JobData = JobCatalog.get_job(focused_it.required_job_key)
				var jump_job_btn := Button.new()
				jump_job_btn.text = "✦ 去职业沙龙给%s转职【%s】 →" % [sel_u.unit_name, req_j.display_name if req_j != null else focused_it.required_job_key]
				UITheme.style_button(jump_job_btn, req_j.accent_color if req_j != null else UITheme.CRIMSON, false, 12, 10, 6)
				jump_job_btn.pressed.connect(func() -> void: _go_scene("res://scenes/class_hall.tscn"))
				cv.add_child(jump_job_btn)
		else:
			var stat_rows: Array[Dictionary] = [
				{"k": "atk", "lbl": "ATK 攻击", "cur": sel_u.get_eff_atk(), "max": 32.0, "c": UITheme.CRIMSON, "suf": ""},
				{"k": "def", "lbl": "DEF 防御", "cur": sel_u.get_eff_def(), "max": 24.0, "c": Color(0.24, 0.56, 0.88), "suf": ""},
				{"k": "hp", "lbl": "HP 生命", "cur": sel_u.get_eff_max_hp(), "max": 68.0, "c": UITheme.EMERALD, "suf": ""},
				{"k": "mp", "lbl": "MP 灵能", "cur": sel_u.get_eff_max_mp(), "max": 48.0, "c": UITheme.CYAN, "suf": ""},
				{"k": "spd", "lbl": "SPD 速度", "cur": sel_u.get_eff_spd(), "max": 28.0, "c": UITheme.GOLD, "suf": ""},
				{"k": "skl", "lbl": "SKL 技巧", "cur": sel_u.get_eff_skl(), "max": 30.0, "c": UITheme.VIOLET, "suf": ""},
			]
			var deltas: Dictionary = cmp.get("deltas", {})
			for sr in stat_rows:
				var k: String = str(sr["k"])
				var d: int = int(deltas.get(k, 0))
				var cur_v: int = int(sr["cur"])
				var nxt_v: int = cur_v + d
				var d_str: String = "—"
				var d_col: Color = UITheme.TEXT_MUTED
				if d > 0:
					d_str = "+%d ↑" % d
					d_col = UITheme.EMERALD
				elif d < 0:
					d_str = "%d ↓" % d
					d_col = UITheme.CRIMSON
				cv.add_child(UITheme.make_stat_row(
					str(sr["lbl"]),
					"%d→%d" % [cur_v, nxt_v] if d != 0 else "%d" % cur_v,
					clampf(float(nxt_v) / float(sr["max"]), 0.05, 1.0),
					sr["c"],
					d_str,
					d_col,
					56, 56, 48
				))

			# Extra sub-stat deltas (MOV / Hit / Crit / Avo / MP Regen / Range)
			var extra_pills: Array = []
			for p in cmp.get("summary_pills", []):
				if str(p.get("key", "")) in ["mov", "hit", "crit", "avo", "mp_regen", "max_range", "mastery"]:
					extra_pills.append(p)
			if not extra_pills.is_empty():
				cv.add_child(UITheme.make_delta_pills_row(extra_pills, 8))

	# 3. Selected Character Current Full Loadout Summary + Quick Jump
	_right_vbox.add_child(UITheme.make_section_header("%s 当前三槽位装备" % sel_u.unit_name, UITheme.VIOLET))
	var slots_card := PanelContainer.new()
	slots_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, UITheme.BORDER_SOFT, 9, 1, 0, 10, 8))
	_right_vbox.add_child(slots_card)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	slots_card.add_child(sv)

	for sl in [
		{"lbl": "武器", "id": sel_u.weapon_id, "c": UITheme.CYAN},
		{"lbl": "服饰", "id": sel_u.armor_id, "c": UITheme.CRIMSON},
		{"lbl": "配饰", "id": sel_u.accessory_id, "c": UITheme.VIOLET},
	]:
		var sit: ItemData = ItemCatalog.get_item(str(sl["id"])) if str(sl["id"]) != "" else null
		var srow := HBoxContainer.new()
		srow.add_theme_constant_override("separation", 6)
		sv.add_child(srow)
		srow.add_child(UITheme.make_badge(str(sl["lbl"]), sl["c"], 10))
		if sit != null:
			srow.add_child(UITheme.make_badge(ItemData.tier_label(sit.gear_tier), UITheme.tier_color(sit.gear_tier), 10))
			var nl := UITheme.make_label(sit.display_name, 12, UITheme.TEXT_PRIMARY)
			nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			srow.add_child(nl)
		else:
			srow.add_child(UITheme.make_label("（未装备）", 12, UITheme.TEXT_MUTED))

	var quick_row := HBoxContainer.new()
	quick_row.add_theme_constant_override("separation", 8)
	_right_vbox.add_child(quick_row)

	var to_char_btn := Button.new()
	to_char_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	to_char_btn.text = "🏠 去档案页整备装备"
	UITheme.style_button(to_char_btn, UITheme.CYAN, false, 12, 10, 6)
	to_char_btn.pressed.connect(func() -> void:
		gs.character_initial_tab = 1
		_go_scene("res://scenes/character_page.tscn")
	)
	quick_row.add_child(to_char_btn)

	var to_hall_btn := Button.new()
	to_hall_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	to_hall_btn.text = "✦ 去职业沙龙转职"
	UITheme.style_button(to_hall_btn, UITheme.CRIMSON, false, 12, 10, 6)
	to_hall_btn.pressed.connect(func() -> void: _go_scene("res://scenes/class_hall.tscn"))
	quick_row.add_child(to_hall_btn)
