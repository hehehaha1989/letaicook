extends SceneTree

const GameStateScript := preload("res://scripts/core/game_state.gd")
const JobCatalogScript := preload("res://scripts/core/job_catalog.gd")
const SkillCatalogScript := preload("res://scripts/core/skill_catalog.gd")
const ItemCatalogScript := preload("res://scripts/core/item_catalog.gd")
const DungeonCatalogScript := preload("res://scripts/core/dungeon_catalog.gd")
const CombatResolverScript := preload("res://scripts/core/combat_resolver.gd")
const EnemyAIScript := preload("res://scripts/core/enemy_ai.gd")
const UnitStateScript := preload("res://scripts/core/unit_state.gd")


func _assert(cond: bool, msg: String) -> bool:
	if not cond:
		push_error("ASSERTION FAILED: " + msg)
		print("FAIL: " + msg)
		return false
	return true


func _bfs_reachable_chars(def: Dictionary) -> Dictionary:
	var start: Vector2i = DungeonCatalogScript.find_start_pos(def)
	var visited: Dictionary = {start: true}
	var q: Array[Vector2i] = [start]
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	var head: int = 0
	while head < q.size():
		var cur: Vector2i = q[head]
		head += 1
		for d in dirs:
			var nxt: Vector2i = cur + d
			if not visited.has(nxt) and DungeonCatalogScript.is_walkable(def, nxt):
				visited[nxt] = true
				q.append(nxt)
	return visited


func _init() -> void:
	var ok: bool = true

	var gs = GameStateScript.new()
	gs.reset_to_defaults(true)

	var kyle = gs.roster[0]
	var linche = gs.roster[1]
	var suwan = gs.roster[2]

	# 1. Job exclusivity & universal job switching + strict job-bound weapon return + starter weapon auto-grant
	ok = _assert(not gs.switch_unit_job(linche, "riot_guard"), "Linche cannot switch to Kyle's exclusive job") and ok
	ok = _assert(gs.switch_unit_job(linche, "paramedic"), "Linche can switch to universal Paramedic") and ok
	ok = _assert(linche.weapon_id == "pm_first_aid_pouch", "Switching to Paramedic without a Paramedic weapon must grant basic pm_first_aid_pouch") and ok
	ok = _assert(gs.equipment_inventory.has("sb_practice_shinai"), "Unequipped street_blade weapon must return to equipment_inventory") and ok
	ok = _assert(linche.visited_jobs.has("paramedic") and linche.get_job_level("paramedic") == 1, "Paramedic JLv should initialize to 1") and ok

	# 1a. Like a Dragon 7/8 strict 10-family weapon progression (T1..T4) + cross-job rejection (even same MELEE category!) + Gender gear rules
	for jk in JobCatalogScript.BASE_JOB_ORDER:
		var shop_ws: Array[ItemData] = ItemCatalogScript.get_shop_weapons(jk)
		ok = _assert(shop_ws.size() == 4, "Base job %s must have 4 shop weapon tiers (T1/T2/T3/T4), got %d" % [jk, shop_ws.size()]) and ok
		if shop_ws.size() == 4:
			ok = _assert(shop_ws[0].gear_tier == 1 and shop_ws[1].gear_tier == 2 and shop_ws[2].gear_tier == 3 and shop_ws[3].gear_tier == 4, "Job %s weapon tiers must be 1,2,3,4" % jk) and ok
			ok = _assert(shop_ws[0].get_power_score() < shop_ws[1].get_power_score() and shop_ws[1].get_power_score() < shop_ws[2].get_power_score() and shop_ws[2].get_power_score() < shop_ws[3].get_power_score(), "Job %s weapon power must strictly increase T1 < T2 < T3 < T4" % jk) and ok
			ok = _assert(shop_ws[0].required_job_key == jk and shop_ws[1].required_job_key == jk and shop_ws[2].required_job_key == jk and shop_ws[3].required_job_key == jk, "Job %s weapons must bind strictly to %s" % [jk, jk]) and ok

	var gs_w = GameStateScript.new()
	gs_w.reset_to_defaults(false)
	var k_w = gs_w.roster[0] # Kyle (riot_guard, MALE)
	var l_w = gs_w.roster[1] # Linche (street_blade, MALE)
	var s_w = gs_w.roster[2] # Suwan (tactical_sniper, FEMALE)

	# Strict job binding even within same MELEE category: riot_guard CANNOT equip street_blade or street_brawler weapon!
	ok = _assert(not gs_w.can_unit_equip_item(k_w, "carbon_katana"), "Kyle (riot_guard) must NOT equip street_blade weapon carbon_katana") and ok
	ok = _assert(not gs_w.can_unit_equip_item(k_w, "brawler_wraps"), "Kyle (riot_guard) must NOT equip street_brawler weapon brawler_wraps") and ok
	ok = _assert(gs_w.can_unit_equip_item(k_w, "heavy_tonfa"), "Kyle (riot_guard) CAN equip riot_guard weapon heavy_tonfa") and ok

	# Switching Kyle from riot_guard (MELEE) to street_brawler (MELEE) MUST still swap weapons!
	ok = _assert(gs_w.switch_unit_job(k_w, "street_brawler"), "Kyle can switch to MELEE street_brawler") and ok
	ok = _assert(k_w.weapon_id == "brawler_wraps" and gs_w.equipment_inventory.has("baton_std"), "Switching riot_guard -> street_brawler must return baton_std and grant brawler_wraps") and ok

	# Switching to demolitionist and fixer grants each job's exact starter weapon
	ok = _assert(gs_w.switch_unit_job(k_w, "demolitionist"), "Kyle can switch to Demolitionist") and ok
	ok = _assert(k_w.weapon_id == "dm_confetti_tube" and gs_w.equipment_inventory.has("brawler_wraps"), "Switching to Demolitionist must grant dm_confetti_tube") and ok
	ok = _assert(gs_w.switch_unit_job(s_w, "fixer"), "Suwan can switch to Fixer") and ok
	ok = _assert(s_w.weapon_id == "fx_pour_kettle" and gs_w.equipment_inventory.has("tactical_carbine"), "Switching to Fixer must grant fx_pour_kettle") and ok

	# Gender restrictions for Armor & Accessories (MALE / FEMALE / ANY)
	ok = _assert(gs_w.can_unit_equip_item(k_w, "m_denim_vest") and gs_w.can_unit_equip_item(l_w, "m_leather_belt"), "Male units can equip MALE armor & accessory") and ok
	ok = _assert(not gs_w.can_unit_equip_item(k_w, "f_knit_cardigan") and not gs_w.can_unit_equip_item(l_w, "f_pearl_earrings"), "Male units must NOT equip FEMALE armor & accessory") and ok
	ok = _assert(gs_w.can_unit_equip_item(s_w, "f_knit_cardigan") and gs_w.can_unit_equip_item(s_w, "f_pearl_earrings"), "Female unit Suwan can equip FEMALE armor & accessory") and ok
	ok = _assert(not gs_w.can_unit_equip_item(s_w, "m_denim_vest") and not gs_w.can_unit_equip_item(s_w, "m_leather_belt"), "Female unit Suwan must NOT equip MALE armor & accessory") and ok
	ok = _assert(gs_w.can_unit_equip_item(k_w, "kevlar_vest") and gs_w.can_unit_equip_item(s_w, "kevlar_vest"), "Both genders can equip ANY armor") and ok

	# Shop comparison (↑ / ↓) & Buy-and-Equip & Sell & Unique protection
	gs_w.reset_to_defaults(false)
	k_w = gs_w.roster[0]
	var t2_w: ItemData = ItemCatalogScript.get_item("heavy_tonfa")
	var cmp_up: Dictionary = ItemCatalogScript.compare_equip_for_unit(k_w, t2_w)
	ok = _assert(bool(cmp_up["can_equip"]) and str(cmp_up["arrow"]) == "↑" and str(cmp_up["trend"]) == "up", "Comparing heavy_tonfa over baton_std for Kyle must show ↑ upgrade") and ok
	var pinfo_rg: Dictionary = ItemCatalogScript.get_party_equip_info(gs_w.roster, t2_w)
	ok = _assert((pinfo_rg["equip_now"] as Array).size() == 1 and pinfo_rg["equip_now"][0]["unit"].id == "kyle_vanguard", "Party equip info for heavy_tonfa must identify only Kyle right now") and ok

	ok = _assert(gs_w.buy_and_equip_item("heavy_tonfa", k_w), "buy_and_equip_item should buy and equip heavy_tonfa on Kyle") and ok
	ok = _assert(k_w.weapon_id == "heavy_tonfa" and gs_w.equipment_inventory.has("baton_std"), "buy_and_equip_item must equip new weapon and return old baton_std to inventory") and ok
	var t1_w: ItemData = ItemCatalogScript.get_item("baton_std")
	var cmp_down: Dictionary = ItemCatalogScript.compare_equip_for_unit(k_w, t1_w)
	ok = _assert(bool(cmp_down["can_equip"]) and str(cmp_down["arrow"]) == "↓" and str(cmp_down["trend"]) == "down", "Comparing baton_std against equipped heavy_tonfa must show ↓ downgrade") and ok

	var c_pre_sell: int = gs_w.credits
	ok = _assert(gs_w.sell_item("baton_std") and gs_w.credits == c_pre_sell + t1_w.get_sell_price(), "Selling baton_std must refund 50% price") and ok
	gs_w.equipment_inventory.append("boss_tyrant_gauntlet")
	ok = _assert(not gs_w.sell_item("boss_tyrant_gauntlet"), "UNIQUE Boss equipment must be protected from accidental sale") and ok
	gs_w.free()

	# 1b. Generic job character differentiation & growth rates!
	var k_para_prev: Dictionary = kyle.get_stats_preview_for_job("paramedic")
	var l_para_prev: Dictionary = linche.get_stats_preview_for_job("paramedic")
	var s_para_prev: Dictionary = suwan.get_stats_preview_for_job("paramedic")
	ok = _assert(int(k_para_prev["def"]) > int(s_para_prev["def"]), "Kyle as Paramedic must have higher DEF than Suwan as Paramedic") and ok
	ok = _assert(int(s_para_prev["mp"]) > int(k_para_prev["mp"]), "Suwan as Paramedic must have higher MP than Kyle as Paramedic") and ok
	ok = _assert(int(l_para_prev["avo_bonus"]) > int(k_para_prev["avo_bonus"]), "Linche as Paramedic must have higher AVO affinity than Kyle") and ok
	var k_g: Dictionary = kyle.get_effective_growth_rates("paramedic")
	var l_g: Dictionary = linche.get_effective_growth_rates("paramedic")
	var s_g: Dictionary = suwan.get_effective_growth_rates("paramedic")
	ok = _assert(int(k_g["def"]) > int(l_g["def"]) and int(l_g["spd"]) > int(k_g["spd"]) and int(s_g["skl"]) > int(k_g["skl"]), "Personal growth rates must distinguish characters even on same generic job") and ok

	# JLv.5 Milestone + JLv.10 Grandmaster Seal test
	var def_pre_master: int = kyle.def
	kyle.add_job_exp(1200) # JLv 1 -> 10 (total 1095 JEXP needed)
	ok = _assert(kyle.get_job_level("riot_guard") == 10 and kyle.jlv5_milestones.has("riot_guard") and kyle.mastered_jobs.has("riot_guard"), "Kyle should reach JLv.10, hit JLv.5 milestone and master riot_guard") and ok
	ok = _assert(kyle.def >= def_pre_master + 13, "Mastering riot_guard to JLv.10 grants JLv growth + JLv.5 + JLv.10 permanent bonus") and ok

	# Enemy danger zone calculation test
	var demo_enc = DungeonCatalogScript.build_encounter("sub_enc_1")
	var danger_map: Dictionary = CombatResolverScript.compute_enemy_danger_tiles(demo_enc["enemies"], demo_enc["map"])
	ok = _assert(danger_map.size() > 10, "Enemy danger tiles computation should return threat tiles") and ok

	# 2. DP learning & cross-job inheritance + auto re-equip from inventory (no duplicate starter weapon spam)
	linche.dp = 300
	ok = _assert(gs.learn_skill_with_dp(linche, "first_aid"), "Linche learns Paramedic's first_aid for 20 DP") and ok
	ok = _assert(linche.dp == 280, "first_aid costs 20 DP") and ok
	ok = _assert(gs.switch_unit_job(linche, "street_blade"), "Linche switches back to exclusive Street Blade") and ok
	ok = _assert(linche.equipped_skill_ids.has("first_aid"), "Learned Paramedic skill stays equipped across jobs!") and ok
	ok = _assert(linche.weapon_id == "sb_practice_shinai", "Switching back to street_blade should auto-equip sb_practice_shinai from inventory") and ok
	ok = _assert(gs.equipment_inventory.has("pm_first_aid_pouch"), "Previous pm_first_aid_pouch should return to inventory") and ok
	# Switching back to paramedic again must reuse inventory pm_first_aid_pouch instead of duplicating it
	ok = _assert(gs.switch_unit_job(linche, "paramedic"), "Linche switches back to Paramedic") and ok
	ok = _assert(linche.weapon_id == "pm_first_aid_pouch" and gs.equipment_inventory.count("pm_first_aid_pouch") == 0, "Re-switching must reuse existing paramedic weapon from inventory without duplication") and ok
	ok = _assert(gs.switch_unit_job(linche, "street_blade") and linche.weapon_id == "sb_practice_shinai", "Switch back to Street Blade restores sb_practice_shinai") and ok

	# High DP slot expansion
	ok = _assert(gs.expand_unit_slots(linche, true), "Expanding skill slot 3->4 costs 120 DP") and ok
	ok = _assert(linche.max_skill_slots == 4 and linche.dp == 160, "Skill slots = 4 and remaining DP = 160") and ok
	ok = _assert(not gs.expand_unit_slots(linche, true), "Expanding skill slot 4->5 costs 200 DP, should fail with 160 DP") and ok

	# 3. CombatResolver active skills: damage, AOE ignore-cover, heal, revive, MP cost & regen
	var enc = DungeonCatalogScript.build_encounter("sub_enc_1")
	var grid = enc["map"]
	var k_st = UnitStateScript.new(kyle, Vector2i(2, 3))
	var l_st = UnitStateScript.new(linche, Vector2i(2, 4))
	var s_st = UnitStateScript.new(suwan, Vector2i(1, 3))
	var enemy = enc["enemies"][0]
	enemy.grid_pos = Vector2i(3, 3)
	var all_u: Array[UnitState] = [k_st, l_st, s_st, enemy]

	var rng := RandomNumberGenerator.new()
	rng.seed = 123
	var mp_before: int = k_st.mp
	var bash = SkillCatalogScript.get_skill("shield_bash")
	var bash_res: Dictionary = CombatResolverScript.resolve_skill(k_st, bash, enemy.grid_pos, all_u, grid, rng)
	ok = _assert(k_st.mp == mp_before - bash.mp_cost, "Skill should consume MP (%d -> %d)" % [mp_before, k_st.mp]) and ok
	ok = _assert(bash_res["steps"].size() >= 1, "Shield bash should produce combat steps") and ok

	# Revive dead ally using defibrillator (Manhattan distance 2 from l_st (2,4) to s_st (1,3))
	s_st.hp = 0
	ok = _assert(not s_st.is_alive(), "Suwan should be downed at 0 HP") and ok
	var defib = SkillCatalogScript.get_skill("defibrillator")
	l_st.mp = 20
	CombatResolverScript.resolve_skill(l_st, defib, s_st.grid_pos, all_u, grid, rng)
	ok = _assert(s_st.is_alive() and s_st.hp == s_st.data.get_eff_max_hp(), "Defibrillator should revive downed ally to full max HP") and ok

	# Turn start MP regen
	var mp_pre_regen: int = k_st.mp
	var gained_mp: int = k_st.apply_turn_start_regen()
	ok = _assert(gained_mp >= 1 and k_st.mp > mp_pre_regen, "Turn start should regenerate MP") and ok

	# Boss AI active skill selection check
	var boss_enc = DungeonCatalogScript.build_encounter("sub_boss")
	var boss_unit: UnitState = boss_enc["enemies"][2]
	var dummy_ally = UnitStateScript.new(kyle, Vector2i(boss_unit.grid_pos.x - 1, boss_unit.grid_pos.y))
	var ai_dec: Dictionary = EnemyAIScript.decide_action(boss_unit, [dummy_ally, boss_unit], boss_enc["map"])
	ok = _assert(ai_dec["target"] != null, "Boss AI should choose a valid target") and ok

	# 4. Validate all 3 2D Dungeons connectivity (start S reaches all E, C, R, B, H, ?, M, T)
	for d_def in DungeonCatalogScript.get_all_dungeons():
		var did: String = str(d_def["id"])
		var reachable: Dictionary = _bfs_reachable_chars(d_def)
		for tk in d_def.get("encounters", {}).keys():
			var parts: PackedStringArray = str(tk).split(",")
			var pos := Vector2i(int(parts[0]), int(parts[1]))
			ok = _assert(reachable.has(pos), "Dungeon %s encounter %s must be reachable from S" % [did, tk]) and ok
		for tk in d_def.get("chests", {}).keys():
			var parts: PackedStringArray = str(tk).split(",")
			var pos := Vector2i(int(parts[0]), int(parts[1]))
			ok = _assert(reachable.has(pos), "Dungeon %s chest %s must be reachable from S" % [did, tk]) and ok
		var layout: Array = d_def.get("layout", [])
		for y in range(layout.size()):
			var row: String = str(layout[y])
			for x in range(row.length()):
				var ch: String = row.substr(x, 1)
				if ch in ["E", "C", "R", "B", "H", "?", "M", "T"]:
					ok = _assert(reachable.has(Vector2i(x, y)), "Dungeon %s tile %s at (%d,%d) must be reachable" % [did, ch, x, y]) and ok
					if ch == "E" or ch == "B":
						ok = _assert(d_def.get("encounters", {}).has(DungeonCatalogScript.tile_key(Vector2i(x, y))), "Dungeon %s %s at (%d,%d) must map to an encounter" % [did, ch, x, y]) and ok
					if ch == "C":
						ok = _assert(d_def.get("chests", {}).has(DungeonCatalogScript.tile_key(Vector2i(x, y))), "Dungeon %s C at (%d,%d) must map to a chest" % [did, x, y]) and ok

	# 5. Dungeon carryover, POIs (Hot Spring, Random Event memory, Merchant, Terminal), checkpoints, Boss unique drop, and save/load round-trip
	ok = _assert(gs.start_dungeon("dungeon_subway"), "Start dungeon_subway") and ok

	# Hot Spring: full heal/revive + next_battle_buffs + single-use guard
	gs.active_dungeon["party_state"][0]["hp"] = 5
	gs.active_dungeon["party_state"][0]["mp"] = 1
	gs.active_dungeon["party_state"][1]["hp"] = 0
	var hs_res: Dictionary = gs.use_dungeon_hot_spring("1,7")
	ok = _assert(not hs_res.is_empty(), "Hot spring first use must succeed") and ok
	ok = _assert(int(gs.active_dungeon["party_state"][0]["hp"]) == kyle.get_eff_max_hp(), "Hot spring restores living ally to full HP") and ok
	ok = _assert(int(gs.active_dungeon["party_state"][1]["hp"]) > 0, "Hot spring revives fallen ally") and ok
	ok = _assert(gs.active_dungeon["next_battle_buffs"].size() == 1, "Hot spring queues next battle buff") and ok
	ok = _assert(gs.use_dungeon_hot_spring("1,7").is_empty(), "Hot spring cannot be used twice") and ok

	# Random Event: unknown before -> discovered after -> persists across save/load
	ok = _assert(not gs.has_discovered_event_choice("vending_machine", "coins"), "Event choice starts undiscovered") and ok
	var c_pre_ev: int = gs.credits
	var ev_res: Dictionary = gs.apply_dungeon_event_choice("6,1", "vending_machine", "coins")
	ok = _assert(not ev_res.is_empty() and gs.credits == c_pre_ev + 130, "Vending machine coins choice grants +130 credits") and ok
	ok = _assert(gs.has_discovered_event_choice("vending_machine", "coins"), "Event choice must be marked discovered") and ok
	ok = _assert(gs.apply_dungeon_event_choice("6,1", "vending_machine", "coins").is_empty(), "Resolved event tile cannot repeat") and ok

	# Underground Merchant (80% discount)
	var m_stock: Array = gs.active_dungeon.get("merchant_stocks", {}).get("5,7", [])
	ok = _assert(m_stock.size() >= 5, "Subway merchant should have stock") and ok
	var first_price: int = int(m_stock[0]["price"])
	var c_pre_buy: int = gs.credits
	ok = _assert(gs.buy_from_dungeon_merchant("5,7", 0), "Buying from dungeon merchant should succeed") and ok
	ok = _assert(gs.credits == c_pre_buy - first_price, "Merchant deducts discounted price") and ok

	# Recon Terminal: reveals all tiles + grants per-character BP & Job EXP
	var bp_pre_term: int = kyle.bp
	var term_res: Dictionary = gs.activate_dungeon_recon_terminal("9,3")
	ok = _assert(int(term_res.get("bp_gained", 0)) == 25 and kyle.bp == bp_pre_term + 25, "Recon terminal grants +25 BP to each character") and ok
	var sub_def: Dictionary = DungeonCatalogScript.get_dungeon_def("dungeon_subway")
	ok = _assert(gs.active_dungeon["revealed_tiles"].size() == DungeonCatalogScript.get_all_tile_keys(sub_def).size(), "Recon terminal reveals all map tiles") and ok

	# Consume next_battle_buffs once
	var consumed_buffs: Array[Dictionary] = gs.consume_dungeon_next_battle_buffs()
	ok = _assert(consumed_buffs.size() == 1 and gs.active_dungeon["next_battle_buffs"].is_empty(), "Next battle buffs consumed cleanly") and ok

	gs.active_dungeon["player_pos"] = [7, 3] # Safe room R
	gs.save_dungeon_checkpoint()
	gs.active_dungeon["pending_encounter_id"] = "sub_boss"
	gs.active_dungeon["pending_encounter_tile"] = "11,7"
	gs.active_dungeon["pending_is_boss"] = true

	var bp_pre_defeat: int = kyle.bp
	var lose_res: Dictionary = gs.record_battle_defeat(boss_enc)
	ok = _assert(int(lose_res["bp_gained"]) == 45 and kyle.bp == bp_pre_defeat + 45, "Boss defeat grants +45 BP per character") and ok
	ok = _assert(gs.restore_dungeon_checkpoint(), "Restoring checkpoint should succeed") and ok
	ok = _assert(kyle.bp == bp_pre_defeat + 45, "Restoring checkpoint MUST preserve personal BP earned from defeat") and ok

	# Simulate Boss victory -> unique drop added + dungeon marked completed
	gs.active_dungeon["pending_encounter_id"] = "sub_boss"
	gs.active_dungeon["pending_encounter_tile"] = "11,7"
	gs.active_dungeon["pending_is_boss"] = true
	var win_res: Dictionary = gs.record_dungeon_battle_victory([k_st], boss_enc)
	ok = _assert(gs.equipment_inventory.has("boss_tyrant_gauntlet"), "Subway boss must drop boss_tyrant_gauntlet") and ok
	ok = _assert(gs.completed_dungeon_ids.has("dungeon_subway"), "Completed dungeon should be recorded") and ok
	ok = _assert(int(win_res["bp_gained"]) == 90, "Boss win grants 90 BP per character") and ok

	# JSON Save & Reload verification (Save Version 3)
	gs.save_to_disk()
	var gs2 = GameStateScript.new()
	ok = _assert(gs2.load_from_disk(), "Loading saved v3 JSON must succeed") and ok
	ok = _assert(gs2.roster[0].bp == gs.roster[0].bp and gs2.credits == gs.credits, "Reloaded personal BP and Credits must match") and ok
	ok = _assert(gs2.roster[0].mastered_jobs.has("riot_guard"), "Reloaded mastered_jobs must persist") and ok
	ok = _assert(gs2.equipment_inventory.has("boss_tyrant_gauntlet"), "Reloaded inventory must keep unique Boss drop") and ok
	ok = _assert(gs2.roster[1].learned_skill_ids.has("first_aid"), "Reloaded Linche must retain cross-job learned skill") and ok
	ok = _assert(gs2.has_discovered_event_choice("vending_machine", "coins"), "Reloaded save must remember discovered event choice") and ok

	gs2.reset_to_defaults(true)
	gs.free()
	gs2.free()

	if ok:
		print("PHASE4_RPG_TESTS_PASSED")
		quit(0)
	else:
		print("PHASE4_RPG_TESTS_FAILED")
		quit(1)
