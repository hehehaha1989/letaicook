class_name EconomyManager
extends RefCounted

## Manages generous in-match Cash, weapon inventory, ammo/armor purchases,
## 4-track Gunsmith upgrades, and 1000:1 Cash -> Vault Core conversion.

signal economy_changed

var perk_id: String = "medic"
var perk_level: int = 1
var prestige_rank: int = 0
var selected_talents: Array = []
var meta_bonuses: Dictionary = {}
var perk_mods: Dictionary = {}

var cash: int = 450
var armor: float = 40.0
var max_armor: float = 100.0
var grenade_type: String = "frag_grenade"
var grenades: int = 3
var max_grenades: int = 5
var converted_cores_this_run: int = 0
var total_cash_earned: int = 0

## weapon_id -> {"mag": int, "reserve": int, "mods": {"barrel":0, "magazine":0, "optic":0, "core_mod":0}}
var owned_weapons: Dictionary = {}
## slot -> weapon_id
var equipped_slots: Dictionary = {"secondary": "", "primary": "", "special": ""}

## V6 Tactical Support / WMD Killstreak Slots ([4], [5], [6]) & Scorestreak Combo!
var wmd_slots: Array[String] = ["", "", ""]
var wmd_charges: Dictionary = {} # ks_id -> int charges owned
var scorestreak_points: float = 0.0
var scorestreak_next_idx: int = 0
var kill_combo: int = 0
var kill_combo_timer: float = 0.0
var td_wmd_discount: float = 0.0
var td_bounty_bonus: float = 0.0
var is_td_mode: bool = false

func init_match(p_perk_id: String, p_perk_level: int, p_talents: Array, p_meta_bonuses: Dictionary, p_prestige: int = 0) -> void:
	perk_id = p_perk_id
	perk_level = p_perk_level
	prestige_rank = p_prestige
	selected_talents = p_talents.duplicate()
	meta_bonuses = p_meta_bonuses.duplicate(true)
	perk_mods = PerkCatalog.compute_perk_modifiers(perk_id, perk_level, selected_talents, meta_bonuses, prestige_rank)

	cash = 450 + int(meta_bonuses.get("bonus_start_cash", 0)) + int(perk_mods.get("start_cash_bonus", 0))
	max_armor = float(perk_mods["max_armor"])
	armor = minf(max_armor, float(perk_mods["start_armor"]))
	grenade_type = UtilityCatalog.default_grenade_for_perk(perk_id)
	var bonus_g := int(perk_mods.get("bonus_grenades", 0))
	max_grenades = (6 if perk_id == "demo" else 5) + bonus_g
	grenades = (4 if perk_id == "demo" else 3) + bonus_g
	converted_cores_this_run = 0
	total_cash_earned = cash
	owned_weapons.clear()
	equipped_slots = {"secondary": "", "primary": "", "special": ""}
	wmd_slots = ["", "", ""]
	wmd_charges.clear()
	scorestreak_points = 0.0
	scorestreak_next_idx = 0
	kill_combo = 0
	kill_combo_timer = 0.0
	td_wmd_discount = 0.0
	td_bounty_bonus = 0.0
	is_td_mode = false

	var starter_id: String = String(PerkCatalog.get_perk(perk_id)["signature_weapon"])
	_grant_weapon_free(starter_id, int(perk_mods.get("free_starter_barrel", 0)), int(perk_mods.get("free_starter_mag", 0)))
	equipped_slots["secondary"] = starter_id
	economy_changed.emit()

func enable_td_starter_budget() -> void:
	is_td_mode = true
	# Generous TD opening fund so player can immediately place 2-3 support towers on Wave 1!
	cash += 360
	total_cash_earned += 360
	economy_changed.emit()

func get_killstreak_price(ks_id: String) -> int:
	var base: int = int(KillstreakCatalog.get_item(ks_id)["price"])
	var disc := clampf(get_trader_discount() + td_wmd_discount, 0.0, 0.55)
	return maxi(120, int(round(float(base) * (1.0 - disc))))

func buy_killstreak(ks_id: String) -> bool:
	if not KillstreakCatalog.get_all().has(ks_id):
		return false
	var price := get_killstreak_price(ks_id)
	if cash < price:
		return false
	if not _ensure_wmd_slot_for(ks_id):
		return false
	cash -= price
	wmd_charges[ks_id] = int(wmd_charges.get(ks_id, 0)) + 1
	economy_changed.emit()
	return true

func grant_killstreak_free(ks_id: String) -> bool:
	if not KillstreakCatalog.get_all().has(ks_id):
		return false
	_ensure_wmd_slot_for(ks_id, true)
	wmd_charges[ks_id] = int(wmd_charges.get(ks_id, 0)) + 1
	economy_changed.emit()
	return true

func _ensure_wmd_slot_for(ks_id: String, force_replace: bool = false) -> bool:
	if wmd_slots.has(ks_id):
		return true
	for i in range(3):
		if wmd_slots[i] == "" or int(wmd_charges.get(wmd_slots[i], 0)) <= 0:
			wmd_slots[i] = ks_id
			return true
	if force_replace:
		wmd_slots[2] = ks_id
		return true
	return false

func get_wmd_slot_id(slot_idx: int) -> String:
	if slot_idx < 0 or slot_idx >= wmd_slots.size():
		return ""
	var kid := wmd_slots[slot_idx]
	if kid != "" and int(wmd_charges.get(kid, 0)) > 0:
		return kid
	return ""

func get_wmd_charges(ks_id: String) -> int:
	return int(wmd_charges.get(ks_id, 0))

func consume_killstreak(ks_id: String) -> bool:
	var cur := int(wmd_charges.get(ks_id, 0))
	if cur <= 0:
		return false
	wmd_charges[ks_id] = cur - 1
	if cur - 1 <= 0:
		for i in range(3):
			if wmd_slots[i] == ks_id:
				wmd_slots[i] = ""
	economy_changed.emit()
	return true

func tick_combo(delta: float) -> void:
	if kill_combo_timer > 0.0:
		kill_combo_timer = maxf(0.0, kill_combo_timer - delta)
		if kill_combo_timer <= 0.0:
			kill_combo = 0

## Returns newly unlocked free Scorestreak ks_id (or "" if none yet)
func record_scorestreak_kill(base_pts: float, is_headshot: bool) -> String:
	kill_combo += 1
	kill_combo_timer = 4.2
	var combo_mult := 1.0 + minf(1.2, float(kill_combo - 1) * 0.08)
	var gained := base_pts * (1.35 if is_headshot else 1.0) * combo_mult
	scorestreak_points += gained
	var unlocked := ""
	var ms := KillstreakCatalog.SCORESTREAK_MILESTONES
	if scorestreak_next_idx < ms.size():
		var req := float(ms[scorestreak_next_idx]["score"])
		if scorestreak_points >= req:
			unlocked = String(ms[scorestreak_next_idx]["id"])
			grant_killstreak_free(unlocked)
			scorestreak_next_idx += 1
			if scorestreak_next_idx >= ms.size():
				# Loop scorestreak ladder after Micro-Nuke for endless fun!
				scorestreak_points = maxf(0.0, scorestreak_points - req)
				scorestreak_next_idx = 0
	return unlocked

func get_next_scorestreak_info() -> Dictionary:
	var ms := KillstreakCatalog.SCORESTREAK_MILESTONES
	var idx := clampi(scorestreak_next_idx, 0, ms.size() - 1)
	var entry: Dictionary = ms[idx]
	var prev_req := float(ms[idx - 1]["score"]) if idx > 0 else 0.0
	var target := float(entry["score"])
	var pct := clampf((scorestreak_points - prev_req) / maxf(1.0, target - prev_req), 0.0, 1.0)
	return {"id": String(entry["id"]), "target": target, "points": scorestreak_points, "pct": pct}

func spend_cash(amount: int) -> bool:
	if amount <= 0:
		return true
	if cash < amount:
		return false
	cash -= amount
	economy_changed.emit()
	return true

func refund_cash(amount: int) -> void:
	if amount <= 0:
		return
	cash += amount
	economy_changed.emit()

func _grant_weapon_free(weapon_id: String, init_barrel: int = 0, init_mag: int = 0) -> void:
	var init_mods := {"barrel": init_barrel, "magazine": init_mag, "optic": 0, "core_mod": 0, "kit": "standard"}
	var eff := get_effective_stats(weapon_id, init_mods)
	owned_weapons[weapon_id] = {
		"mag": int(eff["mag_size"]),
		"reserve": int(eff["max_reserve"]),
		"mods": init_mods,
	}

func get_effective_stats(weapon_id: String, override_mods: Dictionary = {}) -> Dictionary:
	var mods := override_mods
	if mods.is_empty() and owned_weapons.has(weapon_id):
		mods = owned_weapons[weapon_id]["mods"]
	return WeaponCatalog.resolve_effective_weapon_stats(
		weapon_id, perk_id, perk_level, selected_talents, mods, meta_bonuses, prestige_rank
	)

func get_trader_discount() -> float:
	return clampf(float(perk_mods.get("trader_discount", 0.0)), 0.0, 0.45)

func get_ammo_discount() -> float:
	return clampf(float(perk_mods.get("trader_discount", 0.0)) + float(perk_mods.get("ammo_discount", 0.0)), 0.0, 0.55)

func get_weapon_price(weapon_id: String) -> int:
	var base: int = int(WeaponCatalog.get_weapon(weapon_id)["price"])
	return maxi(50, int(round(float(base) * (1.0 - get_trader_discount()))))

func get_ammo_mag_price(weapon_id: String) -> int:
	var base: int = int(WeaponCatalog.get_weapon(weapon_id)["ammo_price"])
	return maxi(10, int(round(float(base) * (1.0 - get_ammo_discount()))))

func award_kill(base_cash: int, is_headshot: bool = false) -> int:
	var mult := (float(perk_mods.get("cash_gain_mult", 1.0)) + td_bounty_bonus) * (1.25 if is_headshot else 1.0)
	var gained: int = int(round(float(base_cash) * mult))
	cash += gained
	total_cash_earned += gained
	economy_changed.emit()
	return gained

func award_wave_clear(wave_number: int) -> int:
	var bonus: int = 320 + wave_number * 165
	if PerkCatalog.has_talent(selected_talents, "fl_midas"):
		bonus += 500
	cash += bonus
	total_cash_earned += bonus
	economy_changed.emit()
	return bonus

func buy_weapon(weapon_id: String) -> bool:
	if owned_weapons.has(weapon_id):
		equip_weapon(weapon_id)
		return true
	var price := get_weapon_price(weapon_id)
	if cash < price:
		return false
	cash -= price
	_grant_weapon_free(weapon_id)
	equip_weapon(weapon_id)
	economy_changed.emit()
	return true

func sell_weapon(weapon_id: String) -> int:
	if not owned_weapons.has(weapon_id) or owned_weapons.size() <= 1:
		return 0
	var refund: int = int(round(float(get_weapon_price(weapon_id)) * 0.75))
	var entry: Dictionary = owned_weapons[weapon_id]
	var m: Dictionary = entry["mods"]
	for track in WeaponCatalog.MOD_TRACKS.keys():
		var lv: int = int(m.get(track, 0))
		for i in range(lv):
			refund += int(round(float(WeaponCatalog.get_mod_upgrade_cost(track, i, get_trader_discount())) * 0.75))
	var kit_id := String(m.get("kit", "standard"))
	if kit_id != "standard":
		refund += int(round(float(WeaponCatalog.get_kit_price(kit_id, get_trader_discount())) * 0.75))

	owned_weapons.erase(weapon_id)
	for slot in equipped_slots.keys():
		if equipped_slots[slot] == weapon_id:
			equipped_slots[slot] = ""
	# Ensure another owned weapon fills the freed slot if matching
	for other_id in owned_weapons.keys():
		var s: String = String(WeaponCatalog.get_weapon(other_id)["slot"])
		if equipped_slots.get(s, "") == "":
			equipped_slots[s] = other_id
	cash += refund
	economy_changed.emit()
	return refund

func equip_weapon(weapon_id: String) -> bool:
	if not owned_weapons.has(weapon_id):
		return false
	var slot: String = String(WeaponCatalog.get_weapon(weapon_id)["slot"])
	equipped_slots[slot] = weapon_id
	economy_changed.emit()
	return true

func buy_ammo_mag(weapon_id: String) -> bool:
	if not owned_weapons.has(weapon_id):
		return false
	var entry: Dictionary = owned_weapons[weapon_id]
	var eff := get_effective_stats(weapon_id)
	var max_res: int = int(eff["max_reserve"])
	if int(entry["reserve"]) >= max_res:
		return false
	var price := get_ammo_mag_price(weapon_id)
	if cash < price:
		return false
	cash -= price
	entry["reserve"] = mini(max_res, int(entry["reserve"]) + int(eff["mag_size"]))
	economy_changed.emit()
	return true

func fill_all_ammo_cost() -> int:
	var total := 0
	for wid in owned_weapons.keys():
		var entry: Dictionary = owned_weapons[wid]
		var eff := get_effective_stats(wid)
		var missing: int = maxi(0, int(eff["max_reserve"]) - int(entry["reserve"]))
		if missing > 0:
			var mags_needed: int = maxi(1, int(ceil(float(missing) / float(maxi(1, int(eff["mag_size"]))))))
			total += mags_needed * get_ammo_mag_price(wid)
	return total

func fill_all_ammo() -> int:
	var cost := fill_all_ammo_cost()
	if cost <= 0:
		return 0
	var spent := 0
	for wid in owned_weapons.keys():
		var entry: Dictionary = owned_weapons[wid]
		var eff := get_effective_stats(wid)
		var mag_sz: int = maxi(1, int(eff["mag_size"]))
		var max_res: int = int(eff["max_reserve"])
		while int(entry["reserve"]) < max_res:
			var price := get_ammo_mag_price(wid)
			if cash < price:
				break
			cash -= price
			spent += price
			entry["reserve"] = mini(max_res, int(entry["reserve"]) + mag_sz)
		if int(entry["mag"]) < mag_sz and int(entry["reserve"]) > 0:
			var need := mag_sz - int(entry["mag"])
			var take := mini(need, int(entry["reserve"]))
			entry["mag"] = int(entry["mag"]) + take
			entry["reserve"] = int(entry["reserve"]) - take
	economy_changed.emit()
	return spent

func repair_armor_cost() -> int:
	var missing := maxf(0.0, max_armor - armor)
	if missing <= 0.1:
		return 0
	return maxi(10, int(round(missing * 3.0 * (1.0 - get_trader_discount()))))

func repair_armor() -> int:
	var cost := repair_armor_cost()
	if cost <= 0 or cash <= 0:
		return 0
	if cash >= cost:
		cash -= cost
		armor = max_armor
		economy_changed.emit()
		return cost
	var fraction := float(cash) / float(cost)
	var spent := cash
	cash = 0
	armor = minf(max_armor, armor + (max_armor - armor) * fraction)
	economy_changed.emit()
	return spent

func get_armor_plate_price() -> int:
	return maxi(35, int(round(75.0 * (1.0 - get_trader_discount()))))

func buy_armor_plate() -> bool:
	var cost := get_armor_plate_price()
	if cash < cost or armor >= max_armor - 0.1:
		return false
	cash -= cost
	armor = minf(max_armor, armor + 25.0)
	economy_changed.emit()
	return true

func get_overarmor_price() -> int:
	return maxi(90, int(round(180.0 * (1.0 - get_trader_discount()))))

func buy_overarmor_ceramic() -> bool:
	var cap := max_armor * 1.30
	var cost := get_overarmor_price()
	if cash < cost or armor >= cap - 0.5:
		return false
	cash -= cost
	armor = minf(cap, armor + 30.0)
	economy_changed.emit()
	return true

func get_grenade_price(gid: String = "") -> int:
	var use_id := gid if gid != "" else grenade_type
	var base := float(UtilityCatalog.get_grenade(use_id)["price"])
	return maxi(35, int(round(base * (1.0 - get_ammo_discount()))))

func buy_grenade() -> bool:
	if grenades >= max_grenades:
		return false
	var cost := get_grenade_price()
	if cash < cost:
		return false
	cash -= cost
	grenades += 1
	economy_changed.emit()
	return true

func fill_grenades_cost() -> int:
	var need := maxi(0, max_grenades - grenades)
	return need * get_grenade_price()

func fill_grenades() -> int:
	var spent := 0
	while grenades < max_grenades:
		var cost := get_grenade_price()
		if cash < cost:
			break
		cash -= cost
		spent += cost
		grenades += 1
	if spent > 0:
		economy_changed.emit()
	return spent

func switch_grenade_type(new_gid: String) -> bool:
	if not UtilityCatalog.get_all_grenades().has(new_gid):
		return false
	grenade_type = new_gid
	economy_changed.emit()
	return true

func get_stimpack_price() -> int:
	return maxi(70, int(round(140.0 * (1.0 - get_trader_discount()))))

func buy_emergency_stimpack() -> bool:
	var cost := get_stimpack_price()
	if cash < cost:
		return false
	cash -= cost
	economy_changed.emit()
	return true

func upgrade_weapon_mod(weapon_id: String, track: String) -> bool:
	if not owned_weapons.has(weapon_id) or not WeaponCatalog.MOD_TRACKS.has(track):
		return false
	var entry: Dictionary = owned_weapons[weapon_id]
	var cur_lv: int = int(entry["mods"].get(track, 0))
	var cost := WeaponCatalog.get_mod_upgrade_cost(track, cur_lv, get_trader_discount())
	if cost <= 0 or cash < cost:
		return false
	cash -= cost
	entry["mods"][track] = cur_lv + 1
	var eff := get_effective_stats(weapon_id)
	entry["mag"] = mini(int(eff["mag_size"]), int(entry["mag"]) + maxi(0, int(eff["mag_size"]) - int(entry["mag"])))
	entry["reserve"] = mini(int(eff["max_reserve"]), int(entry["reserve"]))
	economy_changed.emit()
	return true

func install_conversion_kit(weapon_id: String, kit_id: String) -> bool:
	if not owned_weapons.has(weapon_id) or not WeaponCatalog.CONVERSION_KITS.has(kit_id):
		return false
	var entry: Dictionary = owned_weapons[weapon_id]
	if String(entry["mods"].get("kit", "standard")) == kit_id:
		return false
	var cost := WeaponCatalog.get_kit_price(kit_id, get_trader_discount())
	if cash < cost:
		return false
	cash -= cost
	entry["mods"]["kit"] = kit_id
	economy_changed.emit()
	return true

func convert_cash_to_cores(requested_cash: int, exchange_meta_lv: int = 0) -> Dictionary:
	var capped: int = mini(maxi(0, requested_cash), cash)
	var result := MetaCatalog.calculate_exchange_cores(capped, exchange_meta_lv)
	if int(result["spent_cash"]) > 0:
		cash -= int(result["spent_cash"])
		converted_cores_this_run += int(result["total_cores"])
		economy_changed.emit()
	return result

func get_first_owned_weapon() -> String:
	for s in ["secondary", "primary", "special"]:
		var wid: String = String(equipped_slots.get(s, ""))
		if wid != "" and owned_weapons.has(wid):
			return wid
	for wid in owned_weapons.keys():
		return String(wid)
	return "med_dart_pistol"
