class_name RosterFactory
extends RefCounted


static func _make_mastery(
	p_id: String,
	p_name: String,
	p_desc: String,
	p_trigger: int,
	p_atk: int = 0,
	p_def: int = 0,
	p_hit: int = 0,
	p_crit: int = 0,
	p_avo: int = 0,
	p_spd: int = 0,
	p_min_dist: int = 0,
	p_refresh: bool = false
) -> MasteryData:
	var m := MasteryData.new()
	m.id = p_id
	m.display_name = p_name
	m.description = p_desc
	m.trigger = p_trigger
	m.atk_bonus = p_atk
	m.def_bonus = p_def
	m.hit_bonus = p_hit
	m.crit_bonus = p_crit
	m.avo_bonus = p_avo
	m.spd_bonus = p_spd
	m.min_distance = p_min_dist
	m.refresh_on_kill = p_refresh
	return m


static func create_demo_map() -> GridMapData:
	var grid := GridMapData.new(10, 8)
	var walls: Array[Vector2i] = [
		Vector2i(3, 2),
		Vector2i(3, 5),
		Vector2i(6, 2),
		Vector2i(6, 5),
	]
	for w in walls:
		grid.set_terrain(w, GridMapData.Terrain.TERRAIN_WALL)

	var covers: Array[Vector2i] = [
		Vector2i(2, 3),
		Vector2i(2, 4),
		Vector2i(4, 1),
		Vector2i(4, 6),
		Vector2i(5, 3),
		Vector2i(5, 4),
		Vector2i(7, 3),
		Vector2i(7, 4),
	]
	for c in covers:
		grid.set_terrain(c, GridMapData.Terrain.TERRAIN_COVER)

	return grid


static func create_demo_units() -> Array[UnitState]:
	var units: Array[UnitState] = []

	# Allies
	var vanguard_data := UnitData.new()
	vanguard_data.id = "kyle_vanguard"
	vanguard_data.unit_name = "凯尔"
	vanguard_data.job_name = "重装先锋"
	vanguard_data.team = UnitData.Team.TEAM_ALLY
	vanguard_data.max_hp = 28
	vanguard_data.atk = 10
	vanguard_data.def = 7
	vanguard_data.spd = 6
	vanguard_data.skl = 7
	vanguard_data.move_range = 4
	vanguard_data.min_attack_range = 1
	vanguard_data.max_attack_range = 1
	vanguard_data.visual_key = "unit_vanguard"
	vanguard_data.masteries = [
		_make_mastery("iron_guard", "铁壁", "被攻击防御时 DEF+3", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 3),
	]
	units.append(UnitState.new(vanguard_data, Vector2i(1, 3)))

	var striker_data := UnitData.new()
	striker_data.id = "linche_striker"
	striker_data.unit_name = "林澈"
	striker_data.job_name = "疾风剑士"
	striker_data.team = UnitData.Team.TEAM_ALLY
	striker_data.max_hp = 22
	striker_data.atk = 11
	striker_data.def = 4
	striker_data.spd = 12
	striker_data.skl = 11
	striker_data.move_range = 5
	striker_data.min_attack_range = 1
	striker_data.max_attack_range = 1
	striker_data.visual_key = "unit_striker"
	striker_data.masteries = [
		_make_mastery("momentum", "斩击势能", "击杀敌人后可再行动1次（每回合限1次）", MasteryData.Trigger.TRIGGER_ON_KILL, 0, 0, 0, 0, 0, 0, 0, true),
		_make_mastery("ambush_strike", "突袭", "主动攻击时暴击率+15%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 0, 15),
	]
	units.append(UnitState.new(striker_data, Vector2i(1, 5)))

	var sniper_data := UnitData.new()
	sniper_data.id = "suwan_sniper"
	sniper_data.unit_name = "苏晚"
	sniper_data.job_name = "异能狙击手"
	sniper_data.team = UnitData.Team.TEAM_ALLY
	sniper_data.max_hp = 19
	sniper_data.atk = 12
	sniper_data.def = 3
	sniper_data.spd = 9
	sniper_data.skl = 13
	sniper_data.move_range = 4
	sniper_data.min_attack_range = 2
	sniper_data.max_attack_range = 3
	sniper_data.visual_key = "unit_sniper"
	sniper_data.masteries = [
		_make_mastery("deadeye", "鹰眼", "距离≥2格攻击时命中+15%、暴击+15%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 15, 15, 0, 0, 2),
	]
	units.append(UnitState.new(sniper_data, Vector2i(0, 4)))

	# Enemies
	for i in range(2):
		var thug_data := UnitData.new()
		thug_data.id = "thug_%d" % (i + 1)
		thug_data.unit_name = "街头暴徒 %d" % (i + 1)
		thug_data.job_name = "帮派打手"
		thug_data.team = UnitData.Team.TEAM_ENEMY
		thug_data.max_hp = 20
		thug_data.atk = 9
		thug_data.def = 3
		thug_data.spd = 7
		thug_data.skl = 6
		thug_data.move_range = 4
		thug_data.min_attack_range = 1
		thug_data.max_attack_range = 1
		thug_data.visual_key = "unit_enemy"
		thug_data.masteries = [
			_make_mastery("brute_force", "蛮力", "主动攻击时伤害+2", MasteryData.Trigger.TRIGGER_ON_ATTACK, 2),
		]
		var thug_pos := Vector2i(7, 2) if i == 0 else Vector2i(7, 5)
		units.append(UnitState.new(thug_data, thug_pos))

	var gunner_data := UnitData.new()
	gunner_data.id = "gunner_1"
	gunner_data.unit_name = "黑帮枪手"
	gunner_data.job_name = "远程射手"
	gunner_data.team = UnitData.Team.TEAM_ENEMY
	gunner_data.max_hp = 17
	gunner_data.atk = 10
	gunner_data.def = 2
	gunner_data.spd = 8
	gunner_data.skl = 8
	gunner_data.move_range = 4
	gunner_data.min_attack_range = 2
	gunner_data.max_attack_range = 2
	gunner_data.visual_key = "unit_enemy"
	gunner_data.masteries = [
		_make_mastery("suppression", "火力压制", "主动攻击时命中+10%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 10),
	]
	units.append(UnitState.new(gunner_data, Vector2i(8, 3)))

	var enforcer_data := UnitData.new()
	enforcer_data.id = "enforcer_boss"
	enforcer_data.unit_name = "铁拳头目"
	enforcer_data.job_name = "精英骨干"
	enforcer_data.team = UnitData.Team.TEAM_ENEMY
	enforcer_data.max_hp = 30
	enforcer_data.atk = 12
	enforcer_data.def = 6
	enforcer_data.spd = 7
	enforcer_data.skl = 8
	enforcer_data.move_range = 4
	enforcer_data.min_attack_range = 1
	enforcer_data.max_attack_range = 1
	enforcer_data.visual_key = "unit_enemy"
	enforcer_data.masteries = [
		_make_mastery("vengeful_counter", "复仇反击", "反击时伤害+3", MasteryData.Trigger.TRIGGER_ON_COUNTER, 3),
	]
	units.append(UnitState.new(enforcer_data, Vector2i(8, 4)))

	return units
