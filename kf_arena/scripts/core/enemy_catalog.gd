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
			"model": "res://assets/generated/enemies/enemy_colossus_boss.glb",
			"color": Color(1.0, 0.80, 0.20),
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
