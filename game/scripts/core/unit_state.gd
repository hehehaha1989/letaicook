class_name UnitState
extends RefCounted

var data: UnitData
var hp: int = 0
var grid_pos: Vector2i = Vector2i.ZERO
var has_acted: bool = false
var refreshed_this_turn: bool = false


func _init(p_data: UnitData = null, p_pos: Vector2i = Vector2i.ZERO) -> void:
	data = p_data
	if data != null:
		hp = data.max_hp
	grid_pos = p_pos


func is_alive() -> bool:
	return hp > 0


func is_ally() -> bool:
	return data != null and data.team == UnitData.Team.TEAM_ALLY


func reset_turn() -> void:
	has_acted = false
	refreshed_this_turn = false
