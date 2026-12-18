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

const SHOP_WEAPON_IDS: Array[String] = [
	"baton_std",
	"carbon_katana",
	"heavy_tonfa",
	"tactical_carbine",
	"longshot_rifle",
	"breach_launcher",
	"cyber_deck_v1",
	"trauma_kit_pro",
	"emp_gauntlet",
]

const SHOP_GEAR_IDS: Array[String] = [
	"kevlar_vest",
	"riot_exosuit",
	"stealth_jacket",
	"focus_chip",
	"sprint_boots",
	"battery_pack",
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


static func _make_equip(
	p_id: String,
	p_name: String,
	p_desc: String,
	p_type: int,
	p_rarity: int,
	p_price: int,
	p_cat: int = 0,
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
	it.item_type = p_type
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


static func get_item(id: String) -> ItemData:
	match id:
		# --- 便利店与药房常备补给 ---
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

		# --- 近身器材 ---
		"baton_std":
			return _make_equip("baton_std", "加厚巡逻橡胶棍", "[近身器材] ATK+2, DEF+1", ItemData.ItemType.WEAPON, ItemData.Rarity.COMMON, 90, JobData.WeaponCategory.MELEE, 0, 0, 0, 0, 2, 1)
		"carbon_katana":
			return _make_equip("carbon_katana", "比赛用碳纤竹剑", "[近身器材] ATK+4, SPD+2, 暴击+10%", ItemData.ItemType.WEAPON, ItemData.Rarity.RARE, 220, JobData.WeaponCategory.MELEE, 0, 0, 0, 0, 4, 0, 2, 0, 0, 0, 10)
		"heavy_tonfa":
			return _make_equip("heavy_tonfa", "实木重型练习刀", "[近身器材] ATK+5, DEF+3, HP+4", ItemData.ItemType.WEAPON, ItemData.Rarity.RARE, 260, JobData.WeaponCategory.MELEE, 0, 0, 4, 0, 5, 3)

		# --- 远程器材 ---
		"tactical_carbine":
			return _make_equip("tactical_carbine", "入门反曲训练弓", "[远程器材] 射程2-3 | ATK+3, 命中+5%", ItemData.ItemType.WEAPON, ItemData.Rarity.COMMON, 120, JobData.WeaponCategory.RANGED, 2, 3, 0, 0, 3, 0, 0, 0, 0, 5)
		"longshot_rifle":
			return _make_equip("longshot_rifle", "竞技复合长弓", "[远程器材] 射程2-4 | ATK+5, SKL+2, 暴击+12%", ItemData.ItemType.WEAPON, ItemData.Rarity.RARE, 280, JobData.WeaponCategory.RANGED, 2, 4, 0, 0, 5, 0, 0, 2, 0, 5, 12)
		"breach_launcher":
			return _make_equip("breach_launcher", "便携礼炮发射筒", "[远程器材] 射程1-2 | ATK+6, HP+3", ItemData.ItemType.WEAPON, ItemData.Rarity.RARE, 250, JobData.WeaponCategory.RANGED, 1, 2, 3, 0, 6)

		# --- 随身工具 ---
		"cyber_deck_v1":
			return _make_equip("cyber_deck_v1", "轻薄商务笔记本", "[随身工具] 射程1-2 | ATK+2, MP+6, 每回合回蓝+1", ItemData.ItemType.WEAPON, ItemData.Rarity.COMMON, 130, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 6, 2, 0, 0, 1, 0, 5, 0, 0, 1)
		"trauma_kit_pro":
			return _make_equip("trauma_kit_pro", "护士专用急救腰包", "[随身工具] 射程1-2 | ATK+2, SKL+3, MP+8", ItemData.ItemType.WEAPON, ItemData.Rarity.RARE, 230, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 8, 2, 0, 0, 3)
		"emp_gauntlet":
			return _make_equip("emp_gauntlet", "专业降噪数位板", "[随身工具] 射程1-2 | ATK+4, SPD+2, 命中+10%", ItemData.ItemType.WEAPON, ItemData.Rarity.RARE, 250, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 4, 4, 0, 2, 0, 0, 10)

		# --- 日常外衣（防具） ---
		"kevlar_vest":
			return _make_equip("kevlar_vest", "加厚帆布工装夹克", "[服饰] HP+4, DEF+2", ItemData.ItemType.ARMOR, ItemData.Rarity.COMMON, 110, 0, 0, 0, 4, 0, 0, 2)
		"riot_exosuit":
			return _make_equip("riot_exosuit", "定制防护骑行服", "[服饰] HP+8, DEF+4, ATK+1", ItemData.ItemType.ARMOR, ItemData.Rarity.RARE, 270, 0, 0, 0, 8, 0, 1, 4)
		"stealth_jacket":
			return _make_equip("stealth_jacket", "轻便防风冲锋衣", "[服饰] HP+3, DEF+2, SPD+2, 回避+12%", ItemData.ItemType.ARMOR, ItemData.Rarity.RARE, 240, 0, 0, 0, 3, 0, 0, 2, 2, 0, 0, 0, 0, 12)

		# --- 随身配饰 ---
		"focus_chip":
			return _make_equip("focus_chip", "防蓝光护目镜", "[配饰] SKL+2, 命中+12%, 暴击+8%", ItemData.ItemType.ACCESSORY, ItemData.Rarity.COMMON, 130, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 12, 8)
		"sprint_boots":
			return _make_equip("sprint_boots", "气垫马拉松跑鞋", "[配饰] MOV+1, SPD+2, 回避+8%", ItemData.ItemType.ACCESSORY, ItemData.Rarity.RARE, 260, 0, 0, 0, 0, 0, 0, 0, 2, 0, 1, 0, 0, 8)
		"battery_pack":
			return _make_equip("battery_pack", "大容量快充充电宝", "[配饰] MP+8, 每回合额外回蓝+2", ItemData.ItemType.ACCESSORY, ItemData.Rarity.COMMON, 150, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 2)

		# --- 头目限定纪念品 ---
		"boss_tyrant_gauntlet":
			return _make_equip("boss_tyrant_gauntlet", "★ 冠军签名真皮拳套", "[限定近身] ATK+7, HP+6, DEF+2 | 附带【冠军发力】", ItemData.ItemType.WEAPON, ItemData.Rarity.UNIQUE, 0, JobData.WeaponCategory.MELEE, 1, 1, 6, 0, 7, 2, 0, 0, 0, 10, 10, 0, 0, "heavy_caliber")
		"boss_neon_sniper":
			return _make_equip("boss_neon_sniper", "★ 省赛金奖手工竞技弓", "[限定远程] 射程2-4 | ATK+7, SKL+4, 暴击+18% | 附带【竞技校标】", ItemData.ItemType.WEAPON, ItemData.Rarity.UNIQUE, 0, JobData.WeaponCategory.RANGED, 2, 4, 0, 4, 7, 0, 1, 4, 0, 15, 18, 0, 0, "precision_optics")
		"boss_obsidian_coat":
			return _make_equip("boss_obsidian_coat", "★ 高定手工长款风衣", "[限定服饰] HP+10, DEF+5, 回避+15% | 附带【厚实防护】", ItemData.ItemType.ARMOR, ItemData.Rarity.UNIQUE, 0, 0, 0, 0, 10, 4, 0, 5, 1, 0, 0, 0, 0, 15, 0, "fortress_plate")
		"boss_aegis_core":
			return _make_equip("boss_aegis_core", "★ 金质城市荣誉勋章", "[限定工具] 射程1-3 | ATK+6, MP+12, SPD+3 | 附带【满格状态】", ItemData.ItemType.WEAPON, ItemData.Rarity.UNIQUE, 0, JobData.WeaponCategory.TACTICAL, 1, 3, 0, 12, 6, 1, 3, 2, 0, 12, 8, 0, 2, "overclock")
		"boss_syndicate_ring":
			return _make_equip("boss_syndicate_ring", "★ 限定机械计时腕表", "[限定配饰] ATK+3, DEF+2, SPD+3, MP+8, 回蓝+2 | 附带【稳健反击】", ItemData.ItemType.ACCESSORY, ItemData.Rarity.UNIQUE, 0, 0, 0, 0, 4, 8, 3, 2, 3, 2, 0, 8, 8, 8, 2, "counter_stance")
	return null


static func get_basic_weapon_id(weapon_category: int) -> String:
	match weapon_category:
		JobData.WeaponCategory.MELEE:
			return "baton_std"
		JobData.WeaponCategory.RANGED:
			return "tactical_carbine"
		JobData.WeaponCategory.TACTICAL:
			return "cyber_deck_v1"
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


static func get_shop_weapons() -> Array[ItemData]:
	var list: Array[ItemData] = []
	for id in SHOP_WEAPON_IDS:
		var it: ItemData = get_item(id)
		if it != null:
			list.append(it)
	return list


static func get_shop_armor_and_accessories() -> Array[ItemData]:
	var list: Array[ItemData] = []
	for id in SHOP_GEAR_IDS:
		var it: ItemData = get_item(id)
		if it != null:
			list.append(it)
	return list
