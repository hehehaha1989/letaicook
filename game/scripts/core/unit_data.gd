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
@export var gender: int = ItemData.GenderReq.MALE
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

# Phase 4 & 5 RPG progression & loadout fields
@export var dp: int = 0
@export var bp: int = 50
@export var job_levels: Dictionary = {}
@export var job_exps: Dictionary = {}
@export var visited_jobs: Array[String] = []
@export var mastered_jobs: Array[String] = []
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
@export var bp_stat_levels: Dictionary = {"hp": 0, "mp": 0, "atk": 0, "def": 0, "spd": 0, "skl": 0}
@export var growth_accum: Dictionary = {"hp": 0, "mp": 0, "atk": 0, "def": 0, "spd": 0, "skl": 0}


func _get_job_data(jkey_override: String = "") -> JobData:
	var key: String = jkey_override if jkey_override != "" else job_key
	if key == "":
		return null
	return JobCatalog.get_job(key)


func _get_affinity_stat_bonus(stat_key: String, jkey_override: String = "") -> int:
	if team != Team.TEAM_ALLY:
		return 0
	var key: String = jkey_override if jkey_override != "" else job_key
	if key == "":
		return 0
	var aff: Dictionary = JobCatalog.get_character_job_affinity(id, key)
	var sb: Dictionary = aff.get("stat_bonus", {})
	return int(sb.get(stat_key, 0))


func _get_equipped_items() -> Array[ItemData]:
	var items: Array[ItemData] = []
	for item_id in [weapon_id, armor_id, accessory_id]:
		if item_id != "":
			var it: ItemData = ItemCatalog.get_item(item_id)
			if it != null:
				items.append(it)
	return items


func get_gender_symbol() -> String:
	return "♀" if gender == ItemData.GenderReq.FEMALE else "♂"


func get_gender_label() -> String:
	return "女性" if gender == ItemData.GenderReq.FEMALE else "男性"


func get_job_display_title(jkey_override: String = "") -> String:
	var key: String = jkey_override if jkey_override != "" else job_key
	var j: JobData = _get_job_data(key)
	if j == null:
		return job_name
	if team == Team.TEAM_ALLY and not j.is_exclusive:
		var aff: Dictionary = JobCatalog.get_character_job_affinity(id, key)
		var vtitle: String = str(aff.get("variant_title", ""))
		if vtitle != "":
			return "%s · %s" % [j.display_name, vtitle]
	return j.display_name


func get_bp_stat_level(stat_key: String) -> int:
	return int(bp_stat_levels.get(stat_key, 0))


func get_eff_max_hp() -> int:
	var val: int = max_hp + _get_affinity_stat_bonus("hp")
	var j: JobData = _get_job_data()
	if j != null:
		val += j.bonus_hp
	for it in _get_equipped_items():
		val += it.hp_bonus
	return maxi(1, val)


func get_eff_max_mp() -> int:
	var val: int = max_mp + _get_affinity_stat_bonus("mp")
	var j: JobData = _get_job_data()
	if j != null:
		val += j.bonus_mp
	for it in _get_equipped_items():
		val += it.mp_bonus
	return maxi(0, val)


func get_eff_atk() -> int:
	var val: int = atk + _get_affinity_stat_bonus("atk")
	var j: JobData = _get_job_data()
	if j != null:
		val += j.bonus_atk
	for it in _get_equipped_items():
		val += it.atk_bonus
	return val


func get_eff_def() -> int:
	var val: int = def + _get_affinity_stat_bonus("def")
	var j: JobData = _get_job_data()
	if j != null:
		val += j.bonus_def
	for it in _get_equipped_items():
		val += it.def_bonus
	return val


func get_eff_spd() -> int:
	var val: int = spd + _get_affinity_stat_bonus("spd")
	var j: JobData = _get_job_data()
	if j != null:
		val += j.bonus_spd
	for it in _get_equipped_items():
		val += it.spd_bonus
	return val


func get_eff_skl() -> int:
	var val: int = skl + _get_affinity_stat_bonus("skl")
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
	var val: int = _get_affinity_stat_bonus("hit")
	for it in _get_equipped_items():
		val += it.hit_bonus
	return val


func get_item_crit_bonus() -> int:
	var val: int = _get_affinity_stat_bonus("crit")
	for it in _get_equipped_items():
		val += it.crit_bonus
	return val


func get_item_avo_bonus() -> int:
	var val: int = _get_affinity_stat_bonus("avo")
	for it in _get_equipped_items():
		val += it.avo_bonus
	return val


func get_item_mp_regen() -> int:
	var val: int = 0
	for it in _get_equipped_items():
		val += it.mp_regen
	return val


func get_effective_growth_rates(jkey_override: String = "") -> Dictionary:
	var key: String = jkey_override if jkey_override != "" else job_key
	var prof: Dictionary = JobCatalog.get_character_profile(id)
	var base_g: Dictionary = prof.get("base_growth_rates", {"hp": 65, "mp": 60, "atk": 65, "def": 60, "spd": 65, "skl": 65})
	var jd: JobData = _get_job_data(key)
	var j_g: Dictionary = jd.growth_bonuses if jd != null else {}
	var aff: Dictionary = JobCatalog.get_character_job_affinity(id, key) if key != "" else {}
	var aff_g: Dictionary = aff.get("growth_bonus", {})
	var out: Dictionary = {}
	for sk in JobCatalog.STAT_KEYS:
		var total: int = int(base_g.get(sk, 60)) + int(j_g.get(sk, 0)) + int(aff_g.get(sk, 0))
		out[sk] = clampi(total, 15, 160)
	return out


func get_stats_preview_for_job(target_job_key: String, replacement_weapon_id: String = "") -> Dictionary:
	var j: JobData = _get_job_data(target_job_key)
	var items: Array[ItemData] = []
	var has_compatible_weapon: bool = false
	for item_id in [weapon_id, armor_id, accessory_id]:
		if item_id == "":
			continue
		var it: ItemData = ItemCatalog.get_item(item_id)
		if it == null:
			continue
		if it.item_type == ItemData.ItemType.WEAPON:
			if it.required_job_key != "":
				if it.required_job_key != target_job_key:
					continue
			elif j != null and it.weapon_category != j.weapon_category:
				continue
			has_compatible_weapon = true
		items.append(it)
	if not has_compatible_weapon and replacement_weapon_id != "":
		var rw: ItemData = ItemCatalog.get_item(replacement_weapon_id)
		if rw != null and rw.item_type == ItemData.ItemType.WEAPON:
			var rw_ok: bool = (rw.required_job_key == target_job_key) if rw.required_job_key != "" else (j == null or rw.weapon_category == j.weapon_category)
			if rw_ok:
				items.append(rw)

	var eq_hp: int = 0
	var eq_mp: int = 0
	var eq_atk: int = 0
	var eq_def: int = 0
	var eq_spd: int = 0
	var eq_skl: int = 0
	var eq_mov: int = 0
	var min_r: int = j.min_attack_range if j != null else min_attack_range
	var max_r: int = j.max_attack_range if j != null else max_attack_range
	for it in items:
		eq_hp += it.hp_bonus
		eq_mp += it.mp_bonus
		eq_atk += it.atk_bonus
		eq_def += it.def_bonus
		eq_spd += it.spd_bonus
		eq_skl += it.skl_bonus
		eq_mov += it.mov_bonus
		if it.item_type == ItemData.ItemType.WEAPON:
			if it.override_min_range > 0:
				min_r = it.override_min_range
			if it.override_max_range > 0:
				max_r = it.override_max_range

	return {
		"hp": maxi(1, max_hp + (j.bonus_hp if j != null else 0) + _get_affinity_stat_bonus("hp", target_job_key) + eq_hp),
		"mp": maxi(0, max_mp + (j.bonus_mp if j != null else 0) + _get_affinity_stat_bonus("mp", target_job_key) + eq_mp),
		"atk": atk + (j.bonus_atk if j != null else 0) + _get_affinity_stat_bonus("atk", target_job_key) + eq_atk,
		"def": def + (j.bonus_def if j != null else 0) + _get_affinity_stat_bonus("def", target_job_key) + eq_def,
		"spd": spd + (j.bonus_spd if j != null else 0) + _get_affinity_stat_bonus("spd", target_job_key) + eq_spd,
		"skl": skl + (j.bonus_skl if j != null else 0) + _get_affinity_stat_bonus("skl", target_job_key) + eq_skl,
		"mov": maxi(1, (j.move_range if j != null else move_range) + eq_mov),
		"min_r": maxi(1, min_r),
		"max_r": maxi(maxi(1, min_r), max_r),
		"hit_bonus": _get_affinity_stat_bonus("hit", target_job_key),
		"crit_bonus": _get_affinity_stat_bonus("crit", target_job_key),
		"avo_bonus": _get_affinity_stat_bonus("avo", target_job_key),
	}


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


func _apply_stat_delta(stat_key: String, delta: int) -> void:
	match stat_key:
		"hp":
			max_hp += delta
		"mp":
			max_mp += delta
		"atk":
			atk += delta
		"def":
			def += delta
		"spd":
			spd += delta
		"skl":
			skl += delta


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
		# Deterministic Fire-Emblem Fixed-Mode growth using Character + Job + Affinity growth rates
		var rates: Dictionary = get_effective_growth_rates()
		max_hp += 1
		max_mp += 1
		for sk in JobCatalog.STAT_KEYS:
			var rate: int = int(rates.get(sk, 60))
			var cur_acc: int = int(growth_accum.get(sk, 0)) + rate
			var gained: int = int(cur_acc / 100)
			growth_accum[sk] = cur_acc % 100
			if gained > 0:
				var mult: int = 2 if (sk == "hp" or sk == "mp") else 1
				_apply_stat_delta(sk, gained * mult)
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
		var new_jlv: int = int(job_levels[job_key]) + 1
		job_levels[job_key] = new_jlv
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
		# JLv.4 Master Seal permanent bonus (once per job)
		if new_jlv >= 4 and j != null and not mastered_jobs.has(job_key):
			mastered_jobs.append(job_key)
			for msk in j.master_bonus_stats.keys():
				_apply_stat_delta(str(msk), int(j.master_bonus_stats[msk]))

	job_exps[job_key] = cur_exp
	return j_levels_gained
