class_name UnitState
extends RefCounted

var data: UnitData
var hp: int = 0
var mp: int = 0
var shield: int = 0
var grid_pos: Vector2i = Vector2i.ZERO
var has_acted: bool = false
var refreshed_this_turn: bool = false
var status_effects: Array[Dictionary] = []
var battle_weather_mods: Dictionary = {}


func _init(p_data: UnitData = null, p_pos: Vector2i = Vector2i.ZERO, p_hp: int = -1, p_mp: int = -1) -> void:
	data = p_data
	if data != null:
		var eff_hp: int = data.get_eff_max_hp()
		var eff_mp: int = data.get_eff_max_mp()
		hp = clampi(p_hp, 0, eff_hp) if p_hp >= 0 else eff_hp
		mp = clampi(p_mp, 0, eff_mp) if p_mp >= 0 else eff_mp
	grid_pos = p_pos


func is_alive() -> bool:
	return hp > 0


func is_ally() -> bool:
	return data != null and data.team == UnitData.Team.TEAM_ALLY


func reset_turn() -> void:
	has_acted = false
	refreshed_this_turn = false


func heal_hp(amount: int) -> int:
	if amount <= 0 or data == null or not is_alive():
		return 0
	var max_v: int = data.get_eff_max_hp()
	var old_hp: int = hp
	hp = mini(max_v, hp + amount)
	return hp - old_hp


func restore_mp(amount: int) -> int:
	if amount <= 0 or data == null:
		return 0
	var max_v: int = data.get_eff_max_mp()
	var old_mp: int = mp
	mp = mini(max_v, mp + amount)
	return mp - old_mp


func get_status_bonus(stat: String) -> int:
	var total: int = 0
	for s in status_effects:
		var stype: String = str(s.get("type", ""))
		var sval: int = int(s.get("value", 0))
		if stat == "atk" and stype == "atk_up":
			total += sval
		elif stat == "atk" and stype == "atk_down":
			total -= sval
		elif stat == "def" and stype == "def_up":
			total += sval
		elif stat == "def" and stype == "def_down":
			total -= sval
		elif stat == "spd" and stype == "spd_up":
			total += sval
		elif stat == "spd" and stype == "spd_down":
			total -= sval
	return total


func apply_status(s_type: String, val: int, turns: int) -> void:
	if s_type == "" or turns <= 0:
		return
	for s in status_effects:
		if str(s.get("type", "")) == s_type:
			s["value"] = maxi(int(s.get("value", 0)), val)
			s["turns"] = maxi(int(s.get("turns", 0)), turns)
			return
	status_effects.append({
		"type": s_type,
		"value": val,
		"turns": turns,
	})


func tick_statuses() -> void:
	var kept: Array[Dictionary] = []
	for s in status_effects:
		var rem: int = int(s.get("turns", 0)) - 1
		if rem > 0:
			s["turns"] = rem
			kept.append(s)
	status_effects = kept


func apply_turn_start_regen() -> int:
	if data == null or not is_alive():
		return 0
	var mp_regen: int = 1 + data.get_item_mp_regen() + int(battle_weather_mods.get("mp_regen", 0))
	var hp_regen: int = 0
	var sh_gain: int = 0
	for m in data.get_all_active_masteries():
		mp_regen += m.mp_regen_per_turn
		hp_regen += m.hp_regen_per_turn
		sh_gain += m.shield_per_turn
	for syn in data.get_active_synergies():
		var eff: Dictionary = syn.get("effects", {})
		mp_regen += int(eff.get("mp_regen_per_turn", 0))
		hp_regen += int(eff.get("hp_regen_per_turn", 0))
		sh_gain += int(eff.get("shield_per_turn", 0))
	if hp_regen > 0:
		heal_hp(hp_regen)
	if sh_gain > 0:
		shield = mini(24, maxi(shield, sh_gain) if shield >= sh_gain else shield + sh_gain)
	return restore_mp(mp_regen)


func get_status_tags() -> String:
	if status_effects.is_empty() and shield <= 0:
		return ""
	var tags: PackedStringArray = []
	if shield > 0:
		tags.append("盾+%d" % shield)
	for s in status_effects:
		var t: String = str(s.get("type", ""))
		var v: int = int(s.get("value", 0))
		var turns: int = int(s.get("turns", 0))
		match t:
			"atk_up":
				tags.append("攻+%d(%d)" % [v, turns])
			"def_up":
				tags.append("防+%d(%d)" % [v, turns])
			"def_down":
				tags.append("破甲-%d(%d)" % [v, turns])
			"spd_down":
				tags.append("迟滞-%d(%d)" % [v, turns])
			"spd_up":
				tags.append("速+%d(%d)" % [v, turns])
	return " ".join(tags)
