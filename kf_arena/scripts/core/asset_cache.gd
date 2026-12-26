extends Node

## Autoload AssetCache:
##   1. HiDPI-aware window sizing on startup (88% of screen, centered) + global F11 fullscreen toggle
##   2. Background threaded preloading of arena.tscn, map GLBs, weapon GLBs & enemy GLBs (zero Deploy hitch)
##   3. Cached SVG Texture2D & PackedScene registry + shared persistent SfxSynth

var _tex_cache: Dictionary = {}
var _scene_cache: Dictionary = {}
var _threaded_paths: Array[String] = []
var sfx: SfxSynth = null

const PRELOAD_PATHS: Array[String] = [
	"res://scenes/arena.tscn",
	"res://assets/generated/map/arena_shell.glb",
	"res://assets/generated/map/arena_cover_props.glb",
	"res://assets/generated/map/map_cryo_vault_shell.glb",
	"res://assets/generated/map/map_cryo_vault_props.glb",
	"res://assets/generated/map/map_skybridge_transit_shell.glb",
	"res://assets/generated/map/map_skybridge_transit_props.glb",
	"res://assets/generated/map/arena_trader_pod.glb",
	"res://assets/generated/map/arena_spawn_gate.glb",
	"res://assets/generated/map/pickup_ammo.glb",
	"res://assets/generated/map/pickup_medkit.glb",
	"res://assets/generated/map/hangar_pedestal.glb",
	"res://assets/generated/map/jump_pad.glb",
	"res://assets/generated/map/turret_sentry_base.glb",
	"res://assets/generated/map/turret_sentry_head.glb",
	"res://assets/generated/weapons/tactical_grenade.glb",
	"res://assets/generated/enemies/enemy_drone_swarmer.glb",
	"res://assets/generated/enemies/enemy_riot_walker.glb",
	"res://assets/generated/enemies/enemy_plasma_spitter.glb",
	"res://assets/generated/enemies/enemy_cloak_stalker.glb",
	"res://assets/generated/enemies/enemy_furnace_charger.glb",
	"res://assets/generated/enemies/enemy_colossus_boss.glb",
	"res://assets/generated/enemies/enemy_micro_swarmer.glb",
	"res://assets/generated/enemies/enemy_splitter_carrier.glb",
	"res://assets/generated/enemies/enemy_hover_skimmer.glb",
	"res://assets/generated/enemies/enemy_phase_runner.glb",
	"res://assets/generated/map/map_aegis_conduit_shell.glb",
	"res://assets/generated/map/map_aegis_conduit_props.glb",
	"res://assets/generated/map/aegis_core.glb",
	"res://assets/generated/map/tower_pad_base.glb",
	"res://assets/generated/towers/tower_pulse_base.glb",
	"res://assets/generated/towers/tower_pulse_head.glb",
	"res://assets/generated/towers/tower_cryo_base.glb",
	"res://assets/generated/towers/tower_cryo_head.glb",
	"res://assets/generated/towers/tower_arc_base.glb",
	"res://assets/generated/towers/tower_arc_head.glb",
	"res://assets/generated/towers/tower_beacon_base.glb",
	"res://assets/generated/towers/tower_beacon_head.glb",
	"res://assets/generated/towers/tower_vortex_base.glb",
	"res://assets/generated/towers/tower_vortex_head.glb",
	"res://assets/generated/towers/tower_mortar_base.glb",
	"res://assets/generated/towers/tower_mortar_head.glb",
	"res://assets/generated/support/support_chopper_body.glb",
	"res://assets/generated/support/support_chopper_rotor.glb",
	"res://assets/generated/support/support_chopper_tailrotor.glb",
	"res://assets/generated/support/support_striker_jet.glb",
	"res://assets/generated/weapons/wpn_valkyrie_rpg.glb",
	"res://assets/generated/weapons/wpn_laser_designator.glb",
]

func _ready() -> void:
	_setup_initial_window()
	sfx = SfxSynth.new()
	sfx.name = "GlobalSfx"
	add_child(sfx)
	if DisplayServer.get_name() != "headless":
		_start_background_preload()

func _setup_initial_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var win := get_window()
	if win == null:
		return
	var screen_idx := DisplayServer.window_get_current_screen()
	var usable := DisplayServer.screen_get_usable_rect(screen_idx)
	if usable.size.x > 640 and usable.size.y > 400:
		var target_w := int(round(float(usable.size.x) * 0.88))
		var target_h := int(round(float(usable.size.y) * 0.88))
		win.size = Vector2i(target_w, target_h)
		win.position = usable.position + Vector2i((usable.size.x - target_w) / 2, (usable.size.y - target_h) / 2)

func _unhandled_input(event: InputEvent) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		toggle_fullscreen()

func toggle_fullscreen() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		_setup_initial_window()
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func is_fullscreen() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	var mode := DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN

func _start_background_preload() -> void:
	var all_paths: Array[String] = PRELOAD_PATHS.duplicate()
	for wid in WeaponCatalog.WEAPON_ORDER:
		all_paths.append("res://assets/generated/weapons/wpn_%s.glb" % wid)
	for p in all_paths:
		if ResourceLoader.exists(p):
			ResourceLoader.load_threaded_request(p, "", true)
			_threaded_paths.append(p)

func _process(_delta: float) -> void:
	if _threaded_paths.is_empty():
		return
	# Drain at most 2 completed threaded loads per frame so Lobby stays 60fps silky
	var checked := 0
	var i := _threaded_paths.size() - 1
	while i >= 0 and checked < 2:
		var p := _threaded_paths[i]
		var st := ResourceLoader.load_threaded_get_status(p)
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			_scene_cache[p] = ResourceLoader.load_threaded_get(p)
			_threaded_paths.remove_at(i)
			checked += 1
		elif st == ResourceLoader.THREAD_LOAD_FAILED or st == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_threaded_paths.remove_at(i)
		i -= 1

func get_preload_progress() -> float:
	var total := PRELOAD_PATHS.size() + WeaponCatalog.WEAPON_ORDER.size()
	if total <= 0:
		return 1.0
	return clampf(float(total - _threaded_paths.size()) / float(total), 0.0, 1.0)

func get_packed(path: String) -> PackedScene:
	if _scene_cache.has(path) and _scene_cache[path] is PackedScene:
		return _scene_cache[path] as PackedScene
	if _threaded_paths.has(path):
		var res = ResourceLoader.load_threaded_get(path)
		_threaded_paths.erase(path)
		if res is PackedScene:
			_scene_cache[path] = res
			return res as PackedScene
	var loaded = load(path)
	if loaded is PackedScene:
		_scene_cache[path] = loaded
		return loaded as PackedScene
	return null

func get_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is Texture2D:
			_tex_cache[path] = res
			return res as Texture2D
	return null

func perk_icon(perk_id: String) -> Texture2D:
	return get_tex("res://assets/ui/perks/perk_%s.svg" % perk_id)

func weapon_icon(weapon_id: String) -> Texture2D:
	return get_tex("res://assets/ui/weapons/wpn_icon_%s.svg" % weapon_id)

func enemy_icon(enemy_id: String) -> Texture2D:
	return get_tex("res://assets/ui/enemies/enemy_icon_%s.svg" % enemy_id)

func ui_icon(icon_id: String) -> Texture2D:
	return get_tex("res://assets/ui/icons/ico_%s.svg" % icon_id)

func play_sfx(sfx_name: String, vol_db: float = -4.0, pitch: float = 1.0) -> void:
	if sfx != null:
		sfx.play(sfx_name, vol_db, pitch)
