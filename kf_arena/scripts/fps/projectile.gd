class_name Projectile
extends Area3D

## Physical projectile & thrown 3D tactical grenades (frag, thermite fire pool,
## KF2 medic gas cloud, cryo freeze nova, EMP shockwave), rockets, cryo orbs,
## medic darts, and enemy bolts.

var velocity: Vector3 = Vector3.ZERO
var gravity_scale: float = 0.0
var is_enemy: bool = false
var kind: String = "explosive" # "explosive", "cryo", "heal_dart", "enemy_bolt", "grenade"
var grenade_id: String = "frag_grenade"
var damage: float = 50.0
var blast_radius: float = 4.5
var heal_amount: float = 0.0
var cryo_slow: float = 0.0
var acid_debuff: bool = false
var cluster_count: int = 0
var self_explosive_mult: float = 1.0
var armor_pierce_ratio: float = 0.0
var source_player: Node = null
var lifetime: float = 5.0
var _exploded: bool = false
var _visual_spin: Node3D = null

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 | 2 | 4
	var cs := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.22 if kind != "heal_dart" else 0.16
	cs.shape = sph
	add_child(cs)

	if kind == "grenade":
		var g_path := "res://assets/generated/weapons/tactical_grenade.glb"
		var cache: Node = get_node_or_null("/root/AssetCache") if is_inside_tree() else null
		var res: PackedScene = cache.get_packed(g_path) if (cache != null and cache.has_method("get_packed")) else (load(g_path) as PackedScene)
		if res != null:
			_visual_spin = res.instantiate() as Node3D
			_visual_spin.scale = Vector3.ONE * 1.45
			add_child(_visual_spin)
	if _visual_spin == null:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.18 if kind != "heal_dart" else 0.12
		sm.height = sm.radius * 2.0
		mi.mesh = sm
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		match kind:
			"cryo": mat.albedo_color = Color(0.20, 0.90, 1.0)
			"heal_dart": mat.albedo_color = Color(0.20, 1.0, 0.62)
			"enemy_bolt": mat.albedo_color = Color(1.0, 0.28, 0.24)
			_: mat.albedo_color = Color(1.0, 0.56, 0.12)
		mi.material_override = mat
		add_child(mi)

	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if _exploded:
		return
	lifetime -= delta
	if lifetime <= 0.0:
		_detonate(global_position)
		return
	if gravity_scale != 0.0:
		velocity.y -= 9.8 * gravity_scale * delta
	global_position += velocity * delta
	if _visual_spin != null:
		_visual_spin.rotation.x += delta * 10.0
		_visual_spin.rotation.z += delta * 6.5

func _on_body_entered(body: Node) -> void:
	if _exploded:
		return
	if is_enemy and body.is_in_group("enemies"):
		return
	if not is_enemy and body == source_player:
		return
	_detonate(global_position)

func _detonate(pos: Vector3) -> void:
	if _exploded:
		return
	_exploded = true
	var root := get_parent()

	if kind == "grenade":
		_detonate_grenade(root, pos)
		queue_free()
		return

	if kind == "enemy_bolt":
		if is_instance_valid(source_player) and (source_player as Node3D).global_position.distance_to(pos) < 2.2:
			if source_player.has_method("take_damage"):
				source_player.take_damage(damage, "explosive")
		_spawn_blast_vfx(root, pos, 1.4, Color(1.0, 0.28, 0.24))
		queue_free()
		return

	if kind == "heal_dart":
		if is_instance_valid(source_player) and source_player.has_method("apply_heal"):
			source_player.apply_heal(heal_amount, true)
		for e in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(e) and e.global_position.distance_to(pos) <= 4.0:
				if e.has_method("take_damage"):
					e.take_damage(damage, false, armor_pierce_ratio, source_player)
				if acid_debuff and e.has_method("apply_acid"):
					e.apply_acid(4.0)
		_spawn_blast_vfx(root, pos, 3.8, Color(0.20, 1.0, 0.65))
		queue_free()
		return

	# Standard Explosive or Cryo Launcher Blast
	for e in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(e):
			continue
		var d: float = (e.global_position + Vector3(0.0, 1.0, 0.0)).distance_to(pos)
		if d <= blast_radius:
			var falloff := lerpf(1.0, 0.42, clampf(d / maxf(0.1, blast_radius), 0.0, 1.0))
			if e.has_method("take_damage"):
				e.take_damage(damage * falloff, false, armor_pierce_ratio, source_player)
			if cryo_slow > 0.0 and e.has_method("apply_cryo"):
				e.apply_cryo(cryo_slow, 3.2)

	if is_instance_valid(source_player):
		var pd: float = (source_player as Node3D).global_position.distance_to(pos)
		if pd < blast_radius * 0.85 and source_player.has_method("take_damage"):
			var raw_self: float = damage * 0.22 * (1.0 - pd / maxf(0.1, blast_radius)) * self_explosive_mult
			if raw_self >= 1.5:
				source_player.take_damage(raw_self, "explosive")

	var col := Color(0.22, 0.90, 1.0) if kind == "cryo" else Color(1.0, 0.50, 0.12)
	_spawn_blast_vfx(root, pos, blast_radius, col)
	if is_instance_valid(source_player) and source_player.has_method("play_sfx"):
		source_player.play_sfx("explosion", -3.0)

	if cluster_count > 0 and root != null:
		for i in range(cluster_count):
			var p := Projectile.new()
			p.kind = "explosive"
			p.damage = damage * 0.36
			p.blast_radius = blast_radius * 0.58
			p.gravity_scale = 1.6
			p.self_explosive_mult = self_explosive_mult
			p.source_player = source_player
			p.cluster_count = 0
			p.lifetime = 0.85
			var ang := TAU * float(i) / float(cluster_count)
			p.velocity = Vector3(cos(ang) * 6.5, 5.2, sin(ang) * 6.5)
			root.add_child(p)
			p.global_position = pos + Vector3(0.0, 0.35, 0.0)

	queue_free()

func _detonate_grenade(root: Node, pos: Vector3) -> void:
	var cfg := UtilityCatalog.get_grenade(grenade_id)
	var col: Color = cfg["color"]
	var rad: float = blast_radius
	if is_instance_valid(source_player) and source_player.has_method("play_sfx"):
		source_player.play_sfx("heal" if grenade_id == "med_gas_grenade" else "explosion", -2.5)
	_spawn_blast_vfx(root, pos, rad, col)

	var enemies := get_tree().get_nodes_in_group("enemies")
	for e in enemies:
		if not is_instance_valid(e):
			continue
		var d: float = (e.global_position + Vector3(0.0, 1.0, 0.0)).distance_to(pos)
		if d > rad:
			continue
		var falloff := lerpf(1.0, 0.50, clampf(d / maxf(0.1, rad), 0.0, 1.0))
		if e.has_method("take_damage"):
			e.take_damage(damage * falloff, false, maxf(0.25, armor_pierce_ratio), source_player)
		match grenade_id:
			"frag_grenade":
				if e.has_method("apply_stagger"):
					e.apply_stagger(1.1)
			"thermite_grenade":
				if e.has_method("apply_burn"):
					e.apply_burn(float(cfg.get("burn_dps", 34.0)), 6.0, 0.30, 0.35, 1.2)
			"med_gas_grenade":
				if e.has_method("apply_acid"):
					e.apply_acid(5.0)
			"cryo_grenade":
				if e.has_method("apply_cryo"):
					e.apply_cryo(float(cfg.get("cryo_slow", 0.65)), float(cfg.get("duration", 4.5)))
			"emp_flash_grenade":
				if e.has_method("apply_stagger"):
					e.apply_stagger(float(cfg.get("stagger_dur", 3.2)))
				if e.has_method("apply_acid"):
					e.apply_acid(float(cfg.get("duration", 4.5)))

	# Lingering ground zones for Thermite Fire Pool & Medic Nanite Gas Cloud!
	if grenade_id in ["thermite_grenade", "med_gas_grenade"] and root != null:
		_spawn_lingering_zone(root, pos, rad, float(cfg.get("duration", 6.0)), grenade_id, cfg, source_player)

static func _spawn_lingering_zone(root: Node, pos: Vector3, radius: float, duration: float, gid: String, cfg: Dictionary, p_player: Node) -> void:
	var zone := Node3D.new()
	zone.name = "Zone_" + gid
	root.add_child(zone)
	zone.global_position = Vector3(pos.x, maxf(0.08, pos.y), pos.z)

	if DisplayServer.get_name() != "headless":
		var disc := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = radius
		cyl.bottom_radius = radius
		cyl.height = 0.14 if gid == "thermite_grenade" else 2.4
		disc.mesh = cyl
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var base_c: Color = cfg["color"]
		mat.albedo_color = Color(base_c.r, base_c.g, base_c.b, 0.28 if gid == "med_gas_grenade" else 0.42)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		disc.material_override = mat
		disc.position.y = cyl.height * 0.5
		zone.add_child(disc)

	# Tick every 0.5s cleanly via Timer
	var ticks_left := [int(ceil(duration / 0.5))]
	var t := Timer.new()
	t.wait_time = 0.5
	t.autostart = true
	t.timeout.connect(func():
		ticks_left[0] -= 1
		if ticks_left[0] <= 0 or not is_instance_valid(zone):
			if is_instance_valid(zone):
				zone.queue_free()
			return
		var zpos := zone.global_position
		if gid == "med_gas_grenade":
			if is_instance_valid(p_player) and (p_player as Node3D).global_position.distance_to(zpos) <= radius + 0.6:
				if p_player.has_method("apply_heal"):
					p_player.apply_heal(float(cfg.get("heal_hps", 16.0)) * 0.5, true)
			for e in zone.get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(e) and e.global_position.distance_to(zpos) <= radius:
					e.take_damage(float(cfg.get("dot_dps", 22.0)) * 0.5, false, 0.4, p_player)
		elif gid == "thermite_grenade":
			for e in zone.get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(e) and e.global_position.distance_to(zpos) <= radius:
					e.apply_burn(float(cfg.get("burn_dps", 34.0)), 2.5, 0.30, 0.35, 1.2)
					e.take_damage(float(cfg.get("burn_dps", 34.0)) * 0.45, false, 0.3, p_player)
	)
	zone.add_child(t)

static var _shared_blast_sphere: SphereMesh = null

static func _spawn_blast_vfx(root: Node, pos: Vector3, radius: float, color: Color) -> void:
	if root == null or DisplayServer.get_name() == "headless":
		return
	if _shared_blast_sphere == null:
		_shared_blast_sphere = SphereMesh.new()
		_shared_blast_sphere.radius = 0.5
		_shared_blast_sphere.height = 1.0
	var mi := MeshInstance3D.new()
	mi.mesh = _shared_blast_sphere
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(color.r, color.g, color.b, 0.65)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	root.add_child(mi)
	mi.global_position = pos
	var tw := root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * radius * 1.9, 0.28)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.30)
	tw.chain().tween_callback(mi.queue_free)
