class_name BattleHUD
extends CanvasLayer

signal end_turn_pressed
signal wait_pressed
signal cancel_pressed
signal confirm_attack_pressed
signal restart_pressed
signal return_to_hub_pressed
signal basic_attack_mode_pressed
signal items_menu_pressed
signal skill_selected(skill_id: String)
signal skill_hovered(skill_id: String)
signal skill_unhovered
signal item_selected(item_id: String)
signal danger_toggle_pressed
signal rewind_pressed
signal dungeon_continue_pressed
signal dungeon_reload_checkpoint_pressed
signal dungeon_retreat_pressed


# ==============================================================================
# Custom Fire Emblem Visual HP Preview Bar (for Forecast Banner & Multi-Target)
# ==============================================================================
class ForecastHpBar extends Control:
	var max_hp: int = 20
	var cur_hp: int = 20
	var shield: int = 0
	var dmg_total: int = 0
	var heal_total: int = 0
	var is_ally: bool = true
	var pulse_t: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(180, 20)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		if dmg_total > 0 or heal_total > 0:
			pulse_t += delta * 6.5
			queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var m_hp: float = maxf(1.0, float(max_hp))
		draw_rect(r, Color(0.05, 0.07, 0.11, 0.96))

		var hp_after: int = cur_hp
		if dmg_total > 0:
			var eff_dmg: int = maxi(0, dmg_total - shield)
			hp_after = maxi(0, cur_hp - eff_dmg)
		elif heal_total > 0:
			hp_after = mini(max_hp, cur_hp + heal_total)

		var base_col: Color = Color(0.16, 0.84, 0.54) if is_ally else Color(0.78, 0.16, 0.24)
		var pulse: float = 0.55 + 0.45 * sin(pulse_t)

		if dmg_total > 0:
			var keep_w: float = (float(hp_after) / m_hp) * size.x
			var cur_w: float = (float(cur_hp) / m_hp) * size.x
			if keep_w > 0.0:
				draw_rect(Rect2(0.0, 0.0, keep_w, size.y), base_col)
			if cur_w > keep_w:
				# High-contrast Gold/Amber pulsing damage chunk (Fire Emblem style!)
				var dmg_col: Color = Color(1.0, 0.90, 0.24, 0.72 + 0.28 * pulse) if hp_after == 0 else Color(1.0, 0.68, 0.16, 0.68 + 0.30 * pulse)
				draw_rect(Rect2(keep_w, 0.0, cur_w - keep_w, size.y), dmg_col)
				draw_line(Vector2(keep_w, 0.0), Vector2(keep_w, size.y), Color.WHITE, 2.0)
		elif heal_total > 0:
			var cur_w: float = (float(cur_hp) / m_hp) * size.x
			var after_w: float = (float(hp_after) / m_hp) * size.x
			if cur_w > 0.0:
				draw_rect(Rect2(0.0, 0.0, cur_w, size.y), base_col)
			if after_w > cur_w:
				draw_rect(Rect2(cur_w, 0.0, after_w - cur_w, size.y), Color(0.35, 1.0, 0.70, 0.45 + 0.50 * pulse))
		else:
			var cur_w: float = (float(cur_hp) / m_hp) * size.x
			if cur_w > 0.0:
				draw_rect(Rect2(0.0, 0.0, cur_w, size.y), base_col)

		if shield > 0:
			var sh_w: float = minf(size.x * 0.35, (float(shield) / m_hp) * size.x)
			draw_rect(Rect2(size.x - sh_w, 0.0, sh_w, 4.0), Color(0.30, 0.90, 1.0, 0.95))

		# Subtle 5-segment grid ticks
		for i in range(1, 5):
			var tx: float = size.x * float(i) / 5.0
			draw_line(Vector2(tx, 0.0), Vector2(tx, size.y), Color(0.02, 0.04, 0.07, 0.45), 1.0)

		draw_rect(r, Color(0.35, 0.52, 0.75, 0.85), false, 1.5)

		var font: Font = ThemeDB.fallback_font
		var txt: String = ""
		if dmg_total > 0:
			var eff_dmg: int = maxi(0, dmg_total - shield)
			txt = "若命中: %d → %d  (-%d)" % [cur_hp, hp_after, eff_dmg]
		elif heal_total > 0:
			txt = "%d → %d  (+%d)" % [cur_hp, hp_after, hp_after - cur_hp]
		else:
			txt = "%d / %d" % [cur_hp, max_hp]
		draw_string(font, Vector2(6.0, size.y - 4.0), txt, HORIZONTAL_ALIGNMENT_LEFT, size.x - 10.0, 12, Color.WHITE)


# ==============================================================================
# World-Projected On-Grid Tactical Unit Plate Layer (Zero eye-strain FE Bars!)
# ==============================================================================
class OnGridOverlayLayer extends Control:
	var unit_entries: Array[Dictionary] = []
	var previews: Dictionary = {} # UnitState -> {dmg, heal, hit, crit, hits, shield_gain, label, is_counter}
	var pulse_t: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _process(delta: float) -> void:
		pulse_t += delta * 6.5
		if not unit_entries.is_empty():
			queue_redraw()

	func _draw() -> void:
		var font: Font = ThemeDB.fallback_font
		var pulse: float = 0.5 + 0.5 * sin(pulse_t)

		for entry in unit_entries:
			var u: UnitState = entry["unit"]
			if u == null or not u.is_alive():
				continue
			var screen_pos: Vector2 = entry["pos"]
			var is_boss: bool = u.data.unit_name.begins_with("BOSS")
			var bar_w: float = 96.0 if is_boss else 70.0
			var bar_h: float = 11.0 if is_boss else 9.0
			var mp_h: float = 4.0
			var x0: float = screen_pos.x - bar_w * 0.5
			var y0: float = screen_pos.y - 26.0

			var max_hp: float = maxf(1.0, float(u.data.get_eff_max_hp()))
			var cur_hp: int = u.hp
			var max_mp: float = maxf(1.0, float(u.data.get_eff_max_mp()))
			var cur_mp: int = u.mp
			var prev: Dictionary = previews.get(u, {})
			var p_dmg: int = int(prev.get("dmg", 0))
			var p_heal: int = int(prev.get("heal", 0))
			var eff_dmg: int = maxi(0, p_dmg - u.shield) if p_dmg > 0 else 0
			var hp_after: int = maxi(0, cur_hp - eff_dmg) if p_dmg > 0 else mini(int(max_hp), cur_hp + p_heal)
			var hit_pct: int = int(prev.get("hit", 100))

			# Compact frosted-ivory backing plate (Galgame daytime crispness!)
			var plate_h: float = 28.0 + (12.0 if u.get_status_tags() != "" else 0.0)
			var plate_rect := Rect2(x0 - 4.0, y0 - 15.0, bar_w + 8.0, plate_h + 4.0)
			var border_c: Color = Color(0.90, 0.58, 0.14, 0.98) if is_boss else (Color(0.20, 0.58, 0.90, 0.90) if u.is_ally() else Color(0.88, 0.30, 0.42, 0.90))
			if p_dmg > 0:
				border_c = Color(0.92, 0.44, 0.18, 0.98)
			elif p_heal > 0:
				border_c = Color(0.16, 0.72, 0.48, 0.98)
			draw_rect(plate_rect, Color(0.99, 0.985, 0.975, 0.92))
			draw_rect(plate_rect, border_c, false, 1.8 if (p_dmg > 0 or p_heal > 0 or is_boss) else 1.2)

			# Name + Lv line (crisp dark ink on ivory!)
			var short_name: String = u.data.unit_name
			if short_name.length() > 9:
				short_name = short_name.substr(0, 9)
			var head_str: String = "L%d %s" % [u.data.level, short_name]
			var name_col: Color = Color(0.72, 0.40, 0.04) if is_boss else (Color(0.14, 0.24, 0.38) if u.is_ally() else Color(0.66, 0.16, 0.26))
			if u.is_ally() and u.has_acted:
				name_col = Color(0.52, 0.58, 0.65)
			draw_string(font, Vector2(x0, y0 - 3.0), head_str, HORIZONTAL_ALIGNMENT_LEFT, bar_w, 11, name_col)

			# HP Bar Track
			var hp_rect := Rect2(x0, y0, bar_w, bar_h)
			draw_rect(hp_rect, Color(0.20, 0.24, 0.30, 0.92))

			var fill_col: Color = Color(0.16, 0.84, 0.54) if u.is_ally() else (Color(0.94, 0.48, 0.16) if is_boss else Color(0.78, 0.16, 0.24))
			if u.is_ally() and float(cur_hp) / max_hp <= 0.35:
				fill_col = Color(1.0, 0.64, 0.18)

			if p_dmg > 0:
				var keep_w: float = (float(hp_after) / max_hp) * bar_w
				var cur_w: float = (float(cur_hp) / max_hp) * bar_w
				if keep_w > 0.0:
					draw_rect(Rect2(x0, y0, keep_w, bar_h), fill_col)
				if cur_w > keep_w:
					# High-contrast Amber Fire Emblem Damage Chunk (proportional forecast only, no RNG spoiler!)
					var dmg_c: Color = Color(1.0, 0.68, 0.16, 0.68 + 0.32 * pulse)
					draw_rect(Rect2(x0 + keep_w, y0, cur_w - keep_w, bar_h), dmg_c)
					# Bright divider line showing projected HP if hit lands
					draw_line(Vector2(x0 + keep_w, y0 - 1.0), Vector2(x0 + keep_w, y0 + bar_h + 1.0), Color.WHITE, 2.0)
			elif p_heal > 0:
				var cur_w: float = (float(cur_hp) / max_hp) * bar_w
				var after_w: float = (float(hp_after) / max_hp) * bar_w
				if cur_w > 0.0:
					draw_rect(Rect2(x0, y0, cur_w, bar_h), fill_col)
				if after_w > cur_w:
					draw_rect(Rect2(x0 + cur_w, y0, after_w - cur_w, bar_h), Color(0.32, 1.0, 0.72, 0.50 + 0.50 * pulse))
			else:
				var cur_w: float = (float(cur_hp) / max_hp) * bar_w
				if cur_w > 0.0:
					draw_rect(Rect2(x0, y0, cur_w, bar_h), fill_col)

			# Shield segment on top edge of HP bar
			if u.shield > 0:
				var sh_w: float = minf(bar_w, (float(u.shield) / max_hp) * bar_w)
				draw_rect(Rect2(x0, y0, sh_w, 3.0), Color(0.32, 0.92, 1.0, 0.98))

			# Crisp HP numeric on right of bar (append '?' if hit < 100% so it never looks deterministic!)
			var hp_num_txt: String = "%d" % cur_hp
			if p_dmg > 0:
				hp_num_txt = "%d→%d%s" % [cur_hp, hp_after, "?" if hit_pct < 100 else ""]
			elif p_heal > 0:
				hp_num_txt = "%d→%d" % [cur_hp, hp_after]
			draw_string(font, Vector2(x0 + 2.0, y0 + bar_h - 1.0), hp_num_txt, HORIZONTAL_ALIGNMENT_RIGHT, bar_w - 4.0, 10, Color.WHITE)

			# MP Micro-bar
			var mp_rect := Rect2(x0, y0 + bar_h + 2.0, bar_w, mp_h)
			draw_rect(mp_rect, Color(0.06, 0.08, 0.12, 0.95))
			if max_mp > 0.0 and cur_mp > 0:
				draw_rect(Rect2(x0, y0 + bar_h + 2.0, (float(cur_mp) / max_mp) * bar_w, mp_h), Color(0.22, 0.76, 1.0, 0.95))

			# Status tags line
			var tags: String = u.get_status_tags()
			if tags != "":
				draw_string(font, Vector2(x0, y0 + bar_h + mp_h + 13.0), tags, HORIZONTAL_ALIGNMENT_LEFT, bar_w + 18.0, 10, Color(0.55, 0.94, 1.0))

			# Floating Tactical Preview Callout Pill DIRECTLY ABOVE THE TARGET UNIT!
			if not prev.is_empty():
				var callout: String = str(prev.get("label", ""))
				if callout == "":
					if p_dmg > 0:
						var hits_n: int = int(prev.get("hits", 1))
						var hit_p: int = int(prev.get("hit", 100))
						var crit_p: int = int(prev.get("crit", 0))
						var per_hit: int = int(prev.get("per_hit", p_dmg))
						var hit_mult: String = "×%d" % hits_n if hits_n > 1 else ""
						var prefix: String = "反" if bool(prev.get("is_counter", false)) else ""
						callout = "%s-%d%s %d%%" % [prefix, per_hit, hit_mult, hit_p]
					elif p_heal > 0:
						callout = "+%d HP" % p_heal
					elif int(prev.get("shield_gain", 0)) > 0:
						callout = "+%d 护盾" % int(prev.get("shield_gain", 0))
				if callout != "":
					var is_cnt: bool = bool(prev.get("is_counter", false))
					var pill_w: float = maxf(68.0, float(callout.length()) * 7.2 + 12.0)
					var pill_h: float = 19.0
					# Stagger counter-damage callout higher so adjacent melee units never overlap pills!
					var py: float = y0 - (58.0 if is_cnt else 37.0)
					var pr := Rect2(screen_pos.x - pill_w * 0.5, py, pill_w, pill_h)
					var pbg: Color = Color(0.24, 0.12, 0.10, 0.92) if p_dmg > 0 else Color(0.08, 0.32, 0.22, 0.94)
					var pbd: Color = Color(1.0, 0.68, 0.18, 0.98) if p_dmg > 0 else Color(0.24, 0.96, 0.64, 0.96)
					draw_rect(pr, pbg)
					draw_rect(pr, pbd, false, 1.5)
					draw_string(font, Vector2(pr.position.x + 4.0, pr.position.y + 14.0), callout, HORIZONTAL_ALIGNMENT_CENTER, pill_w - 8.0, 11, Color.WHITE)


var _overlay_layer: OnGridOverlayLayer

var _enc_title_label: Label
var _rec_lv_badge_holder: HBoxContainer
var _phase_label: Label
var _danger_btn: Button
var _rewind_btn: Button
var _end_turn_btn: Button
var _restart_btn: Button
var _log_label: Label

var _phase_banner: PanelContainer
var _phase_banner_label: Label

var _unit_panel: PanelContainer
var _unit_panel_body: VBoxContainer

var _terrain_panel: PanelContainer
var _terrain_label: Label

# Bottom-center Tactical Action Dock (Basic Attack + Direct Skill Buttons + Items + Wait + Cancel)
var _action_dock: PanelContainer
var _action_dock_hbox: HBoxContainer

var _sub_menu_panel: PanelContainer
var _sub_menu_title: Label
var _sub_menu_vbox: VBoxContainer

# Fire Emblem Visual Forecast Banner
var _forecast_panel: PanelContainer
var _forecast_body: VBoxContainer
var _confirm_attack_btn: Button
var _cancel_attack_btn: Button

var _result_overlay: CenterContainer
var _result_label: Label
var _result_btns_box: HBoxContainer
var _level_up_overlay: LevelUpOverlay


func _ready() -> void:
	_build_ui()
	_level_up_overlay = LevelUpOverlay.new()
	add_child(_level_up_overlay)


func show_level_up_records(records: Array) -> void:
	if _level_up_overlay != null and not records.is_empty():
		_level_up_overlay.show_records(records)


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# 1. On-grid projected HP/MP/Damage-Preview Layer (bottom-most in HUD)
	_overlay_layer = OnGridOverlayLayer.new()
	root.add_child(_overlay_layer)

	# 2. Top Tactical Bar
	var top_bar := PanelContainer.new()
	top_bar.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, UITheme.BORDER_SOFT, 12, 1, 4, 14, 7))
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 14
	top_bar.offset_right = -14
	top_bar.offset_top = 10
	top_bar.offset_bottom = 56
	root.add_child(top_bar)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 10)
	top_bar.add_child(top_hbox)

	_phase_label = UITheme.make_label("第 1 回合 · 我方行动", 15, UITheme.CYAN)
	top_hbox.add_child(_phase_label)

	_enc_title_label = UITheme.make_label("", 14, UITheme.TEXT_PRIMARY)
	top_hbox.add_child(_enc_title_label)

	_rec_lv_badge_holder = HBoxContainer.new()
	_rec_lv_badge_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rec_lv_badge_holder.add_theme_constant_override("separation", 6)
	top_hbox.add_child(_rec_lv_badge_holder)

	_danger_btn = Button.new()
	_danger_btn.text = "⚠ 危险范围 [R]"
	UITheme.style_button(_danger_btn, UITheme.CRIMSON, false, 12, 10, 5)
	_danger_btn.pressed.connect(func() -> void: danger_toggle_pressed.emit())
	top_hbox.add_child(_danger_btn)

	_rewind_btn = Button.new()
	_rewind_btn.text = "↩ 悔棋回溯 [Z] (0)"
	_rewind_btn.disabled = true
	UITheme.style_button(_rewind_btn, UITheme.VIOLET, false, 12, 10, 5)
	_rewind_btn.pressed.connect(func() -> void: rewind_pressed.emit())
	top_hbox.add_child(_rewind_btn)

	_end_turn_btn = Button.new()
	_end_turn_btn.text = "结束回合"
	UITheme.style_button(_end_turn_btn, UITheme.GOLD, true, 13, 12, 5)
	_end_turn_btn.pressed.connect(func() -> void: end_turn_pressed.emit())
	top_hbox.add_child(_end_turn_btn)

	_restart_btn = Button.new()
	_restart_btn.text = "重开"
	UITheme.style_button(_restart_btn, UITheme.CYAN, false, 12, 10, 5)
	_restart_btn.pressed.connect(func() -> void: restart_pressed.emit())
	top_hbox.add_child(_restart_btn)

	var hub_btn := Button.new()
	hub_btn.text = "返回城区"
	UITheme.style_button(hub_btn, Color(0.55, 0.65, 0.78), false, 12, 10, 5)
	hub_btn.pressed.connect(func() -> void: return_to_hub_pressed.emit())
	top_hbox.add_child(hub_btn)

	# Top-center compact tactical status strip
	var log_bar := PanelContainer.new()
	log_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	log_bar.add_theme_stylebox_override("panel", UITheme.make_panel(Color(1.0, 0.996, 0.985, 0.92), UITheme.BORDER_SOFT, 10, 1, 0, 12, 4))
	log_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	log_bar.offset_left = 180
	log_bar.offset_right = -180
	log_bar.offset_top = 60
	log_bar.offset_bottom = 88
	root.add_child(log_bar)

	_log_label = UITheme.make_label("点击我方伙伴查看移动与攻击范围。", 13, UITheme.TEXT_PRIMARY)
	_log_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_log_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	log_bar.add_child(_log_label)

	# Animated Phase Banner (Center Flash)
	_phase_banner = PanelContainer.new()
	_phase_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_phase_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_phase_banner.offset_left = -220
	_phase_banner.offset_right = 220
	_phase_banner.offset_top = 110
	_phase_banner.offset_bottom = 166
	_phase_banner.visible = false
	root.add_child(_phase_banner)
	_phase_banner_label = UITheme.make_label("PLAYER PHASE", 22, UITheme.TEXT_PRIMARY)
	_phase_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_phase_banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_phase_banner.add_child(_phase_banner_label)

	# 3. Bottom-Left Compact Unit Inspector Card
	_unit_panel = PanelContainer.new()
	_unit_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, UITheme.CYAN, 8, 1, 4, 12, 10))
	_unit_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_unit_panel.offset_left = 14
	_unit_panel.offset_top = -224
	_unit_panel.offset_right = 336
	_unit_panel.offset_bottom = -14
	_unit_panel.visible = false
	root.add_child(_unit_panel)

	_unit_panel_body = VBoxContainer.new()
	_unit_panel_body.add_theme_constant_override("separation", 5)
	_unit_panel.add_child(_unit_panel_body)

	# 4. Bottom-Right Compact Terrain Chip
	_terrain_panel = PanelContainer.new()
	_terrain_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, Color(0.28, 0.50, 0.78, 0.85), 8, 1, 0, 12, 8))
	_terrain_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_terrain_panel.offset_left = -246
	_terrain_panel.offset_top = -62
	_terrain_panel.offset_right = -14
	_terrain_panel.offset_bottom = -14
	root.add_child(_terrain_panel)

	_terrain_label = UITheme.make_label("地形：—", 13, UITheme.TEXT_PRIMARY)
	_terrain_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_terrain_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_terrain_panel.add_child(_terrain_label)

	# 5. Bottom-Center Direct Tactical Action & Skill Dock!
	_action_dock = PanelContainer.new()
	_action_dock.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, UITheme.CYAN, 10, 2, 0, 10, 8))
	_action_dock.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_action_dock.offset_left = -330
	_action_dock.offset_right = 330
	_action_dock.offset_top = -84
	_action_dock.offset_bottom = -14
	_action_dock.visible = false
	root.add_child(_action_dock)

	_action_dock_hbox = HBoxContainer.new()
	_action_dock_hbox.add_theme_constant_override("separation", 8)
	_action_dock_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_action_dock.add_child(_action_dock_hbox)

	# 6. Popover Sub-Menu (for Items)
	_sub_menu_panel = PanelContainer.new()
	_sub_menu_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, UITheme.EMERALD, 8, 2, 0, 12, 10))
	_sub_menu_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_sub_menu_panel.offset_left = -220
	_sub_menu_panel.offset_right = 220
	_sub_menu_panel.offset_top = -310
	_sub_menu_panel.offset_bottom = -94
	_sub_menu_panel.visible = false
	root.add_child(_sub_menu_panel)

	var sub_outer := VBoxContainer.new()
	sub_outer.add_theme_constant_override("separation", 6)
	_sub_menu_panel.add_child(sub_outer)
	_sub_menu_title = UITheme.make_label("补剂背包", 14, UITheme.EMERALD)
	sub_outer.add_child(_sub_menu_title)

	var sub_scroll := ScrollContainer.new()
	sub_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sub_outer.add_child(sub_scroll)
	_sub_menu_vbox = VBoxContainer.new()
	_sub_menu_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sub_menu_vbox.add_theme_constant_override("separation", 6)
	sub_scroll.add_child(_sub_menu_vbox)

	# 7. Fire Emblem Compact Visual Combat Forecast Banner (Frosted Galgame Card!)
	_forecast_panel = PanelContainer.new()
	_forecast_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, UITheme.CRIMSON, 12, 2, 0, 14, 10))
	_forecast_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_forecast_panel.offset_left = -310
	_forecast_panel.offset_right = 310
	_forecast_panel.offset_top = -258
	_forecast_panel.offset_bottom = -92
	_forecast_panel.visible = false
	root.add_child(_forecast_panel)

	var fc_outer := VBoxContainer.new()
	fc_outer.add_theme_constant_override("separation", 8)
	_forecast_panel.add_child(fc_outer)

	_forecast_body = VBoxContainer.new()
	_forecast_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_forecast_body.add_theme_constant_override("separation", 6)
	fc_outer.add_child(_forecast_body)

	var fc_btns := HBoxContainer.new()
	fc_btns.add_theme_constant_override("separation", 10)
	fc_outer.add_child(fc_btns)

	_confirm_attack_btn = Button.new()
	_confirm_attack_btn.text = "⚔ 确认执行 (Space / 再次点击)"
	_confirm_attack_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UITheme.style_button(_confirm_attack_btn, UITheme.CRIMSON, true, 14, 14, 7)
	_confirm_attack_btn.pressed.connect(func() -> void: confirm_attack_pressed.emit())
	fc_btns.add_child(_confirm_attack_btn)

	_cancel_attack_btn = Button.new()
	_cancel_attack_btn.text = "取消 (右键/ESC)"
	UITheme.style_button(_cancel_attack_btn, Color(0.55, 0.65, 0.78), false, 13, 14, 7)
	_cancel_attack_btn.pressed.connect(func() -> void: cancel_pressed.emit())
	fc_btns.add_child(_cancel_attack_btn)

	# 8. Victory / Defeat Overlay
	_result_overlay = CenterContainer.new()
	_result_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_result_overlay.visible = false
	root.add_child(_result_overlay)

	var res_panel := PanelContainer.new()
	res_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, UITheme.GOLD, 12, 2, 0, 22, 18))
	res_panel.custom_minimum_size = Vector2(580, 280)
	_result_overlay.add_child(res_panel)

	var res_vbox := VBoxContainer.new()
	res_vbox.add_theme_constant_override("separation", 16)
	res_panel.add_child(res_vbox)

	_result_label = UITheme.make_label("", 15, UITheme.TEXT_PRIMARY, true)
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	res_vbox.add_child(_result_label)

	_result_btns_box = HBoxContainer.new()
	_result_btns_box.add_theme_constant_override("separation", 12)
	res_vbox.add_child(_result_btns_box)


func _clear(node: Node) -> void:
	for c in node.get_children():
		c.queue_free()


func update_unit_plates(entries: Array[Dictionary]) -> void:
	if _overlay_layer != null:
		_overlay_layer.unit_entries = entries
		_overlay_layer.queue_redraw()


func set_on_grid_previews(preview_map: Dictionary) -> void:
	if _overlay_layer != null:
		_overlay_layer.previews = preview_map
		_overlay_layer.queue_redraw()


func clear_on_grid_previews() -> void:
	if _overlay_layer != null:
		_overlay_layer.previews.clear()
		_overlay_layer.queue_redraw()


func set_encounter_header(title: String, rec_lv: int, squad_avg_lv: float) -> void:
	_enc_title_label.text = title
	_clear(_rec_lv_badge_holder)
	var danger: Dictionary = DungeonCatalog.get_level_danger_info(rec_lv, squad_avg_lv)
	_rec_lv_badge_holder.add_child(UITheme.make_badge("推荐 Lv.%d · %s" % [rec_lv, str(danger["label"])], danger["color"], 11))


func set_danger_button_active(active: bool) -> void:
	_danger_btn.text = ("⚠ 隐藏危险区 [R]" if active else "⚠ 危险范围 [R]")
	UITheme.style_button(_danger_btn, UITheme.CRIMSON, active, 12, 10, 5)


func set_rewind_count(count: int, enabled: bool = true) -> void:
	if _rewind_btn == null:
		return
	_rewind_btn.text = "↩ 悔棋回溯 [Z] (%d)" % count
	_rewind_btn.disabled = (count <= 0) or (not enabled)


func set_phase(turn_num: int, is_player_phase: bool) -> void:
	_phase_label.text = "第 %d 回合 · %s" % [turn_num, "我方行动" if is_player_phase else "敌方行动"]
	_phase_label.add_theme_color_override("font_color", UITheme.CYAN if is_player_phase else UITheme.CRIMSON)
	_end_turn_btn.disabled = not is_player_phase
	_flash_phase_banner(turn_num, is_player_phase)


func _flash_phase_banner(turn_num: int, is_player: bool) -> void:
	if _phase_banner == null or not is_inside_tree():
		return
	var col: Color = UITheme.CYAN if is_player else UITheme.CRIMSON
	_phase_banner.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, col, 12, 2, 0, 20, 10))
	_phase_banner_label.text = ("PLAYER PHASE · 第 %d 回合" if is_player else "ENEMY PHASE · 对方行动") % turn_num
	_phase_banner_label.add_theme_color_override("font_color", col.darkened(0.12))
	_phase_banner.modulate = Color(1, 1, 1, 0)
	_phase_banner.visible = true
	var tw := create_tween()
	tw.tween_property(_phase_banner, "modulate:a", 1.0, 0.16)
	tw.tween_interval(0.55)
	tw.tween_property(_phase_banner, "modulate:a", 0.0, 0.25)
	tw.tween_callback(func() -> void: _phase_banner.visible = false)


func set_log(text: String) -> void:
	_log_label.text = text


func set_terrain_text(text: String) -> void:
	_terrain_label.text = "地形：" + text


func show_action_dock(unit: UnitState, active_skill_id: String, show_cancel: bool, can_act_actions: bool = true) -> void:
	_clear(_action_dock_hbox)
	if unit == null or not can_act_actions:
		if show_cancel:
			_action_dock.visible = true
			var cb := Button.new()
			cb.text = "↩ 取消 / 返回 [右键/ESC]"
			UITheme.style_button(cb, Color(0.55, 0.65, 0.78), false, 13, 14, 8)
			cb.pressed.connect(func() -> void: cancel_pressed.emit())
			_action_dock_hbox.add_child(cb)
		else:
			_action_dock.visible = false
		return

	_action_dock.visible = true

	# [1] Basic Attack
	var min_r: int = unit.data.get_eff_min_range()
	var max_r: int = unit.data.get_eff_max_range()
	var rng_s: String = "%d" % min_r if min_r == max_r else "%d-%d" % [min_r, max_r]
	var atk_btn := Button.new()
	atk_btn.text = "[1] 普攻\n射程 %s · +1MP" % rng_s
	UITheme.style_button(atk_btn, UITheme.CRIMSON, active_skill_id == "", 12, 10, 5)
	atk_btn.pressed.connect(func() -> void: basic_attack_mode_pressed.emit())
	_action_dock_hbox.add_child(atk_btn)

	# [2..N] Direct Active Skill Buttons!
	var skills: Array[SkillData] = unit.data.get_equipped_skills()
	for idx in range(skills.size()):
		var sk: SkillData = skills[idx]
		var cost: int = CombatResolver.get_effective_mp_cost(unit, sk)
		var affordable: bool = unit.mp >= cost
		var is_support: bool = (sk.effect_kind == SkillData.EffectKind.HEAL or sk.effect_kind == SkillData.EffectKind.REVIVE or sk.effect_kind == SkillData.EffectKind.BUFF)
		var col: Color = UITheme.EMERALD if is_support else (UITheme.AMBER if sk.aoe_radius > 0 else UITheme.VIOLET)
		var is_sel: bool = (active_skill_id == sk.id)
		var aoe_tag: String = " AOE" if sk.aoe_radius > 0 else ""

		var sb := Button.new()
		sb.text = "[%d] %s\n%dMP · R%d-%d%s" % [idx + 2, sk.display_name, cost, sk.min_range, sk.max_range, aoe_tag]
		sb.disabled = not affordable
		UITheme.style_button(sb, col, is_sel, 12, 10, 5)
		var cap_sid: String = sk.id
		sb.pressed.connect(func() -> void: skill_selected.emit(cap_sid))
		sb.mouse_entered.connect(func() -> void: skill_hovered.emit(cap_sid))
		sb.mouse_exited.connect(func() -> void: skill_unhovered.emit())
		_action_dock_hbox.add_child(sb)

	# [I] Items
	var it_btn := Button.new()
	it_btn.text = "[I] 道具\n补剂背包"
	UITheme.style_button(it_btn, UITheme.EMERALD, false, 12, 10, 5)
	it_btn.pressed.connect(func() -> void: items_menu_pressed.emit())
	_action_dock_hbox.add_child(it_btn)

	# [W] Wait
	var w_btn := Button.new()
	w_btn.text = "[W] 待机\n回+2MP"
	UITheme.style_button(w_btn, UITheme.CYAN, false, 12, 10, 5)
	w_btn.pressed.connect(func() -> void: wait_pressed.emit())
	_action_dock_hbox.add_child(w_btn)

	if show_cancel:
		var c_btn := Button.new()
		c_btn.text = "取消\nESC"
		UITheme.style_button(c_btn, Color(0.55, 0.62, 0.72), false, 12, 9, 5)
		c_btn.pressed.connect(func() -> void: cancel_pressed.emit())
		_action_dock_hbox.add_child(c_btn)


func set_action_buttons(show_actions: bool, show_cancel: bool) -> void:
	if not show_actions and not show_cancel:
		_action_dock.visible = false


func show_items_menu(gs: Node) -> void:
	_clear(_sub_menu_vbox)
	_sub_menu_title.text = "🎒 战地补剂背包（点击选择目标使用）"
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
			UITheme.style_button(btn, UITheme.EMERALD, false, 12, 10, 6)
			var cap_iid: String = iid
			btn.pressed.connect(func() -> void: item_selected.emit(cap_iid))
			_sub_menu_vbox.add_child(btn)
	if not any_item:
		_sub_menu_vbox.add_child(UITheme.make_label("背包暂无补剂道具。", 13, UITheme.TEXT_MUTED))
	_sub_menu_panel.visible = true


func hide_sub_menu() -> void:
	_sub_menu_panel.visible = false


func show_unit(u: UnitState) -> void:
	_clear(_unit_panel_body)
	if u == null:
		_unit_panel.visible = false
		return
	_unit_panel.visible = true

	var col: Color = UITheme.CYAN if u.is_ally() else UITheme.CRIMSON
	_unit_panel.add_theme_stylebox_override("panel", UITheme.make_panel(UITheme.BG_DEEP, col, 8, 1, 4, 12, 10))

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	_unit_panel_body.add_child(head)

	if u.data.portrait_path != "" and ResourceLoader.exists(u.data.portrait_path):
		head.add_child(UITheme.make_framed_icon(u.data.portrait_path, Vector2(54, 54), col, 8))

	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.add_theme_constant_override("separation", 3)
	head.add_child(hv)

	var top_r := HBoxContainer.new()
	top_r.add_theme_constant_override("separation", 5)
	hv.add_child(top_r)
	top_r.add_child(UITheme.make_label(u.data.unit_name, 15, UITheme.TEXT_PRIMARY))
	top_r.add_child(UITheme.make_badge("Lv.%d" % u.data.level, UITheme.GOLD, 10))
	top_r.add_child(UITheme.make_badge("已动" if u.has_acted else ("我方" if u.is_ally() else "对方"), col, 10))

	hv.add_child(UITheme.make_label(u.data.get_job_display_title() if u.is_ally() else u.data.job_name, 12, col.darkened(0.18)))

	var max_hp: int = u.data.get_eff_max_hp()
	var max_mp: int = u.data.get_eff_max_mp()
	var hp_c: Color = UITheme.EMERALD if u.is_ally() else UITheme.CRIMSON
	_unit_panel_body.add_child(UITheme.make_stat_row("HP", "%d/%d" % [u.hp, max_hp], float(u.hp) / maxf(1.0, float(max_hp)), hp_c, ("盾+%d" % u.shield) if u.shield > 0 else "", UITheme.CYAN, 26))
	_unit_panel_body.add_child(UITheme.make_stat_row("MP", "%d/%d" % [u.mp, max_mp], float(u.mp) / maxf(1.0, float(max_mp)), UITheme.CYAN, "", UITheme.CYAN, 26))

	var min_r: int = u.data.get_eff_min_range()
	var max_r: int = u.data.get_eff_max_range()
	var rng_str: String = "%d" % min_r if min_r == max_r else "%d-%d" % [min_r, max_r]
	_unit_panel_body.add_child(UITheme.make_label("ATK %d · DEF %d · SPD %d · SKL %d · MOV %d · RNG %s" % [
		u.data.get_eff_atk() + u.get_status_bonus("atk"),
		u.data.get_eff_def() + u.get_status_bonus("def"),
		u.data.get_eff_spd() + u.get_status_bonus("spd"),
		u.data.get_eff_skl(),
		u.data.get_eff_move_range(),
		rng_str
	], 11, UITheme.TEXT_SECONDARY))

	var tags: String = u.get_status_tags()
	if tags != "":
		_unit_panel_body.add_child(UITheme.make_label("状态：" + tags, 11, UITheme.GOLD))

	var m_names: PackedStringArray = []
	for m in u.data.get_all_active_masteries():
		m_names.append(m.display_name)
	if not m_names.is_empty():
		_unit_panel_body.add_child(UITheme.make_label("特质：" + " · ".join(m_names), 11, UITheme.EMERALD, true))


# ==============================================================================
# Fire Emblem Visual Combat Forecast Panel (HP Proportion Bars + Clean Gauges!)
# ==============================================================================

func show_forecast(attacker: UnitState, defender: UnitState, fc: Dictionary, interactive: bool = true) -> void:
	_clear(_forecast_body)
	_forecast_panel.visible = true
	_confirm_attack_btn.visible = interactive
	_confirm_attack_btn.text = "⚔ 确认攻击 (Space / 再次点击敌人)"
	_cancel_attack_btn.visible = interactive

	var atk_hits: int = 2 if bool(fc["attacker_double"]) else 1
	var atk_dmg_each: int = int(fc["attacker_damage"])
	var atk_total: int = atk_dmg_each * atk_hits

	var can_counter: bool = bool(fc["defender_can_counter"])
	var def_hits: int = 2 if (can_counter and bool(fc["defender_double"])) else 1
	var def_dmg_each: int = int(fc["defender_damage"]) if can_counter else 0
	var def_total: int = def_dmg_each * def_hits

	# Header Row
	var hr := HBoxContainer.new()
	hr.add_theme_constant_override("separation", 8)
	_forecast_body.add_child(hr)
	hr.add_child(UITheme.make_badge("普攻预测" if interactive else "敌方攻势", UITheme.CYAN if interactive else UITheme.CRIMSON, 11))
	hr.add_child(UITheme.make_badge("距离 %d 格" % int(fc["distance"]), UITheme.GOLD, 11))
	if not can_counter:
		hr.add_child(UITheme.make_badge("✓ 敌方无法反击", UITheme.EMERALD, 11))
	var atk_ms: Array = fc.get("attacker_masteries", [])
	for mn in atk_ms:
		hr.add_child(UITheme.make_badge(str(mn), UITheme.VIOLET, 10))

	# Split Attacker (Left) vs Defender (Right) Visual HP Bar Comparison
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 14)
	_forecast_body.add_child(split)

	# Attacker Column
	var a_col := VBoxContainer.new()
	a_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	a_col.add_theme_constant_override("separation", 4)
	split.add_child(a_col)
	a_col.add_child(UITheme.make_label("%s  (攻方 · +1MP)" % attacker.data.unit_name, 14, UITheme.CYAN if attacker.is_ally() else UITheme.CRIMSON))
	var a_bar := ForecastHpBar.new()
	a_bar.max_hp = attacker.data.get_eff_max_hp()
	a_bar.cur_hp = attacker.hp
	a_bar.shield = attacker.shield
	a_bar.dmg_total = def_total
	a_bar.is_ally = attacker.is_ally()
	a_col.add_child(a_bar)
	var a_mult: String = " ×2追击!" if atk_hits > 1 else ""
	a_col.add_child(UITheme.make_label("伤害 %d%s  |  命中 %d%%  |  暴击 %d%%" % [
		atk_dmg_each, a_mult, int(fc["attacker_hit"]), int(fc["attacker_crit"])
	], 13, UITheme.GOLD.darkened(0.15) if atk_hits > 1 else UITheme.TEXT_PRIMARY))

	var vs_lbl := UITheme.make_label("VS", 18, UITheme.CRIMSON)
	vs_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	split.add_child(vs_lbl)

	# Defender Column
	var d_col := VBoxContainer.new()
	d_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d_col.add_theme_constant_override("separation", 4)
	split.add_child(d_col)
	d_col.add_child(UITheme.make_label("%s  (守方)" % defender.data.unit_name, 14, UITheme.CRIMSON if not defender.is_ally() else UITheme.CYAN))
	var d_bar := ForecastHpBar.new()
	d_bar.max_hp = defender.data.get_eff_max_hp()
	d_bar.cur_hp = defender.hp
	d_bar.shield = defender.shield
	d_bar.dmg_total = atk_total
	d_bar.is_ally = defender.is_ally()
	d_col.add_child(d_bar)
	if can_counter:
		var d_mult: String = " ×2!" if def_hits > 1 else ""
		d_col.add_child(UITheme.make_label("反击 %d%s  |  命中 %d%%  |  暴击 %d%%" % [
			def_dmg_each, d_mult, int(fc["defender_hit"]), int(fc["defender_crit"])
		], 13, UITheme.AMBER))
	else:
		d_col.add_child(UITheme.make_label("反击：—（射程外安全打击）", 13, UITheme.EMERALD))


func show_skill_forecast(caster: UnitState, skill: SkillData, fc: Dictionary, interactive: bool = true) -> void:
	_clear(_forecast_body)
	_forecast_panel.visible = true
	_confirm_attack_btn.visible = interactive
	_confirm_attack_btn.text = "✦ 确认施放【%s】" % skill.display_name
	_cancel_attack_btn.visible = interactive

	var mp_cost: int = int(fc.get("mp_cost", skill.mp_cost))
	var hr := HBoxContainer.new()
	hr.add_theme_constant_override("separation", 6)
	_forecast_body.add_child(hr)
	hr.add_child(UITheme.make_badge("技能：%s" % skill.display_name, UITheme.VIOLET, 12))
	hr.add_child(UITheme.make_badge("MP %d → %d (-%d)" % [caster.mp, maxi(0, caster.mp - mp_cost), mp_cost], UITheme.CYAN, 11))
	if skill.ignore_cover:
		hr.add_child(UITheme.make_badge("无视掩体", UITheme.AMBER, 10))
	if skill.no_counter:
		hr.add_child(UITheme.make_badge("无法反击", UITheme.EMERALD, 10))
	if skill.aoe_radius > 0:
		hr.add_child(UITheme.make_badge("AOE 波及 %d 目标" % fc.get("entries", []).size(), UITheme.AMBER, 10))

	# Show visual proportional HP bars for each affected target!
	var entries: Array = fc.get("entries", [])
	for idx in range(mini(entries.size(), 3)):
		var e: Dictionary = entries[idx]
		var t: UnitState = e["target"]
		var k: String = str(e.get("kind", "damage"))

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		_forecast_body.add_child(row)

		var name_l := UITheme.make_label(t.data.unit_name, 13, UITheme.TEXT_PRIMARY)
		name_l.custom_minimum_size = Vector2(96, 0)
		row.add_child(name_l)

		var bar := ForecastHpBar.new()
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.max_hp = t.data.get_eff_max_hp()
		bar.cur_hp = t.hp
		bar.shield = t.shield
		bar.is_ally = t.is_ally()

		var detail_str: String = ""
		var detail_col: Color = UITheme.TEXT_PRIMARY
		if k == "damage":
			var hits: int = int(e["hits"])
			bar.dmg_total = int(e["damage"]) * hits
			var h_str: String = "×%d" % hits if hits > 1 else ""
			detail_str = "伤 %d%s · 命中%d%% · 暴%d%%" % [int(e["damage"]), h_str, int(e["hit"]), int(e["crit"])]
			detail_col = UITheme.GOLD if (t.hp - maxi(0, bar.dmg_total - t.shield)) <= 0 else UITheme.TEXT_PRIMARY
		elif k == "revive" or k == "heal":
			bar.heal_total = int(e["heal"])
			detail_str = ("复苏 +%d HP" if k == "revive" else "+%d HP") % int(e["heal"])
			if int(e.get("mp_restore", 0)) > 0:
				detail_str += " +%dMP" % int(e["mp_restore"])
			detail_col = UITheme.EMERALD
		else:
			bar.heal_total = int(e.get("heal", 0))
			detail_str = "强化：护盾+%d / 回血+%d / 回蓝+%d" % [int(e.get("shield", 0)), int(e.get("heal", 0)), int(e.get("mp_restore", 0))]
			detail_col = UITheme.CYAN

		row.add_child(bar)
		var d_lbl := UITheme.make_label(detail_str, 12, detail_col)
		d_lbl.custom_minimum_size = Vector2(180, 0)
		row.add_child(d_lbl)

	if entries.size() > 3:
		_forecast_body.add_child(UITheme.make_label("…以及另外 %d 个波及目标（详见战场血条预览）" % (entries.size() - 3), 11, UITheme.TEXT_MUTED))

	if bool(fc.get("can_counter", false)):
		_forecast_body.add_child(UITheme.make_label("⚠ 敌方将反击：预计伤害 %d（命中 %d%%）" % [int(fc["counter_damage"]), int(fc["counter_hit"])], 12, UITheme.AMBER))


func show_item_forecast(user: UnitState, item: ItemData, target: UnitState) -> void:
	_clear(_forecast_body)
	_forecast_panel.visible = true
	_confirm_attack_btn.visible = true
	_confirm_attack_btn.text = "✓ 确认使用【%s】" % item.display_name
	_cancel_attack_btn.visible = true
	var tgt_txt: String = "全队存活干员" if item.aoe_allies else target.data.unit_name
	_forecast_body.add_child(UITheme.make_label("🎒 使用补剂：%s  →  %s" % [item.display_name, tgt_txt], 15, UITheme.EMERALD))
	_forecast_body.add_child(UITheme.make_label(item.description, 13, UITheme.TEXT_PRIMARY, true))
	if not item.aoe_allies and target != null:
		var bar := ForecastHpBar.new()
		bar.max_hp = target.data.get_eff_max_hp()
		bar.cur_hp = target.hp
		bar.heal_total = item.heal_hp
		bar.is_ally = true
		_forecast_body.add_child(bar)


func hide_forecast() -> void:
	_forecast_panel.visible = false


func show_result(
	victory: bool,
	turn_num: int,
	in_dungeon: bool,
	outcome: Dictionary = {},
	can_rewind: bool = false
) -> void:
	_clear(_result_btns_box)
	_result_overlay.visible = true

	var bp_gained: int = int(outcome.get("bp_gained", 0))
	var exp_gained: int = int(outcome.get("exp_gained", 0))
	var jexp_gained: int = int(outcome.get("job_exp_gained", 0))
	var dp_gained: int = int(outcome.get("dp_gained", 0))
	var raw_lvs: Array = outcome.get("level_ups", [])
	var lv_line: String = "\n✦ 升级：" + " · ".join(raw_lvs) if raw_lvs.size() > 0 else ""

	if victory:
		var c_gained: int = int(outcome.get("credits_gained", 0))
		var drops: Array = outcome.get("dropped_names", [])
		var drop_line: String = "\n★ Boss 唯一金色掉落：" + ", ".join(drops) if drops.size() > 0 else ""
		var b_notes: String = str(outcome.get("bonus_notes", ""))
		var bonus_line: String = ("\n✦ 时段/周历/特质加成：" + b_notes) if b_notes != "" else ""
		var is_boss: bool = bool(outcome.get("is_boss", false))
		var title_line: String = "★ BOSS 击破！区域制霸！ ★" if is_boss else "✦ 战术胜利 · VICTORY ✦"
		_result_label.text = (
			"%s\n\n耗时 %d 回合肃清全部敌军。\n\n" % [title_line, turn_num]
			+ "战利品：+%d 经费  |  全员各 +%d 个人BP\n+%d EXP  /  +%d 职业EXP  (+%d DP)" % [
				c_gained, bp_gained, exp_gained, jexp_gained, dp_gained
			]
			+ bonus_line
			+ lv_line
			+ drop_line
		)
		if in_dungeon:
			var back_dng := Button.new()
			back_dng.text = "返回迷宫继续探索" if not is_boss else "返回迷宫（或撤离）"
			back_dng.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UITheme.style_button(back_dng, UITheme.CYAN, true, 14, 14, 10)
			back_dng.pressed.connect(func() -> void: dungeon_continue_pressed.emit())
			_result_btns_box.add_child(back_dng)

			var retreat_btn := Button.new()
			retreat_btn.text = "带战利品回城整备"
			retreat_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UITheme.style_button(retreat_btn, UITheme.GOLD, false, 14, 14, 10)
			retreat_btn.pressed.connect(func() -> void: dungeon_retreat_pressed.emit())
			_result_btns_box.add_child(retreat_btn)
		else:
			var again_btn := Button.new()
			again_btn.text = "再来一局"
			again_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UITheme.style_button(again_btn, UITheme.CYAN, true, 14, 14, 10)
			again_btn.pressed.connect(func() -> void: restart_pressed.emit())
			_result_btns_box.add_child(again_btn)

			var hub_btn := Button.new()
			hub_btn.text = "返回城区"
			hub_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UITheme.style_button(hub_btn, UITheme.GOLD, false, 14, 14, 10)
			hub_btn.pressed.connect(func() -> void: return_to_hub_pressed.emit())
			_result_btns_box.add_child(hub_btn)
	else:
		_result_label.text = (
			"行动受挫…（第 %d 回合全灭）\n\n" % turn_num
			+ "可直接【悔棋回溯】回到失误前重打，或领取保底成长资源：\n"
			+ "全员各 +%d 个人BP  |  +%d EXP / +%d 职业EXP (+%d DP)" % [
				bp_gained, exp_gained, jexp_gained, dp_gained
			]
			+ lv_line
		)
		if can_rewind:
			var rw_btn := Button.new()
			rw_btn.text = "↩ 悔棋回溯到上一步 [Z]"
			rw_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UITheme.style_button(rw_btn, UITheme.VIOLET, true, 14, 14, 10)
			rw_btn.pressed.connect(func() -> void: rewind_pressed.emit())
			_result_btns_box.add_child(rw_btn)
		if in_dungeon:
			var cp_btn := Button.new()
			cp_btn.text = "回到安全屋存档点（保留个人 BP）"
			cp_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UITheme.style_button(cp_btn, UITheme.CYAN, true, 14, 14, 10)
			cp_btn.pressed.connect(func() -> void: dungeon_reload_checkpoint_pressed.emit())
			_result_btns_box.add_child(cp_btn)

			var ret_btn := Button.new()
			ret_btn.text = "撤退回城去道场强化"
			ret_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UITheme.style_button(ret_btn, UITheme.EMERALD, false, 14, 14, 10)
			ret_btn.pressed.connect(func() -> void: dungeon_retreat_pressed.emit())
			_result_btns_box.add_child(ret_btn)
		else:
			var again_btn := Button.new()
			again_btn.text = "重新挑战"
			again_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UITheme.style_button(again_btn, UITheme.CYAN, true, 14, 14, 10)
			again_btn.pressed.connect(func() -> void: restart_pressed.emit())
			_result_btns_box.add_child(again_btn)

			var hub_btn := Button.new()
			hub_btn.text = "返回城区"
			hub_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UITheme.style_button(hub_btn, UITheme.GOLD, false, 14, 14, 10)
			hub_btn.pressed.connect(func() -> void: return_to_hub_pressed.emit())
			_result_btns_box.add_child(hub_btn)


func hide_result() -> void:
	_result_overlay.visible = false
