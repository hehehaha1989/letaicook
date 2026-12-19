class_name UIStyle
extends RefCounted

## PS3-tier KF2 x Payday 2 industrial-tactical UI design system.
## High-contrast slate metal panels, crisp accent strips, segmented pip gauges,
## stat bars, icon badges, and console navigation tabs.

const BG_DARK := Color(0.045, 0.062, 0.092, 1.0)
const BG_PANEL := Color(0.065, 0.090, 0.132, 0.90)
const BG_CARD := Color(0.088, 0.120, 0.175, 0.94)
const BG_CARD_HI := Color(0.118, 0.160, 0.230, 0.96)
const BORDER_SUBTLE := Color(0.24, 0.31, 0.42, 0.72)

const TEXT_MAIN := Color(0.95, 0.97, 1.0)
const TEXT_DIM := Color(0.62, 0.70, 0.80)
const TEXT_MUTED := Color(0.42, 0.49, 0.59)

const ACCENT_CYAN := Color(0.22, 0.85, 1.0)
const ACCENT_AMBER := Color(1.0, 0.65, 0.16)
const ACCENT_MINT := Color(0.18, 0.95, 0.64)
const ACCENT_CRIMSON := Color(1.0, 0.28, 0.24)
const ACCENT_GOLD := Color(1.0, 0.83, 0.28)
const ACCENT_PURPLE := Color(0.76, 0.34, 1.0)

static func make_panel(
	bg: Color = BG_PANEL,
	border: Color = BORDER_SUBTLE,
	border_w: int = 1,
	radius: int = 6,
	pad_x: int = 12,
	pad_y: int = 10
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb

static func make_accent_card(accent: Color, bg: Color = BG_CARD, left_w: int = 4, pad_x: int = 12, pad_y: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = accent
	sb.border_width_left = left_w
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(5)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb

static func make_bar_bg() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.045, 0.07, 0.94)
	sb.border_color = Color(0.18, 0.24, 0.34, 0.6)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	return sb

static func make_bar_fill(color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(2)
	return sb

static func style_button(btn: Button, accent: Color = ACCENT_CYAN, font_sz: int = 14) -> void:
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", TEXT_MAIN)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	btn.add_theme_stylebox_override("normal", make_panel(Color(accent.r * 0.20, accent.g * 0.20, accent.b * 0.20, 0.92), accent * Color(1, 1, 1, 0.85), 1, 5, 12, 8))
	btn.add_theme_stylebox_override("hover", make_panel(Color(accent.r * 0.36, accent.g * 0.36, accent.b * 0.36, 0.98), accent.lightened(0.25), 2, 5, 12, 8))
	btn.add_theme_stylebox_override("pressed", make_panel(Color(accent.r * 0.52, accent.g * 0.52, accent.b * 0.52, 1.0), Color.WHITE, 2, 5, 12, 8))
	btn.add_theme_stylebox_override("disabled", make_panel(Color(0.08, 0.10, 0.14, 0.72), Color(0.22, 0.26, 0.33, 0.55), 1, 5, 12, 8))
	btn.add_theme_color_override("font_disabled_color", Color(0.42, 0.48, 0.56))

static func style_cta_button(btn: Button, accent: Color = ACCENT_AMBER, font_sz: int = 18) -> void:
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", Color(0.05, 0.07, 0.10))
	btn.add_theme_color_override("font_hover_color", Color(0.02, 0.04, 0.06))
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	btn.add_theme_stylebox_override("normal", make_panel(accent, accent.lightened(0.25), 2, 6, 18, 10))
	btn.add_theme_stylebox_override("hover", make_panel(accent.lightened(0.16), Color.WHITE, 2, 6, 18, 10))
	btn.add_theme_stylebox_override("pressed", make_panel(accent.darkened(0.15), Color.WHITE, 2, 6, 18, 10))

static func style_nav_tab(btn: Button, active: bool, accent: Color = ACCENT_AMBER) -> void:
	btn.add_theme_font_size_override("font_size", 15)
	var sb_norm := StyleBoxFlat.new()
	sb_norm.bg_color = Color(accent.r * 0.22, accent.g * 0.22, accent.b * 0.22, 0.92) if active else Color(0.07, 0.10, 0.15, 0.72)
	sb_norm.border_color = accent if active else Color(0.24, 0.30, 0.40, 0.45)
	sb_norm.border_width_bottom = 3 if active else 1
	sb_norm.border_width_top = 1 if active else 0
	sb_norm.border_width_left = 1 if active else 0
	sb_norm.border_width_right = 1 if active else 0
	sb_norm.set_corner_radius_all(4)
	sb_norm.content_margin_left = 18
	sb_norm.content_margin_right = 18
	sb_norm.content_margin_top = 10
	sb_norm.content_margin_bottom = 10

	var sb_hov := sb_norm.duplicate() as StyleBoxFlat
	sb_hov.bg_color = Color(accent.r * 0.30, accent.g * 0.30, accent.b * 0.30, 0.95)
	sb_hov.border_color = accent.lightened(0.2)
	sb_hov.border_width_bottom = 3

	btn.add_theme_stylebox_override("normal", sb_norm)
	btn.add_theme_stylebox_override("hover", sb_hov)
	btn.add_theme_stylebox_override("pressed", sb_hov)
	btn.add_theme_color_override("font_color", Color.WHITE if active else TEXT_DIM)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)

static func make_pill(text: String, color: Color, font_sz: int = 12) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", make_panel(Color(color.r * 0.18, color.g * 0.18, color.b * 0.18, 0.92), color, 1, 4, 8, 3))
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", color.lightened(0.18))
	pc.add_child(lbl)
	return pc

static func make_icon_rect(tex: Texture2D, sz: Vector2) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex
	tr.custom_minimum_size = sz
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

static func make_stat_bar_row(label_text: String, value: float, max_val: float, val_str: String, bar_color: Color, delta_str: String = "") -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)

	var l := Label.new()
	l.text = label_text
	l.custom_minimum_size = Vector2(92, 0)
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", TEXT_DIM)
	hb.add_child(l)

	var bar := ProgressBar.new()
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.custom_minimum_size = Vector2(0, 12)
	bar.show_percentage = false
	bar.max_value = maxf(0.01, max_val)
	bar.value = clampf(value, 0.0, maxf(0.01, max_val))
	bar.add_theme_stylebox_override("background", make_bar_bg())
	bar.add_theme_stylebox_override("fill", make_bar_fill(bar_color))
	hb.add_child(bar)

	var v := Label.new()
	v.text = val_str + (" " + delta_str if delta_str != "" else "")
	v.custom_minimum_size = Vector2(102, 0)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_theme_font_size_override("font_size", 13)
	v.add_theme_color_override("font_color", ACCENT_MINT if delta_str != "" else TEXT_MAIN)
	hb.add_child(v)
	return hb

static func make_dual_bar_row(
	label_text: String,
	base_val: float,
	eff_val: float,
	max_val: float,
	val_str: String,
	delta_str: String = "",
	base_col: Color = Color(0.36, 0.56, 0.76),
	bonus_col: Color = ACCENT_GOLD,
	penalty_col: Color = ACCENT_CRIMSON,
	higher_is_better: bool = true
) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)

	var l := Label.new()
	l.text = label_text
	l.custom_minimum_size = Vector2(88, 0)
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", TEXT_DIM)
	hb.add_child(l)

	var bar := DualBarControl.new()
	bar.base_color = base_col
	bar.bonus_color = bonus_col
	bar.penalty_color = penalty_col
	bar.set_values(base_val, eff_val, max_val, higher_is_better)
	hb.add_child(bar)

	var v := Label.new()
	v.text = val_str + (" " + delta_str if delta_str != "" else "")
	v.custom_minimum_size = Vector2(126, 0)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_theme_font_size_override("font_size", 12)
	var improved := (eff_val > base_val + 0.01) if higher_is_better else (eff_val < base_val - 0.01)
	var worsened := (eff_val < base_val - 0.01) if higher_is_better else (eff_val > base_val + 0.01)
	v.add_theme_color_override("font_color", bonus_col if improved else (penalty_col if worsened else TEXT_MAIN))
	hb.add_child(v)
	return hb

static func make_pip_bar(filled: int, total: int, fill_col: Color, height: float = 10.0) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 4)
	for i in range(total):
		var pip := Panel.new()
		pip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pip.custom_minimum_size = Vector2(10, height)
		var is_on := i < filled
		var sb := StyleBoxFlat.new()
		sb.bg_color = fill_col if is_on else Color(0.12, 0.16, 0.22, 0.85)
		sb.border_color = fill_col.lightened(0.25) if is_on else Color(0.25, 0.31, 0.40, 0.65)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(2)
		pip.add_theme_stylebox_override("panel", sb)
		hb.add_child(pip)
	return hb

static func load_icon(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is Texture2D:
			return res as Texture2D
	return null
