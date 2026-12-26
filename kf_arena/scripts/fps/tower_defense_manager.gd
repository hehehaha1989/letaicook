class_name TowerDefenseManager
extends Node3D

## Orchestrates Aegis TD (First-Person Kingdom Rush x Bloons TD Mode) in kf_arena V6:
##   - Monumental 3D Aegis Fusion Core with live Core Integrity (20/20)
##   - 14 Fixed Holographic Build Pads (P01..P14) with 3D aim highlights & range preview rings
##   - Dual-Mode Tower Management:
##       1. [F] Field Ops Remote Control (up to 24m crosshair lock)
##       2. [Tab] Tactical Overhead Command Camera (45-deg bird's-eye view, 0.25x combat slow-mo, click any pad!)
##   - Real-time Support Beacon Player Aura aggregator & Quantum Mint wave dividends!

signal core_hp_changed(cur_hp: int, max_hp: int)
signal core_destroyed
signal tactical_view_changed(active: bool)
signal pad_selected_for_ui(pad_id: String)
signal td_banner(text: String, color: Color)

const MAX_CORE_HP: int = 20

var arena_builder: ArenaBuilder = null
var player: PlayerController = null
var economy: EconomyManager = null
var effects_root: Node3D = null
var sfx: SfxSynth = null

var core_hp: int = MAX_CORE_HP
var core_pos: Vector3 = Vector3(0.0, 0.0, 28.0)
var _core_node: Node3D = null
var _core_label: Label3D = null

## pad_id -> {"id", "label", "pos", "node", "label3d", "tower": DefenseTower|null}
var pads: Dictionary = {}
var pad_order: Array[String] = []
var lanes: Dictionary = {} # lane_id -> Array[Vector3]

var hovered_pad_id: String = ""
var selected_pad_id: String = ""
var tactical_view_active: bool = false
var overhead_cam: Camera3D = null
var _range_preview: MeshInstance3D = null
var _range_preview_mat: StandardMaterial3D = null

# Aggregated real-time Support Beacon aura buffs for FPS Player!
var player_in_beacon: bool = false
var beacon_fire_rate_bonus: float = 0.0
var beacon_ammo_save_chance: float = 0.0
var beacon_oc_per_sec: float = 0.0
var _beacon_ammo_tick: float = 3.0

func setup(p_builder: ArenaBuilder, p_player: PlayerController, p_econ: EconomyManager, p_effects: Node3D, p_sfx: SfxSynth) -> void:
	arena_builder = p_builder
	player = p_player
	economy = p_econ
	effects_root = p_effects
	sfx = p_sfx
	core_hp = MAX_CORE_HP
	_load_td_layout()
	_spawn_core_and_pads()
	_setup_overhead_camera()
	_setup_range_preview()

func _load_td_layout() -> void:
	lanes.clear()
	pads.clear()
	pad_order.clear()
	if arena_builder == null:
		return
	var data: Dictionary = arena_builder.layout_data
	var cp: Array = data.get("core_pos", [0.0, 0.0, 28.0])
	core_pos = Vector3(float(cp[0]), float(cp[1]), float(cp[2]))

	for ln in data.get("lanes", []):
		var lid := String(ln["id"])
		var wps: Array[Vector3] = []
		for wp in ln["waypoints"]:
			wps.append(Vector3(float(wp[0]), float(wp[1]), float(wp[2])))
		lanes[lid] = wps

	for pd in data.get("tower_pads", []):
		var pid := String(pd["id"])
		var p_arr: Array = pd["pos"]
		pad_order.append(pid)
		pads[pid] = {
			"id": pid,
			"label": String(pd.get("label", pid)),
			"pos": Vector3(float(p_arr[0]), float(p_arr[1]), float(p_arr[2])),
			"node": null,
			"label3d": null,
			"tower": null,
		}

func _spawn_core_and_pads() -> void:
	var cache := get_node_or_null("/root/AssetCache")
	var core_res: PackedScene = cache.get_packed("res://assets/generated/map/aegis_core.glb") if (cache != null and cache.has_method("get_packed")) else (load("res://assets/generated/map/aegis_core.glb") as PackedScene)
	if core_res != null:
		_core_node = core_res.instantiate() as Node3D
		_core_node.name = "AegisFusionCore"
		add_child(_core_node)
		_core_node.global_position = core_pos

	_core_label = Label3D.new()
	_core_label.position = core_pos + Vector3(0.0, 6.2, 0.0)
	_core_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_core_label.font_size = 38
	_core_label.pixel_size = 0.012
	_core_label.modulate = UIStyle.ACCENT_CYAN
	_core_label.text = "🛡 AEGIS CORE  %d / %d" % [core_hp, MAX_CORE_HP]
	add_child(_core_label)

	var pad_res: PackedScene = cache.get_packed("res://assets/generated/map/tower_pad_base.glb") if (cache != null and cache.has_method("get_packed")) else (load("res://assets/generated/map/tower_pad_base.glb") as PackedScene)
	for pid in pad_order:
		var info: Dictionary = pads[pid]
		var ppos: Vector3 = info["pos"]
		var holder := Node3D.new()
		holder.name = "TowerPad_" + pid
		add_child(holder)
		holder.global_position = ppos
		if pad_res != null:
			holder.add_child(pad_res.instantiate())
		var lbl := Label3D.new()
		lbl.position = Vector3(0.0, 1.35, 0.0)
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.font_size = 24
		lbl.pixel_size = 0.009
		lbl.modulate = UIStyle.ACCENT_CYAN
		lbl.text = "[%s] 空基座 [F]" % pid
		holder.add_child(lbl)
		info["node"] = holder
		info["label3d"] = lbl

func _setup_overhead_camera() -> void:
	overhead_cam = Camera3D.new()
	overhead_cam.name = "TacticalOverheadCamera"
	overhead_cam.fov = 58.0
	overhead_cam.current = false
	add_child(overhead_cam)
	overhead_cam.position = Vector3(0.0, 66.0, 36.0)
	overhead_cam.look_at(Vector3(0.0, 0.0, 2.0), Vector3.UP)

func _setup_range_preview() -> void:
	_range_preview = MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 0.96
	tor.outer_radius = 1.0
	_range_preview.mesh = tor
	_range_preview_mat = StandardMaterial3D.new()
	_range_preview_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_range_preview_mat.albedo_color = Color(0.24, 0.92, 1.0, 0.72)
	_range_preview_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_range_preview.material_override = _range_preview_mat
	_range_preview.visible = false
	add_child(_range_preview)

func get_lane_waypoints(lane_id: String) -> Array[Vector3]:
	if lanes.has(lane_id):
		return lanes[lane_id]
	for k in lanes.keys():
		return lanes[k]
	return []

func damage_core(amount: int, enemy_name: String) -> void:
	if core_hp <= 0:
		return
	core_hp = maxi(0, core_hp - maxi(1, amount))
	if _core_label != null:
		_core_label.text = "🛡 AEGIS CORE  %d / %d" % [core_hp, MAX_CORE_HP]
		_core_label.modulate = UIStyle.ACCENT_CRIMSON if core_hp <= 6 else (UIStyle.ACCENT_AMBER if core_hp <= 12 else UIStyle.ACCENT_CYAN)
	if effects_root != null:
		Projectile._spawn_blast_vfx(effects_root, core_pos + Vector3(0.0, 2.6, 0.0), 6.5, Color(1.0, 0.22, 0.18))
	if sfx != null:
		sfx.play("core_hit", -1.0)
	core_hp_changed.emit(core_hp, MAX_CORE_HP)
	td_banner.emit("⚠ 圣盾核心遭 %s 突破! -%d 耐久 (剩余 %d/%d)" % [enemy_name, amount, core_hp, MAX_CORE_HP], UIStyle.ACCENT_CRIMSON)
	if core_hp <= 0:
		core_destroyed.emit()

func build_tower_on_pad(pad_id: String, tower_id: String) -> bool:
	if not pads.has(pad_id) or economy == null:
		return false
	var info: Dictionary = pads[pad_id]
	if is_instance_valid(info["tower"]):
		return false
	var cfg := TowerCatalog.get_tower(tower_id)
	var cost := int(cfg["base_cost"])
	if not economy.spend_cash(cost):
		td_banner.emit("现金不足! 建造 %s 需 $%d" % [String(cfg["name"]), cost], UIStyle.ACCENT_CRIMSON)
		return false
	var tw := DefenseTower.new()
	add_child(tw)
	tw.global_position = (info["pos"] as Vector3) + Vector3(0.0, 0.28, 0.0)
	tw.setup(pad_id, tower_id, cost, player, effects_root, sfx)
	info["tower"] = tw
	var lbl: Label3D = info["label3d"]
	if is_instance_valid(lbl):
		lbl.visible = false
	if effects_root != null:
		WeaponViewmodel.spawn_impact_spark(effects_root, tw.global_position + Vector3(0.0, 1.5, 0.0), cfg["accent"])
	if sfx != null:
		sfx.play("build", -2.5)
	td_banner.emit("🏗 已在 [%s] 建造 %s!" % [pad_id, String(cfg["name"])], cfg["accent"])
	_recompute_global_beacon_economy()
	return true

func upgrade_tower_on_pad(pad_id: String, branch_key: String = "") -> bool:
	if not pads.has(pad_id) or economy == null:
		return false
	var tw: DefenseTower = pads[pad_id]["tower"]
	if not is_instance_valid(tw) or tw.level >= 3:
		return false
	var cost := TowerCatalog.get_upgrade_cost(tw.tower_id, tw.level)
	if cost <= 0 or not economy.spend_cash(cost):
		td_banner.emit("现金不足! 升级需 $%d" % cost, UIStyle.ACCENT_CRIMSON)
		return false
	tw.upgrade(cost, branch_key)
	var bname := String(tw.stats.get("branch_name", ""))
	if bname != "":
		td_banner.emit("★ [%s] 进阶专精：%s!" % [pad_id, bname], UIStyle.ACCENT_GOLD)
	else:
		td_banner.emit("⬆ [%s] %s 升至 Lv.%d!" % [pad_id, String(tw.stats["name"]), tw.level], tw.stats["accent"])
	_recompute_global_beacon_economy()
	return true

func sell_tower_on_pad(pad_id: String) -> int:
	if not pads.has(pad_id) or economy == null:
		return 0
	var info: Dictionary = pads[pad_id]
	var tw: DefenseTower = info["tower"]
	if not is_instance_valid(tw):
		return 0
	var refund := tw.get_sell_refund()
	tw.queue_free()
	info["tower"] = null
	var lbl: Label3D = info["label3d"]
	if is_instance_valid(lbl):
		lbl.visible = true
	economy.refund_cash(refund)
	if sfx != null:
		sfx.play("cash", -4.0)
	td_banner.emit("♻ 已拆除 [%s] 防御塔 · 返还 $%d" % [pad_id, refund], UIStyle.ACCENT_AMBER)
	_recompute_global_beacon_economy()
	return refund

func cycle_pad_target_mode(pad_id: String) -> String:
	if not pads.has(pad_id):
		return "first"
	var tw: DefenseTower = pads[pad_id]["tower"]
	if not is_instance_valid(tw):
		return "first"
	return tw.cycle_target_mode()

func global_overclock_all_towers(cost: int = 260) -> bool:
	if economy == null or get_built_tower_count() <= 0:
		return false
	if not economy.spend_cash(cost):
		td_banner.emit("全局超频需 $%d" % cost, UIStyle.ACCENT_CRIMSON)
		return false
	for pid in pad_order:
		var tw: DefenseTower = pads[pid]["tower"]
		if is_instance_valid(tw):
			tw.apply_overclock(10.0)
	if sfx != null:
		sfx.play("overclock", -2.0)
	td_banner.emit("⚡ 全防线 %d 座防御塔同步超频 10s (+45%%射速 +20%%伤)!" % get_built_tower_count(), UIStyle.ACCENT_CYAN)
	return true

func award_wave_beacon_dividends() -> int:
	var total := 0
	for pid in pad_order:
		var tw: DefenseTower = pads[pid]["tower"]
		if is_instance_valid(tw) and tw.tower_id == "beacon":
			var bonus := int(tw.stats.get("wave_cash_bonus", 0))
			total += bonus
	if total > 0 and economy != null:
		economy.refund_cash(total)
		td_banner.emit("💰 量子印钞雷达派发波次分红 +$%d!" % total, UIStyle.ACCENT_GOLD)
	return total

func get_built_tower_count() -> int:
	var c := 0
	for pid in pad_order:
		if is_instance_valid(pads[pid]["tower"]):
			c += 1
	return c

func _recompute_global_beacon_economy() -> void:
	if economy == null:
		return
	var max_disc := 0.0
	for pid in pad_order:
		var tw: DefenseTower = pads[pid]["tower"]
		if is_instance_valid(tw) and tw.tower_id == "beacon":
			max_disc = maxf(max_disc, float(tw.stats.get("wmd_discount", 0.0)))
	economy.td_wmd_discount = max_disc

func set_tactical_view(enabled: bool) -> void:
	if tactical_view_active == enabled:
		return
	tactical_view_active = enabled
	if overhead_cam != null:
		overhead_cam.current = enabled
	if player != null and player.camera != null:
		player.camera.current = not enabled
	if not enabled:
		selected_pad_id = ""
		if _range_preview != null:
			_range_preview.visible = false
	tactical_view_changed.emit(enabled)

func pick_pad_at_screen_pos(screen_pos: Vector2) -> String:
	if overhead_cam == null:
		return ""
	var origin := overhead_cam.project_ray_origin(screen_pos)
	var dir := overhead_cam.project_ray_normal(screen_pos)
	if absf(dir.y) < 0.01:
		return ""
	var t := -origin.y / dir.y
	if t <= 0.0:
		return ""
	var world_pt := origin + dir * t
	var best_id := ""
	var best_d := 5.8
	for pid in pad_order:
		var pp: Vector3 = pads[pid]["pos"]
		var d := Vector2(pp.x - world_pt.x, pp.z - world_pt.z).length()
		if d < best_d:
			best_d = d
			best_id = pid
	if best_id != "":
		selected_pad_id = best_id
		_update_range_preview(best_id)
		pad_selected_for_ui.emit(best_id)
	return best_id

func find_aimed_pad_in_fps(max_dist: float = 26.0) -> String:
	if player == null or player.camera == null or not player.camera.is_inside_tree():
		return ""
	var origin := player.camera.global_position
	var fwd := -player.camera.global_transform.basis.z.normalized()
	var best_id := ""
	var best_score := 0.82
	for pid in pad_order:
		var pp: Vector3 = (pads[pid]["pos"] as Vector3) + Vector3(0.0, 0.8, 0.0)
		var to_p := pp - origin
		var d := to_p.length()
		if d > max_dist or d < 0.5:
			continue
		var dot := fwd.dot(to_p / d)
		if dot > best_score:
			best_score = dot
			best_id = pid
	return best_id

func _update_range_preview(pad_id: String) -> void:
	if _range_preview == null or not pads.has(pad_id):
		if _range_preview != null:
			_range_preview.visible = false
		return
	var info: Dictionary = pads[pad_id]
	var tw: DefenseTower = info["tower"]
	_range_preview.global_position = (info["pos"] as Vector3) + Vector3(0.0, 0.24, 0.0)
	if is_instance_valid(tw):
		var r := tw.get_range()
		_range_preview.scale = Vector3(r, 1.0, r)
		var acc: Color = tw.stats["accent"]
		_range_preview_mat.albedo_color = Color(acc.r, acc.g, acc.b, 0.72)
	else:
		_range_preview.scale = Vector3(18.0, 1.0, 18.0)
		_range_preview_mat.albedo_color = Color(0.24, 0.92, 1.0, 0.50)
	_range_preview.visible = true

func _process(delta: float) -> void:
	if is_instance_valid(_core_node):
		_core_node.rotation.y += delta * 0.45

	if not tactical_view_active:
		hovered_pad_id = find_aimed_pad_in_fps(24.0)
		if selected_pad_id == "" and _range_preview != null:
			if hovered_pad_id != "":
				_update_range_preview(hovered_pad_id)
			else:
				_range_preview.visible = false

	_tick_player_beacon_aura(delta)

func _tick_player_beacon_aura(delta: float) -> void:
	player_in_beacon = false
	beacon_fire_rate_bonus = 0.0
	beacon_ammo_save_chance = 0.0
	beacon_oc_per_sec = 0.0
	var heal_hps := 0.0
	var bounty_b := 0.0

	if is_instance_valid(player):
		for pid in pad_order:
			var tw: DefenseTower = pads[pid]["tower"]
			if not is_instance_valid(tw) or tw.tower_id != "beacon":
				continue
			var d := Vector2(player.global_position.x - tw.global_position.x, player.global_position.z - tw.global_position.z).length()
			if d <= tw.get_range():
				player_in_beacon = true
				beacon_fire_rate_bonus = maxf(beacon_fire_rate_bonus, float(tw.stats.get("aura_fire_rate", 0.22)))
				beacon_ammo_save_chance = maxf(beacon_ammo_save_chance, float(tw.stats.get("ammo_save_chance", 0.0)))
				beacon_oc_per_sec = maxf(beacon_oc_per_sec, float(tw.stats.get("oc_per_sec", 0.0)))
				heal_hps = maxf(heal_hps, float(tw.stats.get("aura_heal_hps", 9.0)))
				bounty_b = maxf(bounty_b, float(tw.stats.get("aura_bounty_bonus", 0.20)))

		if economy != null:
			economy.td_bounty_bonus = bounty_b
		if player_in_beacon:
			if player.hp < player.max_hp:
				player.hp = minf(player.max_hp, player.hp + heal_hps * delta)
			if economy != null and economy.armor < economy.max_armor:
				economy.armor = minf(economy.max_armor, economy.armor + 4.5 * delta)
			if beacon_oc_per_sec > 0.0:
				player.stride_oc_requested.emit(beacon_oc_per_sec * delta)
			_beacon_ammo_tick -= delta
			if _beacon_ammo_tick <= 0.0 and economy != null:
				_beacon_ammo_tick = 3.2
				for wid in economy.owned_weapons.keys():
					var we: Dictionary = economy.owned_weapons[wid]
					var weff := economy.get_effective_stats(wid)
					if String(weff.get("fire_mode", "")) != "melee_slash":
						we["reserve"] = mini(int(weff["max_reserve"]), int(we["reserve"]) + maxi(1, int(ceil(float(weff["max_reserve"]) * 0.08))))
