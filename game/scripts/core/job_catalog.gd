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

const STAT_KEYS: Array[String] = ["hp", "mp", "atk", "def", "spd", "skl"]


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
	p_master_desc: String,
	p_master_stats: Dictionary,
	p_skills: Array[String],
	p_masteries: Array[String]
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
	j.master_bonus_desc = p_master_desc
	j.master_bonus_stats = p_master_stats
	j.skill_ids = p_skills
	j.mastery_ids = p_masteries
	return j


static func get_job(job_key: String) -> JobData:
	match job_key:
		"riot_guard":
			return _make(
				"riot_guard", "社区安保队长", "稳健前排 · 秩序守护",
				"凯尔专属：稳重可靠的社区巡防前排，擅长架势压制与防线掩护。",
				"深得街坊信赖的商业街巡防队长，精通应急秩序维护与贴身护卫。擅长抢占前排有利位置稳住局面，凭扎实身板与【反手擒拿】替队友挡下正面冲击。",
				Color(0.20, 0.56, 0.90),
				true, "kyle_vanguard", JobData.WeaponCategory.MELEE, 4, 1, 1,
				6, 2, 1, 4, 0, 0, "def",
				{"hp": 15, "mp": 0, "atk": 5, "def": 25, "spd": -5, "skl": 5},
				"JLv.4 职业心得：永久 基础 HP +3、DEF +2",
				{"hp": 3, "def": 2},
				["shield_bash", "aegis_wall", "shock_ram"],
				["iron_guard", "riot_counter"]
			)
		"street_blade":
			return _make(
				"street_blade", "剑道社主将", "迅捷连击 · 乘胜追击",
				"林澈专属：步法轻快的道场王牌，擅长连打收尾与击倒再动。",
				"在市级剑道大会屡获佳绩的明星主将，凭借 5 格敏捷步法与迅猛连击掌控节奏。核心特质【乘胜追击】可在击倒对手后立刻再动一次，瞬间打穿阵型。",
				Color(0.16, 0.64, 0.86),
				true, "linche_striker", JobData.WeaponCategory.MELEE, 5, 1, 1,
				1, 4, 2, 0, 3, 2, "spd",
				{"hp": 0, "mp": 5, "atk": 15, "def": 0, "spd": 25, "skl": 15},
				"JLv.4 职业心得：永久 基础 SPD +2、ATK +1",
				{"spd": 2, "atk": 1},
				["twin_slash", "shadow_lunge", "blade_tempest"],
				["momentum", "ambush_strike"]
			)
		"tactical_sniper":
			return _make(
				"tactical_sniper", "射箭馆教练", "远程点射 · 破绽锁定",
				"苏晚专属：2-3格精准远射，擅长看破弱点与安全距离压制。",
				"城东综合运动中心的人气射箭教练，专注力与空间感出类拔萃。能在对手反击距离外精准命中要害，并用【视线锁定】替同伴打开突破口。",
				Color(0.16, 0.68, 0.50),
				true, "suwan_sniper", JobData.WeaponCategory.RANGED, 4, 2, 3,
				0, 5, 2, 0, 1, 4, "skl",
				{"hp": -5, "mp": 10, "atk": 15, "def": 0, "spd": 10, "skl": 25},
				"JLv.4 职业心得：永久 基础 SKL +2、MP +3",
				{"skl": 2, "mp": 3},
				["piercing_shot", "weakpoint_mark", "rail_snipe"],
				["deadeye", "calm_breath"]
			)
		"paramedic":
			return _make(
				"paramedic", "急诊护士", "温柔照护 · 团队续航",
				"通用职业：队伍贴心续航核心，擅长包扎治疗、群体理疗与应急复苏。",
				"市民医院急诊科出身的白衣天使，面对连番奔波与突发状况总能临危不乱。无论是日常清创包扎还是关键时刻的 AED 应急复苏，都是小队最安心的后盾。",
				Color(0.90, 0.36, 0.52),
				false, "", JobData.WeaponCategory.TACTICAL, 4, 1, 2,
				3, 10, 0, 1, 1, 3, "mp",
				{"hp": 10, "mp": 25, "atk": 0, "def": 10, "spd": 5, "skl": 15},
				"JLv.4 职业心得：永久 基础 MP +4、HP +2",
				{"mp": 4, "hp": 2},
				["first_aid", "group_triage", "defibrillator"],
				["medical_focus", "triage_step"]
			)
		"netrunner":
			return _make(
				"netrunner", "全栈程序员", "信息干扰 · 效率提速",
				"通用职业：1-3格数码干扰与破防，擅长团队效率提速与精力循环。",
				"随身携带轻薄笔记本与全套转接头的都市程序员。擅长利用无线信号与信息弹窗打乱对手节奏，研习的【后台节能】与【快捷键大师】对所有高消耗职业都极实用。",
				Color(0.50, 0.38, 0.86),
				false, "", JobData.WeaponCategory.TACTICAL, 4, 1, 2,
				1, 12, 1, 0, 3, 3, "mp",
				{"hp": 0, "mp": 30, "atk": 5, "def": 0, "spd": 15, "skl": 20},
				"JLv.4 职业心得：永久 基础 MP +4、SKL +1",
				{"mp": 4, "skl": 1},
				["sys_overload", "breach_protocol", "overclock_link"],
				["data_siphon", "neural_efficiency"]
			)
		"demolitionist":
			return _make(
				"demolitionist", "舞台特效师", "声光震慑 · 范围控场",
				"通用职业：无视障碍物的强光闪光包与礼花齐射，专克掩体阵型。",
				"活跃于音乐节与商业演出的资深舞美特效师。善用高亮度镁粉闪光包、定向气爆筒与压轴礼花筒制造华丽的范围声光冲击，轻松瓦解躲在障碍后的对手。",
				Color(0.92, 0.54, 0.14),
				false, "", JobData.WeaponCategory.RANGED, 4, 1, 2,
				4, 6, 3, 1, 0, 1, "atk",
				{"hp": 15, "mp": 10, "atk": 25, "def": 10, "spd": 0, "skl": 5},
				"JLv.4 职业心得：永久 基础 ATK +2、HP +2",
				{"atk": 2, "hp": 2},
				["flash_grenade", "breach_charge", "napalm_barrage"],
				["blast_expert", "heavy_ordnance"]
			)
		"street_brawler":
			return _make(
				"street_brawler", "拳击健身教练", "近身重拳 · 越战越勇",
				"通用职业：高爆发近身格斗，附带体能恢复律动与不屈赛点爆发。",
				"商业街人气拳击俱乐部的金牌私教，兼具 5 格灵活步法与扎实爆发力。在贴身对抗中靠连拳打出高额压制，并凭【体能恢复律动】在缠斗中越打越稳。",
				Color(0.88, 0.28, 0.34),
				false, "", JobData.WeaponCategory.MELEE, 5, 1, 1,
				5, 3, 4, 1, 2, 0, "atk",
				{"hp": 20, "mp": 0, "atk": 25, "def": 10, "spd": 15, "skl": 0},
				"JLv.4 职业心得：永久 基础 ATK +2、HP +3",
				{"atk": 2, "hp": 3},
				["haymaker", "blood_rush", "fighting_spirit"],
				["street_vamp", "grit_fury"]
			)
		"fixer":
			return _make(
				"fixer", "咖啡馆主理人", "暖心鼓舞 · 游刃有余",
				"通用职业：街区人气社交达人，擅长特调提神、全队士气鼓舞与优雅周旋。",
				"经营着街角网红精品咖啡馆的全能店长，人脉广博、谈吐从容。一杯手冲拉花即可让同伴重振旗鼓，高机动身法与【微笑服务】令对手屡屡扑空。",
				Color(0.82, 0.56, 0.16),
				false, "", JobData.WeaponCategory.TACTICAL, 5, 1, 2,
				2, 9, 1, 0, 3, 3, "spd",
				{"hp": 5, "mp": 20, "atk": 5, "def": 5, "spd": 20, "skl": 15},
				"JLv.4 职业心得：永久 基础 SPD +2、SKL +1",
				{"spd": 2, "skl": 1},
				["pep_talk", "bribe_distract", "vip_toast"],
				["smooth_talker", "vip_network"]
			)
	return null


static func get_job_weapon_style(job_key: String) -> String:
	match job_key:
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
			"variant_title": "本命专长",
			"flavor_desc": "最贴合个人成长经历的招牌职业，发挥出百分百默契。",
			"stat_bonus": {"hp": 0, "mp": 0, "atk": 0, "def": 0, "spd": 0, "skl": 0, "hit": 0, "crit": 0, "avo": 0},
			"growth_bonus": {"hp": 0, "mp": 0, "atk": 0, "def": 0, "spd": 0, "skl": 0},
		}

	match unit_id:
		"kyle_vanguard":
			match job_key:
				"paramedic":
					return {
						"variant_title": "骨科男护",
						"flavor_desc": "凯尔身板结实、气场沉稳：顶在前排替队友包扎也不怕被集火击倒。",
						"stat_bonus": {"hp": 4, "mp": 0, "atk": 0, "def": 2, "spd": 0, "skl": 0, "hit": 0, "crit": 0, "avo": 0},
						"growth_bonus": {"hp": 10, "def": 10},
					}
				"netrunner":
					return {
						"variant_title": "机房运维老哥",
						"flavor_desc": "稳如磐石的后端与硬件担当：比常规程序员更耐打，扛压能力满分。",
						"stat_bonus": {"hp": 3, "mp": 2, "atk": 0, "def": 2, "spd": 0, "skl": 0, "hit": 0, "crit": 0, "avo": 0},
						"growth_bonus": {"hp": 10, "def": 10},
					}
				"demolitionist":
					return {
						"variant_title": "重型搭台技师",
						"flavor_desc": "单手扛起大功率音响架的硬汉：血厚防高，稳步推进控场极强。",
						"stat_bonus": {"hp": 4, "mp": 0, "atk": 1, "def": 2, "spd": 0, "skl": 0, "hit": 0, "crit": 0, "avo": 0},
						"growth_bonus": {"hp": 10, "def": 15},
					}
				"street_brawler":
					return {
						"variant_title": "重量级力量教练",
						"flavor_desc": "常年力量训练打出的铁壁身板：高 HP 与 DEF 令缠斗换血稳占上风。",
						"stat_bonus": {"hp": 5, "mp": 0, "atk": 1, "def": 2, "spd": 0, "skl": 0, "hit": 0, "crit": 0, "avo": 0},
						"growth_bonus": {"hp": 15, "def": 10},
					}
				"fixer":
					return {
						"variant_title": "暖男值班店长",
						"flavor_desc": "自带安全感的人气大块头店长：既能前排镇场，又能随时递上热饮鼓舞全队。",
						"stat_bonus": {"hp": 4, "mp": 1, "atk": 1, "def": 2, "spd": 0, "skl": 0, "hit": 5, "crit": 0, "avo": 0},
						"growth_bonus": {"hp": 10, "def": 10},
					}

		"linche_striker":
			match job_key:
				"paramedic":
					return {
						"variant_title": "急诊飞毛腿护士",
						"flavor_desc": "林澈凭轻快步法穿梭全场照护：回避+10%，救人拉扯极其灵活。",
						"stat_bonus": {"hp": 0, "mp": 0, "atk": 1, "def": 0, "spd": 2, "skl": 1, "hit": 0, "crit": 5, "avo": 10},
						"growth_bonus": {"spd": 15, "skl": 5},
					}
				"netrunner":
					return {
						"variant_title": "极速前端极客",
						"flavor_desc": "手速飞快的敏捷开发路线：高 SPD 易触发连击，暴击与闪避兼备。",
						"stat_bonus": {"hp": 0, "mp": 1, "atk": 1, "def": 0, "spd": 2, "skl": 1, "hit": 0, "crit": 10, "avo": 8},
						"growth_bonus": {"spd": 15, "atk": 5},
					}
				"demolitionist":
					return {
						"variant_title": "巡演灯光烟火师",
						"flavor_desc": "卡点精准的演出气氛组：高 SPD 与暴击率让压轴礼花更具爆发力。",
						"stat_bonus": {"hp": 0, "mp": 0, "atk": 1, "def": 0, "spd": 2, "skl": 1, "hit": 0, "crit": 10, "avo": 5},
						"growth_bonus": {"spd": 15, "atk": 10},
					}
				"street_brawler":
					return {
						"variant_title": "轻量级散打陪练",
						"flavor_desc": "步法飘逸、出拳如风：高 SPD 轻松打出二连追击，暴击+12%收割极快。",
						"stat_bonus": {"hp": 0, "mp": 0, "atk": 2, "def": 0, "spd": 2, "skl": 1, "hit": 0, "crit": 12, "avo": 8},
						"growth_bonus": {"spd": 15, "atk": 10},
					}
				"fixer":
					return {
						"variant_title": "人气拉花咖啡师",
						"flavor_desc": "最受回头客欢迎的元气店员：回避+12%、高 SPD，边周旋边带节奏。",
						"stat_bonus": {"hp": 0, "mp": 1, "atk": 1, "def": 0, "spd": 2, "skl": 1, "hit": 5, "crit": 8, "avo": 12},
						"growth_bonus": {"spd": 15, "skl": 10},
					}

		"suwan_sniper":
			match job_key:
				"paramedic":
					return {
						"variant_title": "温柔特护护士长",
						"flavor_desc": "苏晚的高技巧直接放大治疗公式收益，并额外获得 +4 MP 持久续航！",
						"stat_bonus": {"hp": 0, "mp": 4, "atk": 0, "def": 0, "spd": 0, "skl": 3, "hit": 10, "crit": 0, "avo": 0},
						"growth_bonus": {"mp": 15, "skl": 15},
					}
				"netrunner":
					return {
						"variant_title": "算法研究员",
						"flavor_desc": "最契合苏晚的脑力型通用路线：超高精力池与技巧带来稳定高命中干扰。",
						"stat_bonus": {"hp": 0, "mp": 4, "atk": 1, "def": 0, "spd": 0, "skl": 3, "hit": 12, "crit": 8, "avo": 0},
						"growth_bonus": {"mp": 15, "skl": 15},
					}
				"demolitionist":
					return {
						"variant_title": "首席舞美总监",
						"flavor_desc": "分毫不差的舞台声光调度：命中+12%、暴击+10% 且精力更充沛。",
						"stat_bonus": {"hp": 0, "mp": 3, "atk": 1, "def": 0, "spd": 0, "skl": 2, "hit": 12, "crit": 10, "avo": 0},
						"growth_bonus": {"mp": 10, "skl": 15},
					}
				"street_brawler":
					return {
						"variant_title": "防身术精修教官",
						"flavor_desc": "以巧破力的关节制敌路线：超高命中与暴击+15%弥补身板，专克破绽。",
						"stat_bonus": {"hp": 0, "mp": 2, "atk": 1, "def": 0, "spd": 1, "skl": 3, "hit": 12, "crit": 15, "avo": 0},
						"growth_bonus": {"skl": 15, "atk": 10},
					}
				"fixer":
					return {
						"variant_title": "精品手冲主理人",
						"flavor_desc": "全队精力引擎与优雅策士：额外 +4 MP 与高 SKL 保证高频款待与鼓舞。",
						"stat_bonus": {"hp": 0, "mp": 4, "atk": 0, "def": 0, "spd": 1, "skl": 3, "hit": 10, "crit": 5, "avo": 0},
						"growth_bonus": {"mp": 15, "skl": 15},
					}

	return {
		"variant_title": "标准风格",
		"flavor_desc": "均衡实用的都市通用配置。",
		"stat_bonus": {"hp": 0, "mp": 0, "atk": 0, "def": 0, "spd": 0, "skl": 0, "hit": 0, "crit": 0, "avo": 0},
		"growth_bonus": {"hp": 0, "mp": 0, "atk": 0, "def": 0, "spd": 0, "skl": 0},
	}


static func get_roadmap_nodes(job_key: String) -> Array[Dictionary]:
	var jd: JobData = get_job(job_key)
	if jd == null:
		return []
	var job_skills: Array[SkillData] = SkillCatalog.get_skills_for_job(job_key)
	var job_masteries: Array[MasteryData] = MasteryCatalog.get_masteries_for_job(job_key)
	var stage_names: Array[String] = ["初入职场", "熟能生巧", "独当一面", "大师心得"]
	var nodes: Array[Dictionary] = []
	for jlv in range(1, 5):
		var lv_skills: Array[SkillData] = []
		for sk in job_skills:
			if sk.unlock_job_lv == jlv:
				lv_skills.append(sk)
		var lv_masteries: Array[MasteryData] = []
		for m in job_masteries:
			if m.unlock_job_lv == jlv:
				lv_masteries.append(m)
		nodes.append({
			"jlv": jlv,
			"stage_name": stage_names[jlv - 1],
			"skills": lv_skills,
			"masteries": lv_masteries,
			"master_bonus_desc": jd.master_bonus_desc if jlv == 4 else "",
		})
	return nodes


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
