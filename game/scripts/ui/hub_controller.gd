extends Control

var _selected_unit_idx: int = 0

var _credits_label: Label
var _progress_label: Label
var _notice_label: Label

var _roster_list: VBoxContainer
var _unit_detail_label: Label
var _train_hp_btn: Button
var _train_atk_btn: Button
var _train_spd_btn: Button

var _equipped_list: VBoxContainer
var _inventory_list: VBoxContainer
var _shop_list: VBoxContainer
var _mission_list: VBoxContainer
var _deploy_btn: Button


func _ready() -> void:
	_build_ui()
	_refresh_all()


func _make_panel_style(bg_color: Color, border_color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.08, 0.11, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var main_vbox := VBoxContainer.new()
	main_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_vbox.offset_left = 18
	main_vbox.offset_right = -18
	main_vbox.offset_top = 14
	main_vbox.offset_bottom = -14
	main_vbox.add_theme_constant_override("separation", 12)
	add_child(main_vbox)

	var panel_bg := Color(0.10, 0.12, 0.17, 0.96)
	var border_blue := Color(0.28, 0.56, 0.88, 0.90)
	var border_amber := Color(0.88, 0.64, 0.20, 0.90)

	# Top Bar
	var top_panel := PanelContainer.new()
	top_panel.add_theme_stylebox_override("panel", _make_panel_style(panel_bg, border_blue))
	main_vbox.add_child(top_panel)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 16)
	top_panel.add_child(top_hbox)

	var title_lbl := Label.new()
	title_lbl.text = "PROJECT VIGIL — 事务所指挥终端"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(title_lbl)

	_credits_label = Label.new()
	_credits_label.modulate = Color(1.0, 0.86, 0.32)
	top_hbox.add_child(_credits_label)

	_progress_label = Label.new()
	_progress_label.modulate = Color(0.65, 0.88, 1.0)
	top_hbox.add_child(_progress_label)

	var reset_btn := Button.new()
	reset_btn.text = "重置存档"
	reset_btn.pressed.connect(_on_reset_pressed)
	top_hbox.add_child(reset_btn)

	# Status Notice Bar
	_notice_label = Label.new()
	_notice_label.modulate = Color(0.82, 0.92, 0.78)
	main_vbox.add_child(_notice_label)

	# 3-Column Content
	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 12)
	main_vbox.add_child(cols)

	# Left Column: Squad & Stat Training
	var left_panel := PanelContainer.new()
	left_panel.add_theme_stylebox_override("panel", _make_panel_style(panel_bg, border_blue))
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(left_panel)

	var left_vbox := VBoxContainer.new()
	left_vbox.add_theme_constant_override("separation", 10)
	left_panel.add_child(left_vbox)

	var left_title := Label.new()
	left_title.text = "【1. 小队管理与强化】"
	left_vbox.add_child(left_title)

	_roster_list = VBoxContainer.new()
	_roster_list.add_theme_constant_override("separation", 6)
	left_vbox.add_child(_roster_list)

	_unit_detail_label = Label.new()
	_unit_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_unit_detail_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vbox.add_child(_unit_detail_label)

	var train_title := Label.new()
	train_title.text = "基础属性训练:"
	left_vbox.add_child(train_title)

	var train_hbox := HBoxContainer.new()
	train_hbox.add_theme_constant_override("separation", 6)
	left_vbox.add_child(train_hbox)

	_train_hp_btn = Button.new()
	_train_hp_btn.text = "+3 HP (100)"
	_train_hp_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_train_hp_btn.pressed.connect(func() -> void: _on_train("hp"))
	train_hbox.add_child(_train_hp_btn)

	_train_atk_btn = Button.new()
	_train_atk_btn.text = "+1 ATK (120)"
	_train_atk_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_train_atk_btn.pressed.connect(func() -> void: _on_train("atk"))
	train_hbox.add_child(_train_atk_btn)

	_train_spd_btn = Button.new()
	_train_spd_btn.text = "+1 SPD (120)"
	_train_spd_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_train_spd_btn.pressed.connect(func() -> void: _on_train("spd"))
	train_hbox.add_child(_train_spd_btn)

	# Middle Column: Mastery Loadout & Black Market Shop
	var mid_panel := PanelContainer.new()
	mid_panel.add_theme_stylebox_override("panel", _make_panel_style(panel_bg, border_blue))
	mid_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_panel.size_flags_stretch_ratio = 1.25
	cols.add_child(mid_panel)

	var mid_scroll := ScrollContainer.new()
	mid_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_panel.add_child(mid_scroll)

	var mid_vbox := VBoxContainer.new()
	mid_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_vbox.add_theme_constant_override("separation", 10)
	mid_scroll.add_child(mid_vbox)

	var mid_title := Label.new()
	mid_title.text = "【2. 特质装配与黑市商店】"
	mid_vbox.add_child(mid_title)

	var eq_lbl := Label.new()
	eq_lbl.text = "已装配特质 (最多 3 个):"
	eq_lbl.modulate = Color(0.65, 0.88, 1.0)
	mid_vbox.add_child(eq_lbl)

	_equipped_list = VBoxContainer.new()
	_equipped_list.add_theme_constant_override("separation", 6)
	mid_vbox.add_child(_equipped_list)

	var inv_lbl := Label.new()
	inv_lbl.text = "特质仓库 (可装配给当前角色):"
	inv_lbl.modulate = Color(0.70, 0.95, 0.75)
	mid_vbox.add_child(inv_lbl)

	_inventory_list = VBoxContainer.new()
	_inventory_list.add_theme_constant_override("separation", 6)
	mid_vbox.add_child(_inventory_list)

	var shop_lbl := Label.new()
	shop_lbl.text = "黑市特质商店:"
	shop_lbl.modulate = Color(1.0, 0.85, 0.45)
	mid_vbox.add_child(shop_lbl)

	_shop_list = VBoxContainer.new()
	_shop_list.add_theme_constant_override("separation", 6)
	mid_vbox.add_child(_shop_list)

	# Right Column: Missions & Deploy
	var right_panel := PanelContainer.new()
	right_panel.add_theme_stylebox_override("panel", _make_panel_style(panel_bg, border_amber))
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(right_panel)

	var right_vbox := VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 10)
	right_panel.add_child(right_vbox)

	var right_title := Label.new()
	right_title.text = "【3. 委派任务出击】"
	right_vbox.add_child(right_title)

	_mission_list = VBoxContainer.new()
	_mission_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mission_list.add_theme_constant_override("separation", 8)
	right_vbox.add_child(_mission_list)

	_deploy_btn = Button.new()
	_deploy_btn.text = "出击任务 (Deploy)"
	_deploy_btn.custom_minimum_size = Vector2(0, 48)
	_deploy_btn.pressed.connect(_on_deploy_pressed)
	right_vbox.add_child(_deploy_btn)


func _clear_children(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _refresh_all() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return

	_credits_label.text = "信用点: %d" % gs.credits
	_progress_label.text = "已完成任务: %d / 3" % gs.completed_mission_ids.size()
	_notice_label.text = "终端提示: " + gs.last_notice

	if _selected_unit_idx >= gs.roster.size():
		_selected_unit_idx = 0
	var current_unit: UnitData = gs.roster[_selected_unit_idx]

	# 1. Roster
	_clear_children(_roster_list)
	for i in range(gs.roster.size()):
		var u: UnitData = gs.roster[i]
		var btn := Button.new()
		var prefix: String = "▶ " if i == _selected_unit_idx else ""
		btn.text = "%s%s (%s)  |  HP %d  ATK %d  SPD %d  特质 %d/%d" % [
			prefix, u.unit_name, u.job_name, u.max_hp, u.atk, u.spd, u.masteries.size(), GameStateData.MAX_MASTERY_SLOTS
		]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var idx: int = i
		btn.pressed.connect(func() -> void:
			_selected_unit_idx = idx
			_refresh_all()
		)
		_roster_list.add_child(btn)

	var rng_str: String = "%d" % current_unit.min_attack_range if current_unit.min_attack_range == current_unit.max_attack_range else "%d-%d" % [current_unit.min_attack_range, current_unit.max_attack_range]
	_unit_detail_label.text = (
		"当前选中: %s (%s)\n" % [current_unit.unit_name, current_unit.job_name]
		+ "HP: %d   ATK: %d   DEF: %d\n" % [current_unit.max_hp, current_unit.atk, current_unit.def]
		+ "SPD: %d   SKL: %d   MOV: %d   RNG: %s" % [current_unit.spd, current_unit.skl, current_unit.move_range, rng_str]
	)
	_train_hp_btn.disabled = gs.credits < gs.get_training_cost("hp")
	_train_atk_btn.disabled = gs.credits < gs.get_training_cost("atk")
	_train_spd_btn.disabled = gs.credits < gs.get_training_cost("spd")

	# 2a. Equipped Masteries
	_clear_children(_equipped_list)
	var equipped_ids: Array[String] = []
	for m in current_unit.masteries:
		equipped_ids.append(m.id)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var lbl := Label.new()
		lbl.text = "[%s] %s" % [m.display_name, m.description]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(lbl)
		var unequip_btn := Button.new()
		unequip_btn.text = "卸下"
		var mid: String = m.id
		unequip_btn.pressed.connect(func() -> void:
			gs.unequip_mastery(current_unit, mid)
			_refresh_all()
		)
		row.add_child(unequip_btn)
		_equipped_list.add_child(row)

	# 2b. Inventory Masteries (unlocked but not equipped on this unit)
	_clear_children(_inventory_list)
	var slots_full: bool = current_unit.masteries.size() >= GameStateData.MAX_MASTERY_SLOTS
	for mid in gs.unlocked_mastery_ids:
		if equipped_ids.has(mid):
			continue
		var m: MasteryData = MasteryCatalog.get_mastery(mid)
		if m == null:
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var lbl := Label.new()
		lbl.text = "[%s] %s" % [m.display_name, m.description]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(lbl)
		var eq_btn := Button.new()
		eq_btn.text = "装配"
		eq_btn.disabled = slots_full
		var m_id_cap: String = mid
		eq_btn.pressed.connect(func() -> void:
			gs.equip_mastery(current_unit, m_id_cap)
			_refresh_all()
		)
		row.add_child(eq_btn)
		_inventory_list.add_child(row)

	# 2c. Shop Masteries
	_clear_children(_shop_list)
	var any_shop: bool = false
	for entry in MasteryCatalog.get_shop_entries():
		var sid: String = str(entry["id"])
		if gs.unlocked_mastery_ids.has(sid):
			continue
		any_shop = true
		var sm: MasteryData = entry["data"]
		var cost: int = int(entry["cost"])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var lbl := Label.new()
		lbl.text = "[%s] %s" % [sm.display_name, sm.description]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(lbl)
		var buy_btn := Button.new()
		buy_btn.text = "购买 (%d)" % cost
		buy_btn.disabled = gs.credits < cost
		buy_btn.pressed.connect(func() -> void:
			gs.buy_mastery(sid)
			_refresh_all()
		)
		row.add_child(buy_btn)
		_shop_list.add_child(row)
	if not any_shop:
		var empty_lbl := Label.new()
		empty_lbl.text = "黑市特质已全部解锁！"
		empty_lbl.modulate = Color(0.65, 0.70, 0.78)
		_shop_list.add_child(empty_lbl)

	# 3. Missions
	_clear_children(_mission_list)
	for m_info in MissionCatalog.get_all_missions():
		var m_id: String = str(m_info["id"])
		var is_sel: bool = (m_id == gs.current_mission_id)
		var is_done: bool = gs.completed_mission_ids.has(m_id)
		var btn := Button.new()
		var sel_tag: String = "▶ " if is_sel else ""
		var done_tag: String = " [已完成]" if is_done else ""
		btn.text = "%s%s (%s)%s\n奖励: +%d 信用点\n%s" % [
			sel_tag, str(m_info["title"]), str(m_info["difficulty"]), done_tag, int(m_info["reward_credits"]), str(m_info["description"])
		]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(func() -> void:
			gs.current_mission_id = m_id
			_refresh_all()
		)
		_mission_list.add_child(btn)


func _on_train(stat_type: String) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and _selected_unit_idx < gs.roster.size():
		gs.train_unit(gs.roster[_selected_unit_idx], stat_type)
		_refresh_all()


func _on_reset_pressed() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.reset_to_defaults(true)
		_selected_unit_idx = 0
		_refresh_all()


func _on_deploy_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/battle.tscn")
