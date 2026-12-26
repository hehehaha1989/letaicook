extends SceneTree

const MasteryCatalogScript := preload("res://scripts/core/mastery_catalog.gd")
const DungeonCatalogScript := preload("res://scripts/core/dungeon_catalog.gd")
const GameStateScript := preload("res://scripts/core/game_state.gd")
const UnitStateScript := preload("res://scripts/core/unit_state.gd")
const CombatResolverScript := preload("res://scripts/core/combat_resolver.gd")


func _assert(cond: bool, msg: String) -> bool:
	if not cond:
		push_error("ASSERTION FAILED: " + msg)
		print("FAIL: " + msg)
		return false
	return true


func _init() -> void:
	var ok: bool = true

	# 1. All 3 dungeons & their encounters build cleanly and include recommended_level
	var dngs: Array[Dictionary] = DungeonCatalogScript.get_all_dungeons()
	ok = _assert(dngs.size() == 3, "Should have 3 dungeons") and ok
	for d_info in dngs:
		ok = _assert(int(d_info.get("recommended_level", 0)) >= 1, "Dungeon %s must define recommended_level" % str(d_info["id"])) and ok
		var encs: Dictionary = d_info.get("encounters", {})
		for tk in encs.keys():
			var enc_id: String = str(encs[tk])
			var enc_data: Dictionary = DungeonCatalogScript.build_encounter(enc_id)
			var grid = enc_data["map"]
			var enemies: Array = enc_data["enemies"]
			ok = _assert(grid != null and enemies.size() >= 3, "Encounter %s should be valid" % enc_id) and ok
			ok = _assert(int(enc_data.get("recommended_level", 0)) >= 1, "Encounter %s must have recommended_level" % enc_id) and ok

	# 2. GameState defaults (Credits, Per-Character BP, Roster, DP, Starter Consumables)
	var gs = GameStateScript.new()
	gs.reset_to_defaults(true)
	ok = _assert(gs.credits == 800, "Default credits should be 800") and ok
	ok = _assert(gs.roster.size() == 3, "Default roster should have 3 allies") and ok
	ok = _assert(gs.roster[0].bp == 50 and gs.roster[1].bp == 50 and gs.roster[2].bp == 50, "Each character starts with 50 personal BP") and ok
	ok = _assert(gs.bp == 150, "Total synced BP should be 150") and ok
	ok = _assert(gs.get_consumable_count("energy_drink") == 3, "Starter energy_drink count should be 3") and ok

	var kyle = gs.roster[0]
	var linche = gs.roster[1]
	var suwan = gs.roster[2]

	# 3. Initial credits affordability: 1 full RARE loadout (260+270+260=790 <= 800) or 3-unit basic gear
	ok = _assert(gs.buy_item("heavy_tonfa"), "heavy_tonfa (260) should be affordable with 800 starting credits") and ok
	ok = _assert(gs.buy_item("riot_exosuit"), "riot_exosuit (270) should be affordable in 1-unit fine loadout") and ok
	ok = _assert(gs.buy_item("sprint_boots"), "sprint_boots (260) should complete 1-unit full RARE set within 800 credits") and ok
	ok = _assert(gs.credits == 10, "Remaining credits after 260+270+260 should be 10") and ok
	ok = _assert(not gs.buy_item("energy_drink"), "Cannot buy energy_drink (45) with only 10 credits") and ok
	ok = _assert(gs.equip_item(kyle, "heavy_tonfa"), "Equipping heavy_tonfa on Kyle should succeed") and ok
	ok = _assert(gs.equip_item(kyle, "riot_exosuit"), "Equipping riot_exosuit on Kyle should succeed") and ok
	ok = _assert(gs.equip_item(kyle, "sprint_boots"), "Equipping sprint_boots on Kyle should succeed") and ok

	# Also verify 3-unit basic gear bundle fits cleanly within 800 credits on a fresh state
	var gs_basic = GameStateScript.new()
	gs_basic.reset_to_defaults(false)
	var basic_ok: bool = gs_basic.buy_item("kevlar_vest") and gs_basic.buy_item("kevlar_vest") \
		and gs_basic.buy_item("focus_chip") and gs_basic.buy_item("focus_chip") and gs_basic.buy_item("battery_pack")
	ok = _assert(basic_ok and gs_basic.credits == 170, "800 starting credits must equip all 3 units with missing basic armor & accessories (630) with buffer left") and ok
	gs_basic.free()

	# 4. Per-Character BP Dojo & Independent Per-Character Inflation + Explicit Gain Helper
	ok = _assert(gs.get_bp_training_gain("hp") == 3 and gs.get_bp_training_gain("mp") == 3, "HP/MP BP gain should be +3 per click") and ok
	ok = _assert(gs.get_bp_training_gain("atk") == 1 and gs.get_bp_training_gain("def") == 1 and gs.get_bp_training_gain("spd") == 1 and gs.get_bp_training_gain("skl") == 1, "ATK/DEF/SPD/SKL BP gain should be +1 per click") and ok
	var hp_before: int = kyle.max_hp
	ok = _assert(gs.get_bp_training_cost(kyle, "hp") == 15, "Initial BP cost should be 15") and ok
	ok = _assert(gs.train_unit_with_bp(kyle, "hp"), "Kyle 1st BP training HP should succeed") and ok
	ok = _assert(kyle.max_hp == hp_before + 3 and kyle.bp == 35, "Kyle HP +3 and personal BP 50->35") and ok
	ok = _assert(gs.train_unit_with_bp(kyle, "hp"), "Kyle 2nd BP training HP (cost 21) should succeed") and ok
	ok = _assert(kyle.bp == 14 and kyle.bp_upgrades_count == 2, "Kyle BP 35->14 and upgrades_count=2") and ok
	# Crucial check: Linche & Suwan STILL have 50 BP and 0 inflation (cost = 15)!
	ok = _assert(linche.bp == 50 and linche.bp_upgrades_count == 0 and gs.get_bp_training_cost(linche, "hp") == 15, "Linche must have 0 BP inflation after Kyle trains twice!") and ok
	ok = _assert(suwan.bp == 50 and suwan.bp_upgrades_count == 0 and gs.get_bp_training_cost(suwan, "atk") == 15, "Suwan must have 0 BP inflation after Kyle trains twice!") and ok

	var lv_before: int = kyle.level
	var dp_before: int = kyle.dp
	ok = _assert(gs.drill_unit_with_credits(kyle) == false, "Cannot drill with 10 credits (<60)") and ok

	# 5. Part-time job on Day 1 Daytime (+20% daytime credits bonus!) -> +120 credits, +20 EXP, +20 Job EXP, DP gain, advances time
	var job_res: Dictionary = gs.do_part_time_job("convenience_store", kyle)
	ok = _assert(int(job_res["credits_gained"]) == 120 and gs.credits == 130, "Convenience store job in Daytime should grant +120 credits (+20%%)") and ok
	ok = _assert(kyle.exp == 20 and kyle.get_job_exp("riot_guard") == 20, "Kyle should gain 20 EXP & 20 Job EXP") and ok
	ok = _assert(kyle.dp > dp_before, "Kyle should earn DP from EXP/JobEXP") and ok
	ok = _assert(gs.time_slot == 1, "Time slot should advance to 1 (黄昏)") and ok

	var ed_price: int = gs.get_effective_item_price("energy_drink")
	ok = _assert(ed_price == 36, "Monday Supply Day should discount energy_drink 45 -> 36 (20%% off)") and ok
	ok = _assert(gs.buy_item("energy_drink"), "Buying energy_drink (36 on Monday) with 130 credits should succeed") and ok
	ok = _assert(gs.credits == 130 - ed_price and gs.get_consumable_count("energy_drink") == 4, "Energy drink count should be 4 and credits 94") and ok
	ok = _assert(gs.drill_unit_with_credits(kyle), "Drill with 94 credits should succeed") and ok
	ok = _assert(gs.time_slot == 2 and gs.credits == 130 - ed_price - 60, "Drill advances time slot to Night (2) and deducts 60 credits") and ok

	# 6. Dungeon victory at Night (+25% Night BP bonus!) & defeat generous per-character BP rewards
	var enc = DungeonCatalogScript.build_encounter("sub_enc_1")
	var k_state = UnitStateScript.new(kyle, Vector2i(1, 2))
	var k_bp_pre: int = kyle.bp
	var l_bp_pre: int = linche.bp
	var v_res: Dictionary = gs.record_dungeon_battle_victory([k_state], enc)
	ok = _assert(int(v_res["bp_gained"]) == 50 and kyle.bp == k_bp_pre + 50 and linche.bp == l_bp_pre + 50, "Night Victory should grant +50 BP (+25%%) to EACH character") and ok
	ok = _assert(kyle.level == lv_before + 1, "Kyle should level up after 20+60+45 EXP") and ok

	var d_res: Dictionary = gs.record_battle_defeat(enc)
	ok = _assert(int(d_res["bp_gained"]) == 20 and kyle.bp == k_bp_pre + 70 and linche.bp == l_bp_pre + 70, "Defeat should grant +20 BP to EACH character") and ok

	gs.reset_to_defaults(true)
	gs.free()

	if ok:
		print("META_HUB_TESTS_PASSED")
		quit(0)
	else:
		print("META_HUB_TESTS_FAILED")
		quit(1)
