class_name GameStateData
extends Node

const MAX_MASTERY_SLOTS: int = 3
const SAVE_PATH: String = "user://project_vigil_save.json"

var credits: int = 150
var roster: Array[UnitData] = []
var unlocked_mastery_ids: Array[String] = []
var completed_mission_ids: Array[String] = []
var current_mission_id: String = "mission_01"
var last_notice: String = "欢迎回到事务所指挥终端。调整特质与训练后即可出击。"


func _ready() -> void:
	if not load_from_disk():
		reset_to_defaults(false)


func _init() -> void:
	# Ensure standalone test instances have valid defaults before entering tree.
	reset_to_defaults(false)


func _build_default_unit(
	p_id: String,
	p_name: String,
	p_job: String,
	hp: int,
	atk: int,
	def: int,
	spd: int,
	skl: int,
	mov: int,
	min_r: int,
	max_r: int,
	vkey: String,
	m_ids: Array[String]
) -> UnitData:
	var u := UnitData.new()
	u.id = p_id
	u.unit_name = p_name
	u.job_name = p_job
	u.team = UnitData.Team.TEAM_ALLY
	u.max_hp = hp
	u.atk = atk
	u.def = def
	u.spd = spd
	u.skl = skl
	u.move_range = mov
	u.min_attack_range = min_r
	u.max_attack_range = max_r
	u.visual_key = vkey
	var ms: Array[MasteryData] = []
	for mid in m_ids:
		var m: MasteryData = MasteryCatalog.get_mastery(mid)
		if m != null:
			ms.append(m)
	u.masteries = ms
	return u


func reset_to_defaults(delete_save: bool = false) -> void:
	credits = 150
	unlocked_mastery_ids = ["iron_guard", "momentum", "ambush_strike", "deadeye"]
	completed_mission_ids = []
	current_mission_id = "mission_01"
	last_notice = "欢迎回到事务所指挥终端。调整特质与训练后即可出击。"
	roster = [
		_build_default_unit("kyle_vanguard", "凯尔", "重装先锋", 28, 10, 7, 6, 7, 4, 1, 1, "unit_vanguard", ["iron_guard"]),
		_build_default_unit("linche_striker", "林澈", "疾风剑士", 22, 11, 4, 12, 11, 5, 1, 1, "unit_striker", ["momentum", "ambush_strike"]),
		_build_default_unit("suwan_sniper", "苏晚", "异能狙击手", 19, 12, 3, 9, 13, 4, 2, 3, "unit_sniper", ["deadeye"]),
	]
	if delete_save and FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)


func buy_mastery(mastery_id: String) -> bool:
	if unlocked_mastery_ids.has(mastery_id):
		return false
	var cost: int = MasteryCatalog.get_cost(mastery_id)
	if cost <= 0 or credits < cost:
		return false
	credits -= cost
	unlocked_mastery_ids.append(mastery_id)
	var m: MasteryData = MasteryCatalog.get_mastery(mastery_id)
	last_notice = "已购入特质【%s】（-%d 信用点）" % [m.display_name if m != null else mastery_id, cost]
	save_to_disk()
	return true


func equip_mastery(unit: UnitData, mastery_id: String) -> bool:
	if unit == null or not unlocked_mastery_ids.has(mastery_id):
		return false
	if unit.masteries.size() >= MAX_MASTERY_SLOTS:
		return false
	for existing in unit.masteries:
		if existing.id == mastery_id:
			return false
	var m: MasteryData = MasteryCatalog.get_mastery(mastery_id)
	if m == null:
		return false
	unit.masteries.append(m)
	last_notice = "%s 装配了特质【%s】" % [unit.unit_name, m.display_name]
	save_to_disk()
	return true


func unequip_mastery(unit: UnitData, mastery_id: String) -> bool:
	if unit == null:
		return false
	for i in range(unit.masteries.size()):
		if unit.masteries[i].id == mastery_id:
			var removed_name: String = unit.masteries[i].display_name
			unit.masteries.remove_at(i)
			last_notice = "%s 卸下了特质【%s】" % [unit.unit_name, removed_name]
			save_to_disk()
			return true
	return false


func get_training_cost(stat_type: String) -> int:
	match stat_type:
		"hp":
			return 100
		"atk":
			return 120
		"spd":
			return 120
	return 999999


func train_unit(unit: UnitData, stat_type: String) -> bool:
	if unit == null:
		return false
	var cost: int = get_training_cost(stat_type)
	if credits < cost:
		return false
	match stat_type:
		"hp":
			credits -= cost
			unit.max_hp += 3
			last_notice = "%s 完成体能强化：最大 HP +3" % unit.unit_name
		"atk":
			credits -= cost
			unit.atk += 1
			last_notice = "%s 完成火力强化：ATK +1" % unit.unit_name
		"spd":
			credits -= cost
			unit.spd += 1
			last_notice = "%s 完成机动强化：SPD +1" % unit.unit_name
		_:
			return false
	save_to_disk()
	return true


func complete_current_mission(reward_credits: int) -> void:
	credits += reward_credits
	if not completed_mission_ids.has(current_mission_id):
		completed_mission_ids.append(current_mission_id)
	last_notice = "上次任务凯旋！获得 +%d 信用点。" % reward_credits
	save_to_disk()


func save_to_disk() -> void:
	var roster_arr: Array = []
	for u in roster:
		var m_ids: Array = []
		for m in u.masteries:
			m_ids.append(m.id)
		roster_arr.append({
			"id": u.id,
			"max_hp": u.max_hp,
			"atk": u.atk,
			"def": u.def,
			"spd": u.spd,
			"skl": u.skl,
			"masteries": m_ids,
		})

	var payload: Dictionary = {
		"credits": credits,
		"unlocked_mastery_ids": unlocked_mastery_ids,
		"completed_mission_ids": completed_mission_ids,
		"current_mission_id": current_mission_id,
		"roster": roster_arr,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload, "\t"))


func load_from_disk() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var data: Dictionary = parsed

	reset_to_defaults(false)
	credits = int(data.get("credits", credits))
	current_mission_id = str(data.get("current_mission_id", current_mission_id))

	unlocked_mastery_ids.clear()
	for mid in data.get("unlocked_mastery_ids", []):
		unlocked_mastery_ids.append(str(mid))

	completed_mission_ids.clear()
	for cid in data.get("completed_mission_ids", []):
		completed_mission_ids.append(str(cid))

	var saved_roster: Array = data.get("roster", [])
	for entry in saved_roster:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var ed: Dictionary = entry
		var uid: String = str(ed.get("id", ""))
		for u in roster:
			if u.id == uid:
				u.max_hp = int(ed.get("max_hp", u.max_hp))
				u.atk = int(ed.get("atk", u.atk))
				u.def = int(ed.get("def", u.def))
				u.spd = int(ed.get("spd", u.spd))
				u.skl = int(ed.get("skl", u.skl))
				u.masteries.clear()
				for mid in ed.get("masteries", []):
					var m: MasteryData = MasteryCatalog.get_mastery(str(mid))
					if m != null:
						u.masteries.append(m)
				break
	return true
