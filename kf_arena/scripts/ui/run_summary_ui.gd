class_name RunSummaryUI
extends CenterContainer

## Centered Mission Settlement Screen (never clips at any resolution or Fullscreen!).

signal return_lobby_requested
signal redeploy_requested

var _title_lbl: Label = null
var _perk_crest: TextureRect = null
var _stats_lbl: Label = null
var _conversion_lbl: Label = null

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(620, 420)
	pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_GOLD, Color(0.055, 0.08, 0.13, 0.97), 5, 24, 20))
	add_child(pc)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	pc.add_child(vb)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 28)
	vb.add_child(_title_lbl)

	var mid := HBoxContainer.new()
	mid.add_theme_constant_override("separation", 16)
	vb.add_child(mid)
	_perk_crest = UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/perks/perk_medic.svg"), Vector2(84, 84))
	mid.add_child(_perk_crest)
	_stats_lbl = Label.new()
	_stats_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stats_lbl.add_theme_font_size_override("font_size", 15)
	_stats_lbl.add_theme_color_override("font_color", UIStyle.TEXT_MAIN)
	mid.add_child(_stats_lbl)

	var conv_pc := PanelContainer.new()
	conv_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(Color(0.10, 0.09, 0.04, 0.85), UIStyle.ACCENT_GOLD, 1, 6, 14, 10))
	vb.add_child(conv_pc)
	_conversion_lbl = Label.new()
	_conversion_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_conversion_lbl.add_theme_font_size_override("font_size", 15)
	_conversion_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	conv_pc.add_child(_conversion_lbl)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 14)
	vb.add_child(btns)

	var b_lobby := Button.new()
	b_lobby.text = "返回大厅 · 局外成长"
	b_lobby.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_lobby.custom_minimum_size = Vector2(0, 48)
	UIStyle.style_button(b_lobby, UIStyle.ACCENT_CYAN, 15)
	b_lobby.pressed.connect(func(): return_lobby_requested.emit())
	btns.add_child(b_lobby)

	var b_re := Button.new()
	b_re.text = "▶ 再次部署出击"
	b_re.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_re.custom_minimum_size = Vector2(0, 48)
	UIStyle.style_cta_button(b_re, UIStyle.ACCENT_AMBER, 16)
	b_re.pressed.connect(func(): redeploy_requested.emit())
	btns.add_child(b_re)

func show_summary(data: Dictionary) -> void:
	var outcome := String(data.get("outcome", "DEFEAT"))
	match outcome:
		"VICTORY":
			_title_lbl.text = "MISSION COMPLETE // 清剿胜利"
			_title_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
		"EXTRACTED":
			_title_lbl.text = "EXTRACTED // 战术撤离结算"
			_title_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
		_:
			_title_lbl.text = "KIA // 作战失败"
			_title_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CRIMSON)

	var pid := String(data.get("perk_id", "medic"))
	_perk_crest.texture = UIStyle.load_icon("res://assets/ui/perks/perk_%s.svg" % pid)
	var perk := PerkCatalog.get_perk(pid)
	var old_lv := int(data.get("old_lv", 1))
	var new_lv := int(data.get("new_lv", 1))
	var lv_txt := "LV.%d ➔ LV.%d (UP!)" % [old_lv, new_lv] if new_lv > old_lv else "LV.%d" % new_lv
	_stats_lbl.text = (
		"出战职业：%s (%s)\n"
		+ "通关波次：%d 波\n"
		+ "消灭失控机核：%d 台   |   爆头：%d 次\n"
		+ "累计输出：%d DMG   |   职业经验：+%d XP"
	) % [
		String(perk["name"]), lv_txt,
		int(data.get("waves_cleared", 0)),
		int(data.get("kills", 0)), int(data.get("headshots", 0)),
		int(data.get("damage_dealt", 0)), int(data.get("xp_gained", 0)),
	]

	_conversion_lbl.text = (
		"◆ 1,000:1 自动结算兑换：\n"
		+ "剩余现金 $%d ➔ +%d 金库核心（含汇率加成 +%d）\n"
		+ "本局共带出核心：+%d ◆   （未满千余数：$%d）"
	) % [
		int(data.get("spent_cash", 0)),
		int(data.get("converted_cores_auto", 0)),
		int(data.get("bonus_cores", 0)),
		int(data.get("converted_cores_total", 0)),
		int(data.get("remaining_cash", 0)),
	]
	visible = true
