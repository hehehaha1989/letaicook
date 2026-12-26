class_name JobCatalog
extends RefCounted

# 10 Tier-1 Base Jobs (3 exclusive + 7 universal)
const BASE_JOB_ORDER: Array[String] = [
	"riot_guard",
	"street_blade",
	"tactical_sniper",
	"paramedic",
	"netrunner",
	"demolitionist",
	"street_brawler",
	"fixer",
	"drone_pilot",
	"parkour_coach",
]

# 20 Tier-2 Promoted Subclasses (2 branches per base job — Troubleshooter style!)
const PROMOTED_JOB_ORDER: Array[String] = [
	"riot_bulwark", "riot_commander",
	"blade_iaido", "blade_tempest_duelist",
	"sniper_olympian", "sniper_spotter",
	"medic_icu", "medic_rehab",
	"net_whitehat", "net_ai_ops",
	"demo_pyro", "demo_strobe",
	"brawler_champion", "brawler_mma",
	"fixer_roaster", "fixer_negotiator",
	"drone_racer", "drone_surveyor",
	"parkour_stunt", "parkour_courier",
]

# Complete 30-job registry (Base + Promoted)
const JOB_ORDER: Array[String] = [
	"riot_guard", "riot_bulwark", "riot_commander",
	"street_blade", "blade_iaido", "blade_tempest_duelist",
	"tactical_sniper", "sniper_olympian", "sniper_spotter",
	"paramedic", "medic_icu", "medic_rehab",
	"netrunner", "net_whitehat", "net_ai_ops",
	"demolitionist", "demo_pyro", "demo_strobe",
	"street_brawler", "brawler_champion", "brawler_mma",
	"fixer", "fixer_roaster", "fixer_negotiator",
	"drone_pilot", "drone_racer", "drone_surveyor",
	"parkour_coach", "parkour_stunt", "parkour_courier",
]

const STAT_KEYS: Array[String] = ["hp", "mp", "atk", "def", "spd", "skl"]

# Extended JLv.1 -> JLv.10 smooth progressive EXP table
const JOB_EXP_CURVE: Array[int] = [60, 75, 90, 105, 120, 135, 150, 170, 190]


static func get_job_exp_for_level(jlv: int) -> int:
	if jlv >= JobData.MAX_JOB_LEVEL:
		return 0
	var idx: int = clampi(jlv - 1, 0, JOB_EXP_CURVE.size() - 1)
	return JOB_EXP_CURVE[idx]


static func _make(
	p_id: String,
	p_name: String,
	p_role: String,
	p_desc: String,
	p_lore: String,
	p_accent: Color,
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
	p_growth_bonuses: Dictionary,
	p_jlv5_desc: String,
	p_jlv5_stats: Dictionary,
	p_master_desc: String,
	p_master_stats: Dictionary,
	p_skills: Array[String],
	p_masteries: Array[String],
	p_tier: int = 1,
	p_parent: String = "",
	p_branches: Array[String] = []
) -> JobData:
	var j := JobData.new()
	j.id = p_id
	j.display_name = p_name
	j.role_tag = p_role
	j.description = p_desc
	j.lore_text = p_lore
	j.icon_path = "res://assets/art/jobs/job_netrunner.png" if p_id == "netrunner" else ("res://assets/art/jobs/job_%s.svg" % p_id)
	j.accent_color = p_accent
	j.is_exclusive = p_exclusive
	j.exclusive_unit_id = p_unit_id
	j.tier = p_tier
	j.parent_job_key = p_parent
	j.branch_job_keys = p_branches
	j.weapon_family_key = p_parent if p_parent != "" else p_id
	j.unlock_req_parent_jlv = JobData.PROMOTION_PARENT_JLV if p_tier >= 2 else 0
	j.unlock_req_unit_lv = JobData.PROMOTION_UNIT_LV if p_tier >= 2 else 1
	j.unlock_dp_cost = 60 if p_tier >= 2 else 0
	j.max_job_level = JobData.MAX_JOB_LEVEL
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
	j.growth_bonuses = p_growth_bonuses
	j.jlv5_bonus_desc = p_jlv5_desc
	j.jlv5_bonus_stats = p_jlv5_stats
	j.master_bonus_desc = p_master_desc
	j.master_bonus_stats = p_master_stats
	j.skill_ids = p_skills
	j.mastery_ids = p_masteries
	return j


static func get_job(job_key: String) -> JobData:
	match job_key:
		# =====================================================================
		# TIER 1 — 10 BASE JOBS
		# =====================================================================
		"riot_guard":
			return _make(
				"riot_guard", "社区安保队长", "稳健前排 · 秩序守护",
				"凯尔专属基础职：稳重可靠的巡防前排，达到 JLv.5 可进阶为【重装特勤教官】或【街区应急指挥官】。",
				"深得街坊信赖的商业街巡防队长，精通应急秩序维护与贴身护卫。擅长抢占前排有利位置稳住局面，凭扎实身板与【反手擒拿】替队友挡下正面冲击。",
				Color(0.20, 0.56, 0.90),
				true, "kyle_vanguard", JobData.WeaponCategory.MELEE, 4, 1, 1,
				6, 2, 1, 4, 0, 0, "def",
				{"hp": 15, "mp": 0, "atk": 5, "def": 25, "spd": -5, "skl": 5},
				"JLv.5 进阶突破：解锁双系进阶职业，永久 DEF +1、HP +2", {"def": 1, "hp": 2},
				"JLv.10 宗师冠冕：永久 基础 HP +5、DEF +3", {"hp": 5, "def": 3},
				["shield_bash", "aegis_wall", "shock_ram", "bastion_oath"],
				["iron_guard", "riot_counter", "riot_stalwart"],
				1, "", ["riot_bulwark", "riot_commander"]
			)
		"street_blade":
			return _make(
				"street_blade", "剑道社主将", "迅捷连击 · 乘胜追击",
				"林澈专属基础职：步法轻快的道场王牌，达到 JLv.5 可进阶为【居合剑豪】或【疾风连斩手】。",
				"在市级剑道大会屡获佳绩的明星主将，凭借 5 格敏捷步法与迅猛连击掌控节奏。核心特质【乘胜追击】可在击倒对手后立刻再动一次，瞬间打穿阵型。",
				Color(0.16, 0.64, 0.86),
				true, "linche_striker", JobData.WeaponCategory.MELEE, 5, 1, 1,
				1, 4, 2, 0, 3, 2, "spd",
				{"hp": 0, "mp": 5, "atk": 15, "def": 0, "spd": 25, "skl": 15},
				"JLv.5 进阶突破：解锁双系进阶职业，永久 SPD +1、ATK +1", {"spd": 1, "atk": 1},
				"JLv.10 宗师冠冕：永久 基础 SPD +3、ATK +2", {"spd": 3, "atk": 2},
				["twin_slash", "shadow_lunge", "blade_tempest", "crescent_draw"],
				["momentum", "ambush_strike", "blade_flow"],
				1, "", ["blade_iaido", "blade_tempest_duelist"]
			)
		"tactical_sniper":
			return _make(
				"tactical_sniper", "射箭馆教练", "远程点射 · 破绽锁定",
				"苏晚专属基础职：2-3格精准远射，达到 JLv.5 可进阶为【国手级神射手】或【战术观察员】。",
				"城东综合运动中心的人气射箭教练，专注力与空间感出类拔萃。能在对手反击距离外精准命中要害，并用【视线锁定】替同伴打开突破口。",
				Color(0.16, 0.68, 0.50),
				true, "suwan_sniper", JobData.WeaponCategory.RANGED, 4, 2, 3,
				0, 5, 2, 0, 1, 4, "skl",
				{"hp": -5, "mp": 10, "atk": 15, "def": 0, "spd": 10, "skl": 25},
				"JLv.5 进阶突破：解锁双系进阶职业，永久 SKL +1、MP +2", {"skl": 1, "mp": 2},
				"JLv.10 宗师冠冕：永久 基础 SKL +3、MP +5", {"skl": 3, "mp": 5},
				["piercing_shot", "weakpoint_mark", "rail_snipe", "volley_pin"],
				["deadeye", "calm_breath", "sniper_focus"],
				1, "", ["sniper_olympian", "sniper_spotter"]
			)
		"paramedic":
			return _make(
				"paramedic", "急诊护士", "温柔照护 · 团队续航",
				"通用基础职：队伍续航核心，达到 JLv.5 可进阶为【重症监护医师】或【运动康复理疗师】。",
				"市民医院急诊科出身的白衣天使，面对连番奔波与突发状况总能临危不乱。无论是日常清创包扎还是关键时刻的 AED 应急复苏，都是小队最安心的后盾。",
				Color(0.90, 0.36, 0.52),
				false, "", JobData.WeaponCategory.TACTICAL, 4, 1, 2,
				3, 10, 0, 1, 1, 3, "mp",
				{"hp": 10, "mp": 25, "atk": 0, "def": 10, "spd": 5, "skl": 15},
				"JLv.5 进阶突破：解锁双系进阶职业，永久 MP +3、HP +2", {"mp": 3, "hp": 2},
				"JLv.10 宗师冠冕：永久 基础 MP +6、HP +4", {"mp": 6, "hp": 4},
				["first_aid", "group_triage", "defibrillator", "vital_infusion"],
				["medical_focus", "triage_step", "medic_ward"],
				1, "", ["medic_icu", "medic_rehab"]
			)
		"netrunner":
			return _make(
				"netrunner", "全栈程序员", "信息干扰 · 效率提速",
				"通用基础职：1-3格数码干扰与破防，达到 JLv.5 可进阶为【白帽安全架构师】或【AI 自动化工程师】。",
				"随身携带轻薄笔记本与全套转接头的都市程序员。擅长利用无线信号与信息弹窗打乱对手节奏，研习的【后台节能】与【快捷键大师】对所有高消耗职业都极实用。",
				Color(0.50, 0.38, 0.86),
				false, "", JobData.WeaponCategory.TACTICAL, 4, 1, 2,
				1, 12, 1, 0, 3, 3, "mp",
				{"hp": 0, "mp": 30, "atk": 5, "def": 0, "spd": 15, "skl": 20},
				"JLv.5 进阶突破：解锁双系进阶职业，永久 MP +3、SKL +1", {"mp": 3, "skl": 1},
				"JLv.10 宗师冠冕：永久 基础 MP +6、SKL +2", {"mp": 6, "skl": 2},
				["sys_overload", "breach_protocol", "overclock_link", "firewall_surge"],
				["data_siphon", "neural_efficiency", "net_cache"],
				1, "", ["net_whitehat", "net_ai_ops"]
			)
		"demolitionist":
			return _make(
				"demolitionist", "舞台特效师", "声光震慑 · 范围控场",
				"通用基础职：无视掩体的范围声光轰炸，达到 JLv.5 可进阶为【烟火艺术大师】或【声光电控场总监】。",
				"活跃于音乐节与商业演出的资深舞美特效师。善用高亮度镁粉闪光包、定向气爆筒与压轴礼花筒制造华丽的范围声光冲击，轻松瓦解躲在障碍后的对手。",
				Color(0.92, 0.54, 0.14),
				false, "", JobData.WeaponCategory.RANGED, 4, 1, 2,
				4, 6, 3, 1, 0, 1, "atk",
				{"hp": 15, "mp": 10, "atk": 25, "def": 10, "spd": 0, "skl": 5},
				"JLv.5 进阶突破：解锁双系进阶职业，永久 ATK +1、HP +2", {"atk": 1, "hp": 2},
				"JLv.10 宗师冠冕：永久 基础 ATK +3、HP +4", {"atk": 3, "hp": 4},
				["flash_grenade", "breach_charge", "napalm_barrage", "encore_salvo"],
				["blast_expert", "heavy_ordnance", "demo_spark"],
				1, "", ["demo_pyro", "demo_strobe"]
			)
		"street_brawler":
			return _make(
				"street_brawler", "拳击健身教练", "近身重拳 · 越战越勇",
				"通用基础职：高爆发近身格斗，达到 JLv.5 可进阶为【职业拳王】或【综合格斗教头】。",
				"商业街人气拳击俱乐部的金牌私教，兼具 5 格灵活步法与扎实爆发力。在贴身对抗中靠连拳打出高额压制，并凭【体能恢复律动】在缠斗中越打越稳。",
				Color(0.88, 0.28, 0.34),
				false, "", JobData.WeaponCategory.MELEE, 5, 1, 1,
				5, 3, 4, 1, 2, 0, "atk",
				{"hp": 20, "mp": 0, "atk": 25, "def": 10, "spd": 15, "skl": 0},
				"JLv.5 进阶突破：解锁双系进阶职业，永久 ATK +1、HP +2", {"atk": 1, "hp": 2},
				"JLv.10 宗师冠冕：永久 基础 ATK +3、HP +5", {"atk": 3, "hp": 5},
				["haymaker", "blood_rush", "fighting_spirit", "meteor_upper"],
				["street_vamp", "grit_fury", "brawler_footwork"],
				1, "", ["brawler_champion", "brawler_mma"]
			)
		"fixer":
			return _make(
				"fixer", "咖啡馆主理人", "暖心鼓舞 · 游刃有余",
				"通用基础职：社交与士气引擎，达到 JLv.5 可进阶为【精品烘焙大师】或【商圈谈判专家】。",
				"经营着街角网红精品咖啡馆的全能店长，人脉广博、谈吐从容。一杯手冲拉花即可让同伴重振旗鼓，高机动身法与【微笑服务】令对手屡屡扑空。",
				Color(0.82, 0.56, 0.16),
				false, "", JobData.WeaponCategory.TACTICAL, 5, 1, 2,
				2, 9, 1, 0, 3, 3, "spd",
				{"hp": 5, "mp": 20, "atk": 5, "def": 5, "spd": 20, "skl": 15},
				"JLv.5 进阶突破：解锁双系进阶职业，永久 SPD +1、SKL +1", {"spd": 1, "skl": 1},
				"JLv.10 宗师冠冕：永久 基础 SPD +3、SKL +2", {"spd": 3, "skl": 2},
				["pep_talk", "bribe_distract", "vip_toast", "espresso_rush"],
				["smooth_talker", "vip_network", "fixer_tipjar"],
				1, "", ["fixer_roaster", "fixer_negotiator"]
			)
		"drone_pilot":
			return _make(
				"drone_pilot", "无人机摄影师", "制空侦察 · 无视掩体",
				"新增通用基础职：2-3格航拍视角跨障突袭，达到 JLv.5 可进阶为【竞速穿越机飞手】或【测绘巡检专家】。",
				"活跃在晴空城区的专业航拍创作者，熟练操控多旋翼穿越机越过掩体侦察破绽，既能发动俯冲袭扰，也能给前线队友精准空投补给。",
				Color(0.22, 0.60, 0.90),
				false, "", JobData.WeaponCategory.RANGED, 4, 2, 3,
				1, 8, 2, 0, 2, 4, "skl",
				{"hp": 5, "mp": 15, "atk": 10, "def": 0, "spd": 15, "skl": 25},
				"JLv.5 进阶突破：解锁双系进阶职业，永久 SKL +1、MP +2", {"skl": 1, "mp": 2},
				"JLv.10 宗师冠冕：永久 基础 SKL +3、SPD +2", {"skl": 3, "spd": 2},
				["drone_recon_shot", "drone_mark_ping", "drone_swarm_dive", "drone_airdrop"],
				["drone_optics", "drone_tailwind", "drone_relay"],
				1, "", ["drone_racer", "drone_surveyor"]
			)
		"parkour_coach":
			return _make(
				"parkour_coach", "街头跑酷教练", "6格疾行 · 翻越切入",
				"新增通用基础职：全场最高机动与闪避绕后，达到 JLv.5 可进阶为【极限特技替身】或【城市疾行信使】。",
				"擅长利用楼宇护栏与花坛借力腾跃的城市跑酷达人。凭借惊人的 6 格步法与灵活受身技巧，总能瞬间绕至对手侧翼打出致命节奏。",
				Color(0.18, 0.70, 0.54),
				false, "", JobData.WeaponCategory.MELEE, 6, 1, 1,
				2, 5, 2, 0, 4, 2, "spd",
				{"hp": 10, "mp": 5, "atk": 15, "def": 0, "spd": 30, "skl": 10},
				"JLv.5 进阶突破：解锁双系进阶职业，永久 SPD +2", {"spd": 2},
				"JLv.10 宗师冠冕：永久 基础 SPD +4、ATK +2", {"spd": 4, "atk": 2},
				["parkour_vault_kick", "parkour_smoke_dash", "parkour_flank_combo", "parkour_rally_run"],
				["parkour_nimble", "parkour_momentum", "parkour_leap"],
				1, "", ["parkour_stunt", "parkour_courier"]
			)

		# =====================================================================
		# TIER 2 — 20 PROMOTED SUBCLASSES (Troubleshooter Forking Paths!)
		# =====================================================================
		# --- riot_guard -> riot_bulwark / riot_commander ---
		"riot_bulwark":
			return _make(
				"riot_bulwark", "重装特勤教官", "进阶壁垒 · 护盾反击",
				"社区安保队长进阶 A：极致重甲护盾与强力震荡反击，正面不可逾越的移动堡垒。",
				"历经无数突发演练锤炼出的铁壁教官。每回合自动展开厚重防护盾，并以极具威慑力的重盾反击让所有敢于主动贴脸的对手付出代价。",
				Color(0.16, 0.44, 0.80),
				true, "kyle_vanguard", JobData.WeaponCategory.MELEE, 4, 1, 1,
				12, 4, 3, 8, 0, 1, "def",
				{"hp": 25, "mp": 5, "atk": 10, "def": 35, "spd": 0, "skl": 10},
				"JLv.5 进阶精通：永久 基础 HP +4、DEF +2", {"hp": 4, "def": 2},
				"JLv.10 宗师冠冕：永久 基础 HP +8、DEF +4", {"hp": 8, "def": 4},
				["bulwark_fortress", "bulwark_quake_slam", "bulwark_titan_guard"],
				["bulwark_aegis_core", "bulwark_thorn_counter"],
				2, "riot_guard", []
			)
		"riot_commander":
			return _make(
				"riot_commander", "街区应急指挥官", "进阶统帅 · 攻防号令",
				"社区安保队长进阶 B：兼具 5 格前压与全队护盾/攻击号令的阵地总指挥。",
				"统筹整个片区安保联动的王牌指挥官。不仅能亲率尖刀撕开防线，更擅长用果断的总攻与防线号令把整支小队的攻防战力瞬间拔高一个档次。",
				Color(0.24, 0.56, 0.94),
				true, "kyle_vanguard", JobData.WeaponCategory.MELEE, 5, 1, 1,
				9, 8, 4, 6, 2, 2, "atk",
				{"hp": 20, "mp": 15, "atk": 20, "def": 25, "spd": 10, "skl": 15},
				"JLv.5 进阶精通：永久 基础 ATK +2、DEF +2", {"atk": 2, "def": 2},
				"JLv.10 宗师冠冕：永久 基础 HP +6、ATK +3、DEF +3", {"hp": 6, "atk": 3, "def": 3},
				["cmd_tactical_order", "cmd_spearhead_charge", "cmd_aegis_formation"],
				["cmd_frontline_aura", "cmd_tactical_tempo"],
				2, "riot_guard", []
			)

		# --- street_blade -> blade_iaido / blade_tempest_duelist ---
		"blade_iaido":
			return _make(
				"blade_iaido", "居合剑豪", "进阶拔刀 · 一击必杀",
				"剑道社主将进阶 A：极限暴击与高额穿甲的居合拔刀流，专精单体瞬间斩杀。",
				"将剑道收剑与出鞘之间的刹那速度磨砺至化境的拔刀宗师。每一次出鞘都自带惊人暴击与破甲力，面对重甲头目亦能一刀断阵。",
				Color(0.12, 0.50, 0.82),
				true, "linche_striker", JobData.WeaponCategory.MELEE, 5, 1, 1,
				4, 6, 6, 1, 5, 5, "atk",
				{"hp": 5, "mp": 10, "atk": 30, "def": 5, "spd": 25, "skl": 25},
				"JLv.5 进阶精通：永久 基础 ATK +2、SKL +2", {"atk": 2, "skl": 2},
				"JLv.10 宗师冠冕：永久 基础 ATK +4、SKL +3、SPD +2", {"atk": 4, "skl": 3, "spd": 2},
				["iaido_flash_cut", "iaido_sever_stance", "iaido_zen_execution"],
				["iaido_keen_edge", "iaido_pierce_heart"],
				2, "street_blade", []
			)
		"blade_tempest_duelist":
			return _make(
				"blade_tempest_duelist", "疾风连斩手", "进阶游击 · 三连收割",
				"剑道社主将进阶 B：6 格超快步法与三段疾风连击，配合再动完成华丽清屏。",
				"如初夏旋风般掠过战场的极速剑士。以 6 格惊人机动与密不透风的多段连斩压垮敌阵，连击同时还能不断回收精力，越战越快。",
				Color(0.14, 0.70, 0.84),
				true, "linche_striker", JobData.WeaponCategory.MELEE, 6, 1, 1,
				3, 8, 4, 1, 7, 4, "spd",
				{"hp": 5, "mp": 15, "atk": 20, "def": 0, "spd": 35, "skl": 20},
				"JLv.5 进阶精通：永久 基础 SPD +3、ATK +1", {"spd": 3, "atk": 1},
				"JLv.10 宗师冠冕：永久 基础 SPD +5、ATK +3", {"spd": 5, "atk": 3},
				["duelist_gale_flurry", "duelist_phantom_step", "duelist_typhoon_dance"],
				["duelist_blade_dance", "duelist_wind_regen"],
				2, "street_blade", []
			)

		# --- tactical_sniper -> sniper_olympian / sniper_spotter ---
		"sniper_olympian":
			return _make(
				"sniper_olympian", "国手级神射手", "进阶超距 · 穿甲狙杀",
				"射箭馆教练进阶 A：2-4 格基础射程与 5 格超视距穿甲技能，绝对远程主炮。",
				"站在全国射箭领奖台顶端的王牌国手。极致的稳定心境赋予其 2-4 格常态射程与恐怖穿甲暴击，在任何角落都能一箭定音。",
				Color(0.12, 0.62, 0.44),
				true, "suwan_sniper", JobData.WeaponCategory.RANGED, 4, 2, 4,
				2, 8, 6, 1, 3, 8, "skl",
				{"hp": 0, "mp": 15, "atk": 25, "def": 0, "spd": 15, "skl": 35},
				"JLv.5 进阶精通：永久 基础 SKL +2、ATK +2", {"skl": 2, "atk": 2},
				"JLv.10 宗师冠冕：永久 基础 SKL +4、ATK +4", {"skl": 4, "atk": 4},
				["olympian_gold_arrow", "olympian_horizon_snipe", "olympian_perfect_release"],
				["olympian_gold_eye", "olympian_steady_draw"],
				2, "tactical_sniper", []
			)
		"sniper_spotter":
			return _make(
				"sniper_spotter", "战术观察员", "进阶策应 · 群体破绽",
				"射箭馆教练进阶 B：5 格灵动走位、大范围群体破防标记与全队火控增益。",
				"洞察全局微末变化的金牌战术分析师。擅长用大范围破绽标绘削弱成片敌军，并将火控信息实时共享给全队，成倍放大全员输出。",
				Color(0.20, 0.68, 0.60),
				true, "suwan_sniper", JobData.WeaponCategory.RANGED, 5, 2, 3,
				3, 12, 4, 1, 4, 7, "mp",
				{"hp": 5, "mp": 25, "atk": 15, "def": 5, "spd": 20, "skl": 30},
				"JLv.5 进阶精通：永久 基础 MP +4、SKL +2", {"mp": 4, "skl": 2},
				"JLv.10 宗师冠冕：永久 基础 MP +8、SKL +4", {"mp": 8, "skl": 4},
				["spotter_wide_scan", "spotter_pinpoint_burst", "spotter_command_sight"],
				["spotter_weak_finder", "spotter_tactical_link"],
				2, "tactical_sniper", []
			)

		# --- paramedic -> medic_icu / medic_rehab ---
		"medic_icu":
			return _make(
				"medic_icu", "重症监护医师", "进阶圣手 · 护盾群疗",
				"急诊护士进阶 A：最强治疗量与护盾兼备的生命防线，全队几乎永不倒地。",
				"坐镇重症监护室的权威医师。不仅拥有全职业最高的单体与群体回复量，更能在治疗的同时覆上厚实防护盾，彻底稳住高难连战血线。",
				Color(0.86, 0.28, 0.46),
				false, "", JobData.WeaponCategory.TACTICAL, 4, 1, 2,
				7, 16, 1, 4, 2, 6, "mp",
				{"hp": 15, "mp": 35, "atk": 0, "def": 20, "spd": 10, "skl": 25},
				"JLv.5 进阶精通：永久 基础 MP +4、HP +3", {"mp": 4, "hp": 3},
				"JLv.10 宗师冠冕：永久 基础 MP +8、HP +6、DEF +2", {"mp": 8, "hp": 6, "def": 2},
				["icu_barrier_care", "icu_miracle_pulse", "icu_full_stabilize"],
				["icu_shield_care", "icu_vital_pulse"],
				2, "paramedic", []
			)
		"medic_rehab":
			return _make(
				"medic_rehab", "运动康复理疗师", "进阶赋能 · 战斗辅助",
				"急诊护士进阶 B：治疗附带高额攻速 Buff，同时精通穿甲穴位点穴的武医流。",
				"常年服务职业运动员的王牌康复理疗师。熟稔人体发力链条，既能一针激活同伴巅峰状态，也能反手以精准点穴瞬间瓦解对手攻势。",
				Color(0.92, 0.42, 0.58),
				false, "", JobData.WeaponCategory.TACTICAL, 5, 1, 2,
				5, 13, 4, 2, 4, 5, "skl",
				{"hp": 15, "mp": 25, "atk": 20, "def": 10, "spd": 20, "skl": 25},
				"JLv.5 进阶精通：永久 基础 SKL +2、SPD +2", {"skl": 2, "spd": 2},
				"JLv.10 宗师冠冕：永久 基础 ATK +3、SPD +3、SKL +3", {"atk": 3, "spd": 3, "skl": 3},
				["rehab_adrenaline_shot", "rehab_pressure_point", "rehab_peak_recovery"],
				["rehab_kinetic_boost", "rehab_vital_strike"],
				2, "paramedic", []
			)

		# --- netrunner -> net_whitehat / net_ai_ops ---
		"net_whitehat":
			return _make(
				"net_whitehat", "白帽安全架构师", "进阶穿透 · 全域封锁",
				"全栈程序员进阶 A：极高防御穿透与大范围削弱瘫痪的数码破防专家。",
				"顶尖信息安全大会的常客架构师。能瞬间找出任何体系的零日破绽，无视掩体与护甲打出高频穿透压制，并大范围削弱对手战力。",
				Color(0.42, 0.30, 0.80),
				false, "", JobData.WeaponCategory.TACTICAL, 4, 1, 3,
				4, 17, 4, 2, 4, 6, "skl",
				{"hp": 5, "mp": 30, "atk": 20, "def": 10, "spd": 20, "skl": 30},
				"JLv.5 进阶精通：永久 基础 MP +4、SKL +2", {"mp": 4, "skl": 2},
				"JLv.10 宗师冠冕：永久 基础 MP +8、ATK +3、SKL +3", {"mp": 8, "atk": 3, "skl": 3},
				["whitehat_zero_day", "whitehat_lockdown_net", "whitehat_root_purge"],
				["whitehat_backdoor", "whitehat_zero_trust"],
				2, "netrunner", []
			)
		"net_ai_ops":
			return _make(
				"net_ai_ops", "AI 自动化工程师", "进阶供能 · 蓝量引擎",
				"全栈程序员进阶 B：全队无限回蓝与减耗超频中枢，让队友技能放个痛快。",
				"把一切流程全部自动化提效的天才算法工程师。在战场上充当整支队伍的超级充电站与超频矩阵，彻底打破高消耗大招的 MP 瓶颈。",
				Color(0.56, 0.40, 0.90),
				false, "", JobData.WeaponCategory.TACTICAL, 5, 1, 2,
				3, 20, 3, 1, 5, 6, "mp",
				{"hp": 5, "mp": 40, "atk": 10, "def": 5, "spd": 25, "skl": 25},
				"JLv.5 进阶精通：永久 基础 MP +6、SPD +1", {"mp": 6, "spd": 1},
				"JLv.10 宗师冠冕：永久 基础 MP +10、SPD +3", {"mp": 10, "spd": 3},
				["aiops_auto_pipeline", "aiops_hyper_thread", "aiops_neural_matrix"],
				["aiops_mp_reactor", "aiops_script_turbo"],
				2, "netrunner", []
			)

		# --- demolitionist -> demo_pyro / demo_strobe ---
		"demo_pyro":
			return _make(
				"demo_pyro", "烟火艺术大师", "进阶群爆 · 满屏烟花",
				"舞台特效师进阶 A：半径 2 格超大范围烟花轰炸，无视掩体的终极清屏主炮。",
				"执掌海滨夏日祭压轴焰火的传奇烟火师。独创的超广域礼花配比可轻松覆盖整片敌阵，用绚烂震撼的烟花浪潮一举终结群战。",
				Color(0.92, 0.44, 0.14),
				false, "", JobData.WeaponCategory.RANGED, 4, 1, 3,
				7, 11, 7, 2, 1, 3, "atk",
				{"hp": 20, "mp": 20, "atk": 35, "def": 10, "spd": 5, "skl": 15},
				"JLv.5 进阶精通：永久 基础 ATK +3、HP +2", {"atk": 3, "hp": 2},
				"JLv.10 宗师冠冕：永久 基础 ATK +5、HP +5", {"atk": 5, "hp": 5},
				["pyro_grand_finale", "pyro_ember_cascade", "pyro_sky_flower"],
				["pyro_supernova", "pyro_ignite_amp"],
				2, "demolitionist", []
			)
		"demo_strobe":
			return _make(
				"demo_strobe", "声光电控场总监", "进阶控场 · 强光震慑",
				"舞台特效师进阶 B：以强光频闪与超低音全面降攻降速破甲的全能控场师。",
				"把整座街区当作巨型演播厅的舞美总监。精准编排的声光电阵列既能令大片对手眼花缭乱、攻势尽失，也能瞬间聚光锁死目标弱点。",
				Color(0.86, 0.56, 0.14),
				false, "", JobData.WeaponCategory.RANGED, 5, 1, 3,
				6, 13, 5, 2, 3, 5, "skl",
				{"hp": 15, "mp": 25, "atk": 20, "def": 15, "spd": 15, "skl": 25},
				"JLv.5 进阶精通：永久 基础 SKL +2、MP +3", {"skl": 2, "mp": 3},
				"JLv.10 宗师冠冕：永久 基础 ATK +3、SKL +4、MP +4", {"atk": 3, "skl": 4, "mp": 4},
				["strobe_blinding_arc", "strobe_bass_drop", "strobe_spotlight_trap"],
				["strobe_dazzle_veil", "strobe_stage_control"],
				2, "demolitionist", []
			)

		# --- street_brawler -> brawler_champion / brawler_mma ---
		"brawler_champion":
			return _make(
				"brawler_champion", "职业拳王", "进阶爆发 · 金腰带重拳",
				"拳击健身教练进阶 A：最高近战基础攻击与残血狂暴爆发，拳拳到肉的 KO 王者。",
				"身披金腰带的不败职业拳王。拥有令人生畏的巅峰重拳与钢铁意志，血线越危急爆发力越恐怖，一记重勾拳足以逆转乾坤。",
				Color(0.86, 0.20, 0.28),
				false, "", JobData.WeaponCategory.MELEE, 5, 1, 1,
				10, 6, 8, 3, 4, 2, "atk",
				{"hp": 30, "mp": 5, "atk": 35, "def": 15, "spd": 20, "skl": 10},
				"JLv.5 进阶精通：永久 基础 ATK +3、HP +3", {"atk": 3, "hp": 3},
				"JLv.10 宗师冠冕：永久 基础 ATK +5、HP +7", {"atk": 5, "hp": 7},
				["champ_knockout_hook", "champ_title_rush", "champ_undying_roar"],
				["champ_knockout_will", "champ_iron_chin"],
				2, "street_brawler", []
			)
		"brawler_mma":
			return _make(
				"brawler_mma", "综合格斗教头", "进阶缠斗 · 吸血反击",
				"拳击健身教练进阶 B：高额吸血续航、穿甲擒拿与致命反击的全能近战大师。",
				"精通摔打擒拿全技术的综合格斗馆总教头。凭借凌厉的肘膝连击与源源不断的体能吸血，在乱军之中越战越猛、久战不衰。",
				Color(0.78, 0.26, 0.36),
				false, "", JobData.WeaponCategory.MELEE, 5, 1, 1,
				9, 7, 6, 4, 5, 3, "spd",
				{"hp": 25, "mp": 10, "atk": 25, "def": 20, "spd": 25, "skl": 15},
				"JLv.5 进阶精通：永久 基础 ATK +2、SPD +2", {"atk": 2, "spd": 2},
				"JLv.10 宗师冠冕：永久 基础 ATK +4、DEF +3、SPD +3", {"atk": 4, "def": 3, "spd": 3},
				["mma_clinch_suplex", "mma_counter_elbow", "mma_submission_lock"],
				["mma_grappler_grip", "mma_blood_tempo"],
				2, "street_brawler", []
			)

		# --- fixer -> fixer_roaster / fixer_negotiator ---
		"fixer_roaster":
			return _make(
				"fixer_roaster", "精品烘焙大师", "进阶鼓舞 · 全队续航",
				"咖啡馆主理人进阶 A：集回血、回蓝、加盾、三围鼓舞于一体的全能暖心核心。",
				"荣获国际精品咖啡烘焙金奖的明星主理人。每一杯现磨手冲都能为同伴注入充沛体力与高昂士气，是长线迷宫连战中最受欢迎的团队灵魂。",
				Color(0.78, 0.50, 0.14),
				false, "", JobData.WeaponCategory.TACTICAL, 5, 1, 2,
				5, 16, 3, 2, 5, 6, "mp",
				{"hp": 15, "mp": 35, "atk": 10, "def": 10, "spd": 25, "skl": 25},
				"JLv.5 进阶精通：永久 基础 MP +5、SPD +1", {"mp": 5, "spd": 1},
				"JLv.10 宗师冠冕：永久 基础 MP +8、SPD +3、SKL +3", {"mp": 8, "spd": 3, "skl": 3},
				["roaster_single_origin", "roaster_aroma_wave", "roaster_grand_blend"],
				["roaster_warmth_aura", "roaster_barista_zen"],
				2, "fixer", []
			)
		"fixer_negotiator":
			return _make(
				"fixer_negotiator", "商圈谈判专家", "进阶巧匠 · 闪避创收",
				"咖啡馆主理人进阶 B：超高回避控场，并能为全队带来巨额战后经费与 BP 加成！",
				"游走于各大商圈的金牌谈判代表。谈笑间就能瓦解对手斗志并潇洒闪避反击，更擅长把每次街区委托谈出远超常规的丰厚回报。",
				Color(0.72, 0.54, 0.18),
				false, "", JobData.WeaponCategory.TACTICAL, 5, 1, 3,
				4, 14, 4, 1, 6, 6, "spd",
				{"hp": 10, "mp": 25, "atk": 15, "def": 5, "spd": 30, "skl": 25},
				"JLv.5 进阶精通：永久 基础 SPD +2、SKL +2", {"spd": 2, "skl": 2},
				"JLv.10 宗师冠冕：永久 基础 SPD +4、SKL +4", {"spd": 4, "skl": 4},
				["neg_silver_tongue", "neg_hostile_takeover", "neg_vip_dividend"],
				["neg_golden_deal", "neg_untouchable"],
				2, "fixer", []
			)

		# --- drone_pilot -> drone_racer / drone_surveyor ---
		"drone_racer":
			return _make(
				"drone_racer", "竞速穿越机飞手", "进阶空袭 · 极速俯冲",
				"无人机摄影师进阶 A：高机动、高暴击的 FPV 竞速连击流，无视掩体闪电突袭。",
				"在城市楼宇间以百公里时速穿行的穿越机冠军飞手。操控改装竞速机发动密集三连俯冲，让任何躲在掩体后的敌人无处藏身。",
				Color(0.16, 0.54, 0.88),
				false, "", JobData.WeaponCategory.RANGED, 5, 2, 4,
				4, 11, 5, 1, 6, 6, "spd",
				{"hp": 10, "mp": 15, "atk": 25, "def": 5, "spd": 30, "skl": 25},
				"JLv.5 进阶精通：永久 基础 SPD +2、ATK +2", {"spd": 2, "atk": 2},
				"JLv.10 宗师冠冕：永久 基础 SPD +4、ATK +4", {"spd": 4, "atk": 4},
				["racer_fpv_blitz", "racer_dive_bomb", "racer_afterburner"],
				["racer_turbo_frame", "racer_dive_precision"],
				2, "drone_pilot", []
			)
		"drone_surveyor":
			return _make(
				"drone_surveyor", "测绘巡检专家", "进阶支援 · 全域空投",
				"无人机摄影师进阶 B：超远距离全域雷达扫描破甲，兼具全队空投补给续航。",
				"掌控高精度激光测绘机群的空中支援专家。既能从 5 格高空全域标定敌方防御死角，又能随时投送全队急救与护盾补给包。",
				Color(0.22, 0.62, 0.76),
				false, "", JobData.WeaponCategory.RANGED, 4, 2, 4,
				4, 15, 4, 2, 3, 8, "skl",
				{"hp": 10, "mp": 30, "atk": 15, "def": 10, "spd": 15, "skl": 35},
				"JLv.5 进阶精通：永久 基础 SKL +2、MP +4", {"skl": 2, "mp": 4},
				"JLv.10 宗师冠冕：永久 基础 SKL +5、MP +6", {"skl": 5, "mp": 6},
				["surveyor_lidar_sweep", "surveyor_supply_drop", "surveyor_orbital_lock"],
				["surveyor_high_ground", "surveyor_air_supply"],
				2, "drone_pilot", []
			)

		# --- parkour_coach -> parkour_stunt / parkour_courier ---
		"parkour_stunt":
			return _make(
				"parkour_stunt", "极限特技替身", "进阶刺客 · 凌空绝杀",
				"街头跑酷教练进阶 A：6 格翻越突进、高闪避反击与华丽凌空暴击连段。",
				"动作大片御用的王牌特技演员。身手矫健得仿佛不受重力束缚，能在弹雨与围攻中凭惊人闪避反手制敌，残血时更是愈战愈勇。",
				Color(0.14, 0.66, 0.48),
				false, "", JobData.WeaponCategory.MELEE, 6, 1, 1,
				6, 8, 6, 2, 7, 5, "atk",
				{"hp": 15, "mp": 10, "atk": 30, "def": 10, "spd": 30, "skl": 20},
				"JLv.5 进阶精通：永久 基础 ATK +2、SPD +2", {"atk": 2, "spd": 2},
				"JLv.10 宗师冠冕：永久 基础 ATK +4、SPD +5", {"atk": 4, "spd": 5},
				["stunt_wall_rebound", "stunt_daredevil_drop", "stunt_wire_counter"],
				["stunt_adrenaline_dodge", "stunt_clutch_acrobat"],
				2, "parkour_coach", []
			)
		"parkour_courier":
			return _make(
				"parkour_courier", "城市疾行信使", "进阶疾援 · 7格闪送",
				"街头跑酷教练进阶 B：全游戏唯一 7 格逆天机动，擅长全队提速与战地闪送复苏！",
				"号称晴空城区十分钟必达的传奇疾行信使。以惊人的 7 格全场机动穿梭于每个角落，第一时间送达救命急救包并带动全队极速冲锋。",
				Color(0.20, 0.72, 0.56),
				false, "", JobData.WeaponCategory.MELEE, 7, 1, 1,
				5, 12, 4, 2, 8, 5, "spd",
				{"hp": 15, "mp": 25, "atk": 15, "def": 10, "spd": 40, "skl": 20},
				"JLv.5 进阶精通：永久 基础 SPD +3、MP +3", {"spd": 3, "mp": 3},
				"JLv.10 宗师冠冕：永久 基础 SPD +6、MP +6", {"spd": 6, "mp": 6},
				["courier_express_relay", "courier_med_drop", "courier_sonic_sprint"],
				["courier_express_pace", "courier_field_kit"],
				2, "parkour_coach", []
			)
	return null


static func get_weapon_family_for_job(job_key: String) -> String:
	var jd: JobData = get_job(job_key)
	if jd != null:
		return jd.get_weapon_family()
	return job_key


static func get_job_weapon_style(job_key: String) -> String:
	var fam: String = get_weapon_family_for_job(job_key)
	match fam:
		"riot_guard":
			return "防暴棍盾"
		"street_blade":
			return "剑道竹剑"
		"tactical_sniper":
			return "竞技长弓"
		"paramedic":
			return "急诊医疗具"
		"netrunner":
			return "移动开发终端"
		"demolitionist":
			return "舞台声光筒"
		"street_brawler":
			return "拳击格斗套"
		"fixer":
			return "手冲咖啡器"
		"drone_pilot":
			return "航拍操控台"
		"parkour_coach":
			return "跑酷飞爪护具"
	return "职业专属器材"


static func get_character_profile(unit_id: String) -> Dictionary:
	match unit_id:
		"kyle_vanguard":
			return {
				"codename": "NO.01",
				"gender": ItemData.GenderReq.MALE,
				"title": "热心靠谱的街区大哥",
				"trait_name": "可靠肩膀",
				"trait_desc": "体格厚实、性格沉稳；即使转职任何通用都市职业，依然自带更高的体力与防御修正，站在前排格外安心。",
				"bio": "从小在这片城区长大的热心青年，如今负责街区治安与互助会大小事务。无论遇上什么突发麻烦，总是第一时间挡在大家身前。",
				"accent_color": Color(0.20, 0.56, 0.90),
				"base_growth_rates": {"hp": 90, "mp": 45, "atk": 65, "def": 85, "spd": 45, "skl": 55},
			}
		"linche_striker":
			return {
				"codename": "NO.02",
				"gender": ItemData.GenderReq.MALE,
				"title": "活力满满的剑道少年",
				"trait_name": "天生节奏感",
				"trait_desc": "反应极快、行动利落；即使转职通用职业，也会展现更亮眼的速度、暴击与闪避成长，打法灵动爽快。",
				"bio": "在商店街与剑道馆之间来回奔波的阳光少年，有点爱逞强但重情重义。习惯用轻快步法先发制人，一口气带起全场节奏。",
				"accent_color": Color(0.16, 0.64, 0.86),
				"base_growth_rates": {"hp": 60, "mp": 55, "atk": 75, "def": 45, "spd": 90, "skl": 80},
			}
		"suwan_sniper":
			return {
				"codename": "NO.03",
				"gender": ItemData.GenderReq.FEMALE,
				"title": "温柔理性的知性前辈",
				"trait_name": "细腻洞察",
				"trait_desc": "观察入微、心思缜密；转职通用职业时显著增强精力容量、命中率与技巧系数，无论护理还是策划都游刃有余。",
				"bio": "戴着细框眼镜的射箭馆人气教练，平日里总是一副微笑从容的模样。擅长在喝完半杯拿铁的工夫就看穿全场局势。",
				"accent_color": Color(0.16, 0.68, 0.50),
				"base_growth_rates": {"hp": 50, "mp": 85, "atk": 70, "def": 40, "spd": 65, "skl": 95},
			}
	return {
		"codename": "MEMBER",
		"gender": ItemData.GenderReq.MALE,
		"title": "商店街伙伴",
		"trait_name": "都市历练",
		"trait_desc": "均衡实用的现代都市生活素养。",
		"bio": "活跃在晴空城区的互助会伙伴。",
		"accent_color": Color(0.24, 0.58, 0.88),
		"base_growth_rates": {"hp": 65, "mp": 60, "atk": 65, "def": 60, "spd": 65, "skl": 65},
	}


static func get_character_job_affinity(unit_id: String, job_key: String) -> Dictionary:
	var jd: JobData = get_job(job_key)
	if jd != null and jd.is_exclusive:
		return {
			"variant_title": "进阶专属路线" if jd.is_promoted() else "本命专长",
			"flavor_desc": "沿着个人招牌履历进一步觉醒的王牌高阶形态，与角色天赋百分百契合。" if jd.is_promoted() else "最贴合个人成长经历的招牌职业，发挥出百分百默契。",
			"stat_bonus": {"hp": 0, "mp": 0, "atk": 0, "def": 0, "spd": 0, "skl": 0, "hit": 0, "crit": 0, "avo": 0},
			"growth_bonus": {"hp": 0, "mp": 0, "atk": 0, "def": 0, "spd": 0, "skl": 0},
		}

	# Promoted universal subclasses inherit and slightly amplify their base job's character affinity!
	var base_key: String = jd.parent_job_key if (jd != null and jd.parent_job_key != "") else job_key
	var is_t2: bool = (jd != null and jd.is_promoted())
	var base_aff: Dictionary = _get_base_generic_affinity(unit_id, base_key)
	if not is_t2:
		return base_aff

	var sb: Dictionary = (base_aff.get("stat_bonus", {}) as Dictionary).duplicate()
	var gb: Dictionary = (base_aff.get("growth_bonus", {}) as Dictionary).duplicate()
	# Tier-2 promoted affinity amplification (+1 to positive core stats, +5% to positive combat rates)
	for k in ["hp", "mp", "atk", "def", "spd", "skl"]:
		if int(sb.get(k, 0)) > 0:
			sb[k] = int(sb[k]) + 1
	for k in ["hit", "crit", "avo"]:
		if int(sb.get(k, 0)) > 0:
			sb[k] = int(sb[k]) + 4
	return {
		"variant_title": "进阶·" + str(base_aff.get("variant_title", "专精")),
		"flavor_desc": str(base_aff.get("flavor_desc", "")) + "（进阶后角色特化修正进一步增强！）",
		"stat_bonus": sb,
		"growth_bonus": gb,
	}


static func _get_base_generic_affinity(unit_id: String, job_key: String) -> Dictionary:
	match unit_id:
		"kyle_vanguard":
			match job_key:
				"paramedic":
					return {"variant_title": "骨科男护", "flavor_desc": "凯尔身板结实、气场沉稳：顶在前排替队友包扎也不怕被集火击倒。", "stat_bonus": {"hp": 4, "mp": 0, "atk": 0, "def": 2, "spd": 0, "skl": 0, "hit": 0, "crit": 0, "avo": 0}, "growth_bonus": {"hp": 10, "def": 10}}
				"netrunner":
					return {"variant_title": "机房运维老哥", "flavor_desc": "稳如磐石的后端与硬件担当：比常规程序员更耐打，扛压能力满分。", "stat_bonus": {"hp": 3, "mp": 2, "atk": 0, "def": 2, "spd": 0, "skl": 0, "hit": 0, "crit": 0, "avo": 0}, "growth_bonus": {"hp": 10, "def": 10}}
				"demolitionist":
					return {"variant_title": "重型搭台技师", "flavor_desc": "单手扛起大功率音响架的硬汉：血厚防高，稳步推进控场极强。", "stat_bonus": {"hp": 4, "mp": 0, "atk": 1, "def": 2, "spd": 0, "skl": 0, "hit": 0, "crit": 0, "avo": 0}, "growth_bonus": {"hp": 10, "def": 15}}
				"street_brawler":
					return {"variant_title": "重量级力量教练", "flavor_desc": "常年力量训练打出的铁壁身板：高 HP 与 DEF 令缠斗换血稳占上风。", "stat_bonus": {"hp": 5, "mp": 0, "atk": 1, "def": 2, "spd": 0, "skl": 0, "hit": 0, "crit": 0, "avo": 0}, "growth_bonus": {"hp": 15, "def": 10}}
				"fixer":
					return {"variant_title": "暖男值班店长", "flavor_desc": "自带安全感的人气大块头店长：既能前排镇场，又能随时递上热饮鼓舞全队。", "stat_bonus": {"hp": 4, "mp": 1, "atk": 1, "def": 2, "spd": 0, "skl": 0, "hit": 5, "crit": 0, "avo": 0}, "growth_bonus": {"hp": 10, "def": 10}}
				"drone_pilot":
					return {"variant_title": "巡防无人机主管", "flavor_desc": "结合安保经验的稳重飞手：高 HP 与 DEF 令前线遥控站桩极其稳固。", "stat_bonus": {"hp": 4, "mp": 1, "atk": 0, "def": 2, "spd": 0, "skl": 1, "hit": 6, "crit": 0, "avo": 0}, "growth_bonus": {"hp": 10, "def": 10}}
				"parkour_coach":
					return {"variant_title": "铁人障碍教练", "flavor_desc": "力量型越障达人：高速切入的同时保有前排级身板。", "stat_bonus": {"hp": 5, "mp": 0, "atk": 1, "def": 2, "spd": 1, "skl": 0, "hit": 0, "crit": 0, "avo": 5}, "growth_bonus": {"hp": 15, "def": 10}}

		"linche_striker":
			match job_key:
				"paramedic":
					return {"variant_title": "急诊飞毛腿护士", "flavor_desc": "林澈凭轻快步法穿梭全场照护：回避+10%，救人拉扯极其灵活。", "stat_bonus": {"hp": 0, "mp": 0, "atk": 1, "def": 0, "spd": 2, "skl": 1, "hit": 0, "crit": 5, "avo": 10}, "growth_bonus": {"spd": 15, "skl": 5}}
				"netrunner":
					return {"variant_title": "极速前端极客", "flavor_desc": "手速飞快的敏捷开发路线：高 SPD 易触发连击，暴击与闪避兼备。", "stat_bonus": {"hp": 0, "mp": 1, "atk": 1, "def": 0, "spd": 2, "skl": 1, "hit": 0, "crit": 10, "avo": 8}, "growth_bonus": {"spd": 15, "atk": 5}}
				"demolitionist":
					return {"variant_title": "巡演灯光烟火师", "flavor_desc": "卡点精准的演出气氛组：高 SPD 与暴击率让压轴礼花更具爆发力。", "stat_bonus": {"hp": 0, "mp": 0, "atk": 1, "def": 0, "spd": 2, "skl": 1, "hit": 0, "crit": 10, "avo": 5}, "growth_bonus": {"spd": 15, "atk": 10}}
				"street_brawler":
					return {"variant_title": "轻量级散打陪练", "flavor_desc": "步法飘逸、出拳如风：高 SPD 轻松打出二连追击，暴击+12%收割极快。", "stat_bonus": {"hp": 0, "mp": 0, "atk": 2, "def": 0, "spd": 2, "skl": 1, "hit": 0, "crit": 12, "avo": 8}, "growth_bonus": {"spd": 15, "atk": 10}}
				"fixer":
					return {"variant_title": "人气拉花咖啡师", "flavor_desc": "最受回头客欢迎的元气店员：回避+12%、高 SPD，边周旋边带节奏。", "stat_bonus": {"hp": 0, "mp": 1, "atk": 1, "def": 0, "spd": 2, "skl": 1, "hit": 5, "crit": 8, "avo": 12}, "growth_bonus": {"spd": 15, "skl": 10}}
				"drone_pilot":
					return {"variant_title": "花式特技飞手", "flavor_desc": "动态视力出众的竞速少年：高 SPD 与暴击+12%让俯冲攻击凌厉非常。", "stat_bonus": {"hp": 0, "mp": 0, "atk": 1, "def": 0, "spd": 2, "skl": 2, "hit": 5, "crit": 12, "avo": 8}, "growth_bonus": {"spd": 15, "skl": 10}}
				"parkour_coach":
					return {"variant_title": "屋顶疾风少年", "flavor_desc": "与林澈天生绝配的极速流派：SPD+3、暴击+12%、回避+12%！", "stat_bonus": {"hp": 0, "mp": 0, "atk": 1, "def": 0, "spd": 3, "skl": 1, "hit": 0, "crit": 12, "avo": 12}, "growth_bonus": {"spd": 20, "atk": 10}}

		"suwan_sniper":
			match job_key:
				"paramedic":
					return {"variant_title": "温柔特护护士长", "flavor_desc": "苏晚的高技巧直接放大治疗公式收益，并额外获得 +4 MP 持久续航！", "stat_bonus": {"hp": 0, "mp": 4, "atk": 0, "def": 0, "spd": 0, "skl": 3, "hit": 10, "crit": 0, "avo": 0}, "growth_bonus": {"mp": 15, "skl": 15}}
				"netrunner":
					return {"variant_title": "算法研究员", "flavor_desc": "最契合苏晚的脑力型通用路线：超高精力池与技巧带来稳定高命中干扰。", "stat_bonus": {"hp": 0, "mp": 4, "atk": 1, "def": 0, "spd": 0, "skl": 3, "hit": 12, "crit": 8, "avo": 0}, "growth_bonus": {"mp": 15, "skl": 15}}
				"demolitionist":
					return {"variant_title": "首席舞美总监", "flavor_desc": "分毫不差的舞台声光调度：命中+12%、暴击+10% 且精力更充沛。", "stat_bonus": {"hp": 0, "mp": 3, "atk": 1, "def": 0, "spd": 0, "skl": 2, "hit": 12, "crit": 10, "avo": 0}, "growth_bonus": {"mp": 10, "skl": 15}}
				"street_brawler":
					return {"variant_title": "防身术精修教官", "flavor_desc": "以巧破力的关节制敌路线：超高命中与暴击+15%弥补身板，专克破绽。", "stat_bonus": {"hp": 0, "mp": 2, "atk": 1, "def": 0, "spd": 1, "skl": 3, "hit": 12, "crit": 15, "avo": 0}, "growth_bonus": {"skl": 15, "atk": 10}}
				"fixer":
					return {"variant_title": "精品手冲主理人", "flavor_desc": "全队精力引擎与优雅策士：额外 +4 MP 与高 SKL 保证高频款待与鼓舞。", "stat_bonus": {"hp": 0, "mp": 4, "atk": 0, "def": 0, "spd": 1, "skl": 3, "hit": 10, "crit": 5, "avo": 0}, "growth_bonus": {"mp": 15, "skl": 15}}
				"drone_pilot":
					return {"variant_title": "航拍构图导师", "flavor_desc": "空间感满分的苏晚执掌航拍机：命中+14%、暴击+10%、额外 +3 MP！", "stat_bonus": {"hp": 0, "mp": 3, "atk": 1, "def": 0, "spd": 0, "skl": 3, "hit": 14, "crit": 10, "avo": 0}, "growth_bonus": {"mp": 15, "skl": 20}}
				"parkour_coach":
					return {"variant_title": "城市定向领航员", "flavor_desc": "以最优路线精准切入：高 SKL 与命中+12%、暴击+12%兼顾灵活支援。", "stat_bonus": {"hp": 0, "mp": 3, "atk": 0, "def": 0, "spd": 1, "skl": 3, "hit": 12, "crit": 12, "avo": 6}, "growth_bonus": {"mp": 10, "skl": 15}}

	return {
		"variant_title": "标准风格",
		"flavor_desc": "均衡实用的都市通用配置。",
		"stat_bonus": {"hp": 0, "mp": 0, "atk": 0, "def": 0, "spd": 0, "skl": 0, "hit": 0, "crit": 0, "avo": 0},
		"growth_bonus": {"hp": 0, "mp": 0, "atk": 0, "def": 0, "spd": 0, "skl": 0},
	}


static func get_promotion_check(unit: UnitData, job_key: String, dp_discount_pct: int = 0) -> Dictionary:
	var jd: JobData = get_job(job_key)
	if jd == null or unit == null:
		return {"ok": false, "reason": "无效职业", "dp_cost": 0, "already_unlocked": false}
	if not can_unit_use_job(unit.id, job_key):
		return {"ok": false, "reason": "其他同伴专属职业", "dp_cost": 0, "already_unlocked": false}
	if not jd.is_promoted():
		return {"ok": true, "reason": "", "dp_cost": 0, "already_unlocked": true}
	if unit.visited_jobs.has(job_key):
		return {"ok": true, "reason": "", "dp_cost": 0, "already_unlocked": true}

	var parent_jd: JobData = get_job(jd.parent_job_key)
	var parent_name: String = parent_jd.display_name if parent_jd != null else jd.parent_job_key
	var cur_pjlv: int = unit.get_job_level(jd.parent_job_key)
	var eff_dp: int = int(round(float(jd.unlock_dp_cost) * (1.0 - float(dp_discount_pct) / 100.0)))

	var reasons: PackedStringArray = []
	if cur_pjlv < jd.unlock_req_parent_jlv:
		reasons.append("需【%s】JLv.%d (当前 %d)" % [parent_name, jd.unlock_req_parent_jlv, cur_pjlv])
	if unit.level < jd.unlock_req_unit_lv:
		reasons.append("需角色 Lv.%d (当前 %d)" % [jd.unlock_req_unit_lv, unit.level])
	if unit.dp < eff_dp:
		reasons.append("需考核认证 %d DP (当前 %d)" % [eff_dp, unit.dp])

	return {
		"ok": reasons.is_empty(),
		"reason": " · ".join(reasons),
		"dp_cost": eff_dp,
		"parent_jlv_met": cur_pjlv >= jd.unlock_req_parent_jlv,
		"unit_lv_met": unit.level >= jd.unlock_req_unit_lv,
		"dp_met": unit.dp >= eff_dp,
		"already_unlocked": false,
	}


static func get_roadmap_nodes(job_key: String) -> Array[Dictionary]:
	var jd: JobData = get_job(job_key)
	if jd == null:
		return []
	var job_skills: Array[SkillData] = SkillCatalog.get_skills_for_job(job_key)
	var job_masteries: Array[MasteryData] = MasteryCatalog.get_masteries_for_job(job_key)
	var stage_names: Array[String] = [
		"初入职场", "渐入佳境", "职场骨干", "独当一面", "★ 进阶分叉" if not jd.is_promoted() else "★ 中阶突破",
		"资深专家", "核心王牌", "秘传境界", "登峰造极", "👑 宗师冠冕"
	]
	var nodes: Array[Dictionary] = []
	for jlv in range(1, jd.max_job_level + 1):
		var lv_skills: Array[SkillData] = []
		for sk in job_skills:
			if sk.unlock_job_lv == jlv:
				lv_skills.append(sk)
		var lv_masteries: Array[MasteryData] = []
		for m in job_masteries:
			if m.unlock_job_lv == jlv:
				lv_masteries.append(m)
		var milestone_desc: String = ""
		if jlv == 5:
			milestone_desc = jd.jlv5_bonus_desc
		elif jlv == jd.max_job_level:
			milestone_desc = jd.master_bonus_desc
		nodes.append({
			"jlv": jlv,
			"stage_name": stage_names[jlv - 1],
			"skills": lv_skills,
			"masteries": lv_masteries,
			"milestone_desc": milestone_desc,
			"master_bonus_desc": jd.master_bonus_desc if jlv == jd.max_job_level else "",
			"unlocks_branches": jd.branch_job_keys if (jlv == JobData.PROMOTION_PARENT_JLV and not jd.is_promoted()) else [],
		})
	return nodes


static func can_unit_use_job(unit_id: String, job_key: String) -> bool:
	var j: JobData = get_job(job_key)
	if j == null:
		return false
	if j.is_exclusive:
		return j.exclusive_unit_id == unit_id
	return true


static func get_available_base_jobs_for_unit(unit_id: String) -> Array[JobData]:
	var list: Array[JobData] = []
	for key in BASE_JOB_ORDER:
		if can_unit_use_job(unit_id, key):
			var j: JobData = get_job(key)
			if j != null:
				list.append(j)
	return list


static func get_available_jobs_for_unit(unit_id: String) -> Array[JobData]:
	var list: Array[JobData] = []
	for key in JOB_ORDER:
		if can_unit_use_job(unit_id, key):
			var j: JobData = get_job(key)
			if j != null:
				list.append(j)
	return list


static func get_all_base_jobs() -> Array[JobData]:
	var list: Array[JobData] = []
	for key in BASE_JOB_ORDER:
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
