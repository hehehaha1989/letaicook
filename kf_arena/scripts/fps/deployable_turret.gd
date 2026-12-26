class_name DeployableTurret
extends Node3D

## Autonomous 3D Deployable Sentry Turret for Fortress Engineer (V5):
## Rotating twin-barrel head, LOS target acquisition, Priority Mark focus-fire (+35%),
## Chain-Lightning Tesla talent, Micro-Rocket Pod talent, Auto-Repair Decoy,
## Overdrive Protocol, and Shrapnel EMP Self-Destruct!

signal turret_destroyed(turret: DeployableTurret)

var owner_player: PlayerController = null
var world_effects_root: Node = null
var sfx: SfxSynth = null

var max_hp: float = 220.0
var hp: float = 220.0
var max_ammo: int = 160
var ammo: int = 160
var damage: float = 24.0
var fire_rate: float = 6.2
var detect_range: float = 28.0
var armor_pierce: float = 0.15

var has_tesla: bool = false
var has_rockets: bool = false
var has_auto_repair: bool = false
var has_shrapnel: bool = false
var has_overdrive_proto: bool = false
var draws_aggro: bool = false

var overdrive_timer: float = 0.0
var _fire_cd: float = 0.0
var _shot_count: int = 0
var _auto_ammo_accum: float = 0.0
var _head_pivot: Node3D = null
var _status_label: Label3D = null
var _dead: bool = false
var _last_lbl_key: String = ""

func setup(p_owner: PlayerController, mods: Dictionary, p_effects_root: Node, p_sfx: SfxSynth) -> void:
	owner_player = p_owner
	world_effects_root = p_effects_root
	sfx = p_sfx

	var dmg_m: float = float(mods.get("turret_dmg_mult", 1.0))
	var hp_m: float = float(mods.get("turret_hp_mult", 1.0))
	var ammo_m: float = float(mods.get("turret_ammo_mult", 1.0))
	var fr_m: float = float(mods.get("turret_fire_rate_mult", 1.0))

	max_hp = roundf(220.0 * hp_m)
	hp = max_hp
	max_ammo = maxi(40, int(round(160.0 * ammo_m)))
	ammo = max_ammo
	damage = snappedf(24.0 * dmg_m, 0.1)
	fire_rate = snappedf(6.2 * fr_m, 0.1)
	armor_pierce = clampf(0.15 + float(mods.get("turret_armor_pierce", 0.0)), 0.0, 0.85)

	has_tesla = bool(mods.get("turret_tesla", false))
	has_rockets = bool(mods.get("turret_rockets", false))
	has_auto_repair = bool(mods.get("turret_auto_repair", false))
	has_shrapnel = bool(mods.get("turret_shrapnel", false))
	has_overdrive_proto = bool(mods.get("turret_overdrive_proto", false))
	draws_aggro = has_auto_repair

	add_to_group("turrets")

	# Load 3D Tripod Base + Rotating Turret Head
	var cache := get_node_or_null("/root/AssetCache") if is_inside_tree() else null
	var base_res: PackedScene = cache.get_packed("res://assets/generated/map/turret_sentry_base.glb") if (cache != null and cache.has_method("get_packed")) else (load("res://assets/generated/map/turret_sentry_base.glb") as PackedScene)
	if base_res != null:
		var base_inst := base_res.instantiate() as Node3D
		add_child(base_inst)

	_head_pivot = Node3D.new()
	_head_pivot.name = "TurretHeadPivot"
	_head_pivot.position = Vector3(0.0, 0.86, 0.0)
	add_child(_head_pivot)

	var head_res: PackedScene = cache.get_packed("res://assets/generated/map/turret_sentry_head.glb") if (cache != null and cache.has_method("get_packed")) else (load("res://assets/generated/map/turret_sentry_head.glb") as PackedScene)
	if head_res != null:
		var head_inst := head_res.instantiate() as Node3D
		_head_pivot.add_child(head_inst)

	if hp_m >= 1.55:
		scale = Vector3.ONE * 1.18

	_status_label = Label3D.new()
	_status_label.position = Vector3(0.0, 1.55, 0.0)
	_status_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_status_label.font_size = 24
	_status_label.pixel_size = 0.0075
	_status_label.modulate = Color(1.0, 0.78, 0.24)
	add_child(_status_label)
	_refresh_label(true)

func is_overdriven() -> bool:
	if overdrive_timer > 0.0:
		return true
	if has_overdrive_proto and is_instance_valid(owner_player):
		return owner_player.overclock_active or owner_player.overdrive_timer > 0.0
	return false

func repair_and_overclock(hp_gain: float, ammo_ratio: float, oc_dur: float = 4.0) -> void:
	if _dead:
		return
	hp = minf(max_hp, hp + hp_gain)
	ammo = mini(max_ammo, ammo + maxi(10, int(round(float(max_ammo) * ammo_ratio))))
	overdrive_timer = maxf(overdrive_timer, oc_dur)
	_refresh_label(true)
	if world_effects_root != null:
		WeaponViewmodel.spawn_impact_spark(world_effects_root, global_position + Vector3(0.0, 1.1, 0.0), Color(0.24, 0.94, 1.0))

func refill_ammo_ratio(ratio: float) -> void:
	if _dead:
		return
	ammo = mini(max_ammo, ammo + maxi(4, int(round(float(max_ammo) * ratio))))
	_refresh_label(false)

func take_damage(raw_dmg: float, _dmg_type: String = "melee") -> void:
	if _dead:
		return
	hp -= raw_dmg
	_refresh_label(false)
	if hp <= 0.0:
		destroy_turret(true)

func destroy_turret(trigger_shrapnel: bool = true) -> void:
	if _dead:
		return
	_dead = true
	remove_from_group("turrets")
	if trigger_shrapnel and has_shrapnel and is_inside_tree():
		var center := global_position + Vector3(0.0, 0.9, 0.0)
		for e in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(e) and (e as Node3D).global_position.distance_to(global_position) <= 7.5:
				if e.has_method("take_damage"):
					e.take_damage(320.0, false, 0.45, self)
				if e.has_method("apply_stagger"):
					e.apply_stagger(2.5)
		if world_effects_root != null:
			Projectile._spawn_blast_vfx(world_effects_root, center, 7.2, Color(0.32, 0.88, 1.0))
		if is_instance_valid(owner_player):
			owner_player.hud_event.emit("💥 炮塔 EMP 自爆清场!", Color(0.32, 0.92, 1.0))
	turret_destroyed.emit(self)
	queue_free()

func _physics_process(delta: float) -> void:
	if _dead:
		return
	if overdrive_timer > 0.0:
		overdrive_timer = maxf(0.0, overdrive_timer - delta)
	if _fire_cd > 0.0:
		_fire_cd -= delta

	# Auto-Repair Nano Armor talent
	if has_auto_repair:
		if hp < max_hp:
			hp = minf(max_hp, hp + 10.0 * delta)
		if ammo < max_ammo:
			_auto_ammo_accum += 2.0 * delta
			if _auto_ammo_accum >= 1.0:
				var add_a := int(floor(_auto_ammo_accum))
				_auto_ammo_accum -= float(add_a)
				ammo = mini(max_ammo, ammo + add_a)

	_refresh_label(false)

	var od := is_overdriven()
	if ammo <= 0 and not od:
		if _head_pivot != null:
			_head_pivot.rotation.y += delta * 0.45
		return

	var target := _acquire_target()
	if target == null:
		if _head_pivot != null:
			_head_pivot.rotation.y += delta * 0.8
		return

	# Smoothly rotate turret head toward target
	var muzzle := global_position + Vector3(0.0, 0.92, 0.0)
	var target_pos: Vector3 = target.global_position + Vector3(0.0, 1.05, 0.0)
	var to_t := target_pos - muzzle
	if _head_pivot != null and to_t.length_squared() > 0.04:
		var target_yaw := atan2(-to_t.x, -to_t.z)
		_head_pivot.rotation.y = lerp_angle(_head_pivot.rotation.y, target_yaw, minf(1.0, delta * 14.0))

	if _fire_cd <= 0.0:
		_fire_at(target, muzzle, target_pos, od)

func _acquire_target() -> EnemyUnit:
	if not is_inside_tree():
		return null
	var space := get_world_3d().direct_space_state if get_world_3d() != null else null
	var origin := global_position + Vector3(0.0, 0.98, 0.0)
	var best: EnemyUnit = null
	var best_score := 999999.0

	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is EnemyUnit):
			continue
		var e := node as EnemyUnit
		var tpos := e.global_position + Vector3(0.0, 1.05, 0.0)
		var dist := origin.distance_to(tpos)
		if dist > detect_range:
			continue
		if space != null:
			var q := PhysicsRayQueryParameters3D.create(origin, tpos, 1)
			if not space.intersect_ray(q).is_empty():
				continue
		# Priority Marked targets receive huge score priority!
		var score := dist - (40.0 if e.is_turret_marked() else 0.0)
		if score < best_score:
			best_score = score
			best = e
	return best

func _fire_at(target: EnemyUnit, muzzle: Vector3, target_pos: Vector3, od: bool) -> void:
	var eff_rate := fire_rate * (2.0 if (od and has_overdrive_proto) else (1.40 if od else 1.0))
	_fire_cd = 1.0 / maxf(1.0, eff_rate)
	if not (od and has_overdrive_proto):
		ammo = maxi(0, ammo - 1)
	_shot_count += 1

	var dmg := damage * (1.40 if (od and has_overdrive_proto) else (1.15 if od else 1.0))
	if target.is_turret_marked():
		dmg *= 1.35

	var dealt: float = target.take_damage(dmg, false, armor_pierce, self)
	if is_instance_valid(owner_player):
		owner_player.damage_dealt += dealt
		owner_player.damage_number_spawned.emit(target_pos + Vector3(0.0, 0.25, 0.0), dealt, false, "TURRET")

	if world_effects_root != null:
		var tcol := Color(0.28, 0.94, 1.0) if od else Color(1.0, 0.78, 0.24)
		WeaponViewmodel.spawn_tracer(world_effects_root, muzzle, target_pos, tcol, 0.06)
		WeaponViewmodel.spawn_impact_spark(world_effects_root, target_pos, tcol)
	if sfx != null:
		sfx.play("smg", -11.0, randf_range(1.12, 1.28))

	# Lv.7 Talent: Tesla Defense Coil (every 4th shot jumps lightning to 2 nearby enemies!)
	if has_tesla and (_shot_count % 4 == 0) and is_inside_tree():
		var cur_p := target_pos
		var visited: Array = [target]
		for _j in range(2):
			var next_e: Node = null
			var best_d := 7.2
			for other in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(other) and not visited.has(other):
					var op: Vector3 = (other as Node3D).global_position + Vector3(0.0, 1.05, 0.0)
					var d := cur_p.distance_to(op)
					if d < best_d:
						best_d = d
						next_e = other
			if next_e == null:
				break
			visited.append(next_e)
			var np: Vector3 = (next_e as Node3D).global_position + Vector3(0.0, 1.05, 0.0)
			if world_effects_root != null:
				WeaponViewmodel.spawn_lightning_arc(world_effects_root, cur_p, np, Color(0.32, 0.95, 1.0))
			if next_e.has_method("take_damage"):
				var cd: float = next_e.take_damage(dmg * 0.85, false, armor_pierce, self)
				if is_instance_valid(owner_player):
					owner_player.damage_dealt += cd
			if next_e.has_method("apply_stagger"):
				next_e.apply_stagger(0.55)
			cur_p = np

	# Lv.12 Talent: Micro-Rocket Pod (every 6th shot launches explosive micro-rocket!)
	if has_rockets and (_shot_count % 6 == 0) and world_effects_root != null:
		var rp := Projectile.new()
		rp.kind = "explosive"
		rp.damage = damage * 3.2
		rp.blast_radius = 3.8
		rp.gravity_scale = 0.08
		rp.self_explosive_mult = 0.0
		rp.armor_pierce_ratio = armor_pierce
		rp.source_player = owner_player
		rp.velocity = (target_pos - muzzle).normalized() * 30.0
		world_effects_root.add_child(rp)
		rp.global_position = muzzle + Vector3(0.0, 0.22, 0.0)

func _refresh_label(force: bool) -> void:
	if _status_label == null:
		return
	var od := is_overdriven()
	var key := "%d|%d|%d" % [int(ceil(hp)), ammo, 1 if od else 0]
	if not force and key == _last_lbl_key:
		return
	_last_lbl_key = key
	if ammo <= 0 and not od:
		_status_label.text = "🗼 弹药耗尽 [右键补给]"
		_status_label.modulate = Color(1.0, 0.32, 0.28)
	elif od:
		_status_label.text = "⚡ 炮塔超频  HP %d | %d发" % [int(ceil(hp)), ammo]
		_status_label.modulate = Color(0.28, 0.95, 1.0)
	else:
		_status_label.text = "🗼 HP %d | %d发" % [int(ceil(hp)), ammo]
		_status_label.modulate = Color(1.0, 0.78, 0.24)
