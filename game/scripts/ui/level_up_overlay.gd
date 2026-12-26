class_name LevelUpOverlay
extends CanvasLayer

signal closed

# Custom dual-color stat delta progress bar (base stat + bright emerald/gold growth chunk!)
class StatDeltaBar extends Control:
	var before_val: int = 10
	var after_val: int = 12
	var max_scale: float = 40.0
	var base_col: Color = UITheme.CYAN
	var gain_col: Color = UITheme.EMERALD
	var anim_t: float = 1.0

	func _init() -> void:
		custom_minimum_size = Vector2(180, 16)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.89, 0.92, 0.96, 0.96))
		var denom: float = maxf(max_scale, float(after_val) * 1.15)
		var base_w: float = clampf(float(before_val) / denom, 0.04, 1.0) * size.x
		var after_w: float = clampf(float(after_val) / denom, 0.04, 1.0) * size.x
		var cur_gain_w: float = maxf(0.0, (after_w - base_w) * anim_t)
		draw_rect(Rect2(0.0, 0.0, base_w, size.y), base_col)
		if cur_gain_w > 0.5:
			draw_rect(Rect2(base_w, 0.0, cur_gain_w, size.y), gain_col)
			draw_line(Vector2(base_w, 0.0), Vector2(base_w, size.y), Color.WHITE, 2.0)
		draw_rect(r, Color(0.74, 0.81, 0.90, 0.95), false, 1.2)


var _records: Array[Dictionary] = []
var _cur_idx: int = 0
var _backdrop: ColorRect
var _card: PanelContainer
var _tabs_row: HBoxContainer
var _source_badge_holder: HBoxContainer
var _body_hbox: HBoxContainer
var _next_btn: Button
var _skip_btn: Button
var _is_open: bool = false


func _init() -> void:
	layer = 90


func _ready() -> void:
	_build_ui()
	_backdrop.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not _is_open:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			_on_next_pressed()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ESCAPE:
			close_overlay()
			get_viewport().set_input_as_handled()


func _build_ui() -> void:
	_backdrop = ColorRect.new()
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.11, 0.17, 0.27, 0.56)
	_backdrop.visible = false
	add_child(_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(860, 520)
	_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, UITheme.GOLD, 16, 2, 0, 22, 18))
	center.add_child(_card)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 12)
	_card.add_child(outer)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	outer.add_child(hdr)

	var title := UITheme.make_label("✦ LEVEL UP! · 属性成长结算", 21, UITheme.GOLD.darkened(0.15))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title)

	_source_badge_holder = HBoxContainer.new()
	_source_badge_holder.add_theme_constant_override("separation", 6)
	hdr.add_child(_source_badge_holder)

	# Multi-unit switcher row
	_tabs_row = HBoxContainer.new()
	_tabs_row.add_theme_constant_override("separation", 8)
	outer.add_child(_tabs_row)

	# Main split body
	_body_hbox = HBoxContainer.new()
	_body_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_hbox.add_theme_constant_override("separation", 18)
	outer.add_child(_body_hbox)

	# Footer
	var ftr := HBoxContainer.new()
	ftr.add_theme_constant_override("separation", 10)
	outer.add_child(ftr)

	var hint := UITheme.make_label("提示：已精确汇总本次角色等级、职业等级与里程碑带来的全部永久属性变化。", 12, UITheme.TEXT_SECONDARY)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ftr.add_child(hint)

	_skip_btn = Button.new()
	_skip_btn.text = "全部跳过 (ESC)"
	UITheme.style_button(_skip_btn, Color(0.50, 0.58, 0.68), false, 13, 14, 8)
	_skip_btn.pressed.connect(close_overlay)
	ftr.add_child(_skip_btn)

	_next_btn = Button.new()
	_next_btn.text = "✓ 确认继续 (Space)"
	UITheme.style_button(_next_btn, UITheme.GOLD, true, 14, 18, 9)
	_next_btn.pressed.connect(_on_next_pressed)
	ftr.add_child(_next_btn)


func _clear(n: Node) -> void:
	for c in n.get_children():
		c.queue_free()


func show_records(records: Array) -> void:
	if records.is_empty():
		return
	_records.clear()
	for r in records:
		if typeof(r) == TYPE_DICTIONARY and not (r as Dictionary).is_empty():
			_records.append((r as Dictionary).duplicate(true))
	if _records.is_empty():
		return
	_cur_idx = 0
	_is_open = true
	_backdrop.visible = true
	_render_current()


func close_overlay() -> void:
	_is_open = false
	_backdrop.visible = false
	_records.clear()
	closed.emit()


func is_showing() -> bool:
	return _is_open


func _on_next_pressed() -> void:
	if _cur_idx + 1 < _records.size():
		_cur_idx += 1
		_render_current()
	else:
		close_overlay()


func _render_current() -> void:
	if _cur_idx < 0 or _cur_idx >= _records.size():
		close_overlay()
		return
	var rec: Dictionary = _records[_cur_idx]

	_clear(_source_badge_holder)
	_source_badge_holder.add_child(UITheme.make_badge(str(rec.get("source", "成长")), UITheme.CYAN, 12))
	if _records.size() > 1:
		_source_badge_holder.add_child(UITheme.make_badge("%d / %d" % [_cur_idx + 1, _records.size()], UITheme.VIOLET, 12))

	_clear(_tabs_row)
	_tabs_row.visible = _records.size() > 1
	if _records.size() > 1:
		for i in range(_records.size()):
			var r: Dictionary = _records[i]
			var is_sel: bool = (i == _cur_idx)
			var tag_parts: PackedStringArray = [str(r.get("unit_name", ""))]
			if int(r.get("levels_gained", 0)) > 0:
				tag_parts.append("Lv.%d→%d" % [int(r.get("old_level", 1)), int(r.get("new_level", 2))])
			if int(r.get("jlevels_gained", 0)) > 0:
				tag_parts.append("JLv.%d→%d" % [int(r.get("old_jlv", 1)), int(r.get("new_jlv", 2))])
			var tb := Button.new()
			tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tb.text = ("▸ " if is_sel else "") + " ".join(tag_parts)
			UITheme.style_button(tb, UITheme.GOLD if is_sel else UITheme.CYAN, is_sel, 12, 10, 6)
			var cap_i: int = i
			tb.pressed.connect(func() -> void:
				_cur_idx = cap_i
				_render_current()
			)
			_tabs_row.add_child(tb)

	_skip_btn.visible = (_records.size() > 1)
	if _cur_idx + 1 < _records.size():
		_next_btn.text = "下一位同伴 (%d/%d) →" % [_cur_idx + 2, _records.size()]
	else:
		_next_btn.text = "✓ 确认继续 (Space)"

	_clear(_body_hbox)

	# --- Left Column: Portrait & Level Summary ---
	var left_card := PanelContainer.new()
	left_card.custom_minimum_size = Vector2(262, 0)
	left_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, UITheme.GOLD.darkened(0.05), 12, 1, 0, 14, 14))
	_body_hbox.add_child(left_card)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 10)
	lv.alignment = BoxContainer.ALIGNMENT_CENTER
	left_card.add_child(lv)

	var portrait_box := CenterContainer.new()
	lv.add_child(portrait_box)
	portrait_box.add_child(UITheme.make_framed_icon(str(rec.get("portrait_path", "")), Vector2(146, 146), UITheme.GOLD, 14))

	var name_lbl := UITheme.make_label(str(rec.get("unit_name", "")), 22, UITheme.TEXT_PRIMARY)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lv.add_child(name_lbl)

	var job_row := HBoxContainer.new()
	job_row.alignment = BoxContainer.ALIGNMENT_CENTER
	job_row.add_theme_constant_override("separation", 6)
	lv.add_child(job_row)
	var jicon: String = str(rec.get("job_icon", ""))
	if jicon != "":
		job_row.add_child(UITheme.make_framed_icon(jicon, Vector2(28, 28), UITheme.CYAN, 6))
	var tier_prefix: String = "👑 " if int(rec.get("job_tier", 1)) >= 2 else ""
	job_row.add_child(UITheme.make_label(tier_prefix + str(rec.get("job_name", "")), 14, UITheme.TEXT_SECONDARY))

	# Level Badges
	var badges_v := VBoxContainer.new()
	badges_v.add_theme_constant_override("separation", 6)
	lv.add_child(badges_v)
	if int(rec.get("levels_gained", 0)) > 0:
		var b_lv := UITheme.make_badge("★ 角色等级  Lv.%d  →  Lv.%d" % [int(rec["old_level"]), int(rec["new_level"])], UITheme.GOLD, 13)
		badges_v.add_child(b_lv)
	if int(rec.get("jlevels_gained", 0)) > 0:
		var b_jlv := UITheme.make_badge("✦ 职业等级  JLv.%d  →  JLv.%d" % [int(rec["old_jlv"]), int(rec["new_jlv"])], UITheme.CYAN, 13)
		badges_v.add_child(b_jlv)
	var dp_g: int = int(rec.get("dp_gained", 0))
	if dp_g > 0:
		badges_v.add_child(UITheme.make_badge("研习点获得  +%d DP" % dp_g, UITheme.VIOLET, 12))

	# Growth Rating Seal
	var inc_cnt: int = int(rec.get("stats_increased_cnt", 0))
	var total_pts: int = int(rec.get("total_delta_points", 0))
	var grade_txt: String = "★ 绝佳成长！(%d项属性 +%d)" % [inc_cnt, total_pts] if inc_cnt >= 5 else ("✦ 亮眼成长 (%d项属性 +%d)" % [inc_cnt, total_pts] if inc_cnt >= 3 else "● 稳步精进 (+%d)" % total_pts)
	var grade_col: Color = UITheme.GOLD if inc_cnt >= 5 else (UITheme.EMERALD if inc_cnt >= 3 else UITheme.CYAN)
	badges_v.add_child(UITheme.make_badge(grade_txt, grade_col, 12))

	# --- Right Column: Stat Deltas + New Unlocks ---
	var right_v := VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation", 10)
	_body_hbox.add_child(right_v)

	var stats_card := PanelContainer.new()
	stats_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_CARD, UITheme.BORDER_SOFT, 12, 1, 4, 16, 12))
	right_v.add_child(stats_card)

	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 9)
	stats_card.add_child(sv)
	sv.add_child(UITheme.make_section_header("六维属性变动明细 (Stat Growth)", UITheme.EMERALD))

	var s_before: Dictionary = rec.get("stat_before", {})
	var s_after: Dictionary = rec.get("stat_after", {})
	var s_deltas: Dictionary = rec.get("stat_deltas", {})

	var stat_defs: Array[Dictionary] = [
		{"k": "hp", "lbl": "HP 体力", "max": 60.0, "col": UITheme.EMERALD},
		{"k": "mp", "lbl": "MP 精力", "max": 45.0, "col": UITheme.CYAN},
		{"k": "atk", "lbl": "ATK 攻击", "max": 30.0, "col": UITheme.CRIMSON},
		{"k": "def", "lbl": "DEF 防御", "max": 24.0, "col": Color(0.24, 0.56, 0.88)},
		{"k": "spd", "lbl": "SPD 速度", "max": 28.0, "col": UITheme.GOLD},
		{"k": "skl", "lbl": "SKL 技巧", "max": 28.0, "col": UITheme.VIOLET},
	]

	var bar_nodes: Array[StatDeltaBar] = []
	for sd in stat_defs:
		var k: String = str(sd["k"])
		var bv: int = int(s_before.get(k, 0))
		var av: int = int(s_after.get(k, bv))
		var dv: int = int(s_deltas.get(k, av - bv))

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		sv.add_child(row)

		var l_lbl := UITheme.make_label(str(sd["lbl"]), 13, UITheme.TEXT_PRIMARY if dv > 0 else UITheme.TEXT_SECONDARY)
		l_lbl.custom_minimum_size = Vector2(76, 0)
		row.add_child(l_lbl)

		var bar := StatDeltaBar.new()
		bar.before_val = bv
		bar.after_val = av
		bar.max_scale = float(sd["max"])
		bar.base_col = (sd["col"] as Color).lerp(Color(0.55, 0.62, 0.72), 0.35)
		bar.gain_col = UITheme.GOLD if dv >= 3 else UITheme.EMERALD
		bar.anim_t = 0.0 if (dv > 0 and is_inside_tree()) else 1.0
		row.add_child(bar)
		if dv > 0:
			bar_nodes.append(bar)

		var val_lbl := UITheme.make_label("%d → %d" % [bv, av], 14, UITheme.TEXT_PRIMARY if dv > 0 else UITheme.TEXT_MUTED)
		val_lbl.custom_minimum_size = Vector2(78, 0)
		val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(val_lbl)

		var delta_holder := CenterContainer.new()
		delta_holder.custom_minimum_size = Vector2(68, 0)
		row.add_child(delta_holder)
		if dv > 0:
			delta_holder.add_child(UITheme.make_badge("+%d ▲" % dv, UITheme.GOLD if dv >= 3 else UITheme.EMERALD, 12))
		else:
			delta_holder.add_child(UITheme.make_label("—", 12, UITheme.TEXT_MUTED))

	# Animate growth chunks popping in cleanly
	if is_inside_tree() and not bar_nodes.is_empty():
		var tw := create_tween().set_parallel(true)
		for idx in range(bar_nodes.size()):
			var b: StatDeltaBar = bar_nodes[idx]
			tw.tween_method(func(v: float) -> void:
				b.anim_t = v
				b.queue_redraw()
			, 0.0, 1.0, 0.36).set_delay(float(idx) * 0.06)

	# --- Special Unlock Notifications (Promotions, Skills, Masteries, Seals!) ---
	var promos: Array = rec.get("unlocked_promotions", [])
	var skills: Array = rec.get("unlocked_skills", [])
	var masteries: Array = rec.get("unlocked_masteries", [])
	var j5_hit: bool = bool(rec.get("jlv5_triggered", false))
	var seal_hit: bool = bool(rec.get("master_seal_triggered", false))

	if not promos.is_empty() or not skills.is_empty() or not masteries.is_empty() or j5_hit or seal_hit:
		var un_card := PanelContainer.new()
		un_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		un_card.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.soft_tint(UITheme.GOLD, 0.90), UITheme.GOLD, 12, 1, 5, 14, 10))
		right_v.add_child(un_card)

		var uv := VBoxContainer.new()
		uv.add_theme_constant_override("separation", 6)
		un_card.add_child(uv)
		uv.add_child(UITheme.make_section_header("✦ 本次解锁新内容", UITheme.GOLD))

		if not promos.is_empty():
			uv.add_child(UITheme.make_label("👑 达成 JLv.5！已解锁双系高阶进阶职业：【%s】！快去【职业沙龙】进阶转职吧！" % " / ".join(promos), 13, UITheme.CRIMSON.darkened(0.12), true))
		elif j5_hit:
			uv.add_child(UITheme.make_label("★ 达成进阶职业 JLv.5 突破！已永久获得额外中阶精通属性！", 13, UITheme.GOLD.darkened(0.18), true))

		if seal_hit:
			uv.add_child(UITheme.make_label("👑 达成 JLv.10 宗师冠冕！已永久解锁该职业终极宗师属性奖励！", 13, UITheme.GOLD.darkened(0.20), true))

		if not skills.is_empty() or not masteries.is_empty():
			var flow := HFlowContainer.new()
			flow.add_theme_constant_override("h_separation", 6)
			flow.add_theme_constant_override("v_separation", 5)
			uv.add_child(flow)
			for sname in skills:
				flow.add_child(UITheme.make_badge("新主动技：%s" % str(sname), UITheme.VIOLET, 12))
			for mname in masteries:
				flow.add_child(UITheme.make_badge("新特质：%s" % str(mname), UITheme.EMERALD, 12))
