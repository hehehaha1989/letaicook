class_name MasteryCatalog
extends RefCounted

const JOB_MASTERY_IDS: Array[String] = [
	# riot_guard
	"iron_guard", "riot_counter",
	# street_blade
	"momentum", "ambush_strike",
	# tactical_sniper
	"deadeye", "calm_breath",
	# paramedic
	"medical_focus", "triage_step",
	# netrunner
	"data_siphon", "neural_efficiency",
	# demolitionist
	"blast_expert", "heavy_ordnance",
	# street_brawler
	"street_vamp", "grit_fury",
	# fixer
	"smooth_talker", "vip_network",
]

const SHOP_IDS: Array[String] = [
	"overclock",
	"heavy_caliber",
	"evasive_step",
	"counter_stance",
	"precision_optics",
	"fortress_plate",
]


static func _make(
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
	p_refresh: bool = false,
	p_job: String = "",
	p_unlock_lv: int = 1,
	p_dp_cost: int = 30,
	p_mp_regen: int = 0,
	p_mp_atk: int = 0,
	p_mp_red: int = 0,
	p_heal_pct: int = 0,
	p_lifesteal: float = 0.0,
	p_low_hp_atk: int = 0,
	p_aoe_dmg: int = 0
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
	m.job_key = p_job
	m.unlock_job_lv = p_unlock_lv
	m.dp_cost = p_dp_cost
	m.mp_regen_per_turn = p_mp_regen
	m.mp_on_attack = p_mp_atk
	m.mp_cost_reduction = p_mp_red
	m.heal_bonus_pct = p_heal_pct
	m.lifesteal_pct = p_lifesteal
	m.low_hp_atk_bonus = p_low_hp_atk
	m.aoe_dmg_bonus = p_aoe_dmg
	return m


static func get_mastery(id: String) -> MasteryData:
	match id:
		# --- Job Passives (16 total, 2 per job) ---
		"iron_guard":
			return _make("iron_guard", "值守素养", "被攻击防御时 DEF+3", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 3, 0, 0, 0, 0, 0, false, "riot_guard", 1, 25)
		"riot_counter":
			return _make("riot_counter", "反手擒拿", "反击时 ATK+4、命中+15%", MasteryData.Trigger.TRIGGER_ON_COUNTER, 4, 0, 15, 0, 0, 0, 0, false, "riot_guard", 3, 35)

		"momentum":
			return _make("momentum", "乘胜追击", "击倒对手后可再行动1次（每回合限1次）", MasteryData.Trigger.TRIGGER_ON_KILL, 0, 0, 0, 0, 0, 0, 0, true, "street_blade", 1, 25)
		"ambush_strike":
			return _make("ambush_strike", "先声夺人", "主动进攻时暴击率+15%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 0, 15, 0, 0, 0, false, "street_blade", 2, 30)

		"deadeye":
			return _make("deadeye", "凝神瞄准", "距离≥2格攻击时命中+15%、暴击+15%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 15, 15, 0, 0, 2, false, "tactical_sniper", 1, 25)
		"calm_breath":
			return _make("calm_breath", "呼吸调整", "每回合额外回复 +2 MP，常驻命中+10%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 10, 0, 0, 0, 0, false, "tactical_sniper", 3, 35, 2)

		"medical_focus":
			return _make("medical_focus", "临床细心", "治疗效果+25%，每回合额外回复 +2 MP", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "paramedic", 1, 25, 2, 0, 0, 25)
		"triage_step":
			return _make("triage_step", "查房轻步", "被攻击防御时回避+15%，技能耗蓝 -1", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 0, 0, 0, 15, 0, 0, false, "paramedic", 3, 35, 0, 0, 1)

		"data_siphon":
			return _make("data_siphon", "后台节能", "每次普攻或技能攻击额外回复 +2 MP", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "netrunner", 1, 25, 0, 2)
		"neural_efficiency":
			return _make("neural_efficiency", "快捷键大师", "全部主动技能耗蓝 -2（最低1），常驻 SPD+2", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 2, 0, false, "netrunner", 3, 35, 0, 0, 2)

		"blast_expert":
			return _make("blast_expert", "加量礼花配方", "范围技能 (AOE) 伤害额外 +4", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "demolitionist", 1, 25, 0, 0, 0, 0, 0.0, 0, 4)
		"heavy_ordnance":
			return _make("heavy_ordnance", "重型器材搬运", "常驻 ATK+2、DEF+1", MasteryData.Trigger.TRIGGER_ALWAYS, 2, 1, 0, 0, 0, 0, 0, false, "demolitionist", 3, 35)

		"street_vamp":
			return _make("street_vamp", "体能恢复律动", "普攻与近身技能附加 25% 伤害体力恢复", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "street_brawler", 1, 25, 0, 0, 0, 0, 0.25)
		"grit_fury":
			return _make("grit_fury", "不屈赛点", "HP≤50% 时 ATK+5，常驻 SPD+2", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 2, 0, false, "street_brawler", 3, 35, 0, 0, 0, 0, 0.0, 5)

		"smooth_talker":
			return _make("smooth_talker", "微笑服务", "被攻击防御时回避+20%，每回合回复 +2 MP", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 0, 0, 0, 20, 0, 0, false, "fixer", 1, 25, 2)
		"vip_network":
			return _make("vip_network", "常客朋友圈", "常驻命中+12%、暴击+12%、SPD+2", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 12, 12, 0, 2, 0, false, "fixer", 3, 35)

		# --- Equipment Bonus & Enemy Passives ---
		"overclock":
			return _make("overclock", "满格状态", "常驻 SPD+3（更容易触发追击/防追击）", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 3)
		"heavy_caliber":
			return _make("heavy_caliber", "冠军发力", "主动攻击时 ATK+3", MasteryData.Trigger.TRIGGER_ON_ATTACK, 3)
		"evasive_step":
			return _make("evasive_step", "灵巧闪身", "被攻击防御时回避+20%", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 0, 0, 0, 20)
		"counter_stance":
			return _make("counter_stance", "稳健反击", "反击时 ATK+4、命中+10%", MasteryData.Trigger.TRIGGER_ON_COUNTER, 4, 0, 10)
		"precision_optics":
			return _make("precision_optics", "竞技校标", "常驻命中+15%、暴击+10%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 15, 10)
		"fortress_plate":
			return _make("fortress_plate", "厚实防护", "常驻 DEF+2", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 2)
		"brute_force":
			return _make("brute_force", "蛮横冲劲", "主动攻击时伤害+2", MasteryData.Trigger.TRIGGER_ON_ATTACK, 2)
		"suppression":
			return _make("suppression", "连续牵制", "主动攻击时命中+10%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 10)
		"vengeful_counter":
			return _make("vengeful_counter", "好胜回击", "反击时伤害+3", MasteryData.Trigger.TRIGGER_ON_COUNTER, 3)
	return null


static func get_masteries_for_job(job_key: String) -> Array[MasteryData]:
	var result: Array[MasteryData] = []
	for mid in JOB_MASTERY_IDS:
		var m: MasteryData = get_mastery(mid)
		if m != null and m.job_key == job_key:
			result.append(m)
	return result


static func get_cost(id: String) -> int:
	match id:
		"overclock":
			return 120
		"heavy_caliber":
			return 140
		"evasive_step":
			return 110
		"counter_stance":
			return 150
		"precision_optics":
			return 130
		"fortress_plate":
			return 120
	return 0


static func get_shop_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for id in SHOP_IDS:
		var m: MasteryData = get_mastery(id)
		if m != null:
			entries.append({
				"id": id,
				"data": m,
				"cost": get_cost(id),
			})
	return entries
