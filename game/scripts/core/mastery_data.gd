class_name MasteryData
extends Resource

enum Trigger {
	TRIGGER_ALWAYS = 0,
	TRIGGER_ON_ATTACK = 1,
	TRIGGER_ON_DEFEND = 2,
	TRIGGER_ON_COUNTER = 3,
	TRIGGER_ON_KILL = 4,
}

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var trigger: int = Trigger.TRIGGER_ALWAYS
@export var atk_bonus: int = 0
@export var def_bonus: int = 0
@export var hit_bonus: int = 0
@export var crit_bonus: int = 0
@export var avo_bonus: int = 0
@export var spd_bonus: int = 0
@export var min_distance: int = 0
@export var refresh_on_kill: bool = false
@export var job_key: String = ""
@export var unlock_job_lv: int = 1
@export var dp_cost: int = 30
@export var mp_regen_per_turn: int = 0
@export var hp_regen_per_turn: int = 0
@export var shield_per_turn: int = 0
@export var mp_on_attack: int = 0
@export var mp_cost_reduction: int = 0
@export var heal_bonus_pct: int = 0
@export var lifesteal_pct: float = 0.0
@export var low_hp_atk_bonus: int = 0
@export var aoe_dmg_bonus: int = 0
@export var ignore_def_pct: float = 0.0
@export var credits_bonus_pct: int = 0
@export var bp_bonus_pct: int = 0
@export var tags: Array[String] = []
