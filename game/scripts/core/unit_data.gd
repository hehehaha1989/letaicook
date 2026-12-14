class_name UnitData
extends Resource

enum Team {
	TEAM_ALLY = 0,
	TEAM_ENEMY = 1,
}

const EXP_PER_LEVEL: int = 100

@export var id: String = ""
@export var unit_name: String = ""
@export var job_name: String = ""
@export var job_key: String = ""
@export var portrait_path: String = ""
@export var level: int = 1
@export var exp: int = 0
@export var team: int = Team.TEAM_ALLY
@export var max_hp: int = 20
@export var atk: int = 8
@export var def: int = 3
@export var spd: int = 7
@export var skl: int = 7
@export var move_range: int = 4
@export var min_attack_range: int = 1
@export var max_attack_range: int = 1
@export var visual_key: String = "unit_vanguard"
@export var masteries: Array[MasteryData] = []


func add_exp(amount: int) -> int:
	if amount <= 0:
		return 0
	exp += amount
	var levels_gained: int = 0
	while exp >= EXP_PER_LEVEL:
		exp -= EXP_PER_LEVEL
		level += 1
		levels_gained += 1
		match job_key:
			"vanguard":
				max_hp += 3
				atk += 1
				def += 1
			"striker":
				max_hp += 2
				atk += 1
				spd += 1
				skl += 1
			"sniper":
				max_hp += 2
				atk += 1
				skl += 1
				spd += 1
			_:
				max_hp += 2
				atk += 1
				def += 1
	return levels_gained
