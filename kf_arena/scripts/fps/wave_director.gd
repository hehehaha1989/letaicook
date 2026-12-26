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
var difficulty: String = "standard"

var timer: float = 4.0
var spawn_queue: Array[String] = []
var alive_enemies: Array[EnemyUnit] = []
var spawn_timer: float = 0.0
var total_wave_enemies: int = 0
var enemies_killed_total: int = 0
var boss_ref: EnemyUnit = null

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

func setup(p_builder: ArenaBuilder, p_enemies_root: Node3D, p_player: PlayerController, p_econ: EconomyManager, p_diff: String, p_endless: bool) -> void:
	arena_builder = p_builder
	enemies_root = p_enemies_root
	player = p_player
	economy = p_econ
	difficulty = p_diff
	is_endless = p_endless
	current_wave = 1
	state = State.PREP
	timer = 3.0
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
			timer -= delta
			if timer <= 0.0:
				_begin_combat_wave(current_wave)
		State.COMBAT:
			if spawn_queue.size() > 0 and alive_enemies.size() < 14:
				spawn_timer -= delta
				if spawn_timer <= 0.0:
					_spawn_next_enemy()
					spawn_timer = 0.95 if spawn_queue.size() > 5 else 1.35
			elif spawn_queue.is_empty() and alive_enemies.is_empty():
				_on_wave_cleared()
		State.TRADER_INTERMISSION:
			timer -= delta
			if timer <= 0.0:
				skip_intermission()

func _begin_combat_wave(wave_num: int) -> void:
	current_wave = wave_num
	state = State.COMBAT
	spawn_queue = EnemyCatalog.get_wave_roster(wave_num, difficulty, is_endless)
	total_wave_enemies = spawn_queue.size()
	spawn_timer = 0.2
	boss_ref = null
	_pick_focused_sector(true)
	if arena_builder != null:
		arena_builder.respawn_all_pickups()
	if player != null:
		player.reset_wave_flags()
		player.play_sfx("wave", -3.0)
	state_changed.emit("COMBAT", current_wave)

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
		if player != null:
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

func get_remaining_count() -> int:
	return spawn_queue.size() + alive_enemies.size()

func get_state_name() -> String:
	match state:
		State.PREP: return "PREP"
		State.COMBAT: return "COMBAT"
		State.TRADER_INTERMISSION: return "TRADER_INTERMISSION"
		State.VICTORY: return "VICTORY"
	return "COMBAT"

func _exit_tree() -> void:
	Engine.time_scale = 1.0
