class_name UITheme
extends RefCounted

# Authentic Bright Modern Japanese/Chinese Galgame Visual Novel Palette
# (Inspired by Gaokao.Love.100Days / Amakano — sunlit cream-white glass & warm pastel accents)
const BG_DEEP := Color(0.994, 0.990, 0.980, 0.95)
const BG_PANEL := Color(0.985, 0.990, 0.996, 0.90)
const BG_CARD := Color(1.0, 1.0, 1.0, 0.95)
const BG_CARD_HOVER := Color(0.95, 0.978, 1.0, 0.98)
const BG_CARD_SELECTED := Color(0.91, 0.962, 1.0, 0.98)
const BORDER_SOFT := Color(0.79, 0.85, 0.92, 0.95)

# Refined Sunlit Pastel-Vibrant Accents (zero harsh cyber-neon)
const CYAN := Color(0.18, 0.56, 0.88)      # Sky Azure
const GOLD := Color(0.86, 0.55, 0.14)      # Warm Honey Amber
const EMERALD := Color(0.15, 0.66, 0.46)   # Fresh Mint Leaf
const CRIMSON := Color(0.88, 0.30, 0.43)   # Sakura Coral Rose
const VIOLET := Color(0.50, 0.38, 0.84)    # Soft Wisteria Lavender
const AMBER := Color(0.90, 0.48, 0.18)     # Warm Apricot Peach

# Crisp Ink Typography on Light Frosted Surfaces
const TEXT_PRIMARY := Color(0.15, 0.21, 0.30)
const TEXT_SECONDARY := Color(0.36, 0.44, 0.55)
const TEXT_MUTED := Color(0.55, 0.62, 0.71)

static var _tex_cache: Dictionary = {}

const PREWARM_TEXTURE_PATHS: Array[String] = [
	"res://assets/art/city_map.svg",
	"res://assets/art/bg_roster.svg",
	"res://assets/art/bg_class_hall.svg",
	"res://assets/art/bg_dojo.svg",
	"res://assets/art/bg_armory.svg",
	"res://assets/art/portrait_kyle.jpg",
	"res://assets/art/portrait_linche.jpg",
	"res://assets/art/portrait_suwan.jpg",
	"res://assets/art/jobs/job_riot_guard.svg",
	"res://assets/art/jobs/job_street_blade.svg",
	"res://assets/art/jobs/job_tactical_sniper.svg",
	"res://assets/art/jobs/job_paramedic.svg",
	"res://assets/art/jobs/job_netrunner.png",
	"res://assets/art/jobs/job_demolitionist.svg",
	"res://assets/art/jobs/job_street_brawler.svg",
	"res://assets/art/jobs/job_fixer.svg",
	"res://assets/art/jobs/job_drone_pilot.svg",
	"res://assets/art/jobs/job_parkour_coach.svg",
]


static func get_texture(path: String) -> Texture2D:
	if path == "":
		return null
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	var status: int = ResourceLoader.load_threaded_get_status(path)
	var tex: Texture2D = null
	if status == ResourceLoader.THREAD_LOAD_LOADED or status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		tex = ResourceLoader.load_threaded_get(path) as Texture2D
	elif ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	if tex != null:
		_tex_cache[path] = tex
	return tex


static func cache_texture(path: String, tex: Texture2D) -> void:
	if path != "" and tex != null:
		_tex_cache[path] = tex


static func prewarm_textures() -> void:
	for p in PREWARM_TEXTURE_PATHS:
		get_texture(p)


static func soft_tint(accent: Color, weight: float = 0.86) -> Color:
	return accent.lerp(Color(1.0, 0.996, 0.99), weight)


static func make_panel(
	bg_col: Color = BG_PANEL,
	border_col: Color = BORDER_SOFT,
	radius: int = 12,
	border_w: int = 1,
	left_accent_w: int = 0,
	pad_h: int = 14,
	pad_v: int = 10
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.border_width_left = maxi(border_w, left_accent_w)
	sb.border_width_top = border_w
	sb.border_width_right = border_w
	sb.border_width_bottom = border_w
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.shadow_color = Color(0.24, 0.34, 0.48, 0.12)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	return sb


static func style_button(
	btn: Button,
	accent: Color = CYAN,
	primary: bool = false,
	font_size: int = 14,
	pad_h: int = 14,
	pad_v: int = 8
) -> void:
	var bg_norm: Color = accent if primary else Color(1.0, 1.0, 1.0, 0.94)
	var bg_hov: Color = accent.lightened(0.08) if primary else soft_tint(accent, 0.86)
	var bg_press: Color = accent.darkened(0.08) if primary else soft_tint(accent, 0.76)
	var bg_dis: Color = Color(0.93, 0.945, 0.965, 0.86)

	var bd_norm: Color = accent.darkened(0.10) if primary else Color(accent.r, accent.g, accent.b, 0.45)
	var bd_hov: Color = accent.darkened(0.05) if primary else accent

	var sb_n := make_panel(bg_norm, bd_norm, 9, 1, 0, pad_h, pad_v)
	sb_n.shadow_size = 3 if primary else 2
	var sb_h := make_panel(bg_hov, bd_hov, 9, 2 if not primary else 1, 0, pad_h, pad_v)
	var sb_p := make_panel(bg_press, accent.darkened(0.14), 9, 1, 0, pad_h, pad_v)
	var sb_d := make_panel(bg_dis, Color(0.82, 0.86, 0.90, 0.70), 9, 1, 0, pad_h, pad_v)
	sb_d.shadow_size = 0

	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_p)
	btn.add_theme_stylebox_override("disabled", sb_d)
	btn.add_theme_stylebox_override("focus", sb_h)
	btn.add_theme_font_size_override("font_size", font_size)

	var text_col: Color = Color.WHITE if primary else TEXT_PRIMARY
	var hov_col: Color = Color.WHITE if primary else accent.darkened(0.24)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", hov_col)
	btn.add_theme_color_override("font_pressed_color", hov_col)
	btn.add_theme_color_override("font_disabled_color", Color(0.62, 0.67, 0.74))
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func make_label(text: String, font_size: int = 14, color: Color = TEXT_PRIMARY, wrap: bool = false) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	if wrap:
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return lbl


static func make_badge(text: String, accent: Color = CYAN, font_size: int = 12) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = soft_tint(accent, 0.85)
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.52)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var lbl := make_label(text, font_size, accent.darkened(0.25))
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(lbl)
	return p


static func make_section_header(title: String, accent: Color = CYAN, right_text: String = "") -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	var bar := ColorRect.new()
	bar.custom_minimum_size = Vector2(4, 18)
	bar.color = accent
	row.add_child(bar)

	var lbl := make_label(title, 15, accent.darkened(0.22))
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(lbl)

	if right_text != "":
		var r_lbl := make_label(right_text, 12, TEXT_SECONDARY)
		row.add_child(r_lbl)
	return row


static func make_progress_bar(value: float, max_val: float, fill_col: Color, height_px: int = 10) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.max_value = maxf(1.0, max_val)
	pb.value = clampf(value, 0.0, pb.max_value)
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(50, height_px)
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.89, 0.92, 0.96, 0.95)
	bg.border_color = Color(0.80, 0.85, 0.91, 0.85)
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(4)

	var fg := StyleBoxFlat.new()
	fg.bg_color = fill_col
	fg.set_corner_radius_all(4)

	pb.add_theme_stylebox_override("background", bg)
	pb.add_theme_stylebox_override("fill", fg)
	return pb


static func make_stat_row(
	stat_label: String,
	val_str: String,
	ratio: float,
	bar_col: Color,
	delta_str: String = "",
	delta_col: Color = EMERALD,
	label_w: int = 56,
	val_w: int = 44,
	delta_w: int = 44
) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)

	var l := make_label(stat_label, 12, TEXT_SECONDARY)
	l.custom_minimum_size = Vector2(label_w, 0)
	row.add_child(l)

	var pb := make_progress_bar(ratio * 100.0, 100.0, bar_col, 9)
	pb.custom_minimum_size = Vector2(40, 9)
	row.add_child(pb)

	var v := make_label(val_str, 12, TEXT_PRIMARY)
	v.custom_minimum_size = Vector2(val_w, 0)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(v)

	if delta_str != "":
		var d := make_label(delta_str, 12, delta_col)
		d.custom_minimum_size = Vector2(delta_w, 0)
		d.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(d)

	return row


static func add_backdrop(parent: Control, image_path: String, veil_alpha: float = 0.22) -> void:
	var bg_base := ColorRect.new()
	bg_base.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_base.color = Color(0.95, 0.96, 0.98, 1.0)
	parent.add_child(bg_base)

	var tex: Texture2D = get_texture(image_path)
	if tex != null:
		var tex_rect := TextureRect.new()
		tex_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.texture = tex
		tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(tex_rect)

	# Delicate sunlit warm-white veil so bright backgrounds stay airy & readable
	if veil_alpha > 0.0:
		var veil := ColorRect.new()
		veil.set_anchors_preset(Control.PRESET_FULL_RECT)
		veil.color = Color(1.0, 0.992, 0.975, veil_alpha)
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(veil)


static func make_framed_icon(tex_path: String, size_px: Vector2, border_col: Color = CYAN, radius: int = 10) -> PanelContainer:
	var frame := PanelContainer.new()
	frame.custom_minimum_size = size_px
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.996, 0.988, 1.0)
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 2
	sb.content_margin_right = 2
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	sb.shadow_color = Color(0.20, 0.30, 0.45, 0.14)
	sb.shadow_size = 3
	sb.shadow_offset = Vector2(0, 2)
	frame.add_theme_stylebox_override("panel", sb)

	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex: Texture2D = get_texture(tex_path)
	if tex != null:
		tr.texture = tex
	frame.add_child(tr)
	return frame


static func rarity_color(rarity: int) -> Color:
	match rarity:
		ItemData.Rarity.RARE:
			return CYAN
		ItemData.Rarity.UNIQUE:
			return GOLD
	return Color(0.46, 0.56, 0.68)


static func tier_color(tier: int) -> Color:
	match tier:
		2:
			return CYAN
		3:
			return VIOLET
		4:
			return GOLD
	return Color(0.46, 0.56, 0.68)


static func gender_color(req: int) -> Color:
	match req:
		ItemData.GenderReq.MALE:
			return Color(0.18, 0.52, 0.88)
		ItemData.GenderReq.FEMALE:
			return Color(0.88, 0.34, 0.56)
	return EMERALD


static func trend_color(trend: String) -> Color:
	match trend:
		"up", "mixed_up":
			return EMERALD
		"down", "mixed_down":
			return CRIMSON
		"mixed":
			return AMBER
	return TEXT_MUTED


static func make_delta_pills_row(pills: Array, max_pills: int = 8) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 5)
	flow.add_theme_constant_override("v_separation", 4)
	var shown: int = 0
	for p in pills:
		if shown >= max_pills:
			break
		var pdir: String = str(p.get("dir", "up"))
		var col: Color = EMERALD if pdir == "up" else CRIMSON
		flow.add_child(make_badge(str(p.get("label", "")), col, 11))
		shown += 1
	return flow


static func add_town_nav_buttons(container: HBoxContainer, current_page: String, gs: Node, unit_idx: int) -> void:
	var navs: Array[Dictionary] = [
		{"key": "hub", "label": "← 街区地图 (ESC)", "path": "res://scenes/hub.tscn", "col": Color(0.42, 0.52, 0.66)},
		{"key": "character", "label": "🏠 同伴档案 [1]", "path": "res://scenes/character_page.tscn", "col": CYAN},
		{"key": "class_hall", "label": "✦ 职业沙龙 [2]", "path": "res://scenes/class_hall.tscn", "col": CRIMSON},
		{"key": "armory_shop", "label": "🛍 装备百货 [3]", "path": "res://scenes/armory_shop.tscn", "col": VIOLET},
	]
	for n in navs:
		var k: String = str(n["key"])
		var is_cur: bool = (k == current_page)
		var btn := Button.new()
		btn.text = ("▸ " if is_cur else "") + str(n["label"])
		btn.disabled = is_cur
		style_button(btn, n["col"], is_cur, 13, 12, 6)
		if not is_cur:
			var target_path: String = str(n["path"])
			btn.pressed.connect(func() -> void:
				if gs != null:
					gs.selected_hub_unit_idx = unit_idx
					if k == "armory_shop":
						gs.shop_filter_job_key = ""
					gs.change_scene_fast(target_path)
				else:
					container.get_tree().change_scene_to_file(target_path)
			)
		container.add_child(btn)
