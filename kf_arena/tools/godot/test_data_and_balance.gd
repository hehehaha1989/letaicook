extends SceneTree

## Test Suite 1 (V4): 8 Perks, 24 Weapons, Freelancer Hybrid Tier, 5 Conversion Kits,
## Lv.1->25 Deep XP Curve, Prestige P0->P5 Ascension, Unique Class Relics & SaveManager v2.

var _fails: int = 0

func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_fails += 1
		push_error("ASSERT_FAIL: " + msg)

func _initialize() -> void:
	print("=== TEST: data_and_balance (V4) ===")
	# 1. Verify 8 Perks & 24 Weapons & Lv.25 / P5 config
	_assert(PerkCatalog.PERK_ORDER.size() == 8, "Expected 8 perks")
	_assert(WeaponCatalog.WEAPON_ORDER.size() == 24, "Expected 24 weapons")
	_assert(PerkCatalog.MAX_PERK_LEVEL == 25, "Expected MAX_PERK_LEVEL == 25")
	_assert(PerkCatalog.MAX_PRESTIGE == 5, "Expected MAX_PRESTIGE == 5")
	_assert(PerkCatalog.xp_for_level(25) > 25000, "Expected deep XP gap for Lv.25 (got %d)" % PerkCatalog.xp_for_level(25))
	for pid in PerkCatalog.PERK_ORDER:
		var p := PerkCatalog.get_perk(pid)
		var sig := String(p["signature_weapon"])
		_assert(WeaponCatalog.get_all_weapons().has(sig), "Signature weapon missing for " + pid)
		_assert((p["talents"] as Dictionary).size() == 5, "Expected 5 talent tiers for " + pid)
		_assert(MetaCatalog.get_class_relics().has(pid), "Unique Class Relic missing for " + pid)

	# 2. Verify Signature vs Freelancer Hybrid vs Off-Perk Hierarchy (off_perk < freelancer < signature!)
	var med_on := WeaponCatalog.resolve_effective_weapon_stats("med_dart_pistol", "medic", 1, [])
	var med_fl := WeaponCatalog.resolve_effective_weapon_stats("med_dart_pistol", "freelancer", 1, [])
	var med_off := WeaponCatalog.resolve_effective_weapon_stats("med_dart_pistol", "breacher", 1, [])
	_assert(String(med_on["proficiency_tier"]) == "signature", "med_dart should be signature for medic")
	_assert(String(med_fl["proficiency_tier"]) == "hybrid", "med_dart should be hybrid for freelancer")
	_assert(String(med_off["proficiency_tier"]) == "off_perk_signature", "med_dart should be off-perk for breacher")
	_assert(float(med_off["heal_amount"]) < float(med_fl["heal_amount"]) and float(med_fl["heal_amount"]) < float(med_on["heal_amount"]),
		"Freelancer heal must sit strictly between off-perk and signature (off=%.1f fl=%.1f on=%.1f)" % [float(med_off["heal_amount"]), float(med_fl["heal_amount"]), float(med_on["heal_amount"])])

	var sg_on := WeaponCatalog.resolve_effective_weapon_stats("pocket_shotgun", "breacher", 1, [])
	var sg_fl := WeaponCatalog.resolve_effective_weapon_stats("pocket_shotgun", "freelancer", 1, [])
	var sg_off := WeaponCatalog.resolve_effective_weapon_stats("pocket_shotgun", "medic", 1, [])
	_assert(float(sg_off["damage"]) < float(sg_fl["damage"]) and float(sg_fl["damage"]) < float(sg_on["damage"]),
		"Freelancer pocket_shotgun dmg must sit strictly between off-perk & signature")
	_assert(float(sg_off["range"]) < float(sg_fl["range"]) and float(sg_fl["range"]) <= float(sg_on["range"]),
		"Freelancer pocket_shotgun range must sit between off-perk & signature")

	var kat_on := WeaponCatalog.resolve_effective_weapon_stats("katana_blade", "berserker", 1, [])
	var kat_fl := WeaponCatalog.resolve_effective_weapon_stats("katana_blade", "freelancer", 1, [])
	var kat_off := WeaponCatalog.resolve_effective_weapon_stats("katana_blade", "medic", 1, [])
	_assert(float(kat_off["damage"]) < float(kat_fl["damage"]) and float(kat_fl["damage"]) < float(kat_on["damage"]),
		"Freelancer katana dmg must sit strictly between off-perk & berserker")

	var fl_on := WeaponCatalog.resolve_effective_weapon_stats("hand_flamer", "pyro", 1, [])
	var fl_off := WeaponCatalog.resolve_effective_weapon_stats("hand_flamer", "phantom", 1, [])
	_assert(bool(fl_on["ground_fire"]) == true, "Pyro hand_flamer should enable ground fire")
	_assert(bool(fl_off["ground_fire"]) == false, "Non-Pyro hand_flamer should NOT enable ground fire")

	# 3. Verify 4-track Gunsmith + 5 Conversion Kits
	var base_ar := WeaponCatalog.resolve_effective_weapon_stats("tactical_ar", "marksman", 1, [], {})
	var mod_ar := WeaponCatalog.resolve_effective_weapon_stats("tactical_ar", "marksman", 1, [], {"barrel": 3, "magazine": 3, "optic": 3, "core_mod": 3, "kit": "incendiary_kit"})
	_assert(float(mod_ar["damage"]) > float(base_ar["damage"]) * 1.25, "Barrel Lv3 should boost AR damage")
	_assert(float(mod_ar["burn_dps"]) >= 14.0, "Incendiary kit should add >=14 burn DPS")
	var vamp_ar := WeaponCatalog.resolve_effective_weapon_stats("tactical_ar", "marksman", 1, [], {"kit": "vampiric_kit"})
	_assert(float(vamp_ar["kit_vamp_heal"]) >= 4.0 and float(vamp_ar["kit_vamp_armor"]) >= 3.0, "Vampiric kit should grant heal/armor on kill")
	var pierce_ar := WeaponCatalog.resolve_effective_weapon_stats("tactical_ar", "marksman", 1, [], {"kit": "pierce_kit"})
	_assert(float(pierce_ar["kit_armor_pierce"]) >= 0.25 and float(pierce_ar["penetration"]) >= float(base_ar["penetration"]) + 1.9, "Pierce kit should boost pen & armor pierce")
	var oc_ar := WeaponCatalog.resolve_effective_weapon_stats("tactical_ar", "marksman", 1, [], {"kit": "overclock_kit"})
	_assert(float(oc_ar["kit_oc_bonus"]) >= 0.25 and float(oc_ar["fire_rate"]) > float(base_ar["fire_rate"]) * 1.12, "Overclock kit should boost fire rate & OC gain")

	# 4. Economy, Prestige Match Bonuses, Kit Installation & 1000:1 Core Exchange
	var econ := EconomyManager.new()
	econ.init_match("berserker", 5, ["bz_vampire"], {"bonus_start_cash": 150, "bonus_hp": 8, "bonus_armor": 8, "bonus_start_armor": 10}, 2)
	# Base 450 + meta 150 + Prestige P2 (2*120=240) = 840!
	_assert(econ.cash == 840, "Starting cash should include meta + P2 prestige bonus (expected 840, got %d)" % econ.cash)
	_assert(econ.owned_weapons.has("katana_blade"), "Berserker should start with katana_blade")
	_assert(int(econ.owned_weapons["katana_blade"]["mods"]["barrel"]) == 1, "Prestige P2 should grant starter Barrel Lv.1")
	_assert(econ.grenades == 4 and econ.max_grenades == 6, "Prestige P1+ should grant +1 grenade")
	econ.award_kill(5000, false)
	_assert(econ.buy_weapon("arc_tesla_rifle"), "Should afford arc_tesla_rifle")
	_assert(econ.install_conversion_kit("arc_tesla_rifle", "vampiric_kit"), "Should install vampiric_kit")
	_assert(String(econ.owned_weapons["arc_tesla_rifle"]["mods"]["kit"]) == "vampiric_kit", "Kit should persist in owned_weapons")
	var ex := econ.convert_cash_to_cores(2500, 0)
	_assert(int(ex["base_cores"]) == 2 and int(ex["spent_cash"]) == 2000 and int(ex["remaining_cash"]) == 500, "1000:1 conversion math failed")

	# 5. Isolated SaveManager v2: Lv.25 Prestige Ascension & Unique Class Relics round-trip
	var save_node = load("res://scripts/core/save_manager.gd").new()
	save_node.save_path = "user://kf_arena_test_temp.json"
	save_node._init_defaults()
	save_node.reset_save_for_test()
	_assert(not save_node.can_prestige_perk("berserker"), "Lv.1 perk must NOT be able to prestige")
	save_node.add_perk_xp("berserker", 600)
	_assert(save_node.get_perk_level("berserker") >= 3, "Berserker should reach >= Lv.3 from 600 XP")
	_assert(save_node.set_perk_talent("berserker", 3, "bz_skirmisher"), "Should pick Lv.3 talent")
	save_node.add_perk_xp("berserker", PerkCatalog.xp_for_level(25))
	_assert(save_node.get_perk_level("berserker") == 25, "Berserker should cap at Lv.25")
	_assert(save_node.can_prestige_perk("berserker"), "Lv.25 perk must be able to prestige")
	var cores_before: int = save_node.vault_cores
	var pr_res: Dictionary = save_node.prestige_perk("berserker")
	_assert(bool(pr_res["ok"]) and int(pr_res["new_prestige"]) == 1 and int(pr_res["cores_awarded"]) == 15, "Prestige P0->P1 failed")
	_assert(save_node.get_perk_level("berserker") == 1 and save_node.get_perk_prestige("berserker") == 1, "Prestige must reset level to 1 and increment rank")
	_assert(save_node.vault_cores == cores_before + 15, "Prestige must award +15 Vault Cores jackpot")
	_assert(save_node.upgrade_global_meta("meta_hp"), "Should upgrade global meta_hp")
	_assert(save_node.upgrade_class_relic("berserker"), "Should upgrade unique Berserker class relic")
	save_node.write_save()

	var save_reload = load("res://scripts/core/save_manager.gd").new()
	save_reload.save_path = "user://kf_arena_test_temp.json"
	save_reload._init_defaults()
	save_reload.load_save()
	_assert(save_reload.get_perk_prestige("berserker") == 1, "Prestige rank should persist")
	_assert(save_reload.get_class_relic_level("berserker") == 1, "Class relic level should persist")
	_assert(int(save_reload.global_meta_levels["meta_hp"]) == 1, "Global meta should persist")
	if FileAccess.file_exists("user://kf_arena_test_temp.json"):
		DirAccess.remove_absolute("user://kf_arena_test_temp.json")
	save_node.free()
	save_reload.free()

	if _fails == 0:
		print("DATA_AND_BALANCE_TESTS_PASSED")
		quit(0)
	else:
		print("DATA_AND_BALANCE_TESTS_FAILED count=%d" % _fails)
		quit(1)
