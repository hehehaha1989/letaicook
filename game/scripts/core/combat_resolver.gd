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
		"mp_on_attack": 0,
		"lifesteal_pct": 0.0,
		"heal_bonus_pct": 0,
		"aoe_dmg_bonus": 0,
		"ignore_def_pct": 0.0,
		"names": [],
	}
	var all_masteries: Array[MasteryData] = unit.data.get_all_active_masteries()
	var is_low_hp: bool = unit.hp > 0 and unit.hp * 2 <= unit.data.get_eff_max_hp()

	for m in all_masteries:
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
			bonuses["mp_on_attack"] = int(bonuses["mp_on_attack"]) + m.mp_on_attack
			bonuses["lifesteal_pct"] = float(bonuses["lifesteal_pct"]) + m.lifesteal_pct
			bonuses["heal_bonus_pct"] = int(bonuses["heal_bonus_pct"]) + m.heal_bonus_pct
			bonuses["aoe_dmg_bonus"] = int(bonuses["aoe_dmg_bonus"]) + m.aoe_dmg_bonus
			bonuses["ignore_def_pct"] = float(bonuses["ignore_def_pct"]) + m.ignore_def_pct
			if is_low_hp and m.low_hp_atk_bonus > 0:
				bonuses["atk"] = int(bonuses["atk"]) + m.low_hp_atk_bonus
			var names: Array = bonuses["names"]
			names.append(m.display_name)

	# Troubleshooter-style Mastery Set Synergies!
	for syn in unit.data.get_active_synergies():
		var eff: Dictionary = syn.get("effects", {})
		var triggered: bool = false
		for k in ["atk", "def", "hit", "crit", "avo", "spd", "mp_on_attack", "heal_bonus_pct", "aoe_dmg_bonus"]:
			var v: int = int(eff.get(k, 0))
			if v != 0:
				bonuses[k] = int(bonuses[k]) + v
				triggered = true
		if float(eff.get("lifesteal_pct", 0.0)) > 0.0:
			bonuses["lifesteal_pct"] = float(bonuses["lifesteal_pct"]) + float(eff["lifesteal_pct"])
			triggered = true
		if float(eff.get("ignore_def_pct", 0.0)) > 0.0:
			bonuses["ignore_def_pct"] = float(bonuses["ignore_def_pct"]) + float(eff["ignore_def_pct"])
			triggered = true
		if is_initiating:
			if int(eff.get("atk_on_attack", 0)) != 0:
				bonuses["atk"] = int(bonuses["atk"]) + int(eff["atk_on_attack"])
				triggered = true
			if int(eff.get("crit_on_attack", 0)) != 0:
				bonuses["crit"] = int(bonuses["crit"]) + int(eff["crit_on_attack"])
				triggered = true
			if int(eff.get("hit_on_attack", 0)) != 0:
				bonuses["hit"] = int(bonuses["hit"]) + int(eff["hit_on_attack"])
				triggered = true
		else:
			if int(eff.get("def_on_defend", 0)) != 0:
				bonuses["def"] = int(bonuses["def"]) + int(eff["def_on_defend"])
				triggered = true
		if is_counter and int(eff.get("atk_on_counter", 0)) != 0:
			bonuses["atk"] = int(bonuses["atk"]) + int(eff["atk_on_counter"])
			triggered = true
		if distance >= 2:
			if int(eff.get("ranged_hit", 0)) != 0:
				bonuses["hit"] = int(bonuses["hit"]) + int(eff["ranged_hit"])
				triggered = true
			if int(eff.get("ranged_atk", 0)) != 0:
				bonuses["atk"] = int(bonuses["atk"]) + int(eff["ranged_atk"])
				triggered = true
		if triggered:
			var names: Array = bonuses["names"]
			names.append("✦" + str(syn.get("name", "共鸣")))

	# Calendar Weather / Morale Battle Modifiers
	if not unit.battle_weather_mods.is_empty():
		bonuses["hit"] = int(bonuses["hit"]) + int(unit.battle_weather_mods.get("hit_bonus", 0))
		bonuses["avo"] = int(bonuses["avo"]) + int(unit.battle_weather_mods.get("avo_bonus", 0))
		bonuses["crit"] = int(bonuses["crit"]) + int(unit.battle_weather_mods.get("crit_bonus", 0))

	return bonuses


static func _compute_strike_stats(
	striker: UnitState,
	target: UnitState,
	striker_initiating: bool,
	striker_counter: bool,
	distance: int,
	grid_map: GridMapData,
	skill: SkillData = null
) -> Dictionary:
	var atk_bonus: Dictionary = _collect_bonuses(striker, striker_initiating, striker_counter, distance)
	var def_bonus: Dictionary = _collect_bonuses(target, not striker_initiating, false, distance)

	var terrain_def: int = 0 if (skill != null and skill.ignore_cover) else grid_map.get_def_bonus(target.grid_pos)
	var terrain_avo: int = 0 if (skill != null and skill.ignore_cover) else grid_map.get_avo_bonus(target.grid_pos)

	var striker_atk: int = striker.data.get_eff_atk() + striker.get_status_bonus("atk") + int(atk_bonus["atk"])
	var striker_skl: int = striker.data.get_eff_skl()
	var striker_spd: int = striker.data.get_eff_spd() + striker.get_status_bonus("spd") + int(atk_bonus["spd"])

	var target_def: int = maxi(0, target.data.get_eff_def() + target.get_status_bonus("def") + int(def_bonus["def"]))
	var target_spd: int = maxi(0, target.data.get_eff_spd() + target.get_status_bonus("spd"))

	var mult: float = skill.power_mult if skill != null else 1.0
	var flat_dmg: int = skill.flat_power if skill != null else 0
	var aoe_bonus: int = int(atk_bonus["aoe_dmg_bonus"]) if (skill != null and skill.aoe_radius > 0) else 0
	var ign_def_pct: float = clampf((skill.ignore_def_pct if skill != null else 0.0) + float(atk_bonus["ignore_def_pct"]), 0.0, 0.90)
	var eff_target_def: int = int(round(float(target_def) * (1.0 - ign_def_pct))) + terrain_def

	var raw_dmg: int = int(round(float(striker_atk) * mult)) + flat_dmg + aoe_bonus - eff_target_def
	var dmg: int = maxi(1, raw_dmg)

	var skill_hit: int = skill.hit_bonus if skill != null else 0
	var skill_crit: int = skill.crit_bonus if skill != null else 0
	var hit: int = clampi(
		75 + striker_skl * 2 - target_spd * 2 - terrain_avo + striker.data.get_item_hit_bonus() + int(atk_bonus["hit"]) + skill_hit - target.data.get_item_avo_bonus() - int(def_bonus["avo"]),
		5,
		100
	)
	var crit: int = clampi(striker_skl - 2 + striker.data.get_item_crit_bonus() + int(atk_bonus["crit"]) + skill_crit, 0, 100)

	return {
		"damage": dmg,
		"hit": hit,
		"crit": crit,
		"eff_spd": striker_spd,
		"mp_on_attack": int(atk_bonus["mp_on_attack"]),
		"lifesteal_pct": float(atk_bonus["lifesteal_pct"]) + (skill.lifesteal_pct if skill != null else 0.0),
		"mastery_names": atk_bonus["names"],
		"target_mastery_names": def_bonus["names"],
	}


static func compute_forecast(attacker: UnitState, defender: UnitState, grid_map: GridMapData) -> Dictionary:
	var dist: int = GridMapData.manhattan(attacker.grid_pos, defender.grid_pos)
	var atk_stats: Dictionary = _compute_strike_stats(attacker, defender, true, false, dist, grid_map)

	var can_counter: bool = dist >= defender.data.get_eff_min_range() and dist <= defender.data.get_eff_max_range()
	var def_stats: Dictionary = {}
	if can_counter:
		def_stats = _compute_strike_stats(defender, attacker, false, true, dist, grid_map)
	else:
		def_stats = {
			"damage": 0,
			"hit": 0,
			"crit": 0,
			"eff_spd": defender.data.get_eff_spd() + defender.get_status_bonus("spd"),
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
		"attacker_mp_on_attack": int(atk_stats["mp_on_attack"]),
		"attacker_lifesteal": float(atk_stats["lifesteal_pct"]),
		"attacker_masteries": atk_stats["mastery_names"],
		"defender_can_counter": can_counter,
		"defender_damage": int(def_stats["damage"]),
		"defender_hit": int(def_stats["hit"]),
		"defender_crit": int(def_stats["crit"]),
		"defender_double": defender_double,
		"defender_masteries": def_stats["mastery_names"],
	}


static func _has_refresh_on_kill(unit: UnitState) -> String:
	for m in unit.data.get_all_active_masteries():
		if m.trigger == MasteryData.Trigger.TRIGGER_ON_KILL and m.refresh_on_kill:
			return m.display_name
	return ""


static func _apply_damage_with_shield(target: UnitState, raw_damage: int) -> Dictionary:
	var rem: int = maxi(0, raw_damage)
	var absorbed: int = 0
	if target.shield > 0 and rem > 0:
		absorbed = mini(target.shield, rem)
		target.shield -= absorbed
		rem -= absorbed
	target.hp = maxi(0, target.hp - rem)
	return {
		"hp_loss": rem,
		"shield_absorbed": absorbed,
	}


static func _execute_single_strike(
	striker: UnitState,
	target: UnitState,
	damage: int,
	hit: int,
	crit: int,
	rng: RandomNumberGenerator,
	lifesteal_pct: float = 0.0
) -> Dictionary:
	var hp_before: int = target.hp
	var sh_before: int = target.shield
	var hit_roll: int = rng.randi_range(1, 100)
	var did_hit: bool = hit_roll <= hit
	var did_crit: bool = false
	var actual_dmg: int = 0
	var healed_self: int = 0

	if did_hit:
		var crit_roll: int = rng.randi_range(1, 100)
		did_crit = crit_roll <= crit
		actual_dmg = damage * 2 if did_crit else damage
		_apply_damage_with_shield(target, actual_dmg)
		if lifesteal_pct > 0.0 and striker.is_alive():
			var ls_amt: int = maxi(1, int(round(float(actual_dmg) * lifesteal_pct)))
			healed_self = striker.heal_hp(ls_amt)

	return {
		"attacker": striker,
		"defender": target,
		"kind": "damage",
		"hit": did_hit,
		"crit": did_crit,
		"damage": actual_dmg,
		"healed_self": healed_self,
		"attacker_hp_after": striker.hp,
		"target_hp_before": hp_before,
		"target_hp_after": target.hp,
		"target_shield_before": sh_before,
		"target_shield_after": target.shield,
	}


static func resolve_combat(
	attacker: UnitState,
	defender: UnitState,
	grid_map: GridMapData,
	rng: RandomNumberGenerator
) -> Dictionary:
	var forecast: Dictionary = compute_forecast(attacker, defender, grid_map)
	var steps: Array[Dictionary] = []
	var ls_pct: float = float(forecast.get("attacker_lifesteal", 0.0))

	# 1. Attacker initial strike
	steps.append(_execute_single_strike(
		attacker,
		defender,
		int(forecast["attacker_damage"]),
		int(forecast["attacker_hit"]),
		int(forecast["attacker_crit"]),
		rng,
		ls_pct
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
			rng,
			ls_pct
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

	if attacker.is_alive():
		attacker.restore_mp(1 + int(forecast.get("attacker_mp_on_attack", 0)))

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


# ==============================================================================
# Phase 4 Active Skills & Consumables Resolution
# ==============================================================================

static func get_effective_mp_cost(unit: UnitState, skill: SkillData) -> int:
	if unit == null or skill == null:
		return 0
	var reduction: int = 0
	for m in unit.data.get_all_active_masteries():
		reduction += m.mp_cost_reduction
	for syn in unit.data.get_active_synergies():
		reduction += int((syn.get("effects", {}) as Dictionary).get("mp_cost_reduction", 0))
	return maxi(1, skill.mp_cost - reduction) if skill.mp_cost > 0 else 0


static func can_use_skill(unit: UnitState, skill: SkillData) -> bool:
	if unit == null or skill == null or not unit.is_alive():
		return false
	return unit.mp >= get_effective_mp_cost(unit, skill)


static func get_skill_aoe_tiles(center: Vector2i, radius: int, grid_map: GridMapData) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for y in range(grid_map.height):
		for x in range(grid_map.width):
			var p := Vector2i(x, y)
			if GridMapData.manhattan(center, p) <= radius and grid_map.get_terrain(p) != GridMapData.Terrain.TERRAIN_WALL:
				tiles.append(p)
	return tiles


static func get_skill_target_tiles(
	caster: UnitState,
	skill: SkillData,
	grid_map: GridMapData,
	all_units: Array[UnitState]
) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	if caster == null or skill == null:
		return tiles

	if skill.target_type == SkillData.TargetType.SELF or skill.target_type == SkillData.TargetType.ALLY_ALL:
		tiles.append(caster.grid_pos)
		return tiles

	if skill.target_type == SkillData.TargetType.ENEMY_AOE:
		for y in range(grid_map.height):
			for x in range(grid_map.width):
				var p := Vector2i(x, y)
				var d: int = GridMapData.manhattan(caster.grid_pos, p)
				if d >= skill.min_range and d <= skill.max_range and grid_map.get_terrain(p) != GridMapData.Terrain.TERRAIN_WALL:
					tiles.append(p)
		return tiles

	if skill.target_type == SkillData.TargetType.ENEMY_SINGLE:
		for u in all_units:
			if not u.is_alive() or u.data.team == caster.data.team:
				continue
			var d: int = GridMapData.manhattan(caster.grid_pos, u.grid_pos)
			if d >= skill.min_range and d <= skill.max_range:
				tiles.append(u.grid_pos)
		return tiles

	if skill.target_type == SkillData.TargetType.ALLY_SINGLE:
		for u in all_units:
			if u.data.team != caster.data.team:
				continue
			if skill.effect_kind != SkillData.EffectKind.REVIVE and not u.is_alive():
				continue
			var d: int = GridMapData.manhattan(caster.grid_pos, u.grid_pos)
			if d >= skill.min_range and d <= skill.max_range:
				tiles.append(u.grid_pos)
		return tiles

	return tiles


static func _compute_heal_amount(caster: UnitState, skill: SkillData) -> int:
	var base: int = skill.flat_power + int(round(float(caster.data.get_eff_skl()) * skill.power_mult))
	var bonus_pct: int = 0
	for m in caster.data.get_all_active_masteries():
		bonus_pct += m.heal_bonus_pct
	for syn in caster.data.get_active_synergies():
		bonus_pct += int((syn.get("effects", {}) as Dictionary).get("heal_bonus_pct", 0))
	return maxi(1, int(round(float(base) * (1.0 + float(bonus_pct) / 100.0))))


static func _find_skill_targets(caster: UnitState, skill: SkillData, target_tile: Vector2i, all_units: Array[UnitState]) -> Array[UnitState]:
	var targets: Array[UnitState] = []
	match skill.target_type:
		SkillData.TargetType.SELF:
			targets.append(caster)
		SkillData.TargetType.ALLY_ALL:
			for u in all_units:
				if u.is_alive() and u.data.team == caster.data.team:
					targets.append(u)
		SkillData.TargetType.ALLY_SINGLE:
			var picked: UnitState = null
			for u in all_units:
				if u.data.team == caster.data.team and u.grid_pos == target_tile:
					if skill.effect_kind == SkillData.EffectKind.REVIVE:
						if not u.is_alive():
							picked = u
							break
						picked = u
					elif u.is_alive():
						picked = u
						break
			if picked != null:
				targets.append(picked)
		SkillData.TargetType.ENEMY_SINGLE:
			for u in all_units:
				if u.is_alive() and u.data.team != caster.data.team and u.grid_pos == target_tile:
					targets.append(u)
					break
		SkillData.TargetType.ENEMY_AOE:
			for u in all_units:
				if u.is_alive() and u.data.team != caster.data.team:
					if GridMapData.manhattan(target_tile, u.grid_pos) <= skill.aoe_radius:
						targets.append(u)
	return targets


static func compute_skill_forecast(
	caster: UnitState,
	skill: SkillData,
	target_tile: Vector2i,
	all_units: Array[UnitState],
	grid_map: GridMapData
) -> Dictionary:
	var mp_cost: int = get_effective_mp_cost(caster, skill)
	var targets: Array[UnitState] = _find_skill_targets(caster, skill, target_tile, all_units)
	var entries: Array[Dictionary] = []

	for t in targets:
		if skill.effect_kind == SkillData.EffectKind.DAMAGE:
			var dist: int = GridMapData.manhattan(caster.grid_pos, t.grid_pos)
			var st: Dictionary = _compute_strike_stats(caster, t, true, false, dist, grid_map, skill)
			entries.append({
				"target": t,
				"kind": "damage",
				"damage": int(st["damage"]),
				"hits": skill.multi_hits,
				"hit": int(st["hit"]),
				"crit": int(st["crit"]),
			})
		elif skill.effect_kind == SkillData.EffectKind.HEAL or skill.effect_kind == SkillData.EffectKind.REVIVE:
			var heal_v: int = _compute_heal_amount(caster, skill)
			entries.append({
				"target": t,
				"kind": "revive" if (skill.effect_kind == SkillData.EffectKind.REVIVE and not t.is_alive()) else "heal",
				"heal": heal_v,
				"mp_restore": skill.mp_restore,
			})
		else:
			entries.append({
				"target": t,
				"kind": "buff",
				"heal": skill.flat_power,
				"mp_restore": skill.mp_restore,
				"shield": skill.shield_amount,
			})

	var can_counter: bool = false
	if skill.effect_kind == SkillData.EffectKind.DAMAGE and skill.target_type == SkillData.TargetType.ENEMY_SINGLE and not skill.no_counter and targets.size() == 1:
		var t: UnitState = targets[0]
		var dist: int = GridMapData.manhattan(caster.grid_pos, t.grid_pos)
		can_counter = dist >= t.data.get_eff_min_range() and dist <= t.data.get_eff_max_range()

	var counter_fc: Dictionary = {}
	if can_counter:
		var t: UnitState = targets[0]
		var dist: int = GridMapData.manhattan(caster.grid_pos, t.grid_pos)
		counter_fc = _compute_strike_stats(t, caster, false, true, dist, grid_map)

	return {
		"skill": skill,
		"mp_cost": mp_cost,
		"entries": entries,
		"can_counter": can_counter,
		"counter_damage": int(counter_fc.get("damage", 0)),
		"counter_hit": int(counter_fc.get("hit", 0)),
		"counter_crit": int(counter_fc.get("crit", 0)),
	}


static func resolve_skill(
	caster: UnitState,
	skill: SkillData,
	target_tile: Vector2i,
	all_units: Array[UnitState],
	grid_map: GridMapData,
	rng: RandomNumberGenerator
) -> Dictionary:
	var fc: Dictionary = compute_skill_forecast(caster, skill, target_tile, all_units, grid_map)
	var mp_cost: int = int(fc["mp_cost"])
	caster.mp = maxi(0, caster.mp - mp_cost)

	var steps: Array[Dictionary] = []
	var killed_any: bool = false
	var any_damage_skill: bool = (skill.effect_kind == SkillData.EffectKind.DAMAGE)

	for entry in fc["entries"]:
		var t: UnitState = entry["target"]
		if skill.effect_kind == SkillData.EffectKind.DAMAGE:
			var dist: int = GridMapData.manhattan(caster.grid_pos, t.grid_pos)
			var st: Dictionary = _compute_strike_stats(caster, t, true, false, dist, grid_map, skill)
			var ls_pct: float = float(st["lifesteal_pct"])
			for _hit_i in range(maxi(1, skill.multi_hits)):
				if not t.is_alive():
					break
				var s_res: Dictionary = _execute_single_strike(
					caster, t, int(st["damage"]), int(st["hit"]), int(st["crit"]), rng, ls_pct
				)
				s_res["kind"] = "damage"
				if bool(s_res["hit"]) and skill.status_effect != "" and t.is_alive():
					t.apply_status(skill.status_effect, skill.status_value, skill.status_turns)
					s_res["status_applied"] = skill.status_effect
				steps.append(s_res)
				if not t.is_alive():
					killed_any = true
		elif skill.effect_kind == SkillData.EffectKind.HEAL or skill.effect_kind == SkillData.EffectKind.REVIVE:
			var was_dead: bool = not t.is_alive()
			var heal_v: int = int(entry["heal"])
			var gained_hp: int = 0
			if was_dead and skill.effect_kind == SkillData.EffectKind.REVIVE:
				t.hp = mini(t.data.get_eff_max_hp(), maxi(1, heal_v))
				gained_hp = t.hp
			else:
				gained_hp = t.heal_hp(heal_v)
			var gained_mp: int = t.restore_mp(skill.mp_restore)
			if skill.shield_amount > 0:
				t.shield += skill.shield_amount
			if skill.status_effect != "":
				t.apply_status(skill.status_effect, skill.status_value, skill.status_turns)
			steps.append({
				"attacker": caster,
				"defender": t,
				"kind": "revive" if was_dead else "heal",
				"hit": true,
				"crit": false,
				"damage": 0,
				"heal": gained_hp,
				"mp_gain": gained_mp,
				"shield_gain": skill.shield_amount,
			})
		else:
			var gained_hp: int = t.heal_hp(skill.flat_power) if skill.flat_power > 0 else 0
			var gained_mp: int = t.restore_mp(skill.mp_restore) if skill.mp_restore > 0 else 0
			if skill.shield_amount > 0:
				t.shield += skill.shield_amount
			if skill.status_effect != "":
				t.apply_status(skill.status_effect, skill.status_value, skill.status_turns)
			steps.append({
				"attacker": caster,
				"defender": t,
				"kind": "buff",
				"hit": true,
				"crit": false,
				"damage": 0,
				"heal": gained_hp,
				"mp_gain": gained_mp,
				"shield_gain": skill.shield_amount,
			})

	# Optional counterattack for single-target non-no_counter damage skills
	if bool(fc["can_counter"]) and fc["entries"].size() == 1:
		var def_unit: UnitState = fc["entries"][0]["target"]
		if def_unit.is_alive() and caster.is_alive():
			var c_res: Dictionary = _execute_single_strike(
				def_unit,
				caster,
				int(fc["counter_damage"]),
				int(fc["counter_hit"]),
				int(fc["counter_crit"]),
				rng
			)
			c_res["kind"] = "damage"
			steps.append(c_res)

	if any_damage_skill and caster.is_alive():
		var atk_b: Dictionary = _collect_bonuses(caster, true, false, 1)
		if int(atk_b["mp_on_attack"]) > 0:
			caster.restore_mp(int(atk_b["mp_on_attack"]))

	var refreshed: bool = false
	var refresh_mastery_name: String = ""
	if caster.is_alive() and killed_any and not caster.refreshed_this_turn:
		refresh_mastery_name = _has_refresh_on_kill(caster)
		if refresh_mastery_name != "":
			caster.refreshed_this_turn = true
			caster.has_acted = false
			refreshed = true

	return {
		"forecast": fc,
		"steps": steps,
		"refreshed_attacker": refreshed,
		"refresh_mastery_name": refresh_mastery_name,
	}


static func resolve_consumable(
	user: UnitState,
	item: ItemData,
	target_unit: UnitState,
	all_units: Array[UnitState]
) -> Dictionary:
	var targets: Array[UnitState] = []
	if item.aoe_allies:
		for u in all_units:
			if u.is_alive() and u.data.team == user.data.team:
				targets.append(u)
	elif target_unit != null:
		targets.append(target_unit)

	var steps: Array[Dictionary] = []
	for t in targets:
		var was_dead: bool = not t.is_alive()
		var hp_gain: int = 0
		if was_dead and item.revive:
			t.hp = mini(t.data.get_eff_max_hp(), maxi(1, item.heal_hp))
			hp_gain = t.hp
		elif t.is_alive() and item.heal_hp > 0:
			hp_gain = t.heal_hp(item.heal_hp)
		var mp_gain: int = t.restore_mp(item.heal_mp) if (t.is_alive() and item.heal_mp > 0) else 0
		steps.append({
			"attacker": user,
			"defender": t,
			"kind": "revive" if was_dead else "heal",
			"hit": true,
			"crit": false,
			"damage": 0,
			"heal": hp_gain,
			"mp_gain": mp_gain,
		})

	return {
		"steps": steps,
		"refreshed_attacker": false,
		"refresh_mastery_name": "",
	}


static func get_unit_threat_tiles(unit: UnitState, all_units: Array[UnitState], grid_map: GridMapData) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if unit == null or not unit.is_alive():
		return result
	var reach: Dictionary = grid_map.get_reachable_tiles(unit, all_units)
	var min_r: int = unit.data.get_eff_min_range()
	var max_r: int = unit.data.get_eff_max_range()
	var seen: Dictionary = {}
	for pos_key in reach.keys():
		var origin: Vector2i = pos_key
		for dy in range(-max_r, max_r + 1):
			for dx in range(-max_r, max_r + 1):
				var dist: int = absi(dx) + absi(dy)
				if dist < min_r or dist > max_r:
					continue
				var tp := Vector2i(origin.x + dx, origin.y + dy)
				if grid_map.in_bounds(tp) and grid_map.get_terrain(tp) != GridMapData.Terrain.TERRAIN_WALL:
					if not seen.has(tp):
						seen[tp] = true
						result.append(tp)
	return result


static func compute_enemy_danger_tiles(all_units: Array[UnitState], grid_map: GridMapData) -> Dictionary:
	# Maps Vector2i -> count of enemies that can threaten this tile
	var danger: Dictionary = {}
	for u in all_units:
		if not u.is_alive() or u.is_ally():
			continue
		for tp in get_unit_threat_tiles(u, all_units, grid_map):
			danger[tp] = int(danger.get(tp, 0)) + 1
	return danger
