extends SceneTree


func _init() -> void:
	var ok: bool = true

	var hub_packed: PackedScene = load("res://scenes/hub.tscn") as PackedScene
	if hub_packed == null:
		print("FAIL: Cannot load hub.tscn")
		quit(1)
		return
	var hub_inst: Node = hub_packed.instantiate()
	root.add_child(hub_inst)
	await process_frame

	var gs: Node = root.get_node_or_null("/root/GameState")
	if gs == null:
		print("FAIL: GameState autoload missing")
		quit(1)
		return
	gs.start_dungeon("dungeon_subway")

	var dng_packed: PackedScene = load("res://scenes/dungeon.tscn") as PackedScene
	if dng_packed == null:
		print("FAIL: Cannot load dungeon.tscn")
		quit(1)
		return
	var dng_inst: Node = dng_packed.instantiate()
	root.add_child(dng_inst)
	await process_frame

	gs.active_dungeon["pending_encounter_id"] = "sub_enc_1"
	var bat_packed: PackedScene = load("res://scenes/battle.tscn") as PackedScene
	if bat_packed == null:
		print("FAIL: Cannot load battle.tscn")
		quit(1)
		return
	var bat_inst: Node = bat_packed.instantiate()
	root.add_child(bat_inst)
	await process_frame

	gs.reset_to_defaults(true)
	hub_inst.queue_free()
	dng_inst.queue_free()
	bat_inst.queue_free()
	await process_frame

	if ok:
		print("SCENE_SMOKE_TESTS_PASSED")
		quit(0)
	else:
		quit(1)
