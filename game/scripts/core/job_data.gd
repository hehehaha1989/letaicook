class_name JobData
extends Resource

enum WeaponCategory {
	MELEE = 0,
	RANGED = 1,
	TACTICAL = 2,
}

const MAX_JOB_LEVEL: int = 10
const PROMOTION_PARENT_JLV: int = 5
const PROMOTION_UNIT_LV: int = 3

@export var id: String = ""
@export var display_name: String = ""
@export var role_tag: String = ""
@export var description: String = ""
@export var lore_text: String = ""
@export var icon_path: String = ""
@export var accent_color: Color = Color(0.28, 0.72, 1.0)
@export var is_exclusive: bool = false
@export var exclusive_unit_id: String = ""
@export var tier: int = 1 # 1 = Base Job, 2 = Promoted Subclass
@export var parent_job_key: String = ""
@export var branch_job_keys: Array[String] = []
@export var weapon_family_key: String = ""
@export var unlock_req_parent_jlv: int = PROMOTION_PARENT_JLV
@export var unlock_req_unit_lv: int = PROMOTION_UNIT_LV
@export var unlock_dp_cost: int = 60
@export var max_job_level: int = MAX_JOB_LEVEL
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
@export var jlv5_bonus_desc: String = ""
@export var jlv5_bonus_stats: Dictionary = {}
@export var master_bonus_desc: String = ""
@export var master_bonus_stats: Dictionary = {}
@export var skill_ids: Array[String] = []
@export var mastery_ids: Array[String] = []


func is_promoted() -> bool:
	return tier >= 2


func get_weapon_family() -> String:
	if weapon_family_key != "":
		return weapon_family_key
	if parent_job_key != "":
		return parent_job_key
	return id


static func category_label(cat: int) -> String:
	match cat:
		WeaponCategory.MELEE:
			return "近身器材"
		WeaponCategory.RANGED:
			return "远程器材"
		WeaponCategory.TACTICAL:
			return "随身工具"
	return "未知"
