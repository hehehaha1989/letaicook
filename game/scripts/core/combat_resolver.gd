class_name CombatResolver
extends RefCounted


static func _collect_bonuses(unit: UnitState, is_initiating: bool, is_counter: bool, distance: int) -> Dictionary:
	var bonuses: Dictionary = {
		"atk": 0,
		"def": 0,
		"hit": 0,
		"crit": 0,
		"avo": 0,
		"spd": 0,
		"names": [],
	}
	for m in unit.data.masteries:
		if distance < m.min_distance:
			continue
		var active: bool = false
		match m.trigger:
			MasteryData.Trigger.TRIGGER_ALWAYS:
				active = true
			MasteryData.Trigger.TRIGGER_ON_ATTACK:
				active = is_initiating
			MasteryData.Trigger.TRIGGER_ON_DEFEND:
				active = not is_initiating
			MasteryData.Trigger.TRIGGER_ON_COUNTER:
				active = is_counter
			MasteryData.Trigger.TRIGGER_ON_KILL:
				active = false
		if active:
			bonuses["atk"] = int(bonuses["atk"]) + m.atk_bonus
			bonuses["def"] = int(bonuses["def"]) + m.def_bonus
			bonuses["hit"] = int(bonuses["hit"]) + m.hit_bonus
			bonuses["crit"] = int(bonuses["crit"]) + m.crit_bonus
			bonuses["avo"] = int(bonuses["avo"]) + m.avo_bonus
			bonuses["spd"] = int(bonuses["spd"]) + m.spd_bonus
			var names: Array = bonuses["names"]
			names.append(m.display_name)
	return bonuses


static func _compute_strike_stats(
	striker: UnitState,
	target: UnitState,
	striker_initiating: bool,
	striker_counter: bool,
	distance: int,
	grid_map: GridMapData
) -> Dictionary:
	var atk_bonus: Dictionary = _collect_bonuses(striker, striker_initiating, striker_counter, distance)
	var def_bonus: Dictionary = _collect_bonuses(target, not striker_initiating, false, distance)

	var terrain_def: int = grid_map.get_def_bonus(target.grid_pos)
	var terrain_avo: int = grid_map.get_avo_bonus(target.grid_pos)

	var raw_dmg: int = (striker.data.atk + int(atk_bonus["atk"])) - (target.data.def + terrain_def + int(def_bonus["def"]))
	var dmg: int = maxi(1, raw_dmg)
	var hit: int = clampi(75 + striker.data.skl * 2 - target.data.spd * 2 - terrain_avo + int(atk_bonus["hit"]) - int(def_bonus["avo"]), 5, 100)
	var crit: int = clampi(striker.data.skl - 2 + int(atk_bonus["crit"]), 0, 100)

	return {
		"damage": dmg,
		"hit": hit,
		"crit": crit,
		"eff_spd": striker.data.spd + int(atk_bonus["spd"]),
		"mastery_names": atk_bonus["names"],
		"target_mastery_names": def_bonus["names"],
	}


static func compute_forecast(attacker: UnitState, defender: UnitState, grid_map: GridMapData) -> Dictionary:
	var dist: int = GridMapData.manhattan(attacker.grid_pos, defender.grid_pos)
	var atk_stats: Dictionary = _compute_strike_stats(attacker, defender, true, false, dist, grid_map)

	var can_counter: bool = dist >= defender.data.min_attack_range and dist <= defender.data.max_attack_range
	var def_stats: Dictionary = {}
	if can_counter:
		def_stats = _compute_strike_stats(defender, attacker, false, true, dist, grid_map)
	else:
		def_stats = {
			"damage": 0,
			"hit": 0,
			"crit": 0,
			"eff_spd": defender.data.spd,
			"mastery_names": [],
			"target_mastery_names": [],
		}

	var attacker_double: bool = (int(atk_stats["eff_spd"]) - int(def_stats["eff_spd"])) >= 4
	var defender_double: bool = can_counter and ((int(def_stats["eff_spd"]) - int(atk_stats["eff_spd"])) >= 4)

	return {
		"distance": dist,
		"attacker_damage": int(atk_stats["damage"]),
		"attacker_hit": int(atk_stats["hit"]),
		"attacker_crit": int(atk_stats["crit"]),
		"attacker_double": attacker_double,
		"attacker_masteries": atk_stats["mastery_names"],
		"defender_can_counter": can_counter,
		"defender_damage": int(def_stats["damage"]),
		"defender_hit": int(def_stats["hit"]),
		"defender_crit": int(def_stats["crit"]),
		"defender_double": defender_double,
		"defender_masteries": def_stats["mastery_names"],
	}


static func _has_refresh_on_kill(unit: UnitState) -> String:
	for m in unit.data.masteries:
		if m.trigger == MasteryData.Trigger.TRIGGER_ON_KILL and m.refresh_on_kill:
			return m.display_name
	return ""


static func _execute_single_strike(
	striker: UnitState,
	target: UnitState,
	damage: int,
	hit: int,
	crit: int,
	rng: RandomNumberGenerator
) -> Dictionary:
	var hit_roll: int = rng.randi_range(1, 100)
	var did_hit: bool = hit_roll <= hit
	var did_crit: bool = false
	var actual_dmg: int = 0

	if did_hit:
		var crit_roll: int = rng.randi_range(1, 100)
		did_crit = crit_roll <= crit
		actual_dmg = damage * 2 if did_crit else damage
		target.hp = maxi(0, target.hp - actual_dmg)

	return {
		"attacker": striker,
		"defender": target,
		"hit": did_hit,
		"crit": did_crit,
		"damage": actual_dmg,
		"target_hp_after": target.hp,
	}


static func resolve_combat(
	attacker: UnitState,
	defender: UnitState,
	grid_map: GridMapData,
	rng: RandomNumberGenerator
) -> Dictionary:
	var forecast: Dictionary = compute_forecast(attacker, defender, grid_map)
	var steps: Array[Dictionary] = []

	# 1. Attacker initial strike
	steps.append(_execute_single_strike(
		attacker,
		defender,
		int(forecast["attacker_damage"]),
		int(forecast["attacker_hit"]),
		int(forecast["attacker_crit"]),
		rng
	))

	# 2. Defender counterattack (if alive and in range)
	if defender.is_alive() and bool(forecast["defender_can_counter"]):
		steps.append(_execute_single_strike(
			defender,
			attacker,
			int(forecast["defender_damage"]),
			int(forecast["defender_hit"]),
			int(forecast["defender_crit"]),
			rng
		))

	# 3. Follow-up strike
	if attacker.is_alive() and defender.is_alive() and bool(forecast["attacker_double"]):
		steps.append(_execute_single_strike(
			attacker,
			defender,
			int(forecast["attacker_damage"]),
			int(forecast["attacker_hit"]),
			int(forecast["attacker_crit"]),
			rng
		))
	elif attacker.is_alive() and defender.is_alive() and bool(forecast["defender_double"]):
		steps.append(_execute_single_strike(
			defender,
			attacker,
			int(forecast["defender_damage"]),
			int(forecast["defender_hit"]),
			int(forecast["defender_crit"]),
			rng
		))

	var refreshed: bool = false
	var refresh_mastery_name: String = ""
	if attacker.is_alive() and not defender.is_alive() and not attacker.refreshed_this_turn:
		refresh_mastery_name = _has_refresh_on_kill(attacker)
		if refresh_mastery_name != "":
			attacker.refreshed_this_turn = true
			attacker.has_acted = false
			refreshed = true

	return {
		"forecast": forecast,
		"steps": steps,
		"refreshed_attacker": refreshed,
		"refresh_mastery_name": refresh_mastery_name,
	}
