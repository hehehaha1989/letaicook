extends Node

## Autoload SaveManager — persists Vault Cores, Global Meta, Unique Class Relics,
## Perk XP/Levels (1..25), Prestige Ranks (0..5), Talent picks & FPS Settings.

signal save_updated

var save_path: String = "user://kf_arena_save.json"

var selected_perk: String = "medic"
var selected_map: String = "foundry_atrium"
var selected_difficulty: String = "standard"
var selected_mode: String = "standard_5w"

var mouse_sensitivity: float = 1.0
var camera_fov: float = 80.0
var master_volume: float = 0.85
var show_damage_numbers: bool = true

var vault_cores: int = 4
var total_runs: int = 0
var total_kills: int = 0
var best_wave: int = 0

var perk_xp: Dictionary = {}
var perk_level: Dictionary = {}
var perk_prestige: Dictionary = {}
var perk_talents: Dictionary = {}
var global_meta_levels: Dictionary = {}
var class_relic_levels: Dictionary = {}

func _ready() -> void:
	_init_defaults()
	load_save()

func _notification(what: int) -> void:
	if DisplayServer.get_name() != "headless" and (what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED):
		write_save()

func _exit_tree() -> void:
	if DisplayServer.get_name() != "headless":
		write_save()

func _init_defaults() -> void:
	perk_xp.clear()
	perk_level.clear()
	perk_prestige.clear()
	perk_talents.clear()
	class_relic_levels.clear()
	for pid in PerkCatalog.PERK_ORDER:
		perk_xp[pid] = 0
		perk_level[pid] = 1
		perk_prestige[pid] = 0
		perk_talents[pid] = {}
		class_relic_levels[pid] = 0
	global_meta_levels.clear()
	for gid in MetaCatalog.GLOBAL_ORDER:
		global_meta_levels[gid] = 0

func load_save() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var d: Dictionary = parsed
	selected_perk = String(d.get("selected_perk", "medic"))
	if not PerkCatalog.PERK_ORDER.has(selected_perk):
		selected_perk = "medic"
	selected_map = String(d.get("selected_map", "foundry_atrium"))
	if not MapCatalog.MAP_ORDER.has(selected_map):
		selected_map = "foundry_atrium"
	selected_difficulty = String(d.get("selected_difficulty", "standard"))
	selected_mode = String(d.get("selected_mode", "standard_5w"))
	mouse_sensitivity = clampf(float(d.get("mouse_sensitivity", 1.0)), 0.3, 3.0)
	camera_fov = clampf(float(d.get("camera_fov", 80.0)), 65.0, 108.0)
	master_volume = clampf(float(d.get("master_volume", 0.85)), 0.0, 1.0)
	show_damage_numbers = bool(d.get("show_damage_numbers", true))
	_apply_audio_volume()
	vault_cores = int(d.get("vault_cores", 4))
	total_runs = int(d.get("total_runs", 0))
	total_kills = int(d.get("total_kills", 0))
	best_wave = int(d.get("best_wave", 0))

	var saved_xp: Dictionary = d.get("perk_xp", {})
	var saved_pr: Dictionary = d.get("perk_prestige", {})
	var saved_talents: Dictionary = d.get("perk_talents", {})
	var saved_relics: Dictionary = d.get("class_relic_levels", {})
	var migrated_any: bool = false
	for pid in PerkCatalog.PERK_ORDER:
		var xp_val: int = maxi(0, int(saved_xp.get(pid, 0)))
		perk_xp[pid] = xp_val
		perk_level[pid] = PerkCatalog.level_from_xp(xp_val)
		perk_prestige[pid] = clampi(int(saved_pr.get(pid, 0)), 0, PerkCatalog.MAX_PRESTIGE)
		var t_raw = saved_talents.get(pid, {})
		if typeof(t_raw) == TYPE_DICTIONARY:
			var mig := _migrate_and_validate_talents(pid, t_raw as Dictionary)
			perk_talents[pid] = mig["clean"]
			if bool(mig["changed"]):
				migrated_any = true
		else:
			perk_talents[pid] = {}
		class_relic_levels[pid] = clampi(int(saved_relics.get(pid, 0)), 0, 5)

	var saved_gm: Dictionary = d.get("global_meta_levels", {})
	for gid in MetaCatalog.GLOBAL_ORDER:
		global_meta_levels[gid] = clampi(int(saved_gm.get(gid, 0)), 0, 10)

	if migrated_any:
		write_save()

func _migrate_and_validate_talents(pid: String, raw_map: Dictionary) -> Dictionary:
	# Build lookup: talent_id -> true current tier in PerkCatalog (auto-rehomes legacy 2/4/6/8/10 keys!)
	var perk := PerkCatalog.get_perk(pid)
	var talents_by_tier: Dictionary = perk.get("talents", {})
	var id_to_tier: Dictionary = {}
	for t_key in talents_by_tier.keys():
		var t_int: int = int(t_key)
		for opt in talents_by_tier[t_key]:
			id_to_tier[String(opt["id"])] = str(t_int)

	var clean: Dictionary = {}
	var changed: bool = false
	# Pass 1: preserve valid entries already stored under current tier keys
	for tier in PerkCatalog.TALENT_TIERS:
		var k := str(tier)
		if raw_map.has(k):
			var cid := String(raw_map[k])
			if id_to_tier.get(cid, "") == k:
				clean[k] = cid
			else:
				changed = true
	# Pass 2: rescue any legacy/mismatched tier keys (e.g. V3 "2"/"4"/"6"/"8"/"10") into their true current tier
	for old_k in raw_map.keys():
		var old_k_str := String(old_k)
		var cid := String(raw_map[old_k])
		if id_to_tier.has(cid):
			var true_k: String = String(id_to_tier[cid])
			if not clean.has(true_k):
				clean[true_k] = cid
				changed = true
			elif old_k_str != true_k:
				changed = true
		else:
			changed = true
	if clean.size() != raw_map.size():
		changed = true
	return {"clean": clean, "changed": changed}

func write_save() -> void:
	var payload := {
		"version": 3,
		"selected_perk": selected_perk,
		"selected_map": selected_map,
		"selected_difficulty": selected_difficulty,
		"selected_mode": selected_mode,
		"mouse_sensitivity": mouse_sensitivity,
		"camera_fov": camera_fov,
		"master_volume": master_volume,
		"show_damage_numbers": show_damage_numbers,
		"vault_cores": vault_cores,
		"total_runs": total_runs,
		"total_kills": total_kills,
		"best_wave": best_wave,
		"perk_xp": perk_xp,
		"perk_prestige": perk_prestige,
		"perk_talents": perk_talents,
		"global_meta_levels": global_meta_levels,
		"class_relic_levels": class_relic_levels,
	}
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload, "\t"))
		f.flush()
		f.close()

func reset_save_for_test() -> void:
	_init_defaults()
	selected_perk = "medic"
	selected_map = "foundry_atrium"
	selected_difficulty = "standard"
	selected_mode = "standard_5w"
	vault_cores = 4
	total_runs = 0
	total_kills = 0
	best_wave = 0
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)

func get_perk_level(pid: String) -> int:
	return int(perk_level.get(pid, 1))

func get_perk_xp(pid: String) -> int:
	return int(perk_xp.get(pid, 0))

func get_perk_prestige(pid: String) -> int:
	return int(perk_prestige.get(pid, 0))

func get_class_relic_level(pid: String) -> int:
	return int(class_relic_levels.get(pid, 0))

func get_selected_talents_array(pid: String) -> Array:
	var out: Array = []
	var map: Dictionary = perk_talents.get(pid, {})
	var lv := get_perk_level(pid)
	for tier in PerkCatalog.TALENT_TIERS:
		if lv >= tier:
			var key := str(tier)
			if map.has(key):
				out.append(String(map[key]))
	return out

func get_talent_choice(pid: String, tier: int) -> String:
	var map: Dictionary = perk_talents.get(pid, {})
	return String(map.get(str(tier), ""))

func set_perk_talent(pid: String, tier: int, choice_id: String) -> bool:
	if not perk_talents.has(pid) or get_perk_level(pid) < tier:
		return false
	perk_talents[pid][str(tier)] = choice_id
	write_save()
	save_updated.emit()
	return true

func add_perk_xp(pid: String, amount: int) -> Dictionary:
	if not perk_xp.has(pid):
		return {"old_lv": 1, "new_lv": 1, "leveled_up": false}
	var old_lv := get_perk_level(pid)
	var p_info := PerkCatalog.get_prestige_info(get_perk_prestige(pid))
	var scaled_xp := int(round(float(maxi(0, amount)) * float(p_info["xp_mult"])))
	var new_xp := maxi(0, int(perk_xp[pid]) + scaled_xp)
	perk_xp[pid] = new_xp
	var new_lv := PerkCatalog.level_from_xp(new_xp)
	perk_level[pid] = new_lv
	write_save()
	save_updated.emit()
	return {"old_lv": old_lv, "new_lv": new_lv, "leveled_up": new_lv > old_lv}

func can_prestige_perk(pid: String) -> bool:
	return get_perk_level(pid) >= PerkCatalog.MAX_PERK_LEVEL and get_perk_prestige(pid) < PerkCatalog.MAX_PRESTIGE

func prestige_perk(pid: String) -> Dictionary:
	if not can_prestige_perk(pid):
		return {"ok": false, "new_prestige": get_perk_prestige(pid), "cores_awarded": 0}
	var old_p := get_perk_prestige(pid)
	var p_info := PerkCatalog.get_prestige_info(old_p)
	var jackpot := int(p_info["next_core_jackpot"])
	perk_prestige[pid] = old_p + 1
	perk_xp[pid] = 0
	perk_level[pid] = 1
	# Preserve perk_talents[pid] as remembered build template (auto-reactivates once level reaches each tier!)
	vault_cores += jackpot
	write_save()
	save_updated.emit()
	return {"ok": true, "new_prestige": old_p + 1, "cores_awarded": jackpot}

func add_vault_cores(amount: int) -> void:
	vault_cores = maxi(0, vault_cores + amount)
	write_save()
	save_updated.emit()

func upgrade_global_meta(gid: String) -> bool:
	var all := MetaCatalog.get_global_upgrades()
	if not all.has(gid):
		return false
	var info: Dictionary = all[gid]
	var cur := int(global_meta_levels.get(gid, 0))
	var cost := MetaCatalog.get_upgrade_cost(info, cur)
	if cost <= 0 or vault_cores < cost:
		return false
	vault_cores -= cost
	global_meta_levels[gid] = cur + 1
	write_save()
	save_updated.emit()
	return true

func upgrade_class_relic(pid: String) -> bool:
	if not class_relic_levels.has(pid):
		return false
	var info := MetaCatalog.get_class_relic(pid)
	var cur := int(class_relic_levels[pid])
	var cost := MetaCatalog.get_upgrade_cost(info, cur)
	if cost <= 0 or vault_cores < cost:
		return false
	vault_cores -= cost
	class_relic_levels[pid] = cur + 1
	write_save()
	save_updated.emit()
	return true

func get_meta_bonuses(pid: String) -> Dictionary:
	var gm := global_meta_levels
	return {
		"bonus_hp": float(gm.get("meta_hp", 0)) * 4.0,
		"bonus_start_cash": int(gm.get("meta_start_cash", 0)) * 75,
		"reload_speed_bonus": float(gm.get("meta_reload", 0)) * 0.025,
		"reserve_ammo_bonus": float(gm.get("meta_reserve_ammo", 0)) * 0.03,
		"bonus_armor": float(gm.get("meta_armor", 0)) * 4.0,
		"bonus_start_armor": float(gm.get("meta_armor", 0)) * 5.0,
		"move_speed_bonus": float(gm.get("meta_move_speed", 0)) * 0.015,
		"trader_discount": float(gm.get("meta_trader_discount", 0)) * 0.015,
		"exchange_meta_lv": int(gm.get("meta_exchange_rate", 0)),
		"class_relic_lv": get_class_relic_level(pid),
	}

func record_run_stats(waves_cleared: int, kills: int) -> void:
	total_runs += 1
	total_kills += kills
	best_wave = maxi(best_wave, waves_cleared)
	write_save()
	save_updated.emit()

func update_settings(sens: float, fov: float, vol: float, dmg_nums: bool) -> void:
	mouse_sensitivity = clampf(sens, 0.3, 3.0)
	camera_fov = clampf(fov, 65.0, 108.0)
	master_volume = clampf(vol, 0.0, 1.0)
	show_damage_numbers = dmg_nums
	_apply_audio_volume()
	write_save()
	save_updated.emit()

func _apply_audio_volume() -> void:
	var bus_idx := AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		AudioServer.set_bus_mute(bus_idx, master_volume <= 0.01)
		if master_volume > 0.01:
			AudioServer.set_bus_volume_db(bus_idx, linear_to_db(master_volume))
