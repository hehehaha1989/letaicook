class_name ItemCatalog
extends RefCounted

const SHOP_CONSUMABLE_IDS: Array[String] = [
	"energy_drink",
	"medkit_pro",
	"espresso_shot",
	"neural_tonic",
	"party_ration",
	"aed_patch",
]

# 10 base weapon families x 4 shop tiers (T1 入门 -> T2 进阶 -> T3 专业 -> T4 宗师神兵)
# Tier-2 promoted subclasses seamlessly inherit their parent job's weapon family!
const SHOP_WEAPON_IDS: Array[String] = [
	# 1. riot_guard family (防暴棍盾)
	"baton_std", "heavy_tonfa", "rg_titanium_baton", "rg_master_aegis",
	# 2. street_blade family (剑道竹剑)
	"sb_practice_shinai", "carbon_katana", "sb_master_bokuto", "sb_master_muramasa",
	# 3. tactical_sniper family (竞技长弓)
	"tactical_carbine", "longshot_rifle", "ts_olympic_bow", "ts_master_apollo",
	# 4. paramedic family (急诊医疗具)
	"pm_first_aid_pouch", "trauma_kit_pro", "pm_clinic_case", "pm_master_lifeline",
	# 5. netrunner family (移动开发终端)
	"cyber_deck_v1", "emp_gauntlet", "nr_workstation_pro", "nr_master_quantum",
	# 6. demolitionist family (舞台声光筒)
	"dm_confetti_tube", "breach_launcher", "dm_pyro_cannon", "dm_master_festival",
	# 7. street_brawler family (拳击格斗套)
	"brawler_wraps", "brawler_pro_gloves", "brawler_gold_gloves", "br_master_titan",
	# 8. fixer family (手冲咖啡器)
	"fx_pour_kettle", "fx_espresso_shaker", "fx_golden_portafilter", "fx_master_roast",
	# 9. drone_pilot family (航拍操控台 · 新增)
	"dp_mini_controller", "dp_pro_gimbal", "dp_cine_console", "dp_master_swarm",
	# 10. parkour_coach family (跑酷飞爪护具 · 新增)
	"pk_grip_gloves", "pk_carbon_grapnel", "pk_pro_parkour_kit", "pk_master_wings",
]

const UNIQUE_WEAPON_IDS: Array[String] = [
	"boss_tyrant_gauntlet",
	"boss_neon_sniper",
	"boss_aegis_core",
]

const SHOP_ARMOR_IDS: Array[String] = [
	# 男女通用 (ANY)
	"kevlar_vest",
	"stealth_jacket",
	"riot_exosuit",
	# ♂ 仅限男性 (MALE)
	"m_denim_vest",
	"m_tailored_suit",
	"m_dragon_coat",
	# ♀ 仅限女性 (FEMALE)
	"f_knit_cardigan",
	"f_trench_dress",
	"f_silk_evening",
]

const SHOP_ACCESSORY_IDS: Array[String] = [
	# 男女通用 (ANY)
	"focus_chip",
	"battery_pack",
	"sprint_boots",
	# ♂ 仅限男性 (MALE)
	"m_leather_belt",
	"m_chrono_watch",
	"m_tiger_pendant",
	# ♀ 仅限女性 (FEMALE)
	"f_pearl_earrings",
	"f_crystal_brooch",
	"f_moonlight_choker",
]

const SHOP_GEAR_IDS: Array[String] = [
	"kevlar_vest",
	"stealth_jacket",
	"riot_exosuit",
	"m_denim_vest",
	"m_tailored_suit",
	"m_dragon_coat",
	"f_knit_cardigan",
	"f_trench_dress",
	"f_silk_evening",
	"focus_chip",
	"battery_pack",
	"sprint_boots",
	"m_leather_belt",
	"m_chrono_watch",
	"m_tiger_pendant",
	"f_pearl_earrings",
	"f_crystal_brooch",
	"f_moonlight_choker",
]


static func _make_consumable(
	p_id: String,
	p_name: String,
	p_desc: String,
	p_price: int,
	p_hp: int,
	p_mp: int,
	p_revive: bool = false,
	p_aoe: bool = false
) -> ItemData:
	var it := ItemData.new()
	it.id = p_id
	it.display_name = p_name
	it.description = p_desc
	it.item_type = ItemData.ItemType.CONSUMABLE
	it.rarity = ItemData.Rarity.COMMON if p_price < 100 else ItemData.Rarity.RARE
	it.price = p_price
	it.heal_hp = p_hp
	it.heal_mp = p_mp
	it.revive = p_revive
	it.aoe_allies = p_aoe
	return it


static func _make_weapon(
	p_id: String,
	p_name: String,
	p_desc: String,
	p_job_key: String,
	p_tier: int,
	p_rarity: int,
	p_price: int,
	p_cat: int,
	p_min_r: int = 0,
	p_max_r: int = 0,
	p_hp: int = 0,
	p_mp: int = 0,
	p_atk: int = 0,
	p_def: int = 0,
	p_spd: int = 0,
	p_skl: int = 0,
	p_mov: int = 0,
	p_hit: int = 0,
	p_crit: int = 0,
	p_avo: int = 0,
	p_mp_regen: int = 0,
	p_mastery: String = ""
) -> ItemData:
	var it := ItemData.new()
	it.id = p_id
	it.display_name = p_name
	it.description = p_desc
	it.item_type = ItemData.ItemType.WEAPON
	it.required_job_key = p_job_key
	it.gear_tier = p_tier
	it.gender_req = ItemData.GenderReq.ANY
	it.rarity = p_rarity
	it.price = p_price
	it.weapon_category = p_cat
	it.override_min_range = p_min_r
	it.override_max_range = p_max_r
	it.hp_bonus = p_hp
	it.mp_bonus = p_mp
	it.atk_bonus = p_atk
	it.def_bonus = p_def
	it.spd_bonus = p_spd
	it.skl_bonus = p_skl
	it.mov_bonus = p_mov
	it.hit_bonus = p_hit
	it.crit_bonus = p_crit
	it.avo_bonus = p_avo
	it.mp_regen = p_mp_regen
	it.bonus_mastery_id = p_mastery
	return it


static func _make_gear(
	p_id: String,
	p_name: String,
	p_desc: String,
	p_type: int,
	p_tier: int,
	p_gender_req: int,
	p_rarity: int,
	p_price: int,
	p_hp: int = 0,
	p_mp: int = 0,
	p_atk: int = 0,
	p_def: int = 0,
	p_spd: int = 0,
	p_skl: int = 0,
	p_mov: int = 0,
	p_hit: int = 0,
	p_crit: int = 0,
	p_avo: int = 0,
	p_mp_regen: int = 0,
	p_mastery: String = ""
) -> ItemData:
	var it := ItemData.new()
	it.id = p_id
	it.display_name = p_name
	it.description = p_desc
	it.item_type = p_type
	it.gear_tier = p_tier
	it.gender_req = p_gender_req
	it.rarity = p_rarity
	it.price = p_price
	it.hp_bonus = p_hp
	it.mp_bonus = p_mp
	it.atk_bonus = p_atk
	it.def_bonus = p_def
	it.spd_bonus = p_spd
	it.skl_bonus = p_skl
	it.mov_bonus = p_mov
	it.hit_bonus = p_hit
	it.crit_bonus = p_crit
	it.avo_bonus = p_avo
	it.mp_regen = p_mp_regen
	it.bonus_mastery_id = p_mastery
	return it


static func get_item(id: String) -> ItemData:
	match id:
		# ======================================================================
		# 便利店与药房常备补给
		# ======================================================================
		"energy_drink":
			return _make_consumable("energy_drink", "冰镇运动饮料", "单人清爽回复 15 HP", 45, 15, 0)
		"medkit_pro":
			return _make_consumable("medkit_pro", "便携家用医药箱", "单人大幅回复 32 HP", 95, 32, 0)
		"espresso_shot":
			return _make_consumable("espresso_shot", "冰美式特浓咖啡", "单人提神回复 10 MP", 50, 0, 10)
		"neural_tonic":
			return _make_consumable("neural_tonic", "精品手冲挂耳包", "单人大幅回复 22 MP", 110, 0, 22)
		"party_ration":
			return _make_consumable("party_ration", "商店街豪华便当盒", "全体同伴共享回复 16 HP 与 8 MP", 150, 16, 8, false, true)
		"aed_patch":
			return _make_consumable("aed_patch", "迷你急救唤醒包", "唤醒倒地同伴并恢复 22 HP（对存活者回复 22 HP）", 140, 22, 0, true, false)

		# ======================================================================
		# 1. 社区安保队长 (riot_guard) — 防暴棍盾系 (T1 -> T2 -> T3)
		# ======================================================================
		"baton_std":
			return _make_weapon("baton_std", "加厚巡逻橡胶棍", "社区巡逻标配防滑棍：ATK+2, DEF+1", "riot_guard", 1, ItemData.Rarity.COMMON, 90, JobData.WeaponCategory.MELEE, 1, 1, 0, 0, 2, 1)
		"heavy_tonfa":
			return _make_weapon("heavy_tonfa", "实木重型防暴警棍", "加装臂护的实木重棍，攻守兼备：ATK+5, DEF+3, HP+4", "riot_guard", 2, ItemData.Rarity.RARE, 260, JobData.WeaponCategory.MELEE, 1, 1, 4, 0, 5, 3)
		"rg_titanium_baton":
			return _make_weapon("rg_titanium_baton", "钛金防暴盾棍套装", "警备博览会定制防暴套装，稳如泰山：ATK+7, DEF+5, HP+8, 命中+8%", "riot_guard", 3, ItemData.Rarity.RARE, 440, JobData.WeaponCategory.MELEE, 1, 1, 8, 0, 7, 5, 0, 0, 0, 8)
		"rg_master_aegis":
			return _make_weapon("rg_master_aegis", "晴空特勤·壁垒复合盾棍", "进阶宗师器材：ATK+10, DEF+7, HP+12, MP+4, 命中+12% | 附带【厚实防护】", "riot_guard", 4, ItemData.Rarity.RARE, 660, JobData.WeaponCategory.MELEE, 1, 1, 12, 4, 10, 7, 0, 0, 0, 12, 0, 0, 0, "fortress_plate")

		# ======================================================================
		# 2. 剑道社主将 (street_blade) — 剑道竹剑系 (T1 -> T2 -> T3)
		# ======================================================================
		"sb_practice_shinai":
			return _make_weapon("sb_practice_shinai", "白蜡木练习竹剑", "道场新人手顺竹剑，挥斩利落：ATK+2, SPD+1", "street_blade", 1, ItemData.Rarity.COMMON, 95, JobData.WeaponCategory.MELEE, 1, 1, 0, 0, 2, 0, 1)
		"carbon_katana":
			return _make_weapon("carbon_katana", "比赛用碳纤竹剑", "市赛规格超轻碳纤竹剑，破空出剑极快：ATK+4, SPD+2, 暴击+10%", "street_blade", 2, ItemData.Rarity.RARE, 220, JobData.WeaponCategory.MELEE, 1, 1, 0, 0, 4, 0, 2, 0, 0, 0, 10)
		"sb_master_bokuto":
			return _make_weapon("sb_master_bokuto", "黑檀铭文真传木刀", "百年道场师范手削重木刀，斩击凌厉：ATK+7, SPD+4, SKL+2, 暴击+16%", "street_blade", 3, ItemData.Rarity.RARE, 440, JobData.WeaponCategory.MELEE, 1, 1, 0, 0, 7, 0, 4, 2, 0, 6, 16)
		"sb_master_muramasa":
			return _make_weapon("sb_master_muramasa", "名工手打·星风居合剑", "进阶宗师器材：ATK+10, SPD+5, SKL+4, 命中+10%, 暴击+24% | 附带【满格状态】", "street_blade", 4, ItemData.Rarity.RARE, 660, JobData.WeaponCategory.MELEE, 1, 1, 0, 0, 10, 0, 5, 4, 0, 10, 24, 0, 0, "overclock")

		# ======================================================================
		# 3. 射箭馆教练 (tactical_sniper) — 竞技长弓系 (T1 -> T2 -> T3 -> T4)
		# ======================================================================
		"tactical_carbine":
			return _make_weapon("tactical_carbine", "入门反曲训练弓", "射程2-3 | 馆内常用入门反曲弓：ATK+3, 命中+5%", "tactical_sniper", 1, ItemData.Rarity.COMMON, 105, JobData.WeaponCategory.RANGED, 2, 3, 0, 0, 3, 0, 0, 0, 0, 5)
		"longshot_rifle":
			return _make_weapon("longshot_rifle", "竞技复合长弓", "射程2-4 | 滑轮省力竞技长弓，射程更远：ATK+5, SKL+2, 命中+8%, 暴击+12%", "tactical_sniper", 2, ItemData.Rarity.RARE, 260, JobData.WeaponCategory.RANGED, 2, 4, 0, 0, 5, 0, 0, 2, 0, 8, 12)
		"ts_olympic_bow":
			return _make_weapon("ts_olympic_bow", "碳翼世锦赛反曲弓", "射程2-4 | 全碳纤维减震竞技弓，指哪打哪：ATK+7, SKL+4, SPD+1, 命中+12%, 暴击+18%", "tactical_sniper", 3, ItemData.Rarity.RARE, 460, JobData.WeaponCategory.RANGED, 2, 4, 0, 0, 7, 0, 1, 4, 0, 12, 18)
		"ts_master_apollo":
			return _make_weapon("ts_master_apollo", "国手定制·逐日碳翼长弓", "射程2-4 | 进阶宗师长弓：ATK+10, SKL+6, SPD+2, MP+4, 命中+16%, 暴击+24%", "tactical_sniper", 4, ItemData.Rarity.RARE, 680, JobData.WeaponCategory.RANGED, 2, 4, 0, 4, 10, 0, 2, 6, 0, 16, 24)
		"boss_neon_sniper":
			return _make_weapon("boss_neon_sniper", "★ 省赛金奖手工竞技弓", "射程2-4 | 传世限定弓：ATK+9, SKL+5, SPD+2, MP+4, 命中+15%, 暴击+22% | 附带【竞技校标】", "tactical_sniper", 4, ItemData.Rarity.UNIQUE, 0, JobData.WeaponCategory.RANGED, 2, 4, 0, 4, 9, 0, 2, 5, 0, 15, 22, 0, 0, "precision_optics")

		# ======================================================================
		# 4. 急诊护士 (paramedic) — 急诊医疗具系 (T1 -> T2 -> T3)
		# ======================================================================
		"pm_first_aid_pouch":
			return _make_weapon("pm_first_aid_pouch", "便携医用急救包", "射程1-2 | 急诊科常备轻便急救包：ATK+2, MP+5, SKL+1", "paramedic", 1, ItemData.Rarity.COMMON, 90, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 5, 2, 0, 0, 1)
		"trauma_kit_pro":
			return _make_weapon("trauma_kit_pro", "护士专用急救腰包", "射程1-2 | 分仓齐全的速取护理腰包：ATK+3, SKL+3, MP+9, 每回合回蓝+1", "paramedic", 2, ItemData.Rarity.RARE, 230, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 9, 3, 0, 0, 3, 0, 4, 0, 0, 1)
		"pm_clinic_case":
			return _make_weapon("pm_clinic_case", "院长级移动诊疗箱", "射程1-2 | 急救室全套便携理疗箱：ATK+5, SKL+5, MP+14, HP+5, 每回合回蓝+2", "paramedic", 3, ItemData.Rarity.RARE, 420, JobData.WeaponCategory.TACTICAL, 1, 2, 5, 14, 5, 1, 0, 5, 0, 8, 0, 0, 2)
		"pm_master_lifeline":
			return _make_weapon("pm_master_lifeline", "白衣仁心·全能救护仪", "射程1-2 | 进阶宗师医疗具：ATK+7, SKL+7, MP+18, HP+8, DEF+2, 回蓝+3", "paramedic", 4, ItemData.Rarity.RARE, 640, JobData.WeaponCategory.TACTICAL, 1, 2, 8, 18, 7, 2, 1, 7, 0, 10, 0, 0, 3)

		# ======================================================================
		# 5. 全栈程序员 (netrunner) — 移动开发终端系 (T1 -> T2 -> T3 -> T4)
		# ======================================================================
		"cyber_deck_v1":
			return _make_weapon("cyber_deck_v1", "轻薄商务笔记本", "射程1-2 | 长续航日常开发本：ATK+2, MP+6, SKL+1, 命中+5%, 回蓝+1", "netrunner", 1, ItemData.Rarity.COMMON, 100, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 6, 2, 0, 0, 1, 0, 5, 0, 0, 1)
		"emp_gauntlet":
			return _make_weapon("emp_gauntlet", "客制化机械键盘终端", "射程1-2 | 热插拔铝坨坨便携终端，指令飞快：ATK+4, SPD+2, MP+9, 命中+10%, 回蓝+1", "netrunner", 2, ItemData.Rarity.RARE, 245, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 9, 4, 0, 2, 2, 0, 10, 0, 0, 1)
		"nr_workstation_pro":
			return _make_weapon("nr_workstation_pro", "双屏移动开发工作站", "射程1-3 | 折叠副屏旗舰本，远程调试无延迟：ATK+6, SKL+4, SPD+3, MP+14, 命中+12%, 回蓝+2", "netrunner", 3, ItemData.Rarity.RARE, 450, JobData.WeaponCategory.TACTICAL, 1, 3, 0, 14, 6, 0, 3, 4, 0, 12, 6, 0, 2)
		"nr_master_quantum":
			return _make_weapon("nr_master_quantum", "晴空智算·三屏旗舰终端", "射程1-3 | 进阶宗师终端：ATK+9, SKL+6, SPD+4, MP+18, 命中+16%, 回蓝+3", "netrunner", 4, ItemData.Rarity.RARE, 670, JobData.WeaponCategory.TACTICAL, 1, 3, 0, 18, 9, 1, 4, 6, 0, 16, 10, 0, 3)
		"boss_aegis_core":
			return _make_weapon("boss_aegis_core", "★ 金质城市极客超算本", "射程1-3 | 传世限定终端：ATK+8, MP+16, SPD+4, SKL+4, DEF+1, 命中+15%, 回蓝+3 | 附带【满格状态】", "netrunner", 4, ItemData.Rarity.UNIQUE, 0, JobData.WeaponCategory.TACTICAL, 1, 3, 0, 16, 8, 1, 4, 4, 0, 15, 10, 0, 3, "overclock")

		# ======================================================================
		# 6. 舞台特效师 (demolitionist) — 舞台声光筒系 (T1 -> T2 -> T3)
		# ======================================================================
		"dm_confetti_tube":
			return _make_weapon("dm_confetti_tube", "手持彩带礼炮筒", "射程1-2 | 庆典必备便携气动礼炮：ATK+3, HP+2", "demolitionist", 1, ItemData.Rarity.COMMON, 100, JobData.WeaponCategory.RANGED, 1, 2, 2, 0, 3)
		"breach_launcher":
			return _make_weapon("breach_launcher", "便携舞台气爆发射筒", "射程1-2 | 大口径高气压舞台特效筒：ATK+6, HP+4, MP+3", "demolitionist", 2, ItemData.Rarity.RARE, 250, JobData.WeaponCategory.RANGED, 1, 2, 4, 3, 6)
		"dm_pyro_cannon":
			return _make_weapon("dm_pyro_cannon", "音乐节压轴烟火炮", "射程1-2 | 演唱会级多管声光炮，震慑全场：ATK+9, HP+6, MP+6, 暴击+10%", "demolitionist", 3, ItemData.Rarity.RARE, 450, JobData.WeaponCategory.RANGED, 1, 2, 6, 6, 9, 1, 0, 0, 0, 6, 10)
		"dm_master_festival":
			return _make_weapon("dm_master_festival", "盛夏祭典·全息礼花阵列", "射程1-3 | 进阶宗师声光炮：ATK+12, HP+8, MP+10, SKL+3, 命中+10%, 暴击+16%", "demolitionist", 4, ItemData.Rarity.RARE, 670, JobData.WeaponCategory.RANGED, 1, 3, 8, 10, 12, 2, 0, 3, 0, 10, 16)

		# ======================================================================
		# 7. 拳击健身教练 (street_brawler) — 拳击格斗套系 (T1 -> T2 -> T3 -> T4)
		# ======================================================================
		"brawler_wraps":
			return _make_weapon("brawler_wraps", "棉质防震缠手绷带", "健身房常备吸汗缠手带，护腕增力：ATK+3, HP+2, SPD+1", "street_brawler", 1, ItemData.Rarity.COMMON, 95, JobData.WeaponCategory.MELEE, 1, 1, 2, 0, 3, 0, 1)
		"brawler_pro_gloves":
			return _make_weapon("brawler_pro_gloves", "俱乐部比赛真皮拳套", "牛皮手工缝制标准拳套，拳风凌厉：ATK+5, HP+5, SPD+2, 暴击+8%", "street_brawler", 2, ItemData.Rarity.RARE, 240, JobData.WeaponCategory.MELEE, 1, 1, 5, 0, 5, 1, 2, 0, 0, 0, 8)
		"brawler_gold_gloves":
			return _make_weapon("brawler_gold_gloves", "金腰带重磅拳击手套", "职业赛级配重真皮手套，重拳制敌：ATK+8, HP+8, DEF+2, SPD+3, 暴击+14%", "street_brawler", 3, ItemData.Rarity.RARE, 440, JobData.WeaponCategory.MELEE, 1, 1, 8, 0, 8, 2, 3, 0, 0, 5, 14)
		"br_master_titan":
			return _make_weapon("br_master_titan", "不败拳王·定制重击拳套", "进阶宗师拳套：ATK+11, HP+12, DEF+3, SPD+4, 命中+10%, 暴击+20%", "street_brawler", 4, ItemData.Rarity.RARE, 660, JobData.WeaponCategory.MELEE, 1, 1, 12, 0, 11, 3, 4, 0, 0, 10, 20)
		"boss_tyrant_gauntlet":
			return _make_weapon("boss_tyrant_gauntlet", "★ 冠军签名传世真皮拳套", "传世限定拳套：ATK+10, HP+10, DEF+3, SPD+2, 命中+10%, 暴击+15% | 附带【冠军发力】", "street_brawler", 4, ItemData.Rarity.UNIQUE, 0, JobData.WeaponCategory.MELEE, 1, 1, 10, 0, 10, 3, 2, 0, 0, 10, 15, 0, 0, "heavy_caliber")

		# ======================================================================
		# 8. 咖啡馆主理人 (fixer) — 手冲咖啡器具系 (T1 -> T2 -> T3)
		# ======================================================================
		"fx_pour_kettle":
			return _make_weapon("fx_pour_kettle", "不锈钢细口手冲壶", "射程1-2 | 控水精准的精品手冲壶：ATK+2, SPD+1, MP+5", "fixer", 1, ItemData.Rarity.COMMON, 95, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 5, 2, 0, 1)
		"fx_espresso_shaker":
			return _make_weapon("fx_espresso_shaker", "大师镀铜拉花雪克壶", "射程1-2 | 摇曳生姿的特调镀铜雪克壶：ATK+4, SPD+3, MP+8, 回避+8%", "fixer", 2, ItemData.Rarity.RARE, 235, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 8, 4, 0, 3, 1, 0, 0, 0, 8)
		"fx_golden_portafilter":
			return _make_weapon("fx_golden_portafilter", "意式金杯定制萃取手柄", "射程1-2 | 咖啡大赛金杯定制实木手柄：ATK+6, SPD+4, SKL+3, MP+12, 回避+12%, 回蓝+1", "fixer", 3, ItemData.Rarity.RARE, 430, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 12, 6, 0, 4, 3, 0, 6, 0, 12, 1)
		"fx_master_roast":
			return _make_weapon("fx_master_roast", "世界冠军·瑰夏金杯手冲组", "射程1-2 | 进阶宗师咖啡器：ATK+8, SPD+6, SKL+5, MP+16, 回避+16%, 回蓝+2", "fixer", 4, ItemData.Rarity.RARE, 650, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 16, 8, 0, 6, 5, 0, 10, 8, 16, 2)

		# ======================================================================
		# 9. 无人机摄影师 (drone_pilot) — 航拍操控台系 (T1 -> T4)
		# ======================================================================
		"dp_mini_controller":
			return _make_weapon("dp_mini_controller", "入门折叠航拍遥控器", "射程2-3 | 轻巧稳控的迷你航拍台：ATK+3, SKL+1, MP+4, 命中+6%", "drone_pilot", 1, ItemData.Rarity.COMMON, 100, JobData.WeaponCategory.RANGED, 2, 3, 0, 4, 3, 0, 0, 1, 0, 6)
		"dp_pro_gimbal":
			return _make_weapon("dp_pro_gimbal", "三轴云台高清图传台", "射程2-4 | 专业航拍双频图传操控台：ATK+5, SKL+3, SPD+1, MP+8, 命中+10%, 暴击+10%", "drone_pilot", 2, ItemData.Rarity.RARE, 250, JobData.WeaponCategory.RANGED, 2, 4, 0, 8, 5, 0, 1, 3, 0, 10, 10)
		"dp_cine_console":
			return _make_weapon("dp_cine_console", "电影级八旋翼指挥台", "射程2-4 | 影视航拍级碳纤维多机操控台：ATK+7, SKL+5, SPD+3, MP+12, 命中+14%, 暴击+16%, 回蓝+1", "drone_pilot", 3, ItemData.Rarity.RARE, 450, JobData.WeaponCategory.RANGED, 2, 4, 0, 12, 7, 0, 3, 5, 0, 14, 16, 0, 1)
		"dp_master_swarm":
			return _make_weapon("dp_master_swarm", "晴空天网·蜂群编队中枢", "射程2-4 | 进阶宗师操控台：ATK+10, SKL+7, SPD+4, MP+16, 命中+18%, 暴击+20%, 回蓝+2", "drone_pilot", 4, ItemData.Rarity.RARE, 670, JobData.WeaponCategory.RANGED, 2, 4, 0, 16, 10, 0, 4, 7, 0, 18, 20, 0, 2)

		# ======================================================================
		# 10. 街头跑酷教练 (parkour_coach) — 跑酷飞爪护具系 (T1 -> T4)
		# ======================================================================
		"pk_grip_gloves":
			return _make_weapon("pk_grip_gloves", "防滑抓墙跑酷手套", "街头跑酷入门防磨手套：ATK+2, SPD+2, 回避+6%", "parkour_coach", 1, ItemData.Rarity.COMMON, 95, JobData.WeaponCategory.MELEE, 1, 1, 0, 0, 2, 0, 2, 0, 0, 0, 0, 6)
		"pk_carbon_grapnel":
			return _make_weapon("pk_carbon_grapnel", "碳纤护腕与轻量飞爪", "高弹性极限跑酷护具：ATK+5, SPD+3, SKL+1, 暴击+10%, 回避+12%", "parkour_coach", 2, ItemData.Rarity.RARE, 240, JobData.WeaponCategory.MELEE, 1, 1, 0, 0, 5, 0, 3, 1, 0, 4, 10, 12)
		"pk_pro_parkour_kit":
			return _make_weapon("pk_pro_parkour_kit", "极限锦标赛全套护具", "国际跑酷赛定制碳板护具组：ATK+7, SPD+5, SKL+3, 暴击+16%, 回避+16%", "parkour_coach", 3, ItemData.Rarity.RARE, 440, JobData.WeaponCategory.MELEE, 1, 1, 4, 0, 7, 1, 5, 3, 0, 8, 16, 16)
		"pk_master_wings":
			return _make_weapon("pk_master_wings", "疾风之翼·城市飞跃套装", "进阶宗师护具：ATK+10, SPD+6, SKL+4, MOV+1, 暴击+20%, 回避+20% | 附带【灵巧闪身】", "parkour_coach", 4, ItemData.Rarity.RARE, 660, JobData.WeaponCategory.MELEE, 1, 1, 6, 0, 10, 2, 6, 4, 1, 10, 20, 20, 0, "evasive_step")

		# ======================================================================
		# 服饰 (ARMOR) — 区分 男女通用 / ♂ 仅限男性 / ♀ 仅限女性
		# ======================================================================
		"kevlar_vest":
			return _make_gear("kevlar_vest", "加厚帆布工装夹克", "[男女通用服饰] 结实耐穿的日常帆布夹克：HP+4, DEF+2", ItemData.ItemType.ARMOR, 1, ItemData.GenderReq.ANY, ItemData.Rarity.COMMON, 110, 4, 0, 0, 2)
		"stealth_jacket":
			return _make_gear("stealth_jacket", "轻便防风冲锋衣", "[男女通用服饰] 轻盈透气的高机动冲锋衣：HP+4, DEF+2, SPD+2, 回避+12%", ItemData.ItemType.ARMOR, 2, ItemData.GenderReq.ANY, ItemData.Rarity.RARE, 240, 4, 0, 0, 2, 2, 0, 0, 0, 0, 12)
		"riot_exosuit":
			return _make_gear("riot_exosuit", "定制防护骑行服", "[男女通用服饰] 护肘护肩俱全的重装机车服：HP+8, DEF+4, ATK+1", ItemData.ItemType.ARMOR, 2, ItemData.GenderReq.ANY, ItemData.Rarity.RARE, 270, 8, 0, 1, 4)
		"boss_obsidian_coat":
			return _make_gear("boss_obsidian_coat", "★ 高定手工长款风衣", "[男女通用限定服饰] HP+12, DEF+6, MP+4, SPD+1, 回避+15% | 附带【厚实防护】", ItemData.ItemType.ARMOR, 4, ItemData.GenderReq.ANY, ItemData.Rarity.UNIQUE, 0, 12, 4, 0, 6, 1, 0, 0, 0, 0, 15, 0, "fortress_plate")

		"m_denim_vest":
			return _make_gear("m_denim_vest", "硬朗牛仔机车马甲", "[♂ 仅限男性] 剪裁利落的复古丹宁男款马甲：HP+5, DEF+2, ATK+1", ItemData.ItemType.ARMOR, 1, ItemData.GenderReq.MALE, ItemData.Rarity.COMMON, 120, 5, 0, 1, 2)
		"m_tailored_suit":
			return _make_gear("m_tailored_suit", "横滨风定制修身西装", "[♂ 仅限男性] 气场十足的港城定制男装西服：HP+7, DEF+3, ATK+2, 暴击+6%", ItemData.ItemType.ARMOR, 2, ItemData.GenderReq.MALE, ItemData.Rarity.RARE, 260, 7, 0, 2, 3, 0, 0, 0, 0, 6)
		"m_dragon_coat":
			return _make_gear("m_dragon_coat", "暗纹刺绣男款皮大衣", "[♂ 仅限男性] 霸气外露的高级真皮长款大衣：HP+11, DEF+5, ATK+3, SPD+1", ItemData.ItemType.ARMOR, 3, ItemData.GenderReq.MALE, ItemData.Rarity.RARE, 440, 11, 0, 3, 5, 1)

		"f_knit_cardigan":
			return _make_gear("f_knit_cardigan", "学院风羊绒针织开衫", "[♀ 仅限女性] 温柔轻暖的日系女款针织开衫：HP+3, DEF+2, MP+5, 回避+6%", ItemData.ItemType.ARMOR, 1, ItemData.GenderReq.FEMALE, ItemData.Rarity.COMMON, 120, 3, 5, 0, 2, 0, 0, 0, 0, 0, 6)
		"f_trench_dress":
			return _make_gear("f_trench_dress", "高腰收身优雅风衣裙", "[♀ 仅限女性] 兼顾利落身法与气质的都市女装：HP+5, DEF+3, MP+8, SKL+2, 回避+12%", ItemData.ItemType.ARMOR, 2, ItemData.GenderReq.FEMALE, ItemData.Rarity.RARE, 260, 5, 8, 0, 3, 0, 2, 0, 0, 0, 12)
		"f_silk_evening":
			return _make_gear("f_silk_evening", "星河真丝礼服外套", "[♀ 仅限女性] 轻若无物的高定女款礼服外套：HP+8, DEF+4, MP+12, SKL+3, SPD+2, 回避+16%", ItemData.ItemType.ARMOR, 3, ItemData.GenderReq.FEMALE, ItemData.Rarity.RARE, 440, 8, 12, 0, 4, 2, 3, 0, 0, 0, 16)

		# ======================================================================
		# 随身配饰 (ACCESSORY) — 区分 男女通用 / ♂ 仅限男性 / ♀ 仅限女性
		# ======================================================================
		"focus_chip":
			return _make_gear("focus_chip", "防蓝光护目镜", "[男女通用配饰] 提神护眼防眩光眼镜：SKL+2, 命中+12%, 暴击+8%", ItemData.ItemType.ACCESSORY, 1, ItemData.GenderReq.ANY, ItemData.Rarity.COMMON, 130, 0, 0, 0, 0, 0, 2, 0, 12, 8)
		"battery_pack":
			return _make_gear("battery_pack", "大容量快充充电宝", "[男女通用配饰] 随时补电的随身续航神器：MP+8, 每回合额外回蓝+2", ItemData.ItemType.ACCESSORY, 1, ItemData.GenderReq.ANY, ItemData.Rarity.COMMON, 150, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 2)
		"sprint_boots":
			return _make_gear("sprint_boots", "气垫马拉松跑鞋", "[男女通用配饰] 碳板全掌气垫跑鞋：MOV+1, SPD+2, 回避+8%", ItemData.ItemType.ACCESSORY, 2, ItemData.GenderReq.ANY, ItemData.Rarity.RARE, 260, 0, 0, 0, 0, 2, 0, 1, 0, 0, 8)
		"boss_syndicate_ring":
			return _make_gear("boss_syndicate_ring", "★ 限定机械计时腕表", "[男女通用限定配饰] HP+4, MP+8, ATK+3, DEF+2, SPD+3, SKL+2, 命中/暴击/回避+8%, 回蓝+2 | 附带【稳健反击】", ItemData.ItemType.ACCESSORY, 4, ItemData.GenderReq.ANY, ItemData.Rarity.UNIQUE, 0, 4, 8, 3, 2, 3, 2, 0, 8, 8, 8, 2, "counter_stance")

		"m_leather_belt":
			return _make_gear("m_leather_belt", "植鞣牛皮战术腰带", "[♂ 仅限男性] 扎实承力的硬派男款皮带：HP+4, ATK+2, DEF+1", ItemData.ItemType.ACCESSORY, 1, ItemData.GenderReq.MALE, ItemData.Rarity.COMMON, 135, 4, 0, 2, 1)
		"m_chrono_watch":
			return _make_gear("m_chrono_watch", "钢带潜水机械男表", "[♂ 仅限男性] 精准走时的精钢表壳男表：ATK+3, DEF+2, SPD+2, 命中+10%", ItemData.ItemType.ACCESSORY, 2, ItemData.GenderReq.MALE, ItemData.Rarity.RARE, 275, 0, 0, 3, 2, 2, 0, 0, 10)
		"m_tiger_pendant":
			return _make_gear("m_tiger_pendant", "纯银猛虎徽章吊坠", "[♂ 仅限男性] 热血男儿最爱的手作银饰吊坠：HP+6, ATK+4, DEF+2, 暴击+14%", ItemData.ItemType.ACCESSORY, 3, ItemData.GenderReq.MALE, ItemData.Rarity.RARE, 430, 6, 0, 4, 2, 0, 0, 0, 0, 14)

		"f_pearl_earrings":
			return _make_gear("f_pearl_earrings", "淡水珍珠气质耳钉", "[♀ 仅限女性] 温润典雅的女款珍珠耳饰：MP+6, SKL+2, 回避+8%", ItemData.ItemType.ACCESSORY, 1, ItemData.GenderReq.FEMALE, ItemData.Rarity.COMMON, 135, 0, 6, 0, 0, 0, 2, 0, 0, 0, 8)
		"f_crystal_brooch":
			return _make_gear("f_crystal_brooch", "蓝宝石星芒胸针", "[♀ 仅限女性] 折射晴空微光的精致女款胸针：MP+10, SKL+3, SPD+2, 暴击+10%, 回蓝+1", ItemData.ItemType.ACCESSORY, 2, ItemData.GenderReq.FEMALE, ItemData.Rarity.RARE, 275, 0, 10, 0, 0, 2, 3, 0, 0, 10, 0, 1)
		"f_moonlight_choker":
			return _make_gear("f_moonlight_choker", "月光石丝绒颈链", "[♀ 仅限女性] 凝聚专注与灵气的女款限定颈饰：MP+14, SKL+4, SPD+3, 命中+12%, 回避+14%, 回蓝+2", ItemData.ItemType.ACCESSORY, 3, ItemData.GenderReq.FEMALE, ItemData.Rarity.RARE, 430, 0, 14, 0, 0, 3, 4, 0, 12, 0, 14, 2)
	return null


static func get_basic_weapon_id(job_key: String) -> String:
	var fam: String = JobCatalog.get_weapon_family_for_job(job_key)
	match fam:
		"riot_guard":
			return "baton_std"
		"street_blade":
			return "sb_practice_shinai"
		"tactical_sniper":
			return "tactical_carbine"
		"paramedic":
			return "pm_first_aid_pouch"
		"netrunner":
			return "cyber_deck_v1"
		"demolitionist":
			return "dm_confetti_tube"
		"street_brawler":
			return "brawler_wraps"
		"fixer":
			return "fx_pour_kettle"
		"drone_pilot":
			return "dp_mini_controller"
		"parkour_coach":
			return "pk_grip_gloves"
	return "baton_std"


static func get_rarity_tag(rarity: int) -> String:
	match rarity:
		ItemData.Rarity.COMMON:
			return "日用"
		ItemData.Rarity.RARE:
			return "精选"
		ItemData.Rarity.UNIQUE:
			return "限定★"
	return ""


static func get_shop_consumables() -> Array[ItemData]:
	var list: Array[ItemData] = []
	for id in SHOP_CONSUMABLE_IDS:
		var it: ItemData = get_item(id)
		if it != null:
			list.append(it)
	return list


static func get_shop_weapons(job_key_filter: String = "") -> Array[ItemData]:
	var fam_filter: String = JobCatalog.get_weapon_family_for_job(job_key_filter) if job_key_filter != "" else ""
	var list: Array[ItemData] = []
	for id in SHOP_WEAPON_IDS:
		var it: ItemData = get_item(id)
		if it != null:
			if fam_filter == "" or JobCatalog.get_weapon_family_for_job(it.required_job_key) == fam_filter:
				list.append(it)
	return list


static func get_weapons_for_job(job_key: String, include_unique: bool = true) -> Array[ItemData]:
	var fam: String = JobCatalog.get_weapon_family_for_job(job_key)
	var list: Array[ItemData] = get_shop_weapons(fam)
	if include_unique:
		for uid in UNIQUE_WEAPON_IDS:
			var it: ItemData = get_item(uid)
			if it != null and JobCatalog.get_weapon_family_for_job(it.required_job_key) == fam:
				list.append(it)
	list.sort_custom(func(a: ItemData, b: ItemData) -> bool:
		if a.gear_tier != b.gear_tier:
			return a.gear_tier < b.gear_tier
		return a.price < b.price
	)
	return list


static func get_shop_armors(gender_filter: int = -1) -> Array[ItemData]:
	var list: Array[ItemData] = []
	for id in SHOP_ARMOR_IDS:
		var it: ItemData = get_item(id)
		if it != null:
			if gender_filter < 0 or it.gender_req == gender_filter:
				list.append(it)
	return list


static func get_shop_accessories(gender_filter: int = -1) -> Array[ItemData]:
	var list: Array[ItemData] = []
	for id in SHOP_ACCESSORY_IDS:
		var it: ItemData = get_item(id)
		if it != null:
			if gender_filter < 0 or it.gender_req == gender_filter:
				list.append(it)
	return list


static func get_shop_armor_and_accessories() -> Array[ItemData]:
	var list: Array[ItemData] = []
	for id in SHOP_GEAR_IDS:
		var it: ItemData = get_item(id)
		if it != null:
			list.append(it)
	return list


static func get_equipped_item_for_slot(unit: UnitData, item_type: int) -> ItemData:
	if unit == null:
		return null
	var cur_id: String = ""
	match item_type:
		ItemData.ItemType.WEAPON:
			cur_id = unit.weapon_id
		ItemData.ItemType.ARMOR:
			cur_id = unit.armor_id
		ItemData.ItemType.ACCESSORY:
			cur_id = unit.accessory_id
	if cur_id == "":
		return null
	return get_item(cur_id)


static func can_unit_equip(unit: UnitData, item: ItemData) -> Dictionary:
	if unit == null or item == null or item.item_type == ItemData.ItemType.CONSUMABLE:
		return {"ok": false, "reason": "不可装备"}
	if item.item_type == ItemData.ItemType.WEAPON:
		if item.required_job_key != "":
			var unit_fam: String = JobCatalog.get_weapon_family_for_job(unit.job_key)
			var req_fam: String = JobCatalog.get_weapon_family_for_job(item.required_job_key)
			if unit_fam != req_fam:
				var req_jd: JobData = JobCatalog.get_job(req_fam)
				var jname: String = req_jd.display_name if req_jd != null else req_fam
				return {"ok": false, "reason": "限【%s系】职业" % jname}
		else:
			var jd: JobData = JobCatalog.get_job(unit.job_key)
			if jd != null and item.weapon_category != jd.weapon_category:
				return {"ok": false, "reason": "职业武器不符"}
	elif item.item_type == ItemData.ItemType.ARMOR or item.item_type == ItemData.ItemType.ACCESSORY:
		if item.gender_req != ItemData.GenderReq.ANY and item.gender_req != unit.gender:
			return {"ok": false, "reason": ItemData.gender_label(item.gender_req)}
	return {"ok": true, "reason": ""}


static func format_item_stats_brief(it: ItemData) -> String:
	if it == null:
		return "无"
	var parts: PackedStringArray = []
	if it.item_type == ItemData.ItemType.WEAPON and (it.override_min_range > 0 or it.override_max_range > 0):
		parts.append("射程%d-%d" % [maxi(1, it.override_min_range), maxi(1, it.override_max_range)])
	if it.atk_bonus != 0:
		parts.append("ATK%+d" % it.atk_bonus)
	if it.def_bonus != 0:
		parts.append("DEF%+d" % it.def_bonus)
	if it.hp_bonus != 0:
		parts.append("HP%+d" % it.hp_bonus)
	if it.mp_bonus != 0:
		parts.append("MP%+d" % it.mp_bonus)
	if it.spd_bonus != 0:
		parts.append("SPD%+d" % it.spd_bonus)
	if it.skl_bonus != 0:
		parts.append("SKL%+d" % it.skl_bonus)
	if it.mov_bonus != 0:
		parts.append("MOV%+d" % it.mov_bonus)
	if it.hit_bonus != 0:
		parts.append("命中%+d%%" % it.hit_bonus)
	if it.crit_bonus != 0:
		parts.append("暴击%+d%%" % it.crit_bonus)
	if it.avo_bonus != 0:
		parts.append("回避%+d%%" % it.avo_bonus)
	if it.mp_regen != 0:
		parts.append("回蓝%+d" % it.mp_regen)
	if it.bonus_mastery_id != "":
		var m: MasteryData = MasteryCatalog.get_mastery(it.bonus_mastery_id)
		if m != null:
			parts.append("附【%s】" % m.display_name)
	return " · ".join(parts) if not parts.is_empty() else it.description


static func compare_equip_for_unit(unit: UnitData, candidate: ItemData) -> Dictionary:
	var check: Dictionary = can_unit_equip(unit, candidate)
	var cur_item: ItemData = get_equipped_item_for_slot(unit, candidate.item_type) if (unit != null and candidate != null) else null
	var is_same: bool = (cur_item != null and candidate != null and cur_item.id == candidate.id)

	var stat_defs: Array[Dictionary] = [
		{"k": "atk", "lbl": "ATK", "w": 12, "suf": ""},
		{"k": "def", "lbl": "DEF", "w": 10, "suf": ""},
		{"k": "hp", "lbl": "HP", "w": 4, "suf": ""},
		{"k": "mp", "lbl": "MP", "w": 4, "suf": ""},
		{"k": "spd", "lbl": "SPD", "w": 11, "suf": ""},
		{"k": "skl", "lbl": "SKL", "w": 9, "suf": ""},
		{"k": "mov", "lbl": "MOV", "w": 24, "suf": ""},
		{"k": "hit", "lbl": "命中", "w": 1, "suf": "%"},
		{"k": "crit", "lbl": "暴击", "w": 1, "suf": "%"},
		{"k": "avo", "lbl": "回避", "w": 1, "suf": "%"},
		{"k": "mp_regen", "lbl": "回蓝", "w": 14, "suf": ""},
	]

	var deltas: Dictionary = {}
	var pills: Array[Dictionary] = []
	var up_cnt: int = 0
	var down_cnt: int = 0
	var net_score: int = 0

	if candidate != null:
		for sd in stat_defs:
			var k: String = str(sd["k"])
			var cand_v: int = _get_item_stat(candidate, k)
			var cur_v: int = _get_item_stat(cur_item, k) if cur_item != null else 0
			var d: int = cand_v - cur_v
			deltas[k] = d
			net_score += d * int(sd["w"])
			if d > 0:
				up_cnt += 1
				pills.append({
					"key": k,
					"label": "%s +%d%s ↑" % [str(sd["lbl"]), d, str(sd["suf"])],
					"delta": d,
					"dir": "up",
				})
			elif d < 0:
				down_cnt += 1
				pills.append({
					"key": k,
					"label": "%s %d%s ↓" % [str(sd["lbl"]), d, str(sd["suf"])],
					"delta": d,
					"dir": "down",
				})

		# Compare max weapon range if weapon
		if candidate.item_type == ItemData.ItemType.WEAPON:
			var jd: JobData = JobCatalog.get_job(unit.job_key) if unit != null else null
			var base_max_r: int = jd.max_attack_range if jd != null else 1
			var cand_max_r: int = candidate.override_max_range if candidate.override_max_range > 0 else base_max_r
			var cur_max_r: int = cur_item.override_max_range if (cur_item != null and cur_item.override_max_range > 0) else base_max_r
			var dr: int = cand_max_r - cur_max_r
			deltas["max_range"] = dr
			net_score += dr * 16
			if dr > 0:
				up_cnt += 1
				pills.append({"key": "max_range", "label": "射程 +%d ↑" % dr, "delta": dr, "dir": "up"})
			elif dr < 0:
				down_cnt += 1
				pills.append({"key": "max_range", "label": "射程 %d ↓" % dr, "delta": dr, "dir": "down"})

		# Compare attached mastery bonus
		var cand_has_m: int = 1 if candidate.bonus_mastery_id != "" else 0
		var cur_has_m: int = 1 if (cur_item != null and cur_item.bonus_mastery_id != "") else 0
		if cand_has_m > cur_has_m:
			up_cnt += 1
			net_score += 35
			pills.append({"key": "mastery", "label": "附带特质 ↑", "delta": 1, "dir": "up"})
		elif cand_has_m < cur_has_m:
			down_cnt += 1
			net_score -= 35
			pills.append({"key": "mastery", "label": "失特质 ↓", "delta": -1, "dir": "down"})

	var trend: String = "same"
	var arrow: String = "="
	if up_cnt > 0 and down_cnt == 0:
		trend = "up"
		arrow = "↑"
	elif down_cnt > 0 and up_cnt == 0:
		trend = "down"
		arrow = "↓"
	elif up_cnt > 0 and down_cnt > 0:
		if net_score > 0:
			trend = "mixed_up"
			arrow = "↑"
		elif net_score < 0:
			trend = "mixed_down"
			arrow = "↓"
		else:
			trend = "mixed"
			arrow = "↕"

	return {
		"can_equip": bool(check["ok"]),
		"reason": str(check["reason"]),
		"current_item": cur_item,
		"is_same_item": is_same,
		"deltas": deltas,
		"up_count": up_cnt,
		"down_count": down_cnt,
		"net_score": net_score,
		"trend": trend,
		"arrow": arrow,
		"summary_pills": pills,
	}


static func _get_item_stat(it: ItemData, k: String) -> int:
	if it == null:
		return 0
	match k:
		"atk":
			return it.atk_bonus
		"def":
			return it.def_bonus
		"hp":
			return it.hp_bonus
		"mp":
			return it.mp_bonus
		"spd":
			return it.spd_bonus
		"skl":
			return it.skl_bonus
		"mov":
			return it.mov_bonus
		"hit":
			return it.hit_bonus
		"crit":
			return it.crit_bonus
		"avo":
			return it.avo_bonus
		"mp_regen":
			return it.mp_regen
	return 0


static func get_party_equip_info(roster: Array[UnitData], candidate: ItemData) -> Dictionary:
	var equip_now: Array[Dictionary] = []
	var switch_job_units: Array[UnitData] = []
	var req_jd: JobData = null
	if candidate != null and candidate.item_type == ItemData.ItemType.WEAPON and candidate.required_job_key != "":
		req_jd = JobCatalog.get_job(candidate.required_job_key)

	for u in roster:
		if candidate == null:
			continue
		var cmp: Dictionary = compare_equip_for_unit(u, candidate)
		if bool(cmp["can_equip"]):
			equip_now.append({
				"unit": u,
				"comparison": cmp,
			})
		elif candidate.item_type == ItemData.ItemType.WEAPON and candidate.required_job_key != "":
			if JobCatalog.can_unit_use_job(u.id, candidate.required_job_key):
				switch_job_units.append(u)

	return {
		"equip_now": equip_now,
		"switch_job_units": switch_job_units,
		"job_data": req_jd,
	}
