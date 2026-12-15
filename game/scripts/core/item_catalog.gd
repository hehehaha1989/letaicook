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
		# --- Consumables ---
		"energy_drink":
			return _make_consumable("energy_drink", "活力能量饮", "单人回复 15 HP", 45, 15, 0)
		"medkit_pro":
			return _make_consumable("medkit_pro", "军用急救包", "单人大幅回复 32 HP", 95, 32, 0)
		"espresso_shot":
			return _make_consumable("espresso_shot", "浓缩黑咖啡", "单人回复 10 MP", 50, 0, 10)
		"neural_tonic":
			return _make_consumable("neural_tonic", "神经稳定剂", "单人大幅回复 22 MP", 110, 0, 22)
		"party_ration":
			return _make_consumable("party_ration", "野战联合补给", "全体我方回复 16 HP 与 8 MP", 150, 16, 8, false, true)
		"aed_patch":
			return _make_consumable("aed_patch", "应急除颤贴片", "复苏阵亡队友并恢复 22 HP（对存活者回复 22 HP）", 140, 22, 0, true, false)

		# --- Melee Weapons ---
		"baton_std":
			return _make_equip("baton_std", "制式防暴棍", "[近战] ATK+2, DEF+1", ItemData.ItemType.WEAPON, ItemData.Rarity.COMMON, 90, JobData.WeaponCategory.MELEE, 0, 0, 0, 0, 2, 1)
		"carbon_katana":
			return _make_equip("carbon_katana", "碳纤维武士刀", "[近战] ATK+4, SPD+2, 暴击+10%", ItemData.ItemType.WEAPON, ItemData.Rarity.RARE, 220, JobData.WeaponCategory.MELEE, 0, 0, 0, 0, 4, 0, 2, 0, 0, 0, 10)
		"heavy_tonfa":
			return _make_equip("heavy_tonfa", "镇暴电击拐", "[近战] ATK+5, DEF+3, HP+4", ItemData.ItemType.WEAPON, ItemData.Rarity.RARE, 260, JobData.WeaponCategory.MELEE, 0, 0, 4, 0, 5, 3)

		# --- Ranged Weapons ---
		"tactical_carbine":
			return _make_equip("tactical_carbine", "战术卡宾步枪", "[远程] 射程2-3 | ATK+3, 命中+5%", ItemData.ItemType.WEAPON, ItemData.Rarity.COMMON, 120, JobData.WeaponCategory.RANGED, 2, 3, 0, 0, 3, 0, 0, 0, 0, 5)
		"longshot_rifle":
			return _make_equip("longshot_rifle", "长弓狙击步枪", "[远程] 射程2-4 | ATK+5, SKL+2, 暴击+12%", ItemData.ItemType.WEAPON, ItemData.Rarity.RARE, 280, JobData.WeaponCategory.RANGED, 2, 4, 0, 0, 5, 0, 0, 2, 0, 5, 12)
		"breach_launcher":
			return _make_equip("breach_launcher", "破门榴弹枪", "[远程] 射程1-2 | ATK+6, HP+3", ItemData.ItemType.WEAPON, ItemData.Rarity.RARE, 250, JobData.WeaponCategory.RANGED, 1, 2, 3, 0, 6)

		# --- Tactical Weapons ---
		"cyber_deck_v1":
			return _make_equip("cyber_deck_v1", "霓虹入侵终端", "[战术] 射程1-2 | ATK+2, MP+6, 毎回合回蓝+1", ItemData.ItemType.WEAPON, ItemData.Rarity.COMMON, 130, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 6, 2, 0, 0, 1, 0, 5, 0, 0, 1)
		"trauma_kit_pro":
			return _make_equip("trauma_kit_pro", "高频诊疗箱", "[战术] 射程1-2 | ATK+2, SKL+3, MP+8", ItemData.ItemType.WEAPON, ItemData.Rarity.RARE, 230, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 8, 2, 0, 0, 3)
		"emp_gauntlet":
			return _make_equip("emp_gauntlet", "脉冲战术手套", "[战术] 射程1-2 | ATK+4, SPD+2, 命中+10%", ItemData.ItemType.WEAPON, ItemData.Rarity.RARE, 250, JobData.WeaponCategory.TACTICAL, 1, 2, 0, 4, 4, 0, 2, 0, 0, 10)

		# --- Universal Armor ---
		"kevlar_vest":
			return _make_equip("kevlar_vest", "轻型凯夫拉背心", "[防具] HP+4, DEF+2", ItemData.ItemType.ARMOR, ItemData.Rarity.COMMON, 110, 0, 0, 0, 4, 0, 0, 2)
		"riot_exosuit":
			return _make_equip("riot_exosuit", "重装防暴外骨骼", "[防具] HP+8, DEF+4, ATK+1", ItemData.ItemType.ARMOR, ItemData.Rarity.RARE, 270, 0, 0, 0, 8, 0, 1, 4)
		"stealth_jacket":
			return _make_equip("stealth_jacket", "夜影战术风衣", "[防具] HP+3, DEF+2, SPD+2, 回避+12%", ItemData.ItemType.ARMOR, ItemData.Rarity.RARE, 240, 0, 0, 0, 3, 0, 0, 2, 2, 0, 0, 0, 0, 12)

		# --- Universal Accessories ---
		"focus_chip":
			return _make_equip("focus_chip", "精密辅助瞄准镜", "[饰品] SKL+2, 命中+12%, 暴击+8%", ItemData.ItemType.ACCESSORY, ItemData.Rarity.COMMON, 130, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 12, 8)
		"sprint_boots":
			return _make_equip("sprint_boots", "磁悬浮战术靴", "[饰品] MOV+1, SPD+2, 回避+8%", ItemData.ItemType.ACCESSORY, ItemData.Rarity.RARE, 260, 0, 0, 0, 0, 0, 0, 0, 2, 0, 1, 0, 0, 8)
		"battery_pack":
			return _make_equip("battery_pack", "微型聚能电容", "[饰品] MP+8, 每回合额外回蓝+2", ItemData.ItemType.ACCESSORY, ItemData.Rarity.COMMON, 150, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 2)

		# --- Boss Unique Drops ---
		"boss_tyrant_gauntlet":
			return _make_equip("boss_tyrant_gauntlet", "★ 暴君液压拳套", "[唯一近战] ATK+7, HP+6, DEF+2 | 附带【大口径弹药】", ItemData.ItemType.WEAPON, ItemData.Rarity.UNIQUE, 0, JobData.WeaponCategory.MELEE, 1, 1, 6, 0, 7, 2, 0, 0, 0, 10, 10, 0, 0, "heavy_caliber")
		"boss_neon_sniper":
			return _make_equip("boss_neon_sniper", "★ 苍枭猎杀步枪", "[唯一远程] 射程2-4 | ATK+7, SKL+4, 暴击+18% | 附带【精密瞄具】", ItemData.ItemType.WEAPON, ItemData.Rarity.UNIQUE, 0, JobData.WeaponCategory.RANGED, 2, 4, 0, 4, 7, 0, 1, 4, 0, 15, 18, 0, 0, "precision_optics")
		"boss_obsidian_coat":
			return _make_equip("boss_obsidian_coat", "★ 黑曜防弹大衣", "[唯一防具] HP+10, DEF+5, 回避+15% | 附带【复合装甲】", ItemData.ItemType.ARMOR, ItemData.Rarity.UNIQUE, 0, 0, 0, 0, 10, 4, 0, 5, 1, 0, 0, 0, 0, 15, 0, "fortress_plate")
		"boss_aegis_core":
			return _make_equip("boss_aegis_core", "★ 奇点神经矩阵", "[唯一战术] 射程1-3 | ATK+6, MP+12, SPD+3 | 附带【神经超频】", ItemData.ItemType.WEAPON, ItemData.Rarity.UNIQUE, 0, JobData.WeaponCategory.TACTICAL, 1, 3, 0, 12, 6, 1, 3, 2, 0, 12, 8, 0, 2, "overclock")
		"boss_syndicate_ring":
			return _make_equip("boss_syndicate_ring", "★ 财阀权限指环", "[唯一饰品] ATK+3, DEF+2, SPD+3, MP+8, 回蓝+2 | 附带【反击架势】", ItemData.ItemType.ACCESSORY, ItemData.Rarity.UNIQUE, 0, 0, 0, 0, 4, 8, 3, 2, 3, 2, 0, 8, 8, 8, 2, "counter_stance")
	return null


static func get_rarity_tag(rarity: int) -> String:
	match rarity:
		ItemData.Rarity.COMMON:
			return "常规"
		ItemData.Rarity.RARE:
			return "精良"
		ItemData.Rarity.UNIQUE:
			return "独特★"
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
