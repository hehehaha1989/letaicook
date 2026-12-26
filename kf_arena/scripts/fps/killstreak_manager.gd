class_name KillstreakManager
extends Node3D

## Cross-Mode CoD-Style Tactical Support & WMD Killstreak Execution Engine (V6).
## Runs 3D Attack Chopper Gunship (spinning rotors + 30mm autocannon + Hydra rockets),
## 3D Stealth Striker Jet Carpet Bombing, Tracking Orbital Ion Sky Beam,
## Orbital EMP Blackout Dome, 2-Shot Valkyrie Tactical RPG, and Tactical Micro-Nuke!

signal support_banner(text: String, color: Color)
signal wmd_arm_changed(armed_id: String, shots_left: int)
signal active_support_updated(status_text: String, progress: float, accent: Color)
signal nuke_flash_triggered(intensity: float)

var player: PlayerController = null
var economy: EconomyManager = null
var effects_root: Node3D = null
var sfx: SfxSynth = null

# Armed / First-person targeting state
var armed_ks_id: String = ""
var armed_rpg_shots: int = 0
var _aim_marker: Node3D = null
var _aim_ring: MeshInstance3D = null
var _aim_point: Vector3 = Vector3.ZERO
var _aim_valid: bool = false

# Active 3D Support Entities
var active_chopper: Dictionary = {} # {root, rotor, tail_rotor, time_left, max_time, angle, cannon_cd, rocket_cd, kills}
var active_airstrikes: Array[Dictionary] = []
var active_ion_beams: Array[Dictionary] = []
var active_emp_domes: Array[Dictionary] = []
var active_nukes: Array[Dictionary] = []

func setup(p_player: PlayerController, p_econ: EconomyManager, p_effects: Node3D, p_sfx: SfxSynth) -> void:
	player = p_player
	economy = p_econ
	effects_root = p_effects
	sfx = p_sfx
	_build_ground_reticle()

func _build_ground_reticle() -> void:
	_aim_marker = Node3D.new()
	_aim_marker.name = "WMDTargetReticle"
	_aim_marker.visible = false
	add_child(_aim_marker)

	_aim_ring = MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 4.6
	tor.outer_radius = 5.1
	_aim_ring.mesh = tor
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.24, 0.16, 0.86)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_aim_ring.material_override = mat
	_aim_ring.position = Vector3(0.0, 0.16, 0.0)
	_aim_marker.add_child(_aim_ring)

	var pillar := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.22
	cyl.bottom_radius = 0.22
	cyl.height = 18.0
	pillar.mesh = cyl
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.albedo_color = Color(1.0, 0.28, 0.18, 0.42)
	pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pillar.material_override = pmat
	pillar.position = Vector3(0.0, 9.0, 0.0)
	_aim_marker.add_child(pillar)

func is_armed() -> bool:
	return armed_ks_id != ""

func arm_slot(slot_idx: int) -> bool:
	if economy == null or player == null or player.is_dead:
		return false
	var ks_id := economy.get_wmd_slot_id(slot_idx)
	if ks_id == "":
		support_banner.emit("支援栏位 [%d] 为空 · 按 [B] 在军火商购买战略大杀器" % (slot_idx + 4), UIStyle.TEXT_DIM)
		return false
	return arm_killstreak(ks_id)

func arm_killstreak(ks_id: String) -> bool:
	if economy == null or player == null or player.is_dead:
		return false
	if economy.get_wmd_charges(ks_id) <= 0:
		return false
	# Toggle off if pressing same key again
	if armed_ks_id == ks_id:
		cancel_arm()
		return true

	var cfg := KillstreakCatalog.get_item(ks_id)
	var targeting := String(cfg.get("targeting", "instant"))
	if targeting == "instant":
		if economy.consume_killstreak(ks_id):
			_execute_instant_ks(ks_id, cfg)
			return true
		return false

	armed_ks_id = ks_id
	armed_rpg_shots = int(cfg.get("shots", 1)) if targeting == "direct_rpg" else 1
	if player.viewmodel != null:
		player.viewmodel.equip_custom_glb(String(cfg["viewmodel_glb"]), ks_id)
	if _aim_marker != null:
		var r := float(cfg.get("radius", 8.0))
		_aim_marker.scale = Vector3(r / 5.0, 1.0, r / 5.0)
		var mat := _aim_ring.material_override as StandardMaterial3D
		if mat != null:
			var acc: Color = cfg["accent"]
			mat.albedo_color = Color(acc.r, acc.g, acc.b, 0.88)
	wmd_arm_changed.emit(armed_ks_id, armed_rpg_shots)
	if targeting == "direct_rpg":
		support_banner.emit("🚀 已切换 %s (%d发) · 左键发射 · [1/2/3/右键] 取消" % [String(cfg["name"]), armed_rpg_shots], cfg["accent"])
	else:
		support_banner.emit("📡 激光目标指示器就绪 [%s] · 瞄准地面左键确认打击!" % String(cfg["name"]), cfg["accent"])
	return true

func cancel_arm() -> void:
	if armed_ks_id == "":
		return
	armed_ks_id = ""
	armed_rpg_shots = 0
	if _aim_marker != null:
		_aim_marker.visible = false
	if player != null and player.viewmodel != null:
		player.viewmodel.clear_custom_glb()
		player.viewmodel.equip_model(player.current_weapon_id)
	wmd_arm_changed.emit("", 0)

func confirm_armed_fire() -> bool:
	if armed_ks_id == "" or player == null or economy == null:
		return false
	var cfg := KillstreakCatalog.get_item(armed_ks_id)
	var targeting := String(cfg.get("targeting", "ground_laser"))

	if targeting == "direct_rpg":
		# Consume charge on first shot; keep RPG equipped until 2nd shot fires!
		if armed_rpg_shots == int(cfg.get("shots", 2)):
			if not economy.consume_killstreak(armed_ks_id):
				cancel_arm()
				return false
		_fire_valkyrie_rpg(cfg)
		armed_rpg_shots -= 1
		if armed_rpg_shots <= 0:
			cancel_arm()
		else:
			wmd_arm_changed.emit(armed_ks_id, armed_rpg_shots)
			support_banner.emit("🚀 瓦尔基里核弹筒剩余 %d 发!" % armed_rpg_shots, cfg["accent"])
		return true

	# Ground-laser targeted strike
	var hit_pos := _raycast_aim_point()
	if not economy.consume_killstreak(armed_ks_id):
		cancel_arm()
		return false
	var fired_id := armed_ks_id
	cancel_arm()
	_execute_ground_ks(fired_id, cfg, hit_pos)
	return true

func _raycast_aim_point() -> Vector3:
	if player == null or player.camera == null or not is_inside_tree():
		return Vector3.ZERO
	var cam := player.camera
	var origin := cam.global_position
	var fwd := -cam.global_transform.basis.z.normalized()
	var w3d := get_world_3d()
	if w3d != null:
		var q := PhysicsRayQueryParameters3D.create(origin, origin + fwd * 120.0, 1 | 2)
		var res := w3d.direct_space_state.intersect_ray(q)
		if not res.is_empty():
			return res["position"] as Vector3
	# Fallback intersect ground plane y = 0
	if absf(fwd.y) > 0.04:
		var t := clampf(-origin.y / fwd.y, 4.0, 90.0)
		return origin + fwd * t
	return origin + Vector3(fwd.x, 0.0, fwd.z).normalized() * 24.0

func _fire_valkyrie_rpg(cfg: Dictionary) -> void:
	if effects_root == null or player == null or player.camera == null:
		return
	var origin := player.camera.global_position
	var fwd := -player.camera.global_transform.basis.z.normalized()
	var p := Projectile.new()
	p.kind = "explosive"
	p.damage = float(cfg.get("damage", 1450.0))
	p.blast_radius = float(cfg.get("radius", 11.0))
	p.armor_pierce_ratio = float(cfg.get("armor_pierce", 0.78))
	p.gravity_scale = 0.05
	p.self_explosive_mult = 0.0
	p.source_player = player
	p.velocity = fwd * 36.0
	effects_root.add_child(p)
	p.global_position = origin + fwd * 1.1
	if player.viewmodel != null:
		player.viewmodel.kick(2.0, false, false)
	if sfx != null:
		sfx.play("launcher", -1.0, 0.72)

func _execute_instant_ks(ks_id: String, cfg: Dictionary) -> void:
	match ks_id:
		"attack_chopper":
			_spawn_attack_chopper(cfg)
		"micro_nuke":
			_trigger_micro_nuke(cfg)

func _execute_ground_ks(ks_id: String, cfg: Dictionary, target_pos: Vector3) -> void:
	match ks_id:
		"precision_airstrike":
			_call_precision_airstrike(cfg, target_pos)
		"orbital_emp":
			_detonate_orbital_emp(cfg, target_pos)
		"orbital_ion":
			_call_orbital_ion(cfg, target_pos)

# ==============================================================================
# 1. 3D ATTACK CHOPPER GUNSHIP (Spinning Rotors + 30mm Cannon + Hydra Rockets)
# ==============================================================================
func _spawn_attack_chopper(cfg: Dictionary) -> void:
	# If one is already flying, extend its loiter duration cleanly!
	if not active_chopper.is_empty() and is_instance_valid(active_chopper.get("root")):
		active_chopper["time_left"] = minf(40.0, float(active_chopper["time_left"]) + float(cfg.get("duration", 25.0)))
		support_banner.emit("🚁 武装直升机已加注燃料 · 延长滞空支援!", cfg["accent"])
		return

	var root := Node3D.new()
	root.name = "AttackChopperGunship"
	add_child(root)

	var cache := get_node_or_null("/root/AssetCache")
	var body_res: PackedScene = cache.get_packed("res://assets/generated/support/support_chopper_body.glb") if (cache != null and cache.has_method("get_packed")) else (load("res://assets/generated/support/support_chopper_body.glb") as PackedScene)
	if body_res != null:
		root.add_child(body_res.instantiate())

	var main_rotor := Node3D.new()
	main_rotor.position = Vector3(0.0, 1.55, -0.1)
	var r_res: PackedScene = cache.get_packed("res://assets/generated/support/support_chopper_rotor.glb") if (cache != null and cache.has_method("get_packed")) else (load("res://assets/generated/support/support_chopper_rotor.glb") as PackedScene)
	if r_res != null:
		main_rotor.add_child(r_res.instantiate())
	root.add_child(main_rotor)

	var tail_rotor := Node3D.new()
	tail_rotor.position = Vector3(0.28, 0.85, 6.4)
	var tr_res: PackedScene = cache.get_packed("res://assets/generated/support/support_chopper_tailrotor.glb") if (cache != null and cache.has_method("get_packed")) else (load("res://assets/generated/support/support_chopper_tailrotor.glb") as PackedScene)
	if tr_res != null:
		tail_rotor.add_child(tr_res.instantiate())
	root.add_child(tail_rotor)

	var searchlight := OmniLight3D.new()
	searchlight.position = Vector3(0.0, -1.2, -2.5)
	searchlight.light_color = Color(0.24, 0.90, 1.0)
	searchlight.light_energy = 5.5
	searchlight.omni_range = 32.0
	root.add_child(searchlight)

	var dur := float(cfg.get("duration", 25.0))
	active_chopper = {
		"root": root,
		"rotor": main_rotor,
		"tail_rotor": tail_rotor,
		"time_left": dur,
		"max_time": dur,
		"angle": 0.0,
		"cannon_cd": 0.25,
		"rocket_cd": 2.4,
		"sfx_cd": 0.0,
		"cannon_dmg": float(cfg.get("cannon_dmg", 115.0)),
		"rocket_dmg": float(cfg.get("rocket_dmg", 520.0)),
		"kills": 0,
	}
	root.global_position = Vector3(26.0, 17.5, -18.0)
	if sfx != null:
		sfx.play("chopper", -2.0, 0.95)
	support_banner.emit("🚁 重装武装直升机已抵达战区 · 25s 全自动火力压制!", cfg["accent"])

# ==============================================================================
# 2. 3D STEALTH STRIKER JET CARPET BOMBING
# ==============================================================================
func _call_precision_airstrike(cfg: Dictionary, target_pos: Vector3) -> void:
	var dir := Vector3(1.0, 0.0, 0.0)
	if player != null and player.camera != null:
		var pf := -player.camera.global_transform.basis.z
		pf.y = 0.0
		if pf.length_squared() > 0.02:
			dir = pf.normalized()

	var beacon := _spawn_smoke_beacon(target_pos, Color(1.0, 0.28, 0.14), 2.4)
	var cache := get_node_or_null("/root/AssetCache")
	var jet_root := Node3D.new()
	jet_root.name = "StrikerJetFlyover"
	var j_res: PackedScene = cache.get_packed("res://assets/generated/support/support_striker_jet.glb") if (cache != null and cache.has_method("get_packed")) else (load("res://assets/generated/support/support_striker_jet.glb") as PackedScene)
	if j_res != null:
		jet_root.add_child(j_res.instantiate())
	add_child(jet_root)
	var start_pos := target_pos - dir * 85.0 + Vector3(0.0, 22.0, 0.0)
	jet_root.global_position = start_pos
	jet_root.rotation.y = atan2(-dir.x, -dir.z)

	var bombs := int(cfg.get("bombs", 5))
	var bomb_pts: Array[Vector3] = []
	for i in range(bombs):
		var offset := (float(i) - float(bombs - 1) * 0.5) * 6.5
		bomb_pts.append(target_pos + dir * offset)

	active_airstrikes.append({
		"jet": jet_root,
		"beacon": beacon,
		"dir": dir,
		"speed": 78.0,
		"timer": 0.0,
		"drop_start": 0.95,
		"next_bomb": 0,
		"bomb_pts": bomb_pts,
		"damage": float(cfg.get("damage", 820.0)),
		"radius": float(cfg.get("radius", 9.5)),
		"pierce": float(cfg.get("armor_pierce", 0.65)),
	})
	if sfx != null:
		sfx.play("jet", -1.5, 1.0)
	support_banner.emit("✈ 强击机已锁定坐标 · 串联地毯式轰炸即将抵达!", cfg["accent"])

# ==============================================================================
# 3. ORBITAL EMP BLACKOUT DOME
# ==============================================================================
func _detonate_orbital_emp(cfg: Dictionary, center: Vector3) -> void:
	var radius := float(cfg.get("radius", 26.0))
	var dmg := float(cfg.get("damage", 280.0))
	var stun := float(cfg.get("stun_dur", 5.5))
	var vuln := float(cfg.get("vuln_dur", 10.0))

	var affected := 0
	if is_inside_tree():
		for e in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(e) or not (e is EnemyUnit):
				continue
			var eu := e as EnemyUnit
			if eu.global_position.distance_to(center) <= radius:
				affected += 1
				eu.apply_armor_shred(0.70, vuln)
				eu.apply_brittle(0.50 if eu.role == "boss" else 0.25, vuln)
				if eu.role != "boss":
					eu.apply_stagger(stun)
				else:
					eu.apply_stagger(1.6)
				var dealt := eu.take_damage(dmg, false, 0.85, player)
				if player != null:
					player.damage_dealt += dealt
					player.damage_number_spawned.emit(eu.global_position + Vector3(0.0, 1.4, 0.0), dealt, false, "ARC")

	var dome := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 1.0
	sph.height = 2.0
	dome.mesh = sph
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.45, 0.72, 1.0, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	dome.material_override = mat
	add_child(dome)
	dome.global_position = center + Vector3(0.0, 0.5, 0.0)
	active_emp_domes.append({"node": dome, "mat": mat, "ttl": 0.95, "max_ttl": 0.95, "max_rad": radius})
	if sfx != null:
		sfx.play("emp", -1.0, 0.92)
	support_banner.emit("⚡ 天基 EMP 引爆 · 瘫痪并剥甲 %d 台敌机!" % affected, cfg["accent"])

# ==============================================================================
# 4. HAMMER OF DAWN · TRACKING ORBITAL ION CANNON
# ==============================================================================
func _call_orbital_ion(cfg: Dictionary, start_pos: Vector3) -> void:
	var root := Node3D.new()
	root.name = "OrbitalIonBeam"
	add_child(root)
	root.global_position = start_pos

	var rad := float(cfg.get("radius", 6.5))
	var outer := MeshInstance3D.new()
	var ocyl := CylinderMesh.new()
	ocyl.top_radius = rad * 0.45
	ocyl.bottom_radius = rad * 0.52
	ocyl.height = 55.0
	outer.mesh = ocyl
	var omat := StandardMaterial3D.new()
	omat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	omat.albedo_color = Color(0.16, 0.88, 1.0, 0.58)
	omat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	outer.material_override = omat
	outer.position = Vector3(0.0, 27.5, 0.0)
	root.add_child(outer)

	var core := MeshInstance3D.new()
	var ccyl := CylinderMesh.new()
	ccyl.top_radius = rad * 0.18
	ccyl.bottom_radius = rad * 0.22
	ccyl.height = 55.0
	core.mesh = ccyl
	var cmat := StandardMaterial3D.new()
	cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cmat.albedo_color = Color(0.92, 0.98, 1.0, 0.92)
	cmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	core.material_override = cmat
	core.position = Vector3(0.0, 27.5, 0.0)
	root.add_child(core)

	var ring := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = rad * 0.85
	tor.outer_radius = rad
	ring.mesh = tor
	ring.material_override = omat
	ring.position = Vector3(0.0, 0.25, 0.0)
	root.add_child(ring)

	var light := OmniLight3D.new()
	light.position = Vector3(0.0, 3.0, 0.0)
	light.light_color = Color(0.24, 0.94, 1.0)
	light.light_energy = 8.0
	light.omni_range = 24.0
	root.add_child(light)

	var dur := float(cfg.get("duration", 5.5))
	active_ion_beams.append({
		"root": root,
		"outer": outer,
		"ring": ring,
		"time_left": dur,
		"max_time": dur,
		"dps": float(cfg.get("dps", 680.0)),
		"radius": rad,
		"pierce": float(cfg.get("armor_pierce", 0.82)),
		"tick_cd": 0.0,
	})
	if sfx != null:
		sfx.play("ion", -1.0, 0.95)
	support_banner.emit("☄ 轨道离子炮启动 · 移动准星引导毁灭光柱扫射 5.5s!", cfg["accent"])

# ==============================================================================
# 5. TACTICAL MICRO-NUKE (Arena-Wide Emergency Reset + Boss 35% Chunk)
# ==============================================================================
func _trigger_micro_nuke(cfg: Dictionary) -> void:
	var delay := float(cfg.get("delay", 2.4))
	active_nukes.append({
		"timer": delay,
		"max_delay": delay,
		"flat_damage": float(cfg.get("flat_damage", 2200.0)),
		"boss_pct": float(cfg.get("boss_pct", 0.35)),
	})
	if sfx != null:
		sfx.play("wave", -1.0, 0.65)
	support_banner.emit("☢ 战术微核已发射 · %.1f 秒后全图冲击波清场!" % delay, cfg["accent"])

func _detonate_micro_nuke(n: Dictionary) -> void:
	var flat_dmg := float(n["flat_damage"])
	var boss_pct := float(n["boss_pct"])
	var killed := 0
	var blast_center := player.global_position if is_instance_valid(player) else Vector3.ZERO
	if is_inside_tree():
		var enemies := get_tree().get_nodes_in_group("enemies").duplicate()
		for e in enemies:
			if not is_instance_valid(e) or not (e is EnemyUnit):
				continue
			var eu := e as EnemyUnit
			var dmg := flat_dmg
			if eu.role == "boss":
				dmg = maxf(flat_dmg * 0.75, eu.max_hp * boss_pct)
			var dealt := eu.take_damage(dmg, false, 0.92, player)
			if player != null:
				player.damage_dealt += dealt
			if eu.hp <= 0.0:
				killed += 1
	if effects_root != null:
		Projectile._spawn_blast_vfx(effects_root, blast_center + Vector3(0.0, 2.0, 0.0), 42.0, Color(1.0, 0.84, 0.24))
		Projectile._spawn_blast_vfx(effects_root, blast_center + Vector3(0.0, 12.0, 0.0), 26.0, Color(1.0, 0.44, 0.12))
	if player != null:
		player.activate_overdrive_surge()
	if sfx != null:
		sfx.play("nuke", 0.0, 0.88)
	nuke_flash_triggered.emit(0.88)
	support_banner.emit("☢ 战术微核引爆完成 · 蒸发 %d 台敌机 · 全域极速狂飙!" % killed, UIStyle.ACCENT_GOLD)

func _spawn_smoke_beacon(pos: Vector3, col: Color, dur: float) -> Node3D:
	var m := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.75
	cyl.bottom_radius = 0.18
	cyl.height = 14.0
	m.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(col.r, col.g, col.b, 0.48)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material_override = mat
	add_child(m)
	m.global_position = pos + Vector3(0.0, 7.0, 0.0)
	var tw := m.create_tween()
	tw.tween_property(mat, "albedo_color:a", 0.0, dur)
	tw.tween_callback(m.queue_free)
	return m

# ==============================================================================
# FRAME TICK
# ==============================================================================
func _process(delta: float) -> void:
	if economy != null:
		economy.tick_combo(delta)

	# Update ground laser reticle while armed
	if armed_ks_id != "" and _aim_marker != null:
		var cfg := KillstreakCatalog.get_item(armed_ks_id)
		if String(cfg.get("targeting", "")) == "ground_laser":
			_aim_point = _raycast_aim_point()
			_aim_valid = true
			_aim_marker.visible = true
			_aim_marker.global_position = _aim_point
			_aim_ring.rotation.y += delta * 2.4
		else:
			_aim_marker.visible = false

	_tick_chopper(delta)
	_tick_airstrikes(delta)
	_tick_ion_beams(delta)
	_tick_emp_domes(delta)
	_tick_nukes(delta)
	_emit_support_telemetry()

func _tick_chopper(delta: float) -> void:
	if active_chopper.is_empty():
		return
	var root: Node3D = active_chopper.get("root")
	if not is_instance_valid(root):
		active_chopper.clear()
		return
	var tl: float = float(active_chopper["time_left"]) - delta
	active_chopper["time_left"] = tl
	if tl <= 0.0:
		root.queue_free()
		active_chopper.clear()
		support_banner.emit("🚁 武装直升机弹药耗尽返航", UIStyle.ACCENT_CYAN)
		return

	# Spin main & tail rotors rapidly
	var mrot: Node3D = active_chopper["rotor"]
	var trot: Node3D = active_chopper["tail_rotor"]
	if is_instance_valid(mrot): mrot.rotation.y += delta * 26.0
	if is_instance_valid(trot): trot.rotation.x += delta * 34.0

	# Orbit over center of arena
	var ang: float = float(active_chopper["angle"]) + delta * 0.48
	active_chopper["angle"] = ang
	var orbit_pos := Vector3(cos(ang) * 24.0, 17.0 + sin(ang * 2.0) * 1.1, sin(ang) * 18.0)
	root.global_position = root.global_position.lerp(orbit_pos, minf(1.0, delta * 3.0))

	active_chopper["sfx_cd"] = float(active_chopper["sfx_cd"]) - delta
	if float(active_chopper["sfx_cd"]) <= 0.0:
		active_chopper["sfx_cd"] = 0.55
		if sfx != null:
			sfx.play("chopper", -12.0, randf_range(0.95, 1.05))

	# Acquire highest-threat enemy
	var target: EnemyUnit = _pick_best_enemy(root.global_position, 85.0)
	if target != null:
		var look_dir := target.global_position - root.global_position
		look_dir.y = 0.0
		if look_dir.length_squared() > 0.1:
			root.rotation.y = lerp_angle(root.rotation.y, atan2(-look_dir.x, -look_dir.z), minf(1.0, delta * 4.5))
		var muzzle := root.global_position + Vector3(0.0, -1.2, 0.0)
		var tpos := target.global_position + Vector3(0.0, 1.0, 0.0)

		# 30mm Autocannon bursts (7.5 RPS)
		active_chopper["cannon_cd"] = float(active_chopper["cannon_cd"]) - delta
		if float(active_chopper["cannon_cd"]) <= 0.0:
			active_chopper["cannon_cd"] = 0.14
			var dealt := target.take_damage(float(active_chopper["cannon_dmg"]), false, 0.40, player)
			if player != null:
				player.damage_dealt += dealt
				player.damage_number_spawned.emit(tpos + Vector3(0, 0.4, 0), dealt, false, "CHOPPER")
			if target.hp <= 0.0:
				active_chopper["kills"] = int(active_chopper["kills"]) + 1
			if effects_root != null:
				WeaponViewmodel.spawn_tracer(effects_root, muzzle, tpos, Color(0.28, 0.94, 1.0), 0.08)
				WeaponViewmodel.spawn_impact_spark(effects_root, tpos, Color(1.0, 0.74, 0.22))
			if sfx != null:
				sfx.play("smg", -10.0, 0.72)

		# Hydra Rocket Salvo every 2.8s
		active_chopper["rocket_cd"] = float(active_chopper["rocket_cd"]) - delta
		if float(active_chopper["rocket_cd"]) <= 0.0 and effects_root != null:
			active_chopper["rocket_cd"] = 2.8
			var rp := Projectile.new()
			rp.kind = "explosive"
			rp.damage = float(active_chopper["rocket_dmg"])
			rp.blast_radius = 6.5
			rp.armor_pierce_ratio = 0.55
			rp.gravity_scale = 0.05
			rp.self_explosive_mult = 0.0
			rp.source_player = player
			rp.velocity = (tpos - muzzle).normalized() * 44.0
			effects_root.add_child(rp)
			rp.global_position = muzzle
			if sfx != null:
				sfx.play("launcher", -6.0, 1.15)
	else:
		# Face orbit tangent when no enemies
		root.rotation.y = lerp_angle(root.rotation.y, -ang, minf(1.0, delta * 3.0))

func _tick_airstrikes(delta: float) -> void:
	for i in range(active_airstrikes.size() - 1, -1, -1):
		var a: Dictionary = active_airstrikes[i]
		a["timer"] = float(a["timer"]) + delta
		var jet: Node3D = a["jet"]
		if is_instance_valid(jet):
			jet.global_position += (a["dir"] as Vector3) * float(a["speed"]) * delta
		var t: float = float(a["timer"])
		var drop_start: float = float(a["drop_start"])
		var bpts: Array = a["bomb_pts"]
		var nb: int = int(a["next_bomb"])
		if nb < bpts.size() and t >= drop_start + float(nb) * 0.16:
			var bp: Vector3 = bpts[nb]
			_apply_airstrike_blast(bp, float(a["damage"]), float(a["radius"]), float(a["pierce"]))
			a["next_bomb"] = nb + 1
		if t >= 3.2:
			if is_instance_valid(jet):
				jet.queue_free()
			active_airstrikes.remove_at(i)

func _apply_airstrike_blast(center: Vector3, dmg: float, radius: float, pierce: float) -> void:
	if is_inside_tree():
		for e in get_tree().get_nodes_in_group("enemies").duplicate():
			if not is_instance_valid(e) or not (e is EnemyUnit):
				continue
			var eu := e as EnemyUnit
			var d := eu.global_position.distance_to(center)
			if d <= radius:
				var falloff := clampf(1.1 - (d / maxf(1.0, radius)) * 0.45, 0.55, 1.0)
				var dealt := eu.take_damage(dmg * falloff, false, pierce, player)
				eu.apply_stagger(1.4)
				if player != null:
					player.damage_dealt += dealt
					player.damage_number_spawned.emit(eu.global_position + Vector3(0.0, 1.4, 0.0), dealt, false, "BURN")
	if effects_root != null:
		Projectile._spawn_blast_vfx(effects_root, center + Vector3(0.0, 0.8, 0.0), radius, Color(1.0, 0.48, 0.12))
	if sfx != null:
		sfx.play("explosion", -2.0, randf_range(0.84, 1.02))

func _tick_ion_beams(delta: float) -> void:
	for i in range(active_ion_beams.size() - 1, -1, -1):
		var b: Dictionary = active_ion_beams[i]
		b["time_left"] = float(b["time_left"]) - delta
		var root: Node3D = b["root"]
		if float(b["time_left"]) <= 0.0 or not is_instance_valid(root):
			if is_instance_valid(root):
				root.queue_free()
			active_ion_beams.remove_at(i)
			continue
		# Smoothly steer beam toward live player crosshair!
		if is_instance_valid(player) and player.input_enabled:
			var aim := _raycast_aim_point()
			root.global_position = root.global_position.lerp(aim, minf(1.0, delta * 3.8))
		var ring: Node3D = b["ring"]
		if is_instance_valid(ring):
			ring.rotation.y += delta * 6.0
		b["tick_cd"] = float(b["tick_cd"]) - delta
		if float(b["tick_cd"]) <= 0.0:
			b["tick_cd"] = 0.18
			var rad := float(b["radius"])
			var tick_dmg := float(b["dps"]) * 0.18
			var pierce := float(b["pierce"])
			if is_inside_tree():
				for e in get_tree().get_nodes_in_group("enemies").duplicate():
					if not is_instance_valid(e) or not (e is EnemyUnit):
						continue
					var eu := e as EnemyUnit
					if Vector2(eu.global_position.x - root.global_position.x, eu.global_position.z - root.global_position.z).length() <= rad:
						var dealt := eu.take_damage(tick_dmg, false, pierce, player)
						if player != null:
							player.damage_dealt += dealt
							player.damage_number_spawned.emit(eu.global_position + Vector3(0.0, 1.4, 0.0), dealt, false, "ARC")
			if effects_root != null:
				WeaponViewmodel.spawn_impact_spark(effects_root, root.global_position + Vector3(0.0, 0.6, 0.0), Color(0.24, 0.96, 1.0))

func _tick_emp_domes(delta: float) -> void:
	for i in range(active_emp_domes.size() - 1, -1, -1):
		var d: Dictionary = active_emp_domes[i]
		d["ttl"] = float(d["ttl"]) - delta
		var node: Node3D = d["node"]
		if float(d["ttl"]) <= 0.0 or not is_instance_valid(node):
			if is_instance_valid(node):
				node.queue_free()
			active_emp_domes.remove_at(i)
			continue
		var prog := 1.0 - (float(d["ttl"]) / float(d["max_ttl"]))
		var cur_r := lerpf(2.0, float(d["max_rad"]), minf(1.0, prog * 2.2))
		node.scale = Vector3(cur_r, cur_r * 0.55, cur_r)
		(d["mat"] as StandardMaterial3D).albedo_color.a = (1.0 - prog) * 0.52

func _tick_nukes(delta: float) -> void:
	for i in range(active_nukes.size() - 1, -1, -1):
		var n: Dictionary = active_nukes[i]
		n["timer"] = float(n["timer"]) - delta
		if float(n["timer"]) <= 0.0:
			_detonate_micro_nuke(n)
			active_nukes.remove_at(i)

func _pick_best_enemy(origin: Vector3, max_range: float) -> EnemyUnit:
	if not is_inside_tree():
		return null
	var best: EnemyUnit = null
	var best_score := -1.0
	for n in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(n) or not (n is EnemyUnit):
			continue
		var eu := n as EnemyUnit
		var dist := origin.distance_to(eu.global_position)
		if dist > max_range:
			continue
		var score := eu.hp * (2.5 if eu.role == "boss" else (1.5 if eu.role == "heavy" else 1.0)) - dist * 1.5
		if score > best_score:
			best_score = score
			best = eu
	return best

func _emit_support_telemetry() -> void:
	if not active_nukes.is_empty():
		var n: Dictionary = active_nukes[0]
		var pct := 1.0 - clampf(float(n["timer"]) / maxf(0.1, float(n["max_delay"])), 0.0, 1.0)
		active_support_updated.emit("☢ 战术微核引爆倒计时 %.1fs" % maxf(0.0, float(n["timer"])), pct, UIStyle.ACCENT_GOLD)
	elif not active_ion_beams.is_empty():
		var b: Dictionary = active_ion_beams[0]
		var pct := clampf(float(b["time_left"]) / maxf(0.1, float(b["max_time"])), 0.0, 1.0)
		active_support_updated.emit("☄ 轨道离子光柱扫射中 %.1fs (移动准星引导)" % maxf(0.0, float(b["time_left"])), pct, UIStyle.ACCENT_CYAN)
	elif not active_chopper.is_empty():
		var pct := clampf(float(active_chopper["time_left"]) / maxf(0.1, float(active_chopper["max_time"])), 0.0, 1.0)
		active_support_updated.emit("🚁 武装直升机滞空 %.1fs · 击杀 %d" % [maxf(0.0, float(active_chopper["time_left"])), int(active_chopper["kills"])], pct, UIStyle.ACCENT_CYAN)
	else:
		active_support_updated.emit("", 0.0, Color.WHITE)
