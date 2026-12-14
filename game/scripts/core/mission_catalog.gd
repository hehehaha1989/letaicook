class_name MissionCatalog
extends RefCounted


static func get_all_missions() -> Array[Dictionary]:
	return [
		{
			"id": "mission_01",
			"title": "街区清剿",
			"difficulty": "★",
			"reward_credits": 250,
			"reward_exp": 60,
			"description": "肃清侵入外围街区的 4 名帮派成员（含 1 名铁拳头目）。",
		},
		{
			"id": "mission_02",
			"title": "仓库伏击",
			"difficulty": "★★",
			"reward_credits": 380,
			"reward_exp": 85,
			"description": "密集掩体货场内的交火：5 名敌人，包含双远程枪手交叉火力。",
		},
		{
			"id": "mission_03",
			"title": "霓虹天台决战",
			"difficulty": "★★★",
			"reward_credits": 550,
			"reward_exp": 110,
			"description": "双通道高危天台：6 名敌人，包含 2 名铁拳精英头目。",
		},
	]


static func _make_enemy(
	p_id: String,
	p_name: String,
	p_job: String,
	hp: int,
	atk: int,
	def: int,
	spd: int,
	skl: int,
	mov: int,
	min_r: int,
	max_r: int,
	mastery_ids: Array[String],
	pos: Vector2i
) -> UnitState:
	var d := UnitData.new()
	d.id = p_id
	d.unit_name = p_name
	d.job_name = p_job
	d.team = UnitData.Team.TEAM_ENEMY
	d.max_hp = hp
	d.atk = atk
	d.def = def
	d.spd = spd
	d.skl = skl
	d.move_range = mov
	d.min_attack_range = min_r
	d.max_attack_range = max_r
	d.visual_key = "unit_enemy"
	var ms: Array[MasteryData] = []
	for mid in mastery_ids:
		var m: MasteryData = MasteryCatalog.get_mastery(mid)
		if m != null:
			ms.append(m)
	d.masteries = ms
	return UnitState.new(d, pos)


static func _make_thug(idx: int, pos: Vector2i) -> UnitState:
	return _make_enemy("thug_%d" % idx, "街头暴徒 %d" % idx, "帮派打手", 20, 9, 3, 7, 6, 4, 1, 1, ["brute_force"], pos)


static func _make_gunner(idx: int, pos: Vector2i) -> UnitState:
	return _make_enemy("gunner_%d" % idx, "黑帮枪手 %d" % idx, "远程射手", 17, 10, 2, 8, 8, 4, 2, 2, ["suppression"], pos)


static func _make_enforcer(idx: int, pos: Vector2i) -> UnitState:
	return _make_enemy("enforcer_%d" % idx, "铁拳头目 %d" % idx, "精英骨干", 30, 12, 6, 7, 8, 4, 1, 1, ["vengeful_counter"], pos)


static func build_mission(mission_id: String) -> Dictionary:
	match mission_id:
		"mission_02":
			var grid := GridMapData.new(10, 8)
			for w in [Vector2i(3, 1), Vector2i(3, 6), Vector2i(5, 3), Vector2i(5, 4), Vector2i(7, 1), Vector2i(7, 6)]:
				grid.set_terrain(w, GridMapData.Terrain.TERRAIN_WALL)
			for c in [Vector2i(2, 2), Vector2i(2, 5), Vector2i(4, 2), Vector2i(4, 5), Vector2i(6, 2), Vector2i(6, 5), Vector2i(7, 3), Vector2i(7, 4)]:
				grid.set_terrain(c, GridMapData.Terrain.TERRAIN_COVER)
			var enemies: Array[UnitState] = [
				_make_thug(1, Vector2i(6, 1)),
				_make_thug(2, Vector2i(6, 6)),
				_make_gunner(1, Vector2i(8, 2)),
				_make_gunner(2, Vector2i(8, 5)),
				_make_enforcer(1, Vector2i(8, 3)),
			]
			return {
				"id": "mission_02",
				"title": "仓库伏击",
				"difficulty": "★★",
				"reward_credits": 380,
				"reward_exp": 85,
				"description": "密集掩体货场内的交火：5 名敌人，包含双远程枪手交叉火力。",
				"map": grid,
				"enemies": enemies,
				"ally_spawns": [Vector2i(1, 2), Vector2i(1, 5), Vector2i(0, 3)],
			}

		"mission_03":
			var grid := GridMapData.new(10, 8)
			for w in [Vector2i(4, 0), Vector2i(4, 3), Vector2i(4, 4), Vector2i(4, 7), Vector2i(7, 2), Vector2i(7, 5)]:
				grid.set_terrain(w, GridMapData.Terrain.TERRAIN_WALL)
			for c in [Vector2i(2, 1), Vector2i(2, 6), Vector2i(3, 2), Vector2i(3, 5), Vector2i(5, 1), Vector2i(5, 6), Vector2i(6, 3), Vector2i(6, 4), Vector2i(8, 2), Vector2i(8, 5)]:
				grid.set_terrain(c, GridMapData.Terrain.TERRAIN_COVER)
			var enemies: Array[UnitState] = [
				_make_thug(1, Vector2i(6, 1)),
				_make_thug(2, Vector2i(6, 6)),
				_make_gunner(1, Vector2i(8, 1)),
				_make_gunner(2, Vector2i(8, 6)),
				_make_enforcer(1, Vector2i(7, 3)),
				_make_enforcer(2, Vector2i(7, 4)),
			]
			return {
				"id": "mission_03",
				"title": "霓虹天台决战",
				"difficulty": "★★★",
				"reward_credits": 550,
				"reward_exp": 110,
				"description": "双通道高危天台：6 名敌人，包含 2 名铁拳精英头目。",
				"map": grid,
				"enemies": enemies,
				"ally_spawns": [Vector2i(1, 2), Vector2i(1, 5), Vector2i(0, 4)],
			}

		_:
			var grid := RosterFactory.create_demo_map()
			var enemies: Array[UnitState] = [
				_make_thug(1, Vector2i(7, 2)),
				_make_thug(2, Vector2i(7, 5)),
				_make_gunner(1, Vector2i(8, 3)),
				_make_enforcer(1, Vector2i(8, 4)),
			]
			return {
				"id": "mission_01",
				"title": "街区清剿",
				"difficulty": "★",
				"reward_credits": 250,
				"reward_exp": 60,
				"description": "肃清侵入外围街区的 4 名帮派成员（含 1 名铁拳头目）。",
				"map": grid,
				"enemies": enemies,
				"ally_spawns": [Vector2i(1, 3), Vector2i(1, 5), Vector2i(0, 4)],
			}
