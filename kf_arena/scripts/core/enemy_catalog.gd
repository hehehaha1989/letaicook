class_name EnemyCatalog
extends RefCounted

## 6 Rogue-Automaton Enemy Archetypes & Wave Composer (5 waves + Boss + Endless).

static func get_all_enemies() -> Dictionary:
	return {
		"drone_swarmer": {
			"id": "drone_swarmer", "name": "爬虫侦察机", "role": "swift",
			"hp": 68.0, "speed": 6.4, "armor_resist": 0.0,
			"damage": 10.0, "attack_range": 2.0, "attack_cd": 0.95, "is_ranged": false,
			"cash": 55, "xp": 18, "body_radius": 0.45, "body_height": 0.95,
			"head_y": 0.62, "head_radius": 0.30, "stealth": false,
			"model": "res://assets/generated/enemies/enemy_drone_swarmer.glb",
			"color": Color(1.0, 0.28, 0.24),
		},
		"riot_walker": {
			"id": "riot_walker", "name": "失控巡逻机甲", "role": "trooper",
			"hp": 145.0, "speed": 4.2, "armor_resist": 0.15,
			"damage": 16.0, "attack_range": 2.2, "attack_cd": 1.15, "is_ranged": false,
			"cash": 85, "xp": 28, "body_radius": 0.48, "body_height": 1.9,
			"head_y": 1.72, "head_radius": 0.32, "stealth": false,
			"model": "res://assets/generated/enemies/enemy_riot_walker.glb",
			"color": Color(0.95, 0.62, 0.16),
		},
		"plasma_spitter": {
			"id": "plasma_spitter", "name": "等离子炮台机", "role": "ranged",
			"hp": 120.0, "speed": 3.5, "armor_resist": 0.10,
			"damage": 14.0, "attack_range": 19.0, "attack_cd": 2.4, "is_ranged": true,
			"cash": 105, "xp": 36, "body_radius": 0.44, "body_height": 1.95,
			"head_y": 1.76, "head_radius": 0.30, "stealth": false,
			"model": "res://assets/generated/enemies/enemy_plasma_spitter.glb",
			"color": Color(0.18, 0.86, 1.0),
		},
		"cloak_stalker": {
			"id": "cloak_stalker", "name": "潜行刃影机", "role": "assassin",
			"hp": 115.0, "speed": 6.1, "armor_resist": 0.05,
			"damage": 20.0, "attack_range": 2.1, "attack_cd": 0.88, "is_ranged": false,
			"cash": 120, "xp": 42, "body_radius": 0.42, "body_height": 1.9,
			"head_y": 1.74, "head_radius": 0.28, "stealth": true,
			"model": "res://assets/generated/enemies/enemy_cloak_stalker.glb",
			"color": Color(0.78, 0.28, 1.0),
		},
		"furnace_charger": {
			"id": "furnace_charger", "name": "熔炉重装冲锋机", "role": "heavy",
			"hp": 520.0, "speed": 5.0, "armor_resist": 0.35,
			"damage": 28.0, "attack_range": 2.6, "attack_cd": 1.25, "is_ranged": false,
			"cash": 260, "xp": 85, "body_radius": 0.72, "body_height": 2.3,
			"head_y": 2.08, "head_radius": 0.38, "stealth": false,
			"model": "res://assets/generated/enemies/enemy_furnace_charger.glb",
			"color": Color(1.0, 0.42, 0.08),
		},
		"colossus_boss": {
			"id": "colossus_boss", "name": "巨神机核 · 裁决者", "role": "boss",
			"hp": 3200.0, "speed": 4.0, "armor_resist": 0.42,
			"damage": 38.0, "attack_range": 24.0, "attack_cd": 2.1, "is_ranged": true,
			"cash": 1600, "xp": 420, "body_radius": 1.05, "body_height": 3.0,
			"head_y": 2.74, "head_radius": 0.48, "stealth": false,
			"core_damage": 20, "is_flying": false,
			"model": "res://assets/generated/enemies/enemy_colossus_boss.glb",
			"color": Color(1.0, 0.80, 0.20),
		},
		# === V6 AEGIS TD BLOONS-STYLE HORDE ARCHETYPES ===
		"micro_swarmer": {
			"id": "micro_swarmer", "name": "蜂群微核", "role": "swarm",
			"hp": 38.0, "speed": 7.4, "armor_resist": 0.0,
			"damage": 6.0, "attack_range": 1.8, "attack_cd": 1.0, "is_ranged": false,
			"cash": 26, "xp": 10, "body_radius": 0.36, "body_height": 0.78,
			"head_y": 0.48, "head_radius": 0.28, "stealth": false,
			"core_damage": 1, "is_flying": false,
			"model": "res://assets/generated/enemies/enemy_micro_swarmer.glb",
			"color": Color(1.0, 0.36, 0.22),
		},
		"splitter_carrier": {
			"id": "splitter_carrier", "name": "裂变母舰机", "role": "heavy",
			"hp": 420.0, "speed": 3.6, "armor_resist": 0.30,
			"damage": 20.0, "attack_range": 2.4, "attack_cd": 1.4, "is_ranged": false,
			"cash": 180, "xp": 65, "body_radius": 0.68, "body_height": 2.15,
			"head_y": 1.98, "head_radius": 0.36, "stealth": false,
			"core_damage": 4, "is_flying": false,
			"split_enemy": "micro_swarmer", "split_count": 4,
			"model": "res://assets/generated/enemies/enemy_splitter_carrier.glb",
			"color": Color(1.0, 0.80, 0.24),
		},
		"hover_skimmer": {
			"id": "hover_skimmer", "name": "悬浮突击无人机", "role": "air",
			"hp": 115.0, "speed": 6.8, "armor_resist": 0.05,
			"damage": 12.0, "attack_range": 16.0, "attack_cd": 2.2, "is_ranged": true,
			"cash": 95, "xp": 34, "body_radius": 0.56, "body_height": 0.90,
			"head_y": 0.60, "head_radius": 0.32, "stealth": false,
			"core_damage": 2, "is_flying": true, "fly_height": 3.6,
			"model": "res://assets/generated/enemies/enemy_hover_skimmer.glb",
			"color": Color(0.22, 0.88, 1.0),
		},
		"phase_runner": {
			"id": "phase_runner", "name": "相位闪现破盾舰", "role": "swift",
			"hp": 135.0, "speed": 9.4, "armor_resist": 0.10,
			"damage": 16.0, "attack_range": 2.0, "attack_cd": 0.85, "is_ranged": false,
			"cash": 110, "xp": 38, "body_radius": 0.42, "body_height": 1.85,
			"head_y": 1.70, "head_radius": 0.30, "stealth": false,
			"core_damage": 2, "is_flying": false,
			"model": "res://assets/generated/enemies/enemy_phase_runner.glb",
			"color": Color(1.0, 0.24, 0.72),
		},
	}

static func get_enemy(enemy_id: String) -> Dictionary:
	var all := get_all_enemies()
	return all.get(enemy_id, all["riot_walker"])

static func get_difficulty_mult(difficulty: String) -> Dictionary:
	match difficulty:
		"hard":
			return {"hp": 1.30, "dmg": 1.20, "cash": 1.20, "xp": 1.25, "label": "硬核 Hard"}
		"suicidal":
			return {"hp": 1.65, "dmg": 1.45, "cash": 1.45, "xp": 1.55, "label": "绝境 Suicidal"}
		_:
			return {"hp": 1.0, "dmg": 1.0, "cash": 1.0, "xp": 1.0, "label": "标准 Standard"}

static func get_wave_roster(wave_number: int, difficulty: String = "standard", is_endless: bool = false) -> Array[String]:
	var roster: Array[String] = []
	var w: int = maxi(1, wave_number)
	var extra_scale: int = 0
	if difficulty == "hard":
		extra_scale = 2
	elif difficulty == "suicidal":
		extra_scale = 4

	if w == 1:
		_push(roster, "drone_swarmer", 6 + extra_scale)
		_push(roster, "riot_walker", 4)
	elif w == 2:
		_push(roster, "drone_swarmer", 6 + extra_scale)
		_push(roster, "riot_walker", 6)
		_push(roster, "plasma_spitter", 2)
	elif w == 3:
		_push(roster, "drone_swarmer", 6)
		_push(roster, "riot_walker", 6 + extra_scale)
		_push(roster, "plasma_spitter", 3)
		_push(roster, "cloak_stalker", 3)
	elif w == 4:
		_push(roster, "drone_swarmer", 6)
		_push(roster, "riot_walker", 6)
		_push(roster, "plasma_spitter", 3)
		_push(roster, "cloak_stalker", 4)
		_push(roster, "furnace_charger", 2 + (1 if difficulty != "standard" else 0))
	elif w == 5 and not is_endless:
		_push(roster, "colossus_boss", 1)
		_push(roster, "riot_walker", 5)
		_push(roster, "plasma_spitter", 2)
		_push(roster, "drone_swarmer", 4)
	else:
		var loop_idx: int = w - 4
		_push(roster, "drone_swarmer", 6 + mini(loop_idx * 2, 10))
		_push(roster, "riot_walker", 6 + mini(loop_idx, 8))
		_push(roster, "plasma_spitter", 3 + mini(loop_idx, 5))
		_push(roster, "cloak_stalker", 3 + mini(loop_idx, 5))
		_push(roster, "furnace_charger", 2 + mini(loop_idx / 2 + 1, 5))
		if w % 5 == 0:
			_push(roster, "colossus_boss", 1 + int(w / 10))

	return roster

static func _push(arr: Array[String], enemy_id: String, count: int) -> void:
	for _i in range(count):
		arr.append(enemy_id)

## High-Density Bloons x Kingdom Rush 10-Wave (+ Endless) Tower Defense Horde Composer!
## Returns array of {"id": enemy_id, "lane": "alpha"|"beta"} entries for thrilling dual-lane swarms.
static func get_td_wave_roster(wave_number: int, difficulty: String = "standard", is_endless: bool = false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var w: int = maxi(1, wave_number)
	var extra: int = 0 if difficulty == "standard" else (4 if difficulty == "hard" else 8)
	var add_grp := func(eid: String, cnt: int, lane_mode: String = "alt"):
		for i in range(cnt):
			var ln := lane_mode
			if lane_mode == "alt":
				ln = "alpha" if (i % 2 == 0) else "beta"
			out.append({"id": eid, "lane": ln})

	if w == 1:
		add_grp.call("micro_swarmer", 18 + extra, "alt")
		add_grp.call("riot_walker", 6, "alpha")
		add_grp.call("micro_swarmer", 10, "beta")
	elif w == 2:
		add_grp.call("micro_swarmer", 22 + extra, "alt")
		add_grp.call("drone_swarmer", 8, "beta")
		add_grp.call("riot_walker", 8, "alt")
	elif w == 3:
		add_grp.call("micro_swarmer", 18, "alpha")
		add_grp.call("splitter_carrier", 3 + (1 if extra > 0 else 0), "alt")
		add_grp.call("riot_walker", 8, "beta")
		add_grp.call("micro_swarmer", 16 + extra, "alt")
	elif w == 4:
		add_grp.call("hover_skimmer", 8 + (extra / 2), "alt")
		add_grp.call("micro_swarmer", 24, "alt")
		add_grp.call("plasma_spitter", 4, "alpha")
		add_grp.call("splitter_carrier", 3, "beta")
	elif w == 5:
		add_grp.call("phase_runner", 10 + (extra / 2), "alt")
		add_grp.call("cloak_stalker", 6, "beta")
		add_grp.call("furnace_charger", 3, "alpha")
		add_grp.call("micro_swarmer", 24, "alt")
	elif w == 6:
		add_grp.call("splitter_carrier", 6, "alt")
		add_grp.call("hover_skimmer", 10, "alt")
		add_grp.call("micro_swarmer", 28 + extra, "alt")
		add_grp.call("furnace_charger", 3, "alt")
	elif w == 7:
		add_grp.call("phase_runner", 14, "alt")
		add_grp.call("furnace_charger", 5, "alpha")
		add_grp.call("splitter_carrier", 5, "beta")
		add_grp.call("hover_skimmer", 10, "alt")
		add_grp.call("micro_swarmer", 26 + extra, "alt")
	elif w == 8:
		add_grp.call("colossus_boss", 1, "alpha")
		add_grp.call("micro_swarmer", 30 + extra, "alt")
		add_grp.call("splitter_carrier", 5, "beta")
		add_grp.call("hover_skimmer", 10, "alt")
		add_grp.call("phase_runner", 10, "alt")
	elif w == 9:
		add_grp.call("furnace_charger", 6, "alt")
		add_grp.call("splitter_carrier", 8, "alt")
		add_grp.call("phase_runner", 14, "alt")
		add_grp.call("hover_skimmer", 12, "alt")
		add_grp.call("micro_swarmer", 36 + extra, "alt")
	elif w == 10 and not is_endless:
		add_grp.call("colossus_boss", 1, "alpha")
		add_grp.call("colossus_boss", 1, "beta")
		add_grp.call("splitter_carrier", 6, "alt")
		add_grp.call("hover_skimmer", 12, "alt")
		add_grp.call("phase_runner", 12, "alt")
		add_grp.call("micro_swarmer", 40 + extra, "alt")
	else:
		var loop_i := w - 9
		add_grp.call("micro_swarmer", mini(60, 32 + loop_i * 4) + extra, "alt")
		add_grp.call("splitter_carrier", mini(12, 6 + loop_i), "alt")
		add_grp.call("hover_skimmer", mini(16, 10 + loop_i), "alt")
		add_grp.call("phase_runner", mini(18, 12 + loop_i), "alt")
		add_grp.call("furnace_charger", mini(10, 4 + loop_i), "alt")
		if w % 2 == 0:
			add_grp.call("colossus_boss", mini(3, 1 + loop_i / 2), "alt")
	return out
