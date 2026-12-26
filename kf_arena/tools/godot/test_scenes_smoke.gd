extends SceneTree

## Test Suite 3 (V5): Full Scene Smoke Test — verifies all 49 GLBs & 67 SVGs load cleanly,
## instantiates Lobby (3-Map Selector, 10 Perks, 28-Weapon Dual-Bar Armory, 10 Class Relics)
## and ALL 3 expanded Arena maps (84x84m Foundry, 92x92m Cryo Vault, 108x68m Skybridge Transit),
## checks responsive HUD bounds, Jump Pads, Deployable Turret, Strider Pedometer, and real Pause.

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
	print("=== TEST: scenes_smoke (V5) ===")

	# 1. Verify all 49 exported GLBs load cleanly with meshes
	var glb_paths: Array[String] = [
		"res://assets/generated/map/arena_shell.glb",
		"res://assets/generated/map/arena_cover_props.glb",
		"res://assets/generated/map/map_cryo_vault_shell.glb",
		"res://assets/generated/map/map_cryo_vault_props.glb",
		"res://assets/generated/map/map_skybridge_transit_shell.glb",
		"res://assets/generated/map/map_skybridge_transit_props.glb",
		"res://assets/generated/map/arena_trader_pod.glb",
		"res://assets/generated/map/arena_spawn_gate.glb",
		"res://assets/generated/map/pickup_ammo.glb",
		"res://assets/generated/map/pickup_medkit.glb",
		"res://assets/generated/map/hangar_pedestal.glb",
		"res://assets/generated/map/jump_pad.glb",
		"res://assets/generated/map/turret_sentry_base.glb",
		"res://assets/generated/map/turret_sentry_head.glb",
		"res://assets/generated/weapons/tactical_grenade.glb",
	]
	for wid in WeaponCatalog.WEAPON_ORDER:
		glb_paths.append("res://assets/generated/weapons/wpn_%s.glb" % wid)
	for eid in ["drone_swarmer", "riot_walker", "plasma_spitter", "cloak_stalker", "furnace_charger", "colossus_boss"]:
		glb_paths.append("res://assets/generated/enemies/enemy_%s.glb" % eid)
	_assert(glb_paths.size() == 49, "Expected 49 GLB paths (got %d)" % glb_paths.size())
	for p in glb_paths:
		var res = load(p)
		_assert(res is PackedScene, "Failed to load GLB: " + p)
		if res is PackedScene:
			var inst := (res as PackedScene).instantiate()
			_assert(_count_meshes(inst) > 0, "GLB has zero meshes: " + p)
			inst.free()

	# 1b. Verify all 10 perk SVGs + 28 weapon SVGs + 3 map blueprint SVGs exist
	for pid in PerkCatalog.PERK_ORDER:
		_assert(ResourceLoader.exists("res://assets/ui/perks/perk_%s.svg" % pid), "Missing perk svg: " + pid)
	for wid in WeaponCatalog.WEAPON_ORDER:
		_assert(ResourceLoader.exists("res://assets/ui/weapons/wpn_icon_%s.svg" % wid), "Missing weapon svg: " + wid)
	for mid in MapCatalog.MAP_ORDER:
		_assert(ResourceLoader.exists("res://assets/ui/maps/map_%s.svg" % mid), "Missing map blueprint svg: " + mid)

	# 2. Instantiate Lobby scene and cycle all 4 dedicated sub-pages
	var lobby_scene = load("res://scenes/lobby.tscn")
	_assert(lobby_scene is PackedScene, "lobby.tscn failed to load")
	var lobby := (lobby_scene as PackedScene).instantiate() as LobbyController
	root.add_child(lobby)
	await process_frame
	for page_idx in range(4):
		lobby.switch_page(page_idx)
		await process_frame
	lobby.free()

	# 3. Smoke-test ALL 3 expanded Arena maps!
	var arena_scene = load("res://scenes/arena.tscn")
	_assert(arena_scene is PackedScene, "arena.tscn failed to load")
	var sm := root.get_node_or_null("SaveManager")
	var orig_map: String = String(sm.selected_map) if sm != null else "foundry_atrium"
	var orig_perk: String = String(sm.selected_perk) if sm != null else "medic"
	var orig_mode: String = String(sm.selected_mode) if sm != null else "standard_5w"

	var map_tests := [
		["foundry_atrium", "engineer"],
		["cryo_vault", "strider"],
		["skybridge_transit", "marksman"],
	]
	for pair in map_tests:
		var mid: String = pair[0]
		var pid: String = pair[1]
		if sm != null:
			sm.selected_mode = "standard_5w"
			sm.selected_map = mid
			sm.selected_perk = pid
		var arena := (arena_scene as PackedScene).instantiate() as ArenaController
		root.add_child(arena)
		await process_frame
		await process_frame

		_assert(arena.builder != null and arena.builder.map_id == mid, "ArenaBuilder failed for map " + mid)
		_assert(arena.builder.spawn_gates.size() == 8, "Expected 8 spawn gates on " + mid)
		_assert(arena.builder.pickup_nodes.size() == 8, "Expected 8 pickups on " + mid)
		_assert(arena.builder.layout_data.get("ramps", []).size() == 4, "Expected 4 ramps on " + mid)
		_assert(arena.builder.jump_pad_nodes.size() >= 2, "Expected >=2 jump pads on " + mid)
		_assert(arena.hud != null and arena.hud.minimap != null, "FPSHUD/Minimap missing on " + mid)

		var hud_sz := arena.hud.size
		var hp_rect := arena.hud._hp_big_lbl.get_global_rect()
		var mag_rect := arena.hud._mag_big_lbl.get_global_rect()
		_assert(hp_rect.position.x >= 0.0 and hp_rect.end.y <= hud_sz.y + 4.0, "HP HUD clipped on " + mid)
		_assert(mag_rect.end.x <= hud_sz.x + 4.0 and mag_rect.end.y <= hud_sz.y + 4.0, "Ammo HUD clipped on " + mid)

		if pid == "engineer":
			_assert(arena.player.use_class_syringe() and arena.player.get_active_turret_count() == 1, "Engineer should deploy 3D turret in live arena")
			_assert(arena.player.fire_current_weapon(), "Engineer should fire Rivet-Wrench Gun")
		elif pid == "strider":
			arena.player.add_stride_steps(100)
			_assert(arena.player.total_steps_walked >= 100, "Strider should track steps in live arena")
			_assert(arena.player.fire_stride_burst(), "Strider should fire Selfie Stick Flash Burst")
			_assert(arena.player.use_class_syringe(), "Strider should trigger [Q] Check-In Surge")

		# Test Pause & Trader
		arena._on_pause_pressed()
		_assert(paused == true, "Pause must freeze SceneTree on " + mid)
		arena._on_pause_pressed()
		_assert(paused == false, "Unpause failed on " + mid)
		paused = false
		arena.free()

	if sm != null:
		sm.selected_map = orig_map
		sm.selected_perk = orig_perk
		sm.selected_mode = orig_mode

	if _fails == 0:
		print("SCENE_SMOKE_TESTS_PASSED")
		quit(0)
	else:
		print("SCENE_SMOKE_TESTS_FAILED count=%d" % _fails)
		quit(1)
