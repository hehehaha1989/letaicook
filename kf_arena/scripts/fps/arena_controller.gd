class_name ArenaController
extends Node3D

## Orchestrates the entire 3D FPS match: ArenaBuilder, Player, WaveDirector, Economy,
## Pickups, FPSHUD, TraderUI, RunSummaryUI, Pause Overlay, and mouse capture state.

var builder: ArenaBuilder = null
var player: PlayerController = null
var wave_director: WaveDirector = null
var economy: EconomyManager = null
var killstreak_mgr: KillstreakManager = null
var td_manager: TowerDefenseManager = null
var sfx: SfxSynth = null
var enemies_root: Node3D = null
var effects_root: Node3D = null

var ui_layer: CanvasLayer = null
var hud: FPSHUD = null
var trader_ui: TraderUI = null
var tower_ui: TowerCommandUI = null
var summary_ui: RunSummaryUI = null
var pause_panel: Control = null
var settings_modal: SettingsModal = null

var is_td_mode: bool = false
var _run_finished: bool = false
var _start_perk_xp: int = 0
var _start_perk_lv: int = 1
var _perk_id: String = "medic"

func _sm() -> Node:
	return get_node_or_null("/root/SaveManager")

func _ready() -> void:
	# ArenaController & UI run ALWAYS so Pause / Settings / Trader truly freeze combat via get_tree().paused!
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = false
	var sm := _sm()
	_perk_id = sm.selected_perk if sm != null else "medic"
	var mode_str := String(sm.selected_mode) if sm != null else "standard_5w"
	is_td_mode = mode_str in ["aegis_td", "aegis_td_endless"]
	var map_id := String(sm.selected_map) if (sm != null and sm.get("selected_map") != null) else "foundry_atrium"
	if is_td_mode:
		map_id = "aegis_conduit"
	var diff := String(sm.selected_difficulty) if sm != null else "standard"
	var is_endless := mode_str in ["endless", "aegis_td_endless"]
	var perk_lv: int = sm.get_perk_level(_perk_id) if sm != null else 1
	var perk_prestige: int = sm.get_perk_prestige(_perk_id) if sm != null else 0
	var talents: Array = sm.get_selected_talents_array(_perk_id) if sm != null else []
	var meta_bonuses: Dictionary = sm.get_meta_bonuses(_perk_id) if sm != null else {}
	_start_perk_xp = sm.get_perk_xp(_perk_id) if sm != null else 0
	_start_perk_lv = perk_lv

	var cache := get_node_or_null("/root/AssetCache")
	if cache != null and cache.get("sfx") != null:
		sfx = cache.sfx
	else:
		sfx = SfxSynth.new()
		add_child(sfx)

	economy = EconomyManager.new()
	economy.init_match(_perk_id, perk_lv, talents, meta_bonuses, perk_prestige)
	if is_td_mode:
		economy.enable_td_starter_budget()

	builder = ArenaBuilder.new()
	builder.name = "ArenaBuilder"
	builder.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(builder)
	builder.build_arena(map_id)

	enemies_root = Node3D.new()
	enemies_root.name = "Enemies"
	enemies_root.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(enemies_root)

	effects_root = Node3D.new()
	effects_root.name = "WorldEffects"
	effects_root.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(effects_root)

	player = PlayerController.new()
	player.name = "Player"
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(player)
	player.global_position = builder.player_spawn
	player.setup_player(economy, sfx, effects_root)
	player.player_died.connect(_on_player_died)
	player.interact_requested.connect(_on_interact_pressed)
	player.trader_quick_requested.connect(toggle_trader)
	player.pause_requested.connect(_on_pause_pressed)

	# Cross-Mode Tactical Support / WMD Killstreak Manager (Available in ALL modes!)
	killstreak_mgr = KillstreakManager.new()
	killstreak_mgr.name = "KillstreakManager"
	killstreak_mgr.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(killstreak_mgr)
	killstreak_mgr.setup(player, economy, effects_root, sfx)
	player.killstreak_mgr = killstreak_mgr

	# Aegis TD Mode Manager (14 Build Pads + Aegis Fusion Core + Overhead Command View!)
	if is_td_mode:
		td_manager = TowerDefenseManager.new()
		td_manager.name = "TowerDefenseManager"
		td_manager.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(td_manager)
		td_manager.setup(builder, player, economy, effects_root, sfx)
		player.td_manager = td_manager
		td_manager.core_destroyed.connect(_on_core_destroyed)

	wave_director = WaveDirector.new()
	wave_director.name = "WaveDirector"
	wave_director.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(wave_director)
	wave_director.setup(builder, enemies_root, player, economy, diff, is_endless, is_td_mode, td_manager)
	player.overclock_trigger_requested.connect(wave_director.try_manual_overclock)
	player.stride_oc_requested.connect(func(amt: float):
		if wave_director != null and not wave_director.oc_active:
			wave_director.oc_gauge = minf(100.0, wave_director.oc_gauge + amt)
			wave_director.overclock_changed.emit(false, wave_director.oc_gauge, 0.0)
	)
	wave_director.match_victory.connect(_on_match_victory)
	wave_director.wave_cleared.connect(_on_wave_cleared)

	_build_ui()
	_set_mouse_captured(true)

func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.name = "UILayer"
	ui_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui_layer)

	hud = FPSHUD.new()
	hud.name = "FPSHUD"
	ui_layer.add_child(hud)
	hud.bind(player, wave_director, economy, builder, killstreak_mgr, td_manager)

	if is_td_mode and td_manager != null:
		tower_ui = TowerCommandUI.new()
		tower_ui.name = "TowerCommandUI"
		tower_ui.visible = false
		ui_layer.add_child(tower_ui)
		tower_ui.bind(td_manager, economy, wave_director)
		tower_ui.closed.connect(_on_tower_ui_closed)
		tower_ui.exit_tactical_requested.connect(func(): set_tactical_overhead(false))
		tower_ui.open_trader_requested.connect(open_trader)
		tower_ui.next_wave_requested.connect(func():
			if wave_director != null:
				wave_director.skip_intermission()
			set_tactical_overhead(false)
		)
		td_manager.td_banner.connect(hud.push_banner)
		hud.push_banner("🛡 圣盾防线布防就绪 · [Tab]俯瞰建塔 · 准备好后按 [Enter] 发起第 1 波!", UIStyle.ACCENT_CYAN)

	if killstreak_mgr != null:
		killstreak_mgr.support_banner.connect(hud.push_banner)

	trader_ui = TraderUI.new()
	trader_ui.name = "TraderUI"
	trader_ui.visible = false
	ui_layer.add_child(trader_ui)
	trader_ui.bind(economy, player, wave_director)
	trader_ui.closed.connect(_on_modal_closed)

	summary_ui = RunSummaryUI.new()
	summary_ui.name = "RunSummaryUI"
	summary_ui.visible = false
	ui_layer.add_child(summary_ui)
	summary_ui.return_lobby_requested.connect(_return_to_lobby)
	summary_ui.redeploy_requested.connect(_redeploy)

	pause_panel = _build_pause_panel()
	pause_panel.visible = false
	ui_layer.add_child(pause_panel)

	settings_modal = SettingsModal.new()
	settings_modal.visible = false
	settings_modal.closed.connect(func(): pause_panel.visible = true)
	ui_layer.add_child(settings_modal)

func _build_pause_panel() -> Control:
	var wrap := CenterContainer.new()
	wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(400, 300)
	pc.add_theme_stylebox_override("panel", UIStyle.make_accent_card(UIStyle.ACCENT_AMBER, Color(0.06, 0.09, 0.14, 0.97), 5, 22, 18))
	wrap.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	pc.add_child(vb)

	var title := Label.new()
	title.text = "PAUSED // 战术暂停"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", UIStyle.ACCENT_AMBER)
	vb.add_child(title)

	var b_resume := Button.new()
	b_resume.text = "▶ 继续战斗 [Esc]"
	UIStyle.style_cta_button(b_resume, UIStyle.ACCENT_CYAN, 15)
	b_resume.pressed.connect(func(): pause_panel.visible = false; _set_combat_paused(false))
	vb.add_child(b_resume)

	var b_trader := Button.new()
	b_trader.text = "军火商 / 改枪 / 兑换 [B]"
	UIStyle.style_button(b_trader, UIStyle.ACCENT_AMBER, 14)
	b_trader.pressed.connect(func(): pause_panel.visible = false; open_trader())
	vb.add_child(b_trader)

	var b_set := Button.new()
	b_set.text = "⚙ 灵敏度 / FOV / 音量设置"
	UIStyle.style_button(b_set, UIStyle.ACCENT_CYAN, 14)
	b_set.pressed.connect(func():
		pause_panel.visible = false
		settings_modal.sync_from_save()
		settings_modal.visible = true
	)
	vb.add_child(b_set)

	var b_fs := Button.new()
	b_fs.text = "切换全屏 / 窗口 [F11]"
	UIStyle.style_button(b_fs, Color(0.45, 0.55, 0.70), 14)
	b_fs.pressed.connect(func():
		var c := get_node_or_null("/root/AssetCache")
		if c != null and c.has_method("toggle_fullscreen"):
			c.toggle_fullscreen()
	)
	vb.add_child(b_fs)

	var b_extract := Button.new()
	b_extract.text = "战术撤离并 1000:1 结算核心"
	UIStyle.style_button(b_extract, UIStyle.ACCENT_MINT, 14)
	b_extract.pressed.connect(func(): pause_panel.visible = false; _finish_run("EXTRACTED"))
	vb.add_child(b_extract)

	var b_lobby := Button.new()
	b_lobby.text = "直接返回大厅"
	UIStyle.style_button(b_lobby, UIStyle.ACCENT_CRIMSON, 14)
	b_lobby.pressed.connect(_return_to_lobby)
	vb.add_child(b_lobby)
	return wrap

func _process(delta: float) -> void:
	if _run_finished or builder == null or player == null:
		return
	# Check Jump Pad triggers
	for jp in builder.jump_pad_nodes:
		var jcd: float = float(jp.get("cd", 0.0))
		if jcd > 0.0:
			jp["cd"] = maxf(0.0, jcd - delta)
			continue
		var jpos: Vector3 = jp["pos"] as Vector3
		if Vector2(player.global_position.x - jpos.x, player.global_position.z - jpos.z).length() <= 1.55 and absf(player.global_position.y - jpos.y) <= 1.25:
			jp["cd"] = 1.2
			player.launch_by_pad(jp["vel"] as Vector3)

	# Check pickup proximity
	for pad in builder.pickup_nodes:
		if not bool(pad["active"]):
			continue
		if player.global_position.distance_to(pad["pos"] as Vector3) <= 1.85:
			pad["active"] = false
			if is_instance_valid(pad["node"]):
				(pad["node"] as Node3D).visible = false
			if String(pad["type"]) == "ammo":
				player.grant_ammo_pickup()
			else:
				player.grant_medkit_pickup()

	# Check Trader / TD Pad Prompt
	var near_trader := player.global_position.distance_to(builder.trader_pos) <= builder.trader_radius
	if hud != null:
		if is_td_mode and td_manager != null and td_manager.hovered_pad_id != "" and not td_manager.tactical_view_active:
			var pinfo: Dictionary = td_manager.pads[td_manager.hovered_pad_id]
			var tw: DefenseTower = pinfo["tower"]
			if is_instance_valid(tw):
				hud.set_prompt("[F] 管理 [%s] %s Lv.%d  ·  [Tab] 俯瞰指挥" % [td_manager.hovered_pad_id, String(tw.stats["name"]), tw.level])
			else:
				hud.set_prompt("[F] 在基座 [%s · %s] 建造防御塔  ·  [Tab] 俯瞰全图" % [td_manager.hovered_pad_id, String(pinfo["label"])])
		elif near_trader:
			hud.set_prompt("[E] 访问军火商终端 / 购买战略 WMD 大杀器 / 改枪")
		elif wave_director.state == WaveDirector.State.TRADER_INTERMISSION or (is_td_mode and wave_director.state == WaveDirector.State.PREP):
			if is_td_mode:
				hud.set_prompt("布防整备：[Tab] 俯瞰建塔 · [F] 瞄准基座快建 · [B] 军火商/WMD · [Enter] 立即出兵")
			else:
				hud.set_prompt("波间整备：按 [B] 随时打开军火商/WMD · [Enter] 立即开始下一波")
		else:
			hud.set_prompt("")

func _unhandled_input(event: InputEvent) -> void:
	if _run_finished:
		return
	# Handle Esc / B / F / Tab at ArenaController (PROCESS_MODE_ALWAYS)
	if event.is_action_pressed("pause"):
		_on_pause_pressed()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("trader_quick"):
		toggle_trader()
		get_viewport().set_input_as_handled()
		return
	if is_td_mode and event.is_action_pressed("tactical_view"):
		if not pause_panel.visible and not trader_ui.visible:
			set_tactical_overhead(not td_manager.tactical_view_active)
			get_viewport().set_input_as_handled()
			return
	if is_td_mode and event.is_action_pressed("tower_interact"):
		if not pause_panel.visible and not trader_ui.visible:
			_toggle_field_tower_menu()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ENTER:
		if not get_tree().paused and not trader_ui.visible:
			if wave_director.state == WaveDirector.State.TRADER_INTERMISSION or (is_td_mode and wave_director.state == WaveDirector.State.PREP):
				wave_director.skip_intermission()
				if is_td_mode and td_manager != null and td_manager.tactical_view_active:
					set_tactical_overhead(false)

func _toggle_field_tower_menu() -> void:
	if td_manager == null or tower_ui == null:
		return
	if td_manager.tactical_view_active:
		set_tactical_overhead(false)
		return
	if tower_ui.visible:
		tower_ui.close_all()
		_on_tower_ui_closed()
		return
	var target_pad := td_manager.hovered_pad_id
	if target_pad == "":
		# Fallback to nearest pad within 14m so player never struggles to aim precisely!
		var best_d := 14.0
		for pid in td_manager.pad_order:
			var d := player.global_position.distance_to(td_manager.pads[pid]["pos"] as Vector3)
			if d < best_d:
				best_d = d
				target_pad = pid
	if target_pad == "":
		hud.push_banner("请将准星对准发光基座 (24m内) 按 [F]，或按 [Tab] 俯瞰全图建塔!", UIStyle.ACCENT_CYAN)
		return
	tower_ui.open_for_pad(target_pad, false)
	_set_combat_paused(true)

func set_tactical_overhead(enabled: bool) -> void:
	if td_manager == null or tower_ui == null:
		return
	if enabled:
		if killstreak_mgr != null:
			killstreak_mgr.cancel_arm()
		get_tree().paused = false
		td_manager.set_tactical_view(true)
		tower_ui.set_overhead_only()
		if hud != null:
			hud.visible = false
		_set_mouse_captured(false)
		# Heroic 0.25x tactical slow-motion during active combat wave!
		if wave_director != null and wave_director.state == WaveDirector.State.COMBAT:
			Engine.time_scale = 0.25
	else:
		td_manager.set_tactical_view(false)
		tower_ui.close_all()
		if hud != null:
			hud.visible = not _run_finished
		if not wave_director.oc_active:
			Engine.time_scale = 1.0
		_set_combat_paused(false)

func _on_tower_ui_closed() -> void:
	if not _run_finished and not pause_panel.visible and (td_manager == null or not td_manager.tactical_view_active):
		_set_combat_paused(false)

func _on_core_destroyed() -> void:
	_finish_run("DEFEAT")

func _on_interact_pressed() -> void:
	if _run_finished or get_tree().paused:
		return
	if player.global_position.distance_to(builder.trader_pos) <= builder.trader_radius:
		open_trader()

func toggle_trader() -> void:
	if _run_finished:
		return
	if trader_ui.visible:
		trader_ui.visible = false
		_on_modal_closed()
	else:
		open_trader()

func open_trader() -> void:
	if is_td_mode and td_manager != null and td_manager.tactical_view_active:
		set_tactical_overhead(false)
	if tower_ui != null:
		tower_ui.close_all()
	pause_panel.visible = false
	if settings_modal != null:
		settings_modal.visible = false
	if hud != null:
		hud.visible = false
	trader_ui.refresh_all()
	trader_ui.visible = true
	_set_combat_paused(true)

func _on_pause_pressed() -> void:
	if _run_finished:
		return
	if settings_modal != null and settings_modal.visible:
		settings_modal.visible = false
		pause_panel.visible = true
		return
	if is_td_mode and td_manager != null and td_manager.tactical_view_active:
		set_tactical_overhead(false)
		return
	if tower_ui != null and tower_ui.visible:
		tower_ui.close_all()
		_on_tower_ui_closed()
		return
	if trader_ui.visible:
		trader_ui.visible = false
		_on_modal_closed()
		return
	var opening := not pause_panel.visible
	pause_panel.visible = opening
	_set_combat_paused(opening)

func _on_modal_closed() -> void:
	if hud != null:
		hud.visible = not _run_finished
	if not _run_finished and not pause_panel.visible:
		_set_combat_paused(false)

func _set_combat_paused(paused: bool) -> void:
	get_tree().paused = paused
	_set_mouse_captured(not paused)

func _exit_tree() -> void:
	if get_tree() != null:
		get_tree().paused = false
	Engine.time_scale = 1.0

func _set_mouse_captured(captured: bool) -> void:
	if player != null:
		player.input_enabled = captured
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE

func _on_wave_cleared(w: int, bonus: int) -> void:
	if hud != null:
		hud.push_banner("WAVE %d CLEARED! +$%d" % [w, bonus], UIStyle.ACCENT_MINT)

func _on_player_died() -> void:
	_finish_run("DEFEAT")

func _on_match_victory(_waves_cleared: int) -> void:
	_finish_run("VICTORY")

func _finish_run(outcome: String) -> void:
	if _run_finished:
		return
	_run_finished = true
	wave_director.stop_overclock()
	Engine.time_scale = 1.0
	trader_ui.visible = false
	pause_panel.visible = false
	_set_mouse_captured(false)

	var sm := _sm()
	var waves_cleared := wave_director.current_wave if outcome == "VICTORY" else maxi(0, wave_director.current_wave - 1)
	var ex_meta_lv := int(sm.get_meta_bonuses(_perk_id).get("exchange_meta_lv", 0)) if sm != null else 0
	var ex_info := economy.convert_cash_to_cores(economy.cash, ex_meta_lv)
	var midas_extra := 0
	if PerkCatalog.has_talent(economy.selected_talents, "fl_midas") and int(ex_info["total_cores"]) > 0:
		midas_extra = maxi(1, int(round(float(ex_info["total_cores"]) * 0.15)))
		ex_info["bonus_cores"] = int(ex_info["bonus_cores"]) + midas_extra
		ex_info["total_cores"] = int(ex_info["total_cores"]) + midas_extra
		economy.converted_cores_this_run += midas_extra
	if sm != null:
		if int(ex_info["total_cores"]) > 0:
			sm.add_vault_cores(int(ex_info["total_cores"]))
		sm.record_run_stats(waves_cleared, wave_director.enemies_killed_total)

	var xp_gained: int = (int(sm.get_perk_xp(_perk_id)) - _start_perk_xp) if sm != null else 0
	var new_lv: int = int(sm.get_perk_level(_perk_id)) if sm != null else _start_perk_lv

	summary_ui.show_summary({
		"outcome": outcome,
		"perk_id": _perk_id,
		"waves_cleared": waves_cleared,
		"kills": wave_director.enemies_killed_total,
		"headshots": player.headshots_landed,
		"damage_dealt": int(round(player.damage_dealt)),
		"xp_gained": maxi(0, xp_gained),
		"old_lv": _start_perk_lv,
		"new_lv": new_lv,
		"converted_cores_auto": int(ex_info["total_cores"]),
		"converted_cores_total": economy.converted_cores_this_run,
		"spent_cash": int(ex_info["spent_cash"]),
		"bonus_cores": int(ex_info["bonus_cores"]),
		"remaining_cash": economy.cash,
	})

func _return_to_lobby() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/lobby.tscn")

func _redeploy() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file("res://scenes/arena.tscn")
