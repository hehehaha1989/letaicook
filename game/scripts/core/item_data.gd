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

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var item_type: int = ItemType.CONSUMABLE
@export var rarity: int = Rarity.COMMON
@export var price: int = 50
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
