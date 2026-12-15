class_name UnitData
extends Resource

enum Team {
	TEAM_ALLY = 0,
	TEAM_ENEMY = 1,
}

const EXP_PER_LEVEL: int = 100
const JOB_EXP_PER_LEVEL: int = 80
const MAX_SLOT_CAP: int = 6

@export var id: String = ""
@export var unit_name: String = ""
@export var job_name: String = ""
@export var job_key: String = ""
@export var portrait_path: String = ""
@export var level: int = 1
@export var exp: int = 0
@export var team: int = Team.TEAM_ALLY
@export var max_hp: int = 20
@export var max_mp: int = 12
@export var atk: int = 8
@export var def: int = 3
@export var spd: int = 7
@export var skl: int = 7
@export var move_range: int = 4
@export var min_attack_range: int = 1
@export var max_attack_range: int = 1
@export var visual_key: String = "unit_vanguard"
@export var masteries: Array[MasteryData] = []

# Phase 4 RPG progression & loadout fields
@export var dp: int = 0
@export var job_levels: Dictionary = {}
@export var job_exps: Dictionary = {}
@export var visited_jobs: Array[String] = []
@export var learned_skill_ids: Array[String] = []
@export var equipped_skill_ids: Array[String] = []
@export var learned_mastery_ids: Array[String] = []
@export var max_skill_slots: int = 3
@export var max_mastery_slots: int = 3
@export var weapon_id: String = ""
@export var armor_id: String = ""
@export var accessory_id: String = ""
@export var enemy_skill_ids: Array[String] = []
@export var bp_upgrades_count: int = 0


func _get_job_data() -> JobData:
	if job_key == "":
		return null
	return JobCatalog.get_job(job_key)


func _get_equipped_items() -> Array[ItemData]:
	var items: Array[ItemData] = []
	for item_id in [weapon_id, armor_id, accessory_id]:
		if item_id != "":
			var it: ItemData = ItemCatalog.get_item(item_id)
			if it != null:
				items.append(it)
	return items


func get_eff_max_hp() -> int:
	var val: int = max_hp
	var j: JobData = _get_job_data()
	if j != null:
		val += j.bonus_hp
	for it in _get_equipped_items():
		val += it.hp_bonus
	return maxi(1, val)


func get_eff_max_mp() -> int:
	var val: int = max_mp
	var j: JobData = _get_job_data()
	if j != null:
		val += j.bonus_mp
	for it in _get_equipped_items():
		val += it.mp_bonus
	return maxi(0, val)


func get_eff_atk() -> int:
	var val: int = atk
	var j: JobData = _get_job_data()
	if j != null:
		val += j.bonus_atk
	for it in _get_equipped_items():
		val += it.atk_bonus
	return val


func get_eff_def() -> int:
	var val: int = def
	var j: JobData = _get_job_data()
	if j != null:
		val += j.bonus_def
	for it in _get_equipped_items():
		val += it.def_bonus
	return val


func get_eff_spd() -> int:
	var val: int = spd
	var j: JobData = _get_job_data()
	if j != null:
		val += j.bonus_spd
	for it in _get_equipped_items():
		val += it.spd_bonus
	return val


func get_eff_skl() -> int:
	var val: int = skl
	var j: JobData = _get_job_data()
	if j != null:
		val += j.bonus_skl
	for it in _get_equipped_items():
		val += it.skl_bonus
	return val


func get_eff_move_range() -> int:
	var val: int = move_range
	var j: JobData = _get_job_data()
	if j != null:
		val = j.move_range
	for it in _get_equipped_items():
		val += it.mov_bonus
	return maxi(1, val)


func get_eff_min_range() -> int:
	var val: int = min_attack_range
	var j: JobData = _get_job_data()
	if j != null:
		val = j.min_attack_range
	if weapon_id != "":
		var w: ItemData = ItemCatalog.get_item(weapon_id)
		if w != null and w.override_min_range > 0:
			val = w.override_min_range
	return maxi(1, val)


func get_eff_max_range() -> int:
	var val: int = max_attack_range
	var j: JobData = _get_job_data()
	if j != null:
		val = j.max_attack_range
	if weapon_id != "":
		var w: ItemData = ItemCatalog.get_item(weapon_id)
		if w != null and w.override_max_range > 0:
			val = w.override_max_range
	return maxi(get_eff_min_range(), val)


func get_item_hit_bonus() -> int:
	var val: int = 0
	for it in _get_equipped_items():
		val += it.hit_bonus
	return val


func get_item_crit_bonus() -> int:
	var val: int = 0
	for it in _get_equipped_items():
		val += it.crit_bonus
	return val


func get_item_avo_bonus() -> int:
	var val: int = 0
	for it in _get_equipped_items():
		val += it.avo_bonus
	return val


func get_item_mp_regen() -> int:
	var val: int = 0
	for it in _get_equipped_items():
		val += it.mp_regen
	return val


func get_all_active_masteries() -> Array[MasteryData]:
	var list: Array[MasteryData] = []
	var seen: Dictionary = {}
	for m in masteries:
		if m != null and not seen.has(m.id):
			seen[m.id] = true
			list.append(m)
	for it in _get_equipped_items():
		if it.bonus_mastery_id != "" and not seen.has(it.bonus_mastery_id):
			var bm: MasteryData = MasteryCatalog.get_mastery(it.bonus_mastery_id)
			if bm != null:
				seen[bm.id] = true
				list.append(bm)
	return list


func get_equipped_skills() -> Array[SkillData]:
	var list: Array[SkillData] = []
	var ids: Array[String] = equipped_skill_ids if team == Team.TEAM_ALLY else enemy_skill_ids
	for sid in ids:
		var s: SkillData = SkillCatalog.get_skill(sid)
		if s != null:
			list.append(s)
	return list


func get_job_level(jkey: String) -> int:
	if jkey == "":
		return 0
	if job_levels.has(jkey):
		return int(job_levels[jkey])
	return 1 if visited_jobs.has(jkey) else 0


func get_job_exp(jkey: String) -> int:
	if jkey == "":
		return 0
	return int(job_exps.get(jkey, 0))


func get_slot_expand_dp_cost(is_skill_slot: bool) -> int:
	var cur: int = max_skill_slots if is_skill_slot else max_mastery_slots
	if cur >= MAX_SLOT_CAP:
		return -1
	match cur:
		3:
			return 120
		4:
			return 200
		5:
			return 300
	return -1


func add_exp(amount: int) -> int:
	if amount <= 0:
		return 0
	if team == Team.TEAM_ALLY:
		dp += maxi(1, int(amount / 10))
	exp += amount
	var levels_gained: int = 0
	while exp >= EXP_PER_LEVEL:
		exp -= EXP_PER_LEVEL
		level += 1
		levels_gained += 1
		if team == Team.TEAM_ALLY:
			dp += 25
		max_hp += 2
		max_mp += 2
		atk += 1
		match level % 3:
			0:
				def += 1
			1:
				spd += 1
			_:
				skl += 1
	return levels_gained


func add_job_exp(amount: int) -> int:
	if amount <= 0 or job_key == "":
		return 0
	if not visited_jobs.has(job_key):
		visited_jobs.append(job_key)
	if not job_levels.has(job_key):
		job_levels[job_key] = 1
	if not job_exps.has(job_key):
		job_exps[job_key] = 0

	if team == Team.TEAM_ALLY:
		dp += maxi(1, int(amount / 8))

	var cur_exp: int = int(job_exps[job_key]) + amount
	var j_levels_gained: int = 0
	var j: JobData = _get_job_data()
	var g_stat: String = j.growth_stat if j != null else "atk"

	while cur_exp >= JOB_EXP_PER_LEVEL:
		cur_exp -= JOB_EXP_PER_LEVEL
		job_levels[job_key] = int(job_levels[job_key]) + 1
		j_levels_gained += 1
		if team == Team.TEAM_ALLY:
			dp += 20
		match g_stat:
			"hp":
				max_hp += 2
			"mp":
				max_mp += 2
			"atk":
				atk += 1
			"def":
				def += 1
			"spd":
				spd += 1
			"skl":
				skl += 1
			_:
				atk += 1

	job_exps[job_key] = cur_exp
	return j_levels_gained
