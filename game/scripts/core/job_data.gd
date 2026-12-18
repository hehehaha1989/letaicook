class_name JobData
extends Resource

enum WeaponCategory {
	MELEE = 0,
	RANGED = 1,
	TACTICAL = 2,
}

@export var id: String = ""
@export var display_name: String = ""
@export var role_tag: String = ""
@export var description: String = ""
@export var lore_text: String = ""
@export var icon_path: String = ""
@export var accent_color: Color = Color(0.28, 0.72, 1.0)
@export var is_exclusive: bool = false
@export var exclusive_unit_id: String = ""
@export var weapon_category: int = WeaponCategory.MELEE
@export var move_range: int = 4
@export var min_attack_range: int = 1
@export var max_attack_range: int = 1
@export var bonus_hp: int = 0
@export var bonus_mp: int = 0
@export var bonus_atk: int = 0
@export var bonus_def: int = 0
@export var bonus_spd: int = 0
@export var bonus_skl: int = 0
@export var growth_stat: String = "atk"
@export var growth_bonuses: Dictionary = {}
@export var master_bonus_desc: String = ""
@export var master_bonus_stats: Dictionary = {}
@export var skill_ids: Array[String] = []
@export var mastery_ids: Array[String] = []


static func category_label(cat: int) -> String:
	match cat:
		WeaponCategory.MELEE:
			return "近身器材"
		WeaponCategory.RANGED:
			return "远程器材"
		WeaponCategory.TACTICAL:
			return "随身工具"
	return "未知"
