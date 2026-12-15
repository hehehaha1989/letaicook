class_name SkillCatalog
extends RefCounted

const ALL_PLAYER_SKILL_IDS: Array[String] = [
	# riot_guard
	"shield_bash", "aegis_wall", "shock_ram",
	# street_blade
	"twin_slash", "shadow_lunge", "blade_tempest",
	# tactical_sniper
	"piercing_shot", "weakpoint_mark", "rail_snipe",
	# paramedic
	"first_aid", "group_triage", "defibrillator",
	# netrunner
	"sys_overload", "breach_protocol", "overclock_link",
	# demolitionist
	"flash_grenade", "breach_charge", "napalm_barrage",
	# street_brawler
	"haymaker", "blood_rush", "fighting_spirit",
	# fixer
	"pep_talk", "bribe_distract", "vip_toast",
]


static func _make(
	p_id: String,
	p_name: String,
	p_desc: String,
	p_job: String,
	p_lv: int,
	p_dp: int,
	p_mp: int,
	p_min_r: int,
	p_max_r: int,
	p_aoe: int,
	p_target: int,
	p_effect: int,
	p_mult: float = 1.0,
	p_flat: int = 0,
	p_hit: int = 0,
	p_crit: int = 0,
	p_ign_def: float = 0.0,
	p_ign_cover: bool = false,
	p_no_counter: bool = false,
	p_hits: int = 1,
	p_lifesteal: float = 0.0,
	p_status: String = "",
	p_sval: int = 0,
	p_sturns: int = 2,
	p_mp_restore: int = 0,
	p_shield: int = 0
) -> SkillData:
	var s := SkillData.new()
	s.id = p_id
	s.display_name = p_name
	s.description = p_desc
	s.job_key = p_job
	s.unlock_job_lv = p_lv
	s.dp_cost = p_dp
	s.mp_cost = p_mp
	s.min_range = p_min_r
	s.max_range = p_max_r
	s.aoe_radius = p_aoe
	s.target_type = p_target
	s.effect_kind = p_effect
	s.power_mult = p_mult
	s.flat_power = p_flat
	s.hit_bonus = p_hit
	s.crit_bonus = p_crit
	s.ignore_def_pct = p_ign_def
	s.ignore_cover = p_ign_cover
	s.no_counter = p_no_counter
	s.multi_hits = p_hits
	s.lifesteal_pct = p_lifesteal
	s.status_effect = p_status
	s.status_value = p_sval
	s.status_turns = p_sturns
	s.mp_restore = p_mp_restore
	s.shield_amount = p_shield
	return s


static func get_skill(id: String) -> SkillData:
	match id:
		# --- 防暴盾卫 (riot_guard) ---
		"shield_bash":
			return _make("shield_bash", "盾牌猛击", "1.25倍近战重击并破甲（目标 DEF -3，持续2回合）", "riot_guard", 1, 20, 4, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.25, 0, 10, 0, 0.0, false, false, 1, 0.0, "def_down", 3, 2)
		"aegis_wall":
			return _make("aegis_wall", "防暴壁垒", "架起防暴盾：自身获得8点护盾且 DEF +4（持续2回合）", "riot_guard", 2, 30, 5, 0, 0, 0, SkillData.TargetType.SELF, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "def_up", 4, 2, 0, 8)
		"shock_ram":
			return _make("shock_ram", "电击破阵", "1.5倍无法反击的强力突刺，击退失衡（SPD -4，持续2回合）", "riot_guard", 3, 40, 7, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.5, 0, 10, 5, 0.0, false, true, 1, 0.0, "spd_down", 4, 2)

		# --- 夜行剑客 (street_blade) ---
		"twin_slash":
			return _make("twin_slash", "双燕连斩", "连续挥砍2次（每次0.85倍伤害，暴击+10%）", "street_blade", 1, 20, 5, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.85, 0, 5, 10, 0.0, false, false, 2)
		"shadow_lunge":
			return _make("shadow_lunge", "影步突袭", "1-2格突进斩击（1.35倍伤害，暴击+20%，无法反击）", "street_blade", 2, 30, 6, 1, 2, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.35, 0, 10, 20, 0.0, false, true)
		"blade_tempest":
			return _make("blade_tempest", "霓虹刃舞", "对1格中心周围半径1格敌人造成1.3倍范围斩击（暴击+15%）", "street_blade", 3, 40, 9, 1, 1, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.3, 0, 10, 15, 0.0, false, true)

		# --- 战术狙击手 (tactical_sniper) ---
		"piercing_shot":
			return _make("piercing_shot", "穿甲狙击", "2-3格精准狙击：1.35倍伤害，无视掩体且穿透50%防御", "tactical_sniper", 1, 20, 5, 2, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.35, 0, 15, 10, 0.5, true, true)
		"weakpoint_mark":
			return _make("weakpoint_mark", "弱点标记", "2-3格点射（0.9倍伤害，命中+25%）并标记破防（DEF -4）", "tactical_sniper", 2, 30, 4, 2, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.9, 0, 25, 5, 0.0, false, true, 1, 0.0, "def_down", 4, 2)
		"rail_snipe":
			return _make("rail_snipe", "电磁超视距", "2-4格重型狙击：1.75倍伤害，穿透40%防御且暴击+25%", "tactical_sniper", 3, 40, 9, 2, 4, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.75, 0, 15, 25, 0.4, true, true)

		# --- 急救医师 (paramedic) ---
		"first_aid":
			return _make("first_aid", "战地急救", "为0-2格内1名我方恢复 14 + 0.6×SKL 生命值", "paramedic", 1, 20, 4, 0, 2, 0, SkillData.TargetType.ALLY_SINGLE, SkillData.EffectKind.HEAL, 0.6, 14)
		"group_triage":
			return _make("group_triage", "群体分诊喷雾", "为全体存活我方恢复 10 + 0.4×SKL 生命值", "paramedic", 2, 30, 7, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.HEAL, 0.4, 10)
		"defibrillator":
			return _make("defibrillator", "便携除颤仪", "复苏1-2格内阵亡队友（或强效治疗）并恢复 24 + 0.8×SKL 生命", "paramedic", 3, 40, 9, 1, 2, 0, SkillData.TargetType.ALLY_SINGLE, SkillData.EffectKind.REVIVE, 0.8, 24)

		# --- 网络骇客 (netrunner) ---
		"sys_overload":
			return _make("sys_overload", "义体过载", "1-3格电子侵入：1.2倍伤害，无视掩体并穿透60%防御", "netrunner", 1, 20, 5, 1, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.2, 0, 15, 5, 0.6, true, true)
		"breach_protocol":
			return _make("breach_protocol", "漏洞扩散协议", "1-3格范围病毒（半径1格）：0.85倍伤害且全体 DEF -3", "netrunner", 2, 30, 5, 1, 3, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 0.85, 0, 20, 0, 0.3, true, true, 1, 0.0, "def_down", 3, 2)
		"overclock_link":
			return _make("overclock_link", "超频链路", "全队强化：ATK +3（2回合）且全员立即回复 3 MP", "netrunner", 3, 40, 6, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 3, 2, 3)

		# --- 爆破技师 (demolitionist) ---
		"flash_grenade":
			return _make("flash_grenade", "震爆手雷", "1-3格投掷范围爆破（半径1格）：1.1倍伤害，无视掩体", "demolitionist", 1, 20, 6, 1, 3, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.1, 0, 15, 0, 0.0, true, true)
		"breach_charge":
			return _make("breach_charge", "破门炸药", "1-2格定向爆破：1.45倍伤害，无视掩体并炸碎护甲（DEF -3）", "demolitionist", 2, 30, 6, 1, 2, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.45, 0, 10, 5, 0.25, true, true, 1, 0.0, "def_down", 3, 2)
		"napalm_barrage":
			return _make("napalm_barrage", "铝热覆盖弹幕", "1-3格重型燃烧弹（半径1格）：1.45倍范围伤害，无视掩体，暴击+10%", "demolitionist", 3, 40, 9, 1, 3, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.45, 0, 10, 10, 0.2, true, true)

		# --- 地下拳手 (street_brawler) ---
		"haymaker":
			return _make("haymaker", "粉碎直拳", "近战1.45倍重拳（暴击+15%）", "street_brawler", 1, 20, 4, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.45, 0, 5, 15)
		"blood_rush":
			return _make("blood_rush", "血战连打", "连续重击2次（每次0.85倍伤害），并将35%伤害转化为自身生命", "street_brawler", 2, 30, 6, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.85, 0, 5, 10, 0.0, false, false, 2, 0.35)
		"fighting_spirit":
			return _make("fighting_spirit", "斗志沸腾", "自身获得6点护盾并进入狂暴状态（ATK +4，持续2回合）", "street_brawler", 3, 40, 5, 0, 0, 0, SkillData.TargetType.SELF, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 4, 2, 0, 6)

		# --- 公关顾问 (fixer) ---
		"pep_talk":
			return _make("pep_talk", "团队鼓舞", "全队恢复 6 HP 并获得 ATK +3 士气加成（持续2回合）", "fixer", 1, 20, 5, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 6, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 3, 2)
		"bribe_distract":
			return _make("bribe_distract", "虚张声势", "1-3格心理干扰：1.0倍伤害，无法反击，令目标迟滞（SPD -4）", "fixer", 2, 30, 4, 1, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.0, 0, 20, 0, 0.0, false, true, 1, 0.0, "spd_down", 4, 2)
		"vip_toast":
			return _make("vip_toast", "VIP 敬酒礼遇", "为0-2格内1名队友恢复 12 HP、8 MP 并赋予 ATK +3", "fixer", 3, 40, 8, 0, 2, 0, SkillData.TargetType.ALLY_SINGLE, SkillData.EffectKind.HEAL, 0.3, 12, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 3, 2, 8)

		# --- 敌方与 Boss 专属技能 ---
		"boss_crusher":
			return _make("boss_crusher", "暴君重锤", "Boss技：1.45倍毁灭重击并破甲（DEF -3）", "enemy", 1, 0, 5, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.45, 0, 15, 10, 0.0, false, false, 1, 0.0, "def_down", 3, 2)
		"boss_snipe_barrage":
			return _make("boss_snipe_barrage", "苍枭穿甲弹", "Boss技：2-4格高伤点杀（1.35倍伤害，无视掩体且穿透35%防御）", "enemy", 1, 0, 6, 2, 4, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.35, 0, 20, 15, 0.35, true, true)
		"boss_emp_wave":
			return _make("boss_emp_wave", "奇点电磁脉冲", "Boss技：1-3格范围脉冲（半径1格，1.15倍伤害，无视掩体并降低SPD -3）", "enemy", 1, 0, 7, 1, 3, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.15, 0, 20, 5, 0.25, true, true, 1, 0.0, "spd_down", 3, 2)
		"enemy_grenade":
			return _make("enemy_grenade", "黑帮土制雷", "1-2格范围爆炸（半径1格）：0.95倍伤害，无视掩体", "enemy", 1, 0, 5, 1, 2, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 0.95, 0, 15, 0, 0.0, true, true)
	return null


static func get_skills_for_job(job_key: String) -> Array[SkillData]:
	var result: Array[SkillData] = []
	for sid in ALL_PLAYER_SKILL_IDS:
		var s: SkillData = get_skill(sid)
		if s != null and s.job_key == job_key:
			result.append(s)
	return result
