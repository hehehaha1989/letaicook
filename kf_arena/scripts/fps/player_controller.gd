class_name PlayerController
extends CharacterBody3D

## First-person controller with full Killing Floor 2 x Payday 2 perk combat hooks,
## Overdrive Surge (dual-benefit Overclock), FPS Melee Slash/Parry/Chainsaw,
## Tesla Chain-Lightning, and Gunsmith Conversion Kits.

signal hud_event(text: String, color: Color)
signal hitmarker_triggered(is_headshot: bool, is_kill: bool)
signal damage_taken_fx
signal damage_number_spawned(world_pos: Vector3, amount: float, is_headshot: bool, tag: String)
signal weapon_changed(weapon_id: String, eff_stats: Dictionary)
signal player_died
signal interact_requested
signal trader_quick_requested
signal pause_requested
signal overclock_trigger_requested

const BASE_MOVE_SPEED: float = 7.4
const SPRINT_MULT: float = 1.42
const CROUCH_MULT: float = 0.58
const JUMP_VEL: float = 7.2
const MOUSE_SENS: float = 0.0024

var economy: EconomyManager = null
var sfx: SfxSynth = null
var world_effects_root: Node = null
var perk_mods: Dictionary = {}

var max_hp: float = 100.0
var hp: float = 100.0
var reveal_enemies: bool = false
var input_enabled: bool = true
var is_sprinting: bool = false
var is_crouching: bool = false
var is_ads: bool = false
var is_blocking: bool = false
var is_dead: bool = false
var overclock_active: bool = false
var overdrive_timer: float = 0.0

var current_weapon_id: String = "med_dart_pistol"
var current_slot: String = "secondary"
var _fire_cd: float = 0.0
var _heal_dart_cd: float = 0.0
var _syringe_cd: float = 0.0
var _syringe_max_cd: float = 16.0
var _reload_timer: float = 0.0
var _reload_total: float = 1.0
var _melee_cd: float = 0.0
var _recoil_recover_pitch: float = 0.0

# Perk dynamic buff states
var inspire_timer: float = 0.0
var rack_stacks: int = 0
var rack_timer: float = 0.0
var stoic_dot_pool: float = 0.0
var _anarchist_cd_timer: float = 0.0
var _second_wind_used: bool = false
var _shockwave_used: bool = false
var _focus_active: bool = false
var _grinder_stacks: int = 0
var _dodge_buff_timer: float = 0.0
var _parry_fury_timer: float = 0.0
var _biosurge_timer: float = 0.0
var _biosurge_tick: float = 0.0
var _grenade_cd: float = 0.0
var time_since_damage: float = 99.0
var is_breathing_regen: bool = false

# Stats
var shots_fired: int = 0
var shots_hit: int = 0
var damage_dealt: float = 0.0
var headshots_landed: int = 0

var camera: Camera3D = null
var viewmodel: WeaponViewmodel = null

func _ready() -> void:
	collision_layer = 8
	collision_mask = 1
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.8
	cs.shape = cap
	cs.position = Vector3(0.0, 0.9, 0.0)
	add_child(cs)

	camera = Camera3D.new()
	camera.position = Vector3(0.0, 1.62, 0.0)
	camera.fov = 78.0
	add_child(camera)

	viewmodel = WeaponViewmodel.new()
	camera.add_child(viewmodel)

func setup_player(p_economy: EconomyManager, p_sfx: SfxSynth, p_effects_root: Node) -> void:
	economy = p_economy
	sfx = p_sfx
	world_effects_root = p_effects_root
	perk_mods = economy.perk_mods
	max_hp = float(perk_mods["max_hp"])
	hp = max_hp
	reveal_enemies = bool(perk_mods["reveal_stealth_and_hp"])
	_syringe_max_cd = 16.0 * float(perk_mods["syringe_cd_mult"])
	is_dead = false
	overdrive_timer = 0.0
	is_blocking = false
	_parry_fury_timer = 0.0
	reset_wave_flags()
	switch_to_weapon(economy.get_first_owned_weapon())

func reset_wave_flags() -> void:
	_second_wind_used = false
	_shockwave_used = false

func get_current_eff_stats() -> Dictionary:
	if economy == null:
		return WeaponCatalog.get_weapon(current_weapon_id)
	return economy.get_effective_stats(current_weapon_id)

func get_current_ammo() -> Dictionary:
	if economy == null or not economy.owned_weapons.has(current_weapon_id):
		return {"mag": 0, "reserve": 0, "max_mag": 1, "max_reserve": 1, "infinite": false}
	var e: Dictionary = economy.owned_weapons[current_weapon_id]
	var eff := get_current_eff_stats()
	var inf := (String(eff.get("fire_mode", "")) == "melee_slash")
	return {
		"mag": int(e["mag"]),
		"reserve": int(e["reserve"]),
		"max_mag": int(eff["mag_size"]),
		"max_reserve": int(eff["max_reserve"]),
		"infinite": inf,
	}

func get_reload_progress() -> float:
	if _reload_timer <= 0.0 or _reload_total <= 0.0:
		return 0.0
	return clampf(1.0 - (_reload_timer / _reload_total), 0.0, 1.0)

func get_current_dodge_chance() -> float:
	var d := float(perk_mods.get("dodge_base", 0.0))
	if is_sprinting:
		d += float(perk_mods.get("dodge_sprint_bonus", 0.0))
	if is_crouching and PerkCatalog.has_talent(perk_mods.get("talents", []), "ph_sneaky"):
		d += 0.08
	if overclock_active and PerkCatalog.has_talent(perk_mods.get("talents", []), "ph_ghost"):
		d = maxf(d, 0.65)
	return clampf(d, 0.0, 0.75)

func get_syringe_cd() -> float:
	return maxf(0.0, _syringe_cd)

func get_syringe_max_cd() -> float:
	return maxf(1.0, _syringe_max_cd)

func get_heal_dart_cd() -> float:
	return maxf(0.0, _heal_dart_cd)

func switch_to_slot(slot: String) -> bool:
	if economy == null:
		return false
	var wid: String = String(economy.equipped_slots.get(slot, ""))
	if wid == "" or not economy.owned_weapons.has(wid):
		return false
	return switch_to_weapon(wid)

func switch_to_weapon(weapon_id: String) -> bool:
	if economy == null or not economy.owned_weapons.has(weapon_id):
		return false
	current_weapon_id = weapon_id
	var eff := get_current_eff_stats()
	current_slot = String(eff["slot"])
	_reload_timer = 0.0
	is_blocking = false
	if viewmodel != null:
		viewmodel.equip_model(weapon_id)
		viewmodel.is_reloading = false
		viewmodel.is_blocking = false
	weapon_changed.emit(weapon_id, eff)
	return true

func _unhandled_input(event: InputEvent) -> void:
	if is_dead:
		return
	if event.is_action_pressed("interact"):
		interact_requested.emit()
		return
	if not input_enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var mm := event as InputEventMouseMotion
		var sm := get_node_or_null("/root/SaveManager")
		var sens_mult: float = float(sm.mouse_sensitivity) if sm != null else 1.0
		rotation.y -= mm.relative.x * MOUSE_SENS * sens_mult
		camera.rotation.x = clampf(camera.rotation.x - mm.relative.y * MOUSE_SENS * sens_mult, deg_to_rad(-82.0), deg_to_rad(82.0))
	elif event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cycle_slot(-1)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cycle_slot(1)
	if event.is_action_pressed("slot_1"):
		switch_to_slot("secondary")
	elif event.is_action_pressed("slot_2"):
		switch_to_slot("primary")
	elif event.is_action_pressed("slot_3"):
		switch_to_slot("special")
	elif event.is_action_pressed("reload"):
		start_reload()
	elif event.is_action_pressed("quick_heal"):
		use_class_syringe()
	elif event.is_action_pressed("melee"):
		do_melee_bash()
	elif event.is_action_pressed("throw_grenade"):
		throw_grenade()
	elif event.is_action_pressed("trigger_overclock"):
		overclock_trigger_requested.emit()

func _cycle_slot(dir: int) -> void:
	var slots: Array[String] = ["secondary", "primary", "special"]
	var cur_idx := slots.find(current_slot)
	for step in range(1, 4):
		var next_idx := (cur_idx + dir * step + 3) % 3
		if switch_to_slot(slots[next_idx]):
			return

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	# Compensate slow-mo during Overclock so player feels crisp & heroic
	var dt := delta
	var real_dt := delta
	if overclock_active:
		var desired := float(perk_mods.get("oc_player_speed_factor", 0.65))
		if String(perk_mods.get("perk_id", "")) == "berserker" and PerkCatalog.has_talent(perk_mods.get("talents", []), "bz_spartan"):
			desired = 1.0
		var cur_ts := maxf(0.15, Engine.time_scale)
		real_dt = delta / cur_ts
		dt = delta * (desired / cur_ts)

	_tick_timers_and_passives(dt, real_dt)

	if not input_enabled:
		velocity.x = move_toward(velocity.x, 0.0, 20.0 * dt)
		velocity.z = move_toward(velocity.z, 0.0, 20.0 * dt)
		if not is_on_floor():
			velocity.y -= 18.0 * dt
		move_and_slide()
		return

	# Movement input
	var input_vec := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var move_dir := (transform.basis * Vector3(input_vec.x, 0.0, input_vec.y))
	if move_dir.length_squared() > 1.0:
		move_dir = move_dir.normalized()

	is_crouching = Input.is_action_pressed("crouch")
	is_sprinting = Input.is_action_pressed("sprint") and move_dir.length() > 0.1 and not is_crouching

	var spd := BASE_MOVE_SPEED * float(perk_mods.get("move_speed_mult", 1.0))
	if overdrive_timer > 0.0:
		spd *= 1.25
	if inspire_timer > 0.0:
		spd *= (1.0 + float(perk_mods.get("inspire_speed_bonus", 0.0)))
	if rack_stacks > 0 and String(perk_mods.get("perk_id", "")) == "phantom":
		spd *= (1.0 + rack_stacks * 0.05)
	if is_sprinting:
		spd *= SPRINT_MULT
	elif is_crouching:
		spd *= CROUCH_MULT

	var target_cam_y := 1.12 if is_crouching else 1.62
	camera.position.y = lerpf(camera.position.y, target_cam_y, minf(1.0, dt * 12.0))

	if is_on_floor():
		if Input.is_action_just_pressed("jump"):
			velocity.y = JUMP_VEL
	else:
		velocity.y -= 18.0 * dt

	velocity.x = move_dir.x * spd
	velocity.z = move_dir.z * spd
	move_and_slide()

	# Marksman Stationary Focus
	var flat_speed := Vector2(velocity.x, velocity.z).length()
	var can_move_focus := PerkCatalog.has_talent(perk_mods.get("talents", []), "mk_mobility")
	_focus_active = (float(perk_mods.get("focus_dmg_bonus", 0.0)) > 0.0) and (is_crouching or flat_speed < (3.8 if can_move_focus else 1.4))

	# ADS, Alt-Fire & Melee Parry Guard
	var eff := get_current_eff_stats()
	var alt_mode := String(eff["alt_fire"])
	if alt_mode == "heal_dart":
		is_ads = false
		is_blocking = false
		if Input.is_action_just_pressed("alt_fire"):
			fire_heal_dart()
	elif alt_mode == "melee_parry":
		is_ads = false
		var was_blocking := is_blocking
		is_blocking = Input.is_action_pressed("alt_fire")
		if was_blocking and not is_blocking and PerkCatalog.has_talent(perk_mods.get("talents", []), "bz_parry_fury"):
			_parry_fury_timer = 4.0
	else:
		is_blocking = false
		is_ads = Input.is_action_pressed("alt_fire")

	var sm_fov := get_node_or_null("/root/SaveManager")
	var base_fov: float = float(sm_fov.camera_fov) if sm_fov != null else 80.0
	var target_fov := (base_fov * 0.62) if (is_ads and String(eff["category"]) == "sniper") else ((base_fov * 0.82) if is_ads else base_fov)
	if overdrive_timer > 0.0 and not is_ads:
		target_fov += 4.5
	camera.fov = lerpf(camera.fov, target_fov, minf(1.0, dt * 14.0))
	if viewmodel != null:
		viewmodel.is_ads = is_ads
		viewmodel.is_blocking = is_blocking
		viewmodel.is_reloading = (_reload_timer > 0.0)
		viewmodel.add_walk_bob(flat_speed / BASE_MOVE_SPEED, dt)

	# Firing / Melee Swinging
	if Input.is_action_pressed("fire") and _fire_cd <= 0.0 and _reload_timer <= 0.0:
		var is_melee_w := String(eff["category"]) == "melee"
		if is_melee_w or not is_sprinting or bool(perk_mods.get("sprint_shoot", false)):
			fire_current_weapon()

	# Gentle recoil recovery
	if _recoil_recover_pitch > 0.0:
		var rec := minf(_recoil_recover_pitch, dt * 0.22)
		camera.rotation.x = clampf(camera.rotation.x - rec, deg_to_rad(-82.0), deg_to_rad(82.0))
		_recoil_recover_pitch -= rec

func _tick_timers_and_passives(dt: float, real_dt: float = -1.0) -> void:
	var rdt := real_dt if real_dt > 0.0 else dt
	if _fire_cd > 0.0: _fire_cd -= dt
	if _heal_dart_cd > 0.0: _heal_dart_cd -= dt
	if _syringe_cd > 0.0: _syringe_cd -= dt
	if _melee_cd > 0.0: _melee_cd -= dt
	if _grenade_cd > 0.0: _grenade_cd -= dt
	if _anarchist_cd_timer > 0.0: _anarchist_cd_timer -= dt
	if _dodge_buff_timer > 0.0: _dodge_buff_timer -= dt
	if _parry_fury_timer > 0.0: _parry_fury_timer -= dt
	if overdrive_timer > 0.0: overdrive_timer = maxf(0.0, overdrive_timer - rdt)
	if inspire_timer > 0.0: inspire_timer -= dt
	if rack_timer > 0.0:
		rack_timer -= dt
		if rack_timer <= 0.0:
			rack_stacks = 0

	# Overclock Heroic Fast Reload + Overdrive +35% Reload Surge
	if _reload_timer > 0.0:
		var reload_step := (rdt * 2.4) if overclock_active else (dt * (1.35 if overdrive_timer > 0.0 else 1.0))
		_reload_timer -= reload_step
		if _reload_timer <= 0.0:
			_finish_reload()

	# Universal Breathing Regeneration (Medic strong, Freelancer lite talent, others steady)
	time_since_damage += rdt
	var is_medic := (String(perk_mods.get("perk_id", "")) == "medic")
	var base_delay := 3.0 if is_medic else 5.5
	var regen_delay := maxf(1.5, base_delay + float(perk_mods.get("regen_delay_bonus", 0.0)))
	var regen_hps := (10.0 * float(perk_mods.get("heal_received_mult", 1.0))) if is_medic else 3.5
	var override_hps := float(perk_mods.get("regen_hps_override", 0.0))
	if override_hps > 0.0:
		regen_hps = maxf(regen_hps, override_hps)
	if time_since_damage >= regen_delay and hp < max_hp - 0.1 and stoic_dot_pool <= 0.5:
		is_breathing_regen = true
		hp = minf(max_hp, hp + regen_hps * rdt)
	else:
		is_breathing_regen = false

	# Demo Stoic delayed damage pool tick
	if stoic_dot_pool > 0.0:
		var dur := maxf(2.0, float(perk_mods.get("stoic_duration", 6.0)))
		var tick_dmg := minf(stoic_dot_pool, (stoic_dot_pool / dur + 2.5) * dt)
		stoic_dot_pool = maxf(0.0, stoic_dot_pool - tick_dmg)
		hp = maxf(1.0, hp - tick_dmg)

	# Pyro Grinder burning siphon
	var g_hps := float(perk_mods.get("grinder_hps", 0.0))
	if g_hps > 0.0 and is_inside_tree():
		var burning := 0
		for e in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(e) and e.has_method("is_burning") and e.is_burning():
				burning += 1
		_grinder_stacks = mini(burning, int(perk_mods.get("grinder_max_stacks", 3)))
		if _grinder_stacks > 0 and hp < max_hp:
			hp = minf(max_hp, hp + g_hps * float(_grinder_stacks) * dt)

	# Medic Bio-Surge aura tick
	if _biosurge_timer > 0.0:
		_biosurge_timer -= dt
		_biosurge_tick -= dt
		if _biosurge_tick <= 0.0:
			_biosurge_tick = 0.8
			apply_heal(8.0, true)

func start_reload() -> void:
	if economy == null or _reload_timer > 0.0:
		return
	var entry: Dictionary = economy.owned_weapons.get(current_weapon_id, {})
	if entry.is_empty():
		return
	var eff := get_current_eff_stats()
	if String(eff.get("fire_mode", "")) == "melee_slash":
		return
	if int(entry["mag"]) >= int(eff["mag_size"]) or int(entry["reserve"]) <= 0:
		return
	_reload_total = float(eff["reload_time"])
	_reload_timer = _reload_total

func _finish_reload() -> void:
	if economy == null or not economy.owned_weapons.has(current_weapon_id):
		return
	var entry: Dictionary = economy.owned_weapons[current_weapon_id]
	var eff := get_current_eff_stats()
	var need := int(eff["mag_size"]) - int(entry["mag"])
	var take := mini(need, int(entry["reserve"]))
	entry["mag"] = int(entry["mag"]) + take
	entry["reserve"] = int(entry["reserve"]) - take

func fire_current_weapon() -> bool:
	if economy == null or not economy.owned_weapons.has(current_weapon_id):
		return false
	var entry: Dictionary = economy.owned_weapons[current_weapon_id]
	var eff := get_current_eff_stats()
	var fmode := String(eff["fire_mode"])

	# Infinite-swing blade/axe melee ignores ammo depletion!
	if fmode != "melee_slash":
		if int(entry["mag"]) <= 0:
			start_reload()
			return false
		var inf_mag := overclock_active and (
			(String(perk_mods.get("perk_id", "")) == "phantom" and PerkCatalog.has_talent(perk_mods.get("talents", []), "ph_whirlwind"))
			or (String(perk_mods.get("perk_id", "")) == "pyro" and PerkCatalog.has_talent(perk_mods.get("talents", []), "pyro_inferno") and fmode == "flame")
		)
		var saw_save := (fmode == "melee_saw" and PerkCatalog.has_talent(perk_mods.get("talents", []), "bz_frenzy") and randf() < 0.5)
		if not inf_mag and not saw_save:
			entry["mag"] = int(entry["mag"]) - 1

	var rate := float(eff["fire_rate"])
	if overdrive_timer > 0.0:
		rate *= 1.35
	if inspire_timer > 0.0:
		rate *= (1.0 + float(perk_mods.get("inspire_fire_rate_bonus", 0.0)))
	if _dodge_buff_timer > 0.0:
		rate *= 1.25
	if _parry_fury_timer > 0.0 and String(eff["category"]) == "melee":
		rate *= 1.30
	if overclock_active and String(perk_mods.get("perk_id", "")) == "phantom" and PerkCatalog.has_talent(perk_mods.get("talents", []), "ph_whirlwind"):
		rate *= 1.40
	_fire_cd = 1.0 / maxf(0.25, rate)
	shots_fired += 1

	if viewmodel != null:
		if fmode == "melee_slash":
			viewmodel.swing_melee(String(eff["id"]) == "fire_axe")
		elif fmode == "melee_saw":
			viewmodel.pulse_chainsaw()
		else:
			viewmodel.kick(clampf(float(eff["recoil_pitch"]) * 0.45, 0.35, 1.8), fmode == "flame", false)

	if fmode not in ["melee_slash", "melee_saw"]:
		var recoil_rad := deg_to_rad(float(eff["recoil_pitch"]) * (float(perk_mods["focus_recoil_mult"]) if _focus_active else 1.0) * (0.65 if is_ads else 1.0))
		if camera != null:
			camera.rotation.x = clampf(camera.rotation.x + recoil_rad, deg_to_rad(-82.0), deg_to_rad(82.0))
		_recoil_recover_pitch += recoil_rad * 0.65

	_play_weapon_sfx(eff)

	var dmg_mult := 1.0
	if _focus_active:
		dmg_mult += float(perk_mods.get("focus_dmg_bonus", 0.0))
	if rack_stacks > 0:
		dmg_mult += float(rack_stacks) * float(perk_mods.get("rack_em_up_dmg", 0.0))
	if economy.armor > 0.0 and PerkCatalog.has_talent(perk_mods.get("talents", []), "br_juggernaut"):
		dmg_mult += 0.25
	if overdrive_timer > 0.0 and PerkCatalog.has_talent(perk_mods.get("talents", []), "fl_overdrive"):
		dmg_mult += 0.30
	if _parry_fury_timer > 0.0 and String(eff["category"]) == "melee":
		dmg_mult += 0.25
	if overclock_active and String(eff["category"]) == "melee" and PerkCatalog.has_talent(perk_mods.get("talents", []), "bz_spartan"):
		dmg_mult += 0.50

	var base_dmg := float(eff["damage"]) * dmg_mult
	var origin := camera.global_position if (camera != null and camera.is_inside_tree()) else (position + Vector3(0.0, 1.5, 0.0))
	var fwd := (-camera.global_transform.basis.z.normalized()) if (camera != null and camera.is_inside_tree()) else Vector3(0.0, 0.0, -1.0)

	if fmode in ["melee_slash", "melee_saw"]:
		_fire_melee_weapon(origin, fwd, base_dmg, eff)
	elif fmode == "tesla_arc":
		_fire_tesla_arc(origin, fwd, base_dmg, eff)
	elif fmode == "flame":
		_fire_flame_cone(origin, fwd, base_dmg, eff)
	elif fmode in ["projectile_explosive", "projectile_cryo"]:
		_fire_projectile(origin, fwd, base_dmg, eff, fmode)
	else:
		_fire_hitscan(origin, fwd, base_dmg, eff)

	if fmode != "melee_slash" and int(entry["mag"]) <= 0 and int(entry["reserve"]) > 0:
		start_reload()
	return true

func _play_weapon_sfx(eff: Dictionary) -> void:
	if sfx == null:
		return
	var cat := String(eff["category"])
	var fmode := String(eff["fire_mode"])
	if fmode == "melee_slash":
		sfx.play("dodge", -3.0, randf_range(0.75, 1.05))
	elif fmode == "melee_saw":
		sfx.play("flame", -6.0, randf_range(1.25, 1.45))
	elif fmode == "tesla_arc":
		sfx.play("sniper", -5.0, randf_range(1.35, 1.60))
	elif fmode == "flame":
		sfx.play("flame", -8.0, randf_range(0.92, 1.08))
	elif fmode in ["projectile_explosive", "projectile_cryo"]:
		sfx.play("launcher", -3.0, randf_range(0.94, 1.05))
	elif cat == "shotgun":
		sfx.play("shotgun", -2.0, randf_range(0.93, 1.07))
	elif cat == "sniper":
		sfx.play("sniper", -2.0, randf_range(0.96, 1.04))
	elif cat == "smg":
		sfx.play("smg", -6.0, randf_range(0.94, 1.08))
	elif float(eff["damage"]) >= 70.0:
		sfx.play("handcannon", -3.0, randf_range(0.95, 1.05))
	else:
		sfx.play("pistol", -5.0, randf_range(0.94, 1.06))

func _get_total_armor_pierce(eff: Dictionary) -> float:
	return clampf(float(perk_mods.get("armor_pierce_ratio", 0.0)) + float(eff.get("kit_armor_pierce", 0.0)), 0.0, 0.90)

func _fire_melee_weapon(origin: Vector3, fwd: Vector3, dmg: float, eff: Dictionary) -> void:
	if not is_inside_tree():
		return
	var reach := float(eff["range"])
	var max_targets := maxi(1, int(floor(float(eff["penetration"]))))
	var wide_cleave := PerkCatalog.has_talent(perk_mods.get("talents", []), "bz_shock_cleave")
	var min_dot := 0.12 if wide_cleave else (0.30 if String(eff["fire_mode"]) == "melee_slash" else 0.55)
	var pierce := _get_total_armor_pierce(eff)
	var hits := 0
	var any_hs := false
	var boss_bonus := 1.25 if PerkCatalog.has_talent(perk_mods.get("talents", []), "bz_smash") else 1.0

	var candidates: Array = []
	for e in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(e):
			continue
		var target_center: Vector3 = (e as Node3D).global_position + Vector3(0.0, 1.1, 0.0)
		var to_e := target_center - origin
		var d := to_e.length()
		if d <= reach + 0.5 and (d < 1.15 or fwd.dot(to_e.normalized()) >= min_dot):
			candidates.append({"enemy": e, "dist": d, "pos": target_center})

	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))

	for item in candidates:
		if hits >= max_targets:
			break
		var e: Node = item["enemy"]
		if not is_instance_valid(e):
			continue
		hits += 1
		var aim_pitch := camera.rotation.x if camera != null else 0.0
		var is_hs := (aim_pitch > -0.10 and aim_pitch < 0.35 and float(item["dist"]) < reach)
		var final_dmg := dmg * (float(eff["headshot_mult"]) if is_hs else 1.0)
		if String(e.get("role")) == "boss":
			final_dmg *= boss_bonus
		var dealt: float = e.take_damage(final_dmg, is_hs, pierce, self)
		damage_dealt += dealt
		var hit_pos: Vector3 = item["pos"]
		damage_number_spawned.emit(hit_pos + Vector3(0.0, 0.35, 0.0), dealt, is_hs, "SLASH" if String(eff["fire_mode"]) == "melee_slash" else "SAW")
		WeaponViewmodel.spawn_impact_spark(world_effects_root, hit_pos, Color(1.0, 0.32, 0.44) if is_hs else Color(1.0, 0.65, 0.22))
		if float(eff["burn_dps"]) > 0.0 and e.has_method("apply_burn"):
			e.apply_burn(float(eff["burn_dps"]), 3.5, float(perk_mods.get("burn_dmg_vuln", 0.30)), float(perk_mods.get("burn_explode_chance", 0.0)), float(perk_mods.get("burn_explode_dmg_mult", 1.0)))
		if (wide_cleave or String(eff["id"]) == "fire_axe" or String(eff["fire_mode"]) == "melee_saw") and e.has_method("apply_stagger"):
			e.apply_stagger(0.85 if wide_cleave else 0.45)
		if is_hs:
			any_hs = true
			headshots_landed += 1
		_on_weapon_hit_perks(eff, e)

	if hits > 0:
		shots_hit += 1
		hitmarker_triggered.emit(any_hs, false)
		play_sfx("headshot" if any_hs else "hit", -4.0)

func _fire_tesla_arc(origin: Vector3, fwd: Vector3, dmg: float, eff: Dictionary) -> void:
	if not is_inside_tree():
		return
	var space := get_world_3d().direct_space_state
	var max_range := float(eff["range"])
	var excluded: Array[RID] = [get_rid()]
	var query := PhysicsRayQueryParameters3D.create(origin, origin + fwd * max_range, 1 | 2 | 4, excluded)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var res := space.intersect_ray(query)
	var muzzle_pos := viewmodel.get_muzzle_world_pos() if viewmodel != null else origin
	var target_pos := origin + fwd * max_range
	var primary_enemy: Node = null
	var is_hs := false
	if not res.is_empty():
		target_pos = res["position"]
		var col = res["collider"]
		if col is Area3D and col.is_in_group("enemy_head"):
			primary_enemy = col.get_meta("owner_enemy", null)
			is_hs = true
		elif col is Node and col.is_in_group("enemies"):
			primary_enemy = col

	WeaponViewmodel.spawn_lightning_arc(world_effects_root, muzzle_pos, target_pos, Color(0.28, 0.92, 1.0))
	if primary_enemy == null or not is_instance_valid(primary_enemy):
		WeaponViewmodel.spawn_impact_spark(world_effects_root, target_pos, Color(0.28, 0.92, 1.0))
		return

	var pierce := _get_total_armor_pierce(eff)
	var final_dmg := dmg * (float(eff["headshot_mult"]) if is_hs else 1.0)
	var dealt: float = primary_enemy.take_damage(final_dmg, is_hs, pierce, self)
	damage_dealt += dealt
	damage_number_spawned.emit(target_pos + Vector3(0.0, 0.25, 0.0), dealt, is_hs, "ARC")
	WeaponViewmodel.spawn_impact_spark(world_effects_root, target_pos, Color(0.32, 0.95, 1.0))
	if primary_enemy.has_method("apply_stagger"):
		primary_enemy.apply_stagger(0.45)
	if float(eff["burn_dps"]) > 0.0 and primary_enemy.has_method("apply_burn"):
		primary_enemy.apply_burn(float(eff["burn_dps"]), 3.5, float(perk_mods.get("burn_dmg_vuln", 0.30)), float(perk_mods.get("burn_explode_chance", 0.0)), float(perk_mods.get("burn_explode_dmg_mult", 1.0)))
	if is_hs:
		headshots_landed += 1
		_on_headshot_hit(primary_enemy, final_dmg)
	_on_weapon_hit_perks(eff, primary_enemy)

	# Chain lightning jumps to nearby enemies!
	var chains := int(eff.get("chain_arcs", 3))
	var visited: Array = [primary_enemy]
	var cur_pos: Vector3 = (primary_enemy as Node3D).global_position + Vector3(0.0, 1.15, 0.0)
	for _c in range(chains):
		var best_e: Node = null
		var best_d := 7.8
		for other in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(other) or visited.has(other):
				continue
			var d := ((other as Node3D).global_position + Vector3(0.0, 1.15, 0.0)).distance_to(cur_pos)
			if d < best_d:
				best_d = d
				best_e = other
		if best_e == null:
			break
		visited.append(best_e)
		var next_pos: Vector3 = (best_e as Node3D).global_position + Vector3(0.0, 1.15, 0.0)
		WeaponViewmodel.spawn_lightning_arc(world_effects_root, cur_pos, next_pos, Color(0.42, 0.96, 1.0))
		var cdmg: float = best_e.take_damage(dmg * 0.65, false, pierce, self)
		damage_dealt += cdmg
		damage_number_spawned.emit(next_pos + Vector3(0.0, 0.25, 0.0), cdmg, false, "CHAIN")
		if best_e.has_method("apply_stagger"):
			best_e.apply_stagger(0.40)
		cur_pos = next_pos

	shots_hit += 1
	hitmarker_triggered.emit(is_hs, false)
	play_sfx("headshot" if is_hs else "hit", -5.0)

func _fire_flame_cone(origin: Vector3, fwd: Vector3, dmg: float, eff: Dictionary) -> void:
	var max_range := float(eff["range"])
	var pierce := _get_total_armor_pierce(eff)
	var any_hit := false
	for e in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(e):
			continue
		var to_e: Vector3 = (e.global_position + Vector3(0.0, 1.0, 0.0)) - origin
		var d := to_e.length()
		if d > max_range:
			continue
		if fwd.dot(to_e.normalized()) >= 0.72:
			any_hit = true
			var dealt: float = e.take_damage(dmg, false, pierce, self)
			damage_dealt += dealt
			damage_number_spawned.emit(e.global_position + Vector3(0.0, 1.5, 0.0), dealt, false, "BURN")
			if float(eff["burn_dps"]) > 0.0 and e.has_method("apply_burn"):
				var dur := (4.2 if bool(eff["ground_fire"]) else 2.0) * float(perk_mods.get("burn_duration_mult", 1.0))
				e.apply_burn(float(eff["burn_dps"]), dur, float(perk_mods.get("burn_dmg_vuln", 0.30)), float(perk_mods.get("burn_explode_chance", 0.0)), float(perk_mods.get("burn_explode_dmg_mult", 1.0)))
			if PerkCatalog.has_talent(perk_mods.get("talents", []), "pyro_heatwave") and e.has_method("apply_stagger"):
				e.apply_stagger(0.45)
	if any_hit:
		shots_hit += 1
		hitmarker_triggered.emit(false, false)

func _fire_projectile(origin: Vector3, fwd: Vector3, dmg: float, eff: Dictionary, fmode: String) -> void:
	if world_effects_root == null:
		return
	var p := Projectile.new()
	p.kind = "cryo" if fmode == "projectile_cryo" else "explosive"
	p.damage = dmg
	p.blast_radius = float(eff["blast_radius"])
	if overclock_active and PerkCatalog.has_talent(perk_mods.get("talents", []), "dm_doomsday"):
		p.blast_radius *= 1.65
	p.cryo_slow = float(eff["cryo_slow"])
	p.gravity_scale = 1.2 if String(eff["id"]) == "micro_grenade_pistol" else 0.15
	p.self_explosive_mult = float(perk_mods.get("self_explosive_mult", 1.0))
	p.armor_pierce_ratio = _get_total_armor_pierce(eff)
	p.cluster_count = 3 if (bool(perk_mods.get("cluster_munitions", false)) and fmode == "projectile_explosive") else 0
	p.source_player = self
	p.velocity = fwd * (34.0 if fmode == "projectile_cryo" else 28.0)
	world_effects_root.add_child(p)
	p.global_position = origin + fwd * 0.9

func _fire_hitscan(origin: Vector3, fwd: Vector3, dmg: float, eff: Dictionary) -> void:
	var space := get_world_3d().direct_space_state
	var pellets := int(eff["pellets"])
	var spread_deg := float(eff["spread_deg"]) * (0.48 if is_ads else 1.0)
	if is_sprinting and PerkCatalog.has_talent(perk_mods.get("talents", []), "ph_momentum"):
		spread_deg *= 0.5
	var max_range := float(eff["range"])
	var pen_max := maxi(1, int(floor(float(eff["penetration"]))) + 1)
	var pierce := _get_total_armor_pierce(eff)
	var hit_any := false
	var any_hs := false
	var muzzle_pos := viewmodel.get_muzzle_world_pos() if viewmodel != null else origin

	for _p in range(pellets):
		var dir := fwd
		if spread_deg > 0.01:
			var rad := deg_to_rad(spread_deg)
			dir = (dir + camera.global_transform.basis.x * randf_range(-rad, rad) + camera.global_transform.basis.y * randf_range(-rad, rad)).normalized()

		var excluded: Array[RID] = [get_rid()]
		var target_pos := origin + dir * max_range
		var cur_dmg := dmg

		for hit_idx in range(pen_max):
			var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * max_range, 1 | 2 | 4, excluded)
			query.collide_with_areas = true
			query.collide_with_bodies = true
			var res := space.intersect_ray(query)
			if res.is_empty():
				break
			target_pos = res["position"]
			var collider = res["collider"]
			var enemy: Node = null
			var is_hs := false
			if collider is Area3D and collider.is_in_group("enemy_head"):
				enemy = collider.get_meta("owner_enemy", null)
				is_hs = true
			elif collider is Node and collider.is_in_group("enemies"):
				enemy = collider
			else:
				WeaponViewmodel.spawn_impact_spark(world_effects_root, target_pos, Color(0.85, 0.90, 1.0))
				break

			if enemy != null and is_instance_valid(enemy):
				excluded.append(collider.get_rid())
				hit_any = true
				var final_dmg := cur_dmg * (float(eff["headshot_mult"]) if is_hs else 1.0)
				if is_hs and overclock_active and PerkCatalog.has_talent(perk_mods.get("talents", []), "mk_deadeye"):
					final_dmg *= 1.45
				if is_hs and enemy.has_method("is_cryo_slowed") and enemy.is_cryo_slowed() and PerkCatalog.has_talent(perk_mods.get("talents", []), "mk_cryo_synergy"):
					final_dmg *= 1.30
				var dealt: float = enemy.take_damage(final_dmg, is_hs, pierce, self)
				damage_dealt += dealt
				damage_number_spawned.emit(target_pos + Vector3(0.0, 0.25, 0.0), dealt, is_hs, "")
				WeaponViewmodel.spawn_impact_spark(world_effects_root, target_pos, Color(1.0, 0.82, 0.24) if is_hs else Color(1.0, 0.56, 0.16))
				if float(eff["burn_dps"]) > 0.0 and enemy.has_method("apply_burn"):
					enemy.apply_burn(float(eff["burn_dps"]), 3.5, float(perk_mods.get("burn_dmg_vuln", 0.30)), float(perk_mods.get("burn_explode_chance", 0.0)), float(perk_mods.get("burn_explode_dmg_mult", 1.0)))
				if is_hs:
					any_hs = true
					headshots_landed += 1
					_on_headshot_hit(enemy, final_dmg)
				_on_weapon_hit_perks(eff, enemy)
				cur_dmg *= (1.0 if PerkCatalog.has_talent(perk_mods.get("talents", []), "br_pierce") else 0.72)

		if world_effects_root != null and _p < 3:
			var tcol := Color(0.22, 0.90, 1.0) if String(eff["category"]) == "sniper" else Color(1.0, 0.88, 0.42)
			WeaponViewmodel.spawn_tracer(world_effects_root, muzzle_pos, target_pos, tcol)

	if hit_any:
		shots_hit += 1
		hitmarker_triggered.emit(any_hs, false)
		play_sfx("headshot" if any_hs else "hit", -5.0 if any_hs else -9.0)

func _on_headshot_hit(enemy: Node, hs_dmg: float) -> void:
	var max_rack := int(perk_mods.get("rack_em_up_max", 0))
	if max_rack > 0:
		rack_stacks = mini(max_rack, rack_stacks + 1)
		rack_timer = 4.5
	var g_ratio := float(perk_mods.get("graze_ratio", 0.0))
	var g_rad := float(perk_mods.get("graze_radius", 0.0))
	if g_ratio > 0.0 and g_rad > 0.0:
		var splashed := 0
		for other in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(other) and other != enemy and other.global_position.distance_to(enemy.global_position) <= g_rad:
				if other.has_method("take_damage"):
					damage_dealt += other.take_damage(hs_dmg * g_ratio, false, float(perk_mods.get("armor_pierce_ratio", 0.0)), self)
					splashed += 1
		if splashed > 0:
			hud_event.emit("GRAZE x%d!" % splashed, Color(1.0, 0.88, 0.25))

func _on_weapon_hit_perks(eff: Dictionary, enemy: Node) -> void:
	if bool(perk_mods.get("anarchist_enabled", false)) and _anarchist_cd_timer <= 0.0:
		if String(eff["category"]) == "shotgun" or float(eff["penetration"]) >= 1.0:
			_anarchist_cd_timer = float(perk_mods.get("anarchist_cd", 1.5))
			var gain := float(perk_mods.get("anarchist_armor_gain", 6.0))
			economy.armor = minf(economy.max_armor, economy.armor + gain)
	if String(eff["category"]) == "shotgun" and PerkCatalog.has_talent(perk_mods.get("talents", []), "br_shellshock"):
		if enemy.has_method("apply_stagger"):
			enemy.apply_stagger(0.8)

func on_enemy_killed(was_headshot: bool, was_melee: bool = false) -> void:
	var eff := get_current_eff_stats()
	# Medic Symbiotic kill heal
	if float(perk_mods.get("symbiotic_kill_heal", 0.0)) > 0.0:
		apply_heal(float(perk_mods["symbiotic_kill_heal"]), false)
		economy.armor = minf(economy.max_armor, economy.armor + float(perk_mods["symbiotic_kill_heal"]))

	# Berserker Bloodlust melee kill siphon!
	if (was_melee or String(eff["category"]) == "melee") and float(perk_mods.get("melee_kill_heal", 0.0)) > 0.0:
		apply_heal(float(perk_mods["melee_kill_heal"]), false)
		if economy != null:
			economy.armor = minf(economy.max_armor, economy.armor + float(perk_mods.get("melee_kill_armor", 0.0)))

	# Conversion Kit: Vampiric Nanite Kit!
	var kv_hp := float(eff.get("kit_vamp_heal", 0.0))
	var kv_ar := float(eff.get("kit_vamp_armor", 0.0))
	if kv_hp > 0.0:
		apply_heal(kv_hp, false)
	if kv_ar > 0.0 and economy != null:
		economy.armor = minf(economy.max_armor, economy.armor + kv_ar)

	if was_headshot and economy != null and economy.owned_weapons.has(current_weapon_id):
		var entry: Dictionary = economy.owned_weapons[current_weapon_id]
		if PerkCatalog.has_talent(perk_mods.get("talents", []), "ph_ricochet"):
			var refill := maxi(1, int(ceil(float(eff["mag_size"]) * 0.25)))
			entry["mag"] = mini(int(eff["mag_size"]), int(entry["mag"]) + refill)
		if float(perk_mods.get("ammo_save_on_hs", 0.0)) > 0.0 and randf() < float(perk_mods["ammo_save_on_hs"]):
			entry["mag"] = mini(int(eff["mag_size"]), int(entry["mag"]) + 1)

func fire_heal_dart() -> bool:
	var eff := get_current_eff_stats()
	if String(eff["alt_fire"]) != "heal_dart" or _heal_dart_cd > 0.0:
		return false
	_heal_dart_cd = float(eff["heal_cooldown"])
	if viewmodel != null:
		viewmodel.kick(0.45, false, true)
	play_sfx("heal", -4.0)
	if world_effects_root != null:
		var p := Projectile.new()
		p.kind = "heal_dart"
		p.heal_amount = float(eff["heal_amount"])
		p.damage = 28.0
		p.acid_debuff = bool(perk_mods.get("acid_dart_debuff", false))
		p.source_player = self
		var fwd := -camera.global_transform.basis.z.normalized()
		p.velocity = fwd * 36.0
		world_effects_root.add_child(p)
		p.global_position = camera.global_position + fwd * 0.8
	apply_heal(float(eff["heal_amount"]), true)
	return true

func use_class_syringe() -> bool:
	if _syringe_cd > 0.0 or is_dead:
		return false
	_syringe_cd = _syringe_max_cd
	play_sfx("heal", -2.0)

	# Demo Stoic Flask purge!
	if float(perk_mods.get("stoic_ratio", 0.0)) > 0.0:
		var cleared := stoic_dot_pool
		stoic_dot_pool = 0.0
		var heal_amt := cleared * float(perk_mods.get("stoic_purge_heal_ratio", 0.5)) + 20.0
		apply_heal(heal_amt, true)
		if PerkCatalog.has_talent(perk_mods.get("talents", []), "dm_unbreakable"):
			economy.armor = minf(economy.max_armor, economy.armor + 20.0)
		hud_event.emit("STOIC PURGE +%d HP" % int(round(heal_amt)), Color(1.0, 0.72, 0.25))
		return true

	# Pyro Solar Nova
	if PerkCatalog.has_talent(perk_mods.get("talents", []), "pyro_nova") and is_inside_tree():
		for e in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(e) and e.global_position.distance_to(global_position) <= 6.5:
				e.apply_burn(24.0, 5.0, float(perk_mods.get("burn_dmg_vuln", 0.30)), 0.5, 1.3)
		Projectile._spawn_blast_vfx(world_effects_root, global_position + Vector3(0, 1, 0), 6.2, Color(1.0, 0.42, 0.08))

	# Medic Bio-Surge
	if bool(perk_mods.get("biosurge_aura", false)):
		_biosurge_timer = 5.0
		_biosurge_tick = 0.2
	apply_heal(38.0, true)
	hud_event.emit("SYRINGE +HP", Color(0.22, 1.0, 0.65))
	return true

func apply_heal(base_amount: float, trigger_inspire: bool = false) -> float:
	var final_heal := base_amount * float(perk_mods.get("heal_received_mult", 1.0))
	hp = minf(max_hp, hp + final_heal)
	if trigger_inspire and bool(perk_mods.get("inspire_enabled", false)) and economy != null:
		inspire_timer = 4.0
		var bonus_cap := economy.max_armor * (1.15 if PerkCatalog.has_talent(perk_mods.get("talents", []), "med_overheal") else 1.0)
		economy.armor = minf(bonus_cap, economy.armor + float(perk_mods.get("inspire_armor", 10.0)))
	return final_heal

func activate_overdrive_surge() -> void:
	overdrive_timer = maxf(overdrive_timer, float(perk_mods.get("overdrive_duration", 8.0)))
	if _reload_timer > 0.0:
		_reload_timer *= 0.60
	# Instant positive recovery & tactical mag top-up so Overclock is NEVER wasted!
	apply_heal(15.0, false)
	if economy != null:
		economy.armor = minf(economy.max_armor, economy.armor + 15.0)
		if economy.owned_weapons.has(current_weapon_id):
			var eff := get_current_eff_stats()
			if String(eff.get("fire_mode", "")) != "melee_slash":
				var entry: Dictionary = economy.owned_weapons[current_weapon_id]
				var bonus_rounds := maxi(1, int(ceil(float(eff["mag_size"]) * 0.35)))
				entry["mag"] = mini(int(eff["mag_size"]), int(entry["mag"]) + bonus_rounds)

func on_overclock_started() -> void:
	activate_overdrive_surge()

func apply_emergency_stimpack() -> void:
	_syringe_cd = 0.0
	apply_heal(25.0, true)
	play_sfx("heal", -3.0)
	hud_event.emit("⚡ 应急强心针：针剂重置 +25 HP", Color(0.22, 1.0, 0.68))

func throw_grenade() -> bool:
	if economy == null or is_dead or _grenade_cd > 0.0 or economy.grenades <= 0:
		return false
	economy.grenades -= 1
	economy.economy_changed.emit()
	_grenade_cd = 0.9
	var gid := economy.grenade_type
	var cfg := UtilityCatalog.get_grenade(gid)
	if world_effects_root != null:
		var p := Projectile.new()
		p.kind = "grenade"
		p.grenade_id = gid
		var dmg_mult := float(perk_mods.get("explosive_damage_mult", 1.0)) if gid == "frag_grenade" else 1.0
		var rad_mult := float(perk_mods.get("explosive_radius_mult", 1.0)) if gid == "frag_grenade" else 1.0
		p.damage = float(cfg["damage"]) * dmg_mult
		p.blast_radius = float(cfg["radius"]) * rad_mult
		p.gravity_scale = 1.65
		p.lifetime = 1.65
		p.self_explosive_mult = float(perk_mods.get("self_explosive_mult", 1.0))
		p.armor_pierce_ratio = float(perk_mods.get("armor_pierce_ratio", 0.0))
		p.source_player = self
		var fwd := (-camera.global_transform.basis.z.normalized()) if (camera != null and camera.is_inside_tree()) else Vector3(0.0, 0.0, -1.0)
		var spawn_origin := camera.global_position if (camera != null and camera.is_inside_tree()) else (position + Vector3(0.0, 1.5, 0.0))
		p.velocity = fwd * 17.5 + Vector3(0.0, 4.8, 0.0)
		world_effects_root.add_child(p)
		if p.is_inside_tree():
			p.global_position = spawn_origin + fwd * 0.85
		else:
			p.position = spawn_origin + fwd * 0.85
	play_sfx("launcher", -6.0)
	hud_event.emit("投掷 %s (%d/%d)" % [String(cfg["short"]), economy.grenades, economy.max_grenades], cfg["color"])
	return true

func do_melee_bash() -> void:
	if _melee_cd > 0.0 or not is_inside_tree():
		return
	_melee_cd = 0.65
	if viewmodel != null:
		viewmodel.swing_melee(false)
	var dmg := 42.0 * float(perk_mods.get("melee_dmg_mult", 1.0))
	var fwd := -camera.global_transform.basis.z.normalized()
	for e in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(e):
			continue
		var to_e: Vector3 = e.global_position - global_position
		if to_e.length() <= 3.2 and fwd.dot(to_e.normalized()) >= 0.4:
			e.take_damage(dmg, false, 0.5, self)
			if e.has_method("apply_stagger"):
				e.apply_stagger(1.1)
			hitmarker_triggered.emit(false, false)

func take_damage(raw_amount: float, dmg_type: String = "melee") -> Dictionary:
	if is_dead:
		return {"applied": 0.0, "dodged": false, "stoic_buffered": 0.0}

	# Phantom / Freelancer Dodge roll
	var dodge_chance := get_current_dodge_chance()
	if dodge_chance > 0.0 and randf() < dodge_chance:
		if PerkCatalog.has_talent(perk_mods.get("talents", []), "ph_grace") and economy != null:
			economy.armor = minf(economy.max_armor, economy.armor + 8.0)
			_dodge_buff_timer = 2.0
		play_sfx("dodge", -5.0)
		hud_event.emit("DODGED!", Color(0.28, 0.90, 1.0))
		return {"applied": 0.0, "dodged": true, "stoic_buffered": 0.0}

	var dmg := raw_amount * (1.0 - float(perk_mods.get("flat_damage_resist", 0.0)))
	if dmg_type in ["explosive", "fire"]:
		dmg *= (1.0 - float(perk_mods.get("explosive_fire_resist", 0.0)))

	# Berserker / Melee Weapon Right-Click Parry Guard!
	if is_blocking:
		var parry_res := maxf(0.35, float(perk_mods.get("melee_parry_resist", 0.35)))
		dmg *= (1.0 - parry_res)
		if PerkCatalog.has_talent(perk_mods.get("talents", []), "bz_parry_fury"):
			_parry_fury_timer = 4.0
		play_sfx("hit", -6.0)
		hud_event.emit("🛡 PARRY -%d%%!" % int(round(parry_res * 100.0)), Color(1.0, 0.42, 0.52))

	# Armor absorbs up to 65% of damage
	if economy != null and economy.armor > 0.0:
		var absorb := minf(economy.armor, dmg * 0.65)
		economy.armor = maxf(0.0, economy.armor - absorb)
		dmg -= absorb * 0.85

	# Demo Stoic delayed pool conversion
	var buffered := 0.0
	var stoic_r := float(perk_mods.get("stoic_ratio", 0.0))
	if stoic_r > 0.0:
		buffered = dmg * stoic_r
		stoic_dot_pool += buffered
		dmg -= buffered

	hp -= dmg
	if dmg > 0.5:
		time_since_damage = 0.0
		is_breathing_regen = false
		damage_taken_fx.emit()

	# Demo Reactive Shockwave below 25% HP once/wave
	if bool(perk_mods.get("reactive_shockwave", false)) and not _shockwave_used and hp > 0.0 and hp <= max_hp * 0.25 and is_inside_tree():
		_shockwave_used = true
		var sw_dmg := 180.0 if PerkCatalog.has_talent(perk_mods.get("talents", []), "dm_nuke_wave") else 90.0
		for e in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(e) and e.global_position.distance_to(global_position) <= 8.0:
				e.take_damage(sw_dmg, false, 0.4, self)
				e.apply_stagger(2.2)
		Projectile._spawn_blast_vfx(world_effects_root, global_position + Vector3(0, 1, 0), 7.5, Color(1.0, 0.56, 0.14))
		hud_event.emit("SHOCKWAVE!", Color(1.0, 0.62, 0.15))

	# Medic Second Wind / Berserker Immortal once/wave
	if hp <= 0.0 and float(perk_mods.get("second_wind_heal", 0.0)) > 0.0 and not _second_wind_used:
		_second_wind_used = true
		hp = float(perk_mods["second_wind_heal"])
		if PerkCatalog.has_talent(perk_mods.get("talents", []), "bz_immortal") and is_inside_tree():
			for e in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(e) and e.global_position.distance_to(global_position) <= 9.0:
					e.apply_stagger(2.5)
			Projectile._spawn_blast_vfx(world_effects_root, global_position + Vector3(0, 1, 0), 8.0, Color(1.0, 0.24, 0.36))
		hud_event.emit("SECOND WIND!", Color(0.20, 1.0, 0.68))
	elif hp <= 0.0:
		hp = 0.0
		is_dead = true
		player_died.emit()

	return {"applied": dmg, "dodged": false, "stoic_buffered": buffered}

func grant_ammo_pickup() -> void:
	if economy == null:
		return
	var fill_mag := PerkCatalog.has_talent(perk_mods.get("talents", []), "br_scavenger")
	for wid in economy.owned_weapons.keys():
		var e: Dictionary = economy.owned_weapons[wid]
		var eff := economy.get_effective_stats(wid)
		if String(eff.get("fire_mode", "")) == "melee_slash":
			continue
		e["reserve"] = mini(int(eff["max_reserve"]), int(e["reserve"]) + int(ceil(float(eff["max_reserve"]) * 0.35)))
		if fill_mag and wid == current_weapon_id:
			e["mag"] = int(eff["mag_size"])
	play_sfx("cash", -5.0)
	hud_event.emit("+AMMO CRATE", Color(1.0, 0.80, 0.28))

func grant_medkit_pickup() -> void:
	apply_heal(45.0, true)
	play_sfx("heal", -4.0)
	hud_event.emit("+MEDKIT", Color(0.22, 1.0, 0.64))

func play_sfx(sfx_name: String, vol_db: float = -4.0) -> void:
	if sfx != null:
		sfx.play(sfx_name, vol_db)
