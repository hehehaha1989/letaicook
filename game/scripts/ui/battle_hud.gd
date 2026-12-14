class_name BattleHUD
extends CanvasLayer

signal end_turn_pressed
signal wait_pressed
signal cancel_pressed
signal confirm_attack_pressed
signal restart_pressed
signal return_to_hub_pressed

var _phase_label: Label
var _end_turn_btn: Button
var _restart_btn: Button
var _log_label: Label

var _unit_panel: PanelContainer
var _unit_info_label: Label

var _terrain_panel: PanelContainer
var _terrain_label: Label
var _wait_btn: Button
var _cancel_btn: Button

var _forecast_panel: PanelContainer
var _forecast_label: Label
var _confirm_attack_btn: Button
var _cancel_attack_btn: Button

var _result_overlay: CenterContainer
var _result_label: Label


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

	var dark_bg := Color(0.08, 0.10, 0.14, 0.88)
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
	top_hbox.add_theme_constant_override("separation", 16)
	top_bar.add_child(top_hbox)

	_phase_label = Label.new()
	_phase_label.text = "第 1 回合 — 我方行动"
	_phase_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(_phase_label)

	var controls_hint := Label.new()
	controls_hint.text = "左键: 选择/移动/攻击 | 右键: 取消 | WASD/滚轮/QE: 镜头"
	controls_hint.modulate = Color(0.75, 0.80, 0.88)
	top_hbox.add_child(controls_hint)

	_end_turn_btn = Button.new()
	_end_turn_btn.text = "结束回合"
	_end_turn_btn.pressed.connect(func() -> void: end_turn_pressed.emit())
	top_hbox.add_child(_end_turn_btn)

	_restart_btn = Button.new()
	_restart_btn.text = "重新开局"
	_restart_btn.pressed.connect(func() -> void: restart_pressed.emit())
	top_hbox.add_child(_restart_btn)

	var hub_btn := Button.new()
	hub_btn.text = "返回基地"
	hub_btn.pressed.connect(func() -> void: return_to_hub_pressed.emit())
	top_hbox.add_child(hub_btn)

	# Top-center combat log banner
	_log_label = Label.new()
	_log_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_log_label.offset_left = 200
	_log_label.offset_right = -200
	_log_label.offset_top = 68
	_log_label.offset_bottom = 96
	_log_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_log_label.modulate = Color(1.0, 0.92, 0.55)
	_log_label.text = "点击我方蓝色光环单位开始行动。"
	root.add_child(_log_label)

	# Bottom-left unit inspector
	_unit_panel = PanelContainer.new()
	_unit_panel.add_theme_stylebox_override("panel", _make_panel_style(dark_bg, border_blue))
	_unit_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_unit_panel.offset_left = 16
	_unit_panel.offset_top = -230
	_unit_panel.offset_right = 370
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
	_terrain_panel.offset_left = -280
	_terrain_panel.offset_top = -130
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
	action_hbox.add_theme_constant_override("separation", 8)
	terrain_vbox.add_child(action_hbox)

	_wait_btn = Button.new()
	_wait_btn.text = "待机 (Wait)"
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

	# Right-center Fire Emblem Combat Forecast panel
	_forecast_panel = PanelContainer.new()
	_forecast_panel.add_theme_stylebox_override("panel", _make_panel_style(dark_bg, border_red))
	_forecast_panel.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	_forecast_panel.offset_left = -350
	_forecast_panel.offset_top = -170
	_forecast_panel.offset_right = -16
	_forecast_panel.offset_bottom = 140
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
	_confirm_attack_btn.text = "确认攻击"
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
	res_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.08, 0.12, 0.95), border_blue))
	res_panel.custom_minimum_size = Vector2(420, 200)
	_result_overlay.add_child(res_panel)

	var res_vbox := VBoxContainer.new()
	res_vbox.add_theme_constant_override("separation", 16)
	res_panel.add_child(res_vbox)

	_result_label = Label.new()
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	res_vbox.add_child(_result_label)

	var res_btns := HBoxContainer.new()
	res_btns.add_theme_constant_override("separation", 12)
	res_vbox.add_child(res_btns)

	var again_btn := Button.new()
	again_btn.text = "再来一局"
	again_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	again_btn.pressed.connect(func() -> void: restart_pressed.emit())
	res_btns.add_child(again_btn)

	var res_hub_btn := Button.new()
	res_hub_btn.text = "返回基地"
	res_hub_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	res_hub_btn.pressed.connect(func() -> void: return_to_hub_pressed.emit())
	res_btns.add_child(res_hub_btn)


func set_phase(turn_num: int, is_player_phase: bool) -> void:
	_phase_label.text = "第 %d 回合 — %s" % [turn_num, "我方行动" if is_player_phase else "敌方行动"]
	_end_turn_btn.disabled = not is_player_phase


func set_log(text: String) -> void:
	_log_label.text = text


func set_terrain_text(text: String) -> void:
	_terrain_label.text = "地形: " + text


func set_action_buttons(show_wait: bool, show_cancel: bool) -> void:
	_wait_btn.visible = show_wait
	_cancel_btn.visible = show_cancel


func show_unit(u: UnitState) -> void:
	if u == null:
		_unit_panel.visible = false
		return
	_unit_panel.visible = true
	var team_str: String = "我方" if u.is_ally() else "敌方"
	var status_str: String = "已行动" if u.has_acted else "可行动"
	var range_str: String = "%d" % u.data.min_attack_range if u.data.min_attack_range == u.data.max_attack_range else "%d-%d" % [u.data.min_attack_range, u.data.max_attack_range]
	var lv_str: String = "Lv.%d" % u.data.level
	if u.is_ally():
		lv_str += " (EXP %d/100)" % u.data.exp
	var lines: PackedStringArray = [
		"%s (%s | %s | %s | %s)" % [u.data.unit_name, u.data.job_name, lv_str, team_str, status_str],
		"HP: %d / %d   MOV: %d   RNG: %s" % [u.hp, u.data.max_hp, u.data.move_range, range_str],
		"ATK: %d   DEF: %d   SPD: %d   SKL: %d" % [u.data.atk, u.data.def, u.data.spd, u.data.skl],
		"特质 (Masteries):",
	]
	for m in u.data.masteries:
		lines.append("• [%s] %s" % [m.display_name, m.description])
	_unit_info_label.text = "\n".join(lines)


func show_forecast(attacker: UnitState, defender: UnitState, fc: Dictionary, interactive: bool = true) -> void:
	_forecast_panel.visible = true
	_confirm_attack_btn.visible = interactive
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

	var header: String = "【战斗预测 (距离 %d)】\n" % int(fc["distance"]) if interactive else "【敌方攻击预测 (距离 %d)】\n" % int(fc["distance"])
	_forecast_label.text = (
		header
		+ "%s (HP %d → %d)\n" % [attacker.data.unit_name, attacker.hp, atk_hp_after]
		+ "攻击伤害: %d%s  命中: %d%%  暴击: %d%%\n\n" % [int(fc["attacker_damage"]), atk_mult, int(fc["attacker_hit"]), int(fc["attacker_crit"])]
		+ "%s (HP %d → %d)\n" % [defender.data.unit_name, defender.hp, def_hp_after]
		+ def_line
		+ m_text
	)


func hide_forecast() -> void:
	_forecast_panel.visible = false


func show_result(victory: bool, turn_num: int, reward_credits: int = 0, reward_exp: int = 0, level_ups: Array[String] = []) -> void:
	_result_overlay.visible = true
	if victory:
		var lv_line: String = "\n升级: " + ", ".join(level_ups) if level_ups.size() > 0 else ""
		_result_label.text = "任务完成！\n\n耗时 %d 回合肃清全部敌人。\n战利品: +%d 信用点 | 全员 +%d EXP%s" % [turn_num, reward_credits, reward_exp, lv_line]
	else:
		_result_label.text = "行动失败…\n\n全队于第 %d 回合阵亡。\n可返回基地调整特质与强化后再战！" % turn_num


func hide_result() -> void:
	_result_overlay.visible = false
