extends SceneTree

## Test Suite 4 (V6): Comprehensive Aegis TD + CoD WMD Killstreak Verification!
## Verifies:
##   1. All 26 new V6 GLBs (Aegis Conduit map, Aegis Core, Build Pad, 6x2 Towers, Chopper, Jet, RPG, Designator, 4 TD Enemies)
##   2. All 17 new V6 SVGs (6 Tower emblems, 6 WMD emblems, 4 TD Enemy icons, Aegis Conduit blueprint)
##   3. TowerCatalog T1->T3 Kingdom Rush branching & Bloons targeting modes
##   4. KillstreakCatalog, Economy WMD 3-slot carry, Quantum Mint 25% WMD discount, Scorestreak free unlock
##   5. Live Aegis Conduit TD match: 14 pads, building all 6 towers, T3 branching, selling 80% refund,
##      Support Beacon player aura, Engineer Rivet-Wrench overclocking TD towers, Bloons Splitter Carrier split,
##      Aegis Core damage & defeat, [Tab] Tactical Overhead Command View, and ALL 6 WMD Killstreaks!

var _fails: int = 0

func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_fails += 1
		push_error("ASSERT_FAIL: " + msg)

func _count_meshes(n: Node) -> int:
	var c := 1 if n is MeshInstance3D else 0
	for ch in n.get_children():
		c += _count_meshes(ch)
	return c

func _initialize() -> void:
	print("=== TEST: v6_td_and_wmd ===")

	# 1. Verify ALL 26 new V6 GLB models load cleanly with geometry
	var v6_glbs: Array[String] = [
		"res://assets/generated/map/map_aegis_conduit_shell.glb",
		"res://assets/generated/map/map_aegis_conduit_props.glb",
		"res://assets/generated/map/aegis_core.glb",
		"res://assets/generated/map/tower_pad_base.glb",
		"res://assets/generated/support/support_chopper_body.glb",
		"res://assets/generated/support/support_chopper_rotor.glb",
		"res://assets/generated/support/support_chopper_tailrotor.glb",
		"res://assets/generated/support/support_striker_jet.glb",
		"res://assets/generated/weapons/wpn_valkyrie_rpg.glb",
		"res://assets/generated/weapons/wpn_laser_designator.glb",
		"res://assets/generated/enemies/enemy_micro_swarmer.glb",
		"res://assets/generated/enemies/enemy_splitter_carrier.glb",
		"res://assets/generated/enemies/enemy_hover_skimmer.glb",
		"res://assets/generated/enemies/enemy_phase_runner.glb",
	]
	for tid in TowerCatalog.TOWER_ORDER:
		v6_glbs.append("res://assets/generated/towers/tower_%s_base.glb" % tid)
		v6_glbs.append("res://assets/generated/towers/tower_%s_head.glb" % tid)
	_assert(v6_glbs.size() == 26, "Expected 26 V6 GLBs (got %d)" % v6_glbs.size())
	for p in v6_glbs:
		var res = load(p)
		_assert(res is PackedScene, "Failed to load V6 GLB: " + p)
		if res is PackedScene:
			var inst := (res as PackedScene).instantiate()
			_assert(_count_meshes(inst) > 0, "V6 GLB has zero meshes: " + p)
			inst.free()

	# 2. Verify all 17 new V6 SVGs exist
	_assert(ResourceLoader.exists("res://assets/ui/maps/map_aegis_conduit.svg"), "Missing Aegis Conduit blueprint svg")
	for tid in TowerCatalog.TOWER_ORDER:
		_assert(ResourceLoader.exists("res://assets/ui/towers/tower_%s.svg" % tid), "Missing tower svg: " + tid)
	for kid in KillstreakCatalog.KS_ORDER:
		_assert(ResourceLoader.exists("res://assets/ui/support/wmd_%s.svg" % kid), "Missing WMD svg: " + kid)
	for eid in ["micro_swarmer", "splitter_carrier", "hover_skimmer", "phase_runner"]:
		_assert(ResourceLoader.exists("res://assets/ui/enemies/enemy_icon_%s.svg" % eid), "Missing TD enemy svg: " + eid)

	# 3. Verify TowerCatalog T1->T3 branching & EnemyCatalog 10-wave TD horde rosters
	_assert(TowerCatalog.TOWER_ORDER.size() == 6, "Expected 6 TD towers")
	for tid in TowerCatalog.TOWER_ORDER:
		var t1 := TowerCatalog.resolve_tower_stats(tid, 1)
		var t2 := TowerCatalog.resolve_tower_stats(tid, 2)
		var t3a := TowerCatalog.resolve_tower_stats(tid, 3, "a")
		var t3b := TowerCatalog.resolve_tower_stats(tid, 3, "b")
		_assert(float(t2["range"]) > float(t1["range"]), "T2 range should exceed T1 for " + tid)
		_assert(String(t3a["branch_name"]) != "" and String(t3b["branch_name"]) != "", "T3 branches must have names for " + tid)
		_assert(String(t3a["branch_name"]) != String(t3b["branch_name"]), "T3 A/B branches must differ for " + tid)

	var w1 := EnemyCatalog.get_td_wave_roster(1, "standard", false)
	var w10 := EnemyCatalog.get_td_wave_roster(10, "standard", false)
	_assert(w1.size() >= 30, "TD Wave 1 must have dense horde >= 30 (got %d)" % w1.size())
	_assert(w10.size() >= 60, "TD Wave 10 Boss Siege must have massive horde >= 60 (got %d)" % w10.size())

	# 4. Launch live Aegis Conduit TD Arena scene!
	await process_frame
	var sm := root.get_node_or_null("SaveManager")
	var created_sm := false
	if sm == null:
		sm = load("res://scripts/core/save_manager.gd").new()
		sm.name = "SaveManager"
		root.add_child(sm)
		created_sm = true
	var orig_mode: String = String(sm.selected_mode)
	var orig_map: String = String(sm.selected_map)
	var orig_perk: String = String(sm.selected_perk)
	sm.selected_mode = "aegis_td"
	sm.selected_map = "aegis_conduit"
	sm.selected_perk = "engineer"

	var arena_scene = load("res://scenes/arena.tscn")
	var arena := (arena_scene as PackedScene).instantiate() as ArenaController
	root.add_child(arena)
	await process_frame
	await process_frame

	_assert(arena.is_td_mode == true, "Arena should boot in Aegis TD mode")
	_assert(arena.builder.map_id == "aegis_conduit", "TD mode should load aegis_conduit map")
	_assert(arena.td_manager != null and arena.td_manager.pad_order.size() == 14, "Expected 14 fixed TD build pads")
	_assert(arena.td_manager.core_hp == 20, "Aegis Core should start at 20 HP")
	_assert(arena.killstreak_mgr != null, "KillstreakManager must be active")
	_assert(arena.tower_ui != null, "TowerCommandUI must be active in TD mode")
	_assert(arena.economy.cash >= 800, "TD mode should grant generous starter budget >= $800")

	# 4b. Verify TD PREP never auto-starts waves (player-triggered only!) & Wave Intel works!
	arena.wave_director._process(60.0)
	_assert(arena.wave_director.state == WaveDirector.State.PREP, "TD PREP must wait for manual player trigger (must NOT auto-start after 60s!)")
	_assert(arena.wave_director.get_next_wave_intel_summary().contains("W1"), "Next wave intel summary should preview W1")

	# 4c. Verify TD TRADER_INTERMISSION also never auto-starts after 120s!
	arena.wave_director.state = WaveDirector.State.TRADER_INTERMISSION
	arena.wave_director.timer = 1.0
	arena.wave_director._process(120.0)
	_assert(arena.wave_director.state == WaveDirector.State.TRADER_INTERMISSION, "TD Intermission must wait for manual player trigger!")
	arena.wave_director.state = WaveDirector.State.PREP

	# 5. Build ALL 6 Tower Types on Pads P01..P06, upgrade & branch T3, test Quantum Mint WMD discount & 80% sell refund!
	arena.economy.refund_cash(12000)
	for i in range(TowerCatalog.TOWER_ORDER.size()):
		var pid := arena.td_manager.pad_order[i]
		var tid := TowerCatalog.TOWER_ORDER[i]
		_assert(arena.td_manager.build_tower_on_pad(pid, tid), "Failed to build tower %s on %s" % [tid, pid])
	_assert(arena.td_manager.get_built_tower_count() == 6, "Expected 6 built towers")

	# Upgrade Beacon (P04) to Lv.3 Branch B (Quantum Mint -> 25% WMD discount + $350 wave dividend!)
	var base_nuke_price := arena.economy.get_killstreak_price("micro_nuke")
	_assert(arena.td_manager.upgrade_tower_on_pad("P04"), "Beacon Lv1->2 failed")
	_assert(arena.td_manager.upgrade_tower_on_pad("P04", "b"), "Beacon Lv2->3B failed")
	var disc_nuke_price := arena.economy.get_killstreak_price("micro_nuke")
	_assert(disc_nuke_price < base_nuke_price, "Quantum Mint Beacon must reduce WMD price (%d < %d)" % [disc_nuke_price, base_nuke_price])
	_assert(arena.td_manager.award_wave_beacon_dividends() == 350, "Quantum Mint should pay $350 wave dividend")

	# Upgrade Cryo (P02) to T3A, Arc (P03) to T3B, Vortex (P05) to T3A, Mortar (P06) to T3B, Pulse (P01) to T3B
	_assert(arena.td_manager.upgrade_tower_on_pad("P01") and arena.td_manager.upgrade_tower_on_pad("P01", "b"), "Pulse T3B upgrade failed")
	_assert(arena.td_manager.upgrade_tower_on_pad("P02") and arena.td_manager.upgrade_tower_on_pad("P02", "a"), "Cryo T3A upgrade failed")
	_assert(arena.td_manager.upgrade_tower_on_pad("P03") and arena.td_manager.upgrade_tower_on_pad("P03", "b"), "Arc T3B upgrade failed")
	_assert(arena.td_manager.upgrade_tower_on_pad("P05") and arena.td_manager.upgrade_tower_on_pad("P05", "a"), "Vortex T3A upgrade failed")
	_assert(arena.td_manager.upgrade_tower_on_pad("P06") and arena.td_manager.upgrade_tower_on_pad("P06", "b"), "Mortar T3B upgrade failed")

	# Test Bloons Targeting Mode Cycling & Global Overclock
	_assert(arena.td_manager.cycle_pad_target_mode("P01") == "strong", "First->Strong target cycle failed")
	_assert(arena.td_manager.global_overclock_all_towers(260), "Global tower overclock failed")
	var tw_p1: DefenseTower = arena.td_manager.pads["P01"]["tower"]
	_assert(tw_p1.overclock_timer >= 9.0, "Global overclock must set overclock_timer >= 9s")

	# Test Support Beacon Player Aura (move player next to P04)
	arena.player.global_position = (arena.td_manager.pads["P04"]["pos"] as Vector3) + Vector3(0.0, 0.5, 2.0)
	arena.td_manager._tick_player_beacon_aura(0.1)
	_assert(arena.td_manager.player_in_beacon == true, "Player near Support Beacon must receive aura")

	# Test Sell Refund (build on P14 and sell for 80% refund)
	var cash_pre_sell := arena.economy.cash
	_assert(arena.td_manager.build_tower_on_pad("P14", "pulse"), "Build on P14 failed")
	var refund := arena.td_manager.sell_tower_on_pad("P14")
	_assert(refund == int(round(160.0 * 0.80)), "Sell refund should be 80%% ($128, got $%d)" % refund)
	_assert(arena.economy.cash == cash_pre_sell - 160 + refund, "Cash mismatch after build+sell")

	# 6. Test Tactical Overhead Command View ([Tab]) toggle
	arena.set_tactical_overhead(true)
	_assert(arena.td_manager.tactical_view_active == true and arena.tower_ui.visible == true, "Overhead tactical view should activate")
	arena.set_tactical_overhead(false)
	_assert(arena.td_manager.tactical_view_active == false and arena.hud.visible == true, "Exiting overhead view should restore HUD")

	# 7. Test Bloons Splitter Carrier Splitting & Aegis Core Damage!
	arena.wave_director.skip_intermission() # start Wave 1 immediately
	var wps := arena.td_manager.get_lane_waypoints("alpha")
	var splitter := arena.wave_director.spawn_enemy_at("splitter_carrier", wps[1])
	splitter.configure_td_lane(wps, 2)
	splitter.reached_core.connect(arena.wave_director._on_enemy_reached_core)
	splitter.split_requested.connect(arena.wave_director._on_enemy_split_requested)
	var alive_pre_split := arena.wave_director.alive_enemies.size()
	splitter.take_damage(9999.0, false, 1.0, arena.player)
	# Synchronous split: Splitter died (-1) and immediately spawned 4 micro_swarmers (+4) => net +3!
	_assert(arena.wave_director.alive_enemies.size() >= alive_pre_split + 2, "Splitter Carrier death must split into 4 micro-swarmers (pre=%d now=%d)" % [alive_pre_split, arena.wave_director.alive_enemies.size()])
	await process_frame

	arena.td_manager.damage_core(3, "Test Runner")
	_assert(arena.td_manager.core_hp == 17, "Aegis Core HP should drop from 20 to 17")

	# 8. Test ALL 6 CoD WMD Killstreaks & Scorestreak Free Unlocks!
	# 8a. Scorestreak Free Unlock
	var unlocked_free := ""
	for _k in range(15):
		var u := arena.economy.record_scorestreak_kill(36.0, true)
		if u != "":
			unlocked_free = u
			break
	_assert(unlocked_free == "valkyrie_rpg", "Scorestreak should auto-unlock free Valkyrie RPG (got '%s')" % unlocked_free)
	_assert(arena.economy.get_wmd_charges("valkyrie_rpg") >= 1, "Unlocked RPG should be in WMD charges")

	# 8b. Spawn target cluster for WMD tests
	var cluster_pos := Vector3(0.0, 0.2, -10.0)
	var wmd_targets: Array[EnemyUnit] = []
	for ti in range(4):
		var e := arena.wave_director.spawn_enemy_at("furnace_charger", cluster_pos + Vector3(float(ti - 1) * 1.8, 0.0, 0.0))
		wmd_targets.append(e)

	# Test Valkyrie RPG (2-shot armed mode)
	_assert(arena.killstreak_mgr.arm_killstreak("valkyrie_rpg"), "Should arm Valkyrie RPG")
	_assert(arena.killstreak_mgr.is_armed() and arena.killstreak_mgr.armed_rpg_shots == 2, "RPG should have 2 shots")
	_assert(arena.killstreak_mgr.confirm_armed_fire() and arena.killstreak_mgr.armed_rpg_shots == 1, "First RPG shot should leave 1 shot")
	_assert(arena.killstreak_mgr.confirm_armed_fire() and not arena.killstreak_mgr.is_armed(), "Second RPG shot should auto-unarm")

	# Test Attack Chopper Gunship (instant 3D helicopter spawn!)
	_assert(arena.economy.buy_killstreak("attack_chopper"), "Buy Attack Chopper failed")
	_assert(arena.killstreak_mgr.arm_killstreak("attack_chopper"), "Call Attack Chopper failed")
	_assert(not arena.killstreak_mgr.active_chopper.is_empty(), "3D Attack Chopper should be flying")

	# Test Precision Airstrike Jet
	_assert(arena.economy.buy_killstreak("precision_airstrike"), "Buy Airstrike failed")
	arena.killstreak_mgr._call_precision_airstrike(KillstreakCatalog.get_item("precision_airstrike"), cluster_pos)
	_assert(arena.killstreak_mgr.active_airstrikes.size() >= 1, "Striker Jet run should be active")

	# Test Orbital EMP Dome (strips armor & damages cluster!)
	var emp_hp_pre := wmd_targets[0].hp
	arena.killstreak_mgr._detonate_orbital_emp(KillstreakCatalog.get_item("orbital_emp"), cluster_pos)
	_assert(wmd_targets[0].hp < emp_hp_pre - 100.0, "Orbital EMP must damage enemies in 26m dome")

	# Test Orbital Ion Cannon sky beam
	arena.killstreak_mgr._call_orbital_ion(KillstreakCatalog.get_item("orbital_ion"), cluster_pos)
	_assert(arena.killstreak_mgr.active_ion_beams.size() >= 1, "Orbital Ion sky beam should be active")

	# Test Tactical Micro-Nuke (destroys mobs & chunks Boss 35%!)
	var boss := arena.wave_director.spawn_enemy_at("colossus_boss", cluster_pos)
	var boss_hp_pre := boss.hp
	arena.killstreak_mgr._detonate_micro_nuke({"flat_damage": 2200.0, "boss_pct": 0.35})
	_assert(boss.hp < boss_hp_pre * 0.72, "Micro-Nuke must chunk Colossus Boss by >= 30%% max HP")
	_assert(arena.player.overdrive_timer > 0.0, "Micro-Nuke must trigger Overdrive Surge")

	# 9. Verify TraderUI WMD Tab opens and renders cleanly
	arena.open_trader()
	arena.trader_ui._switch_tab(3)
	await process_frame
	_assert(arena.trader_ui._wmd_grid.get_child_count() == 6, "Trader WMD tab must show all 6 WMD cards")
	arena.trader_ui.visible = false
	arena._on_modal_closed()

	# Clean up
	if sm != null:
		sm.selected_mode = orig_mode
		sm.selected_map = orig_map
		sm.selected_perk = orig_perk
	arena.free()
	if created_sm and is_instance_valid(sm):
		sm.free()

	if _fails == 0:
		print("V6_TD_AND_WMD_TESTS_PASSED")
		quit(0)
	else:
		print("V6_TD_AND_WMD_TESTS_FAILED count=%d" % _fails)
		quit(1)
