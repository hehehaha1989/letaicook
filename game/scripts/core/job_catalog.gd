class_name JobCatalog
extends RefCounted

const JOB_ORDER: Array[String] = [
	"riot_guard",
	"street_blade",
	"tactical_sniper",
	"paramedic",
	"netrunner",
	"demolitionist",
	"street_brawler",
	"fixer",
]


static func _make(
	p_id: String,
	p_name: String,
	p_desc: String,
	p_exclusive: bool,
	p_unit_id: String,
	p_cat: int,
	p_mov: int,
	p_min_r: int,
	p_max_r: int,
	p_hp: int,
	p_mp: int,
	p_atk: int,
	p_def: int,
	p_spd: int,
	p_skl: int,
	p_growth: String,
	p_skills: Array[String],
	p_masteries: Array[String]
) -> JobData:
	var j := JobData.new()
	j.id = p_id
	j.display_name = p_name
	j.description = p_desc
	j.is_exclusive = p_exclusive
	j.exclusive_unit_id = p_unit_id
	j.weapon_category = p_cat
	j.move_range = p_mov
	j.min_attack_range = p_min_r
	j.max_attack_range = p_max_r
	j.bonus_hp = p_hp
	j.bonus_mp = p_mp
	j.bonus_atk = p_atk
	j.bonus_def = p_def
	j.bonus_spd = p_spd
	j.bonus_skl = p_skl
	j.growth_stat = p_growth
	j.skill_ids = p_skills
	j.mastery_ids = p_masteries
	return j


static func get_job(job_key: String) -> JobData:
	match job_key:
		"riot_guard":
			return _make(
				"riot_guard", "防暴盾卫", "凯尔专属：高防近战前排，擅长盾击破甲与防暴壁垒",
				true, "kyle_vanguard", JobData.WeaponCategory.MELEE, 4, 1, 1,
				6, 2, 1, 4, 0, 0, "def",
				["shield_bash", "aegis_wall", "shock_ram"],
				["iron_guard", "riot_counter"]
			)
		"street_blade":
			return _make(
				"street_blade", "夜行剑客", "林澈专属：高机动近战刺客，连斩收割与击杀再动",
				true, "linche_striker", JobData.WeaponCategory.MELEE, 5, 1, 1,
				1, 4, 2, 0, 3, 2, "spd",
				["twin_slash", "shadow_lunge", "blade_tempest"],
				["momentum", "ambush_strike"]
			)
		"tactical_sniper":
			return _make(
				"tactical_sniper", "战术狙击手", "苏晚专属：2-3格超视距打击，穿甲点杀与弱点标记",
				true, "suwan_sniper", JobData.WeaponCategory.RANGED, 4, 2, 3,
				0, 5, 2, 0, 1, 4, "skl",
				["piercing_shot", "weakpoint_mark", "rail_snipe"],
				["deadeye", "calm_breath"]
			)
		"paramedic":
			return _make(
				"paramedic", "急救医师", "通用职业：全队续航核心，单体/群体治疗与战地除颤复苏",
				false, "", JobData.WeaponCategory.TACTICAL, 4, 1, 2,
				3, 10, 0, 1, 1, 3, "mp",
				["first_aid", "group_triage", "defibrillator"],
				["medical_focus", "triage_step"]
			)
		"netrunner":
			return _make(
				"netrunner", "网络骇客", "通用职业：1-3格电子侵入与减防，擅长全队超频与回蓝循环",
				false, "", JobData.WeaponCategory.TACTICAL, 4, 1, 2,
				1, 12, 1, 0, 3, 3, "mp",
				["sys_overload", "breach_protocol", "overclock_link"],
				["data_siphon", "neural_efficiency"]
			)
		"demolitionist":
			return _make(
				"demolitionist", "爆破技师", "通用职业：无视掩体的手雷与铝热弹幕，专克掩体阵地",
				false, "", JobData.WeaponCategory.RANGED, 4, 1, 2,
				4, 6, 3, 1, 0, 1, "atk",
				["flash_grenade", "breach_charge", "napalm_barrage"],
				["blast_expert", "heavy_ordnance"]
			)
		"street_brawler":
			return _make(
				"street_brawler", "地下拳手", "通用职业：高爆发近身重拳，附带吸血与残血狂暴",
				false, "", JobData.WeaponCategory.MELEE, 5, 1, 1,
				5, 3, 4, 1, 2, 0, "atk",
				["haymaker", "blood_rush", "fighting_spirit"],
				["street_vamp", "grit_fury"]
			)
		"fixer":
			return _make(
				"fixer", "公关顾问", "通用职业：都市情报交涉专家，提供士气鼓舞、回避与回蓝支援",
				false, "", JobData.WeaponCategory.TACTICAL, 5, 1, 2,
				2, 9, 1, 0, 3, 3, "spd",
				["pep_talk", "bribe_distract", "vip_toast"],
				["smooth_talker", "vip_network"]
			)
	return null


static func can_unit_use_job(unit_id: String, job_key: String) -> bool:
	var j: JobData = get_job(job_key)
	if j == null:
		return false
	if j.is_exclusive:
		return j.exclusive_unit_id == unit_id
	return true


static func get_available_jobs_for_unit(unit_id: String) -> Array[JobData]:
	var list: Array[JobData] = []
	for key in JOB_ORDER:
		if can_unit_use_job(unit_id, key):
			var j: JobData = get_job(key)
			if j != null:
				list.append(j)
	return list


static func get_all_jobs() -> Array[JobData]:
	var list: Array[JobData] = []
	for key in JOB_ORDER:
		var j: JobData = get_job(key)
		if j != null:
			list.append(j)
	return list
