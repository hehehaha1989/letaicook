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

	# 1. All 3 dungeons & their encounters build cleanly
	var dngs: Array[Dictionary] = DungeonCatalogScript.get_all_dungeons()
	ok = _assert(dngs.size() == 3, "Should have 3 dungeons") and ok
	for d_info in dngs:
		var encs: Dictionary = d_info.get("encounters", {})
		for tk in encs.keys():
			var enc_id: String = str(encs[tk])
			var enc_data: Dictionary = DungeonCatalogScript.build_encounter(enc_id)
			var grid = enc_data["map"]
			var enemies: Array = enc_data["enemies"]
			ok = _assert(grid != null and enemies.size() >= 3, "Encounter %s should be valid" % enc_id) and ok

	# 2. GameState defaults (Credits, BP, Roster, DP, Starter Consumables)
	var gs = GameStateScript.new()
	gs.reset_to_defaults(true)
	ok = _assert(gs.credits == 220, "Default credits should be 220") and ok
	ok = _assert(gs.bp == 40, "Default BP should be 40") and ok
	ok = _assert(gs.roster.size() == 3, "Default roster should have 3 allies") and ok
	ok = _assert(gs.get_consumable_count("energy_drink") == 3, "Starter energy_drink count should be 3") and ok

	var kyle = gs.roster[0]
	var linche = gs.roster[1]

	# 3. Buy weapon & equip -> reflected in CombatResolver forecast
	var bought_eq: bool = gs.buy_item("heavy_tonfa")
	ok = _assert(not bought_eq, "heavy_tonfa costs 260, cannot buy with 220 credits") and ok
	ok = _assert(gs.buy_item("energy_drink"), "Buying energy_drink (45) should succeed") and ok
	ok = _assert(gs.credits == 175 and gs.get_consumable_count("energy_drink") == 4, "Energy drink count should be 4") and ok
	ok = _assert(gs.buy_item("focus_chip"), "Buying focus_chip (130) should succeed") and ok
	ok = _assert(gs.equip_item(kyle, "focus_chip"), "Equipping focus_chip on Kyle should succeed") and ok

	# 4. BP Dojo training & Credits drill
	var hp_before: int = kyle.max_hp
	ok = _assert(gs.train_unit_with_bp(kyle, "hp"), "Training HP with BP should succeed") and ok
	ok = _assert(kyle.max_hp == hp_before + 3 and gs.bp == 15, "Kyle HP +3 and BP 40->15") and ok

	var lv_before: int = kyle.level
	var dp_before: int = kyle.dp
	ok = _assert(gs.drill_unit_with_credits(kyle) == false, "Cannot drill with 45 credits (<60)") and ok

	# 5. Part-time job -> +100 credits, +20 EXP, +20 Job EXP, DP gain, advances time
	var job_res: Dictionary = gs.do_part_time_job("convenience_store", kyle)
	ok = _assert(int(job_res["credits_gained"]) == 100 and gs.credits == 145, "Convenience store job should grant +100 credits") and ok
	ok = _assert(kyle.exp == 20 and kyle.get_job_exp("riot_guard") == 20, "Kyle should gain 20 EXP & 20 Job EXP") and ok
	ok = _assert(kyle.dp > dp_before, "Kyle should earn DP from EXP/JobEXP") and ok
	ok = _assert(gs.time_slot == 1, "Time slot should advance to 1 (黄昏)") and ok

	ok = _assert(gs.drill_unit_with_credits(kyle), "Drill with 145 credits should succeed") and ok
	ok = _assert(gs.time_slot == 2 and gs.credits == 85, "Drill advances time slot and deducts 60 credits") and ok

	# 6. Dungeon victory & defeat BP rewards
	var enc = DungeonCatalogScript.build_encounter("sub_enc_1")
	var k_state = UnitStateScript.new(kyle, Vector2i(1, 2))
	var v_res: Dictionary = gs.record_dungeon_battle_victory([k_state], enc)
	ok = _assert(int(v_res["bp_gained"]) == 15 and gs.bp == 30, "Victory should grant +15 BP") and ok
	ok = _assert(kyle.level == lv_before + 1, "Kyle should level up after 20+60+45 EXP") and ok

	var d_res: Dictionary = gs.record_battle_defeat(enc)
	ok = _assert(int(d_res["bp_gained"]) == 7 and gs.bp == 37, "Defeat should grant medium +7 BP") and ok

	gs.reset_to_defaults(true)
	gs.free()

	if ok:
		print("META_HUB_TESTS_PASSED")
		quit(0)
	else:
		print("META_HUB_TESTS_FAILED")
		quit(1)
