class_name SkillData
extends Resource

enum TargetType {
	ENEMY_SINGLE = 0,
	ENEMY_AOE = 1,
	ALLY_SINGLE = 2,
	SELF = 3,
	ALLY_ALL = 4,
}

enum EffectKind {
	DAMAGE = 0,
	HEAL = 1,
	BUFF = 2,
	DEBUFF = 3,
	REVIVE = 4,
}

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var job_key: String = ""
@export var unlock_job_lv: int = 1
@export var dp_cost: int = 25
@export var mp_cost: int = 4
@export var min_range: int = 1
@export var max_range: int = 1
@export var aoe_radius: int = 0
@export var target_type: int = TargetType.ENEMY_SINGLE
@export var effect_kind: int = EffectKind.DAMAGE
@export var power_mult: float = 1.3
@export var flat_power: int = 0
@export var hit_bonus: int = 0
@export var crit_bonus: int = 0
@export var ignore_def_pct: float = 0.0
@export var ignore_cover: bool = false
@export var no_counter: bool = false
@export var multi_hits: int = 1
@export var lifesteal_pct: float = 0.0
@export var status_effect: String = ""
@export var status_value: int = 0
@export var status_turns: int = 2
@export var mp_restore: int = 0
@export var shield_amount: int = 0
