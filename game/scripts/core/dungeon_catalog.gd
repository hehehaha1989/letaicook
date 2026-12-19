class_name DungeonCatalog
extends RefCounted

# Tile legend in ASCII maze maps:
# '#' = wall (impassable)
# '.' = floor
# 'S' = start / extraction point
# 'E' = tactical battle encounter
# 'C' = treasure chest
# 'R' = safe room checkpoint (full heal/revive + save + prep + extract)
# 'H' = hot spring / bathhouse (full heal/revive + next battle DEF/Shield buff)
# '?' = positive random event encounter (remembers previously picked choices)
# 'M' = underground merchant (80% discounted consumables & gear)
# 'T' = recon terminal (reveals full maze fog + BP + Job EXP)
# 'B' = dungeon boss encounter (drops unique equipment)

const DUNGEON_ORDER: Array[String] = [
	"dungeon_subway",
	"dungeon_warehouse",
	"dungeon_tower",
]


static func tile_key(pos: Vector2i) -> String:
	return "%d,%d" % [pos.x, pos.y]


static func get_all_dungeons() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for did in DUNGEON_ORDER:
		list.append(get_dungeon_def(did))
	return list


static func get_dungeon_def(dungeon_id: String) -> Dictionary:
	match dungeon_id:
		"dungeon_warehouse":
			return {
				"id": "dungeon_warehouse",
				"title": "海滨旧码头仓库区",
				"difficulty": "★★",
				"recommended_level": 3,
				"theme_color": Color(0.76, 0.85, 0.93),
				"description": "海风习习的旧港口仓库迷宫：4场对抗、4个补给箱、2处休息站，并分布2处社区钱汤、3处奇遇、1位流动摊主与1台导览屏。",
				"boss_name": "苍鹰（飞镖社人气老大）",
				"boss_drop_ids": ["boss_neon_sniper", "boss_obsidian_coat"],
				"victory_bp_preview": 120,
				"defeat_bp_preview": 60,
				"layout": [
					"###############",
					"#S..E.?#..C...#",
					"###.##.#.###.##",
					"#C..#..R.T.#..#",
					"#.###.####.#.##",
					"#H..E...?#E..C#",
					"###.#.##.#.##.#",
					"#C..#.M#R..#.?#",
					"#.####.###.##.#",
					"#....E....H#B.#",
					"###############",
				],
				"encounters": {
					"4,1": "wh_enc_1",
					"4,5": "wh_enc_2",
					"10,5": "wh_enc_3",
					"5,9": "wh_enc_4",
					"12,9": "wh_boss",
				},
				"chests": {
					"10,1": {"credits": 140, "items": ["medkit_pro", "espresso_shot"], "equip_id": "carbon_katana"},
					"1,3": {"credits": 120, "items": ["energy_drink", "neural_tonic"], "equip_id": ""},
					"13,5": {"credits": 160, "items": ["party_ration"], "equip_id": "stealth_jacket"},
					"1,7": {"credits": 140, "items": ["aed_patch", "espresso_shot"], "equip_id": "longshot_rifle"},
				},
			}

		"dungeon_tower":
			return {
				"id": "dungeon_tower",
				"title": "市中心摩天写字楼",
				"difficulty": "★★★",
				"recommended_level": 6,
				"theme_color": Color(0.84, 0.82, 0.94),
				"description": "规矩森严的商业大厦高区：5场硬仗、4个纪念礼箱、2处休息站，并分布2处高层汤屋、3处奇遇、1位流动摊主与1台导览屏。",
				"boss_name": "雷总（大厦安保总监）",
				"boss_drop_ids": ["boss_aegis_core", "boss_syndicate_ring"],
				"victory_bp_preview": 160,
				"defeat_bp_preview": 80,
				"layout": [
					"###############",
					"#S..E.?.#..C..#",
					"###.###.#.###.#",
					"#C..#..R.T#..H#",
					"#.#.#.###.#.#.#",
					"#E..#M..E..?#E#",
					"###.###.#.###.#",
					"#..C..#R..#..C#",
					"#.###.###.#.###",
					"#H..E....?#..B#",
					"###############",
				],
				"encounters": {
					"4,1": "tw_enc_1",
					"1,5": "tw_enc_2",
					"8,5": "tw_enc_3",
					"13,5": "tw_enc_4",
					"4,9": "tw_enc_5",
					"13,9": "tw_boss",
				},
				"chests": {
					"11,1": {"credits": 180, "items": ["medkit_pro", "neural_tonic"], "equip_id": "riot_exosuit"},
					"1,3": {"credits": 160, "items": ["party_ration"], "equip_id": "trauma_kit_pro"},
					"3,7": {"credits": 200, "items": ["aed_patch", "neural_tonic"], "equip_id": "sprint_boots"},
					"13,7": {"credits": 220, "items": ["party_ration", "medkit_pro"], "equip_id": "emp_gauntlet"},
				},
			}

		_:
			return {
				"id": "dungeon_subway",
				"title": "老城区地铁商业街",
				"difficulty": "★",
				"recommended_level": 1,
				"theme_color": Color(0.82, 0.88, 0.85),
				"description": "热闹又曲折的地下商业街：3场街头切磋、3个补给箱、1处休息站，另有1处社区钱汤、2处都市奇遇、1位流动摊主与1台导览屏。",
				"boss_name": "阿铁（街头拳馆红人）",
				"boss_drop_ids": ["boss_tyrant_gauntlet"],
				"victory_bp_preview": 90,
				"defeat_bp_preview": 45,
				"layout": [
					"#############",
					"#S..E.?#..C.#",
					"###.##.#.##.#",
					"#C..#..R.T..#",
					"#.#.#.###.###",
					"#..E..#..E.C#",
					"#.###.#.###.#",
					"#H...M#.?..B#",
					"#############",
				],
				"encounters": {
					"4,1": "sub_enc_1",
					"3,5": "sub_enc_2",
					"9,5": "sub_enc_3",
					"11,7": "sub_boss",
				},
				"chests": {
					"10,1": {"credits": 110, "items": ["energy_drink", "espresso_shot"], "equip_id": "focus_chip"},
					"1,3": {"credits": 95, "items": ["medkit_pro"], "equip_id": "cyber_deck_v1"},
					"11,5": {"credits": 120, "items": ["party_ration", "aed_patch"], "equip_id": "battery_pack"},
				},
			}


static func get_tile_char(def: Dictionary, pos: Vector2i) -> String:
	var layout: Array = def.get("layout", [])
	if pos.y < 0 or pos.y >= layout.size():
		return "#"
	var row: String = str(layout[pos.y])
	if pos.x < 0 or pos.x >= row.length():
		return "#"
	return row.substr(pos.x, 1)


static func is_walkable(def: Dictionary, pos: Vector2i) -> bool:
	return get_tile_char(def, pos) != "#"


static func find_start_pos(def: Dictionary) -> Vector2i:
	var layout: Array = def.get("layout", [])
	for y in range(layout.size()):
		var row: String = str(layout[y])
		for x in range(row.length()):
			if row.substr(x, 1) == "S":
				return Vector2i(x, y)
	return Vector2i(1, 1)


static func get_revealed_around(def: Dictionary, center: Vector2i, radius: int = 2) -> Array[String]:
	var layout: Array = def.get("layout", [])
	var h: int = layout.size()
	var w: int = str(layout[0]).length() if h > 0 else 0
	var out: Array[String] = []
	for dy in range(-radius, radius + 1):
		for dx in range(-radius, radius + 1):
			var p := Vector2i(center.x + dx, center.y + dy)
			if p.x >= 0 and p.x < w and p.y >= 0 and p.y < h:
				if absi(dx) + absi(dy) <= radius + 1:
					out.append(tile_key(p))
	return out


static func get_all_tile_keys(def: Dictionary) -> Array[String]:
	var layout: Array = def.get("layout", [])
	var h: int = layout.size()
	var w: int = str(layout[0]).length() if h > 0 else 0
	var out: Array[String] = []
	for y in range(h):
		for x in range(w):
			out.append(tile_key(Vector2i(x, y)))
	return out


static func count_poi_tiles(def: Dictionary) -> Dictionary:
	var counts: Dictionary = {"H": 0, "?": 0, "M": 0, "T": 0, "C": 0, "R": 0, "E": 0}
	var layout: Array = def.get("layout", [])
	for row_v in layout:
		var row: String = str(row_v)
		for x in range(row.length()):
			var ch: String = row.substr(x, 1)
			if counts.has(ch):
				counts[ch] = int(counts[ch]) + 1
	return counts


static func _build_merchant_stock(dungeon_id: String) -> Array[Dictionary]:
	var item_ids: Array[String] = ["energy_drink", "medkit_pro", "espresso_shot", "aed_patch"]
	match dungeon_id:
		"dungeon_warehouse":
			item_ids.append("heavy_tonfa")
			item_ids.append("m_tailored_suit")
			item_ids.append("f_trench_dress")
		"dungeon_tower":
			item_ids.append("ts_olympic_bow")
			item_ids.append("rg_titanium_baton")
			item_ids.append("m_dragon_coat")
			item_ids.append("f_silk_evening")
		_:
			item_ids.append("carbon_katana")
			item_ids.append("m_denim_vest")
			item_ids.append("f_knit_cardigan")

	var stock: Array[Dictionary] = []
	for iid in item_ids:
		var it: ItemData = ItemCatalog.get_item(iid)
		if it != null:
			stock.append({
				"item_id": iid,
				"price": maxi(10, int(round(float(it.price) * 0.8))),
				"bought": false,
			})
	return stock


static func create_dungeon_run(dungeon_id: String, party_state: Array[Dictionary]) -> Dictionary:
	var def: Dictionary = get_dungeon_def(dungeon_id)
	var start_pos: Vector2i = find_start_pos(def)
	var revealed: Array[String] = get_revealed_around(def, start_pos, 2)

	var event_tiles: Array[String] = []
	var merchant_tiles: Array[String] = []
	var layout: Array = def.get("layout", [])
	for y in range(layout.size()):
		var row: String = str(layout[y])
		for x in range(row.length()):
			var ch: String = row.substr(x, 1)
			if ch == "?":
				event_tiles.append(tile_key(Vector2i(x, y)))
			elif ch == "M":
				merchant_tiles.append(tile_key(Vector2i(x, y)))

	var picked_events: Array[String] = DungeonEventCatalog.pick_random_event_ids(event_tiles.size())
	var tile_events: Dictionary = {}
	for i in range(event_tiles.size()):
		tile_events[event_tiles[i]] = picked_events[i]

	var merchant_stocks: Dictionary = {}
	for mk in merchant_tiles:
		merchant_stocks[mk] = _build_merchant_stock(str(def["id"]))

	var run: Dictionary = {
		"dungeon_id": str(def["id"]),
		"player_pos": [start_pos.x, start_pos.y],
		"revealed_tiles": revealed,
		"cleared_encounters": [],
		"opened_chests": [],
		"used_springs": [],
		"resolved_events": [],
		"used_terminals": [],
		"tile_events": tile_events,
		"merchant_stocks": merchant_stocks,
		"next_battle_buffs": [],
		"checkpoint_pos": [start_pos.x, start_pos.y],
		"checkpoint_snapshot": {},
		"pending_encounter_id": "",
		"pending_encounter_tile": "",
		"pending_is_boss": false,
		"earned_credits": 0,
		"earned_bp": 0,
		"earned_loot": [],
		"party_state": party_state,
	}
	return run


# ==============================================================================
# Battle Encounter Builders for Dungeon Encounters & Bosses
# ==============================================================================

static func get_level_danger_info(rec_lv: int, squad_avg_lv: float) -> Dictionary:
	var diff: float = float(rec_lv) - squad_avg_lv
	if diff <= -1.5:
		return {"label": "优势压制", "color": Color(0.24, 0.90, 0.56)}
	if diff <= 0.6:
		return {"label": "推荐适中", "color": Color(0.32, 0.84, 1.0)}
	if diff <= 2.0:
		return {"label": "颇具挑战", "color": Color(1.0, 0.72, 0.22)}
	return {"label": "越级高危", "color": Color(1.0, 0.30, 0.38)}


static func _make_enemy(
	p_id: String,
	p_name: String,
	p_job: String,
	hp: int,
	mp: int,
	atk: int,
	def: int,
	spd: int,
	skl: int,
	mov: int,
	min_r: int,
	max_r: int,
	mastery_ids: Array[String],
	skill_ids: Array[String],
	pos: Vector2i,
	p_level: int = 1
) -> UnitState:
	var d := UnitData.new()
	d.id = p_id
	d.unit_name = p_name
	d.job_name = p_job
	d.level = p_level
	d.team = UnitData.Team.TEAM_ENEMY
	d.max_hp = hp
	d.max_mp = mp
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
	d.enemy_skill_ids = skill_ids
	return UnitState.new(d, pos)


static func _make_grid(walls: Array[Vector2i], covers: Array[Vector2i]) -> GridMapData:
	var grid := GridMapData.new(10, 8)
	for w in walls:
		grid.set_terrain(w, GridMapData.Terrain.TERRAIN_WALL)
	for c in covers:
		grid.set_terrain(c, GridMapData.Terrain.TERRAIN_COVER)
	return grid


static func build_encounter(encounter_id: String) -> Dictionary:
	match encounter_id:
		"sub_enc_1":
			var grid := _make_grid(
				[Vector2i(3, 2), Vector2i(3, 5), Vector2i(6, 2), Vector2i(6, 5)],
				[Vector2i(2, 3), Vector2i(4, 1), Vector2i(5, 4), Vector2i(7, 3)]
			)
			var enemies: Array[UnitState] = [
				_make_enemy("sub1_t1", "不良少年 1", "街头闹事者", 20, 6, 9, 3, 7, 6, 4, 1, 1, ["brute_force"], [], Vector2i(7, 2)),
				_make_enemy("sub1_t2", "不良少年 2", "街头闹事者", 20, 6, 9, 3, 7, 6, 4, 1, 1, ["brute_force"], [], Vector2i(7, 5)),
				_make_enemy("sub1_g1", "飞镖混混", "远程挑衅者", 18, 8, 10, 2, 8, 8, 4, 2, 2, ["suppression"], [], Vector2i(8, 3)),
			]
			return _pack_enc(encounter_id, "老城区地铁街 · 站台口风波", grid, enemies, 120, 45, 40, 40, 20, false, [], 1)

		"sub_enc_2":
			var grid := _make_grid(
				[Vector2i(4, 1), Vector2i(4, 6), Vector2i(5, 3), Vector2i(5, 4)],
				[Vector2i(2, 2), Vector2i(2, 5), Vector2i(6, 2), Vector2i(7, 4), Vector2i(7, 5)]
			)
			var enemies: Array[UnitState] = [
				_make_enemy("sub2_t1", "滑板刺头", "街头闹事者", 22, 6, 10, 4, 7, 7, 4, 1, 1, ["brute_force"], [], Vector2i(6, 1), 2),
				_make_enemy("sub2_g1", "水弹顽童", "远程挑衅者", 18, 10, 10, 2, 8, 8, 4, 2, 2, ["suppression"], [], Vector2i(8, 2), 2),
				_make_enemy("sub2_b1", "恶作剧礼炮手", "气氛搅局者", 21, 10, 10, 3, 7, 8, 4, 1, 2, [], ["enemy_grenade"], Vector2i(8, 5), 2),
			]
			return _pack_enc(encounter_id, "老城区地铁街 · 地下换乘通道", grid, enemies, 140, 55, 48, 45, 22, false, [], 2)

		"sub_enc_3":
			var grid := _make_grid(
				[Vector2i(3, 1), Vector2i(3, 6), Vector2i(6, 3), Vector2i(6, 4)],
				[Vector2i(2, 3), Vector2i(4, 2), Vector2i(4, 5), Vector2i(7, 2), Vector2i(7, 5)]
			)
			var enemies: Array[UnitState] = [
				_make_enemy("sub3_t1", "占道混混 1", "街头闹事者", 23, 6, 10, 4, 8, 7, 4, 1, 1, ["brute_force"], [], Vector2i(7, 1), 2),
				_make_enemy("sub3_t2", "占道混混 2", "街头闹事者", 23, 6, 10, 4, 8, 7, 4, 1, 1, ["brute_force"], [], Vector2i(7, 6), 2),
				_make_enemy("sub3_g1", "长距飞镖手", "远程挑衅者", 19, 10, 11, 3, 9, 9, 4, 2, 3, ["suppression"], [], Vector2i(8, 2), 2),
				_make_enemy("sub3_e1", "拳馆陪练长", "高阶对抗手", 28, 10, 11, 5, 7, 8, 4, 1, 1, ["vengeful_counter"], [], Vector2i(8, 4), 3),
			]
			return _pack_enc(encounter_id, "老城区地铁街 · 出口检票区", grid, enemies, 170, 65, 55, 52, 26, false, [], 2)

		"sub_boss":
			var grid := _make_grid(
				[Vector2i(4, 0), Vector2i(4, 7), Vector2i(5, 3), Vector2i(5, 4)],
				[Vector2i(2, 2), Vector2i(2, 5), Vector2i(6, 1), Vector2i(6, 6), Vector2i(8, 2), Vector2i(8, 5)]
			)
			var enemies: Array[UnitState] = [
				_make_enemy("sub_b_t1", "阿铁小弟", "近身护卫", 24, 8, 11, 5, 7, 7, 4, 1, 1, ["iron_guard"], [], Vector2i(6, 2), 3),
				_make_enemy("sub_b_g1", "礼炮助威手", "气氛搅局者", 21, 10, 10, 3, 8, 8, 4, 1, 2, [], ["enemy_grenade"], Vector2i(8, 1), 3),
				_make_enemy("sub_b_boss", "BOSS · 阿铁", "街头拳王", 46, 18, 14, 6, 8, 10, 4, 1, 1, ["vengeful_counter", "fortress_plate"], ["boss_crusher"], Vector2i(8, 4), 4),
			]
			return _pack_enc(encounter_id, "头目战 · 街头拳王「阿铁」", grid, enemies, 280, 95, 80, 90, 45, true, ["boss_tyrant_gauntlet"], 3)

		# --- Warehouse Dungeon (★★) ---
		"wh_enc_1":
			var grid := _make_grid(
				[Vector2i(3, 1), Vector2i(3, 6), Vector2i(5, 3), Vector2i(5, 4), Vector2i(7, 1), Vector2i(7, 6)],
				[Vector2i(2, 2), Vector2i(2, 5), Vector2i(4, 2), Vector2i(4, 5), Vector2i(6, 3), Vector2i(7, 4)]
			)
			var enemies: Array[UnitState] = [
				_make_enemy("wh1_t1", "码头搬运刺头 1", "力量闹事者", 26, 8, 11, 5, 8, 8, 4, 1, 1, ["brute_force"], [], Vector2i(6, 2), 3),
				_make_enemy("wh1_t2", "码头搬运刺头 2", "力量闹事者", 26, 8, 11, 5, 8, 8, 4, 1, 1, ["brute_force"], [], Vector2i(6, 5), 3),
				_make_enemy("wh1_g1", "集装箱飞镖手", "飞镖社成员", 22, 10, 12, 3, 9, 9, 4, 2, 3, ["suppression"], [], Vector2i(8, 3), 3),
			]
			return _pack_enc(encounter_id, "海滨旧码头 · 装卸广场", grid, enemies, 180, 65, 58, 55, 28, false, [], 3)

		"wh_enc_2":
			var grid := _make_grid(
				[Vector2i(4, 2), Vector2i(4, 5), Vector2i(6, 1), Vector2i(6, 6)],
				[Vector2i(2, 3), Vector2i(3, 1), Vector2i(3, 6), Vector2i(7, 3), Vector2i(7, 4)]
			)
			var enemies: Array[UnitState] = [
				_make_enemy("wh2_e1", "库房壮汉", "精英前排", 32, 10, 12, 7, 7, 8, 4, 1, 1, ["iron_guard", "vengeful_counter"], [], Vector2i(7, 2), 4),
				_make_enemy("wh2_b1", "港口礼炮手", "气氛搅局者", 24, 12, 12, 4, 8, 9, 4, 1, 2, [], ["enemy_grenade"], Vector2i(8, 3), 3),
				_make_enemy("wh2_g1", "瞭望射箭手", "远程好手", 22, 10, 13, 3, 10, 11, 4, 2, 3, ["deadeye"], [], Vector2i(8, 5), 3),
			]
			return _pack_enc(encounter_id, "海滨旧码头 · 货运堆场", grid, enemies, 210, 75, 65, 62, 30, false, [], 3)

		"wh_enc_3":
			var grid := _make_grid(
				[Vector2i(3, 0), Vector2i(3, 3), Vector2i(3, 4), Vector2i(3, 7), Vector2i(7, 2), Vector2i(7, 5)],
				[Vector2i(2, 2), Vector2i(2, 5), Vector2i(5, 1), Vector2i(5, 6), Vector2i(6, 3), Vector2i(6, 4)]
			)
			var enemies: Array[UnitState] = [
				_make_enemy("wh3_t1", "巡场打手 1", "力量闹事者", 27, 8, 12, 5, 9, 8, 4, 1, 1, ["brute_force"], [], Vector2i(6, 1), 4),
				_make_enemy("wh3_t2", "巡场打手 2", "力量闹事者", 27, 8, 12, 5, 9, 8, 4, 1, 1, ["brute_force"], [], Vector2i(6, 6), 4),
				_make_enemy("wh3_g1", "交叉飞镖手 1", "飞镖社成员", 23, 10, 13, 3, 10, 10, 4, 2, 2, ["suppression"], [], Vector2i(8, 2), 4),
				_make_enemy("wh3_g2", "交叉飞镖手 2", "飞镖社成员", 23, 10, 13, 3, 10, 10, 4, 2, 2, ["suppression"], [], Vector2i(8, 5), 4),
			]
			return _pack_enc(encounter_id, "海滨旧码头 · 临海长廊", grid, enemies, 240, 82, 70, 68, 34, false, [], 4)

		"wh_enc_4":
			var grid := _make_grid(
				[Vector2i(4, 1), Vector2i(4, 6), Vector2i(6, 2), Vector2i(6, 5)],
				[Vector2i(2, 3), Vector2i(2, 4), Vector2i(5, 3), Vector2i(5, 4), Vector2i(8, 2), Vector2i(8, 5)]
			)
			var enemies: Array[UnitState] = [
				_make_enemy("wh4_e1", "码头副社长 1", "精英骨干", 34, 12, 13, 6, 8, 9, 4, 1, 1, ["vengeful_counter"], ["boss_crusher"], Vector2i(7, 2), 4),
				_make_enemy("wh4_e2", "码头副社长 2", "精英骨干", 34, 12, 13, 6, 8, 9, 4, 1, 1, ["vengeful_counter"], [], Vector2i(7, 5), 4),
				_make_enemy("wh4_b1", "舞美搅局手", "气氛搅局者", 25, 12, 12, 4, 9, 9, 4, 1, 2, [], ["enemy_grenade"], Vector2i(8, 3), 4),
				_make_enemy("wh4_g1", "精锐弓手", "远程好手", 23, 10, 14, 3, 10, 11, 4, 2, 3, ["deadeye"], [], Vector2i(9, 4), 5),
			]
			return _pack_enc(encounter_id, "海滨旧码头 · 内港栈桥", grid, enemies, 260, 90, 78, 75, 38, false, [], 4)

		"wh_boss":
			var grid := _make_grid(
				[Vector2i(3, 2), Vector2i(3, 5), Vector2i(6, 1), Vector2i(6, 6)],
				[Vector2i(2, 1), Vector2i(2, 6), Vector2i(4, 3), Vector2i(4, 4), Vector2i(7, 3), Vector2i(7, 4)]
			)
			var enemies: Array[UnitState] = [
				_make_enemy("whb_g1", "苍鹰护卫", "前排护卫", 34, 10, 12, 7, 8, 9, 4, 1, 1, ["iron_guard"], [], Vector2i(6, 2), 5),
				_make_enemy("whb_g2", "烟雾助阵手", "气氛搅局者", 26, 12, 13, 4, 9, 9, 4, 1, 2, [], ["enemy_grenade"], Vector2i(7, 5), 5),
				_make_enemy("whb_boss", "BOSS · 苍鹰", "飞镖社老大", 54, 22, 16, 6, 11, 14, 4, 2, 4, ["deadeye", "evasive_step"], ["boss_snipe_barrage"], Vector2i(8, 3), 6),
			]
			return _pack_enc(encounter_id, "头目战 · 飞镖社老大「苍鹰」", grid, enemies, 420, 125, 105, 120, 60, true, ["boss_neon_sniper", "boss_obsidian_coat"], 5)

		# --- Downtown Office Tower (★★★) ---
		"tw_enc_1":
			return _build_tower_mob(encounter_id, "摩天写字楼 · 一楼大堂", 1, 240, 85, 75, 75, 38, 6)
		"tw_enc_2":
			return _build_tower_mob(encounter_id, "摩天写字楼 · 办公中层", 2, 270, 95, 82, 82, 42, 6)
		"tw_enc_3":
			return _build_tower_mob(encounter_id, "摩天写字楼 · 空中花园", 3, 300, 105, 90, 90, 46, 7)
		"tw_enc_4":
			return _build_tower_mob(encounter_id, "摩天写字楼 · 会议展示厅", 4, 320, 110, 95, 98, 50, 7)
		"tw_enc_5":
			return _build_tower_mob(encounter_id, "摩天写字楼 · 顶层接待廊", 5, 350, 120, 105, 108, 54, 8)

		"tw_boss":
			var grid := _make_grid(
				[Vector2i(4, 1), Vector2i(4, 6), Vector2i(6, 2), Vector2i(6, 5)],
				[Vector2i(2, 2), Vector2i(2, 5), Vector2i(5, 3), Vector2i(5, 4), Vector2i(7, 1), Vector2i(7, 6)]
			)
			var enemies: Array[UnitState] = [
				_make_enemy("twb_1", "金牌保安 1", "精锐前排", 38, 12, 14, 8, 9, 10, 4, 1, 1, ["iron_guard", "vengeful_counter"], ["boss_crusher"], Vector2i(6, 3), 8),
				_make_enemy("twb_2", "特聘弓箭教练", "远程王牌", 30, 14, 15, 5, 11, 12, 4, 2, 3, ["deadeye", "suppression"], [], Vector2i(8, 1), 8),
				_make_enemy("twb_3", "礼仪特效专员", "范围控场", 32, 14, 14, 6, 9, 10, 4, 1, 2, ["blast_expert"], ["enemy_grenade"], Vector2i(8, 6), 8),
				_make_enemy("twb_boss", "BOSS · 雷总", "安保总监", 68, 28, 17, 8, 12, 14, 5, 1, 3, ["fortress_plate", "overclock", "counter_stance"], ["boss_emp_wave", "boss_crusher"], Vector2i(8, 4), 10),
			]
			return _pack_enc(encounter_id, "压轴头目战 · 安保总监「雷总」", grid, enemies, 600, 160, 140, 160, 80, true, ["boss_aegis_core", "boss_syndicate_ring"], 9)

		_:
			return build_encounter("sub_enc_1")


static func _build_tower_mob(enc_id: String, title: String, tier: int, credits: int, exp_r: int, jexp_r: int, win_bp: int, lose_bp: int, rec_lv: int = 6) -> Dictionary:
	var grid := _make_grid(
		[Vector2i(4, 0), Vector2i(4, 3), Vector2i(4, 4), Vector2i(4, 7), Vector2i(7, 2), Vector2i(7, 5)],
		[Vector2i(2, 1), Vector2i(2, 6), Vector2i(3, 2), Vector2i(3, 5), Vector2i(6, 3), Vector2i(6, 4)]
	)
	var hp_s: int = 28 + tier * 2
	var atk_s: int = 12 + int(tier / 2)
	var enemies: Array[UnitState] = [
		_make_enemy("%s_m1" % enc_id, "大厦保安 1", "资深安保", hp_s, 10, atk_s + 1, 6, 10, 10, 4, 1, 1, ["brute_force", "fortress_plate"], [], Vector2i(6, 1), rec_lv),
		_make_enemy("%s_m2" % enc_id, "大厦保安 2", "资深安保", hp_s, 10, atk_s + 1, 6, 10, 10, 4, 1, 1, ["vengeful_counter"], [], Vector2i(6, 6), rec_lv),
		_make_enemy("%s_g1" % enc_id, "特聘射手", "远程专员", hp_s - 5, 12, atk_s + 2, 4, 11, 12, 4, 2, 3, ["deadeye"], [], Vector2i(8, 2), rec_lv),
		_make_enemy("%s_b1" % enc_id, "声光专员", "控场专员", hp_s - 3, 14, atk_s + 1, 5, 9, 10, 4, 1, 2, [], ["enemy_grenade"], Vector2i(8, 5), rec_lv),
	]
	return _pack_enc(enc_id, title, grid, enemies, credits, exp_r, jexp_r, win_bp, lose_bp, false, [], rec_lv)


static func _pack_enc(
	enc_id: String,
	title: String,
	grid: GridMapData,
	enemies: Array[UnitState],
	credits: int,
	exp_r: int,
	jexp_r: int,
	win_bp: int,
	lose_bp: int,
	is_boss: bool,
	boss_drops: Array[String],
	rec_lv: int = 1
) -> Dictionary:
	return {
		"id": enc_id,
		"title": title,
		"recommended_level": rec_lv,
		"map": grid,
		"enemies": enemies,
		"ally_spawns": [Vector2i(1, 2), Vector2i(1, 5), Vector2i(0, 4)],
		"reward_credits": credits,
		"reward_exp": exp_r,
		"reward_job_exp": jexp_r,
		"victory_bp": win_bp,
		"defeat_bp": lose_bp,
		"is_boss": is_boss,
		"boss_drop_ids": boss_drops,
	}
