class_name EnemyAI
extends RefCounted


static func decide_action(enemy: UnitState, units: Array[UnitState], grid_map: GridMapData) -> Dictionary:
	var reachable: Dictionary = grid_map.get_reachable_tiles(enemy, units)
	var original_pos: Vector2i = enemy.grid_pos

	var best_score: float = -999999.0
	var best_move: Vector2i = original_pos
	var best_target: UnitState = null
	var best_skill: SkillData = null
	var best_target_tile: Vector2i = original_pos

	var skills: Array[SkillData] = enemy.data.get_equipped_skills()

	for pos_key in reachable.keys():
		var pos: Vector2i = pos_key
		enemy.grid_pos = pos

		# 1. Score basic attacks
		var attackable: Array[UnitState] = grid_map.get_attackable_enemies_from(pos, enemy, units)
		for ally in attackable:
			var fc: Dictionary = CombatResolver.compute_forecast(enemy, ally, grid_map)
			var hits: int = 2 if bool(fc["attacker_double"]) else 1
			var expected_dmg: float = float(fc["attacker_damage"]) * float(hits) * (float(fc["attacker_hit"]) / 100.0)
			var counter_hits: int = 2 if bool(fc["defender_double"]) else (1 if bool(fc["defender_can_counter"]) else 0)
			var expected_taken: float = float(fc["defender_damage"]) * float(counter_hits) * (float(fc["defender_hit"]) / 100.0)

			var score: float = expected_dmg * 3.0 - expected_taken * 1.2
			if int(fc["attacker_damage"]) * hits >= ally.hp:
				score += 120.0
			if grid_map.get_terrain(pos) == GridMapData.Terrain.TERRAIN_COVER:
				score += 6.0

			if score > best_score:
				best_score = score
				best_move = pos
				best_target = ally
				best_skill = null
				best_target_tile = ally.grid_pos

		# 2. Score active skills (single or AOE) if enemy has enough MP
		for sk in skills:
			if not CombatResolver.can_use_skill(enemy, sk):
				continue
			if sk.effect_kind != SkillData.EffectKind.DAMAGE:
				continue
			var valid_tiles: Array[Vector2i] = CombatResolver.get_skill_target_tiles(enemy, sk, grid_map, units)
			for t_tile in valid_tiles:
				var s_fc: Dictionary = CombatResolver.compute_skill_forecast(enemy, sk, t_tile, units, grid_map)
				var entries: Array = s_fc.get("entries", [])
				if entries.is_empty():
					continue
				var total_exp_dmg: float = 0.0
				var kill_bonus: float = 0.0
				var primary_target: UnitState = null
				for e in entries:
					var target_u: UnitState = e["target"]
					if primary_target == null:
						primary_target = target_u
					var dmg_v: float = float(e["damage"]) * float(e["hits"]) * (float(e["hit"]) / 100.0)
					total_exp_dmg += dmg_v
					if int(e["damage"]) * int(e["hits"]) >= target_u.hp:
						kill_bonus += 130.0
				var counter_taken: float = 0.0
				if bool(s_fc.get("can_counter", false)):
					counter_taken = float(s_fc["counter_damage"]) * (float(s_fc["counter_hit"]) / 100.0)
				var score: float = total_exp_dmg * 3.2 + kill_bonus - counter_taken * 1.1 + (8.0 if entries.size() > 1 else 2.0)
				if grid_map.get_terrain(pos) == GridMapData.Terrain.TERRAIN_COVER:
					score += 6.0
				if score > best_score:
					best_score = score
					best_move = pos
					best_target = primary_target
					best_skill = sk
					best_target_tile = t_tile

	enemy.grid_pos = original_pos
	if best_target != null:
		return {
			"move_to": best_move,
			"target": best_target,
			"skill": best_skill,
			"target_tile": best_target_tile,
		}

	# No ally in attack range: move closer to the nearest living ally.
	var nearest_ally: UnitState = null
	var min_ally_dist: int = 999999
	for u in units:
		if u.is_alive() and u.is_ally():
			var d: int = GridMapData.manhattan(original_pos, u.grid_pos)
			if d < min_ally_dist:
				min_ally_dist = d
				nearest_ally = u

	if nearest_ally == null:
		return {"move_to": original_pos, "target": null, "skill": null, "target_tile": original_pos}

	var best_dist: int = 999999
	var best_cover_bonus: int = -1
	for pos_key in reachable.keys():
		var pos: Vector2i = pos_key
		var d: int = GridMapData.manhattan(pos, nearest_ally.grid_pos)
		var cover_bonus: int = 1 if grid_map.get_terrain(pos) == GridMapData.Terrain.TERRAIN_COVER else 0
		if d < best_dist or (d == best_dist and cover_bonus > best_cover_bonus):
			best_dist = d
			best_cover_bonus = cover_bonus
			best_move = pos

	return {
		"move_to": best_move,
		"target": null,
		"skill": null,
		"target_tile": best_move,
	}
