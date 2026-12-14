extends SceneTree

const MasteryCatalogScript := preload("res://scripts/core/mastery_catalog.gd")
const MissionCatalogScript := preload("res://scripts/core/mission_catalog.gd")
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

	# 1. All 3 missions build cleanly
	var missions: Array[Dictionary] = MissionCatalogScript.get_all_missions()
	ok = _assert(missions.size() == 3, "Should have 3 missions") and ok
	for m_info in missions:
		var m_data: Dictionary = MissionCatalogScript.build_mission(str(m_info["id"]))
		var grid = m_data["map"]
		var enemies: Array = m_data["enemies"]
		var spawns: Array = m_data["ally_spawns"]
		ok = _assert(grid != null and enemies.size() >= 4 and spawns.size() == 3, "Mission %s should be valid" % str(m_info["id"])) and ok

	# 2. GameState defaults
	var gs = GameStateScript.new()
	ok = _assert(gs.credits == 150, "Default credits should be 150") and ok
	ok = _assert(gs.roster.size() == 3, "Default roster should have 3 allies") and ok

	# 3. Buy Mastery & Equip -> reflected in CombatResolver forecast
	var bought: bool = gs.buy_mastery("heavy_caliber")
	ok = _assert(bought and gs.credits == 10, "Buying heavy_caliber (140) should leave 10 credits") and ok
	ok = _assert(gs.unlocked_mastery_ids.has("heavy_caliber"), "heavy_caliber should be unlocked") and ok

	var vanguard_data = gs.roster[0]
	var m_info_1: Dictionary = MissionCatalogScript.build_mission("mission_01")
	var grid_1 = m_info_1["map"]
	var enemy_1 = m_info_1["enemies"][0]
	var v_state = UnitStateScript.new(vanguard_data, Vector2i(6, 2))

	var fc_before: Dictionary = CombatResolverScript.compute_forecast(v_state, enemy_1, grid_1)
	var dmg_before: int = int(fc_before["attacker_damage"])

	var equipped: bool = gs.equip_mastery(vanguard_data, "heavy_caliber")
	ok = _assert(equipped, "Equipping heavy_caliber on Vanguard should succeed") and ok
	var fc_after: Dictionary = CombatResolverScript.compute_forecast(v_state, enemy_1, grid_1)
	var dmg_after: int = int(fc_after["attacker_damage"])
	ok = _assert(dmg_after == dmg_before + 3, "heavy_caliber should increase forecast damage by 3 (%d -> %d)" % [dmg_before, dmg_after]) and ok

	# 4. Unequip & Training after earning mission credits
	ok = _assert(gs.unequip_mastery(vanguard_data, "heavy_caliber"), "Unequip should succeed") and ok
	var outcome: Dictionary = gs.complete_current_mission(250, 60)
	ok = _assert(gs.credits == 260, "Credits should be 260 after mission_01 reward") and ok
	ok = _assert(int(outcome["exp_gained"]) == 60 and vanguard_data.exp == 60, "Vanguard should have 60 EXP after mission") and ok
	ok = _assert(gs.time_slot == 1, "Time slot should advance to 1 (黄昏) after mission") and ok

	var hp_before: int = vanguard_data.max_hp
	ok = _assert(gs.train_unit(vanguard_data, "hp"), "Training HP should succeed") and ok
	ok = _assert(vanguard_data.max_hp == hp_before + 3 and gs.credits == 160, "Vanguard HP should +3 and credits -100") and ok

	# 5. Drill training (+60 EXP) -> levels Vanguard Lv.1 -> Lv.2
	var lv_before: int = vanguard_data.level
	ok = _assert(gs.train_unit(vanguard_data, "drill"), "Drill training should succeed") and ok
	ok = _assert(vanguard_data.level == lv_before + 1 and vanguard_data.exp == 20, "Vanguard should level up to Lv.2 with 20 EXP") and ok

	# 6. Part-time job -> +90 credits, +15 EXP, advances time_slot to day 2 / 0
	var job_res: Dictionary = gs.do_part_time_job("convenience_store", vanguard_data)
	ok = _assert(int(job_res["credits_gained"]) == 90 and gs.credits == 190, "Convenience store job should grant +90 credits") and ok
	ok = _assert(vanguard_data.exp == 35, "Vanguard EXP should be 35 after +15 EXP") and ok
	ok = _assert(gs.day == 2 and gs.time_slot == 0, "Day should advance to Day 2 morning after 3 time slots") and ok

	gs.free()

	if ok:
		print("META_HUB_TESTS_PASSED")
		quit(0)
	else:
		print("META_HUB_TESTS_FAILED")
		quit(1)
