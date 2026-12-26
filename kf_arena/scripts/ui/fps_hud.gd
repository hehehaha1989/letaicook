class_name FPSHUD
extends Control

## PS3-tier Responsive Zero-Stutter First-Person HUD (Container-anchored — zero clipping at any resolution!).
## Caches StyleBoxFlats & effective weapon stats, and diffs dynamic pill states to eliminate 60Hz allocations.

var player: PlayerController = null
var wave_director: WaveDirector = null
var economy: EconomyManager = null
var arena_builder: ArenaBuilder = null
var killstreak_mgr: KillstreakManager = null
var td_manager: TowerDefenseManager = null

var minimap: MinimapControl = null
var _quadrant_lbl: Label = null
var _map_legend_lbl: Label = null
var _wave_lbl: Label = null
var _rem_lbl: Label = null
var _sector_lbl: Label = null
var _enemy_bar: ProgressBar = null
var _oc_lbl: Label = null
var _oc_bar: ProgressBar = null
var _core_panel: PanelContainer = null
var _core_lbl: Label = null
var _core_bar: ProgressBar = null
var _support_panel: PanelContainer = null
var _support_lbl: Label = null
var _support_bar: ProgressBar = null
var _boss_panel: PanelContainer = null
var _boss_name_lbl: Label = null
var _boss_bar: ProgressBar = null
var _killfeed_box: VBoxContainer = null
var _hint_lbl: Label = null

var _perk_crest: TextureRect = null
var _perk_lbl: Label = null
var _hp_big_lbl: Label = null
var _hp_max_lbl: Label = null
var _hp_bar: ProgressBar = null
var _stoic_box: HBoxContainer = null
var _stoic_bar: ProgressBar = null
var _stoic_lbl: Label = null
var _class_meter_box: HBoxContainer = null
var _class_meter_lbl: Label = null
var _class_meter_bar: ProgressBar = null
var _armor_big_lbl: Label = null
var _armor_bar: ProgressBar = null
var _gadget_icon: TextureRect = null
var _syringe_lbl: Label = null
var _grenade_lbl: Label = null
var _regen_pill: PanelContainer = null
var _buffs_row: HBoxContainer = null

var _slot_pills: Dictionary = {}
var _wpn_silhouette: TextureRect = null
var _wpn_name_lbl: Label = null
var _wpn_tier_lbl: Label = null
var _mag_big_lbl: Label = null
var _res_lbl: Label = null
var _reload_bar: ProgressBar = null
var _alt_lbl: Label = null
var _cash_lbl: Label = null
var _cores_lbl: Label = null
var _wmd_slots_ui: Array[Dictionary] = []
var _streak_lbl: Label = null
var _streak_bar: ProgressBar = null
var _last_wmd_key: String = ""

var _prompt_pc: PanelContainer = null
var _prompt_lbl: Label = null
var _banner_lbl: Label = null
var _banner_timer: float = 0.0
var _hitmarker_timer: float = 0.0
var _hitmarker_hs: bool = false
var _dmg_flash: float = 0.0
var _nuke_flash_alpha: float = 0.0
var _crosshair_spread: float = 0.0
var _vignette: ColorRect = null
var _oc_tint: ColorRect = null
var _nuke_flash: ColorRect = null
var _scope_overlay: TextureRect = null

var _last_wpn_id: String = ""
var _last_perk_id: String = ""
var _last_buff_key: String = ""
var _last_slot_key: String = ""
var _last_hp_low: int = -1
var _last_reload_oc: int = -1
var _cached_eff: Dictionary = {}
var _killfeed_entries: Array[Dictionary] = []
var _dmg_popups: Array[Dictionary] = []
var _dmg_layer: Control = null

# Cached StyleBoxFlats (zero per-frame heap allocations!)
var _sb_hp_ok: StyleBoxFlat = null
var _sb_hp_low: StyleBoxFlat = null
var _sb_reload_norm: StyleBoxFlat = null
var _sb_reload_oc: StyleBoxFlat = null
var _sb_slot_empty: StyleBoxFlat = null
var _sb_slot_idle: StyleBoxFlat = null
var _sb_slot_active: StyleBoxFlat = null

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sb_hp_ok = UIStyle.make_bar_fill(UIStyle.ACCENT_MINT)
	_sb_hp_low = UIStyle.make_bar_fill(UIStyle.ACCENT_CRIMSON)
	_sb_reload_norm = UIStyle.make_bar_fill(UIStyle.ACCENT_AMBER)
	_sb_reload_oc = UIStyle.make_bar_fill(UIStyle.ACCENT_CYAN)
	_sb_slot_empty = UIStyle.make_panel(Color(0.04, 0.06, 0.09, 0.6), Color(0.18, 0.22, 0.30, 0.5), 1, 4, 6, 3)
	_sb_slot_idle = UIStyle.make_panel(Color(0.06, 0.09, 0.14, 0.8), UIStyle.BORDER_SUBTLE, 1, 4, 6, 3)
	_sb_slot_active = UIStyle.make_panel(Color(0.24, 0.18, 0.06, 0.92), UIStyle.ACCENT_AMBER, 2, 4, 6, 3)
	_build_hud()

func _build_hud() -> void:
	_vignette = ColorRect.new()
	_vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vignette.color = Color(0.85, 0.08, 0.08, 0.0)
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_vignette)

	_oc_tint = ColorRect.new()
	_oc_tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_oc_tint.color = Color(0.10, 0.55, 0.85, 0.0)
	_oc_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_oc_tint)

	_nuke_flash = ColorRect.new()
	_nuke_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_nuke_flash.color = Color(1.0, 0.94, 0.72, 0.0)
	_nuke_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_nuke_flash)

	_scope_overlay = TextureRect.new()
	_scope_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scope_overlay.texture = UIStyle.load_icon("res://assets/ui/scope_rail.svg")
	_scope_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_scope_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	_scope_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scope_overlay.visible = false
	add_child(_scope_overlay)

	_dmg_layer = Control.new()
	_dmg_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dmg_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dmg_layer)

	var safe_margin := MarginContainer.new()
	safe_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe_margin.add_theme_constant_override("margin_left", 20)
	safe_margin.add_theme_constant_override("margin_right", 20)
	safe_margin.add_theme_constant_override("margin_top", 16)
	safe_margin.add_theme_constant_override("margin_bottom", 18)
	safe_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(safe_margin)

	var main_vb := VBoxContainer.new()
	main_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe_margin.add_child(main_vb)

	# ==================== TOP ROW ====================
	var top_hb := HBoxContainer.new()
	top_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.alignment = BoxContainer.ALIGNMENT_BEGIN
	main_vb.add_child(top_hb)

	# --- TOP-LEFT: Minimap Card ---
	var map_pc := PanelContainer.new()
	map_pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(Color(0.05, 0.08, 0.12, 0.86), UIStyle.ACCENT_CYAN * Color(1, 1, 1, 0.65), 1, 6, 8, 8))
	top_hb.add_child(map_pc)
	var map_vb := VBoxContainer.new()
	map_vb.add_theme_constant_override("separation", 4)
	map_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_pc.add_child(map_vb)

	minimap = MinimapControl.new()
	minimap.custom_minimum_size = Vector2(184, 184)
	map_vb.add_child(minimap)

	_quadrant_lbl = Label.new()
	_quadrant_lbl.text = "CENTRAL REACTOR"
	_quadrant_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quadrant_lbl.add_theme_font_size_override("font_size", 11)
	_quadrant_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	map_vb.add_child(_quadrant_lbl)

	_map_legend_lbl = Label.new()
	_map_legend_lbl.text = "◆补给   ●敌机   ●物资"
	_map_legend_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_map_legend_lbl.add_theme_font_size_override("font_size", 10)
	_map_legend_lbl.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	map_vb.add_child(_map_legend_lbl)

	var top_sp_l := Control.new()
	top_sp_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_sp_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.add_child(top_sp_l)

	# --- TOP-CENTER: Wave Telemetry + Boss Bar ---
	var tc_vb := VBoxContainer.new()
	tc_vb.custom_minimum_size = Vector2(460, 0)
	tc_vb.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	tc_vb.add_theme_constant_override("separation", 8)
	tc_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.add_child(tc_vb)

	var wave_pc := PanelContainer.new()
	wave_pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wave_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(Color(0.055, 0.08, 0.125, 0.88), UIStyle.ACCENT_AMBER * Color(1, 1, 1, 0.7), 1, 6, 14, 8))
	tc_vb.add_child(wave_pc)
	var wvb := VBoxContainer.new()
	wvb.add_theme_constant_override("separation", 4)
	wave_pc.add_child(wvb)

	var whb := HBoxContainer.new()
	wvb.add_child(whb)
	_wave_lbl = Label.new()
	_wave_lbl.text = "WAVE 1 / 5"
	_wave_lbl.add_theme_font_size_override("font_size", 18)
	_wave_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
	_wave_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	whb.add_child(_wave_lbl)
	_rem_lbl = Label.new()
	_rem_lbl.text = "剩余 10"
	_rem_lbl.add_theme_font_size_override("font_size", 15)
	_rem_lbl.add_theme_color_override("font_color", Color.WHITE)
	whb.add_child(_rem_lbl)

	_enemy_bar = ProgressBar.new()
	_enemy_bar.custom_minimum_size = Vector2(0, 10)
	_enemy_bar.show_percentage = false
	_enemy_bar.add_theme_stylebox_override("background", UIStyle.make_bar_bg())
	_enemy_bar.add_theme_stylebox_override("fill", UIStyle.make_bar_fill(UIStyle.ACCENT_CRIMSON))
	wvb.add_child(_enemy_bar)

	_sector_lbl = Label.new()
	_sector_lbl.text = "突破口：北侧补给湾"
	_sector_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sector_lbl.add_theme_font_size_override("font_size", 11)
	_sector_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
	wvb.add_child(_sector_lbl)

	var oc_hb := HBoxContainer.new()
	oc_hb.add_theme_constant_override("separation", 8)
	wvb.add_child(oc_hb)
	_oc_lbl = Label.new()
	_oc_lbl.text = "OVERCLOCK 0% (爆头充能 · ≥75%[X])"
	_oc_lbl.add_theme_font_size_override("font_size", 10)
	_oc_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	oc_hb.add_child(_oc_lbl)
	_oc_bar = ProgressBar.new()
	_oc_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_oc_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_oc_bar.custom_minimum_size = Vector2(0, 7)
	_oc_bar.show_percentage = false
	_oc_bar.add_theme_stylebox_override("background", UIStyle.make_bar_bg())
	_oc_bar.add_theme_stylebox_override("fill", UIStyle.make_bar_fill(UIStyle.ACCENT_CYAN))
	oc_hb.add_child(_oc_bar)

	_boss_panel = PanelContainer.new()
	_boss_panel.visible = false
	_boss_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_panel.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_GOLD, Color(0.14, 0.05, 0.05, 0.92), 4, 12, 8))
	tc_vb.add_child(_boss_panel)
	var bvb := VBoxContainer.new()
	bvb.add_theme_constant_override("separation", 4)
	_boss_panel.add_child(bvb)
	_boss_name_lbl = Label.new()
	_boss_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_name_lbl.add_theme_font_size_override("font_size", 14)
	_boss_name_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	bvb.add_child(_boss_name_lbl)
	_boss_bar = ProgressBar.new()
	_boss_bar.custom_minimum_size = Vector2(0, 14)
	_boss_bar.show_percentage = false
	_boss_bar.add_theme_stylebox_override("background", UIStyle.make_bar_bg())
	_boss_bar.add_theme_stylebox_override("fill", UIStyle.make_bar_fill(UIStyle.ACCENT_GOLD))
	bvb.add_child(_boss_bar)

	# V6 Aegis Core Integrity Panel (TD Mode only)
	_core_panel = PanelContainer.new()
	_core_panel.visible = false
	_core_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_core_panel.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_CYAN, Color(0.05, 0.10, 0.16, 0.92), 4, 12, 6))
	tc_vb.add_child(_core_panel)
	var cvb := VBoxContainer.new()
	cvb.add_theme_constant_override("separation", 3)
	_core_panel.add_child(cvb)
	_core_lbl = Label.new()
	_core_lbl.text = "🛡 AEGIS CORE 圣盾核心 · 20 / 20"
	_core_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_core_lbl.add_theme_font_size_override("font_size", 13)
	_core_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	cvb.add_child(_core_lbl)
	_core_bar = ProgressBar.new()
	_core_bar.custom_minimum_size = Vector2(0, 10)
	_core_bar.show_percentage = false
	_core_bar.max_value = 20.0
	_core_bar.value = 20.0
	_core_bar.add_theme_stylebox_override("background", UIStyle.make_bar_bg())
	_core_bar.add_theme_stylebox_override("fill", UIStyle.make_bar_fill(UIStyle.ACCENT_CYAN))
	cvb.add_child(_core_bar)

	# V6 Active Air/Orbital Support Telemetry Banner
	_support_panel = PanelContainer.new()
	_support_panel.visible = false
	_support_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_support_panel.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_GOLD, Color(0.08, 0.10, 0.16, 0.92), 4, 10, 5))
	tc_vb.add_child(_support_panel)
	var svb := VBoxContainer.new()
	svb.add_theme_constant_override("separation", 3)
	_support_panel.add_child(svb)
	_support_lbl = Label.new()
	_support_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_support_lbl.add_theme_font_size_override("font_size", 12)
	_support_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	svb.add_child(_support_lbl)
	_support_bar = ProgressBar.new()
	_support_bar.custom_minimum_size = Vector2(0, 7)
	_support_bar.show_percentage = false
	_support_bar.max_value = 100.0
	_support_bar.add_theme_stylebox_override("background", UIStyle.make_bar_bg())
	_support_bar.add_theme_stylebox_override("fill", UIStyle.make_bar_fill(UIStyle.ACCENT_CYAN))
	svb.add_child(_support_bar)

	var top_sp_r := Control.new()
	top_sp_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_sp_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.add_child(top_sp_r)

	# --- TOP-RIGHT: Controls Hint + Live Killfeed ---
	var tr_vb := VBoxContainer.new()
	tr_vb.custom_minimum_size = Vector2(290, 0)
	tr_vb.add_theme_constant_override("separation", 6)
	tr_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.add_child(tr_vb)

	var hint_pc := PanelContainer.new()
	hint_pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(Color(0.05, 0.075, 0.11, 0.78), UIStyle.BORDER_SUBTLE, 1, 5, 10, 5))
	tr_vb.add_child(hint_pc)
	_hint_lbl = Label.new()
	_hint_lbl.text = "[4/5/6] 战略WMD  [G] 手雷  [X] 超频  [B] 军火  [Esc] 暂停"
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint_lbl.add_theme_font_size_override("font_size", 11)
	_hint_lbl.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	hint_pc.add_child(_hint_lbl)

	_killfeed_box = VBoxContainer.new()
	_killfeed_box.add_theme_constant_override("separation", 4)
	_killfeed_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr_vb.add_child(_killfeed_box)

	# ==================== MIDDLE SPACER + CENTER CALLOUTS ====================
	var mid_box := VBoxContainer.new()
	mid_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_box.alignment = BoxContainer.ALIGNMENT_END
	mid_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_vb.add_child(mid_box)

	_banner_lbl = Label.new()
	_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_lbl.add_theme_font_size_override("font_size", 24)
	_banner_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_banner_lbl.add_theme_constant_override("outline_size", 4)
	mid_box.add_child(_banner_lbl)

	var mid_gap := Control.new()
	mid_gap.custom_minimum_size = Vector2(0, 12)
	mid_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid_box.add_child(mid_gap)

	_prompt_pc = PanelContainer.new()
	_prompt_pc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_prompt_pc.visible = false
	_prompt_pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_pc.add_theme_stylebox_override("panel", UIStyle.make_panel(Color(0.05, 0.08, 0.13, 0.88), UIStyle.ACCENT_CYAN, 1, 6, 16, 6))
	mid_box.add_child(_prompt_pc)
	_prompt_lbl = Label.new()
	_prompt_lbl.add_theme_font_size_override("font_size", 14)
	_prompt_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	_prompt_pc.add_child(_prompt_lbl)

	var bot_gap := Control.new()
	bot_gap.custom_minimum_size = Vector2(0, 10)
	bot_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid_box.add_child(bot_gap)

	# ==================== BOTTOM ROW ====================
	var bot_hb := HBoxContainer.new()
	bot_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bot_hb.alignment = BoxContainer.ALIGNMENT_END
	main_vb.add_child(bot_hb)

	# --- BOTTOM-LEFT: VITALS CLUSTER ---
	var bl_pc := PanelContainer.new()
	bl_pc.custom_minimum_size = Vector2(410, 0)
	bl_pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bl_pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_MINT, Color(0.055, 0.08, 0.125, 0.90), 5, 14, 12))
	bot_hb.add_child(bl_pc)

	var bl_vb := VBoxContainer.new()
	bl_vb.add_theme_constant_override("separation", 6)
	bl_pc.add_child(bl_vb)

	var vit_top := HBoxContainer.new()
	vit_top.add_theme_constant_override("separation", 12)
	bl_vb.add_child(vit_top)

	_perk_crest = UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/perks/perk_medic.svg"), Vector2(58, 58))
	vit_top.add_child(_perk_crest)

	var bars_vb := VBoxContainer.new()
	bars_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bars_vb.add_theme_constant_override("separation", 4)
	vit_top.add_child(bars_vb)

	var perk_hb := HBoxContainer.new()
	bars_vb.add_child(perk_hb)
	_perk_lbl = Label.new()
	_perk_lbl.text = "战地医疗官 · LV.1"
	_perk_lbl.add_theme_font_size_override("font_size", 13)
	_perk_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
	_perk_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	perk_hb.add_child(_perk_lbl)
	_regen_pill = UIStyle.make_pill("+呼吸回血", UIStyle.ACCENT_MINT, 10)
	_regen_pill.visible = false
	perk_hb.add_child(_regen_pill)

	var hp_hb := HBoxContainer.new()
	hp_hb.add_theme_constant_override("separation", 8)
	bars_vb.add_child(hp_hb)
	hp_hb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_hp.svg"), Vector2(20, 20)))
	_hp_big_lbl = Label.new()
	_hp_big_lbl.text = "100"
	_hp_big_lbl.add_theme_font_size_override("font_size", 28)
	_hp_big_lbl.add_theme_color_override("font_color", Color.WHITE)
	hp_hb.add_child(_hp_big_lbl)
	_hp_max_lbl = Label.new()
	_hp_max_lbl.text = "/ 100"
	_hp_max_lbl.add_theme_font_size_override("font_size", 13)
	_hp_max_lbl.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	hp_hb.add_child(_hp_max_lbl)
	_hp_bar = ProgressBar.new()
	_hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hp_bar.custom_minimum_size = Vector2(0, 18)
	_hp_bar.show_percentage = false
	_hp_bar.add_theme_stylebox_override("background", UIStyle.make_bar_bg())
	_hp_bar.add_theme_stylebox_override("fill", _sb_hp_ok)
	hp_hb.add_child(_hp_bar)

	_stoic_box = HBoxContainer.new()
	_stoic_box.add_theme_constant_override("separation", 6)
	_stoic_box.visible = false
	bars_vb.add_child(_stoic_box)
	_stoic_lbl = Label.new()
	_stoic_lbl.text = "STOIC 延迟池"
	_stoic_lbl.add_theme_font_size_override("font_size", 11)
	_stoic_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
	_stoic_box.add_child(_stoic_lbl)
	_stoic_bar = ProgressBar.new()
	_stoic_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stoic_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_stoic_bar.custom_minimum_size = Vector2(0, 8)
	_stoic_bar.show_percentage = false
	_stoic_bar.add_theme_stylebox_override("background", UIStyle.make_bar_bg())
	_stoic_bar.add_theme_stylebox_override("fill", UIStyle.make_bar_fill(UIStyle.ACCENT_AMBER))
	_stoic_box.add_child(_stoic_bar)

	# Dedicated V5 Class Mechanic Bar (Engineer Turret Rack / Strider Neon Pedometer!)
	_class_meter_box = HBoxContainer.new()
	_class_meter_box.add_theme_constant_override("separation", 6)
	_class_meter_box.visible = false
	bars_vb.add_child(_class_meter_box)
	_class_meter_lbl = Label.new()
	_class_meter_lbl.add_theme_font_size_override("font_size", 11)
	_class_meter_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	_class_meter_box.add_child(_class_meter_lbl)
	_class_meter_bar = ProgressBar.new()
	_class_meter_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_class_meter_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_class_meter_bar.custom_minimum_size = Vector2(0, 8)
	_class_meter_bar.show_percentage = false
	_class_meter_bar.add_theme_stylebox_override("background", UIStyle.make_bar_bg())
	_class_meter_bar.add_theme_stylebox_override("fill", UIStyle.make_bar_fill(Color(1.0, 0.28, 0.70)))
	_class_meter_box.add_child(_class_meter_bar)

	var arm_hb := HBoxContainer.new()
	arm_hb.add_theme_constant_override("separation", 8)
	bars_vb.add_child(arm_hb)
	arm_hb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_armor.svg"), Vector2(18, 18)))
	_armor_big_lbl = Label.new()
	_armor_big_lbl.text = "40"
	_armor_big_lbl.custom_minimum_size = Vector2(48, 0)
	_armor_big_lbl.add_theme_font_size_override("font_size", 20)
	_armor_big_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	arm_hb.add_child(_armor_big_lbl)
	_armor_bar = ProgressBar.new()
	_armor_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_armor_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_armor_bar.custom_minimum_size = Vector2(0, 12)
	_armor_bar.show_percentage = false
	_armor_bar.add_theme_stylebox_override("background", UIStyle.make_bar_bg())
	_armor_bar.add_theme_stylebox_override("fill", UIStyle.make_bar_fill(UIStyle.ACCENT_CYAN))
	arm_hb.add_child(_armor_bar)

	var gad_hb := HBoxContainer.new()
	gad_hb.add_theme_constant_override("separation", 8)
	bl_vb.add_child(gad_hb)
	_gadget_icon = UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_syringe.svg"), Vector2(18, 18))
	gad_hb.add_child(_gadget_icon)
	_syringe_lbl = Label.new()
	_syringe_lbl.text = "[Q] 注射器 就绪"
	_syringe_lbl.add_theme_font_size_override("font_size", 12)
	_syringe_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	gad_hb.add_child(_syringe_lbl)

	gad_hb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_grenade.svg"), Vector2(18, 18)))
	_grenade_lbl = Label.new()
	_grenade_lbl.text = "[G] 破片雷 3/5"
	_grenade_lbl.add_theme_font_size_override("font_size", 12)
	_grenade_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
	gad_hb.add_child(_grenade_lbl)

	_buffs_row = HBoxContainer.new()
	_buffs_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_buffs_row.alignment = BoxContainer.ALIGNMENT_END
	_buffs_row.add_theme_constant_override("separation", 5)
	gad_hb.add_child(_buffs_row)

	var bot_sp := Control.new()
	bot_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bot_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bot_hb.add_child(bot_sp)

	# --- BOTTOM-RIGHT: WMD KILLSTREAK DOCK + WEAPON, AMMO & ECONOMY CLUSTER ---
	var br_stack := VBoxContainer.new()
	br_stack.add_theme_constant_override("separation", 6)
	br_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bot_hb.add_child(br_stack)

	# V6 CoD-Style WMD Killstreak Slots ([4][5][6]) + Scorestreak Combo Bar
	var wmd_pc := PanelContainer.new()
	wmd_pc.custom_minimum_size = Vector2(430, 0)
	wmd_pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wmd_pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_CRIMSON, Color(0.055, 0.075, 0.12, 0.88), 4, 10, 6))
	br_stack.add_child(wmd_pc)
	var wmd_vb := VBoxContainer.new()
	wmd_vb.add_theme_constant_override("separation", 4)
	wmd_pc.add_child(wmd_vb)

	var st_hb := HBoxContainer.new()
	st_hb.add_theme_constant_override("separation", 8)
	wmd_vb.add_child(st_hb)
	_streak_lbl = Label.new()
	_streak_lbl.text = "连杀积分 0 / 450 ➔ 免费核弹筒"
	_streak_lbl.add_theme_font_size_override("font_size", 10)
	_streak_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	st_hb.add_child(_streak_lbl)
	_streak_bar = ProgressBar.new()
	_streak_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_streak_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_streak_bar.custom_minimum_size = Vector2(0, 6)
	_streak_bar.show_percentage = false
	_streak_bar.max_value = 100.0
	_streak_bar.add_theme_stylebox_override("background", UIStyle.make_bar_bg())
	_streak_bar.add_theme_stylebox_override("fill", UIStyle.make_bar_fill(UIStyle.ACCENT_GOLD))
	st_hb.add_child(_streak_bar)

	var ks_hb := HBoxContainer.new()
	ks_hb.add_theme_constant_override("separation", 6)
	wmd_vb.add_child(ks_hb)
	_wmd_slots_ui.clear()
	for s_i in range(3):
		var spc := PanelContainer.new()
		spc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spc.add_theme_stylebox_override("panel", _sb_slot_empty)
		ks_hb.add_child(spc)
		var shb := HBoxContainer.new()
		shb.add_theme_constant_override("separation", 5)
		spc.add_child(shb)
		var ico := UIStyle.make_icon_rect(null, Vector2(22, 22))
		ico.visible = false
		shb.add_child(ico)
		var lbl := Label.new()
		lbl.text = "[%d] WMD空" % (s_i + 4)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
		shb.add_child(lbl)
		_wmd_slots_ui.append({"pc": spc, "ico": ico, "lbl": lbl})

	var br_pc := PanelContainer.new()
	br_pc.custom_minimum_size = Vector2(430, 0)
	br_pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	br_pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_AMBER, Color(0.055, 0.08, 0.125, 0.90), 5, 14, 12))
	br_stack.add_child(br_pc)

	var br_vb := VBoxContainer.new()
	br_vb.add_theme_constant_override("separation", 5)
	br_pc.add_child(br_vb)

	var slots_hb := HBoxContainer.new()
	slots_hb.add_theme_constant_override("separation", 6)
	br_vb.add_child(slots_hb)
	for spair in [["secondary", "[1] 副手"], ["primary", "[2] 主手"], ["special", "[3] 特殊"]]:
		var spc := PanelContainer.new()
		spc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spc.add_theme_stylebox_override("panel", _sb_slot_empty)
		var sl := Label.new()
		sl.text = spair[1]
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.add_theme_font_size_override("font_size", 11)
		spc.add_child(sl)
		slots_hb.add_child(spc)
		_slot_pills[spair[0]] = {"pc": spc, "lbl": sl}

	var wpn_hb := HBoxContainer.new()
	wpn_hb.add_theme_constant_override("separation", 12)
	br_vb.add_child(wpn_hb)

	var wpn_left := VBoxContainer.new()
	wpn_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wpn_hb.add_child(wpn_left)
	_wpn_silhouette = UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/weapons/wpn_icon_med_dart_pistol.svg"), Vector2(150, 56))
	wpn_left.add_child(_wpn_silhouette)
	_wpn_name_lbl = Label.new()
	_wpn_name_lbl.text = "纳米医疗镖枪"
	_wpn_name_lbl.add_theme_font_size_override("font_size", 14)
	_wpn_name_lbl.add_theme_color_override("font_color", Color.WHITE)
	wpn_left.add_child(_wpn_name_lbl)
	_wpn_tier_lbl = Label.new()
	_wpn_tier_lbl.text = "★ 本职专属"
	_wpn_tier_lbl.add_theme_font_size_override("font_size", 11)
	wpn_left.add_child(_wpn_tier_lbl)

	var ammo_vb := VBoxContainer.new()
	ammo_vb.alignment = BoxContainer.ALIGNMENT_END
	wpn_hb.add_child(ammo_vb)
	var ammo_nums := HBoxContainer.new()
	ammo_nums.alignment = BoxContainer.ALIGNMENT_END
	ammo_nums.add_theme_constant_override("separation", 6)
	ammo_vb.add_child(ammo_nums)
	_mag_big_lbl = Label.new()
	_mag_big_lbl.text = "15"
	_mag_big_lbl.add_theme_font_size_override("font_size", 44)
	_mag_big_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
	ammo_nums.add_child(_mag_big_lbl)
	_res_lbl = Label.new()
	_res_lbl.text = "/ 120"
	_res_lbl.add_theme_font_size_override("font_size", 20)
	_res_lbl.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	ammo_nums.add_child(_res_lbl)

	_alt_lbl = Label.new()
	_alt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_alt_lbl.add_theme_font_size_override("font_size", 12)
	_alt_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
	ammo_vb.add_child(_alt_lbl)

	_reload_bar = ProgressBar.new()
	_reload_bar.custom_minimum_size = Vector2(0, 7)
	_reload_bar.show_percentage = false
	_reload_bar.visible = false
	_reload_bar.add_theme_stylebox_override("background", UIStyle.make_bar_bg())
	_reload_bar.add_theme_stylebox_override("fill", _sb_reload_norm)
	br_vb.add_child(_reload_bar)

	var econ_hb := HBoxContainer.new()
	econ_hb.add_theme_constant_override("separation", 8)
	br_vb.add_child(econ_hb)
	econ_hb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_core.svg"), Vector2(18, 18)))
	_cores_lbl = Label.new()
	_cores_lbl.text = "可兑 +0 核心"
	_cores_lbl.add_theme_font_size_override("font_size", 13)
	_cores_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	econ_hb.add_child(_cores_lbl)

	var esp := Control.new()
	esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	econ_hb.add_child(esp)

	econ_hb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_cash.svg"), Vector2(20, 20)))
	_cash_lbl = Label.new()
	_cash_lbl.text = "$450"
	_cash_lbl.add_theme_font_size_override("font_size", 22)
	_cash_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
	econ_hb.add_child(_cash_lbl)

func bind(p_player: PlayerController, p_wd: WaveDirector, p_econ: EconomyManager, p_builder: ArenaBuilder, p_ks: KillstreakManager = null, p_td: TowerDefenseManager = null) -> void:
	player = p_player
	wave_director = p_wd
	economy = p_econ
	arena_builder = p_builder
	killstreak_mgr = p_ks
	td_manager = p_td
	minimap.bind(arena_builder, player, wave_director, td_manager, killstreak_mgr)
	if _core_panel != null:
		_core_panel.visible = (td_manager != null)
	if _hint_lbl != null and td_manager != null:
		_hint_lbl.text = "[F] 建塔  [Tab] 俯瞰  [4/5/6] 战略WMD  [B] 军火  [Esc] 暂停"
	if _map_legend_lbl != null and td_manager != null:
		_map_legend_lbl.text = "★核心  ■防塔  ●敌潮  ✚武直"
	if killstreak_mgr != null:
		killstreak_mgr.active_support_updated.connect(_on_support_telemetry)
		killstreak_mgr.nuke_flash_triggered.connect(func(v: float): _nuke_flash_alpha = maxf(_nuke_flash_alpha, v))
		killstreak_mgr.wmd_arm_changed.connect(func(_id: String, _sh: int): _last_wmd_key = "")
	player.hud_event.connect(push_banner)
	player.hitmarker_triggered.connect(_on_hitmarker)
	player.weapon_changed.connect(func(_wid: String, eff: Dictionary): _cached_eff = eff; _last_slot_key = "")
	if economy != null:
		economy.economy_changed.connect(func():
			if player != null:
				_cached_eff = player.get_current_eff_stats()
			_last_slot_key = ""
		)
	_cached_eff = player.get_current_eff_stats()
	if player.has_signal("damage_taken_fx"):
		player.damage_taken_fx.connect(func(): _dmg_flash = 0.45)
	if player.has_signal("damage_number_spawned"):
		player.damage_number_spawned.connect(spawn_damage_number)
	if wave_director.has_signal("enemy_killed_feed"):
		wave_director.enemy_killed_feed.connect(push_killfeed)
	if wave_director.has_signal("enemy_spawned"):
		wave_director.enemy_spawned.connect(func(e):
			if is_instance_valid(e) and String(e.role) == "boss":
				push_banner("⚠ BOSS INCOMING · %s" % String(e.display_name), UIStyle.ACCENT_GOLD)
		)

func spawn_damage_number(world_pos: Vector3, amount: float, is_hs: bool, tag: String) -> void:
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null and not bool(sm.show_damage_numbers):
		return
	if _dmg_layer == null or amount < 1.0:
		return
	var lbl := Label.new()
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var val_i := int(round(amount))
	if is_hs:
		lbl.text = "%d ☠" % val_i
		lbl.add_theme_font_size_override("font_size", 22)
		lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	elif tag == "BURN":
		lbl.text = "%d 🔥" % val_i
		lbl.add_theme_font_size_override("font_size", 15)
		lbl.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
	elif tag in ["ARC", "CHAIN"]:
		lbl.text = "%d ⚡" % val_i
		lbl.add_theme_font_size_override("font_size", 17)
		lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	elif tag in ["SLASH", "SAW"]:
		lbl.text = "%d ⚔" % val_i
		lbl.add_theme_font_size_override("font_size", 18)
		lbl.add_theme_color_override("font_color", Color(1.0, 0.36, 0.46))
	elif tag == "TURRET":
		lbl.text = "%d 🗼" % val_i
		lbl.add_theme_font_size_override("font_size", 15)
		lbl.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
	elif tag == "CHOPPER":
		lbl.text = "%d 🚁" % val_i
		lbl.add_theme_font_size_override("font_size", 17)
		lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	elif tag in ["STOMP", "RAM", "BASS"]:
		lbl.text = "%d 👟" % val_i
		lbl.add_theme_font_size_override("font_size", 18)
		lbl.add_theme_color_override("font_color", Color(1.0, 0.30, 0.74))
	else:
		lbl.text = "%d" % val_i
		lbl.add_theme_font_size_override("font_size", 16)
		lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	lbl.add_theme_constant_override("outline_size", 3)
	_dmg_layer.add_child(lbl)
	_dmg_popups.append({
		"lbl": lbl,
		"pos": world_pos + Vector3(randf_range(-0.18, 0.18), 0.1, randf_range(-0.18, 0.18)),
		"ttl": 0.72,
		"max_ttl": 0.72,
	})

func push_banner(text: String, color: Color = Color.WHITE) -> void:
	_banner_lbl.text = text
	_banner_lbl.add_theme_color_override("font_color", color)
	_banner_timer = 1.65

func push_killfeed(enemy_id: String, enemy_name: String, cash: int, is_hs: bool) -> void:
	_killfeed_entries.push_front({
		"enemy_id": enemy_id,
		"name": enemy_name,
		"cash": cash,
		"hs": is_hs,
		"ttl": 4.2,
	})
	if _killfeed_entries.size() > 4:
		_killfeed_entries.resize(4)
	_rebuild_killfeed()

func _rebuild_killfeed() -> void:
	if _killfeed_box == null:
		return
	for c in _killfeed_box.get_children():
		c.queue_free()
	for entry in _killfeed_entries:
		var pc := PanelContainer.new()
		var col := UIStyle.ACCENT_GOLD if bool(entry["hs"]) else UIStyle.ACCENT_CRIMSON
		pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(col, Color(0.05, 0.08, 0.12, 0.84), 3, 8, 4))
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_killfeed_box.add_child(pc)
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		pc.add_child(hb)
		hb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/enemies/enemy_icon_%s.svg" % String(entry["enemy_id"])), Vector2(22, 22)))
		var lbl := Label.new()
		lbl.text = "%s%s" % [String(entry["name"]), "  ☠爆头" if bool(entry["hs"]) else ""]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD if bool(entry["hs"]) else Color.WHITE)
		hb.add_child(lbl)
		var cl := Label.new()
		cl.text = "+$%d" % int(entry["cash"])
		cl.add_theme_font_size_override("font_size", 12)
		cl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
		hb.add_child(cl)

func set_prompt(text: String) -> void:
	_prompt_lbl.text = text
	_prompt_pc.visible = (text != "")

func _on_hitmarker(is_hs: bool, _is_kill: bool) -> void:
	_hitmarker_hs = is_hs
	_hitmarker_timer = 0.18

func _on_support_telemetry(status_text: String, progress: float, accent: Color) -> void:
	if _support_panel == null:
		return
	_support_panel.visible = (status_text != "")
	if status_text != "":
		_support_lbl.text = status_text
		_support_lbl.add_theme_color_override("font_color", accent)
		_support_bar.value = clampf(progress * 100.0, 0.0, 100.0)

func _process(delta: float) -> void:
	if _nuke_flash_alpha > 0.0:
		_nuke_flash_alpha = maxf(0.0, _nuke_flash_alpha - delta * 0.72)
		if _nuke_flash != null:
			_nuke_flash.color.a = _nuke_flash_alpha
	if _banner_timer > 0.0:
		_banner_timer -= delta
		_banner_lbl.modulate.a = clampf(_banner_timer * 1.4, 0.0, 1.0)
	else:
		_banner_lbl.modulate.a = 0.0
	if _hitmarker_timer > 0.0:
		_hitmarker_timer -= delta
	if _dmg_flash > 0.0:
		_dmg_flash = maxf(0.0, _dmg_flash - delta * 1.4)

	var changed := false
	for i in range(_killfeed_entries.size() - 1, -1, -1):
		_killfeed_entries[i]["ttl"] = float(_killfeed_entries[i]["ttl"]) - delta
		if float(_killfeed_entries[i]["ttl"]) <= 0.0:
			_killfeed_entries.remove_at(i)
			changed = true
	if changed:
		_rebuild_killfeed()

	if player != null and player.camera != null:
		for i in range(_dmg_popups.size() - 1, -1, -1):
			var d: Dictionary = _dmg_popups[i]
			d["ttl"] = float(d["ttl"]) - delta
			var lbl: Label = d["lbl"]
			if float(d["ttl"]) <= 0.0 or not is_instance_valid(lbl):
				if is_instance_valid(lbl):
					lbl.queue_free()
				_dmg_popups.remove_at(i)
				continue
			var wp: Vector3 = (d["pos"] as Vector3) + Vector3(0.0, 0.85 * delta, 0.0)
			d["pos"] = wp
			if player.camera.is_position_behind(wp):
				lbl.visible = false
			else:
				lbl.visible = true
				lbl.position = player.camera.unproject_position(wp) - Vector2(20, 12)
				lbl.modulate.a = clampf(float(d["ttl"]) / float(d["max_ttl"]) * 1.4, 0.0, 1.0)

	_refresh_labels(delta)
	queue_redraw()

func _refresh_labels(delta: float) -> void:
	if player == null or economy == null or wave_director == null:
		return

	var pos := player.global_position
	if arena_builder != null and arena_builder.has_method("get_quadrant_label"):
		_quadrant_lbl.text = arena_builder.get_quadrant_label(pos)
	else:
		_quadrant_lbl.text = "CENTRAL REACTOR"

	var max_w_str := "∞" if wave_director.is_endless else str(wave_director.max_waves)
	var st_name := wave_director.get_state_name()
	_wave_lbl.text = "WAVE %d / %s" % [wave_director.current_wave, max_w_str]
	var total_e := maxi(1, wave_director.total_wave_enemies)
	var rem_e := wave_director.get_remaining_count()
	_enemy_bar.max_value = total_e
	_enemy_bar.value = rem_e if st_name == "COMBAT" else 0
	if st_name == "PREP":
		if wave_director.is_td_mode:
			_rem_lbl.text = "布防中 · 按 [Enter] 发起第 %d 波" % wave_director.get_upcoming_wave_number()
			_rem_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
		else:
			_rem_lbl.text = "倒计时 %.1fs" % maxf(0.0, wave_director.timer)
			_rem_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	elif st_name == "TRADER_INTERMISSION":
		if wave_director.is_td_mode:
			_rem_lbl.text = "波间整备 (不限时) · 按 [Enter] 发起第 %d 波" % wave_director.get_upcoming_wave_number()
		else:
			_rem_lbl.text = "军火整备 %.0fs [Enter]" % maxf(0.0, wave_director.timer)
		_rem_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
	elif st_name == "COMBAT":
		_rem_lbl.text = "敌机剩余 %d" % rem_e
		_rem_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CRIMSON)
	else:
		_rem_lbl.text = "ALL CLEAR"

	if wave_director.is_td_mode:
		_sector_lbl.visible = (st_name in ["PREP", "TRADER_INTERMISSION"])
		if _sector_lbl.visible:
			_sector_lbl.text = "📋 " + wave_director.get_next_wave_intel_summary()
			_sector_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	else:
		_sector_lbl.visible = (st_name == "COMBAT")
		if st_name == "COMBAT":
			_sector_lbl.text = "⚠ 敌群突破方向：%s" % wave_director.active_sector_label
			_sector_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)

	_oc_bar.max_value = 100.0
	_oc_bar.value = 100.0 if wave_director.oc_active else wave_director.oc_gauge
	if wave_director.oc_active:
		_oc_lbl.text = "⚡ OVERCLOCK %.1fs · [X]提前退慢动作保留疾走" % maxf(0.0, wave_director.oc_time_left)
		_oc_lbl.add_theme_color_override("font_color", Color.WHITE)
	elif wave_director.oc_gauge >= 100.0:
		_oc_lbl.text = "⚡ OVERCLOCK 100%% 待命! 按 [X] 开启极速狂飙!"
		_oc_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	elif wave_director.oc_gauge >= 75.0:
		_oc_lbl.text = "⚡ OVERCLOCK %d%% · 按 [X] 立即触发!" % int(wave_director.oc_gauge)
		_oc_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	else:
		_oc_lbl.text = "OVERCLOCK %d%% · 爆头充能 (≥75%%[X])" % int(wave_director.oc_gauge)
		_oc_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CYAN)
	_oc_tint.color.a = lerpf(_oc_tint.color.a, 0.14 if wave_director.oc_active else (0.04 if player.overdrive_timer > 0.0 else 0.0), minf(1.0, delta * 8.0))

	# V6 Aegis Core Integrity HUD update
	if td_manager != null and _core_panel != null:
		_core_panel.visible = true
		_core_bar.max_value = TowerDefenseManager.MAX_CORE_HP
		_core_bar.value = td_manager.core_hp
		_core_lbl.text = "🛡 AEGIS CORE 圣盾核心 · %d / %d  |  已建防御塔 %d/14" % [
			td_manager.core_hp, TowerDefenseManager.MAX_CORE_HP, td_manager.get_built_tower_count()
		]
		var ccol := UIStyle.ACCENT_CRIMSON if td_manager.core_hp <= 6 else (UIStyle.ACCENT_AMBER if td_manager.core_hp <= 12 else UIStyle.ACCENT_CYAN)
		_core_lbl.add_theme_color_override("font_color", ccol)

	# V6 Scorestreak Combo & [4/5/6] WMD Killstreak Slots update
	if _streak_lbl != null and economy != null:
		var sinfo := economy.get_next_scorestreak_info()
		var next_cfg := KillstreakCatalog.get_item(String(sinfo["id"]))
		var combo_s := ("  🔥连杀 ×%d" % economy.kill_combo) if economy.kill_combo >= 2 else ""
		_streak_lbl.text = "连杀积分 %d/%d ➔ 免费%s%s" % [int(sinfo["points"]), int(sinfo["target"]), String(next_cfg["short"]), combo_s]
		_streak_bar.value = float(sinfo["pct"]) * 100.0

		var armed_id := killstreak_mgr.armed_ks_id if killstreak_mgr != null else ""
		var wmd_key := "%s|%s:%d|%s:%d|%s:%d" % [
			armed_id,
			economy.get_wmd_slot_id(0), economy.get_wmd_charges(economy.get_wmd_slot_id(0)),
			economy.get_wmd_slot_id(1), economy.get_wmd_charges(economy.get_wmd_slot_id(1)),
			economy.get_wmd_slot_id(2), economy.get_wmd_charges(economy.get_wmd_slot_id(2)),
		]
		if wmd_key != _last_wmd_key:
			_last_wmd_key = wmd_key
			for i in range(mini(3, _wmd_slots_ui.size())):
				var ui_s: Dictionary = _wmd_slots_ui[i]
				var spc: PanelContainer = ui_s["pc"]
				var ico: TextureRect = ui_s["ico"]
				var lbl: Label = ui_s["lbl"]
				var kid := economy.get_wmd_slot_id(i)
				if kid == "":
					ico.visible = false
					lbl.text = "[%d] WMD空" % (i + 4)
					lbl.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
					spc.add_theme_stylebox_override("panel", _sb_slot_empty)
				else:
					var kcfg := KillstreakCatalog.get_item(kid)
					var cnt := economy.get_wmd_charges(kid)
					ico.texture = UIStyle.load_icon(String(kcfg["icon_svg"]))
					ico.visible = true
					var is_arm := (kid == armed_id)
					lbl.text = "[%d] %s ×%d" % [i + 4, String(kcfg["short"]), cnt]
					lbl.add_theme_color_override("font_color", Color.WHITE if is_arm else kcfg["accent"])
					spc.add_theme_stylebox_override("panel", _sb_slot_active if is_arm else _sb_slot_idle)

	if is_instance_valid(wave_director.boss_ref):
		_boss_panel.visible = true
		_boss_name_lbl.text = "⚠ BOSS · %s  (%d / %d)" % [
			wave_director.boss_ref.display_name,
			maxi(0, int(ceil(wave_director.boss_ref.hp))),
			int(ceil(wave_director.boss_ref.max_hp)),
		]
		_boss_bar.max_value = wave_director.boss_ref.max_hp
		_boss_bar.value = wave_director.boss_ref.hp
	else:
		_boss_panel.visible = false

	# Vitals cluster
	if _last_perk_id != economy.perk_id:
		_last_perk_id = economy.perk_id
		_perk_crest.texture = UIStyle.load_icon("res://assets/ui/perks/perk_%s.svg" % economy.perk_id)
		var g_ico := "flask" if economy.perk_id == "demo" else ("turret" if economy.perk_id == "engineer" else ("steps" if economy.perk_id == "strider" else "syringe"))
		_gadget_icon.texture = UIStyle.load_icon("res://assets/ui/icons/ico_%s.svg" % g_ico)
		var perk := PerkCatalog.get_perk(economy.perk_id)
		var p_star := (" ★P%d" % economy.prestige_rank) if economy.prestige_rank > 0 else ""
		_perk_lbl.text = "%s · LV.%d%s" % [String(perk["name"]), economy.perk_level, p_star]
		_perk_lbl.add_theme_color_override("font_color", perk["color"])
		if _class_meter_bar != null:
			_class_meter_bar.add_theme_stylebox_override("fill", UIStyle.make_bar_fill(perk["color"]))

	_hp_bar.max_value = player.max_hp
	_hp_bar.value = player.hp
	_hp_big_lbl.text = "%d" % int(ceil(player.hp))
	_hp_max_lbl.text = "/ %d" % int(ceil(player.max_hp))
	var hp_ratio := player.hp / maxf(1.0, player.max_hp)
	var hp_low_i := 1 if hp_ratio < 0.30 else 0
	if hp_low_i != _last_hp_low:
		_last_hp_low = hp_low_i
		_hp_big_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CRIMSON if hp_low_i == 1 else Color.WHITE)
		_hp_bar.add_theme_stylebox_override("fill", _sb_hp_low if hp_low_i == 1 else _sb_hp_ok)
	_vignette.color.a = clampf(maxf((0.35 - hp_ratio) * 0.80, _dmg_flash), 0.0, 0.44)

	if player.stoic_dot_pool > 0.5:
		_stoic_box.visible = true
		_stoic_bar.max_value = player.max_hp
		_stoic_bar.value = minf(player.max_hp, player.stoic_dot_pool)
		_stoic_lbl.text = "STOIC -%d" % int(round(player.stoic_dot_pool))
	else:
		_stoic_box.visible = false

	# Dedicated V5 Class Meter (Engineer Turrets / Strider Neon Pedometer!)
	if _class_meter_box != null:
		if economy.perk_id == "engineer":
			_class_meter_box.visible = true
			var act_t := player.get_active_turret_count()
			var max_t := maxi(1, player.get_max_turret_count())
			_class_meter_lbl.text = "🗼 炮塔 %d/%d%s" % [act_t, max_t, " · 工事光环✓" if player.near_turret_aura else ""]
			_class_meter_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
			_class_meter_bar.max_value = float(max_t)
			_class_meter_bar.value = float(act_t)
		elif economy.perk_id == "strider":
			_class_meter_box.visible = true
			var spd_bonus := int(round(player.get_stride_speed_dmg_bonus() * 100.0))
			_class_meter_lbl.text = "👟 %d步 (总%d) · %.1fm/s (+%d%%伤)" % [player.stride_steps, player.total_steps_walked, player.current_move_speed, spd_bonus]
			_class_meter_lbl.add_theme_color_override("font_color", Color(1.0, 0.34, 0.74))
			_class_meter_bar.max_value = 300.0
			_class_meter_bar.value = minf(300.0, float(player.stride_steps))
		else:
			_class_meter_box.visible = false

	_armor_bar.max_value = maxf(1.0, economy.max_armor)
	_armor_bar.value = economy.armor
	_armor_big_lbl.text = "%d" % int(round(economy.armor))

	var q_cd := player.get_syringe_cd()
	var q_name := "酒壶" if economy.perk_id == "demo" else ("炮塔" if economy.perk_id == "engineer" else ("打卡" if economy.perk_id == "strider" else "针剂"))
	_syringe_lbl.text = "[Q] %s %s" % [q_name, ("%.1fs" % q_cd) if q_cd > 0.05 else "就绪"]
	_syringe_lbl.add_theme_color_override("font_color", UIStyle.TEXT_DIM if q_cd > 0.05 else UIStyle.ACCENT_GOLD)

	var g_cfg := UtilityCatalog.get_grenade(economy.grenade_type)
	_grenade_lbl.text = "[G] %s %d/%d" % [String(g_cfg["short"]), economy.grenades, economy.max_grenades]
	_grenade_lbl.add_theme_color_override("font_color", g_cfg["color"] if economy.grenades > 0 else UIStyle.TEXT_MUTED)

	if _regen_pill != null:
		_regen_pill.visible = player.is_breathing_regen

	# Diff-guarded Buff Pills (rebuilt ONLY when buff state changes — zero 60Hz widget churn!)
	var od_sec := int(ceil(player.overdrive_timer))
	var dodge := int(round(player.get_current_dodge_chance() * 100.0))
	var in_beacon := (td_manager != null and td_manager.player_in_beacon)
	var buff_key := "%d|%d|%d|%d|%d|%d|%d|%d|%d" % [
		od_sec,
		player.rack_stacks,
		1 if player.inspire_timer > 0.0 else 0,
		dodge,
		1 if player._focus_active else 0,
		1 if player.is_blocking else 0,
		1 if player.near_turret_aura else 0,
		int(ceil(player.stride_surge_timer)),
		1 if in_beacon else 0,
	]
	if buff_key != _last_buff_key:
		_last_buff_key = buff_key
		for c in _buffs_row.get_children():
			c.queue_free()
		if in_beacon:
			_buffs_row.add_child(UIStyle.make_pill("🗼补给光环", UIStyle.ACCENT_MINT, 11))
		if od_sec > 0:
			_buffs_row.add_child(UIStyle.make_pill("⚡狂飙%ds" % od_sec, UIStyle.ACCENT_GOLD, 11))
		if player.stride_surge_timer > 0.0:
			_buffs_row.add_child(UIStyle.make_pill("👟暴走%ds" % int(ceil(player.stride_surge_timer)), Color(1.0, 0.30, 0.72), 11))
		if player.near_turret_aura:
			_buffs_row.add_child(UIStyle.make_pill("🗼工事光环", UIStyle.ACCENT_AMBER, 11))
		if player.is_blocking:
			_buffs_row.add_child(UIStyle.make_pill("🛡格挡", Color(1.0, 0.36, 0.46), 11))
		if player.rack_stacks > 0:
			_buffs_row.add_child(UIStyle.make_pill("叠层×%d" % player.rack_stacks, UIStyle.ACCENT_GOLD, 11))
		if player.inspire_timer > 0.0:
			_buffs_row.add_child(UIStyle.make_pill("INSPIRE", UIStyle.ACCENT_MINT, 11))
		if dodge > 0:
			_buffs_row.add_child(UIStyle.make_pill("闪避%d%%" % dodge, UIStyle.ACCENT_CYAN, 11))
		if player._focus_active:
			_buffs_row.add_child(UIStyle.make_pill("专注+", UIStyle.ACCENT_GOLD, 11))

	# Diff-guarded Weapon Slot Pills (zero per-frame StyleBox allocations!)
	var slot_key := "%s|%s|%s|%s" % [
		player.current_slot,
		String(economy.equipped_slots.get("secondary", "")),
		String(economy.equipped_slots.get("primary", "")),
		String(economy.equipped_slots.get("special", "")),
	]
	if slot_key != _last_slot_key:
		_last_slot_key = slot_key
		var slot_nums := {"secondary": "1", "primary": "2", "special": "3"}
		for slot_key_i in ["secondary", "primary", "special"]:
			var wid: String = String(economy.equipped_slots.get(slot_key_i, ""))
			var active: bool = (player.current_slot == String(slot_key_i))
			var pinfo: Dictionary = _slot_pills[slot_key_i]
			var spc: PanelContainer = pinfo["pc"]
			var sl: Label = pinfo["lbl"]
			var num: String = String(slot_nums[slot_key_i])
			if wid == "":
				sl.text = "[%s] 空栏位" % num
				sl.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
				spc.add_theme_stylebox_override("panel", _sb_slot_empty)
			else:
				sl.text = "[%s] %s" % [num, String(WeaponCatalog.get_weapon(wid)["name"]).left(6)]
				sl.add_theme_color_override("font_color", Color.WHITE if active else UIStyle.TEXT_DIM)
				spc.add_theme_stylebox_override("panel", _sb_slot_active if active else _sb_slot_idle)

	# Active Weapon & Ammo (uses cached _cached_eff!)
	if _cached_eff.is_empty() or _last_wpn_id != player.current_weapon_id:
		_last_wpn_id = player.current_weapon_id
		_cached_eff = player.get_current_eff_stats()
		_wpn_silhouette.texture = UIStyle.load_icon("res://assets/ui/weapons/wpn_icon_%s.svg" % _last_wpn_id)

	var eff := _cached_eff
	_wpn_name_lbl.text = String(eff["name"])
	var tier := String(eff["proficiency_tier"])
	var kit_id := String(eff.get("kit_id", "standard"))
	var kit_suffix := (" · [%s]" % String(eff.get("kit_name", ""))) if kit_id != "standard" else ""
	if tier == "off_perk_signature":
		_wpn_tier_lbl.text = "%s · %s%s" % [String(eff["tier_label"]), String(eff["penalty_note"]), kit_suffix]
		_wpn_tier_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CRIMSON)
	elif tier == "signature":
		_wpn_tier_lbl.text = "%s · 满额性能%s" % [String(eff["tier_label"]), kit_suffix]
		_wpn_tier_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	elif tier == "hybrid":
		_wpn_tier_lbl.text = "%s · 跨职高效适配%s" % [String(eff["tier_label"]), kit_suffix]
		_wpn_tier_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_PURPLE)
	elif tier == "on_perk":
		_wpn_tier_lbl.text = "%s · +10%%伤 / +10%%装填%s" % [String(eff["tier_label"]), kit_suffix]
		_wpn_tier_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
	else:
		_wpn_tier_lbl.text = "通用武器%s" % kit_suffix
		_wpn_tier_lbl.add_theme_color_override("font_color", UIStyle.TEXT_DIM)

	var ammo := player.get_current_ammo()
	if bool(ammo.get("infinite", false)):
		_mag_big_lbl.text = "∞"
		_mag_big_lbl.add_theme_color_override("font_color", Color(1.0, 0.36, 0.46))
		_res_lbl.text = "MELEE"
	else:
		var mag_v := int(ammo["mag"])
		var max_m := maxi(1, int(ammo["max_mag"]))
		_mag_big_lbl.text = "%d" % mag_v
		_mag_big_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_CRIMSON if float(mag_v) / float(max_m) <= 0.25 else UIStyle.ACCENT_AMBER)
		_res_lbl.text = "/ %d" % int(ammo["reserve"])

	var alt_m := String(eff["alt_fire"])
	if alt_m == "heal_dart":
		var dcd := player.get_heal_dart_cd()
		_alt_lbl.text = "[右键] 治疗镖: %s" % (("%.1fs" % dcd) if dcd > 0.05 else "READY")
		_alt_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_MINT)
		_alt_lbl.visible = true
	elif alt_m == "melee_parry":
		_alt_lbl.text = "[右键] 刀刃格挡 (%s)" % ("格挡中!" if player.is_blocking else "-65%%减伤")
		_alt_lbl.add_theme_color_override("font_color", Color(1.0, 0.36, 0.46))
		_alt_lbl.visible = true
	elif alt_m == "turret_link":
		_alt_lbl.text = "[右键] 维修炮塔 / 标记集火"
		_alt_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
		_alt_lbl.visible = true
	elif alt_m == "stride_burst":
		_alt_lbl.text = "[右键] 朋友圈闪光波 (-80步)"
		_alt_lbl.add_theme_color_override("font_color", Color(1.0, 0.34, 0.74))
		_alt_lbl.visible = true
	else:
		_alt_lbl.visible = false

	var r_prog := player.get_reload_progress()
	_reload_bar.visible = r_prog > 0.0
	_reload_bar.value = r_prog * 100.0
	var rel_oc_i := 1 if player.overclock_active else 0
	if rel_oc_i != _last_reload_oc:
		_last_reload_oc = rel_oc_i
		_reload_bar.add_theme_stylebox_override("fill", _sb_reload_oc if rel_oc_i == 1 else _sb_reload_norm)

	_cash_lbl.text = "$%d" % economy.cash
	_cores_lbl.text = "可兑 +%d 核心" % (economy.cash / MetaCatalog.CASH_PER_VAULT_CORE)

	_scope_overlay.visible = player.is_ads and String(eff["id"]) == "rail_sniper"

	var target_spread := 2.0 if player.is_ads else (14.0 if player.is_sprinting else (6.0 + float(eff["spread_deg"]) * 1.4))
	_crosshair_spread = lerpf(_crosshair_spread, target_spread, minf(1.0, delta * 14.0))

func _draw() -> void:
	if _scope_overlay != null and _scope_overlay.visible:
		return
	var c := size * 0.5
	var gap := maxf(3.0, _crosshair_spread)
	var line_len := 8.0
	var col := Color(1.0, 1.0, 1.0, 0.90)
	var shadow := Color(0.0, 0.0, 0.0, 0.65)
	for seg in [
		[c + Vector2(-gap - line_len, 0), c + Vector2(-gap, 0)],
		[c + Vector2(gap, 0), c + Vector2(gap + line_len, 0)],
		[c + Vector2(0, -gap - line_len), c + Vector2(0, -gap)],
		[c + Vector2(0, gap), c + Vector2(0, gap + line_len)],
	]:
		draw_line(seg[0], seg[1], shadow, 4.0)
		draw_line(seg[0], seg[1], col, 2.0)
	draw_circle(c, 2.0, UIStyle.ACCENT_CYAN)

	if killstreak_mgr != null and killstreak_mgr.is_armed():
		var kcfg := KillstreakCatalog.get_item(killstreak_mgr.armed_ks_id)
		var acc: Color = kcfg["accent"]
		draw_arc(c, 22.0, 0.0, TAU, 24, acc, 2.2)
		var fnt := ThemeDB.fallback_font
		var hint_s := "[左键] 确认打击 · [右键] 取消"
		draw_string(fnt, c + Vector2(-92.0, 44.0), hint_s, HORIZONTAL_ALIGNMENT_CENTER, -1, 13, acc)

	if _hitmarker_timer > 0.0:
		var hc := UIStyle.ACCENT_GOLD if _hitmarker_hs else Color.WHITE
		var d1 := 6.0
		var d2 := 15.0 if _hitmarker_hs else 13.0
		var w := 3.0 if _hitmarker_hs else 2.2
		draw_line(c + Vector2(-d2, -d2), c + Vector2(-d1, -d1), hc, w)
		draw_line(c + Vector2(d2, -d2), c + Vector2(d1, -d1), hc, w)
		draw_line(c + Vector2(-d2, d2), c + Vector2(-d1, d1), hc, w)
		draw_line(c + Vector2(d2, d2), c + Vector2(d1, d1), hc, w)
