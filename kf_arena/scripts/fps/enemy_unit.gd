class_name EnemyUnit
extends CharacterBody3D

## Rogue-automaton enemy with separate Body Collider and Head Weakspot Area3D,
## 3-layer anti-stuck obstacle steering, zero-stutter cached stealth alpha materials,
## burn/cryo/acid/stagger status effects, ranged bolts, and ramp pursuit.

signal died(enemy: EnemyUnit, killer: Node, was_headshot: bool)
signal reached_core(enemy: EnemyUnit, core_damage: int)
signal split_requested(enemy_id: String, count: int, origin_pos: Vector3, wp_idx: int, waypoints: Array)

var enemy_id: String = "riot_walker"
var display_name: String = "失控巡逻机甲"
var role: String = "trooper"
var max_hp: float = 145.0
var hp: float = 145.0
var move_speed: float = 4.2
var armor_resist: float = 0.15
var attack_damage: float = 16.0
var attack_range: float = 2.2
var attack_cd: float = 1.15
var is_ranged: bool = false
var cash_reward: int = 85
var xp_reward: int = 28
var is_stealth: bool = false
var threat_color: Color = Color(1.0, 0.3, 0.2)
var core_damage: int = 1
var is_flying: bool = false
var fly_height: float = 0.0
var split_enemy_id: String = ""
var split_count: int = 0

# V6 Aegis TD High-Performance Lane Spline State
var is_td_lane_enemy: bool = false
var td_waypoints: Array[Vector3] = []
var td_wp_idx: int = 0
var td_lane_offset: float = 0.0
var td_progress: float = 0.0

var target_player: Node3D = null
var arena_builder: ArenaBuilder = null
var _attack_timer: float = 0.0
var _burn_dps: float = 0.0
var _burn_timer: float = 0.0
var _burn_vuln: float = 0.0
var _burn_explode_chance: float = 0.0
var _burn_explode_mult: float = 1.0
var _cryo_slow: float = 0.0
var _cryo_timer: float = 0.0
var _brittle_bonus: float = 0.0
var _brittle_timer: float = 0.0
var _shatter_dmg: float = 0.0
var _armor_shred: float = 0.0
var _shred_timer: float = 0.0
var _root_timer: float = 0.0
var _acid_timer: float = 0.0
var _stagger_timer: float = 0.0
var _marked_timer: float = 0.0
var _last_killer: Node = null
var _dead: bool = false

var _model_root: Node3D = null
var _hp_label: Label3D = null
var _last_label_hp: int = -1
var _walk_phase: float = 0.0
var _hit_flash_t: float = 0.0

# Cached stealth materials (eliminates 60Hz StandardMaterial3D.duplicate() stutter!)
var _stealth_mats: Array[StandardMaterial3D] = []
var _cur_alpha: float = 1.0

# 3-Layer Anti-Stuck Obstacle Steering
var _avoid_timer: float = 0.0
var _whisker_yaw: float = 0.0
var _stuck_check_timer: float = 0.0
var _last_check_pos: Vector3 = Vector3.ZERO
var _detour_timer: float = 0.0
var _detour_side: float = 1.0
var _consecutive_stuck: int = 0

func setup(e_id: String, diff_mult: Dictionary, wave_scale: float = 1.0) -> void:
	var cfg := EnemyCatalog.get_enemy(e_id)
	enemy_id = e_id
	display_name = String(cfg["name"])
	role = String(cfg["role"])
	max_hp = float(cfg["hp"]) * float(diff_mult["hp"]) * wave_scale
	hp = max_hp
	move_speed = float(cfg["speed"])
	armor_resist = float(cfg["armor_resist"])
	attack_damage = float(cfg["damage"]) * float(diff_mult["dmg"])
	attack_range = float(cfg["attack_range"])
	attack_cd = float(cfg["attack_cd"])
	is_ranged = bool(cfg["is_ranged"])
	cash_reward = int(round(float(cfg["cash"]) * float(diff_mult["cash"])))
	xp_reward = int(round(float(cfg["xp"]) * float(diff_mult["xp"])))
	is_stealth = bool(cfg["stealth"])
	threat_color = cfg["color"]
	core_damage = int(cfg.get("core_damage", 1))
	is_flying = bool(cfg.get("is_flying", false))
	fly_height = float(cfg.get("fly_height", 0.0))
	split_enemy_id = String(cfg.get("split_enemy", ""))
	split_count = int(cfg.get("split_count", 0))
	_detour_side = 1.0 if randf() < 0.5 else -1.0
	_avoid_timer = randf_range(0.0, 0.12) # stagger raycasts across enemies

	collision_layer = 2
	collision_mask = 1 if is_flying else (1 | 2)
	floor_max_angle = deg_to_rad(52.0)
	add_to_group("enemies")

	# Body collider
	var body_cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = float(cfg["body_radius"])
	cap.height = float(cfg["body_height"])
	body_cs.shape = cap
	body_cs.position = Vector3(0.0, cap.height * 0.5, 0.0)
	add_child(body_cs)

	# Visual GLB model (cached via AssetCache when in tree for zero spawn hitch)
	var mpath := String(cfg["model"])
	var cache: Node = get_node_or_null("/root/AssetCache") if is_inside_tree() else null
	var res: PackedScene = cache.get_packed(mpath) if (cache != null and cache.has_method("get_packed")) else (load(mpath) as PackedScene)
	if res != null:
		_model_root = res.instantiate() as Node3D
		add_child(_model_root)
		if is_stealth:
			_stealth_mats.clear()
			_cache_stealth_materials(_model_root)
			_set_cached_alpha(0.28)
	else:
		_model_root = Node3D.new()
		add_child(_model_root)

	# Head Weakspot Area3D (layer 4 so raycasts cleanly detect headshots!)
	var head_area := Area3D.new()
	head_area.name = "HeadWeakspot"
	head_area.collision_layer = 4
	head_area.collision_mask = 0
	head_area.set_meta("owner_enemy", self)
	head_area.add_to_group("enemy_head")
	var head_cs := CollisionShape3D.new()
	var hs := SphereShape3D.new()
	hs.radius = float(cfg["head_radius"])
	head_cs.shape = hs
	head_area.add_child(head_cs)
	head_area.position = Vector3(0.0, float(cfg["head_y"]), 0.0)
	add_child(head_area)

	# Floating 3D HP label (shown for Marksman or damaged heavy/boss)
	_hp_label = Label3D.new()
	_hp_label.position = Vector3(0.0, float(cfg["body_height"]) + 0.42, 0.0)
	_hp_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_hp_label.font_size = 28
	_hp_label.pixel_size = 0.008
	_hp_label.modulate = threat_color
	_hp_label.visible = (role == "boss")
	add_child(_hp_label)
	_update_hp_label(true)
	_last_check_pos = position

func _cache_stealth_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		for surf in range(mi.get_surface_override_material_count()):
			var src := mi.get_active_material(surf)
			if src is StandardMaterial3D:
				var dup := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
				dup.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				mi.set_surface_override_material(surf, dup)
				_stealth_mats.append(dup)
	for c in node.get_children():
		_cache_stealth_materials(c)

func _set_cached_alpha(alpha: float) -> void:
	if absf(_cur_alpha - alpha) <= 0.02:
		return
	_cur_alpha = alpha
	for m in _stealth_mats:
		if is_instance_valid(m):
			m.albedo_color.a = alpha

func _update_hp_label(force: bool = false) -> void:
	if _hp_label == null:
		return
	var cur_i := maxi(0, int(ceil(hp)))
	if not force and cur_i == _last_label_hp:
		return
	_last_label_hp = cur_i
	if role in ["heavy", "boss"]:
		_hp_label.text = "%d / %d" % [cur_i, int(ceil(max_hp))]
	else:
		_hp_label.text = "%d" % cur_i

func is_burning() -> bool:
	return _burn_timer > 0.0

func is_cryo_slowed() -> bool:
	return _cryo_timer > 0.0

func apply_burn(dps: float, duration: float, vuln: float = 0.30, explode_chance: float = 0.30, explode_mult: float = 1.0) -> void:
	_burn_dps = maxf(_burn_dps, dps)
	_burn_timer = maxf(_burn_timer, duration)
	_burn_vuln = maxf(_burn_vuln, vuln)
	_burn_explode_chance = maxf(_burn_explode_chance, explode_chance)
	_burn_explode_mult = maxf(_burn_explode_mult, explode_mult)

func apply_cryo(slow_ratio: float, duration: float) -> void:
	_cryo_slow = maxf(_cryo_slow, clampf(slow_ratio, 0.0, 0.72))
	_cryo_timer = maxf(_cryo_timer, duration)

func apply_brittle(bonus: float, duration: float, shatter_dmg: float = 0.0) -> void:
	_brittle_bonus = maxf(_brittle_bonus, bonus)
	_brittle_timer = maxf(_brittle_timer, duration)
	if shatter_dmg > 0.0:
		_shatter_dmg = maxf(_shatter_dmg, shatter_dmg)

func apply_armor_shred(shred_ratio: float, duration: float) -> void:
	_armor_shred = maxf(_armor_shred, clampf(shred_ratio, 0.0, 0.90))
	_shred_timer = maxf(_shred_timer, duration)
	if is_stealth and not _stealth_mats.is_empty():
		_set_cached_alpha(0.92)

func apply_root(duration: float) -> void:
	if role == "boss":
		_root_timer = maxf(_root_timer, duration * 0.35)
	else:
		_root_timer = maxf(_root_timer, duration)

func apply_vortex_pull(center: Vector3, strength: float, dt: float) -> void:
	if _dead or role == "boss":
		return
	var to_c := center - global_position
	to_c.y = 0.0
	if to_c.length() > 1.4:
		var step := to_c.normalized() * minf(strength * dt, to_c.length() - 1.2)
		global_position.x = clampf(global_position.x + step.x, -55.0, 55.0)
		global_position.z = clampf(global_position.z + step.z, -33.0, 33.0)

func configure_td_lane(waypoints: Array[Vector3], start_idx: int = 0) -> void:
	is_td_lane_enemy = true
	td_waypoints = waypoints.duplicate()
	td_wp_idx = clampi(start_idx, 0, maxi(0, td_waypoints.size() - 1))
	td_lane_offset = randf_range(-1.15, 1.15)
	td_progress = float(td_wp_idx)
	collision_mask = 1 # smooth crowd flow without unit-on-unit jams!

func apply_acid(duration: float) -> void:
	_acid_timer = maxf(_acid_timer, duration)

func apply_stagger(duration: float) -> void:
	_stagger_timer = maxf(_stagger_timer, duration)

func apply_turret_mark(duration: float = 5.5) -> void:
	_marked_timer = maxf(_marked_timer, duration)

func is_turret_marked() -> bool:
	return _marked_timer > 0.0

func take_damage(raw_damage: float, was_headshot: bool = false, armor_pierce: float = 0.0, killer: Node = null) -> float:
	if _dead:
		return 0.0
	_last_killer = killer
	var shredded_armor := armor_resist * (1.0 - (_armor_shred if _shred_timer > 0.0 else 0.0))
	var eff_resist: float = shredded_armor * (1.0 - clampf(armor_pierce, 0.0, 1.0))
	var dmg: float = raw_damage * (1.0 - eff_resist)
	if _burn_timer > 0.0:
		dmg *= (1.0 + _burn_vuln)
	if _brittle_timer > 0.0:
		dmg *= (1.0 + _brittle_bonus)
	if _acid_timer > 0.0:
		dmg *= 1.20
	hp -= dmg
	_hit_flash_t = 0.11
	if _model_root != null:
		_model_root.scale = Vector3(1.08, 0.94, 1.08)
	if _hp_label != null:
		_update_hp_label()
		if role in ["heavy", "boss"]:
			_hp_label.visible = true
	if hp <= 0.0:
		_die(was_headshot)
	return dmg

func _die(was_headshot: bool) -> void:
	if _dead:
		return
	_dead = true
	remove_from_group("enemies")
	# Cryo Absolute-Zero Shatter Blast on death!
	if _shatter_dmg > 0.0 and _cryo_timer > 0.0 and is_inside_tree():
		var spos := global_position + Vector3(0.0, 0.9, 0.0)
		for other in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(other) and other != self and other.global_position.distance_to(global_position) <= 5.2:
				if other.has_method("take_damage"):
					other.take_damage(_shatter_dmg, false, 0.35, _last_killer)
		Projectile._spawn_blast_vfx(get_parent(), spos, 4.8, Color(0.24, 0.90, 1.0))
	# Pyro burning chain explosion
	if _burn_timer > 0.0 and _burn_explode_chance > 0.0 and randf() < _burn_explode_chance:
		var blast_pos := global_position + Vector3(0.0, 1.0, 0.0)
		for other in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(other) and other != self and other.global_position.distance_to(global_position) <= 4.2:
				if other.has_method("take_damage"):
					other.take_damage(75.0 * _burn_explode_mult, false, 0.25, _last_killer)
				if other.has_method("apply_burn"):
					other.apply_burn(14.0, 3.0, _burn_vuln, _burn_explode_chance * 0.6, _burn_explode_mult)
		Projectile._spawn_blast_vfx(get_parent(), blast_pos, 4.0, Color(1.0, 0.44, 0.08))
	# Bloons-style Splitter Carrier pops into fast micro-swarmers!
	if split_enemy_id != "" and split_count > 0:
		split_requested.emit(split_enemy_id, split_count, global_position, td_wp_idx, td_waypoints)
	died.emit(self, _last_killer, was_headshot)
	queue_free()

func _physics_process(delta: float) -> void:
	if _dead:
		return
	# Status ticks
	if _burn_timer > 0.0:
		_burn_timer -= delta
		take_damage(_burn_dps * delta, false, 0.35, _last_killer)
		if _dead:
			return
	if _cryo_timer > 0.0:
		_cryo_timer -= delta
	if _brittle_timer > 0.0:
		_brittle_timer -= delta
	if _shred_timer > 0.0:
		_shred_timer -= delta
	if _root_timer > 0.0:
		_root_timer -= delta
	if _acid_timer > 0.0:
		_acid_timer -= delta
	if _stagger_timer > 0.0:
		_stagger_timer -= delta
	if _marked_timer > 0.0:
		_marked_timer -= delta
	if _attack_timer > 0.0:
		_attack_timer -= delta
	if _hit_flash_t > 0.0:
		_hit_flash_t -= delta
		if _hit_flash_t <= 0.0 and _model_root != null:
			_model_root.scale = Vector3.ONE
	if _model_root != null:
		var flat_v := Vector2(velocity.x, velocity.z).length()
		if flat_v > 0.4:
			_walk_phase += delta * (5.5 + flat_v * 0.9)
			_model_root.position.y = absf(sin(_walk_phase)) * 0.075
			_model_root.rotation.z = sin(_walk_phase) * 0.055
		else:
			_model_root.position.y = lerpf(_model_root.position.y, 0.0, minf(1.0, delta * 10.0))
			_model_root.rotation.z = lerpf(_model_root.rotation.z, 0.0, minf(1.0, delta * 10.0))

	# Reveal stealth or HP bar for Marksman (zero per-frame allocation!)
	var reveal_all: bool = is_instance_valid(target_player) and bool(target_player.get("reveal_enemies"))
	if _hp_label != null and reveal_all:
		_hp_label.visible = true
		_update_hp_label()
	if is_stealth and not _stealth_mats.is_empty():
		var target_alpha := 0.85 if (reveal_all or (is_instance_valid(target_player) and global_position.distance_to(target_player.global_position) < 6.5)) else 0.24
		_set_cached_alpha(target_alpha)

	if is_flying:
		global_position.y = lerpf(global_position.y, fly_height + sin(_walk_phase * 0.7) * 0.18, minf(1.0, delta * 6.0))
		velocity.y = 0.0
	elif not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0.0

	# === V6 AEGIS TD HIGH-PERFORMANCE SPLINE LANE MOVEMENT ===
	if is_td_lane_enemy and not td_waypoints.is_empty():
		_tick_td_lane_movement(delta)
		return

	if not is_instance_valid(target_player):
		move_and_slide()
		return

	# Check if a nearby decoy/blocking Sentry Turret should pull aggro
	var pursue_target: Node3D = target_player
	var p_dist := global_position.distance_to(target_player.global_position)
	if is_inside_tree():
		for t in get_tree().get_nodes_in_group("turrets"):
			if is_instance_valid(t) and t is Node3D:
				var td := global_position.distance_to((t as Node3D).global_position)
				var aggro_rad := 14.0 if bool(t.get("draws_aggro")) else 4.2
				if td < aggro_rad and td < p_dist * 0.9:
					pursue_target = t as Node3D
					p_dist = td

	var to_target: Vector3 = pursue_target.global_position - global_position
	var flat_dist: float = Vector2(to_target.x, to_target.z).length()
	var height_diff: float = pursue_target.global_position.y - global_position.y

	# Generic multi-map ramp-aware steering when target is elevated on any 2F deck
	var steer_target := pursue_target.global_position
	if height_diff > 1.8 and arena_builder != null:
		steer_target = arena_builder.get_nearest_ramp_approach(global_position, pursue_target.global_position)

	var desired_dir := steer_target - global_position
	desired_dir.y = 0.0
	if desired_dir.length_squared() > 0.04:
		desired_dir = desired_dir.normalized()
	else:
		desired_dir = Vector3.FORWARD

	var spd_mult := 1.0 - (_cryo_slow if _cryo_timer > 0.0 else 0.0)
	if _stagger_timer > 0.0:
		spd_mult = 0.15

	var wants_to_move := flat_dist > attack_range * (0.85 if is_ranged else 0.90)
	if wants_to_move:
		var move_dir := _compute_steered_dir(desired_dir, delta)
		if move_dir.length_squared() > 0.04:
			rotation.y = atan2(-move_dir.x, -move_dir.z)
		velocity.x = move_dir.x * move_speed * spd_mult
		velocity.z = move_dir.z * move_speed * spd_mult
	else:
		_consecutive_stuck = 0
		_detour_timer = 0.0
		rotation.y = atan2(-desired_dir.x, -desired_dir.z)
		velocity.x = move_toward(velocity.x, 0.0, 18.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 18.0 * delta)
		if _attack_timer <= 0.0:
			_attack_timer = attack_cd
			if is_ranged:
				_fire_ranged_bolt()
			elif absf(height_diff) < 2.6 and pursue_target.has_method("take_damage"):
				pursue_target.take_damage(attack_damage, "melee")

	move_and_slide()

func _compute_steered_dir(desired_dir: Vector3, delta: float) -> Vector3:
	# Layer 1: Throttled dual-whisker raycast obstacle avoidance (~8 Hz per enemy)
	_avoid_timer -= delta
	if _avoid_timer <= 0.0:
		_avoid_timer = 0.12
		_whisker_yaw = _probe_whiskers(desired_dir)

	# Layer 2: Displacement progress monitor -> lock wide detour & hop if blocked
	_stuck_check_timer += delta
	if _stuck_check_timer >= 0.60:
		var moved_flat := Vector2(global_position.x - _last_check_pos.x, global_position.z - _last_check_pos.z).length()
		_last_check_pos = global_position
		_stuck_check_timer = 0.0
		if _stagger_timer <= 0.0 and moved_flat < 0.35:
			_consecutive_stuck += 1
			if _consecutive_stuck >= 2:
				_detour_side = -_detour_side
			_detour_timer = 1.35
			if is_on_floor():
				velocity.y = 3.2 # gentle curb/bevel hop
			# Layer 3: Failsafe lane nudge if wedged behind complex cover for ~2s
			if _consecutive_stuck >= 3:
				_consecutive_stuck = 0
				var center_escape := Vector3(0.0, global_position.y, 0.0) - global_position
				center_escape.y = 0.0
				if center_escape.length() > 1.0:
					var tangent := center_escape.normalized().rotated(Vector3.UP, deg_to_rad(55.0 * _detour_side))
					global_position += tangent * 0.65
		else:
			_consecutive_stuck = maxi(0, _consecutive_stuck - 1)

	if _detour_timer > 0.0:
		_detour_timer -= delta
		return desired_dir.rotated(Vector3.UP, deg_to_rad(78.0 * _detour_side)).normalized()

	if absf(_whisker_yaw) > 0.01:
		return desired_dir.rotated(Vector3.UP, _whisker_yaw).normalized()
	return desired_dir

func _probe_whiskers(fwd: Vector3) -> float:
	if not is_inside_tree():
		return 0.0
	var w3d := get_world_3d()
	if w3d == null:
		return 0.0
	var space := w3d.direct_space_state
	var origin := global_position + Vector3(0.0, 0.85, 0.0)
	var hit_c := not space.intersect_ray(PhysicsRayQueryParameters3D.create(origin, origin + fwd * 1.65, 1)).is_empty()
	var left_dir := fwd.rotated(Vector3.UP, deg_to_rad(32.0))
	var right_dir := fwd.rotated(Vector3.UP, deg_to_rad(-32.0))
	var hit_l := not space.intersect_ray(PhysicsRayQueryParameters3D.create(origin, origin + left_dir * 2.0, 1)).is_empty()
	var hit_r := not space.intersect_ray(PhysicsRayQueryParameters3D.create(origin, origin + right_dir * 2.0, 1)).is_empty()
	if hit_c:
		if hit_l and not hit_r:
			_detour_side = -1.0
			return deg_to_rad(-62.0)
		elif hit_r and not hit_l:
			_detour_side = 1.0
			return deg_to_rad(62.0)
		else:
			return deg_to_rad(68.0 * _detour_side)
	if hit_l and not hit_r:
		return deg_to_rad(-34.0)
	if hit_r and not hit_l:
		return deg_to_rad(34.0)
	return 0.0

func _fire_ranged_bolt() -> void:
	if not is_instance_valid(target_player) or get_parent() == null:
		return
	var p := Projectile.new()
	p.is_enemy = true
	p.kind = "enemy_bolt"
	p.damage = attack_damage
	p.blast_radius = 1.6
	p.source_player = target_player
	var origin := global_position + Vector3(0.0, 1.45, 0.0)
	var dest := target_player.global_position + Vector3(0.0, 1.2, 0.0)
	p.velocity = (dest - origin).normalized() * (22.0 if role == "boss" else 18.0)
	get_parent().add_child(p)
	p.global_position = origin

func _tick_td_lane_movement(delta: float) -> void:
	if td_wp_idx >= td_waypoints.size():
		_reach_aegis_core()
		return
	var base_wp: Vector3 = td_waypoints[td_wp_idx]
	var next_dir := Vector3(0.0, 0.0, 1.0)
	if td_wp_idx + 1 < td_waypoints.size():
		next_dir = (td_waypoints[td_wp_idx + 1] - base_wp).normalized()
	var perp := Vector3(-next_dir.z, 0.0, next_dir.x)
	var off_scale := 0.0 if td_wp_idx >= td_waypoints.size() - 1 else 1.0
	var goal := base_wp + perp * (td_lane_offset * off_scale)
	var to_goal := goal - global_position
	to_goal.y = 0.0
	var dist := to_goal.length()

	if dist < 2.1:
		td_wp_idx += 1
		if td_wp_idx >= td_waypoints.size():
			_reach_aegis_core()
			return
		base_wp = td_waypoints[td_wp_idx]
		to_goal = base_wp - global_position
		to_goal.y = 0.0
		dist = to_goal.length()

	# Progress metric for Bloons-style "First" targeting
	td_progress = float(td_wp_idx) + clampf(1.0 - dist / 24.0, 0.0, 0.99)

	var spd_mult := 1.0 - (_cryo_slow if _cryo_timer > 0.0 else 0.0)
	if _stagger_timer > 0.0:
		spd_mult = 0.12
	if _root_timer > 0.0:
		spd_mult = 0.0

	var dir := to_goal.normalized() if dist > 0.05 else Vector3(0.0, 0.0, 1.0)
	rotation.y = atan2(-dir.x, -dir.z)
	velocity.x = dir.x * move_speed * spd_mult
	velocity.z = dir.z * move_speed * spd_mult

	# Opportunistic pressure: if player jumps straight in front of lane, enemies still swipe/shoot!
	if is_instance_valid(target_player) and _attack_timer <= 0.0:
		var pd := global_position.distance_to(target_player.global_position)
		if pd <= (attack_range if is_ranged else 2.5):
			_attack_timer = attack_cd
			if is_ranged:
				_fire_ranged_bolt()
			elif target_player.has_method("take_damage"):
				target_player.take_damage(attack_damage * 0.80, "melee")

	if is_flying:
		global_position += Vector3(velocity.x, 0.0, velocity.z) * delta
	else:
		move_and_slide()

func _reach_aegis_core() -> void:
	if _dead:
		return
	_dead = true
	remove_from_group("enemies")
	reached_core.emit(self, core_damage)
	queue_free()
