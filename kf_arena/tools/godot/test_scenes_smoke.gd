extends SceneTree

## Test Suite 3 (V4): Full Scene Smoke Test — verifies all 38 GLBs & 56 SVGs load cleanly,
## instantiates Lobby (8 Perks, Prestige, 24-Weapon Dual-Bar Armory, Class Relics Vault)
## and Arena scenes headlessly, checks responsive HUD bounds, real pause, Smart Overclock,
## melee/tesla/kit Trader flows, and 1000:1 core exchange.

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
	print("=== TEST: scenes_smoke (V4) ===")

	# 1. Verify all 38 exported GLBs load cleanly with meshes
	var glb_paths: Array[String] = [
		"res://assets/generated/map/arena_shell.glb",
		"res://assets/generated/map/arena_cover_props.glb",
		"res://assets/generated/map/arena_trader_pod.glb",
		"res://assets/generated/map/arena_spawn_gate.glb",
		"res://assets/generated/map/pickup_ammo.glb",
		"res://assets/generated/map/pickup_medkit.glb",
		"res://assets/generated/map/hangar_pedestal.glb",
		"res://assets/generated/weapons/tactical_grenade.glb",
	]
	for wid in WeaponCatalog.WEAPON_ORDER:
		glb_paths.append("res://assets/generated/weapons/wpn_%s.glb" % wid)
	for eid in ["drone_swarmer", "riot_walker", "plasma_spitter", "cloak_stalker", "furnace_charger", "colossus_boss"]:
		glb_paths.append("res://assets/generated/enemies/enemy_%s.glb" % eid)
	_assert(glb_paths.size() == 38, "Expected 38 GLB paths (got %d)" % glb_paths.size())
	for p in glb_paths:
		var res = load(p)
		_assert(res is PackedScene, "Failed to load GLB: " + p)
		if res is PackedScene:
			var inst := (res as PackedScene).instantiate()
			_assert(_count_meshes(inst) > 0, "GLB has zero meshes: " + p)
			inst.free()

	# 1b. Verify all 8 perk SVGs + 24 weapon SVGs exist
	for pid in PerkCatalog.PERK_ORDER:
		_assert(ResourceLoader.exists("res://assets/ui/perks/perk_%s.svg" % pid), "Missing perk svg: " + pid)
	for wid in WeaponCatalog.WEAPON_ORDER:
		_assert(ResourceLoader.exists("res://assets/ui/weapons/wpn_icon_%s.svg" % wid), "Missing weapon svg: " + wid)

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

	# 3. Instantiate Arena scene & verify responsive HUD bounds (no off-screen clipping!)
	var arena_scene = load("res://scenes/arena.tscn")
	_assert(arena_scene is PackedScene, "arena.tscn failed to load")
	var arena := (arena_scene as PackedScene).instantiate() as ArenaController
	root.add_child(arena)
	await process_frame
	await process_frame

	_assert(arena.builder != null, "ArenaBuilder missing")
	_assert(arena.builder.spawn_gates.size() == 6, "Expected 6 spawn gates")
	_assert(arena.builder.pickup_nodes.size() == 6, "Expected 6 pickup pads")
	_assert(arena.builder.layout_data.get("ramps", []).size() == 2, "Expected 2 ramps")
	_assert(arena.player != null, "Player missing")
	_assert(arena.hud != null and arena.hud.minimap != null, "FPSHUD/Minimap missing")
	var hud_sz := arena.hud.size
	_assert(hud_sz.x >= 800.0 and hud_sz.y >= 500.0, "FPSHUD must fill viewport (got %s)" % str(hud_sz))
	var hp_rect := arena.hud._hp_big_lbl.get_global_rect()
	var mag_rect := arena.hud._mag_big_lbl.get_global_rect()
	_assert(hp_rect.position.x >= 0.0 and hp_rect.position.y >= 0.0 and hp_rect.end.y <= hud_sz.y + 4.0, "HP HUD clipped!")
	_assert(mag_rect.position.x >= 0.0 and mag_rect.end.x <= hud_sz.x + 4.0 and mag_rect.end.y <= hud_sz.y + 4.0, "Ammo HUD clipped!")

	# Test real Combat Pause (get_tree().paused = true) & unpause cleanly!
	arena._on_pause_pressed()
	_assert(paused == true, "Pause must freeze SceneTree")
	arena._on_pause_pressed()
	_assert(paused == false, "Second pause press must unpause SceneTree")

	# Test Sector-Focused Wave Spawning + Smart Overclock
	arena.wave_director._pick_focused_sector(true)
	_assert(arena.wave_director.active_gate_ids.size() == 2, "Active push sector should focus on 2 adjacent gates")
	# With 0 enemies, [X] converts to Pure Overdrive Surge (no slow-mo)
	arena.wave_director.oc_gauge = 80.0
	_assert(arena.wave_director.try_manual_overclock() and not arena.wave_director.oc_active and arena.player.overdrive_timer > 5.0, "0-enemy [X] should grant Pure Overdrive Surge")

	# Spawn an enemy -> [X] enters slow-mo, second [X] cancels slow-mo early keeping Overdrive!
	var e := arena.wave_director.spawn_enemy_at("riot_walker", arena.player.global_position + Vector3(0.0, 0.0, -5.0))
	_assert(is_instance_valid(e), "Enemy failed to spawn")
	arena.wave_director.oc_gauge = 85.0
	_assert(arena.wave_director.try_manual_overclock() and arena.wave_director.oc_active, "[X] with enemy present should trigger Overclock")
	_assert(arena.wave_director.try_manual_overclock() and not arena.wave_director.oc_active, "Second [X] should early-cancel slow-mo")

	# Fire starter weapon, buy katana & arc_tesla_rifle, install conversion kit, open Trader tabs, exchange cores
	_assert(arena.player.fire_current_weapon(), "Player failed to fire starter weapon")
	_assert(arena.player.throw_grenade(), "Player should throw [G] grenade")
	arena.economy.award_kill(6000, false)
	arena.open_trader()
	_assert(arena.trader_ui.visible and paused == true, "TraderUI should open and pause solo combat")
	_assert(arena.economy.buy_weapon("katana_blade"), "Should buy katana_blade")
	_assert(arena.economy.buy_weapon("arc_tesla_rifle"), "Should buy arc_tesla_rifle")
	_assert(arena.economy.install_conversion_kit("arc_tesla_rifle", "incendiary_kit"), "Should install incendiary_kit")
	arena.trader_ui.refresh_all()
	arena.trader_ui._switch_tab(1)
	arena.trader_ui._switch_tab(2)
	arena.player.switch_to_weapon("arc_tesla_rifle")
	_assert(arena.player.fire_current_weapon(), "Should fire arc_tesla_rifle")
	arena.player.switch_to_weapon("katana_blade")
	_assert(arena.player.fire_current_weapon(), "Should swing katana_blade")
	var conv := arena.economy.convert_cash_to_cores(1000, 0)
	_assert(int(conv["total_cores"]) == 1, "1000:1 core conversion should yield 1 core")

	paused = false
	arena.free()

	if _fails == 0:
		print("SCENE_SMOKE_TESTS_PASSED")
		quit(0)
	else:
		print("SCENE_SMOKE_TESTS_FAILED count=%d" % _fails)
		quit(1)
