extends SceneTree

const GameStateScript := preload("res://scripts/core/game_state.gd")
const JobCatalogScript := preload("res://scripts/core/job_catalog.gd")
const SkillCatalogScript := preload("res://scripts/core/skill_catalog.gd")
const MasteryCatalogScript := preload("res://scripts/core/mastery_catalog.gd")
const SynergyCatalogScript := preload("res://scripts/core/synergy_catalog.gd")
const ItemCatalogScript := preload("res://scripts/core/item_catalog.gd")
const CalendarCatalogScript := preload("res://scripts/core/calendar_catalog.gd")
const CombatResolverScript := preload("res://scripts/core/combat_resolver.gd")
const UnitStateScript := preload("res://scripts/core/unit_state.gd")
const RosterFactoryScript := preload("res://scripts/core/roster_factory.gd")


func _assert(cond: bool, msg: String) -> bool:
	if not cond:
		push_error("ASSERTION FAILED: " + msg)
		print("FAIL: " + msg)
		return false
	return true


func _init() -> void:
	var ok: bool = true

	# 1. Verify 30-Job DAG Tree integrity (10 Tier-1 Base Jobs + 20 Tier-2 Promoted Subclasses)
	ok = _assert(JobCatalogScript.BASE_JOB_ORDER.size() == 10, "Must have exactly 10 base jobs, got %d" % JobCatalogScript.BASE_JOB_ORDER.size()) and ok
	ok = _assert(JobCatalogScript.PROMOTED_JOB_ORDER.size() == 20, "Must have exactly 20 promoted subclasses, got %d" % JobCatalogScript.PROMOTED_JOB_ORDER.size()) and ok
	ok = _assert(JobCatalogScript.JOB_ORDER.size() == 30, "Total jobs must be 30, got %d" % JobCatalogScript.JOB_ORDER.size()) and ok

	for bkey in JobCatalogScript.BASE_JOB_ORDER:
		var bjd: JobData = JobCatalogScript.get_job(bkey)
		ok = _assert(bjd != null and bjd.tier == 1, "Base job %s must exist with tier 1" % bkey) and ok
		ok = _assert(bjd.branch_job_keys.size() == 2, "Base job %s must fork into 2 promoted branches" % bkey) and ok
		ok = _assert(ResourceLoader.exists(bjd.icon_path), "Base job %s icon must exist: %s" % [bkey, bjd.icon_path]) and ok
		ok = _assert(bjd.skill_ids.size() == 4 and bjd.mastery_ids.size() == 3, "Base job %s should have 4 skills & 3 masteries" % bkey) and ok
		for sid in bjd.skill_ids:
			ok = _assert(SkillCatalogScript.get_skill(sid) != null, "Skill %s for %s must exist" % [sid, bkey]) and ok
		for mid in bjd.mastery_ids:
			var m: MasteryData = MasteryCatalogScript.get_mastery(mid)
			ok = _assert(m != null and not m.tags.is_empty(), "Mastery %s for %s must exist and have synergy tags" % [mid, bkey]) and ok
		for ckey in bjd.branch_job_keys:
			var cjd: JobData = JobCatalogScript.get_job(ckey)
			ok = _assert(cjd != null and cjd.tier == 2 and cjd.parent_job_key == bkey, "Promoted job %s must link to parent %s" % [ckey, bkey]) and ok
			ok = _assert(cjd.get_weapon_family() == bkey, "Promoted job %s must inherit weapon family %s" % [ckey, bkey]) and ok
			ok = _assert(ResourceLoader.exists(cjd.icon_path), "Promoted job %s icon must exist: %s" % [ckey, cjd.icon_path]) and ok
			ok = _assert(cjd.skill_ids.size() == 3 and cjd.mastery_ids.size() == 2, "Promoted job %s should have 3 skills & 2 masteries" % ckey) and ok
			for sid in cjd.skill_ids:
				ok = _assert(SkillCatalogScript.get_skill(sid) != null, "Promoted skill %s must exist" % sid) and ok
			for mid in cjd.mastery_ids:
				var pm: MasteryData = MasteryCatalogScript.get_mastery(mid)
				ok = _assert(pm != null and not pm.tags.is_empty(), "Promoted mastery %s must exist and have tags" % mid) and ok

	# 2. Verify Extended JLv.1 -> JLv.10 + Level-Up Stat-Delta Snapshot + Promotion Gate + Weapon Inheritance
	var gs = GameStateScript.new()
	gs.reset_to_defaults(true)
	var kyle: UnitData = gs.roster[0]
	var linche: UnitData = gs.roster[1]

	# Promotion must be locked before JLv.5 & Lv.3
	ok = _assert(not gs.switch_unit_job(kyle, "riot_bulwark"), "Kyle cannot promote to riot_bulwark at Lv.1 JLv.1") and ok

	# Level Kyle up to Lv.3 and riot_guard to JLv.5, verifying detailed stat delta snapshots!
	var snap_before: Dictionary = kyle.get_eff_stats_snapshot()
	var exp_res: Dictionary = kyle.add_exp_detailed(210) # Lv.1 -> Lv.3
	var jexp_res: Dictionary = kyle.add_job_exp_detailed(340) # 60+75+90+105 = 330 -> JLv.5!
	ok = _assert(int(exp_res["levels_gained"]) == 2 and kyle.level == 3, "Kyle must reach Lv.3") and ok
	ok = _assert(int(jexp_res["jlevels_gained"]) == 4 and kyle.get_job_level("riot_guard") == 5, "Kyle riot_guard must reach JLv.5") and ok
	ok = _assert(bool(jexp_res["jlv5_triggered"]) and (jexp_res["unlocked_promotions"] as Array).size() == 2, "Reaching JLv.5 must trigger milestone & list 2 unlocked promotions") and ok
	var rec: Dictionary = gs._build_unit_level_up_record(kyle, exp_res, jexp_res, "测试晋升")
	ok = _assert(int(rec["total_delta_points"]) > 0 and int(rec["stat_after"]["hp"]) > int(snap_before["hp"]), "LevelUpRecord must report exact positive stat deltas") and ok

	# Give Kyle heavy_tonfa, then promote to riot_bulwark -> must KEEP heavy_tonfa and also be able to equip T4 rg_master_aegis!
	gs.buy_and_equip_item("heavy_tonfa", kyle)
	kyle.dp = 100
	ok = _assert(gs.switch_unit_job(kyle, "riot_bulwark"), "Kyle must promote to riot_bulwark once Lv.3 + JLv.5 + 60 DP met") and ok
	ok = _assert(kyle.dp == 40, "First promotion deducts 60 DP on non-Wednesday") and ok
	ok = _assert(kyle.weapon_id == "heavy_tonfa", "Promoted riot_bulwark MUST seamlessly keep parent riot_guard weapon heavy_tonfa!") and ok
	ok = _assert(gs.can_unit_equip_item(kyle, "rg_master_aegis"), "Promoted riot_bulwark must be able to equip T4 rg_master_aegis") and ok

	# Switch to new base jobs drone_pilot & parkour_coach and verify auto-starter weapons
	ok = _assert(gs.switch_unit_job(linche, "drone_pilot") and linche.weapon_id == "dp_mini_controller", "Switching to drone_pilot grants dp_mini_controller") and ok
	ok = _assert(gs.switch_unit_job(linche, "parkour_coach") and linche.weapon_id == "pk_grip_gloves", "Switching to parkour_coach grants pk_grip_gloves") and ok

	# 3. Verify Troubleshooter Mastery Set Synergies in CombatResolver & UnitState
	kyle.masteries.clear()
	kyle.masteries.append(MasteryCatalogScript.get_mastery("iron_guard")) # [guard]
	kyle.masteries.append(MasteryCatalogScript.get_mastery("street_vamp")) # [brawl]
	var active_syns: Array[Dictionary] = kyle.get_active_synergies()
	var has_juggernaut: bool = false
	for s in active_syns:
		if str(s["id"]) == "syn_hybrid_juggernaut":
			has_juggernaut = true
	ok = _assert(has_juggernaut, "Equipping guard + brawl masteries must activate hybrid synergy 【★ 不动明王】") and ok

	var demo_map: GridMapData = RosterFactoryScript.create_demo_map()
	var k_st = UnitStateScript.new(kyle, Vector2i(2, 2))
	k_st.shield = 0
	k_st.apply_turn_start_regen()
	ok = _assert(k_st.shield >= 3, "【★ 不动明王】 synergy must grant +3 shield at turn start") and ok

	# 4. Verify Calendar Economy: Weekdays, Time Slots, Weather, Morale, Tea Party, Sunday Picnic, Bounties & v5 Save/Load
	gs.reset_to_defaults(true)
	ok = _assert(gs.active_bounties.size() == 3, "Game starts with 3 active timed urban bounties") and ok

	# Tuesday BP discount (-15%)
	gs.day = 2 # Tuesday
	var tue_cost: int = gs.get_bp_training_cost(gs.roster[0], "hp")
	ok = _assert(tue_cost == 13, "Tuesday Dojo Day should discount 15 BP -> 13 BP, got %d" % tue_cost) and ok

	# Wednesday DP discount (-15%)
	gs.day = 3 # Wednesday
	ok = _assert(gs.get_effective_dp_cost(60) == 51, "Wednesday Salon Day should discount 60 DP -> 51 DP") and ok

	# Evening Tea Party -> HIGH morale + +30% DP bonus (+39 DP)
	gs.day = 1
	gs.time_slot = 1 # Evening
	var dp_pre_tea: int = gs.roster[1].dp
	var tea_res: Dictionary = gs.host_club_tea_party(gs.roster[0])
	ok = _assert(int(tea_res["dp_gained"]) == 39, "Evening tea party must give +30%% DP (39)") and ok
	ok = _assert(gs.morale == CalendarCatalogScript.Morale.HIGH, "Tea party must raise squad morale to HIGH") and ok
	ok = _assert(gs.roster[1].dp >= dp_pre_tea + 39, "Allies must receive tea party DP") and ok

	# 3 consecutive strenuous slots in a day trigger TIRED (all-nighter fatigue); rest_until_next_day recovers to NORMAL
	gs.day = 2
	gs.time_slot = 0
	gs.consecutive_work_slots = 0
	gs.morale = CalendarCatalogScript.Morale.NORMAL
	gs.advance_time(true)
	gs.advance_time(true)
	gs.advance_time(true)
	ok = _assert(gs.morale == CalendarCatalogScript.Morale.TIRED, "3 consecutive strenuous actions must trigger TIRED fatigue") and ok
	gs.rest_until_next_day()
	ok = _assert(gs.morale == CalendarCatalogScript.Morale.NORMAL and gs.time_slot == 0, "Resting until next day recovers TIRED -> NORMAL and resets slot to 0") and ok

	# Sunday free picnic
	gs.day = 7 # Sunday
	ok = _assert(gs.can_do_sunday_picnic(), "Sunday must enable free picnic") and ok
	var pic_res: Dictionary = gs.do_sunday_picnic()
	ok = _assert(not pic_res.is_empty() and gs.morale == CalendarCatalogScript.Morale.HIGH and not gs.can_do_sunday_picnic(), "Sunday picnic grants HIGH morale and is once per Sunday") and ok

	# Bounty completion & claim + v5 save/load round-trip
	var target_b: Dictionary = gs.active_bounties[0]
	var b_uid: String = str(target_b["uid"])
	var b_kind: String = str(target_b["kind"])
	var b_tgt: int = int(target_b["target"])
	gs.increment_bounty_progress(b_kind, b_tgt)
	ok = _assert(gs.get_claimable_bounty_count() >= 1, "Completed bounty must be claimable") and ok
	var c_pre_claim: int = gs.credits
	var claim_res: Dictionary = gs.claim_bounty(b_uid)
	ok = _assert(not claim_res.is_empty() and gs.credits == c_pre_claim + int(claim_res["credits"]), "Claiming bounty must award credits") and ok
	ok = _assert(gs.active_bounties.size() == 3, "Claiming a bounty should refill to 3 active bounties") and ok

	# Save Version 5 round-trip
	gs.save_to_disk()
	var gs2 = GameStateScript.new()
	ok = _assert(gs2.load_from_disk(), "Loading SAVE_VERSION = 5 must succeed") and ok
	ok = _assert(gs2.day == gs.day and gs2.morale == gs.morale and gs2.weather_id == gs.weather_id, "Calendar day/morale/weather must persist across save/load") and ok
	ok = _assert(gs2.active_bounties.size() == 3, "Active bounties must persist across save/load") and ok

	gs2.reset_to_defaults(true)
	gs.free()
	gs2.free()

	if ok:
		print("PHASE6_SYSTEMS_TESTS_PASSED")
		quit(0)
	else:
		print("PHASE6_SYSTEMS_TESTS_FAILED")
		quit(1)
