class_name ItemData
extends Resource

enum ItemType {
	CONSUMABLE = 0,
	WEAPON = 1,
	ARMOR = 2,
	ACCESSORY = 3,
}

enum Rarity {
	COMMON = 0,
	RARE = 1,
	UNIQUE = 2,
}

enum GenderReq {
	ANY = 0,
	MALE = 1,
	FEMALE = 2,
}

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var item_type: int = ItemType.CONSUMABLE
@export var rarity: int = Rarity.COMMON
@export var price: int = 50
@export var gear_tier: int = 1
@export var required_job_key: String = ""
@export var gender_req: int = GenderReq.ANY
@export var weapon_category: int = JobData.WeaponCategory.MELEE
@export var override_min_range: int = 0
@export var override_max_range: int = 0
@export var hp_bonus: int = 0
@export var mp_bonus: int = 0
@export var atk_bonus: int = 0
@export var def_bonus: int = 0
@export var spd_bonus: int = 0
@export var skl_bonus: int = 0
@export var mov_bonus: int = 0
@export var hit_bonus: int = 0
@export var crit_bonus: int = 0
@export var avo_bonus: int = 0
@export var mp_regen: int = 0
@export var bonus_mastery_id: String = ""
@export var heal_hp: int = 0
@export var heal_mp: int = 0
@export var revive: bool = false
@export var aoe_allies: bool = false


static func gender_label(req: int) -> String:
	match req:
		GenderReq.MALE:
			return "♂ 仅限男性"
		GenderReq.FEMALE:
			return "♀ 仅限女性"
	return "男女通用"


static func gender_short(req: int) -> String:
	match req:
		GenderReq.MALE:
			return "♂男"
		GenderReq.FEMALE:
			return "♀女"
	return "通用"


static func tier_label(t: int) -> String:
	match t:
		1:
			return "T1 入门"
		2:
			return "T2 进阶"
		3:
			return "T3 专业"
		4:
			return "T4 传世"
	return "T%d" % t


static func type_label(t: int) -> String:
	match t:
		ItemType.WEAPON:
			return "职业武器"
		ItemType.ARMOR:
			return "服饰"
		ItemType.ACCESSORY:
			return "配饰"
		ItemType.CONSUMABLE:
			return "补给"
	return "物品"


func get_sell_price() -> int:
	if rarity == Rarity.UNIQUE or price <= 0:
		return 0
	return maxi(10, int(round(float(price) * 0.5)))


func get_power_score() -> int:
	var score: int = 0
	score += atk_bonus * 12
	score += def_bonus * 10
	score += spd_bonus * 11
	score += skl_bonus * 9
	score += hp_bonus * 4
	score += mp_bonus * 4
	score += mov_bonus * 24
	score += hit_bonus
	score += crit_bonus
	score += avo_bonus
	score += mp_regen * 14
	if override_max_range > 0:
		score += override_max_range * 6
	if bonus_mastery_id != "":
		score += 35
	return score
