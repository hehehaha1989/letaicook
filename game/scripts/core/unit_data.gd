class_name UnitData
extends Resource

enum Team {
	TEAM_ALLY = 0,
	TEAM_ENEMY = 1,
}

@export var id: String = ""
@export var unit_name: String = ""
@export var job_name: String = ""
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
