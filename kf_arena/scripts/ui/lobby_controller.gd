class_name LobbyController
extends Control

## PS3-tier KF2 x Payday 2 Console Lobby Shell:
## Persistent Top Navigation Bar switching between 4 dedicated full-focus screens:
##   0: DEPLOY (Online Co-Op Ready Room + 3D Hangar)
##   1: PERKS  (Class Identity + Signature Comparison + 5-Tier Skill Tree)
##   2: ARMORY (18 Weapons + Live 3D Interactive Turntable + Mod Simulator)
##   3: VAULT  (Permanent Meta Vault Hardware Modules + Class Mastery)

var _active_page: int = 0
var _nav_btns: Array[Button] = []
var _pages: Array[Control] = []
var _cores_lbl: Label = null
var _career_lbl: Label = null
var _fs_btn: Button = null
var _settings_modal: SettingsModal = null

var _deploy_page: LobbyDeployPage = null
var _perks_page: LobbyPerksPage = null
var _armory_page: LobbyArmoryPage = null
var _vault_page: LobbyVaultPage = null

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_build_shell()
	switch_page(0)

func _sm() -> Node:
	return get_node_or_null("/root/SaveManager")

func _build_shell() -> void:
	# Deep metallic slate backdrop
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = UIStyle.BG_DARK
	add_child(bg)

	var root_vb := VBoxContainer.new()
	root_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_vb.add_theme_constant_override("separation", 0)
	add_child(root_vb)

	# === TOP CONSOLE NAVIGATION BAR ===
	var top_bar := PanelContainer.new()
	top_bar.custom_minimum_size = Vector2(0, 68)
	top_bar.add_theme_stylebox_override("panel", UIStyle.make_panel(Color(0.055, 0.078, 0.115, 0.98), Color(0.24, 0.32, 0.44, 0.85), 1, 0, 20, 8))
	root_vb.add_child(top_bar)

	var thb := HBoxContainer.new()
	thb.add_theme_constant_override("separation", 14)
	top_bar.add_child(thb)

	# Game Brand Block
	var brand_vb := VBoxContainer.new()
	brand_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	thb.add_child(brand_vb)
	var b1 := Label.new()
	b1.text = "AETHER FOUNDRY"
	b1.add_theme_font_size_override("font_size", 20)
	b1.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
	brand_vb.add_child(b1)
	var b2 := Label.new()
	b2.text = "CO-OP WAVE SURVIVAL // 失控机核清剿"
	b2.add_theme_font_size_override("font_size", 10)
	b2.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	brand_vb.add_child(b2)

	var sep := VSeparator.new()
	thb.add_child(sep)

	# 4 Dedicated Page Navigation Tabs
	var nav_defs := [
		["DEPLOY  战备大厅", UIStyle.ACCENT_AMBER],
		["PERKS  职业专精", UIStyle.ACCENT_MINT],
		["ARMORY  3D 军械库", UIStyle.ACCENT_CYAN],
		["VAULT  局外成长", UIStyle.ACCENT_GOLD],
	]
	for idx in range(nav_defs.size()):
		var btn := Button.new()
		btn.text = nav_defs[idx][0]
		var i_cap: int = idx
		btn.pressed.connect(func(): switch_page(i_cap))
		thb.add_child(btn)
		_nav_btns.append(btn)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	thb.add_child(sp)

	# Right Telemetry & Display Controls
	var core_hb := HBoxContainer.new()
	core_hb.add_theme_constant_override("separation", 6)
	thb.add_child(core_hb)
	core_hb.add_child(UIStyle.make_icon_rect(UIStyle.load_icon("res://assets/ui/icons/ico_core.svg"), Vector2(24, 24)))
	var stat_vb := VBoxContainer.new()
	stat_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	core_hb.add_child(stat_vb)
	_cores_lbl = Label.new()
	_cores_lbl.add_theme_font_size_override("font_size", 16)
	_cores_lbl.add_theme_color_override("font_color", UIStyle.ACCENT_GOLD)
	stat_vb.add_child(_cores_lbl)
	_career_lbl = Label.new()
	_career_lbl.add_theme_font_size_override("font_size", 10)
	_career_lbl.add_theme_color_override("font_color", UIStyle.TEXT_DIM)
	stat_vb.add_child(_career_lbl)

	var set_btn := Button.new()
	set_btn.text = "⚙ 设置"
	UIStyle.style_button(set_btn, UIStyle.ACCENT_CYAN, 12)
	set_btn.pressed.connect(func():
		if _settings_modal != null:
			_settings_modal.sync_from_save()
			_settings_modal.visible = true
	)
	thb.add_child(set_btn)

	_fs_btn = Button.new()
	_fs_btn.text = "全屏 [F11]"
	UIStyle.style_button(_fs_btn, Color(0.42, 0.52, 0.66), 12)
	_fs_btn.pressed.connect(func():
		var cache := get_node_or_null("/root/AssetCache")
		if cache != null and cache.has_method("toggle_fullscreen"):
			cache.toggle_fullscreen()
	)
	thb.add_child(_fs_btn)

	# === PAGE STACK CONTAINER ===
	var page_host := Control.new()
	page_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_child(page_host)

	_deploy_page = LobbyDeployPage.new()
	_deploy_page.deploy_requested.connect(_launch_arena)
	_deploy_page.open_perks_requested.connect(func(): switch_page(1))
	_deploy_page.open_armory_requested.connect(func(): switch_page(2))
	page_host.add_child(_deploy_page)

	_perks_page = LobbyPerksPage.new()
	_perks_page.perk_changed.connect(_refresh_header)
	page_host.add_child(_perks_page)

	_armory_page = LobbyArmoryPage.new()
	page_host.add_child(_armory_page)

	_vault_page = LobbyVaultPage.new()
	_vault_page.vault_changed.connect(_refresh_header)
	page_host.add_child(_vault_page)

	_pages = [_deploy_page, _perks_page, _armory_page, _vault_page]

	_settings_modal = SettingsModal.new()
	_settings_modal.visible = false
	add_child(_settings_modal)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_Q:
			switch_page((_active_page + _pages.size() - 1) % _pages.size())
		elif event.keycode == KEY_E:
			switch_page((_active_page + 1) % _pages.size())

func switch_page(idx: int) -> void:
	_active_page = clampi(idx, 0, _pages.size() - 1)
	var accents := [UIStyle.ACCENT_AMBER, UIStyle.ACCENT_MINT, UIStyle.ACCENT_CYAN, UIStyle.ACCENT_GOLD]
	for i in range(_pages.size()):
		_pages[i].visible = (i == _active_page)
		UIStyle.style_nav_tab(_nav_btns[i], i == _active_page, accents[i])
	_refresh_header()
	match _active_page:
		0: _deploy_page.refresh()
		1: _perks_page.refresh()
		2: _armory_page.refresh()
		3: _vault_page.refresh()

func _refresh_header() -> void:
	var sm := _sm()
	var cores: int = int(sm.vault_cores) if sm != null else 4
	_cores_lbl.text = "%d 核心" % cores
	if sm != null:
		_career_lbl.text = "%d 场 · %d 击杀 · 最高 W%d" % [int(sm.total_runs), int(sm.total_kills), int(sm.best_wave)]

func _launch_arena() -> void:
	var cache := get_node_or_null("/root/AssetCache")
	if cache != null and cache.has_method("get_packed"):
		var packed: PackedScene = cache.get_packed("res://scenes/arena.tscn")
		if packed != null:
			get_tree().change_scene_to_packed(packed)
			return
	get_tree().change_scene_to_file("res://scenes/arena.tscn")
