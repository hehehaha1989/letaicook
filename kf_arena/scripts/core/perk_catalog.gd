class_name PerkCatalog
extends RefCounted

## 8 playable Perks (KF2 x Payday 2) with deep Lv.1 -> Lv.25 grinder curve
## and Prestige (转生 P0 -> P5) permanent rewards.

const MAX_PERK_LEVEL: int = 25
const MAX_PRESTIGE: int = 5
const TALENT_TIERS: Array[int] = [3, 7, 12, 18, 25]

const PERK_ORDER: Array[String] = [
	"medic",
	"pyro",
	"breacher",
	"phantom",
	"demo",
	"marksman",
	"berserker",
	"freelancer",
	"engineer",
	"strider",
]

static func xp_for_level(level: int) -> int:
	if level <= 1:
		return 0
	return int(round(180.0 * pow(float(level - 1), 1.62)))

static func level_from_xp(total_xp: int) -> int:
	var lv: int = 1
	for next_lv in range(2, MAX_PERK_LEVEL + 1):
		if total_xp >= xp_for_level(next_lv):
			lv = next_lv
		else:
			break
	return lv

static func get_prestige_info(prestige_rank: int) -> Dictionary:
	var p := clampi(prestige_rank, 0, MAX_PRESTIGE)
	var jackpots := [0, 15, 22, 30, 40, 55]
	var next_jackpot := int(jackpots[mini(p + 1, MAX_PRESTIGE)]) if p < MAX_PRESTIGE else 0
	var milestones: Array[String] = []
	if p >= 1: milestones.append("P1: 开局与上限 +1 手雷")
	if p >= 2: milestones.append("P2: 专属副手自带 枪管Lv.1")
	if p >= 3: milestones.append("P3: Overclock 充能 +15%")
	if p >= 4: milestones.append("P4: 专属副手再带 弹匣Lv.1")
	if p >= 5: milestones.append("P5: 冠冕荣耀 爆头/暴击 +15%")
	return {
		"rank": p,
		"next_core_jackpot": next_jackpot,
		"xp_mult": 1.0 + float(p) * 0.15,
		"dmg_bonus": float(p) * 0.06,
		"start_cash_bonus": p * 120,
		"bonus_grenades": 1 if p >= 1 else 0,
		"free_starter_barrel": 1 if p >= 2 else 0,
		"oc_bonus": 0.15 if p >= 3 else 0.0,
		"free_starter_mag": 1 if p >= 4 else 0,
		"apex_hs_bonus": 0.15 if p >= 5 else 0.0,
		"milestones": milestones,
	}

static func get_all_perks() -> Dictionary:
	return {
		"medic": {
			"id": "medic", "name": "战地医疗官", "name_en": "Field Medic",
			"color": Color(0.18, 0.92, 0.64), "signature_weapon": "med_dart_pistol",
			"tagline": "纳米治疗与团队护盾（KF2 Medic × Payday Inspire）",
			"level_passive_desc": "每级：+1 生命上限，+0.8% 换弹速度（最高 Lv.25）",
			"core_features": [
				"治疗输出 +35% · 受疗效果 +30% · 注射器冷却 -45%",
				"Inspire：治疗命中后获得 +10 护甲 与 +20% 移速（4s）",
				"医疗强呼吸回血：脱战 3s 即 +10 HP/s 高速自愈",
				"绝处逢生：每波一次致命伤锁血并恢复 35 HP",
			],
			"preferred_categories": ["sidearm", "smg", "ar"],
			"talents": {
				3: [
					{"id": "med_triage", "name": "战地急诊", "desc": "治疗输出再 +25%，注射器冷却再 -15%"},
					{"id": "med_acid", "name": "酸性纳米镖", "desc": "医疗镖对敌造成腐蚀（+20% 易伤 4s）"},
				],
				7: [
					{"id": "med_overheal", "name": "护甲过载", "desc": "Inspire 额外提供 +8 护甲且上限可溢出 15%"},
					{"id": "med_adrenaline", "name": "肾上腺素", "desc": "Inspire 移速提升至 +30%，并 +15% 射速"},
				],
				12: [
					{"id": "med_biosurge", "name": "生物脉冲", "desc": "[Q] 注射器释放 6m 范围持续治疗光环"},
					{"id": "med_cleanse", "name": "免疫血清", "desc": "注射器额外清除负面并减伤 30%（4s）"},
				],
				18: [
					{"id": "med_symbiotic", "name": "共生回路", "desc": "武器击杀恢复 4 HP 与 4 护甲"},
					{"id": "med_swift", "name": "轻装救护", "desc": "基础移速 +12%，换弹速度 +20%"},
				],
				25: [
					{"id": "med_phoenix", "name": "不死鸟协议", "desc": "绝处逢生恢复 65 HP 并击退周围敌人"},
					{"id": "med_plague", "name": "纳米瘟疫", "desc": "医疗镖命中触发范围腐蚀爆裂"},
				],
			},
		},
		"pyro": {
			"id": "pyro", "name": "熔炉纵火者", "name_en": "Pyrotechnist",
			"color": Color(1.0, 0.44, 0.14), "signature_weapon": "hand_flamer",
			"tagline": "爆燃抗性与灼烧吸血（KF2 Firebug × Payday Grinder）",
			"level_passive_desc": "每级：+1 生命上限，+1% 备弹上限（最高 Lv.25）",
			"core_features": [
				"爆炸与火焰伤害减免 -55%（无惧自炸与自燃）",
				"灼烧目标承受 +30% 伤害，死亡时 30% 概率连锁引爆",
				"Grinder：周围每个灼烧敌人每秒为你回复 2 HP（最多 3 层）",
				"手持喷火器在本职手中额外解锁地面余火持续灼烧",
			],
			"preferred_categories": ["sidearm", "ar", "shotgun"],
			"talents": {
				3: [
					{"id": "pyro_napalm", "name": "凝固汽油", "desc": "灼烧持续时间 +60%，伤害 +25%"},
					{"id": "pyro_range", "name": "高压喷口", "desc": "喷火器射程 +35%，火焰锥宽 +20%"},
				],
				7: [
					{"id": "pyro_heatwave", "name": "热浪冲击", "desc": "近距离火焰命中击退并僵直敌人"},
					{"id": "pyro_thermite", "name": "铝热熔解", "desc": "灼烧敌人额外无视其 35% 护甲减伤"},
				],
				12: [
					{"id": "pyro_blastsuit", "name": "重型隔热服", "desc": "爆炸/火焰减伤升至 -75%，常驻 +10% 物理减伤"},
					{"id": "pyro_grinder_plus", "name": "烈焰虹吸", "desc": "Grinder 每层回血升至 3.5 HP/s（上限 4 层）"},
				],
				18: [
					{"id": "pyro_chain", "name": "连锁爆燃", "desc": "灼烧死亡引爆概率升至 65%，伤害 +40%"},
					{"id": "pyro_fuel", "name": "冗余燃料罐", "desc": "火焰与燃烧武器弹匣容量 +35%"},
				],
				25: [
					{"id": "pyro_inferno", "name": "熔炉超载", "desc": "Overclock 期间喷火无限燃料且伤害 +50%"},
					{"id": "pyro_nova", "name": "日冕新星", "desc": "使用 [Q] 注射器释放 6m 环形火浪点燃敌人"},
				],
			},
		},
		"breacher": {
			"id": "breacher", "name": "破门重锤", "name_en": "Breacher",
			"color": Color(0.95, 0.72, 0.20), "signature_weapon": "pocket_shotgun",
			"tagline": "破甲穿透与护甲闸门（KF2 Support × Payday Anarchist）",
			"level_passive_desc": "每级：+1.5 护甲上限，+0.8% 换弹速度（最高 Lv.25）",
			"core_features": [
				"Anarchist 护甲闸门：霰弹/重武命中回复 +6 护甲（1.5s CD）",
				"武器穿透 +150% · 霰弹散布 -25%",
				"军火商弹药与投掷物价格永久 -20%",
				"袖珍短喷在本职手中解锁全额伤害、射程与紧凑散布",
			],
			"preferred_categories": ["sidearm", "shotgun", "launcher"],
			"talents": {
				3: [
					{"id": "br_choke", "name": "收束喉缩", "desc": "霰弹散布再 -30%，有效射程 +25%"},
					{"id": "br_salvo", "name": "宽面清场", "desc": "霰弹每次射击额外 +2 颗弹丸"},
				],
				7: [
					{"id": "br_blitz", "name": "闪电护甲", "desc": "Anarchist 回盾冷却降至 0.9s，回复 +9 护甲"},
					{"id": "br_fortress", "name": "堡垒钢板", "desc": "护甲上限 +35，护甲受击减免 12%"},
				],
				12: [
					{"id": "br_pierce", "name": "重型穿甲弹", "desc": "穿透额外 +2 个目标且穿透不衰减"},
					{"id": "br_bash", "name": "破门撞锤", "desc": "近战重击伤害 +150% 并必定硬直敌人"},
				],
				18: [
					{"id": "br_shellshock", "name": "震荡弹头", "desc": "霰弹命中重甲附加 1.2s 减速僵直"},
					{"id": "br_scavenger", "name": "弹药专家", "desc": "备弹上限 +30%，弹药箱回满当前弹匣"},
				],
				25: [
					{"id": "br_juggernaut", "name": "铁壁突击", "desc": "护甲大于 0 时获得 +25% 伤害"},
					{"id": "br_barrage", "name": "连喷风暴", "desc": "霰弹与机枪射速 +25%，换弹 +25%"},
				],
			},
		},
		"phantom": {
			"id": "phantom", "name": "幻影游侠", "name_en": "Phantom Duelist",
			"color": Color(0.28, 0.84, 1.0), "signature_weapon": "twin_tactical_pistols",
			"tagline": "极限闪避与爆头叠层（KF2 Gunslinger × Payday Rogue）",
			"level_passive_desc": "每级：+0.5% 移速，+0.8% 换弹速度（最高 Lv.25）",
			"core_features": [
				"Rogue 闪避：常驻 22% 闪避伤害（疾跑时额外 +15%）",
				"Rack 'Em Up：连续爆头叠层 +10% 伤害与 +5% 移速（最高 5 层）",
				"Overclock 充能效率 +50%，子弹时间保持高速行动",
				"双持战术手枪在本职手中解锁全额爆头倍率与叠层联动",
			],
			"preferred_categories": ["sidearm", "smg"],
			"talents": {
				3: [
					{"id": "ph_sneaky", "name": "狡诈身法", "desc": "基础闪避再 +10%，蹲伏时闪避额外 +8%"},
					{"id": "ph_quickdraw", "name": "速射拔枪", "desc": "副手与冲锋射速 +20%，换弹 +20%"},
				],
				7: [
					{"id": "ph_fanning", "name": "精准连点", "desc": "Rack 'Em Up 叠层上限提高至 7 层"},
					{"id": "ph_grace", "name": "刀锋舞步", "desc": "成功闪避立即恢复 8 护甲并 +25% 射速（2s）"},
				],
				12: [
					{"id": "ph_akimbo", "name": "双枪大师", "desc": "所有副武器与冲锋枪弹匣容量 +30%"},
					{"id": "ph_ricochet", "name": "穿透跳弹", "desc": "爆头击杀立即自动装填弹匣 25% 弹药"},
				],
				18: [
					{"id": "ph_ghost", "name": "幽灵脉冲", "desc": "Overclock 触发时闪避提升至 65%"},
					{"id": "ph_execute", "name": "弱点处决", "desc": "对低血量敌人造成 +35% 伤害"},
				],
				25: [
					{"id": "ph_whirlwind", "name": "幻影风暴", "desc": "Overclock 期间无限弹匣且射速 +40%"},
					{"id": "ph_momentum", "name": "永动势能", "desc": "疾跑可开火且腰射散布减少 50%"},
				],
			},
		},
		"demo": {
			"id": "demo", "name": "爆破工兵", "name_en": "Demolitionist",
			"color": Color(1.0, 0.56, 0.18), "signature_weapon": "micro_grenade_pistol",
			"tagline": "延迟伤害净化酒壶与重爆破（KF2 Demo × Payday Stoic）",
			"level_passive_desc": "每级：+1 生命上限，+1% 爆炸备弹（最高 Lv.25）",
			"core_features": [
				"Stoic 酒壶：50% 受到伤害延迟至 6s 结算池",
				"[Q] 净化酒壶：清空延迟池并回复所清除伤害的 50%",
				"爆炸伤害 +35% · 爆炸半径 +35% · 自炸减半",
				"每波一次：血量低于 25% 自动触发护身震荡波",
			],
			"preferred_categories": ["sidearm", "launcher"],
			"talents": {
				3: [
					{"id": "dm_iron_liver", "name": "铁胃豪饮", "desc": "Stoic 延迟比例升至 65%，池子延至 8s"},
					{"id": "dm_shock", "name": "高爆装药", "desc": "爆炸伤害再 +20%，半径再 +20%"},
				],
				7: [
					{"id": "dm_flask_cd", "name": "快速酒壶", "desc": "酒壶冷却缩短 35%，净化回血升至 70%"},
					{"id": "dm_cluster", "name": "集束子母弹", "desc": "榴弹/火箭弹爆炸分裂出 3 枚子爆弹"},
				],
				12: [
					{"id": "dm_direct", "name": "直击碎甲", "desc": "爆炸直击破除 30% 重甲抗性"},
					{"id": "dm_nuke_wave", "name": "危机核爆", "desc": "护身震荡波伤害翻倍并击晕范围重甲"},
				],
				18: [
					{"id": "dm_ammo", "name": "重型弹药带", "desc": "发射器备弹 +40%，换弹速度 +20%"},
					{"id": "dm_stun", "name": "震波致盲", "desc": "所有爆炸命中附加减速与硬直"},
				],
				25: [
					{"id": "dm_doomsday", "name": "末日余震", "desc": "Overclock 期间爆炸半径扩大至 165%"},
					{"id": "dm_unbreakable", "name": "醉拳不倒", "desc": "净化酒壶时立即回复 +20 护甲"},
				],
			},
		},
		"marksman": {
			"id": "marksman", "name": "战术神射手", "name_en": "Marksman Specialist",
			"color": Color(0.96, 0.86, 0.30), "signature_weapon": "heavy_revolver",
			"tagline": "爆头溅射与静止专注（KF2 Sharpshooter × Payday Graze）",
			"level_passive_desc": "每级：+0.8% 爆头伤害，+0.8% 换弹速度（最高 Lv.25）",
			"core_features": [
				"Graze 爆头溅射：精密爆头向 2.0m 内溅射 50% 伤害",
				"战术洞察：透视显示敌人血条与隐身潜行者（Stalker）",
				"静止/蹲伏专注：伤害 +25%，后坐力 -40%",
				"Overclock 期间爆头击杀最多可延长慢动作 3 次",
			],
			"preferred_categories": ["sidearm", "sniper", "ar"],
			"talents": {
				3: [
					{"id": "mk_graze_plus", "name": "弹道掠杀", "desc": "Graze 溅射半径扩至 3.2m，比例升至 75%"},
					{"id": "mk_ammo_save", "name": "节弹专家", "desc": "精密爆头击杀 35% 概率不消耗子弹"},
				],
				7: [
					{"id": "mk_focus_pro", "name": "屏息凝神", "desc": "专注增伤提升至 +40%，开镜更稳"},
					{"id": "mk_mobility", "name": "战术游击", "desc": "缓步移动保持专注，移速 +10%"},
				],
				12: [
					{"id": "mk_rack", "name": "狙击连击", "desc": "连续爆头叠层 +12% 伤害（最高 4 层）"},
					{"id": "mk_armor_pierce", "name": "钨芯穿甲", "desc": "无视重甲/Boss 50% 护甲减伤"},
				],
				18: [
					{"id": "mk_cryo_synergy", "name": "冷锋点名", "desc": "对减速/冻结目标爆头伤害额外 +30%"},
					{"id": "mk_oc_master", "name": "时间主宰", "desc": "Overclock 爆头延长上限增至 5 次"},
				],
				25: [
					{"id": "mk_deadeye", "name": "死眼终结", "desc": "Overclock 期间爆头伤害再 +45%"},
					{"id": "mk_rail_storm", "name": "贯通射线", "desc": "狙击与左轮穿透 +3 目标"},
				],
			},
		},
		"berserker": {
			"id": "berserker", "name": "狂战刀锋", "name_en": "Cyber-Berserker",
			"color": Color(1.0, 0.24, 0.36), "signature_weapon": "katana_blade",
			"tagline": "离子武士刀/消防斧/链锯近战吸血（KF2 Berserker × Payday Sociopath）",
			"level_passive_desc": "每级：+2 生命上限，+0.8% 近战攻速（最高 Lv.25）",
			"core_features": [
				"嗜血虹吸：近战击杀立即回复 +12 HP 与 +10 护甲",
				"外骨骼装甲：基础生命 +40，常驻 25% 伤害减免",
				"右键格挡/重劈：按住右键减伤 65% 并强化下一次挥砍",
				"精通武士刀 / 消防斧 / 工业链锯三系高爆近战武器",
			],
			"preferred_categories": ["melee", "shotgun"],
			"talents": {
				3: [
					{"id": "bz_skirmisher", "name": "疾风步法", "desc": "移速 +20%，近战挥砍射程 +0.6m"},
					{"id": "bz_dreadnought", "name": "重装剑豪", "desc": "最大生命再 +55，常驻减伤升至 35%"},
				],
				7: [
					{"id": "bz_vampire", "name": "血刃汲取", "desc": "近战击杀回复升至 +20 HP / +15 护甲"},
					{"id": "bz_butcher", "name": "断钢斩铁", "desc": "近战伤害 +30%，无视 40% 重甲抗性"},
				],
				12: [
					{"id": "bz_parry_fury", "name": "格挡反击", "desc": "右键架势后 4s 内攻速 +30% 与伤害 +25%"},
					{"id": "bz_shock_cleave", "name": "震地横斩", "desc": "近战命中必定硬直重甲并扩大横扫扇面"},
				],
				18: [
					{"id": "bz_smash", "name": "爆头断首", "desc": "近战爆头倍率再 +50%，对 Boss 增伤 +25%"},
					{"id": "bz_frenzy", "name": "链锯狂潮", "desc": "近战攻速 +25%，链锯燃油消耗减半"},
				],
				25: [
					{"id": "bz_spartan", "name": "斯巴达时刻", "desc": "Overclock 期间近战全实时高速挥砍且 +50% 伤害"},
					{"id": "bz_immortal", "name": "不灭战躯", "desc": "每波一次致命伤触发 35 HP 锁血与全屏击退"},
				],
			},
		},
		"freelancer": {
			"id": "freelancer", "name": "自由佣兵", "name_en": "Freelancer",
			"color": Color(0.65, 0.48, 1.0), "signature_weapon": "tactical_carbine_pistol",
			"tagline": "全武器跨职通才与赏金经济（KF2 Survivalist × Payday Jack-of-All-Trades）",
			"level_passive_desc": "每级：+0.6% 全武器伤害，+0.8% 换弹速度（最高 Lv.25）",
			"core_features": [
				"全武器通才：所有 24 把武器介于本职专精与非本职之间（无重度惩罚！）",
				"赏金猎手：击杀现金 +18%，军火商全品类再享 -8% 折扣",
				"万金油战术带：开局与上限 +1 手雷，全武器换弹 +12%",
				"全能脉冲副手：精准点射且右键自带自救微针（+22 HP）",
			],
			"preferred_categories": ["sidearm", "smg", "ar", "shotgun", "sniper", "launcher", "melee"],
			"talents": {
				3: [
					{"id": "fl_tactical_reload", "name": "快拔通才", "desc": "全武器换弹再 +20%，移速 +10%"},
					{"id": "fl_heavy_armor", "name": "佣兵重甲", "desc": "最大护甲 +35，开局自带满护甲"},
				],
				7: [
					{"id": "fl_medic_lite", "name": "兼职军医", "desc": "呼吸回血提速至 4s/+6 HP/s，注射器冷却 -25%"},
					{"id": "fl_bounty", "name": "黑市佣金", "desc": "击杀现金再 +25%，爆头额外掉落双倍赏金"},
				],
				12: [
					{"id": "fl_weapon_master", "name": "兵器专家", "desc": "跨职武器适配率提升至 92%，全武器伤害 +12%"},
					{"id": "fl_ordnance", "name": "弹药库", "desc": "全武器弹匣与备弹 +25%，手雷上限 +2"},
				],
				18: [
					{"id": "fl_crit_focus", "name": "弱点通晓", "desc": "全武器爆头倍率 +25%，穿透 +1.5"},
					{"id": "fl_survivor", "name": "绝境求生", "desc": "常驻 12% 闪避与 15% 爆炸/火焰抗性"},
				],
				25: [
					{"id": "fl_overdrive", "name": "战术宗师", "desc": "Overdrive 持续延长至 12s，期间全武器 +30% 伤害"},
					{"id": "fl_midas", "name": "黄金佣兵", "desc": "波次通关额外奖励 +$500，1000:1 核心兑换额外 +15%"},
				],
			},
		},
		"engineer": {
			"id": "engineer", "name": "堡垒机工", "name_en": "Fortress Engineer",
			"color": Color(1.0, 0.70, 0.14), "signature_weapon": "rivet_wrench_gun",
			"tagline": "可部署自律机枪塔群与火力协同阵地（TF2 Engineer × Payday Sentry）",
			"level_passive_desc": "每级：+1.5% 炮塔伤害，+1% 炮塔生命与备弹（最高 Lv.25）",
			"core_features": [
				"[Q] 部署自律机枪塔：最多同时架设 2 座双管机枪塔（360°索敌自动开火）",
				"气动铆钉扳手枪：[右键] 远程修理/补弹/超频炮塔，或标记敌机令全塔集火 +35%",
				"工事协同：身处炮塔 7m 范围内常驻 +15% 装填与 +10% 减伤",
				"炮塔击杀同步计入你的现金、经验与 Overclock 充能",
			],
			"preferred_categories": ["sidearm", "ar", "shotgun"],
			"talents": {
				3: [
					{"id": "eng_swarm_rack", "name": "三联微塔阵", "desc": "最大炮塔上限增至 3 座，[Q] 部署冷却缩短 30%"},
					{"id": "eng_heavy_bastion", "name": "重装堡垒炮", "desc": "炮塔生命 +65%、单发伤害 +45%、备弹 +35% 并附带穿甲"},
				],
				7: [
					{"id": "eng_ammo_fabricator", "name": "弹药再生仪", "desc": "靠近炮塔 7m 内获得 +20% 换弹/+15% 射速，每 5s 回复 5% 备弹"},
					{"id": "eng_tesla_coil", "name": "电弧防御塔", "desc": "炮塔每 4 发自动释放链式闪电跳跃 2 名敌机并附加硬直"},
				],
				12: [
					{"id": "eng_auto_repair", "name": "纳米自修甲", "desc": "炮塔自动每秒回复 +10 HP 与 +2 发备弹，并吸引周围敌机火力"},
					{"id": "eng_rocket_pod", "name": "微型导弹巢", "desc": "炮塔每 6 发齐射一枚 3.8m 范围高爆微型火箭弹"},
				],
				18: [
					{"id": "eng_shrapnel_destruct", "name": "过载自毁核", "desc": "炮塔损毁或被替换时触发 7.5m EMP 自爆（320 伤 + 2.5s 僵直）"},
					{"id": "eng_kill_link", "name": "猎杀协同网", "desc": "玩家击杀为全塔补充 +15% 弹药；炮塔击杀赐予你 +5 护甲"},
				],
				25: [
					{"id": "eng_overdrive_protocol", "name": "全塔超频协议", "desc": "Overclock / 极速狂飙期间所有炮塔无限弹药且射速翻倍 +40% 伤"},
					{"id": "eng_aegis_dome", "name": "宙斯盾防线", "desc": "炮塔展开 6.5m 护盾力场：领域内减伤 -25% 并持续 +8 HP/s 自愈"},
				],
			},
		},
		"strider": {
			"id": "strider", "name": "暴走万步王", "name_en": "Pedometer Strider",
			"color": Color(1.0, 0.24, 0.68), "signature_weapon": "selfie_power_stick",
			"tagline": "【打破世界观】日行万步微信霸榜！靠走路印钞回血与高速震地踩爆机核",
			"level_passive_desc": "每级：+0.8% 移速，+1.5% 步威与动能增伤（最高 Lv.25）",
			"core_features": [
				"计步印钞机：每走满 100 步自动领 +$25 步数红包、+5 HP、+4 护甲与 +8% OC",
				"速度即正义：基础移速 +18%，武器与步威伤害随当前瞬时移动速度线性飙升",
				"[Q] 暴走打卡爆发：消耗至多 300 步，+45% 移速 5s 并按步数炸出 7m 健步震荡波",
				"专属自拍杆：[右键] 朋友圈闪光灯爆破；搭配【广场舞低音炮】声波横扫全场",
			],
			"preferred_categories": ["sidearm", "smg", "ar", "melee"],
			"talents": {
				3: [
					{"id": "str_carbon_shoes", "name": "碳板竞速跑鞋", "desc": "【移速流】基础移速 +22%、疾跑再 +18%、跳跃 +20%，且疾跑可开火"},
					{"id": "str_heavy_anklets", "name": "负重沙袋暴走", "desc": "【步威流】每步行 4m 自动释放 5.5m 震地冲击波（65 伤+硬直，走路清怪！）"},
				],
				7: [
					{"id": "str_aerodynamic", "name": "破风滑步", "desc": "【移速流】移速超过 9.5 m/s 时常驻 +28% 闪避与 +25% 射速/换弹"},
					{"id": "str_step_bounty", "name": "万步红包翻倍", "desc": "【步威/资源】每 100 步奖励升至 +$60 / +10 HP / +8 护甲并自动补 20% 弹匣"},
				],
				12: [
					{"id": "str_momentum_gun", "name": "多普勒动能弹", "desc": "【移速转威力】每 1 m/s 实时移速提供 +4.5% 全武器伤害与 +1.5 穿透"},
					{"id": "str_earthquake_stride", "name": "广场舞震地步", "desc": "【步威流】震地步范围扩至 8.0m、基础伤升至 130 且无视 40% 重甲"},
				],
				18: [
					{"id": "str_turbo_cardio", "name": "极限心率200", "desc": "【移速流】每次击杀 +8% 移速 5s（最多 5 层=+40%）并立得 +120 步"},
					{"id": "str_sonic_ram", "name": "人肉战车撞击", "desc": "【步威流】高速掠过敌机 2.4m 内直接撞飞造成 90×速度倍率 动能伤害并回 +8 护甲"},
				],
				25: [
					{"id": "str_flash_god", "name": "闪电侠·十万步", "desc": "【终极移速】超频/狂飙期间移速再 +60%、闪避 55%、计步效率翻 3 倍！"},
					{"id": "str_ten_thousand_nova", "name": "微信榜一核爆", "desc": "【终极步威】每累计 500 步自动降下 12m 金色冠军奖杯冲击波（420 伤 +$150）"},
				],
			},
		},
	}

static func get_perk(perk_id: String) -> Dictionary:
	var all := get_all_perks()
	return all.get(perk_id, all["medic"])

static func has_talent(selected_talents: Array, talent_id: String) -> bool:
	return selected_talents.has(talent_id)

static func compute_perk_modifiers(
	perk_id: String,
	perk_level: int,
	selected_talents: Array,
	meta_bonuses: Dictionary = {},
	prestige_rank: int = 0
) -> Dictionary:
	var lv: int = clampi(perk_level, 1, MAX_PERK_LEVEL)
	var lv_steps: int = lv - 1
	var p_info := get_prestige_info(prestige_rank)
	var relic_lv: int = int(meta_bonuses.get("class_relic_lv", 0))

	var mods := {
		"perk_id": perk_id,
		"perk_level": lv,
		"prestige_rank": int(p_info["rank"]),
		"max_hp": 100.0 + float(meta_bonuses.get("bonus_hp", 0.0)),
		"max_armor": 100.0 + float(meta_bonuses.get("bonus_armor", 0.0)),
		"start_armor": 40.0 + float(meta_bonuses.get("bonus_start_armor", 0.0)),
		"start_cash_bonus": int(p_info["start_cash_bonus"]),
		"bonus_grenades": int(p_info["bonus_grenades"]),
		"free_starter_barrel": int(p_info["free_starter_barrel"]),
		"free_starter_mag": int(p_info["free_starter_mag"]),
		"move_speed_mult": 1.0 + float(meta_bonuses.get("move_speed_bonus", 0.0)),
		"reload_speed_mult": 1.0 + float(meta_bonuses.get("reload_speed_bonus", 0.0)),
		"reserve_ammo_mult": 1.0 + float(meta_bonuses.get("reserve_ammo_bonus", 0.0)),
		"trader_discount": float(meta_bonuses.get("trader_discount", 0.0)),
		"ammo_discount": 0.0,
		"cash_gain_mult": 1.0,
		"damage_mult": 1.0 + float(p_info["dmg_bonus"]),
		"headshot_mult_bonus": float(p_info["apex_hs_bonus"]),
		"fire_rate_mult": 1.0,
		"mag_size_mult": 1.0,
		"penetration_bonus": 0.0,
		"shotgun_spread_mult": 1.0,
		"shotgun_extra_pellets": 0,
		"explosive_damage_mult": 1.0,
		"explosive_radius_mult": 1.0,
		"self_explosive_mult": 1.0,
		"explosive_fire_resist": 0.0,
		"flat_damage_resist": 0.0,
		"heal_dealt_mult": 1.0,
		"heal_received_mult": 1.0,
		"syringe_cd_mult": 1.0,
		"regen_delay_bonus": 0.0,
		"regen_hps_override": 0.0,
		"inspire_enabled": false,
		"inspire_armor": 0.0,
		"inspire_speed_bonus": 0.0,
		"inspire_fire_rate_bonus": 0.0,
		"second_wind_heal": 0.0,
		"grinder_hps": 0.0,
		"grinder_max_stacks": 0,
		"burn_dmg_vuln": 0.0,
		"burn_duration_mult": 1.0,
		"burn_dps_mult": 1.0,
		"burn_explode_chance": 0.0,
		"burn_explode_dmg_mult": 1.0,
		"anarchist_enabled": false,
		"anarchist_armor_gain": 0.0,
		"anarchist_cd": 1.5,
		"dodge_base": 0.0,
		"dodge_sprint_bonus": 0.0,
		"rack_em_up_max": 0,
		"rack_em_up_dmg": 0.0,
		"oc_gain_mult": 1.0 + float(p_info["oc_bonus"]),
		"oc_player_speed_factor": 0.65,
		"oc_max_extensions": 0,
		"overdrive_duration": 8.0,
		"stoic_ratio": 0.0,
		"stoic_duration": 6.0,
		"stoic_purge_heal_ratio": 0.5,
		"reactive_shockwave": false,
		"graze_ratio": 0.0,
		"graze_radius": 0.0,
		"reveal_stealth_and_hp": false,
		"focus_dmg_bonus": 0.0,
		"focus_recoil_mult": 1.0,
		"armor_pierce_ratio": 0.0,
		"cluster_munitions": false,
		"acid_dart_debuff": false,
		"biosurge_aura": false,
		"symbiotic_kill_heal": 0.0,
		"melee_kill_heal": 0.0,
		"melee_kill_armor": 0.0,
		"melee_range_bonus": 0.0,
		"melee_dmg_mult": 1.0,
		"melee_speed_mult": 1.0,
		"melee_parry_resist": 0.0,
		"hybrid_mastery_ratio": 0.0,
		"sprint_shoot": false,
		"ammo_save_on_hs": 0.0,
		# Engineer turret modifiers
		"turret_enabled": false,
		"turret_max_count": 0,
		"turret_deploy_cd": 10.0,
		"turret_dmg_mult": 1.0,
		"turret_hp_mult": 1.0,
		"turret_ammo_mult": 1.0,
		"turret_fire_rate_mult": 1.0,
		"turret_armor_pierce": 0.0,
		"turret_tesla": false,
		"turret_rockets": false,
		"turret_auto_repair": false,
		"turret_shrapnel": false,
		"turret_kill_link": false,
		"turret_ammo_fab": false,
		"turret_aegis_dome": false,
		"turret_overdrive_proto": false,
		# Strider kinetic locomotion modifiers
		"strider_enabled": false,
		"sprint_speed_bonus": 0.0,
		"jump_vel_mult": 1.0,
		"step_gain_mult": 1.0,
		"step_cash_per_100": 25,
		"step_hp_per_100": 5.0,
		"step_armor_per_100": 4.0,
		"step_mag_refill": 0.0,
		"stride_stomp_enabled": false,
		"stride_stomp_dist": 4.0,
		"stride_stomp_radius": 5.5,
		"stride_stomp_dmg": 65.0,
		"stride_stomp_pierce": 0.15,
		"stride_speed_dmg_per_ms": 0.02,
		"stride_aero_dodge": 0.0,
		"stride_aero_rate": 0.0,
		"stride_cardio_kill_speed": 0.0,
		"stride_sonic_ram": false,
		"stride_flash_god": false,
		"stride_nova_500": false,
		"talents": selected_talents,
	}

	match perk_id:
		"medic":
			mods["max_hp"] += lv_steps * 1.0
			mods["reload_speed_mult"] += lv_steps * 0.008
			mods["heal_dealt_mult"] += 0.35
			mods["heal_received_mult"] += 0.30
			mods["syringe_cd_mult"] *= 0.55
			mods["regen_delay_bonus"] = -float(relic_lv) * 0.25
			mods["inspire_enabled"] = true
			mods["inspire_armor"] = 10.0
			mods["inspire_speed_bonus"] = 0.20
			mods["second_wind_heal"] = 35.0
			if has_talent(selected_talents, "med_triage"):
				mods["heal_dealt_mult"] += 0.25; mods["syringe_cd_mult"] *= 0.85
			if has_talent(selected_talents, "med_acid"): mods["acid_dart_debuff"] = true
			if has_talent(selected_talents, "med_overheal"): mods["inspire_armor"] += 8.0
			if has_talent(selected_talents, "med_adrenaline"):
				mods["inspire_speed_bonus"] = 0.30; mods["inspire_fire_rate_bonus"] = 0.15
			if has_talent(selected_talents, "med_biosurge"): mods["biosurge_aura"] = true
			if has_talent(selected_talents, "med_cleanse"): mods["flat_damage_resist"] += 0.10
			if has_talent(selected_talents, "med_symbiotic"): mods["symbiotic_kill_heal"] = 4.0
			if has_talent(selected_talents, "med_swift"):
				mods["move_speed_mult"] += 0.12; mods["reload_speed_mult"] += 0.20
			if has_talent(selected_talents, "med_phoenix"): mods["second_wind_heal"] = 65.0

		"pyro":
			mods["max_hp"] += lv_steps * 1.0
			mods["reserve_ammo_mult"] += lv_steps * 0.01
			mods["explosive_fire_resist"] = 0.55
			mods["self_explosive_mult"] = 0.35
			mods["burn_dmg_vuln"] = 0.30
			mods["burn_explode_chance"] = 0.30
			mods["burn_duration_mult"] = 1.0 + float(relic_lv) * 0.10
			mods["burn_explode_dmg_mult"] = 1.0 + float(relic_lv) * 0.10
			mods["grinder_hps"] = 2.0
			mods["grinder_max_stacks"] = 3
			if has_talent(selected_talents, "pyro_napalm"):
				mods["burn_duration_mult"] *= 1.60; mods["burn_dps_mult"] = 1.25
			if has_talent(selected_talents, "pyro_thermite"): mods["armor_pierce_ratio"] = 0.35
			if has_talent(selected_talents, "pyro_blastsuit"):
				mods["explosive_fire_resist"] = 0.75; mods["flat_damage_resist"] += 0.10
			if has_talent(selected_talents, "pyro_grinder_plus"):
				mods["grinder_hps"] = 3.5; mods["grinder_max_stacks"] = 4
			if has_talent(selected_talents, "pyro_chain"):
				mods["burn_explode_chance"] = 0.65; mods["burn_explode_dmg_mult"] *= 1.40
			if has_talent(selected_talents, "pyro_fuel"): mods["mag_size_mult"] += 0.35

		"breacher":
			mods["max_armor"] += lv_steps * 1.5
			mods["reload_speed_mult"] += lv_steps * 0.008
			mods["anarchist_enabled"] = true
			mods["anarchist_armor_gain"] = 6.0 + float(relic_lv) * 1.5
			mods["anarchist_cd"] = 1.5
			mods["penetration_bonus"] = 1.5 + float(relic_lv) * 0.3
			mods["shotgun_spread_mult"] = 0.75
			mods["ammo_discount"] = 0.20
			if has_talent(selected_talents, "br_choke"): mods["shotgun_spread_mult"] *= 0.70
			if has_talent(selected_talents, "br_salvo"): mods["shotgun_extra_pellets"] += 2
			if has_talent(selected_talents, "br_blitz"):
				mods["anarchist_cd"] = 0.9; mods["anarchist_armor_gain"] += 3.0
			if has_talent(selected_talents, "br_fortress"):
				mods["max_armor"] += 35.0; mods["flat_damage_resist"] += 0.12
			if has_talent(selected_talents, "br_pierce"): mods["penetration_bonus"] += 2.0
			if has_talent(selected_talents, "br_bash"): mods["melee_dmg_mult"] = 2.5
			if has_talent(selected_talents, "br_scavenger"): mods["reserve_ammo_mult"] += 0.30
			if has_talent(selected_talents, "br_barrage"):
				mods["fire_rate_mult"] += 0.25; mods["reload_speed_mult"] += 0.25

		"phantom":
			mods["move_speed_mult"] += lv_steps * 0.005
			mods["reload_speed_mult"] += lv_steps * 0.008
			mods["dodge_base"] = 0.22 + float(relic_lv) * 0.015
			mods["dodge_sprint_bonus"] = 0.15
			mods["overdrive_duration"] = 8.0 + float(relic_lv) * 0.5
			mods["rack_em_up_max"] = 5
			mods["rack_em_up_dmg"] = 0.10
			mods["oc_gain_mult"] += 0.50
			mods["oc_player_speed_factor"] = 0.92
			if has_talent(selected_talents, "ph_sneaky"): mods["dodge_base"] += 0.10
			if has_talent(selected_talents, "ph_quickdraw"):
				mods["fire_rate_mult"] += 0.20; mods["reload_speed_mult"] += 0.20
			if has_talent(selected_talents, "ph_fanning"): mods["rack_em_up_max"] = 7
			if has_talent(selected_talents, "ph_akimbo"): mods["mag_size_mult"] += 0.30
			if has_talent(selected_talents, "ph_momentum"): mods["sprint_shoot"] = true

		"demo":
			mods["max_hp"] += lv_steps * 1.0
			mods["reserve_ammo_mult"] += lv_steps * 0.01
			mods["stoic_ratio"] = 0.50
			mods["stoic_duration"] = 6.0
			mods["stoic_purge_heal_ratio"] = 0.50 + float(relic_lv) * 0.04
			mods["explosive_damage_mult"] = 1.35
			mods["explosive_radius_mult"] = 1.35 + float(relic_lv) * 0.06
			mods["self_explosive_mult"] = 0.50
			mods["reactive_shockwave"] = true
			if has_talent(selected_talents, "dm_iron_liver"):
				mods["stoic_ratio"] = 0.65; mods["stoic_duration"] = 8.0
			if has_talent(selected_talents, "dm_shock"):
				mods["explosive_damage_mult"] *= 1.20; mods["explosive_radius_mult"] *= 1.20
			if has_talent(selected_talents, "dm_flask_cd"):
				mods["syringe_cd_mult"] *= 0.65; mods["stoic_purge_heal_ratio"] += 0.20
			if has_talent(selected_talents, "dm_cluster"): mods["cluster_munitions"] = true
			if has_talent(selected_talents, "dm_direct"): mods["armor_pierce_ratio"] = 0.30
			if has_talent(selected_talents, "dm_ammo"):
				mods["reserve_ammo_mult"] += 0.40; mods["reload_speed_mult"] += 0.20

		"marksman":
			mods["headshot_mult_bonus"] += lv_steps * 0.008
			mods["reload_speed_mult"] += lv_steps * 0.008
			mods["graze_ratio"] = 0.50
			mods["graze_radius"] = 2.0 + float(relic_lv) * 0.25
			mods["reveal_stealth_and_hp"] = true
			mods["oc_max_extensions"] = 3
			mods["focus_dmg_bonus"] = 0.25
			mods["focus_recoil_mult"] = maxf(0.30, 0.60 - float(relic_lv) * 0.04)
			if has_talent(selected_talents, "mk_graze_plus"):
				mods["graze_radius"] += 1.2; mods["graze_ratio"] = 0.75
			if has_talent(selected_talents, "mk_ammo_save"): mods["ammo_save_on_hs"] = 0.35
			if has_talent(selected_talents, "mk_focus_pro"): mods["focus_dmg_bonus"] = 0.40
			if has_talent(selected_talents, "mk_mobility"): mods["move_speed_mult"] += 0.10
			if has_talent(selected_talents, "mk_rack"):
				mods["rack_em_up_max"] = 4; mods["rack_em_up_dmg"] = 0.12
			if has_talent(selected_talents, "mk_armor_pierce"): mods["armor_pierce_ratio"] = 0.50
			if has_talent(selected_talents, "mk_oc_master"): mods["oc_max_extensions"] = 5
			if has_talent(selected_talents, "mk_rail_storm"): mods["penetration_bonus"] += 3.0

		"berserker":
			mods["max_hp"] += 40.0 + lv_steps * 2.0
			mods["flat_damage_resist"] += 0.25
			mods["melee_speed_mult"] += lv_steps * 0.008
			mods["melee_kill_heal"] = 12.0 + float(relic_lv) * 1.5
			mods["melee_kill_armor"] = 10.0
			mods["melee_range_bonus"] = float(relic_lv) * 0.16
			mods["melee_parry_resist"] = 0.65
			mods["oc_player_speed_factor"] = 0.85
			if has_talent(selected_talents, "bz_skirmisher"):
				mods["move_speed_mult"] += 0.20; mods["melee_range_bonus"] += 0.6
			if has_talent(selected_talents, "bz_dreadnought"):
				mods["max_hp"] += 55.0; mods["flat_damage_resist"] += 0.10
			if has_talent(selected_talents, "bz_vampire"):
				mods["melee_kill_heal"] += 8.0; mods["melee_kill_armor"] += 5.0
			if has_talent(selected_talents, "bz_butcher"):
				mods["melee_dmg_mult"] += 0.30; mods["armor_pierce_ratio"] = 0.40
			if has_talent(selected_talents, "bz_smash"):
				mods["headshot_mult_bonus"] += 0.50
			if has_talent(selected_talents, "bz_frenzy"):
				mods["melee_speed_mult"] += 0.25
			if has_talent(selected_talents, "bz_immortal"):
				mods["second_wind_heal"] = 35.0

		"freelancer":
			mods["damage_mult"] += 0.05 + lv_steps * 0.006
			mods["reload_speed_mult"] += 0.12 + lv_steps * 0.008 + float(relic_lv) * 0.03
			mods["hybrid_mastery_ratio"] = clampf(0.74 + float(relic_lv) * 0.03, 0.70, 0.94)
			mods["cash_gain_mult"] = 1.18
			mods["trader_discount"] += 0.08
			mods["bonus_grenades"] += 1
			if has_talent(selected_talents, "fl_tactical_reload"):
				mods["reload_speed_mult"] += 0.20; mods["move_speed_mult"] += 0.10
			if has_talent(selected_talents, "fl_heavy_armor"):
				mods["max_armor"] += 35.0; mods["start_armor"] = mods["max_armor"]
			if has_talent(selected_talents, "fl_medic_lite"):
				mods["regen_delay_bonus"] = -1.5; mods["regen_hps_override"] = 6.0; mods["syringe_cd_mult"] *= 0.75
			if has_talent(selected_talents, "fl_bounty"):
				mods["cash_gain_mult"] += 0.25
			if has_talent(selected_talents, "fl_weapon_master"):
				mods["hybrid_mastery_ratio"] = maxf(float(mods["hybrid_mastery_ratio"]), 0.92); mods["damage_mult"] += 0.12
			if has_talent(selected_talents, "fl_ordnance"):
				mods["mag_size_mult"] += 0.25; mods["reserve_ammo_mult"] += 0.25; mods["bonus_grenades"] += 2
			if has_talent(selected_talents, "fl_crit_focus"):
				mods["headshot_mult_bonus"] += 0.25; mods["penetration_bonus"] += 1.5
			if has_talent(selected_talents, "fl_survivor"):
				mods["dodge_base"] += 0.12; mods["explosive_fire_resist"] += 0.15
			if has_talent(selected_talents, "fl_overdrive"):
				mods["overdrive_duration"] = 12.0

		"engineer":
			mods["max_armor"] += 20.0
			mods["turret_enabled"] = true
			mods["turret_max_count"] = 2
			mods["turret_deploy_cd"] = 9.0
			mods["turret_dmg_mult"] = 1.0 + lv_steps * 0.015 + float(relic_lv) * 0.08
			mods["turret_hp_mult"] = 1.0 + lv_steps * 0.01 + float(relic_lv) * 0.12
			mods["turret_ammo_mult"] = 1.0 + lv_steps * 0.01 + float(relic_lv) * 0.12
			mods["reload_speed_mult"] += 0.10
			if has_talent(selected_talents, "eng_swarm_rack"):
				mods["turret_max_count"] = 3
				mods["turret_deploy_cd"] *= 0.70
			if has_talent(selected_talents, "eng_heavy_bastion"):
				mods["turret_hp_mult"] *= 1.65
				mods["turret_dmg_mult"] *= 1.45
				mods["turret_ammo_mult"] *= 1.35
				mods["turret_armor_pierce"] = 0.35
			if has_talent(selected_talents, "eng_ammo_fabricator"):
				mods["turret_ammo_fab"] = true
			if has_talent(selected_talents, "eng_tesla_coil"):
				mods["turret_tesla"] = true
			if has_talent(selected_talents, "eng_auto_repair"):
				mods["turret_auto_repair"] = true
			if has_talent(selected_talents, "eng_rocket_pod"):
				mods["turret_rockets"] = true
			if has_talent(selected_talents, "eng_shrapnel_destruct"):
				mods["turret_shrapnel"] = true
			if has_talent(selected_talents, "eng_kill_link"):
				mods["turret_kill_link"] = true
			if has_talent(selected_talents, "eng_overdrive_protocol"):
				mods["turret_overdrive_proto"] = true
			if has_talent(selected_talents, "eng_aegis_dome"):
				mods["turret_aegis_dome"] = true

		"strider":
			mods["strider_enabled"] = true
			mods["move_speed_mult"] += 0.18 + lv_steps * 0.008 + float(relic_lv) * 0.035
			mods["step_gain_mult"] = 1.0 + float(relic_lv) * 0.15
			mods["stride_stomp_dmg"] = 65.0 * (1.0 + lv_steps * 0.015 + float(relic_lv) * 0.15)
			mods["stride_speed_dmg_per_ms"] = 0.02 + lv_steps * 0.001
			mods["oc_player_speed_factor"] = 0.95
			if has_talent(selected_talents, "str_carbon_shoes"):
				mods["move_speed_mult"] += 0.22
				mods["sprint_speed_bonus"] = 0.18
				mods["jump_vel_mult"] = 1.20
				mods["sprint_shoot"] = true
			if has_talent(selected_talents, "str_heavy_anklets"):
				mods["stride_stomp_enabled"] = true
			if has_talent(selected_talents, "str_aerodynamic"):
				mods["stride_aero_dodge"] = 0.28
				mods["stride_aero_rate"] = 0.25
			if has_talent(selected_talents, "str_step_bounty"):
				mods["step_cash_per_100"] = 60
				mods["step_hp_per_100"] = 10.0
				mods["step_armor_per_100"] = 8.0
				mods["step_mag_refill"] = 0.20
			if has_talent(selected_talents, "str_momentum_gun"):
				mods["stride_speed_dmg_per_ms"] = 0.045 + lv_steps * 0.0015
				mods["penetration_bonus"] += 1.5
			if has_talent(selected_talents, "str_earthquake_stride"):
				mods["stride_stomp_enabled"] = true
				mods["stride_stomp_radius"] = 8.0
				mods["stride_stomp_dmg"] *= 2.0
				mods["stride_stomp_pierce"] = 0.40
			if has_talent(selected_talents, "str_turbo_cardio"):
				mods["stride_cardio_kill_speed"] = 0.08
			if has_talent(selected_talents, "str_sonic_ram"):
				mods["stride_sonic_ram"] = true
			if has_talent(selected_talents, "str_flash_god"):
				mods["stride_flash_god"] = true
			if has_talent(selected_talents, "str_ten_thousand_nova"):
				mods["stride_nova_500"] = true

	return mods
