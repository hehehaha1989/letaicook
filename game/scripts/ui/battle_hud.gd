class_name BattleHUD
extends CanvasLayer

signal end_turn_pressed
signal wait_pressed
signal cancel_pressed
signal confirm_attack_pressed
signal restart_pressed
signal return_to_hub_pressed
signal skills_menu_pressed
signal items_menu_pressed
signal skill_selected(skill_id: String)
signal item_selected(item_id: String)
signal dungeon_continue_pressed
signal dungeon_reload_checkpoint_pressed
signal dungeon_retreat_pressed

var _phase_label: Label
var _end_turn_btn: Button
var _restart_btn: Button
var _log_label: Label

var _unit_panel: PanelContainer
var _unit_info_label: Label

var _terrain_panel: PanelContainer
var _terrain_label: Label
var _skills_btn: Button
var _items_btn: Button
var _wait_btn: Button
var _cancel_btn: Button

var _sub_menu_panel: PanelContainer
var _sub_menu_title: Label
var _sub_menu_vbox: VBoxContainer

var _forecast_panel: PanelContainer
var _forecast_label: Label
var _confirm_attack_btn: Button
var _cancel_attack_btn: Button

var _result_overlay: CenterContainer
var _result_label: Label
var _result_btns_box: HBoxContainer


func _ready() -> void:
	_build_ui()


func _make_panel_style(bg_color: Color, border_color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var dark_bg := Color(0.08, 0.10, 0.14, 0.90)
	var border_blue := Color(0.26, 0.52, 0.84, 0.90)
	var border_red := Color(0.86, 0.30, 0.30, 0.92)

	# Top bar
	var top_bar := PanelContainer.new()
	top_bar.add_theme_stylebox_override("panel", _make_panel_style(dark_bg, border_blue))
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 16
	top_bar.offset_right = -16
	top_bar.offset_top = 12
	top_bar.offset_bottom = 60
	root.add_child(top_bar)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 14)
	top_bar.add_child(top_hbox)

	_phase_label = Label.new()
	_phase_label.text = "第 1 回合 — 我方行动"
	_phase_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(_phase_label)

	var controls_hint := Label.new()
	controls_hint.text = "左键: 选人/移动/攻击/释放 | 右键: 取消 | WASD/滚轮/QE: 镜头"
	controls_hint.modulate = Color(0.75, 0.80, 0.88)
	top_hbox.add_child(controls_hint)

	_end_turn_btn = Button.new()
	_end_turn_btn.text = "结束回合"
	_end_turn_btn.pressed.connect(func() -> void: end_turn_pressed.emit())
	top_hbox.add_child(_end_turn_btn)

	_restart_btn = Button.new()
	_restart_btn.text = "重开本场"
	_restart_btn.pressed.connect(func() -> void: restart_pressed.emit())
	top_hbox.add_child(_restart_btn)

	var hub_btn := Button.new()
	hub_btn.text = "返回城区"
	hub_btn.pressed.connect(func() -> void: return_to_hub_pressed.emit())
	top_hbox.add_child(hub_btn)

	# Top-center combat log banner
	_log_label = Label.new()
	_log_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_log_label.offset_left = 140
	_log_label.offset_right = -140
	_log_label.offset_top = 68
	_log_label.offset_bottom = 98
	_log_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_log_label.modulate = Color(1.0, 0.92, 0.55)
	_log_label.text = "点击我方蓝色光环单位开始行动。"
	root.add_child(_log_label)

	# Bottom-left unit inspector
	_unit_panel = PanelContainer.new()
	_unit_panel.add_theme_stylebox_override("panel", _make_panel_style(dark_bg, border_blue))
	_unit_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_unit_panel.offset_left = 16
	_unit_panel.offset_top = -310
	_unit_panel.offset_right = 415
	_unit_panel.offset_bottom = -16
	_unit_panel.visible = false
	root.add_child(_unit_panel)

	_unit_info_label = Label.new()
	_unit_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_unit_panel.add_child(_unit_info_label)

	# Bottom-right terrain + action buttons
	_terrain_panel = PanelContainer.new()
	_terrain_panel.add_theme_stylebox_override("panel", _make_panel_style(dark_bg, border_blue))
	_terrain_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_terrain_panel.offset_left = -360
	_terrain_panel.offset_top = -135
	_terrain_panel.offset_right = -16
	_terrain_panel.offset_bottom = -16
	root.add_child(_terrain_panel)

	var terrain_vbox := VBoxContainer.new()
	terrain_vbox.add_theme_constant_override("separation", 8)
	_terrain_panel.add_child(terrain_vbox)

	_terrain_label = Label.new()
	_terrain_label.text = "地形: —"
	terrain_vbox.add_child(_terrain_label)

	var action_hbox := HBoxContainer.new()
	action_hbox.add_theme_constant_override("separation", 6)
	terrain_vbox.add_child(action_hbox)

	_skills_btn = Button.new()
	_skills_btn.text = "技能"
	_skills_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_skills_btn.visible = false
	_skills_btn.pressed.connect(func() -> void: skills_menu_pressed.emit())
	action_hbox.add_child(_skills_btn)

	_items_btn = Button.new()
	_items_btn.text = "道具"
	_items_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_btn.visible = false
	_items_btn.pressed.connect(func() -> void: items_menu_pressed.emit())
	action_hbox.add_child(_items_btn)

	_wait_btn = Button.new()
	_wait_btn.text = "待机 (+2MP)"
	_wait_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wait_btn.visible = false
	_wait_btn.pressed.connect(func() -> void: wait_pressed.emit())
	action_hbox.add_child(_wait_btn)

	_cancel_btn = Button.new()
	_cancel_btn.text = "取消"
	_cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cancel_btn.visible = false
	_cancel_btn.pressed.connect(func() -> void: cancel_pressed.emit())
	action_hbox.add_child(_cancel_btn)

	# Sub-menu panel above action bar (for Skills or Consumables)
	_sub_menu_panel = PanelContainer.new()
	_sub_menu_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.07, 0.09, 0.14, 0.95), Color(0.32, 0.72, 0.96)))
	_sub_menu_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_sub_menu_panel.offset_left = -380
	_sub_menu_panel.offset_top = -360
	_sub_menu_panel.offset_right = -16
	_sub_menu_panel.offset_bottom = -145
	_sub_menu_panel.visible = false
	root.add_child(_sub_menu_panel)

	var sub_outer := VBoxContainer.new()
	sub_outer.add_theme_constant_override("separation", 6)
	_sub_menu_panel.add_child(sub_outer)

	_sub_menu_title = Label.new()
	_sub_menu_title.modulate = Color(0.65, 0.92, 1.0)
	sub_outer.add_child(_sub_menu_title)

	var sub_scroll := ScrollContainer.new()
	sub_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sub_outer.add_child(sub_scroll)

	_sub_menu_vbox = VBoxContainer.new()
	_sub_menu_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sub_menu_vbox.add_theme_constant_override("separation", 6)
	sub_scroll.add_child(_sub_menu_vbox)

	# Right-center Forecast panel
	_forecast_panel = PanelContainer.new()
	_forecast_panel.add_theme_stylebox_override("panel", _make_panel_style(dark_bg, border_red))
	_forecast_panel.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	_forecast_panel.offset_left = -370
	_forecast_panel.offset_top = -190
	_forecast_panel.offset_right = -16
	_forecast_panel.offset_bottom = 160
	_forecast_panel.visible = false
	root.add_child(_forecast_panel)

	var fc_vbox := VBoxContainer.new()
	fc_vbox.add_theme_constant_override("separation", 10)
	_forecast_panel.add_child(fc_vbox)

	_forecast_label = Label.new()
	_forecast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_forecast_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fc_vbox.add_child(_forecast_label)

	var fc_btns := HBoxContainer.new()
	fc_btns.add_theme_constant_override("separation", 10)
	fc_vbox.add_child(fc_btns)

	_confirm_attack_btn = Button.new()
	_confirm_attack_btn.text = "确认执行"
	_confirm_attack_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirm_attack_btn.pressed.connect(func() -> void: confirm_attack_pressed.emit())
	fc_btns.add_child(_confirm_attack_btn)

	_cancel_attack_btn = Button.new()
	_cancel_attack_btn.text = "取消"
	_cancel_attack_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cancel_attack_btn.pressed.connect(func() -> void: cancel_pressed.emit())
	fc_btns.add_child(_cancel_attack_btn)

	# Victory / Defeat overlay
	_result_overlay = CenterContainer.new()
	_result_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_result_overlay.visible = false
	root.add_child(_result_overlay)

	var res_panel := PanelContainer.new()
	res_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.08, 0.12, 0.96), border_blue))
	res_panel.custom_minimum_size = Vector2(520, 260)
	_result_overlay.add_child(res_panel)

	var res_vbox := VBoxContainer.new()
	res_vbox.add_theme_constant_override("separation", 16)
	res_panel.add_child(res_vbox)

	_result_label = Label.new()
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	res_vbox.add_child(_result_label)

	_result_btns_box = HBoxContainer.new()
	_result_btns_box.add_theme_constant_override("separation", 12)
	res_vbox.add_child(_result_btns_box)


func set_phase(turn_num: int, is_player_phase: bool) -> void:
	_phase_label.text = "第 %d 回合 — %s" % [turn_num, "我方行动" if is_player_phase else "敌方行动"]
	_end_turn_btn.disabled = not is_player_phase


func set_log(text: String) -> void:
	_log_label.text = text


func set_terrain_text(text: String) -> void:
	_terrain_label.text = "地形: " + text


func set_action_buttons(show_actions: bool, show_cancel: bool) -> void:
	_skills_btn.visible = show_actions
	_items_btn.visible = show_actions
	_wait_btn.visible = show_actions
	_cancel_btn.visible = show_cancel


func show_skills_menu(unit: UnitState) -> void:
	for c in _sub_menu_vbox.get_children():
		c.queue_free()
	if unit == null:
		_sub_menu_panel.visible = false
		return
	var skills: Array[SkillData] = unit.data.get_equipped_skills()
	_sub_menu_title.text = "主动技能 (%s | MP %d/%d):" % [unit.data.unit_name, unit.mp, unit.data.get_eff_max_mp()]
	if skills.is_empty():
		var empty_l := Label.new()
		empty_l.text = "未装配任何主动技能。"
		_sub_menu_vbox.add_child(empty_l)
	else:
		for sk in skills:
			var cost: int = CombatResolver.get_effective_mp_cost(unit, sk)
			var btn := Button.new()
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.text = "%s [%d MP | RNG %d-%d]\n%s" % [sk.display_name, cost, sk.min_range, sk.max_range, sk.description]
			btn.disabled = unit.mp < cost
			var sid: String = sk.id
			btn.pressed.connect(func() -> void: skill_selected.emit(sid))
			_sub_menu_vbox.add_child(btn)
	_sub_menu_panel.visible = true


func show_items_menu(gs: Node) -> void:
	for c in _sub_menu_vbox.get_children():
		c.queue_free()
	_sub_menu_title.text = "消耗品补剂背包:"
	var any_item: bool = false
	if gs != null:
		for iid in ItemCatalog.SHOP_CONSUMABLE_IDS:
			var qty: int = gs.get_consumable_count(iid)
			if qty <= 0:
				continue
			any_item = true
			var it: ItemData = ItemCatalog.get_item(iid)
			var btn := Button.new()
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.text = "%s (x%d) — %s" % [it.display_name, qty, it.description]
			var cap_iid: String = iid
			btn.pressed.connect(func() -> void: item_selected.emit(cap_iid))
			_sub_menu_vbox.add_child(btn)
	if not any_item:
		var empty_l := Label.new()
		empty_l.text = "背包暂无补剂道具。"
		_sub_menu_vbox.add_child(empty_l)
	_sub_menu_panel.visible = true


func hide_sub_menu() -> void:
	_sub_menu_panel.visible = false


func show_unit(u: UnitState) -> void:
	if u == null:
		_unit_panel.visible = false
		return
	_unit_panel.visible = true
	var team_str: String = "我方" if u.is_ally() else "敌方"
	var status_str: String = "已行动" if u.has_acted else "可行动"
	var min_r: int = u.data.get_eff_min_range()
	var max_r: int = u.data.get_eff_max_range()
	var range_str: String = "%d" % min_r if min_r == max_r else "%d-%d" % [min_r, max_r]
	var lv_str: String = "Lv.%d" % u.data.level
	if u.is_ally() and u.data.job_key != "":
		lv_str += " JLv.%d" % u.data.get_job_level(u.data.job_key)

	var lines: PackedStringArray = [
		"%s (%s | %s | %s | %s)" % [u.data.unit_name, u.data.job_name, lv_str, team_str, status_str],
		"HP: %d/%d   MP: %d/%d   MOV: %d   RNG: %s" % [
			u.hp, u.data.get_eff_max_hp(), u.mp, u.data.get_eff_max_mp(), u.data.get_eff_move_range(), range_str
		],
		"ATK: %d  DEF: %d  SPD: %d  SKL: %d" % [
			u.data.get_eff_atk(), u.data.get_eff_def(), u.data.get_eff_spd(), u.data.get_eff_skl()
		],
	]
	var tags: String = u.get_status_tags()
	if tags != "":
		lines.append("状态: " + tags)

	var sks: Array[SkillData] = u.data.get_equipped_skills()
	if sks.size() > 0:
		var snames: PackedStringArray = []
		for sk in sks:
			snames.append("%s(%dMP)" % [sk.display_name, CombatResolver.get_effective_mp_cost(u, sk)])
		lines.append("主动技: " + ", ".join(snames))

	lines.append("特质:")
	for m in u.data.get_all_active_masteries():
		lines.append("• [%s] %s" % [m.display_name, m.description])
	_unit_info_label.text = "\n".join(lines)


func show_forecast(attacker: UnitState, defender: UnitState, fc: Dictionary, interactive: bool = true) -> void:
	_forecast_panel.visible = true
	_confirm_attack_btn.visible = interactive
	_confirm_attack_btn.text = "确认攻击"
	_cancel_attack_btn.visible = interactive
	var atk_mult: String = " x2" if bool(fc["attacker_double"]) else ""
	var atk_total: int = int(fc["attacker_damage"]) * (2 if bool(fc["attacker_double"]) else 1)
	var def_hp_after: int = maxi(0, defender.hp - atk_total)

	var def_line: String = "反击: 无法反击（射程外）"
	var atk_hp_after: int = attacker.hp
	if bool(fc["defender_can_counter"]):
		var def_mult: String = " x2" if bool(fc["defender_double"]) else ""
		var def_total: int = int(fc["defender_damage"]) * (2 if bool(fc["defender_double"]) else 1)
		atk_hp_after = maxi(0, attacker.hp - def_total)
		def_line = "反击伤害: %d%s  命中: %d%%  暴击: %d%%" % [int(fc["defender_damage"]), def_mult, int(fc["defender_hit"]), int(fc["defender_crit"])]

	var atk_masteries: Array = fc["attacker_masteries"]
	var def_masteries: Array = fc["defender_masteries"]
	var m_text: String = ""
	if atk_masteries.size() > 0:
		m_text += "\n攻方生效特质: " + ", ".join(atk_masteries)
	if def_masteries.size() > 0:
		m_text += "\n守方生效特质: " + ", ".join(def_masteries)

	var header: String = "【普攻战斗预测 (距离 %d)】\n" % int(fc["distance"]) if interactive else "【敌方攻击预测 (距离 %d)】\n" % int(fc["distance"])
	_forecast_label.text = (
		header
		+ "%s (HP %d → %d | 普攻+1MP)\n" % [attacker.data.unit_name, attacker.hp, atk_hp_after]
		+ "攻击伤害: %d%s  命中: %d%%  暴击: %d%%\n\n" % [int(fc["attacker_damage"]), atk_mult, int(fc["attacker_hit"]), int(fc["attacker_crit"])]
		+ "%s (HP %d → %d)\n" % [defender.data.unit_name, defender.hp, def_hp_after]
		+ def_line
		+ m_text
	)


func show_skill_forecast(caster: UnitState, skill: SkillData, fc: Dictionary, interactive: bool = true) -> void:
	_forecast_panel.visible = true
	_confirm_attack_btn.visible = interactive
	_confirm_attack_btn.text = "确认施放"
	_cancel_attack_btn.visible = interactive

	var mp_cost: int = int(fc.get("mp_cost", skill.mp_cost))
	var lines: PackedStringArray = [
		"【技能预测: %s (消耗 %d MP)】" % [skill.display_name, mp_cost],
		skill.description,
		"%s MP: %d → %d\n" % [caster.data.unit_name, caster.mp, maxi(0, caster.mp - mp_cost)],
	]
	for e in fc.get("entries", []):
		var t: UnitState = e["target"]
		var k: String = str(e.get("kind", "damage"))
		if k == "damage":
			var hits: int = int(e["hits"])
			var tot: int = int(e["damage"]) * hits
			var hit_txt: String = " x%d" % hits if hits > 1 else ""
			lines.append("→ %s: 预计伤害 %d%s (HP %d→%d) 命中%d%% 暴击%d%%" % [
				t.data.unit_name, int(e["damage"]), hit_txt, t.hp, maxi(0, t.hp - tot), int(e["hit"]), int(e["crit"])
			])
		elif k == "revive":
			lines.append("→ %s: 复苏并恢复 %d HP！" % [t.data.unit_name, int(e["heal"])])
		elif k == "heal":
			var mp_str: String = " +%dMP" % int(e.get("mp_restore", 0)) if int(e.get("mp_restore", 0)) > 0 else ""
			lines.append("→ %s: 回复 %d HP%s" % [t.data.unit_name, int(e["heal"]), mp_str])
		else:
			lines.append("→ %s: 强化生效 (+护盾%d / 回血%d / 回蓝%d)" % [
				t.data.unit_name, int(e.get("shield", 0)), int(e.get("heal", 0)), int(e.get("mp_restore", 0))
			])

	if bool(fc.get("can_counter", false)):
		lines.append("\n敌方反击伤害: %d (命中%d%%)" % [int(fc["counter_damage"]), int(fc["counter_hit"])])

	_forecast_label.text = "\n".join(lines)


func show_item_forecast(user: UnitState, item: ItemData, target: UnitState) -> void:
	_forecast_panel.visible = true
	_confirm_attack_btn.visible = true
	_confirm_attack_btn.text = "确认使用"
	_cancel_attack_btn.visible = true
	var tgt_txt: String = "全队存活干员" if item.aoe_allies else target.data.unit_name
	_forecast_label.text = (
		"【使用消耗品: %s】\n" % item.display_name
		+ "使用者: %s\n" % user.data.unit_name
		+ "目标: %s\n\n" % tgt_txt
		+ "效果: %s" % item.description
	)


func hide_forecast() -> void:
	_forecast_panel.visible = false


func show_result(
	victory: bool,
	turn_num: int,
	in_dungeon: bool,
	outcome: Dictionary = {}
) -> void:
	for c in _result_btns_box.get_children():
		c.queue_free()
	_result_overlay.visible = true

	var bp_gained: int = int(outcome.get("bp_gained", 0))
	var exp_gained: int = int(outcome.get("exp_gained", 0))
	var jexp_gained: int = int(outcome.get("job_exp_gained", 0))
	var dp_gained: int = int(outcome.get("dp_gained", 0))
	var raw_lvs: Array = outcome.get("level_ups", [])
	var lv_line: String = "\n升级: " + ", ".join(raw_lvs) if raw_lvs.size() > 0 else ""

	if victory:
		var c_gained: int = int(outcome.get("credits_gained", 0))
		var drops: Array = outcome.get("dropped_names", [])
		var drop_line: String = "\n★ Boss 唯一装备掉落: " + ", ".join(drops) if drops.size() > 0 else ""
		var is_boss: bool = bool(outcome.get("is_boss", false))
		var title_line: String = "Boss 击破！迷宫制霸！" if is_boss else "战斗胜利！"
		_result_label.text = (
			"%s\n\n耗时 %d 回合肃清全部敌人。\n" % [title_line, turn_num]
			+ "战利品: +%d 信用点 | +%d BP | +%d EXP / +%d 职业EXP (+%d DP)" % [
				c_gained, bp_gained, exp_gained, jexp_gained, dp_gained
			]
			+ lv_line
			+ drop_line
		)
		if in_dungeon:
			var back_dng := Button.new()
			back_dng.text = "返回迷宫继续探索" if not is_boss else "返回迷宫（或撤离）"
			back_dng.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			back_dng.pressed.connect(func() -> void: dungeon_continue_pressed.emit())
			_result_btns_box.add_child(back_dng)

			var retreat_btn := Button.new()
			retreat_btn.text = "带战利品回城"
			retreat_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			retreat_btn.pressed.connect(func() -> void: dungeon_retreat_pressed.emit())
			_result_btns_box.add_child(retreat_btn)
		else:
			var again_btn := Button.new()
			again_btn.text = "再来一局"
			again_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			again_btn.pressed.connect(func() -> void: restart_pressed.emit())
			_result_btns_box.add_child(again_btn)

			var hub_btn := Button.new()
			hub_btn.text = "返回城区"
			hub_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hub_btn.pressed.connect(func() -> void: return_to_hub_pressed.emit())
			_result_btns_box.add_child(hub_btn)
	else:
		_result_label.text = (
			"行动受挫…（第 %d 回合全灭）\n\n" % turn_num
			+ "虽败犹荣！仍获得保底成长资源：\n"
			+ "+%d BP（可用于道场永久提升属性） | +%d EXP / +%d 职业EXP (+%d DP)" % [
				bp_gained, exp_gained, jexp_gained, dp_gained
			]
			+ lv_line
		)
		if in_dungeon:
			var cp_btn := Button.new()
			cp_btn.text = "回到安全屋存档点（保留 BP）"
			cp_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cp_btn.pressed.connect(func() -> void: dungeon_reload_checkpoint_pressed.emit())
			_result_btns_box.add_child(cp_btn)

			var ret_btn := Button.new()
			ret_btn.text = "撤退回城区（保留 BP）"
			ret_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ret_btn.pressed.connect(func() -> void: dungeon_retreat_pressed.emit())
			_result_btns_box.add_child(ret_btn)
		else:
			var again_btn := Button.new()
			again_btn.text = "重新挑战"
			again_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			again_btn.pressed.connect(func() -> void: restart_pressed.emit())
			_result_btns_box.add_child(again_btn)

			var hub_btn := Button.new()
			hub_btn.text = "返回城区"
			hub_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hub_btn.pressed.connect(func() -> void: return_to_hub_pressed.emit())
			_result_btns_box.add_child(hub_btn)


func hide_result() -> void:
	_result_overlay.visible = false
