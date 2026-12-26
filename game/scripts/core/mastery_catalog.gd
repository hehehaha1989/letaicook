class_name MasteryCatalog
extends RefCounted

const JOB_MASTERY_IDS: Array[String] = [
	# === Tier 1 Base Jobs (10 x 3 = 30 masteries) ===
	"iron_guard", "riot_counter", "riot_stalwart",
	"momentum", "ambush_strike", "blade_flow",
	"deadeye", "calm_breath", "sniper_focus",
	"medical_focus", "triage_step", "medic_ward",
	"data_siphon", "neural_efficiency", "net_cache",
	"blast_expert", "heavy_ordnance", "demo_spark",
	"street_vamp", "grit_fury", "brawler_footwork",
	"smooth_talker", "vip_network", "fixer_tipjar",
	"drone_optics", "drone_tailwind", "drone_relay",
	"parkour_nimble", "parkour_momentum", "parkour_leap",

	# === Tier 2 Promoted Subclasses (20 x 2 = 40 masteries) ===
	"bulwark_aegis_core", "bulwark_thorn_counter",
	"cmd_frontline_aura", "cmd_tactical_tempo",
	"iaido_keen_edge", "iaido_pierce_heart",
	"duelist_blade_dance", "duelist_wind_regen",
	"olympian_gold_eye", "olympian_steady_draw",
	"spotter_weak_finder", "spotter_tactical_link",
	"icu_shield_care", "icu_vital_pulse",
	"rehab_kinetic_boost", "rehab_vital_strike",
	"whitehat_backdoor", "whitehat_zero_trust",
	"aiops_mp_reactor", "aiops_script_turbo",
	"pyro_supernova", "pyro_ignite_amp",
	"strobe_dazzle_veil", "strobe_stage_control",
	"champ_knockout_will", "champ_iron_chin",
	"mma_grappler_grip", "mma_blood_tempo",
	"roaster_warmth_aura", "roaster_barista_zen",
	"neg_golden_deal", "neg_untouchable",
	"racer_turbo_frame", "racer_dive_precision",
	"surveyor_high_ground", "surveyor_air_supply",
	"stunt_adrenaline_dodge", "stunt_clutch_acrobat",
	"courier_express_pace", "courier_field_kit",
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
	p_aoe_dmg: int = 0,
	p_tags: Array[String] = [],
	p_hp_regen: int = 0,
	p_shield_turn: int = 0,
	p_ign_def: float = 0.0,
	p_cred_pct: int = 0,
	p_bp_pct: int = 0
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
	m.tags = p_tags
	m.hp_regen_per_turn = p_hp_regen
	m.shield_per_turn = p_shield_turn
	m.ignore_def_pct = p_ign_def
	m.credits_bonus_pct = p_cred_pct
	m.bp_bonus_pct = p_bp_pct
	return m


static func get_mastery(id: String) -> MasteryData:
	match id:
		# =====================================================================
		# TIER 1 BASE JOB MASTERIES (10 x 3 = 30)
		# =====================================================================
		# riot_guard
		"iron_guard":
			return _make("iron_guard", "值守素养", "被攻击防御时 DEF+3", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 3, 0, 0, 0, 0, 0, false, "riot_guard", 1, 25, 0, 0, 0, 0, 0.0, 0, 0, ["guard"])
		"riot_counter":
			return _make("riot_counter", "反手擒拿", "反击时 ATK+4、命中+15%", MasteryData.Trigger.TRIGGER_ON_COUNTER, 4, 0, 15, 0, 0, 0, 0, false, "riot_guard", 3, 35, 0, 0, 0, 0, 0.0, 0, 0, ["guard", "brawl"])
		"riot_stalwart":
			return _make("riot_stalwart", "值班坚守", "每回合开始获得 +3 护盾，常驻 DEF+2", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 2, 0, 0, 0, 0, 0, false, "riot_guard", 8, 55, 0, 0, 0, 0, 0.0, 0, 0, ["guard"], 0, 3)

		# street_blade
		"momentum":
			return _make("momentum", "乘胜追击", "击倒对手后可再行动1次（每回合限1次）", MasteryData.Trigger.TRIGGER_ON_KILL, 0, 0, 0, 0, 0, 0, 0, true, "street_blade", 1, 25, 0, 0, 0, 0, 0.0, 0, 0, ["swift"])
		"ambush_strike":
			return _make("ambush_strike", "先声夺人", "主动进攻时暴击率+15%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 0, 15, 0, 0, 0, false, "street_blade", 3, 30, 0, 0, 0, 0, 0.0, 0, 0, ["swift", "precision"])
		"blade_flow":
			return _make("blade_flow", "残心连步", "常驻 SPD+3、回避+10%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 10, 3, 0, false, "street_blade", 8, 55, 0, 0, 0, 0, 0.0, 0, 0, ["swift"])

		# tactical_sniper
		"deadeye":
			return _make("deadeye", "凝神瞄准", "距离≥2格攻击时命中+15%、暴击+15%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 15, 15, 0, 0, 2, false, "tactical_sniper", 1, 25, 0, 0, 0, 0, 0.0, 0, 0, ["precision"])
		"calm_breath":
			return _make("calm_breath", "呼吸调整", "每回合额外回复 +2 MP，常驻命中+10%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 10, 0, 0, 0, 0, false, "tactical_sniper", 3, 35, 2, 0, 0, 0, 0.0, 0, 0, ["precision"])
		"sniper_focus":
			return _make("sniper_focus", "拉弓蓄势", "距离≥2格主动攻击时 ATK+3、穿透15%防御", MasteryData.Trigger.TRIGGER_ON_ATTACK, 3, 0, 0, 0, 0, 0, 2, false, "tactical_sniper", 8, 55, 0, 0, 0, 0, 0.0, 0, 0, ["precision", "aerial"], 0, 0, 0.15)

		# paramedic
		"medical_focus":
			return _make("medical_focus", "临床细心", "治疗效果+25%，每回合额外回复 +2 MP", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "paramedic", 1, 25, 2, 0, 0, 25, 0.0, 0, 0, ["medical"])
		"triage_step":
			return _make("triage_step", "查房轻步", "被攻击防御时回避+15%，技能耗蓝 -1", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 0, 0, 0, 15, 0, 0, false, "paramedic", 3, 35, 0, 0, 1, 0, 0.0, 0, 0, ["medical", "swift"])
		"medic_ward":
			return _make("medic_ward", "白衣守护", "每回合回复 +3 HP，治疗效果额外 +15%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "paramedic", 8, 55, 0, 0, 0, 15, 0.0, 0, 0, ["medical"], 3)

		# netrunner
		"data_siphon":
			return _make("data_siphon", "后台节能", "每次普攻或技能攻击额外回复 +2 MP", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "netrunner", 1, 25, 0, 2, 0, 0, 0.0, 0, 0, ["cyber"])
		"neural_efficiency":
			return _make("neural_efficiency", "快捷键大师", "全部主动技能耗蓝 -2（最低1），常驻 SPD+2", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 2, 0, false, "netrunner", 3, 35, 0, 0, 2, 0, 0.0, 0, 0, ["cyber"])
		"net_cache":
			return _make("net_cache", "缓存预加载", "每回合回复 +3 MP，主动进攻命中+12%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 12, 0, 0, 0, 0, false, "netrunner", 8, 55, 3, 0, 0, 0, 0.0, 0, 0, ["cyber"])

		# demolitionist
		"blast_expert":
			return _make("blast_expert", "加量礼花配方", "范围技能 (AOE) 伤害额外 +4", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "demolitionist", 1, 25, 0, 0, 0, 0, 0.0, 0, 4, ["blast"])
		"heavy_ordnance":
			return _make("heavy_ordnance", "重型器材搬运", "常驻 ATK+2、DEF+1", MasteryData.Trigger.TRIGGER_ALWAYS, 2, 1, 0, 0, 0, 0, 0, false, "demolitionist", 3, 35, 0, 0, 0, 0, 0.0, 0, 0, ["blast", "guard"])
		"demo_spark":
			return _make("demo_spark", "炫目引信", "主动进攻暴击+12%，AOE 伤害额外 +3", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 0, 12, 0, 0, 0, false, "demolitionist", 8, 55, 0, 0, 0, 0, 0.0, 0, 3, ["blast"])

		# street_brawler
		"street_vamp":
			return _make("street_vamp", "体能恢复律动", "普攻与近身技能附加 25% 伤害体力恢复", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "street_brawler", 1, 25, 0, 0, 0, 0, 0.25, 0, 0, ["brawl"])
		"grit_fury":
			return _make("grit_fury", "不屈赛点", "HP≤50% 时 ATK+5，常驻 SPD+2", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 2, 0, false, "street_brawler", 3, 35, 0, 0, 0, 0, 0.0, 5, 0, ["brawl"])
		"brawler_footwork":
			return _make("brawler_footwork", "拳台蝴蝶步", "主动进攻 ATK+3，回避+10%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 3, 0, 0, 0, 10, 0, 0, false, "street_brawler", 8, 55, 0, 0, 0, 0, 0.0, 0, 0, ["brawl", "swift"])

		# fixer
		"smooth_talker":
			return _make("smooth_talker", "微笑服务", "被攻击防御时回避+20%，每回合回复 +2 MP", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 0, 0, 0, 20, 0, 0, false, "fixer", 1, 25, 2, 0, 0, 0, 0.0, 0, 0, ["charm"])
		"vip_network":
			return _make("vip_network", "常客朋友圈", "常驻命中+12%、暴击+12%、SPD+2", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 12, 12, 0, 2, 0, false, "fixer", 3, 35, 0, 0, 0, 0, 0.0, 0, 0, ["charm"])
		"fixer_tipjar":
			return _make("fixer_tipjar", "招牌人气小费", "战后经费额外 +15%，常驻回避+10%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 10, 0, 0, false, "fixer", 8, 55, 0, 0, 0, 0, 0.0, 0, 0, ["charm"], 0, 0, 0.0, 15, 0)

		# drone_pilot (新增基础职业 #9)
		"drone_optics":
			return _make("drone_optics", "航拍广角镜", "距离≥2格攻击时命中+18%、暴击+10%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 18, 10, 0, 0, 2, false, "drone_pilot", 1, 25, 0, 0, 0, 0, 0.0, 0, 0, ["aerial", "precision"])
		"drone_tailwind":
			return _make("drone_tailwind", "顺风巡航", "常驻 SPD+2、回避+12%，每回合回复 +2 MP", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 12, 2, 0, false, "drone_pilot", 3, 35, 2, 0, 0, 0, 0.0, 0, 0, ["aerial"])
		"drone_relay":
			return _make("drone_relay", "低空图传中继", "攻击额外回蓝 +2 MP，AOE 伤害 +3", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "drone_pilot", 8, 55, 0, 2, 0, 0, 0.0, 0, 3, ["aerial", "cyber"])

		# parkour_coach (新增基础职业 #10)
		"parkour_nimble":
			return _make("parkour_nimble", "翻滚受身", "被攻击防御时回避+22%、DEF+1", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 1, 0, 0, 22, 0, 0, false, "parkour_coach", 1, 25, 0, 0, 0, 0, 0.0, 0, 0, ["parkour"])
		"parkour_momentum":
			return _make("parkour_momentum", "助跑惯性", "主动进攻 ATK+3、SPD+2、暴击+10%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 3, 0, 0, 10, 0, 2, 0, false, "parkour_coach", 3, 35, 0, 0, 0, 0, 0.0, 0, 0, ["parkour", "swift"])
		"parkour_leap":
			return _make("parkour_leap", "极速越障", "击倒对手后可再行动1次（每回合限1次），常驻 SPD+2", MasteryData.Trigger.TRIGGER_ON_KILL, 0, 0, 0, 0, 0, 2, 0, true, "parkour_coach", 8, 55, 0, 0, 0, 0, 0.0, 0, 0, ["parkour"])

		# =====================================================================
		# TIER 2 PROMOTED SUBCLASS MASTERIES (20 x 2 = 40)
		# =====================================================================
		# riot_bulwark
		"bulwark_aegis_core":
			return _make("bulwark_aegis_core", "重装护盾核心", "每回合自动获得 +6 护盾、常驻 DEF+3", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 3, 0, 0, 0, 0, 0, false, "riot_bulwark", 2, 50, 0, 0, 0, 0, 0.0, 0, 0, ["guard"], 0, 6)
		"bulwark_thorn_counter":
			return _make("bulwark_thorn_counter", "重盾震荡反击", "反击时 ATK+6、暴击+20%、命中+15%", MasteryData.Trigger.TRIGGER_ON_COUNTER, 6, 0, 15, 20, 0, 0, 0, false, "riot_bulwark", 6, 70, 0, 0, 0, 0, 0.0, 0, 0, ["guard", "brawl"])

		# riot_commander
		"cmd_frontline_aura":
			return _make("cmd_frontline_aura", "指挥官威严", "常驻 ATK+3、DEF+2、每回合回复 +2 MP", MasteryData.Trigger.TRIGGER_ALWAYS, 3, 2, 0, 0, 0, 0, 0, false, "riot_commander", 2, 50, 2, 0, 0, 0, 0.0, 0, 0, ["guard", "charm"])
		"cmd_tactical_tempo":
			return _make("cmd_tactical_tempo", "临场号令节奏", "全部技能耗蓝 -1、每回合获得 +4 护盾、常驻 SPD+2", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 2, 0, false, "riot_commander", 6, 70, 0, 0, 1, 0, 0.0, 0, 0, ["guard", "charm"], 0, 4)

		# blade_iaido
		"iaido_keen_edge":
			return _make("iaido_keen_edge", "极意·明镜拔刀", "主动进攻暴击+25%、ATK+3、命中+10%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 3, 0, 10, 25, 0, 0, 0, false, "blade_iaido", 2, 50, 0, 0, 0, 0, 0.0, 0, 0, ["swift", "precision"])
		"iaido_pierce_heart":
			return _make("iaido_pierce_heart", "居合贯心", "攻击额外穿透 25% 防御，暴击+15%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 15, 0, 0, 0, false, "blade_iaido", 6, 70, 0, 0, 0, 0, 0.0, 0, 0, ["swift", "precision"], 0, 0, 0.25)

		# blade_tempest_duelist
		"duelist_blade_dance":
			return _make("duelist_blade_dance", "剑舞连环", "常驻 SPD+4、回避+15%、暴击+10%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 10, 15, 4, 0, false, "blade_tempest_duelist", 2, 50, 0, 0, 0, 0, 0.0, 0, 0, ["swift", "parkour"])
		"duelist_wind_regen":
			return _make("duelist_wind_regen", "疾风气息循环", "每次攻击额外回蓝 +3 MP，主动进攻 ATK+3", MasteryData.Trigger.TRIGGER_ON_ATTACK, 3, 0, 0, 0, 0, 0, 0, false, "blade_tempest_duelist", 6, 70, 0, 3, 0, 0, 0.0, 0, 0, ["swift"])

		# sniper_olympian
		"olympian_gold_eye":
			return _make("olympian_gold_eye", "奥运金牌准心", "距离≥2格攻击时 命中+25%、暴击+25%、ATK+3", MasteryData.Trigger.TRIGGER_ON_ATTACK, 3, 0, 25, 25, 0, 0, 2, false, "sniper_olympian", 2, 50, 0, 0, 0, 0, 0.0, 0, 0, ["precision"])
		"olympian_steady_draw":
			return _make("olympian_steady_draw", "满弓穿云势", "常驻穿透 25% 防御，每回合回复 +3 MP", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "sniper_olympian", 6, 70, 3, 0, 0, 0, 0.0, 0, 0, ["precision", "aerial"], 0, 0, 0.25)

		# sniper_spotter
		"spotter_weak_finder":
			return _make("spotter_weak_finder", "破绽剖析", "常驻命中+20%、AOE 伤害 +4", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 20, 0, 0, 0, 0, false, "sniper_spotter", 2, 50, 0, 0, 0, 0, 0.0, 0, 4, ["precision", "aerial"])
		"spotter_tactical_link":
			return _make("spotter_tactical_link", "战术测距协同", "技能耗蓝 -1、每回合回蓝 +3 MP、回避+12%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 12, 0, 0, false, "sniper_spotter", 6, 70, 3, 0, 1, 0, 0.0, 0, 0, ["precision", "cyber"])

		# medic_icu
		"icu_shield_care":
			return _make("icu_shield_care", "重症防线", "治疗效果 +35%，每回合自身获得 +5 护盾", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "medic_icu", 2, 50, 0, 0, 0, 35, 0.0, 0, 0, ["medical", "guard"], 0, 5)
		"icu_vital_pulse":
			return _make("icu_vital_pulse", "生命监护律动", "每回合回复 +5 HP 与 +3 MP，防御时 DEF+3", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 3, 0, 0, 0, 0, 0, false, "medic_icu", 6, 70, 3, 0, 0, 0, 0.0, 0, 0, ["medical"], 5)

		# medic_rehab
		"rehab_kinetic_boost":
			return _make("rehab_kinetic_boost", "体能激发", "常驻 SPD+3、ATK+2、治疗效果 +20%", MasteryData.Trigger.TRIGGER_ALWAYS, 2, 0, 0, 0, 0, 3, 0, false, "medic_rehab", 2, 50, 0, 0, 0, 20, 0.0, 0, 0, ["medical", "brawl"])
		"rehab_vital_strike":
			return _make("rehab_vital_strike", "经络巧劲", "主动进攻穿透 25% 防御、暴击+18%、吸血 20%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 0, 18, 0, 0, 0, false, "medic_rehab", 6, 70, 0, 0, 0, 0, 0.20, 0, 0, ["medical", "precision"], 0, 0, 0.25)

		# net_whitehat
		"whitehat_backdoor":
			return _make("whitehat_backdoor", "后门直通", "常驻穿透 30% 防御，命中+15%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 15, 0, 0, 0, 0, false, "net_whitehat", 2, 50, 0, 0, 0, 0, 0.0, 0, 0, ["cyber", "precision"], 0, 0, 0.30)
		"whitehat_zero_trust":
			return _make("whitehat_zero_trust", "零信任防火墙", "每回合获得 +5 护盾、AOE 伤害 +4、回避+12%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 12, 0, 0, false, "net_whitehat", 6, 70, 0, 0, 0, 0, 0.0, 0, 4, ["cyber", "guard"], 0, 5)

		# net_ai_ops
		"aiops_mp_reactor":
			return _make("aiops_mp_reactor", "算力永动机", "每回合额外回复 +5 MP，每次攻击额外回蓝 +2 MP", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "net_ai_ops", 2, 50, 5, 2, 0, 0, 0.0, 0, 0, ["cyber"])
		"aiops_script_turbo":
			return _make("aiops_script_turbo", "自动化批处理", "全部主动技能耗蓝 -2（最低1），常驻 SPD+3、命中+12%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 12, 0, 0, 3, 0, false, "net_ai_ops", 6, 70, 0, 0, 2, 0, 0.0, 0, 0, ["cyber", "swift"])

		# demo_pyro
		"pyro_supernova":
			return _make("pyro_supernova", "盛焰配方", "范围技能 (AOE) 伤害 +7，常驻 ATK+2", MasteryData.Trigger.TRIGGER_ALWAYS, 2, 0, 0, 0, 0, 0, 0, false, "demo_pyro", 2, 50, 0, 0, 0, 0, 0.0, 0, 7, ["blast"])
		"pyro_ignite_amp":
			return _make("pyro_ignite_amp", "爆燃余威", "主动进攻暴击+20%、穿透 20% 防御、攻击回蓝 +2", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 0, 20, 0, 0, 0, false, "demo_pyro", 6, 70, 0, 2, 0, 0, 0.0, 0, 0, ["blast", "brawl"], 0, 0, 0.20)

		# demo_strobe
		"strobe_dazzle_veil":
			return _make("strobe_dazzle_veil", "强光致盲幕", "被攻击防御时回避+25%，每回合回复 +3 MP", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 0, 0, 0, 25, 0, 0, false, "demo_strobe", 2, 50, 3, 0, 0, 0, 0.0, 0, 0, ["blast", "charm"])
		"strobe_stage_control":
			return _make("strobe_stage_control", "全域舞台调度", "AOE 伤害 +5、常驻命中+18%、SPD+2", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 18, 0, 0, 2, 0, false, "demo_strobe", 6, 70, 0, 0, 0, 0, 0.0, 0, 5, ["blast", "cyber"])

		# brawler_champion
		"champ_knockout_will":
			return _make("champ_knockout_will", "冠军绝杀意志", "常驻 ATK+4、暴击+18%，HP≤50% 时再额外 ATK+6", MasteryData.Trigger.TRIGGER_ALWAYS, 4, 0, 0, 18, 0, 0, 0, false, "brawler_champion", 2, 50, 0, 0, 0, 0, 0.0, 6, 0, ["brawl"])
		"champ_iron_chin":
			return _make("champ_iron_chin", "钢铁下巴", "每回合自动回复 +4 HP 与 +4 护盾，常驻 DEF+2", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 2, 0, 0, 0, 0, 0, false, "brawler_champion", 6, 70, 0, 0, 0, 0, 0.0, 0, 0, ["brawl", "guard"], 4, 4)

		# brawler_mma
		"mma_grappler_grip":
			return _make("mma_grappler_grip", "铁腕缠斗", "攻击附带 35% 吸血恢复，反击时 ATK+5", MasteryData.Trigger.TRIGGER_ON_COUNTER, 5, 0, 0, 0, 0, 0, 0, false, "brawler_mma", 2, 50, 0, 0, 0, 0, 0.35, 0, 0, ["brawl"])
		"mma_blood_tempo":
			return _make("mma_blood_tempo", "八角笼节奏", "常驻穿透 20% 防御、SPD+3、命中+12%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 12, 0, 0, 3, 0, false, "brawler_mma", 6, 70, 0, 0, 0, 0, 0.0, 0, 0, ["brawl", "swift"], 0, 0, 0.20)

		# fixer_roaster
		"roaster_warmth_aura":
			return _make("roaster_warmth_aura", "暖心烘焙香", "每回合回复 +4 HP 与 +4 MP，治疗效果 +20%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "fixer_roaster", 2, 50, 4, 0, 0, 20, 0.0, 0, 0, ["charm", "medical"], 4)
		"roaster_barista_zen":
			return _make("roaster_barista_zen", "冠军拉花专注", "技能耗蓝 -2（最低1），常驻命中+15%、回避+15%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 15, 0, 15, 0, 0, false, "fixer_roaster", 6, 70, 0, 0, 2, 0, 0.0, 0, 0, ["charm"])

		# fixer_negotiator
		"neg_golden_deal":
			return _make("neg_golden_deal", "王牌分成协议", "战后经费额外 +25%、全员个人 BP 额外 +20%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "fixer_negotiator", 2, 50, 0, 0, 0, 0, 0.0, 0, 0, ["charm"], 0, 0, 0.0, 25, 20)
		"neg_untouchable":
			return _make("neg_untouchable", "滴水不漏公关", "常驻回避+25%、暴击+15%、SPD+3", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 15, 25, 3, 0, false, "fixer_negotiator", 6, 70, 0, 0, 0, 0, 0.0, 0, 0, ["charm", "swift"])

		# drone_racer
		"racer_turbo_frame":
			return _make("racer_turbo_frame", "碳纤竞速机架", "常驻 SPD+4、回避+18%、暴击+12%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 12, 18, 4, 0, false, "drone_racer", 2, 50, 0, 0, 0, 0, 0.0, 0, 0, ["aerial", "swift"])
		"racer_dive_precision":
			return _make("racer_dive_precision", "FPV 锁定俯冲", "距离≥2格主动攻击 ATK+4、暴击+20%、穿透20%防御", MasteryData.Trigger.TRIGGER_ON_ATTACK, 4, 0, 0, 20, 0, 0, 2, false, "drone_racer", 6, 70, 0, 0, 0, 0, 0.0, 0, 0, ["aerial", "precision"], 0, 0, 0.20)

		# drone_surveyor
		"surveyor_high_ground":
			return _make("surveyor_high_ground", "高空俯瞰优势", "常驻命中+22%、AOE 伤害 +5", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 22, 0, 0, 0, 0, false, "drone_surveyor", 2, 50, 0, 0, 0, 0, 0.0, 0, 5, ["aerial", "precision"])
		"surveyor_air_supply":
			return _make("surveyor_air_supply", "全天候补给链", "每回合回复 +3 MP 与 +4 护盾，治疗效果 +25%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "drone_surveyor", 6, 70, 3, 0, 0, 25, 0.0, 0, 0, ["aerial", "medical"], 0, 4)

		# parkour_stunt
		"stunt_adrenaline_dodge":
			return _make("stunt_adrenaline_dodge", "肾上腺素闪避", "常驻回避+25%、反击时 ATK+5 暴击+20%", MasteryData.Trigger.TRIGGER_ON_COUNTER, 5, 0, 0, 20, 25, 0, 0, false, "parkour_stunt", 2, 50, 0, 0, 0, 0, 0.0, 0, 0, ["parkour", "swift"])
		"stunt_clutch_acrobat":
			return _make("stunt_clutch_acrobat", "绝境翻盘特技", "HP≤50% 时 ATK+7、常驻暴击+18%、吸血 20%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 18, 0, 0, 0, false, "parkour_stunt", 6, 70, 0, 0, 0, 0, 0.20, 7, 0, ["parkour", "brawl"])

		# parkour_courier
		"courier_express_pace":
			return _make("courier_express_pace", "全城极速达", "常驻 SPD+5、回避+15%、每回合回复 +3 MP", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 15, 5, 0, false, "parkour_courier", 2, 50, 3, 0, 0, 0, 0.0, 0, 0, ["parkour", "swift"])
		"courier_field_kit":
			return _make("courier_field_kit", "随行救急挎包", "治疗效果 +25%、技能耗蓝 -1、每回合回复 +3 HP", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 0, 0, false, "parkour_courier", 6, 70, 0, 0, 1, 25, 0.0, 0, 0, ["parkour", "medical"], 3)

		# =====================================================================
		# Equipment Bonus & Enemy Passives
		# =====================================================================
		"overclock":
			return _make("overclock", "满格状态", "常驻 SPD+3（更容易触发追击/防追击）", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 3, 0, false, "", 1, 30, 0, 0, 0, 0, 0.0, 0, 0, ["swift"])
		"heavy_caliber":
			return _make("heavy_caliber", "冠军发力", "主动攻击时 ATK+3", MasteryData.Trigger.TRIGGER_ON_ATTACK, 3, 0, 0, 0, 0, 0, 0, false, "", 1, 30, 0, 0, 0, 0, 0.0, 0, 0, ["brawl"])
		"evasive_step":
			return _make("evasive_step", "灵巧闪身", "被攻击防御时回避+20%", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 0, 0, 0, 20, 0, 0, false, "", 1, 30, 0, 0, 0, 0, 0.0, 0, 0, ["parkour"])
		"counter_stance":
			return _make("counter_stance", "稳健反击", "反击时 ATK+4、命中+10%", MasteryData.Trigger.TRIGGER_ON_COUNTER, 4, 0, 10, 0, 0, 0, 0, false, "", 1, 30, 0, 0, 0, 0, 0.0, 0, 0, ["guard"])
		"precision_optics":
			return _make("precision_optics", "竞技校标", "常驻命中+15%、暴击+10%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 15, 10, 0, 0, 0, false, "", 1, 30, 0, 0, 0, 0, 0.0, 0, 0, ["precision"])
		"fortress_plate":
			return _make("fortress_plate", "厚实防护", "常驻 DEF+2", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 2, 0, 0, 0, 0, 0, false, "", 1, 30, 0, 0, 0, 0, 0.0, 0, 0, ["guard"])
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
