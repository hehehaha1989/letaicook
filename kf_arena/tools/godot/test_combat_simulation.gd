extends SceneTree

## Test Suite 2 (V4): Combat Mechanics Simulation — Pyro resist, Medic Inspire, Demo Stoic,
## Breathing Regen, Overdrive Surge & Smart Overclock, Berserker Melee/Parry/Bloodlust,
## Vampiric Conversion Kit, and Tactical Throwables.

var _fails: int = 0

func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_fails += 1
		push_error("ASSERT_FAIL: " + msg)

func _initialize() -> void:
	print("=== TEST: combat_simulation (V4) ===")
	var host := Node3D.new()
	root.add_child(host)
	await process_frame

	# 1. Pyro explosive resistance (-55%)
	var econ_pyro := EconomyManager.new()
	econ_pyro.init_match("pyro", 1, [], {})
	econ_pyro.armor = 0.0
	var p_pyro := PlayerController.new()
	host.add_child(p_pyro)
	p_pyro.setup_player(econ_pyro, null, host)
	var pyro_res := p_pyro.take_damage(100.0, "explosive")
	_assert(absf(float(pyro_res["applied"]) - 45.0) < 0.5, "Pyro should take ~45 explosive dmg (got %f)" % float(pyro_res["applied"]))

	# 2. Medic Inspire + Second Wind
	var econ_med := EconomyManager.new()
	econ_med.init_match("medic", 1, [], {})
	econ_med.armor = 10.0
	var p_med := PlayerController.new()
	host.add_child(p_med)
	p_med.setup_player(econ_med, null, host)
	p_med.hp = 40.0
	var healed := p_med.apply_heal(30.0, true)
	_assert(absf(healed - 39.0) < 0.5, "Medic should receive +30%% heal (got %f)" % healed)
	_assert(econ_med.armor >= 20.0, "Inspire should grant +10 armor on heal")
	p_med.take_damage(200.0, "melee")
	_assert(not p_med.is_dead and p_med.hp >= 30.0, "Medic Second Wind should prevent lethal damage once/wave")

	# 3. Demo Stoic delayed pool + [Q] purge heal
	var econ_demo := EconomyManager.new()
	econ_demo.init_match("demo", 1, [], {})
	econ_demo.armor = 0.0
	var p_demo := PlayerController.new()
	host.add_child(p_demo)
	p_demo.setup_player(econ_demo, null, host)
	var d_res := p_demo.take_damage(60.0, "melee")
	_assert(absf(float(d_res["stoic_buffered"]) - 30.0) < 0.5, "Demo Stoic should buffer 50%% damage")
	var hp_before_purge := p_demo.hp
	p_demo.use_class_syringe()
	_assert(p_demo.stoic_dot_pool == 0.0 and p_demo.hp > hp_before_purge, "Stoic Flask should purge & heal")

	# 4. Enemy Headshot vs Body damage + Burn vuln
	var diff := EnemyCatalog.get_difficulty_mult("standard")
	var e := EnemyUnit.new()
	e.setup("riot_walker", diff, 1.0)
	host.add_child(e)
	var body_dmg := e.take_damage(40.0, false, 0.0, p_med)
	e.apply_burn(10.0, 4.0, 0.30, 0.0, 1.0)
	var burn_hit_dmg := e.take_damage(40.0, false, 0.0, p_med)
	_assert(burn_hit_dmg > body_dmg * 1.25, "Burning enemy should take +30%% increased damage")

	# 5. Breathing Regen for ALL classes
	e._burn_timer = 0.0
	p_med.hp = 50.0
	p_med.time_since_damage = 3.2
	p_med._tick_timers_and_passives(1.0, 1.0)
	_assert(p_med.is_breathing_regen and p_med.hp >= 62.0, "Medic should breathe-regen strongly after 3s")

	p_pyro.hp = 50.0
	p_pyro.time_since_damage = 6.0
	p_pyro._tick_timers_and_passives(1.0, 1.0)
	_assert(p_pyro.is_breathing_regen and p_pyro.hp >= 53.0 and p_pyro.hp <= 54.5, "Non-medic should gently breathe-regen ~3.5 HP/s")

	# 6. Overclock Heroic Reload + Overdrive Surge Dual-Benefit Buff!
	p_pyro.hp = 60.0
	econ_pyro.armor = 20.0
	p_pyro._reload_total = 2.0
	p_pyro._reload_timer = 2.0
	p_pyro.overclock_active = true
	p_pyro.on_overclock_started()
	_assert(p_pyro.overdrive_timer >= 7.5, "Overclock must activate 8s Overdrive Surge buff")
	_assert(p_pyro.hp >= 74.0 and econ_pyro.armor >= 34.0, "Overdrive Surge must grant instant +15 HP & +15 Armor")
	_assert(p_pyro._reload_timer < 1.3, "Overclock start should immediately accelerate active reload")
	p_pyro._tick_timers_and_passives(0.35, 0.7)
	_assert(p_pyro._reload_timer <= 0.0, "Overclock 2.4x reload should finish quickly in real time")

	# 7. Berserker Melee Katana Infinite Swings, Parry Guard (-65%) & Bloodlust Kill Heal!
	var econ_bz := EconomyManager.new()
	econ_bz.init_match("berserker", 1, [], {})
	econ_bz.armor = 0.0
	var p_bz := PlayerController.new()
	host.add_child(p_bz)
	p_bz.setup_player(econ_bz, null, host)
	_assert(p_bz.current_weapon_id == "katana_blade", "Berserker should equip katana_blade")
	_assert(bool(p_bz.get_current_ammo()["infinite"]), "Katana should report infinite melee ammo")
	p_bz.is_blocking = true
	var parry_res := p_bz.take_damage(100.0, "melee")
	# 25% flat resist -> 75, then 65% parry -> 26.25!
	_assert(float(parry_res["applied"]) <= 28.0, "Berserker parry should drastically cut damage (got %f)" % float(parry_res["applied"]))
	p_bz.is_blocking = false
	p_bz.hp = 80.0
	econ_bz.armor = 10.0
	p_bz.on_enemy_killed(false, true)
	_assert(p_bz.hp >= 91.5 and econ_bz.armor >= 19.5, "Berserker melee kill should trigger Bloodlust +12 HP / +10 Armor")

	# 8. Vampiric Conversion Kit Kill Siphon on Ranged Weapon
	econ_pyro.award_kill(3000, false)
	_assert(econ_pyro.buy_weapon("tactical_ar") and econ_pyro.install_conversion_kit("tactical_ar", "vampiric_kit"), "Should equip vampiric tactical_ar")
	p_pyro.switch_to_weapon("tactical_ar")
	p_pyro.hp = 50.0
	econ_pyro.armor = 10.0
	p_pyro.on_enemy_killed(false, false)
	_assert(p_pyro.hp >= 53.5 and econ_pyro.armor >= 12.5, "Vampiric kit should siphon +4 HP & +3 Armor on kill")

	# 9. Smart Overclock Director: 0 enemies -> Pure Overdrive Surge (NO wasted slow-mo!), enemy present -> Slow-Mo + Early Cancel!
	var wd := WaveDirector.new()
	host.add_child(wd)
	wd.player = p_bz
	wd.economy = econ_bz
	p_bz.overdrive_timer = 0.0
	wd.oc_gauge = 85.0
	_assert(wd.try_manual_overclock(), "Manual [X] with 0 enemies should succeed as Pure Overdrive Surge")
	_assert(not wd.oc_active and p_bz.overdrive_timer >= 7.5, "0-enemy [X] must NOT enter slow-mo, and MUST grant Overdrive Surge!")
	wd.alive_enemies.append(e)
	wd.oc_gauge = 90.0
	_assert(wd.try_manual_overclock() and wd.oc_active, "Manual [X] with enemy present must enter slow-mo Overclock")
	_assert(wd.try_manual_overclock() and not wd.oc_active and p_bz.overdrive_timer >= 7.0, "Second [X] must cancel slow-mo early while KEEPING Overdrive Surge!")

	# 10. Tactical Throwables & Utility Gear
	econ_pyro.armor = 50.0
	_assert(econ_pyro.buy_armor_plate() and absf(econ_pyro.armor - 75.0) < 0.1, "Armor plate should add +25 armor")
	econ_pyro.armor = econ_pyro.max_armor
	_assert(econ_pyro.buy_overarmor_ceramic() and econ_pyro.armor > econ_pyro.max_armor, "Over-armor ceramic should exceed 100%%")
	var before_g := econ_pyro.grenades
	_assert(p_pyro.throw_grenade() and econ_pyro.grenades == before_g - 1, "Throwing [G] grenade should consume 1")

	# 11. V5 Fortress Engineer: DeployableTurret cap, remote repair/overclock, priority mark & shrapnel destruct!
	var econ_eng := EconomyManager.new()
	econ_eng.init_match("engineer", 25, ["eng_swarm_rack", "eng_tesla_coil", "eng_shrapnel_destruct", "eng_aegis_dome"], {})
	var p_eng := PlayerController.new()
	host.add_child(p_eng)
	p_eng.setup_player(econ_eng, null, host)
	_assert(p_eng.current_weapon_id == "rivet_wrench_gun", "Engineer should start with rivet_wrench_gun")
	_assert(p_eng.deploy_or_maintain_turret() and p_eng.get_active_turret_count() == 1, "Engineer [Q] should deploy 1st turret")
	p_eng._syringe_cd = 0.0
	p_eng.position += Vector3(6.0, 0.0, 0.0)
	_assert(p_eng.deploy_or_maintain_turret() and p_eng.get_active_turret_count() == 2, "Engineer [Q] should deploy 2nd turret")
	p_eng._syringe_cd = 0.0
	p_eng.position += Vector3(6.0, 0.0, 0.0)
	_assert(p_eng.deploy_or_maintain_turret() and p_eng.get_active_turret_count() == 3, "Swarm Rack talent should allow 3 turrets")
	var t0: DeployableTurret = p_eng.active_turrets[0]
	t0.hp = 80.0
	t0.ammo = 20
	t0.repair_and_overclock(50.0, 0.5, 4.0)
	_assert(t0.hp >= 129.0 and t0.ammo > 20 and t0.is_overdriven(), "Turret repair_and_overclock should heal, reload, and overdrive")
	var dummy_e := EnemyUnit.new()
	dummy_e.setup("furnace_charger", diff, 1.0)
	host.add_child(dummy_e)
	dummy_e.global_position = t0.global_position + Vector3(0.0, 0.0, -4.0)
	var hp_pre := dummy_e.hp
	dummy_e.apply_turret_mark(5.0)
	_assert(dummy_e.is_turret_marked(), "Enemy should be marked for focus-fire")
	t0._fire_at(dummy_e, t0.global_position + Vector3(0.0, 0.9, 0.0), dummy_e.global_position + Vector3(0.0, 1.0, 0.0), true)
	_assert(dummy_e.hp < hp_pre - 20.0, "Turret firing at marked target must deal heavy damage")
	var hp_before_blast := dummy_e.hp
	t0.destroy_turret(true)
	_assert(dummy_e.hp < hp_before_blast - 100.0, "Shrapnel Destruct talent should blast nearby enemies on turret destruction")

	# 12. V5 Pedometer Strider (暴走万步王): Walk-to-Earn Cash/HP/Armor, Speed Damage, Footstep Stomp & 500-Step Nova!
	var econ_str := EconomyManager.new()
	econ_str.init_match("strider", 25, ["str_heavy_anklets", "str_step_bounty", "str_momentum_gun", "str_ten_thousand_nova"], {})
	var p_str := PlayerController.new()
	host.add_child(p_str)
	p_str.setup_player(econ_str, null, host)
	_assert(p_str.current_weapon_id == "selfie_power_stick", "Strider should start with selfie_power_stick")
	var cash_pre := econ_str.cash
	p_str.hp = 60.0
	econ_str.armor = 10.0
	p_str.add_stride_steps(100)
	_assert(econ_str.cash == cash_pre + 60, "Step Bounty talent should mint +$60 per 100 steps (got +%d)" % (econ_str.cash - cash_pre))
	_assert(p_str.hp >= 69.5 and econ_str.armor >= 17.5, "100 Steps should heal HP and restore Armor")
	p_str.current_move_speed = 12.0
	_assert(p_str.get_stride_speed_dmg_bonus() > 0.50, "High move speed with Doppler Momentum should grant >50%% damage bonus")
	var str_enemy := EnemyUnit.new()
	str_enemy.setup("furnace_charger", diff, 1.0)
	host.add_child(str_enemy)
	str_enemy.global_position = p_str.global_position + Vector3(0.0, 0.0, -3.5)
	var ehp0 := str_enemy.hp
	p_str._process_stride_distance(4.5, 0.25)
	_assert(str_enemy.hp < ehp0 - 30.0, "Heavy Anklets passive footstep shockwave should damage nearby enemy just from walking!")
	var ehp1 := str_enemy.hp
	_assert(p_str.trigger_stride_checkin() and p_str.stride_surge_timer >= 4.5 and str_enemy.hp < ehp1 - 40.0, "Strider [Q] Check-In should boost speed and blast nearby enemies")
	var cash_before_500 := econ_str.cash
	p_str.add_stride_steps(400)
	_assert(econ_str.cash >= cash_before_500 + 390, "500-Step Golden Nova + 4x100 step bounties should award massive cash")
	econ_str.award_kill(3000, false)
	_assert(econ_str.buy_weapon("boombox_woofer") and p_str.switch_to_weapon("boombox_woofer"), "Should buy and equip Boombox Woofer")
	var bass_enemy := EnemyUnit.new()
	bass_enemy.setup("furnace_charger", diff, 1.0)
	host.add_child(bass_enemy)
	bass_enemy.global_position = p_str.global_position + Vector3(0.0, 0.0, -5.0)
	var ehp2 := bass_enemy.hp
	_assert(p_str.fire_current_weapon() and bass_enemy.hp < ehp2, "Boombox Woofer sonic wave should damage enemy")

	host.free()
	if _fails == 0:
		print("COMBAT_SIM_TESTS_PASSED")
		quit(0)
	else:
		print("COMBAT_SIM_TESTS_FAILED count=%d" % _fails)
		quit(1)
