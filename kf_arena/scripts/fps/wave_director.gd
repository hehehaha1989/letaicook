class_name WaveDirector
extends Node

## Wave state machine: PREP -> COMBAT -> TRADER_INTERMISSION -> next wave / VICTORY.
## Manages Sector-Focused Wave Spawning + Smart Overclock (won't waste slow-mo with 0 enemies,
## grants lasting 8s-12s Overdrive Surge buff, and supports early slow-mo cancel via [X]!).

signal state_changed(state_name: String, wave: int)
signal wave_cleared(wave: int, bonus_cash: int)
signal overclock_changed(active: bool, gauge: float, time_left: float)
signal match_victory(waves_cleared: int)
signal enemy_spawned(enemy: EnemyUnit)
signal enemy_killed_feed(enemy_id: String, enemy_name: String, cash: int, was_headshot: bool)
signal active_sector_changed(sector_label: String, active_gate_ids: Array)

enum State { PREP, COMBAT, TRADER_INTERMISSION, VICTORY }

var state: int = State.PREP
var current_wave: int = 1
var max_waves: int = 5
var is_endless: bool = false
var is_td_mode: bool = false
var difficulty: String = "standard"

var timer: float = 4.0
var spawn_queue: Array[String] = []
var td_spawn_queue: Array[Dictionary] = []
var alive_enemies: Array[EnemyUnit] = []
var spawn_timer: float = 0.0
var total_wave_enemies: int = 0
var enemies_killed_total: int = 0
var boss_ref: EnemyUnit = null
var td_manager: TowerDefenseManager = null

# Smart Overclock (Zed-Time + Overdrive Surge)
var oc_gauge: float = 0.0
var oc_active: bool = false
var oc_time_left: float = 0.0
var oc_extensions_used: int = 0

# Sector-Focused Spawn Director (groups enemies into manageable directional waves!)
const SPAWN_SECTORS: Array[Dictionary] = [
	{"id": "north", "label": "北侧补给湾", "gates": ["gate_north_w", "gate_north_e"], "dir": Vector3(0.0, 0.0, -1.0)},
	{"id": "west", "label": "西侧熔炉巷", "gates": ["gate_west_mid", "gate_north_w"], "dir": Vector3(-1.0, 0.0, 0.0)},
	{"id": "south", "label": "南侧货运区", "gates": ["gate_south_w", "gate_south_e"], "dir": Vector3(0.0, 0.0, 1.0)},
	{"id": "east", "label": "东侧高架天桥", "gates": ["gate_east_deck", "gate_south_e"], "dir": Vector3(1.0, 0.0, 0.0)},
]
var active_sectors: Array[Dictionary] = []
var active_sector_idx: int = 0
var active_sector_label: String = "北侧补给湾"
var active_gate_ids: Array[String] = ["gate_north_w", "gate_north_e"]
var _spawns_in_sector: int = 0

var arena_builder: ArenaBuilder = null
var enemies_root: Node3D = null
var player: PlayerController = null
var economy: EconomyManager = null

func setup(p_builder: ArenaBuilder, p_enemies_root: Node3D, p_player: PlayerController, p_econ: EconomyManager, p_diff: String, p_endless: bool, p_td_mode: bool = false, p_td_mgr: TowerDefenseManager = null) -> void:
	arena_builder = p_builder
	enemies_root = p_enemies_root
	player = p_player
	economy = p_econ
	difficulty = p_diff
	is_endless = p_endless
	is_td_mode = p_td_mode
	td_manager = p_td_mgr
	max_waves = 10 if is_td_mode else 5
	current_wave = 1
	state = State.PREP
	timer = 14.0 if is_td_mode else 3.0
	enemies_killed_total = 0
	active_sectors.clear()
	var map_sectors: Array = arena_builder.layout_data.get("sectors", []) if arena_builder != null else []
	if not map_sectors.is_empty():
		for s in map_sectors:
			var d_arr: Array = s.get("dir", [0.0, 0.0, -1.0])
			active_sectors.append({
				"id": String(s.get("id", "sec")),
				"label": String(s.get("label", "突破扇区")),
				"gates": s.get("gates", []),
				"dir": Vector3(float(d_arr[0]), float(d_arr[1]), float(d_arr[2])),
			})
	else:
		for s in SPAWN_SECTORS:
			active_sectors.append(s)
	state_changed.emit("PREP", current_wave)

func _process(delta: float) -> void:
	# Overclock real-time countdown
	if oc_active:
		var real_dt := delta / maxf(0.15, Engine.time_scale)
		oc_time_left -= real_dt
		if oc_time_left <= 0.0:
			stop_overclock()
		else:
			overclock_changed.emit(true, oc_gauge, oc_time_left)

	match state:
		State.PREP:
			if not is_td_mode:
				timer -= delta
				if timer <= 0.0:
					_begin_combat_wave(current_wave)
		State.COMBAT:
			if is_td_mode:
				if td_spawn_queue.size() > 0 and alive_enemies.size() < 42:
					spawn_timer -= delta
					if spawn_timer <= 0.0:
						_spawn_next_td_enemy()
						spawn_timer = 0.24 if td_spawn_queue.size() > 14 else 0.44
				elif td_spawn_queue.is_empty() and alive_enemies.is_empty():
					_on_wave_cleared()
			else:
				if spawn_queue.size() > 0 and alive_enemies.size() < 14:
					spawn_timer -= delta
					if spawn_timer <= 0.0:
						_spawn_next_enemy()
						spawn_timer = 0.95 if spawn_queue.size() > 5 else 1.35
				elif spawn_queue.is_empty() and alive_enemies.is_empty():
					_on_wave_cleared()
		State.TRADER_INTERMISSION:
			if not is_td_mode:
				timer -= delta
				if timer <= 0.0:
					skip_intermission()

func _begin_combat_wave(wave_num: int) -> void:
	current_wave = wave_num
	state = State.COMBAT
	boss_ref = null
	if is_td_mode:
		td_spawn_queue = EnemyCatalog.get_td_wave_roster(wave_num, difficulty, is_endless)
		spawn_queue.clear()
		total_wave_enemies = td_spawn_queue.size()
		spawn_timer = 0.15
		active_sector_label = "双翼兵线全面突防 (Wave %d)" % wave_num
		active_gate_ids = ["td_gate_alpha", "td_gate_beta"]
		active_sector_changed.emit(active_sector_label, active_gate_ids)
	else:
		spawn_queue = EnemyCatalog.get_wave_roster(wave_num, difficulty, is_endless)
		td_spawn_queue.clear()
		total_wave_enemies = spawn_queue.size()
		spawn_timer = 0.2
		_pick_focused_sector(true)
	if arena_builder != null:
		arena_builder.respawn_all_pickups()
	if player != null:
		player.reset_wave_flags()
		player.play_sfx("wave", -3.0)
	state_changed.emit("COMBAT", current_wave)

func _spawn_next_td_enemy() -> void:
	if td_spawn_queue.is_empty() or enemies_root == null:
		return
	var entry: Dictionary = td_spawn_queue.pop_front()
	var e_id := String(entry["id"])
	var lane_id := String(entry.get("lane", "alpha"))
	var wps: Array[Vector3] = td_manager.get_lane_waypoints(lane_id) if td_manager != null else []
	var spawn_pos := wps[0] if not wps.is_empty() else Vector3(-42.0, 0.1, -28.0)
	spawn_pos += Vector3(randf_range(-1.3, 1.3), 0.0, randf_range(-0.8, 0.8))
	var eu := spawn_enemy_at(e_id, spawn_pos)
	if eu != null and not wps.is_empty():
		if eu.is_flying:
			eu.global_position.y = eu.fly_height
		eu.configure_td_lane(wps, 1)
		eu.reached_core.connect(_on_enemy_reached_core)
		eu.split_requested.connect(_on_enemy_split_requested)

func _on_enemy_reached_core(enemy: EnemyUnit, core_dmg: int) -> void:
	alive_enemies.erase(enemy)
	if boss_ref == enemy:
		boss_ref = null
	if td_manager != null:
		td_manager.damage_core(core_dmg, enemy.display_name)

func _on_enemy_split_requested(child_id: String, count: int, origin_pos: Vector3, wp_idx: int, waypoints: Array) -> void:
	var typed_wps: Array[Vector3] = []
	for p in waypoints:
		if p is Vector3:
			typed_wps.append(p)
	for i in range(count):
		var ang := float(i) * (TAU / maxf(1.0, float(count)))
		var off := Vector3(cos(ang) * 1.4, 0.0, sin(ang) * 1.4)
		var child := spawn_enemy_at(child_id, origin_pos + off)
		if child != null and not typed_wps.is_empty():
			child.configure_td_lane(typed_wps, wp_idx)
			child.reached_core.connect(_on_enemy_reached_core)
			child.split_requested.connect(_on_enemy_split_requested)

func _pick_focused_sector(prefer_front: bool = false) -> void:
	_spawns_in_sector = 0
	var sectors: Array[Dictionary] = active_sectors if not active_sectors.is_empty() else SPAWN_SECTORS
	var chosen_idx := (active_sector_idx + 1) % sectors.size()
	if prefer_front and is_instance_valid(player):
		var fwd := -player.transform.basis.z
		fwd.y = 0.0
		if fwd.length_squared() > 0.01:
			fwd = fwd.normalized()
			var best_dot := -2.0
			for i in range(sectors.size()):
				var d: float = fwd.dot(sectors[i]["dir"] as Vector3)
				if d > best_dot:
					best_dot = d
					chosen_idx = i
	active_sector_idx = chosen_idx
	var sec: Dictionary = sectors[active_sector_idx]
	active_sector_label = String(sec["label"])
	active_gate_ids.clear()
	for gid in sec["gates"]:
		active_gate_ids.append(String(gid))
	active_sector_changed.emit(active_sector_label, active_gate_ids)
	if player != null:
		player.hud_event.emit("⚠ 突破口警报：%s" % active_sector_label, UIStyle.ACCENT_AMBER)

func _spawn_next_enemy() -> void:
	if spawn_queue.is_empty() or enemies_root == null or arena_builder == null:
		return
	var e_id: String = spawn_queue.pop_front()
	_spawns_in_sector += 1
	if _spawns_in_sector > 8:
		_pick_focused_sector(false)
	var pos := _get_active_sector_spawn_pos()
	spawn_enemy_at(e_id, pos)

func _get_active_sector_spawn_pos() -> Vector3:
	if arena_builder == null or arena_builder.spawn_gates.is_empty():
		return Vector3(0.0, 0.2, -24.0)
	var candidates: Array[Dictionary] = []
	for g in arena_builder.spawn_gates:
		if active_gate_ids.has(String(g["id"])):
			candidates.append(g)
	if candidates.is_empty():
		candidates = arena_builder.spawn_gates
	var chosen: Dictionary = candidates[randi() % candidates.size()]
	var forward := Vector3(sin(float(chosen["facing_yaw"])), 0.0, cos(float(chosen["facing_yaw"])))
	var jitter := Vector3(randf_range(-0.9, 0.9), 0.0, randf_range(-0.9, 0.9))
	return (chosen["pos"] as Vector3) + forward * 1.8 + jitter + Vector3(0.0, 0.15, 0.0)

func spawn_enemy_at(e_id: String, pos: Vector3) -> EnemyUnit:
	var diff_mult := EnemyCatalog.get_difficulty_mult(difficulty)
	var wave_scale := 1.0 + float(maxi(0, current_wave - 1)) * 0.14
	var e := EnemyUnit.new()
	enemies_root.add_child(e)
	e.setup(e_id, diff_mult, wave_scale)
	e.target_player = player
	e.arena_builder = arena_builder
	e.died.connect(_on_enemy_died)
	e.global_position = pos
	alive_enemies.append(e)
	if e.role == "boss":
		boss_ref = e
	enemy_spawned.emit(e)
	return e

func _on_enemy_died(enemy: EnemyUnit, killer: Node, was_headshot: bool) -> void:
	alive_enemies.erase(enemy)
	if boss_ref == enemy:
		boss_ref = null
	enemies_killed_total += 1

	var cur_eff: Dictionary = player.get_current_eff_stats() if player != null else {}
	var was_melee: bool = (String(cur_eff.get("category", "")) == "melee")
	var was_turret_kill: bool = (killer != null and killer.is_in_group("turrets"))

	if economy != null:
		var base_bounty := enemy.cash_reward
		if was_headshot and PerkCatalog.has_talent(economy.selected_talents, "fl_bounty"):
			base_bounty = int(round(float(base_bounty) * 1.35))
		var gained := economy.award_kill(base_bounty, was_headshot)
		enemy_killed_feed.emit(enemy.enemy_id, enemy.display_name, gained, was_headshot)
		# V6 Scorestreak Combo & Free WMD Killstreak Unlocks (All Modes!)
		var streak_pts := 55.0 if enemy.role == "boss" else (36.0 if enemy.role == "heavy" else (14.0 if enemy.role == "swarm" else 22.0))
		var unlocked_ks := economy.record_scorestreak_kill(streak_pts, was_headshot)
		if unlocked_ks != "" and player != null:
			var kcfg := KillstreakCatalog.get_item(unlocked_ks)
			player.play_sfx("upgrade", -2.0)
			player.hud_event.emit("★ 连杀解锁战略支援：%s! 按 [4/5/6] 呼叫!" % String(kcfg["name"]), kcfg["accent"])
		if player != null and unlocked_ks == "":
			var tag_s := " 🗼TURRET" if was_turret_kill else (" HEADSHOT!" if was_headshot else "")
			player.hud_event.emit("+$%d%s" % [gained, tag_s], Color(1.0, 0.86, 0.28) if was_headshot else Color(0.55, 1.0, 0.65))
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.add_perk_xp(economy.perk_id if economy != null else "medic", enemy.xp_reward)
	if player != null:
		player.on_enemy_killed(was_headshot, was_melee, was_turret_kill)

	# Smart Overclock gauge & extension (incl. Conversion Kit OC bonus!)
	var oc_mult := (float(player.perk_mods.get("oc_gain_mult", 1.0)) + float(cur_eff.get("kit_oc_bonus", 0.0))) if player != null else 1.0
	if oc_active and was_headshot and player != null:
		var max_ext := int(player.perk_mods.get("oc_max_extensions", 0))
		if oc_extensions_used < max_ext:
			oc_extensions_used += 1
			oc_time_left = minf(4.2, oc_time_left + 1.8)
			player.hud_event.emit("OVERCLOCK EXTENDED!", Color(0.28, 0.92, 1.0))
	elif not oc_active:
		oc_gauge = minf(100.0, oc_gauge + (32.0 if was_headshot else 16.0) * oc_mult)
		if oc_gauge >= 100.0:
			# SMART GUARD: Only auto-trigger slow-mo when there are STILL living enemies in the arena!
			if alive_enemies.size() >= 1:
				trigger_overclock()
			else:
				if player != null:
					player.hud_event.emit("⚡ OVERCLOCK 蓄满待命! 按 [X] 开启极速狂飙或遇敌自动触发", UIStyle.ACCENT_CYAN)
				overclock_changed.emit(false, oc_gauge, 0.0)
		else:
			overclock_changed.emit(false, oc_gauge, 0.0)

func try_manual_overclock() -> bool:
	# Pressing [X] during active slow-mo cancels slow-mo early while KEEPING Overdrive Surge buff!
	if oc_active:
		stop_overclock(true)
		return true
	if oc_gauge < 75.0:
		if player != null:
			player.hud_event.emit("OVERCLOCK 充能需 ≥75%% (当前 %d%%)" % int(oc_gauge), UIStyle.ACCENT_CYAN)
		return false
	# If no enemies are alive right now, convert straight into Pure Overdrive Surge (no wasted slow-mo)!
	if alive_enemies.is_empty():
		oc_gauge = 0.0
		if player != null:
			player.activate_overdrive_surge()
			player.play_sfx("overclock", -2.0)
			player.hud_event.emit("⚡ 极速狂飙 OVERDRIVE! +25%%移速 +35%%射速换弹 +15 HP/护甲", UIStyle.ACCENT_GOLD)
		overclock_changed.emit(false, 0.0, 0.0)
		return true
	trigger_overclock(3.2 * (oc_gauge / 100.0))
	return true

func trigger_overclock(duration: float = 3.5) -> void:
	oc_gauge = 0.0
	oc_active = true
	oc_time_left = duration
	oc_extensions_used = 0
	Engine.time_scale = 0.35
	if player != null:
		player.overclock_active = true
		player.on_overclock_started()
		player.play_sfx("overclock", -2.0)
		player.hud_event.emit("⚡ OVERCLOCK 子弹时间 + 8s极速狂飙 (再按[X]提前退出慢动作)", Color(0.24, 0.90, 1.0))
	overclock_changed.emit(true, 100.0, oc_time_left)

func stop_overclock(early_cancel: bool = false) -> void:
	var was_active := oc_active
	oc_active = false
	oc_time_left = 0.0
	Engine.time_scale = 1.0
	if player != null:
		player.overclock_active = false
		if early_cancel and was_active:
			player.hud_event.emit("⚡ 已结束慢动作 · 保留 %.1fs 极速狂飙增益!" % player.overdrive_timer, UIStyle.ACCENT_GOLD)
	overclock_changed.emit(false, oc_gauge, 0.0)

func _on_wave_cleared() -> void:
	stop_overclock()
	var bonus := economy.award_wave_clear(current_wave) if economy != null else 0
	if is_td_mode and td_manager != null:
		bonus += td_manager.award_wave_beacon_dividends()
	var sm := get_node_or_null("/root/SaveManager")
	if sm != null and economy != null:
		sm.add_perk_xp(economy.perk_id, 65 + current_wave * 25)
	wave_cleared.emit(current_wave, bonus)

	if not is_endless and current_wave >= max_waves:
		state = State.VICTORY
		state_changed.emit("VICTORY", current_wave)
		match_victory.emit(current_wave)
	else:
		state = State.TRADER_INTERMISSION
		timer = 45.0
		state_changed.emit("TRADER_INTERMISSION", current_wave)

func skip_intermission() -> void:
	if state == State.TRADER_INTERMISSION:
		_begin_combat_wave(current_wave + 1)
	elif state == State.PREP and is_td_mode:
		_begin_combat_wave(current_wave)

func get_remaining_count() -> int:
	return (td_spawn_queue.size() if is_td_mode else spawn_queue.size()) + alive_enemies.size()

func get_upcoming_wave_number() -> int:
	if state == State.PREP:
		return current_wave
	elif state == State.TRADER_INTERMISSION:
		return current_wave + 1
	return current_wave

func get_next_wave_intel_summary() -> String:
	var next_w := get_upcoming_wave_number()
	var counts: Dictionary = {}
	var total := 0
	if is_td_mode:
		var roster := EnemyCatalog.get_td_wave_roster(next_w, difficulty, is_endless)
		total = roster.size()
		for entry in roster:
			var eid := String(entry["id"])
			counts[eid] = int(counts.get(eid, 0)) + 1
	else:
		var roster := EnemyCatalog.get_wave_roster(next_w, difficulty, is_endless)
		total = roster.size()
		for eid in roster:
			counts[eid] = int(counts.get(eid, 0)) + 1
	var parts: Array[String] = []
	for priority_id in ["colossus_boss", "splitter_carrier", "hover_skimmer", "phase_runner", "furnace_charger", "cloak_stalker", "plasma_spitter", "riot_walker", "micro_swarmer", "drone_swarmer"]:
		if counts.has(priority_id) and parts.size() < 4:
			var nm := String(EnemyCatalog.get_enemy(priority_id)["name"])
			parts.append("%s×%d" % [nm, int(counts[priority_id])])
	return "下波预告 W%d (%d敌): %s" % [next_w, total, " · ".join(parts)]

func get_state_name() -> String:
	match state:
		State.PREP: return "PREP"
		State.COMBAT: return "COMBAT"
		State.TRADER_INTERMISSION: return "TRADER_INTERMISSION"
		State.VICTORY: return "VICTORY"
	return "COMBAT"

func _exit_tree() -> void:
	Engine.time_scale = 1.0
