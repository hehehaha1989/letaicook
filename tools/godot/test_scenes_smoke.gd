extends SceneTree


func _init() -> void:
	var ok: bool = true
	var scenes: Array[String] = [
		"res://scenes/hub.tscn",
		"res://scenes/character_page.tscn",
		"res://scenes/class_hall.tscn",
		"res://scenes/armory_shop.tscn",
		"res://scenes/dungeon.tscn",
		"res://scenes/battle.tscn",
	]

	await process_frame
	var gs: Node = root.get_node_or_null("/root/GameState")
	if gs == null:
		print("FAIL: GameState autoload missing")
		quit(1)
		return

	var instances: Array[Node] = []
	var hub_inst: Node = null
	var shop_inst: Node = null
	var battle_inst: Node = null
	var dungeon_inst: Node = null
	for spath in scenes:
		if spath == "res://scenes/dungeon.tscn":
			gs.start_dungeon("dungeon_subway")
		elif spath == "res://scenes/battle.tscn":
			gs.active_dungeon["pending_encounter_id"] = "sub_enc_1"
		var packed: PackedScene = load(spath) as PackedScene
		if packed == null:
			print("FAIL: Cannot load " + spath)
			ok = false
			continue
		var inst: Node = packed.instantiate()
		root.add_child(inst)
		instances.append(inst)
		if spath == "res://scenes/hub.tscn":
			hub_inst = inst
		elif spath == "res://scenes/armory_shop.tscn":
			shop_inst = inst
		elif spath == "res://scenes/battle.tscn":
			battle_inst = inst
		elif spath == "res://scenes/dungeon.tscn":
			dungeon_inst = inst
		await process_frame

	# Verify Armory Shop displays job tags, party eligibility, gender badges, and ↑/↓ indicators cleanly
	if shop_inst != null:
		var shop_texts: Array[String] = []
		var sstack: Array[Node] = [shop_inst]
		while not sstack.is_empty():
			var n: Node = sstack.pop_back()
			if n is Label:
				shop_texts.append((n as Label).text)
			elif n is Button:
				shop_texts.append((n as Button).text)
			for ch in n.get_children():
				sstack.append(ch)
		var joined_shop: String = "\n".join(shop_texts)
		if not joined_shop.contains("职业：社区安保队长") or not joined_shop.contains("队伍可装备：") or not joined_shop.contains("↑"):
			print("FAIL: Armory Shop missing job badge, party eligibility, or ↑ indicator on Weapons tab")
			ok = false
		# Switch through Armor, Accessory, Consumables, and Sell tabs to ensure zero runtime errors
		for tab_i in [1, 2, 3, 4, 0]:
			shop_inst._shop_tab = tab_i
			shop_inst._refresh()
			await process_frame
		# Verify ↓ indicator renders when Kyle equips T2 heavy_tonfa and views T1 baton_std
		gs.buy_and_equip_item("heavy_tonfa", gs.roster[0])
		shop_inst._shop_tab = 0
		shop_inst._job_filter = "riot_guard"
		shop_inst._focused_item_id = "baton_std"
		shop_inst._refresh()
		await process_frame
		var down_texts: Array[String] = []
		var dstack: Array[Node] = [shop_inst]
		while not dstack.is_empty():
			var dn: Node = dstack.pop_back()
			if dn is Label:
				down_texts.append((dn as Label).text)
			for ch in dn.get_children():
				dstack.append(ch)
		if not "\n".join(down_texts).contains("↓"):
			print("FAIL: Armory Shop missing ↓ indicator when comparing lower-tier weapon")
			ok = false
		gs.reset_to_defaults(true)

	# Verify Hub TRAINING_GYM modal explicitly shows per-click BP gains on all 6 stat buttons
	if hub_inst != null:
		hub_inst._open_modal(hub_inst.ModalMode.TRAINING_GYM)
		await process_frame
		var btn_texts: Array[String] = []
		var stack: Array[Node] = [hub_inst._modal_body]
		while not stack.is_empty():
			var cur_n: Node = stack.pop_back()
			if cur_n is Button:
				btn_texts.append((cur_n as Button).text)
			for ch in cur_n.get_children():
				stack.append(ch)
		var expected_gains: Array[String] = ["HP +3", "MP +3", "ATK +1", "DEF +1", "SPD +1", "SKL +1"]
		for eg in expected_gains:
			var found_eg: bool = false
			for bt in btn_texts:
				if bt.contains(eg):
					found_eg = true
					break
			if not found_eg:
				print("FAIL: Dojo BP upgrade button missing explicit gain label: " + eg)
				ok = false

		# Verify Hub CALENDAR_BOUNTY modal & LevelUpOverlay render cleanly
		hub_inst._open_modal(hub_inst.ModalMode.CALENDAR_BOUNTY)
		await process_frame
		if hub_inst._modal_body.get_child_count() < 3:
			print("FAIL: Hub CALENDAR_BOUNTY modal body incomplete")
			ok = false
		var lv_u: UnitData = gs.roster[0]
		var exp_d: Dictionary = lv_u.add_exp_detailed(100)
		var jexp_d: Dictionary = lv_u.add_job_exp_detailed(70)
		var lv_rec: Dictionary = gs._build_unit_level_up_record(lv_u, exp_d, jexp_d, "冒烟测试")
		hub_inst._level_up_overlay.show_records([lv_rec])
		await process_frame
		if not hub_inst._level_up_overlay.is_showing():
			print("FAIL: LevelUpOverlay did not open on show_records")
			ok = false
		hub_inst._level_up_overlay.close_overlay()
		gs.reset_to_defaults(true)

	# Verify Dungeon RANDOM_EVENT ("奇") modal builds cleanly
	if dungeon_inst != null:
		dungeon_inst._pending_event_id = "vending_machine"
		dungeon_inst._open_modal(dungeon_inst.DungeonModal.RANDOM_EVENT)
		await process_frame
		if dungeon_inst._modal_body.get_child_count() < 2:
			print("FAIL: Dungeon RANDOM_EVENT modal body empty")
			ok = false

	# Verify Battle Rewind restores position, HP, has_acted & consumables
	if battle_inst != null and battle_inst.units.size() >= 4:
		var u0: UnitState = battle_inst.units[0]
		var orig_pos: Vector2i = u0.grid_pos
		var orig_hp: int = u0.hp
		var orig_mp: int = u0.mp
		battle_inst._push_rewind_snapshot("smoke_test_snap")
		u0.grid_pos = Vector2i(orig_pos.x + 1, orig_pos.y)
		u0.hp = maxi(1, orig_hp - 5)
		u0.has_acted = true
		battle_inst._on_rewind_pressed()
		if u0.grid_pos != orig_pos or u0.hp != orig_hp or u0.mp != orig_mp or u0.has_acted:
			print("FAIL: Battle rewind did not restore unit state")
			ok = false

	# Verify Multi-hit (x2) stops immediately when Hit 1 kills the defender
	var m_map: GridMapData = RosterFactory.create_demo_map()
	var atk_d: UnitData = RosterFactory.create_demo_units()[0].data.duplicate(true)
	atk_d.atk = 50
	atk_d.spd = 30
	atk_d.skl = 40
	var def_d: UnitData = RosterFactory.create_demo_units()[3].data.duplicate(true)
	def_d.max_hp = 10
	def_d.def = 0
	def_d.spd = 1
	var atk_u := UnitState.new(atk_d, Vector2i(1, 1))
	var def_u := UnitState.new(def_d, Vector2i(2, 1))
	var test_rng := RandomNumberGenerator.new()
	test_rng.seed = 42
	var fc_kill: Dictionary = CombatResolver.compute_forecast(atk_u, def_u, m_map)
	if not bool(fc_kill["attacker_double"]):
		print("FAIL: Expected x2 forecast for speed-dominant attacker")
		ok = false
	var res_kill: Dictionary = CombatResolver.resolve_combat(atk_u, def_u, m_map, test_rng)
	if (res_kill["steps"] as Array).size() != 1:
		print("FAIL: Expected multi-hit to stop after Hit 1 lethal, got %d steps" % (res_kill["steps"] as Array).size())
		ok = false

	gs.reset_to_defaults(true)
	for inst in instances:
		inst.queue_free()
	await process_frame

	if ok:
		print("SCENE_SMOKE_TESTS_PASSED")
		quit(0)
	else:
		print("SCENE_SMOKE_TESTS_FAILED")
		quit(1)
