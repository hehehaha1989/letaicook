extends SceneTree

const MasteryDataScript := preload("res://scripts/core/mastery_data.gd")
const UnitDataScript := preload("res://scripts/core/unit_data.gd")
const UnitStateScript := preload("res://scripts/core/unit_state.gd")
const GridMapScript := preload("res://scripts/core/grid_map.gd")
const CombatResolverScript := preload("res://scripts/core/combat_resolver.gd")
const EnemyAIScript := preload("res://scripts/core/enemy_ai.gd")
const RosterFactoryScript := preload("res://scripts/core/roster_factory.gd")


func _assert(cond: bool, msg: String) -> bool:
	if not cond:
		push_error("ASSERTION FAILED: " + msg)
		print("FAIL: " + msg)
		return false
	return true


func _init() -> void:
	var ok: bool = true

	var grid_map = RosterFactoryScript.create_demo_map()
	var units = RosterFactoryScript.create_demo_units()

	ok = _assert(grid_map.width == 10 and grid_map.height == 8, "Map size should be 10x8") and ok
	ok = _assert(grid_map.get_def_bonus(Vector2i(2, 3)) == 2, "Cover tile should grant DEF +2") and ok
	ok = _assert(grid_map.get_avo_bonus(Vector2i(2, 3)) == 20, "Cover tile should grant AVO +20") and ok
	ok = _assert(grid_map.get_terrain(Vector2i(3, 2)) == GridMapScript.Terrain.TERRAIN_WALL, "Wall tile check") and ok

	var vanguard = units[0]
	var striker = units[1]
	var sniper = units[2]
	var thug1 = units[3]
	var gunner = units[5]

	# 1. BFS movement should exclude walls
	var reachable: Dictionary = grid_map.get_reachable_tiles(vanguard, units)
	ok = _assert(not reachable.has(Vector2i(3, 2)), "Wall tile must not be reachable") and ok

	# 2. Striker (SPD 12) vs Thug (SPD 7) at distance 1 -> double attack
	striker.grid_pos = Vector2i(6, 3)
	thug1.grid_pos = Vector2i(7, 3) # on COVER (DEF +2, AVO +20)
	var fc_striker: Dictionary = CombatResolverScript.compute_forecast(striker, thug1, grid_map)
	ok = _assert(bool(fc_striker["attacker_double"]), "Striker should double Thug (12 - 7 >= 4)") and ok
	ok = _assert(bool(fc_striker["defender_can_counter"]), "Thug should counter at distance 1") and ok
	# Striker ATK 11 - (Thug DEF 3 + Cover DEF 2) = 6
	ok = _assert(int(fc_striker["attacker_damage"]) == 6, "Striker damage into cover should be 6, got %d" % int(fc_striker["attacker_damage"])) and ok

	# 3. Sniper (RNG 2-3) attacking Thug (RNG 1) at distance 2 -> Deadeye (+15 hit/crit) & no counter
	sniper.grid_pos = Vector2i(5, 3)
	var fc_sniper: Dictionary = CombatResolverScript.compute_forecast(sniper, thug1, grid_map)
	ok = _assert(not bool(fc_sniper["defender_can_counter"]), "Melee Thug cannot counter Sniper at distance 2") and ok
	var sniper_ms: Array = fc_sniper["attacker_masteries"]
	ok = _assert(sniper_ms.has("鹰眼"), "Sniper Deadeye mastery should activate at distance 2") and ok

	# 4. Vanguard defending against Gunner -> Iron Guard (+3 DEF)
	vanguard.grid_pos = Vector2i(1, 3)
	gunner.grid_pos = Vector2i(1, 5)
	var fc_gunner: Dictionary = CombatResolverScript.compute_forecast(gunner, vanguard, grid_map)
	# Gunner ATK 10 - (Vanguard DEF 7 + Iron Guard 3) = 0 -> clamped to 1
	ok = _assert(int(fc_gunner["attacker_damage"]) == 1, "Iron Guard should reduce Gunner damage to min 1") and ok

	# 5. Resolve combat & Momentum refresh on kill
	thug1.hp = 4
	thug1.grid_pos = Vector2i(7, 4)
	striker.grid_pos = Vector2i(6, 4)
	striker.has_acted = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var res: Dictionary = CombatResolverScript.resolve_combat(striker, thug1, grid_map, rng)
	ok = _assert(not thug1.is_alive(), "Thug with 4 HP should die to Striker") and ok
	ok = _assert(bool(res["refreshed_attacker"]), "Striker should trigger Momentum refresh on kill") and ok
	ok = _assert(not striker.has_acted, "Striker has_acted should reset after Momentum") and ok

	# 6. EnemyAI decision check
	var ai_decision: Dictionary = EnemyAIScript.decide_action(gunner, units, grid_map)
	ok = _assert(grid_map.in_bounds(ai_decision["move_to"]), "EnemyAI move_to must be in bounds") and ok

	if ok:
		print("ALL_TESTS_PASSED")
		quit(0)
	else:
		print("TESTS_FAILED")
		quit(1)
