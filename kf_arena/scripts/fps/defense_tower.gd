class_name DefenseTower
extends Node3D

## Aegis TD 3D Force-Multiplier Defense Tower (V6).
## Implements all 6 specialized towers (Pulse, Cryo, Arc, Beacon, Vortex, Mortar)
## with Kingdom Rush T1->T3 branching, Bloons targeting priorities, Engineer Overclock hook,
## and crisp 3D rotating heads + VFX.

var pad_id: String = ""
var tower_id: String = "pulse"
var level: int = 1
var branch_key: String = ""
var target_mode: String = "first" # first | strong | close | fast
var total_invested: int = 0
var kills: int = 0
var overclock_timer: float = 0.0

var stats: Dictionary = {}
var owner_player: PlayerController = null
var effects_root: Node3D = null
var sfx: SfxSynth = null

var _head_pivot: Node3D = null
var _label: Label3D = null
var _aura_ring: MeshInstance3D = null
var _fire_cd: float = 0.0
var _vortex_active_t: float = 0.0
var _vortex_center: Vector3 = Vector3.ZERO
var _grid_cd: float = 0.0
var _last_lbl_key: String = ""

func setup(p_pad_id: String, p_tower_id: String, p_cost: int, p_player: PlayerController, p_effects: Node3D, p_sfx: SfxSynth) -> void:
	pad_id = p_pad_id
	tower_id = p_tower_id
	level = 1
	branch_key = ""
	target_mode = "first"
	total_invested = p_cost
	owner_player = p_player
	effects_root = p_effects
	sfx = p_sfx
	add_to_group("td_towers")
	_rebuild_stats()
	_build_3d_meshes()
	_refresh_label(true)

func _rebuild_stats() -> void:
	stats = TowerCatalog.resolve_tower_stats(tower_id, level, branch_key)
	var sc := 1.0 + float(level - 1) * 0.11
	scale = Vector3.ONE * sc
	if _aura_ring != null:
		var r := float(stats.get("range", 16.0))
		_aura_ring.scale = Vector3(r / sc, 1.0, r / sc)

func _build_3d_meshes() -> void:
	var cache := get_node_or_null("/root/AssetCache") if is_inside_tree() else null
	var base_path := String(stats["base_glb"])
	var head_path := String(stats["head_glb"])
	var b_res: PackedScene = cache.get_packed(base_path) if (cache != null and cache.has_method("get_packed")) else (load(base_path) as PackedScene)
	if b_res != null:
		add_child(b_res.instantiate())

	_head_pivot = Node3D.new()
	_head_pivot.name = "TowerHeadPivot"
	_head_pivot.position = Vector3(0.0, 1.48 if tower_id in ["pulse", "arc", "cryo"] else 1.25, 0.0)
	add_child(_head_pivot)

	var h_res: PackedScene = cache.get_packed(head_path) if (cache != null and cache.has_method("get_packed")) else (load(head_path) as PackedScene)
	if h_res != null:
		_head_pivot.add_child(h_res.instantiate())

	# Persistent subtle aura ring for Support Beacon & Cryo Spire!
	if tower_id in ["beacon", "cryo", "vortex"]:
		_aura_ring = MeshInstance3D.new()
		var tor := TorusMesh.new()
		tor.inner_radius = 0.96
		tor.outer_radius = 1.0
		_aura_ring.mesh = tor
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var acc: Color = stats["accent"]
		mat.albedo_color = Color(acc.r, acc.g, acc.b, 0.34 if tower_id == "beacon" else 0.18)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_aura_ring.material_override = mat
		_aura_ring.position = Vector3(0.0, 0.18, 0.0)
		var r := float(stats.get("range", 16.0))
		_aura_ring.scale = Vector3(r, 1.0, r)
		add_child(_aura_ring)

	_label = Label3D.new()
	_label.position = Vector3(0.0, 3.05, 0.0)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 24
	_label.pixel_size = 0.009
	_label.modulate = stats["accent"]
	add_child(_label)

func upgrade(cost_paid: int, chosen_branch: String = "") -> void:
	if level >= 3:
		return
	level += 1
	total_invested += cost_paid
	if level == 3 and chosen_branch != "":
		branch_key = chosen_branch
	_rebuild_stats()
	_refresh_label(true)
	if effects_root != null:
		WeaponViewmodel.spawn_impact_spark(effects_root, global_position + Vector3(0.0, 2.0, 0.0), stats["accent"])
	if sfx != null:
		sfx.play("upgrade", -3.0)

func cycle_target_mode() -> String:
	var idx := TowerCatalog.TARGET_MODES.find(target_mode)
	target_mode = TowerCatalog.TARGET_MODES[(idx + 1) % TowerCatalog.TARGET_MODES.size()]
	_refresh_label(true)
	return target_mode

func get_sell_refund() -> int:
	return int(round(float(total_invested) * 0.80))

## Engineer Rivet-Wrench Gun & Global Overclock Synergy Hook!
func apply_overclock(duration: float = 6.0) -> void:
	overclock_timer = maxf(overclock_timer, duration)
	_refresh_label(true)
	if effects_root != null:
		WeaponViewmodel.spawn_impact_spark(effects_root, global_position + Vector3(0.0, 1.8, 0.0), Color(0.24, 0.96, 1.0))

func get_range() -> float:
	return float(stats.get("range", 18.0))

func _physics_process(delta: float) -> void:
	if overclock_timer > 0.0:
		overclock_timer = maxf(0.0, overclock_timer - delta)
		if overclock_timer <= 0.0:
			_refresh_label(true)
	if _fire_cd > 0.0:
		_fire_cd -= delta
	if _grid_cd > 0.0:
		_grid_cd -= delta

	# Continuous Vortex Singularity pull window
	if _vortex_active_t > 0.0:
		_vortex_active_t -= delta
		var pull_r := float(stats.get("pull_radius", 9.5))
		var pull_s := float(stats.get("pull_strength", 6.8))
		if is_inside_tree():
			for n in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(n) and n is EnemyUnit:
					var eu := n as EnemyUnit
					if eu.global_position.distance_to(_vortex_center) <= pull_r:
						eu.apply_vortex_pull(_vortex_center, pull_s, delta)
		if _vortex_active_t <= 0.0 and float(stats.get("implode_dmg", 0.0)) > 0.0:
			_trigger_vortex_implosion(_vortex_center)

	# Ambient spinning for non-aiming crystal/coil/beacon/vortex heads
	if _head_pivot != null and tower_id in ["cryo", "arc", "beacon", "vortex"]:
		var spin := 3.4 if overclock_timer > 0.0 else 1.5
		_head_pivot.rotation.y += delta * spin

	if tower_id == "beacon":
		return

	# Tesla Grid (Arc Branch A): Periodically zap enemies walking between adjacent Arc towers!
	if tower_id == "arc" and branch_key == "a" and _grid_cd <= 0.0:
		_grid_cd = 0.75
		_pulse_tesla_grid()

	var target := _acquire_target()
	if target == null:
		return

	var muzzle := global_position + Vector3(0.0, 1.85, 0.0)
	var tpos := target.global_position + Vector3(0.0, 1.0, 0.0)
	if _head_pivot != null and tower_id in ["pulse", "mortar"]:
		var to_t := tpos - muzzle
		if to_t.length_squared() > 0.04:
			_head_pivot.rotation.y = lerp_angle(_head_pivot.rotation.y, atan2(-to_t.x, -to_t.z), minf(1.0, delta * 14.0))

	if _fire_cd <= 0.0:
		var oc_mult := 1.45 if overclock_timer > 0.0 else 1.0
		_fire_cd = 1.0 / maxf(0.2, float(stats.get("fire_rate", 1.0)) * oc_mult)
		_execute_attack(target, muzzle, tpos, oc_mult)

func _acquire_target() -> EnemyUnit:
	if not is_inside_tree():
		return null
	var rng := get_range()
	var can_air := bool(stats.get("can_hit_air", true))
	var best: EnemyUnit = null
	var best_score := -999999.0

	for n in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(n) or not (n is EnemyUnit):
			continue
		var eu := n as EnemyUnit
		if eu.is_flying and not can_air:
			continue
		var flat_d := Vector2(eu.global_position.x - global_position.x, eu.global_position.z - global_position.z).length()
		if flat_d > rng:
			continue
		var score := 0.0
		match target_mode:
			"first":
				score = eu.td_progress * 100.0 - flat_d * 0.1
			"strong":
				score = eu.hp + (2000.0 if eu.role == "boss" else 0.0)
			"close":
				score = -flat_d
			"fast":
				score = eu.move_speed * 20.0 + (200.0 if eu.is_flying else 0.0)
		if eu.is_turret_marked():
			score += 5000.0
		if score > best_score:
			best_score = score
			best = eu
	return best

func _execute_attack(target: EnemyUnit, muzzle: Vector3, tpos: Vector3, oc_mult: float) -> void:
	var dmg := float(stats.get("damage", 20.0)) * (1.20 if oc_mult > 1.0 else 1.0)
	if target.is_turret_marked():
		dmg *= 1.35

	match tower_id:
		"pulse":
			var pierce := float(stats.get("armor_pierce", 0.15))
			var pierce_cnt := int(stats.get("pierce_count", 1))
			if pierce_cnt > 1:
				# Branch B: Rail-Pierce line shot!
				var dir := (tpos - muzzle).normalized()
				var end_p := muzzle + dir * get_range()
				var hit_n := 0
				for n in get_tree().get_nodes_in_group("enemies").duplicate():
					if hit_n >= pierce_cnt or not is_instance_valid(n) or not (n is EnemyUnit):
						continue
					var eu := n as EnemyUnit
					var ep := eu.global_position + Vector3(0.0, 1.0, 0.0)
					var proj := (ep - muzzle).dot(dir)
					if proj > 0.0 and proj <= get_range():
						var perp := (ep - (muzzle + dir * proj)).length()
						if perp <= 1.35:
							hit_n += 1
							_deal_tower_dmg(eu, dmg, pierce, "TURRET")
				if effects_root != null:
					WeaponViewmodel.spawn_tracer(effects_root, muzzle, end_p, Color(1.0, 0.86, 0.28), 0.12)
				if sfx != null:
					sfx.play("sniper", -12.0, 1.25)
			else:
				_deal_tower_dmg(target, dmg, pierce, "TURRET")
				if effects_root != null:
					WeaponViewmodel.spawn_tracer(effects_root, muzzle, tpos, Color(1.0, 0.72, 0.22), 0.05)
				if sfx != null:
					sfx.play("smg", -14.0, randf_range(1.15, 1.35))

		"cryo":
			var rng := get_range()
			var slow := float(stats.get("slow_ratio", 0.48))
			var brittle := float(stats.get("brittle_bonus", 0.35))
			var freeze := float(stats.get("freeze_dur", 0.0))
			var shatter := float(stats.get("shatter_dmg", 0.0))
			for n in get_tree().get_nodes_in_group("enemies").duplicate():
				if not is_instance_valid(n) or not (n is EnemyUnit):
					continue
				var eu := n as EnemyUnit
				if Vector2(eu.global_position.x - global_position.x, eu.global_position.z - global_position.z).length() <= rng:
					eu.apply_cryo(slow, 2.8)
					eu.apply_brittle(brittle, 3.0, shatter)
					if freeze > 0.0 and randf() < 0.35:
						eu.apply_root(freeze)
					_deal_tower_dmg(eu, dmg, 0.25, "ARC")
			if effects_root != null:
				Projectile._spawn_blast_vfx(effects_root, global_position + Vector3(0.0, 0.6, 0.0), rng * 0.72, Color(0.22, 0.88, 1.0))

		"arc":
			var chains := int(stats.get("chain_count", 3))
			var shred := float(stats.get("armor_shred", 0.55))
			var stag := float(stats.get("stagger_dur", 0.25))
			var cur_p := muzzle
			var visited: Array = []
			var next_e: EnemyUnit = target
			for step in range(chains):
				if next_e == null or not is_instance_valid(next_e):
					break
				visited.append(next_e)
				var np := next_e.global_position + Vector3(0.0, 1.05, 0.0)
				if effects_root != null:
					WeaponViewmodel.spawn_lightning_arc(effects_root, cur_p, np, Color(0.68, 0.42, 1.0))
				next_e.apply_armor_shred(shred, 5.0)
				if stag > 0.0:
					next_e.apply_stagger(stag)
				_deal_tower_dmg(next_e, dmg * pow(0.88, step), 0.50, "ARC")
				cur_p = np
				next_e = _find_chain_next(cur_p, visited, 10.5)
			if sfx != null:
				sfx.play("hit", -12.0, 0.78)

		"vortex":
			_vortex_center = target.global_position
			_vortex_active_t = 1.6
			var pull_r := float(stats.get("pull_radius", 9.5))
			var root_d := float(stats.get("root_dur", 0.0))
			for n in get_tree().get_nodes_in_group("enemies").duplicate():
				if not is_instance_valid(n) or not (n is EnemyUnit):
					continue
				var eu := n as EnemyUnit
				if eu.global_position.distance_to(_vortex_center) <= pull_r:
					_deal_tower_dmg(eu, dmg, 0.35, "ARC")
					if root_d > 0.0:
						eu.apply_root(root_d)
			if effects_root != null:
				WeaponViewmodel.spawn_tracer(effects_root, muzzle, _vortex_center + Vector3(0.0, 0.9, 0.0), Color(1.0, 0.26, 0.72), 0.24)
				Projectile._spawn_blast_vfx(effects_root, _vortex_center + Vector3(0.0, 0.6, 0.0), pull_r * 0.65, Color(0.84, 0.22, 1.0))

		"mortar":
			var salvo := int(stats.get("salvo_count", 1))
			var blast_r := float(stats.get("blast_radius", 5.5))
			var burn_dps := float(stats.get("burn_dps", 0.0))
			var air_bonus := float(stats.get("air_boss_bonus", 1.0))
			for s_i in range(salvo):
				var t_use: EnemyUnit = target if s_i == 0 else _acquire_target()
				if t_use == null:
					break
				var tp := t_use.global_position + Vector3(0.0, 0.9, 0.0)
				if effects_root != null:
					var mid := (muzzle + tp) * 0.5 + Vector3(0.0, 7.5, 0.0)
					WeaponViewmodel.spawn_tracer(effects_root, muzzle, mid, Color(1.0, 0.52, 0.14), 0.14)
					WeaponViewmodel.spawn_tracer(effects_root, mid, tp, Color(1.0, 0.52, 0.14), 0.14)
					Projectile._spawn_blast_vfx(effects_root, tp, blast_r, Color(1.0, 0.44, 0.12))
				for n in get_tree().get_nodes_in_group("enemies").duplicate():
					if not is_instance_valid(n) or not (n is EnemyUnit):
						continue
					var eu := n as EnemyUnit
					if eu.global_position.distance_to(tp) <= blast_r:
						var mult := air_bonus if (eu.is_flying or eu.role == "boss") else 1.0
						_deal_tower_dmg(eu, dmg * mult, 0.40, "BURN")
						if burn_dps > 0.0:
							eu.apply_burn(burn_dps, 5.0, 0.25, 0.0, 1.0)
			if sfx != null:
				sfx.play("explosion", -10.0, randf_range(0.95, 1.15))

func _trigger_vortex_implosion(center: Vector3) -> void:
	var rad := float(stats.get("pull_radius", 12.0))
	var idmg := float(stats.get("implode_dmg", 195.0))
	var stag := float(stats.get("stagger_dur", 1.8))
	if is_inside_tree():
		for n in get_tree().get_nodes_in_group("enemies").duplicate():
			if is_instance_valid(n) and n is EnemyUnit and (n as EnemyUnit).global_position.distance_to(center) <= rad:
				var eu := n as EnemyUnit
				eu.apply_stagger(stag)
				_deal_tower_dmg(eu, idmg, 0.50, "ARC")
	if effects_root != null:
		Projectile._spawn_blast_vfx(effects_root, center + Vector3(0.0, 0.8, 0.0), rad * 0.7, Color(1.0, 0.24, 0.72))

func _pulse_tesla_grid() -> void:
	if not is_inside_tree():
		return
	var my_top := global_position + Vector3(0.0, 2.1, 0.0)
	for other in get_tree().get_nodes_in_group("td_towers"):
		if not is_instance_valid(other) or other == self or not (other is DefenseTower):
			continue
		var dt := other as DefenseTower
		if dt.tower_id != "arc" or dt.get_instance_id() < get_instance_id():
			continue
		var d := global_position.distance_to(dt.global_position)
		if d > 28.0:
			continue
		var ot := dt.global_position + Vector3(0.0, 2.1, 0.0)
		if effects_root != null:
			WeaponViewmodel.spawn_lightning_arc(effects_root, my_top, ot, Color(0.28, 0.92, 1.0))
		# Damage enemies crossing the Tesla fence line
		var seg := (dt.global_position - global_position)
		var seg_len := maxf(0.1, seg.length())
		var seg_dir := seg / seg_len
		for n in get_tree().get_nodes_in_group("enemies").duplicate():
			if not is_instance_valid(n) or not (n is EnemyUnit):
				continue
			var eu := n as EnemyUnit
			var proj := (eu.global_position - global_position).dot(seg_dir)
			if proj >= 0.0 and proj <= seg_len:
				var perp := (eu.global_position - (global_position + seg_dir * proj)).length()
				if perp <= 2.4:
					eu.apply_armor_shred(0.65, 4.0)
					_deal_tower_dmg(eu, 55.0, 0.50, "ARC")

func _find_chain_next(from_p: Vector3, visited: Array, max_d: float) -> EnemyUnit:
	var best: EnemyUnit = null
	var bd := max_d
	for n in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(n) or visited.has(n) or not (n is EnemyUnit):
			continue
		var eu := n as EnemyUnit
		var d := from_p.distance_to(eu.global_position + Vector3(0.0, 1.0, 0.0))
		if d < bd:
			bd = d
			best = eu
	return best

func _deal_tower_dmg(eu: EnemyUnit, raw_dmg: float, pierce: float, tag: String) -> void:
	var was_alive := eu.hp > 0.0
	var dealt := eu.take_damage(raw_dmg, false, pierce, owner_player)
	if is_instance_valid(owner_player):
		owner_player.damage_dealt += dealt
		owner_player.damage_number_spawned.emit(eu.global_position + Vector3(0.0, 1.35, 0.0), dealt, false, tag)
	if was_alive and eu.hp <= 0.0:
		kills += 1
		_refresh_label(false)

func _refresh_label(force: bool) -> void:
	if _label == null:
		return
	var key := "%d|%s|%d|%d" % [level, branch_key, kills, 1 if overclock_timer > 0.0 else 0]
	if not force and key == _last_lbl_key:
		return
	_last_lbl_key = key
	var name_s := String(stats.get("branch_name", "")) if branch_key != "" else String(stats.get("short", "塔"))
	var oc_s := " ⚡超频" if overclock_timer > 0.0 else ""
	_label.text = "[%s] %s Lv.%d%s" % [pad_id, name_s, level, oc_s]
	_label.modulate = Color(0.28, 0.96, 1.0) if overclock_timer > 0.0 else stats["accent"]
