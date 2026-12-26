class_name GameStateData
extends Node

const SAVE_VERSION: int = 5
const SAVE_PATH: String = "user://project_vigil_save.json"
const TIME_LABELS: Array[String] = ["白天", "黄昏", "夜晚"]
const INITIAL_CREDITS: int = 800
const BP_TRAINING_GAINS: Dictionary = {
	"hp": 3,
	"mp": 3,
	"atk": 1,
	"def": 1,
	"spd": 1,
	"skl": 1,
}

var day: int = 1
var time_slot: int = 0
var credits: int = INITIAL_CREDITS
var bp: int = 150
var selected_hub_unit_idx: int = 0
var shop_initial_tab: int = 0
var shop_filter_job_key: String = ""
var character_initial_tab: int = 0

# Phase 6 Calendar / Morale / Timed Bounties / Level-Up Queue
var morale: int = CalendarCatalog.Morale.NORMAL
var consecutive_work_slots: int = 0
var weather_id: String = "sunny"
var sunday_picnic_used_day: int = -1
var daily_shop_deals: Array[String] = []
var active_bounties: Array[Dictionary] = []
var bounty_serial: int = 1
var pending_level_up_records: Array[Dictionary] = []

var roster: Array[UnitData] = []
var consumables: Dictionary = {}
var equipment_inventory: Array[String] = []
var completed_dungeon_ids: Array[String] = []
var discovered_event_choices: Array[String] = []
var active_dungeon: Dictionary = {}

# Kept for backward-compatibility with legacy helpers/tests
var unlocked_mastery_ids: Array[String] = []
var completed_mission_ids: Array[String] = []
var current_mission_id: String = "mission_01"

var last_notice: String = "晴空万里！可以先去【活动室】看看同伴档案、去【职业沙龙】挑选心仪职业，再去街区探索！"

# Runtime RAM cache for instant scene transitions & zero-stutter 3D battle loading
var _scene_cache: Dictionary = {}
var _tile_mesh_cache: Dictionary = {}
var _prewarmed: bool = false
var _prewarm_scene_queue: Array[String] = []
var _prewarm_tex_queue: Array[String] = []

const PREWARM_SCENE_PATHS: Array[String] = [
	"res://scenes/hub.tscn",
	"res://scenes/character_page.tscn",
	"res://scenes/class_hall.tscn",
	"res://scenes/armory_shop.tscn",
	"res://scenes/dungeon.tscn",
	"res://scenes/battle.tscn",
	"res://assets/generated/tile_floor.glb",
	"res://assets/generated/tile_cover.glb",
	"res://assets/generated/tile_wall.glb",
	"res://assets/generated/unit_vanguard.glb",
	"res://assets/generated/unit_striker.glb",
	"res://assets/generated/unit_sniper.glb",
	"res://assets/generated/unit_enemy.glb",
]


func _ready() -> void:
	if DisplayServer.get_name() != "headless":
		_setup_initial_window()
	if not load_from_disk():
		reset_to_defaults(false)
	if DisplayServer.get_name() != "headless":
		call_deferred("_start_background_prewarm")
	else:
		set_process(false)


func _setup_initial_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	for arg in OS.get_cmdline_args():
		if arg == "--resolution" or arg.begins_with("--resolution="):
			return
	var win: Window = get_window()
	if win == null:
		return
	var screen_idx: int = DisplayServer.window_get_current_screen()
	var usable: Rect2i = DisplayServer.screen_get_usable_rect(screen_idx)
	if usable.size.x > 640 and usable.size.y > 400:
		var target_w: int = int(round(float(usable.size.x) * 0.88))
		var target_h: int = int(round(float(usable.size.y) * 0.88))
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
	var mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		_setup_initial_window()
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _start_background_prewarm() -> void:
	if _prewarmed:
		return
	_prewarmed = true
	for sp in PREWARM_SCENE_PATHS:
		if not _scene_cache.has(sp) and ResourceLoader.exists(sp):
			ResourceLoader.load_threaded_request(sp)
			_prewarm_scene_queue.append(sp)
	for tp in UITheme.PREWARM_TEXTURE_PATHS:
		if ResourceLoader.exists(tp):
			ResourceLoader.load_threaded_request(tp)
			_prewarm_tex_queue.append(tp)
	set_process(true)


func _process(_delta: float) -> void:
	# Collect completed background loads without stalling the main thread
	var i: int = _prewarm_scene_queue.size() - 1
	while i >= 0:
		var sp: String = _prewarm_scene_queue[i]
		var st: int = ResourceLoader.load_threaded_get_status(sp)
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			var ps: PackedScene = ResourceLoader.load_threaded_get(sp) as PackedScene
			if ps != null:
				_scene_cache[sp] = ps
				if sp.ends_with(".glb") and sp.contains("tile_"):
					get_cached_tile_meshes(sp)
			_prewarm_scene_queue.remove_at(i)
		elif st == ResourceLoader.THREAD_LOAD_FAILED or st == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_prewarm_scene_queue.remove_at(i)
		i -= 1

	var j: int = _prewarm_tex_queue.size() - 1
	while j >= 0:
		var tp: String = _prewarm_tex_queue[j]
		var st: int = ResourceLoader.load_threaded_get_status(tp)
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			var tex: Texture2D = ResourceLoader.load_threaded_get(tp) as Texture2D
			if tex != null:
				UITheme.cache_texture(tp, tex)
			_prewarm_tex_queue.remove_at(j)
		elif st == ResourceLoader.THREAD_LOAD_FAILED or st == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_prewarm_tex_queue.remove_at(j)
		j -= 1

	if _prewarm_scene_queue.is_empty() and _prewarm_tex_queue.is_empty():
		set_process(false)


func get_cached_scene(path: String) -> PackedScene:
	if _scene_cache.has(path):
		return _scene_cache[path] as PackedScene
	var status: int = ResourceLoader.load_threaded_get_status(path)
	var ps: PackedScene = null
	if status == ResourceLoader.THREAD_LOAD_LOADED or status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		ps = ResourceLoader.load_threaded_get(path) as PackedScene
	elif ResourceLoader.exists(path):
		ps = load(path) as PackedScene
	if ps != null:
		_scene_cache[path] = ps
	return ps


func get_cached_tile_meshes(glb_path: String) -> Array[Dictionary]:
	# Extracts Mesh + Material + Transform once per tile GLB so building a 10x8 board takes <2ms!
	if _tile_mesh_cache.has(glb_path):
		return _tile_mesh_cache[glb_path]
	var out: Array[Dictionary] = []
	var ps: PackedScene = get_cached_scene(glb_path)
	if ps != null:
		var root_node: Node = ps.instantiate()
		_collect_mesh_specs(root_node, Transform3D.IDENTITY, out)
		root_node.free()
	_tile_mesh_cache[glb_path] = out
	return out


func _collect_mesh_specs(node: Node, parent_xform: Transform3D, out: Array[Dictionary]) -> void:
	var cur_xform: Transform3D = parent_xform
	if node is Node3D:
		cur_xform = parent_xform * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			out.append({
				"mesh": mi.mesh,
				"material": mi.material_override,
				"transform": cur_xform,
			})
	for child in node.get_children():
		_collect_mesh_specs(child, cur_xform, out)


func change_scene_fast(path: String) -> void:
	var ps: PackedScene = get_cached_scene(path)
	if ps != null:
		get_tree().change_scene_to_packed(ps)
	else:
		get_tree().change_scene_to_file(path)


func _init() -> void:
	reset_to_defaults(false)


func get_weekday_info() -> Dictionary:
	return CalendarCatalog.get_weekday_info(day)


func get_time_slot_info() -> Dictionary:
	return CalendarCatalog.get_time_slot_info(time_slot)


func get_weather_info() -> Dictionary:
	return CalendarCatalog.get_weather_info(weather_id)


func get_morale_info() -> Dictionary:
	return CalendarCatalog.get_morale_info(morale)


func get_time_string() -> String:
	var wd: Dictionary = get_weekday_info()
	var ts: Dictionary = get_time_slot_info()
	return "第 %d 天 (%s) · %s %s" % [day, str(wd["short"]), str(ts["icon"]), str(ts["name"])]


func get_dp_discount_pct() -> int:
	return int(get_weekday_info().get("dp_discount_pct", 0))


func get_effective_dp_cost(base_cost: int) -> int:
	if base_cost <= 0:
		return 0
	var disc: int = get_dp_discount_pct()
	if disc <= 0:
		return base_cost
	return maxi(1, int(round(float(base_cost) * (1.0 - float(disc) / 100.0))))


func is_evening_deal(item_id: String) -> bool:
	return bool(get_time_slot_info().get("evening_deals", false)) and daily_shop_deals.has(item_id)


func get_effective_item_price(item_id: String) -> int:
	var it: ItemData = ItemCatalog.get_item(item_id)
	if it == null or it.price <= 0:
		return 0
	var best_disc: int = 0
	if it.item_type == ItemData.ItemType.CONSUMABLE:
		best_disc = maxi(best_disc, int(get_weekday_info().get("consumable_discount_pct", 0)))
	if is_evening_deal(item_id):
		best_disc = maxi(best_disc, 15)
	if best_disc <= 0:
		return it.price
	return maxi(10, int(round(float(it.price) * (1.0 - float(best_disc) / 100.0))))


func get_battle_calendar_modifiers() -> Dictionary:
	var wi: Dictionary = get_weather_info()
	var mi: Dictionary = get_morale_info()
	var tags: Array[String] = []
	tags.append("%s %s" % [str(wi["icon"]), str(wi["name"])])
	if morale == CalendarCatalog.Morale.HIGH:
		tags.append("★ 干劲十足(盾+4 命中+8%)")
	elif morale == CalendarCatalog.Morale.TIRED:
		tags.append("◔ 略有疲惫(初始MP-2)")
	return {
		"hit_bonus": int(wi.get("hit_bonus", 0)) + int(mi.get("hit_bonus", 0)),
		"avo_bonus": int(wi.get("avo_bonus", 0)),
		"crit_bonus": int(wi.get("crit_bonus", 0)),
		"mp_regen": int(wi.get("mp_regen", 0)),
		"start_shield": int(mi.get("start_shield", 0)),
		"start_mp_delta": int(mi.get("start_mp_delta", 0)),
		"tags": tags,
	}


func advance_time(strenuous: bool = false) -> void:
	var hit_burnout: bool = false
	if strenuous:
		consecutive_work_slots += 1
		if consecutive_work_slots >= 3:
			morale = CalendarCatalog.Morale.TIRED
			hit_burnout = true
	time_slot += 1
	if time_slot >= TIME_LABELS.size():
		time_slot = 0
		day += 1
		_on_new_day_started(not hit_burnout)


func rest_until_next_day() -> void:
	day += 1
	time_slot = 0
	_on_new_day_started(true)
	last_notice = "美美地睡了一觉，迎来第 %d 天（%s · %s）！全队疲劳已消除。" % [
		day, str(get_weekday_info()["short"]), str(get_weekday_info()["title"])
	]
	save_to_disk()


func _on_new_day_started(recover_fatigue: bool = true) -> void:
	consecutive_work_slots = 0
	if recover_fatigue and morale == CalendarCatalog.Morale.TIRED:
		morale = CalendarCatalog.Morale.NORMAL
	weather_id = CalendarCatalog.pick_weather_for_day(day)
	daily_shop_deals = CalendarCatalog.pick_daily_evening_deals(day)
	_refresh_bounties_for_day()


func _refresh_bounties_for_day() -> void:
	var kept: Array[Dictionary] = []
	var used_tids: Dictionary = {}
	for b in active_bounties:
		if bool(b.get("claimed", false)):
			continue
		if int(b.get("deadline_day", day)) < day:
			continue
		kept.append(b)
		used_tids[str(b.get("template_id", ""))] = true

	var templates: Array[Dictionary] = CalendarCatalog.BOUNTY_TEMPLATES
	var start_idx: int = (day * 2 + bounty_serial) % templates.size()
	var tries: int = 0
	while kept.size() < 3 and tries < templates.size():
		var tpl: Dictionary = templates[(start_idx + tries) % templates.size()]
		tries += 1
		var tid: String = str(tpl["template_id"])
		if used_tids.has(tid):
			continue
		used_tids[tid] = true
		kept.append(CalendarCatalog.make_bounty_instance(tpl, day, bounty_serial))
		bounty_serial += 1
	active_bounties = kept


func increment_bounty_progress(kind: String, delta: int = 1) -> void:
	if delta <= 0:
		return
	for b in active_bounties:
		if bool(b.get("claimed", false)):
			continue
		if str(b.get("kind", "")) == kind:
			var tgt: int = int(b.get("target", 1))
			b["progress"] = mini(tgt, int(b.get("progress", 0)) + delta)


func get_claimable_bounty_count() -> int:
	var cnt: int = 0
	for b in active_bounties:
		if not bool(b.get("claimed", false)) and int(b.get("progress", 0)) >= int(b.get("target", 1)):
			cnt += 1
	return cnt


func claim_bounty(uid: String) -> Dictionary:
	for b in active_bounties:
		if str(b.get("uid", "")) != uid:
			continue
		if bool(b.get("claimed", false)):
			return {}
		if int(b.get("progress", 0)) < int(b.get("target", 1)):
			return {}
		b["claimed"] = true
		var rc: int = int(b.get("reward_credits", 0))
		var rbp: int = int(b.get("reward_bp", 0))
		var rdp: int = int(b.get("reward_dp", 0))
		var riid: String = str(b.get("reward_item_id", ""))
		credits += rc
		if rbp > 0:
			grant_bp_to_all(rbp)
		if rdp > 0:
			for u in roster:
				u.dp += rdp
		var item_name: String = ""
		if riid != "":
			var it: ItemData = ItemCatalog.get_item(riid)
			if it != null:
				item_name = it.display_name
				if it.item_type == ItemData.ItemType.CONSUMABLE:
					add_consumable(riid, 1)
				else:
					equipment_inventory.append(riid)
		var it_str: String = " + 【%s】" % item_name if item_name != "" else ""
		last_notice = "✦ 委托【%s】结项领奖：+%d 经费, 全员各 +%d BP / +%d DP%s！" % [
			str(b.get("title", "")), rc, rbp, rdp, it_str
		]
		_refresh_bounties_for_day()
		save_to_disk()
		return {
			"title": str(b.get("title", "")),
			"credits": rc,
			"bp": rbp,
			"dp": rdp,
			"item_name": item_name,
		}
	return {}


func can_do_sunday_picnic() -> bool:
	return bool(get_weekday_info().get("free_picnic", false)) and sunday_picnic_used_day != day


func do_sunday_picnic() -> Dictionary:
	if not can_do_sunday_picnic():
		return {}
	sunday_picnic_used_day = day
	morale = CalendarCatalog.Morale.HIGH
	consecutive_work_slots = 0
	for u in roster:
		u.dp += 20
	add_consumable("party_ration", 1)
	increment_bounty_progress("tea_party", 1)
	last_notice = "🌸 周日晴空野餐大成功！全队士气升至【干劲十足】，全员 +20 DP 并获赠【商店街豪华便当盒】！"
	save_to_disk()
	return {"dp_gained": 20, "item_name": "商店街豪华便当盒"}


func host_club_tea_party(focus_unit: UnitData = null) -> Dictionary:
	var ts_bonus_pct: int = int(get_time_slot_info().get("tea_dp_pct", 0))
	var dp_gain: int = int(round(30.0 * (1.0 + float(ts_bonus_pct) / 100.0)))
	var exp_gain: int = 20
	var jexp_gain: int = 25
	morale = CalendarCatalog.Morale.HIGH
	consecutive_work_slots = 0
	for u in roster:
		u.dp += dp_gain
	if focus_unit != null:
		focus_unit.dp += 10
	var prog: Dictionary = _grant_party_rewards(exp_gain, jexp_gain, "社团茶话会")
	increment_bounty_progress("tea_party", 1)
	advance_time(false)
	var focus_str: String = "（主讲 %s 额外 +10 DP）" % focus_unit.unit_name if focus_unit != null else ""
	last_notice = "🍰 社团茶话会圆满结束！小队士气升至【干劲十足】，全员 +%d DP / +%d EXP / +%d 职业EXP%s" % [
		dp_gain, exp_gain, jexp_gain, focus_str
	]
	save_to_disk()
	return {
		"dp_gained": dp_gain,
		"exp_gained": exp_gain,
		"job_exp_gained": jexp_gain,
		"level_ups": prog["level_ups"],
		"level_up_records": prog["level_up_records"],
	}


func has_pending_level_ups() -> bool:
	return not pending_level_up_records.is_empty()


func pop_pending_level_up_records() -> Array[Dictionary]:
	var out: Array[Dictionary] = pending_level_up_records.duplicate(true)
	pending_level_up_records.clear()
	return out


func _build_unit_level_up_record(u: UnitData, exp_res: Dictionary, jexp_res: Dictionary, source_label: String) -> Dictionary:
	var lv_g: int = int(exp_res.get("levels_gained", 0))
	var jlv_g: int = int(jexp_res.get("jlevels_gained", 0))
	if lv_g <= 0 and jlv_g <= 0:
		return {}
	var s_before: Dictionary = exp_res.get("stat_before", u.get_eff_stats_snapshot())
	var s_after: Dictionary = u.get_eff_stats_snapshot()
	var total_deltas: Dictionary = {}
	var total_delta_points: int = 0
	var stats_increased_cnt: int = 0
	for sk in JobCatalog.STAT_KEYS:
		var d: int = int(s_after.get(sk, 0)) - int(s_before.get(sk, 0))
		total_deltas[sk] = d
		if d > 0:
			stats_increased_cnt += 1
			total_delta_points += d
	var jd: JobData = JobCatalog.get_job(u.job_key)
	return {
		"source": source_label,
		"unit_id": u.id,
		"unit_name": u.unit_name,
		"portrait_path": u.portrait_path,
		"job_key": u.job_key,
		"job_name": jd.display_name if jd != null else u.job_name,
		"job_icon": jd.icon_path if jd != null else "",
		"job_tier": jd.tier if jd != null else 1,
		"old_level": int(exp_res.get("old_level", u.level)),
		"new_level": int(exp_res.get("new_level", u.level)),
		"levels_gained": lv_g,
		"old_jlv": int(jexp_res.get("old_jlv", u.get_job_level(u.job_key))),
		"new_jlv": int(jexp_res.get("new_jlv", u.get_job_level(u.job_key))),
		"jlevels_gained": jlv_g,
		"stat_before": s_before,
		"stat_after": s_after,
		"stat_deltas": total_deltas,
		"stats_increased_cnt": stats_increased_cnt,
		"total_delta_points": total_delta_points,
		"dp_gained": int(exp_res.get("dp_gained", 0)) + int(jexp_res.get("dp_gained", 0)),
		"unlocked_skills": jexp_res.get("unlocked_skills", []),
		"unlocked_masteries": jexp_res.get("unlocked_masteries", []),
		"unlocked_promotions": jexp_res.get("unlocked_promotions", []),
		"jlv5_triggered": bool(jexp_res.get("jlv5_triggered", false)),
		"master_seal_triggered": bool(jexp_res.get("master_seal_triggered", false)),
	}


func _build_default_unit(
	p_id: String,
	p_name: String,
	p_job_key: String,
	p_portrait: String,
	hp: int,
	mp: int,
	atk: int,
	def: int,
	spd: int,
	skl: int,
	vkey: String,
	init_skills: Array[String],
	init_masteries: Array[String],
	weapon_id: String,
	armor_id: String
) -> UnitData:
	var jd: JobData = JobCatalog.get_job(p_job_key)
	var prof: Dictionary = JobCatalog.get_character_profile(p_id)
	var u := UnitData.new()
	u.id = p_id
	u.unit_name = p_name
	u.gender = int(prof.get("gender", ItemData.GenderReq.MALE))
	u.job_key = p_job_key
	u.job_name = jd.display_name if jd != null else p_job_key
	u.portrait_path = p_portrait
	u.level = 1
	u.exp = 0
	u.team = UnitData.Team.TEAM_ALLY
	u.max_hp = hp
	u.max_mp = mp
	u.atk = atk
	u.def = def
	u.spd = spd
	u.skl = skl
	u.move_range = jd.move_range if jd != null else 4
	u.min_attack_range = jd.min_attack_range if jd != null else 1
	u.max_attack_range = jd.max_attack_range if jd != null else 1
	u.visual_key = vkey

	u.dp = 45
	u.bp = 50
	u.visited_jobs = [p_job_key]
	u.jlv5_milestones = []
	u.mastered_jobs = []
	u.job_levels = {p_job_key: 1}
	u.job_exps = {p_job_key: 0}
	u.max_skill_slots = 3
	u.max_mastery_slots = 3
	u.learned_skill_ids = init_skills.duplicate()
	u.equipped_skill_ids = init_skills.duplicate()
	u.learned_mastery_ids = init_masteries.duplicate()

	var ms: Array[MasteryData] = []
	for mid in init_masteries:
		var m: MasteryData = MasteryCatalog.get_mastery(mid)
		if m != null:
			ms.append(m)
	u.masteries = ms

	u.weapon_id = weapon_id
	u.armor_id = armor_id
	u.accessory_id = ""
	u.bp_upgrades_count = 0
	u.bp_stat_levels = {"hp": 0, "mp": 0, "atk": 0, "def": 0, "spd": 0, "skl": 0}
	u.growth_accum = {"hp": 0, "mp": 0, "atk": 0, "def": 0, "spd": 0, "skl": 0}
	return u


func reset_to_defaults(delete_save: bool = false) -> void:
	day = 1
	time_slot = 0
	credits = INITIAL_CREDITS
	bp = 150
	selected_hub_unit_idx = 0
	morale = CalendarCatalog.Morale.NORMAL
	consecutive_work_slots = 0
	weather_id = CalendarCatalog.pick_weather_for_day(1)
	sunday_picnic_used_day = -1
	daily_shop_deals = CalendarCatalog.pick_daily_evening_deals(1)
	active_bounties = []
	bounty_serial = 1
	pending_level_up_records = []
	_refresh_bounties_for_day()
	consumables = {
		"energy_drink": 3,
		"espresso_shot": 2,
		"aed_patch": 1,
	}
	equipment_inventory = []
	completed_dungeon_ids = []
	discovered_event_choices = []
	active_dungeon = {}
	unlocked_mastery_ids = ["iron_guard", "momentum", "ambush_strike", "deadeye"]
	completed_mission_ids = []
	current_mission_id = "mission_01"
	last_notice = "晴空万里（周一·补给特惠日）！可查看【日程委托】、逛【职业沙龙】规划 30 职业进阶分叉，再去街区探索！"

	roster = [
		_build_default_unit(
			"kyle_vanguard", "凯尔", "riot_guard", "res://assets/art/portrait_kyle.jpg",
			22, 12, 8, 4, 6, 7, "unit_vanguard",
			["shield_bash"], ["iron_guard"], "baton_std", "kevlar_vest"
		),
		_build_default_unit(
			"linche_striker", "林澈", "street_blade", "res://assets/art/portrait_linche.jpg",
			20, 12, 8, 4, 9, 9, "unit_striker",
			["twin_slash"], ["momentum", "ambush_strike"], "sb_practice_shinai", ""
		),
		_build_default_unit(
			"suwan_sniper", "苏晚", "tactical_sniper", "res://assets/art/portrait_suwan.jpg",
			18, 12, 8, 3, 8, 9, "unit_sniper",
			["piercing_shot"], ["deadeye"], "tactical_carbine", ""
		),
	]

	if delete_save and FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)


# ==============================================================================
# Jobs, DP Learning, Cross-Job Skill/Mastery Equip & Slot Expansion
# ==============================================================================

func find_best_compatible_weapon_in_inventory(job_key: String) -> String:
	var target_fam: String = JobCatalog.get_weapon_family_for_job(job_key)
	var best_id: String = ""
	var best_score: int = -1
	for eq_id in equipment_inventory:
		var it: ItemData = ItemCatalog.get_item(eq_id)
		if it == null or it.item_type != ItemData.ItemType.WEAPON:
			continue
		if JobCatalog.get_weapon_family_for_job(it.required_job_key) != target_fam:
			continue
		var score: int = it.gear_tier * 100000 + it.rarity * 10000 + it.get_power_score() * 10 + it.price
		if score > best_score:
			best_score = score
			best_id = eq_id
	return best_id


func get_weapon_after_job_switch(unit: UnitData, target_job_key: String) -> Dictionary:
	if unit == null:
		return {"weapon_id": "", "source": "none", "returned_weapon_id": ""}
	var jd: JobData = JobCatalog.get_job(target_job_key)
	if jd == null:
		return {"weapon_id": unit.weapon_id, "source": "keep", "returned_weapon_id": ""}

	var target_fam: String = JobCatalog.get_weapon_family_for_job(target_job_key)
	var returned_id: String = ""
	if unit.weapon_id != "":
		var cur_w: ItemData = ItemCatalog.get_item(unit.weapon_id)
		if cur_w != null and JobCatalog.get_weapon_family_for_job(cur_w.required_job_key) == target_fam:
			return {"weapon_id": unit.weapon_id, "source": "keep", "returned_weapon_id": ""}
		returned_id = unit.weapon_id

	var inv_w_id: String = find_best_compatible_weapon_in_inventory(target_job_key)
	if inv_w_id != "":
		return {"weapon_id": inv_w_id, "source": "inventory", "returned_weapon_id": returned_id}

	var starter_id: String = ItemCatalog.get_basic_weapon_id(target_job_key)
	return {"weapon_id": starter_id, "source": "starter", "returned_weapon_id": returned_id}


func switch_unit_job(unit: UnitData, new_job_key: String) -> bool:
	if unit == null or not JobCatalog.can_unit_use_job(unit.id, new_job_key):
		return false
	if unit.job_key == new_job_key:
		return false
	var jd: JobData = JobCatalog.get_job(new_job_key)
	if jd == null:
		return false

	# Tier-2 Promoted Subclass gate check (Parent JLv.5 + Unit Lv.3 + one-time certification DP)
	var first_promotion: bool = false
	var promo_dp_paid: int = 0
	if jd.is_promoted() and not unit.visited_jobs.has(new_job_key):
		var pcheck: Dictionary = JobCatalog.get_promotion_check(unit, new_job_key, get_dp_discount_pct())
		if not bool(pcheck.get("ok", false)):
			return false
		promo_dp_paid = int(pcheck.get("dp_cost", 0))
		unit.dp -= promo_dp_paid
		first_promotion = true

	var plan: Dictionary = get_weapon_after_job_switch(unit, new_job_key)
	var returned_id: String = str(plan.get("returned_weapon_id", ""))
	var next_weapon_id: String = str(plan.get("weapon_id", ""))
	var weapon_source: String = str(plan.get("source", "keep"))

	# Return incompatible weapon cleanly to inventory
	if returned_id != "":
		equipment_inventory.append(returned_id)
		unit.weapon_id = ""

	# Ensure the character is never left empty-handed after job change:
	# prefer an existing compatible weapon from inventory; otherwise issue this family's basic weapon.
	if weapon_source == "inventory" and next_weapon_id != "":
		var inv_idx: int = equipment_inventory.find(next_weapon_id)
		if inv_idx != -1:
			equipment_inventory.remove_at(inv_idx)
			unit.weapon_id = next_weapon_id
	elif weapon_source == "starter" and next_weapon_id != "":
		unit.weapon_id = next_weapon_id

	unit.job_key = jd.id
	unit.job_name = jd.display_name
	unit.move_range = jd.move_range
	unit.min_attack_range = jd.min_attack_range
	unit.max_attack_range = jd.max_attack_range
	if not unit.visited_jobs.has(jd.id):
		unit.visited_jobs.append(jd.id)
	if not unit.job_levels.has(jd.id):
		unit.job_levels[jd.id] = 1
	if not unit.job_exps.has(jd.id):
		unit.job_exps[jd.id] = 0

	if first_promotion:
		increment_bounty_progress("promote_job", 1)

	var eq_w: ItemData = ItemCatalog.get_item(unit.weapon_id) if unit.weapon_id != "" else null
	var ret_w: ItemData = ItemCatalog.get_item(returned_id) if returned_id != "" else null
	if first_promotion:
		last_notice = "👑 恭喜！%s 消耗 %d DP 完成高阶晋升，转职为【%s】！（无缝继承母职业专属武器）" % [
			unit.unit_name, promo_dp_paid, jd.display_name
		]
	elif weapon_source == "starter" and eq_w != null:
		if ret_w != null:
			last_notice = "%s 转职为【%s】！原武器【%s】已退回仓库，并补发装备基础武器【%s】！" % [unit.unit_name, jd.display_name, ret_w.display_name, eq_w.display_name]
		else:
			last_notice = "%s 转职为【%s】！因无适配武器，已补发装备基础武器【%s】！" % [unit.unit_name, jd.display_name, eq_w.display_name]
	elif weapon_source == "inventory" and eq_w != null:
		if ret_w != null:
			last_notice = "%s 转职为【%s】！原武器【%s】已退回仓库，并自动换上仓库适配武器【%s】！" % [unit.unit_name, jd.display_name, ret_w.display_name, eq_w.display_name]
		else:
			last_notice = "%s 转职为【%s】！已自动换上仓库适配武器【%s】！" % [unit.unit_name, jd.display_name, eq_w.display_name]
	else:
		last_notice = "%s 转职为【%s】！（已研习过的技能可跨职业继承）" % [unit.unit_name, jd.display_name]
	save_to_disk()
	return true


func can_learn_skill(unit: UnitData, skill_id: String) -> bool:
	if unit == null or unit.learned_skill_ids.has(skill_id):
		return false
	var s: SkillData = SkillCatalog.get_skill(skill_id)
	if s == null or s.dp_cost <= 0:
		return false
	if not unit.visited_jobs.has(s.job_key):
		return false
	if unit.get_job_level(s.job_key) < s.unlock_job_lv:
		return false
	return unit.dp >= get_effective_dp_cost(s.dp_cost)


func learn_skill_with_dp(unit: UnitData, skill_id: String) -> bool:
	if not can_learn_skill(unit, skill_id):
		return false
	var s: SkillData = SkillCatalog.get_skill(skill_id)
	var cost: int = get_effective_dp_cost(s.dp_cost)
	unit.dp -= cost
	unit.learned_skill_ids.append(skill_id)
	if unit.equipped_skill_ids.size() < unit.max_skill_slots:
		unit.equipped_skill_ids.append(skill_id)
	last_notice = "%s 消耗 %d DP 学会主动技【%s】！" % [unit.unit_name, cost, s.display_name]
	save_to_disk()
	return true


func equip_skill(unit: UnitData, skill_id: String) -> bool:
	if unit == null or not unit.learned_skill_ids.has(skill_id):
		return false
	if unit.equipped_skill_ids.has(skill_id) or unit.equipped_skill_ids.size() >= unit.max_skill_slots:
		return false
	unit.equipped_skill_ids.append(skill_id)
	var s: SkillData = SkillCatalog.get_skill(skill_id)
	last_notice = "%s 装配了主动技【%s】" % [unit.unit_name, s.display_name if s != null else skill_id]
	save_to_disk()
	return true


func unequip_skill(unit: UnitData, skill_id: String) -> bool:
	if unit == null:
		return false
	var idx: int = unit.equipped_skill_ids.find(skill_id)
	if idx == -1:
		return false
	unit.equipped_skill_ids.remove_at(idx)
	var s: SkillData = SkillCatalog.get_skill(skill_id)
	last_notice = "%s 卸下了主动技【%s】" % [unit.unit_name, s.display_name if s != null else skill_id]
	save_to_disk()
	return true


func can_learn_mastery(unit: UnitData, mastery_id: String) -> bool:
	if unit == null or unit.learned_mastery_ids.has(mastery_id):
		return false
	var m: MasteryData = MasteryCatalog.get_mastery(mastery_id)
	if m == null or m.job_key == "" or m.dp_cost <= 0:
		return false
	if not unit.visited_jobs.has(m.job_key):
		return false
	if unit.get_job_level(m.job_key) < m.unlock_job_lv:
		return false
	return unit.dp >= get_effective_dp_cost(m.dp_cost)


func learn_mastery_with_dp(unit: UnitData, mastery_id: String) -> bool:
	if not can_learn_mastery(unit, mastery_id):
		return false
	var m: MasteryData = MasteryCatalog.get_mastery(mastery_id)
	var cost: int = get_effective_dp_cost(m.dp_cost)
	unit.dp -= cost
	unit.learned_mastery_ids.append(mastery_id)
	if unit.masteries.size() < unit.max_mastery_slots:
		unit.masteries.append(m)
	last_notice = "%s 消耗 %d DP 学会被动特质【%s】！" % [unit.unit_name, cost, m.display_name]
	save_to_disk()
	return true


func equip_mastery(unit: UnitData, mastery_id: String) -> bool:
	if unit == null:
		return false
	var can_use: bool = unit.learned_mastery_ids.has(mastery_id) or unlocked_mastery_ids.has(mastery_id)
	if not can_use:
		return false
	if unit.masteries.size() >= unit.max_mastery_slots:
		return false
	for existing in unit.masteries:
		if existing.id == mastery_id:
			return false
	var m: MasteryData = MasteryCatalog.get_mastery(mastery_id)
	if m == null:
		return false
	unit.masteries.append(m)
	last_notice = "%s 装配了特质【%s】" % [unit.unit_name, m.display_name]
	save_to_disk()
	return true


func unequip_mastery(unit: UnitData, mastery_id: String) -> bool:
	if unit == null:
		return false
	for i in range(unit.masteries.size()):
		if unit.masteries[i].id == mastery_id:
			var removed_name: String = unit.masteries[i].display_name
			unit.masteries.remove_at(i)
			last_notice = "%s 卸下了特质【%s】" % [unit.unit_name, removed_name]
			save_to_disk()
			return true
	return false


func expand_unit_slots(unit: UnitData, is_skill_slot: bool) -> bool:
	if unit == null:
		return false
	var cost: int = unit.get_slot_expand_dp_cost(is_skill_slot)
	if cost <= 0 or unit.dp < cost:
		return false
	unit.dp -= cost
	if is_skill_slot:
		unit.max_skill_slots += 1
		last_notice = "%s 消耗 %d DP 扩容【主动技能栏】至 %d 格！" % [unit.unit_name, cost, unit.max_skill_slots]
	else:
		unit.max_mastery_slots += 1
		last_notice = "%s 消耗 %d DP 扩容【被动特质栏】至 %d 格！" % [unit.unit_name, cost, unit.max_mastery_slots]
	save_to_disk()
	return true


# ==============================================================================
# BP Rogue Meta-Progression Dojo (Per-Character Wallet & Per-Character Inflation)
# ==============================================================================

func sync_total_bp() -> void:
	var sum_bp: int = 0
	for u in roster:
		sum_bp += u.bp
	bp = sum_bp


func grant_bp_to_all(amount: int) -> void:
	if amount <= 0:
		return
	for u in roster:
		u.bp += amount
	sync_total_bp()


func get_squad_avg_level() -> float:
	if roster.is_empty():
		return 1.0
	var total_lv: float = 0.0
	for u in roster:
		total_lv += float(u.level)
	return total_lv / float(roster.size())


func get_bp_training_cost(unit: UnitData, stat_type: String = "") -> int:
	if unit == null:
		return 999999
	# Strictly per-character inflation (and mild per-stat scaling), plus Tuesday -15% Dojo Day discount!
	var stat_lv: int = unit.get_bp_stat_level(stat_type) if stat_type != "" else 0
	var base_cost: int = 15 + unit.bp_upgrades_count * 3 + stat_lv * 3
	var disc: int = int(get_weekday_info().get("bp_discount_pct", 0))
	if disc > 0:
		return maxi(5, int(round(float(base_cost) * (1.0 - float(disc) / 100.0))))
	return base_cost


func get_bp_training_gain(stat_type: String) -> int:
	return int(BP_TRAINING_GAINS.get(stat_type, 0))


func train_unit_with_bp(unit: UnitData, stat_type: String) -> bool:
	if unit == null:
		return false
	var gain: int = get_bp_training_gain(stat_type)
	if gain <= 0:
		return false
	var cost: int = get_bp_training_cost(unit, stat_type)
	if unit.bp < cost:
		return false
	match stat_type:
		"hp":
			unit.bp -= cost
			unit.max_hp += gain
			last_notice = "%s 消耗 %d 个人BP 永久体魄强化：基础 HP +%d" % [unit.unit_name, cost, gain]
		"mp":
			unit.bp -= cost
			unit.max_mp += gain
			last_notice = "%s 消耗 %d 个人BP 永久灵能扩容：基础 MP +%d" % [unit.unit_name, cost, gain]
		"atk":
			unit.bp -= cost
			unit.atk += gain
			last_notice = "%s 消耗 %d 个人BP 永久火力强化：基础 ATK +%d" % [unit.unit_name, cost, gain]
		"def":
			unit.bp -= cost
			unit.def += gain
			last_notice = "%s 消耗 %d 个人BP 永久抗击强化：基础 DEF +%d" % [unit.unit_name, cost, gain]
		"spd":
			unit.bp -= cost
			unit.spd += gain
			last_notice = "%s 消耗 %d 个人BP 永久机动强化：基础 SPD +%d" % [unit.unit_name, cost, gain]
		"skl":
			unit.bp -= cost
			unit.skl += gain
			last_notice = "%s 消耗 %d 个人BP 永久技巧强化：基础 SKL +%d" % [unit.unit_name, cost, gain]
		_:
			return false
	unit.bp_upgrades_count += 1
	unit.bp_stat_levels[stat_type] = unit.get_bp_stat_level(stat_type) + 1
	increment_bounty_progress("spend_bp", 1)
	sync_total_bp()
	save_to_disk()
	return true


func drill_unit_with_credits(unit: UnitData) -> bool:
	if unit == null or credits < 60:
		return false
	credits -= 60
	var bonus_pct: int = int(get_time_slot_info().get("drill_exp_pct", 0))
	var e_gain: int = int(round(60.0 * (1.0 + float(bonus_pct) / 100.0)))
	var je_gain: int = int(round(50.0 * (1.0 + float(bonus_pct) / 100.0)))
	var old_dp: int = unit.dp
	var exp_res: Dictionary = unit.add_exp_detailed(e_gain)
	var jexp_res: Dictionary = unit.add_job_exp_detailed(je_gain)
	var rec: Dictionary = _build_unit_level_up_record(unit, exp_res, jexp_res, "道馆模拟切磋")
	if not rec.is_empty():
		pending_level_up_records.append(rec)
	increment_bounty_progress("do_drill", 1)
	advance_time(true)
	var dp_g: int = unit.dp - old_dp
	var lv_g: int = int(exp_res.get("levels_gained", 0))
	var jlv_g: int = int(jexp_res.get("jlevels_gained", 0))
	last_notice = "%s 模拟演练完成：+%d EXP (+%d级), +%d 职业EXP (+%d级), +%d DP" % [unit.unit_name, e_gain, lv_g, je_gain, jlv_g, dp_g]
	save_to_disk()
	return true


# ==============================================================================
# Credits Shop, Consumables & Non-Upgraded Equipment
# ==============================================================================

func get_consumable_count(item_id: String) -> int:
	return int(consumables.get(item_id, 0))


func add_consumable(item_id: String, qty: int = 1) -> void:
	if qty <= 0:
		return
	consumables[item_id] = get_consumable_count(item_id) + qty


func consume_item(item_id: String) -> bool:
	var cur: int = get_consumable_count(item_id)
	if cur <= 0:
		return false
	if cur == 1:
		consumables.erase(item_id)
	else:
		consumables[item_id] = cur - 1
	return true


func buy_item(item_id: String) -> bool:
	var it: ItemData = ItemCatalog.get_item(item_id)
	if it == null or it.price <= 0:
		return false
	var eff_price: int = get_effective_item_price(item_id)
	if credits < eff_price:
		return false
	credits -= eff_price
	if it.item_type == ItemData.ItemType.CONSUMABLE:
		add_consumable(item_id, 1)
		last_notice = "购买补剂【%s】(-%d 经费，现持有 %d)" % [it.display_name, eff_price, get_consumable_count(item_id)]
	else:
		equipment_inventory.append(item_id)
		last_notice = "购入装备【%s】(-%d 经费，已存入装备库)" % [it.display_name, eff_price]
	save_to_disk()
	return true


func buy_and_equip_item(item_id: String, unit: UnitData) -> bool:
	var it: ItemData = ItemCatalog.get_item(item_id)
	if it == null or it.item_type == ItemData.ItemType.CONSUMABLE or it.price <= 0:
		return false
	var eff_price: int = get_effective_item_price(item_id)
	if credits < eff_price:
		return false
	if not can_unit_equip_item(unit, item_id):
		return false
	credits -= eff_price
	var old_id: String = ""
	match it.item_type:
		ItemData.ItemType.WEAPON:
			old_id = unit.weapon_id
			unit.weapon_id = item_id
		ItemData.ItemType.ARMOR:
			old_id = unit.armor_id
			unit.armor_id = item_id
		ItemData.ItemType.ACCESSORY:
			old_id = unit.accessory_id
			unit.accessory_id = item_id
	if old_id != "":
		equipment_inventory.append(old_id)
		var old_it: ItemData = ItemCatalog.get_item(old_id)
		last_notice = "%s 购入并立即装备【%s】(-%d 经费，原装备【%s】已退回储物柜)" % [unit.unit_name, it.display_name, eff_price, old_it.display_name if old_it != null else old_id]
	else:
		last_notice = "%s 购入并立即装备【%s】(-%d 经费)" % [unit.unit_name, it.display_name, eff_price]
	save_to_disk()
	return true


func sell_item(item_id: String) -> bool:
	var idx: int = equipment_inventory.find(item_id)
	if idx == -1:
		return false
	var it: ItemData = ItemCatalog.get_item(item_id)
	if it == null:
		return false
	var sell_p: int = it.get_sell_price()
	if sell_p <= 0:
		return false
	equipment_inventory.remove_at(idx)
	credits += sell_p
	last_notice = "出售闲置装备【%s】(+%d 经费)" % [it.display_name, sell_p]
	save_to_disk()
	return true


func can_unit_equip_item(unit: UnitData, item_id: String) -> bool:
	var it: ItemData = ItemCatalog.get_item(item_id)
	if it == null:
		return false
	var res: Dictionary = ItemCatalog.can_unit_equip(unit, it)
	return bool(res["ok"])


func get_equip_restriction_reason(unit: UnitData, item_id: String) -> String:
	var it: ItemData = ItemCatalog.get_item(item_id)
	if it == null:
		return "未知物品"
	var res: Dictionary = ItemCatalog.can_unit_equip(unit, it)
	return str(res["reason"])


func equip_item(unit: UnitData, item_id: String) -> bool:
	if not can_unit_equip_item(unit, item_id):
		return false
	var idx: int = equipment_inventory.find(item_id)
	if idx == -1:
		return false
	var it: ItemData = ItemCatalog.get_item(item_id)
	equipment_inventory.remove_at(idx)

	match it.item_type:
		ItemData.ItemType.WEAPON:
			if unit.weapon_id != "":
				equipment_inventory.append(unit.weapon_id)
			unit.weapon_id = item_id
		ItemData.ItemType.ARMOR:
			if unit.armor_id != "":
				equipment_inventory.append(unit.armor_id)
			unit.armor_id = item_id
		ItemData.ItemType.ACCESSORY:
			if unit.accessory_id != "":
				equipment_inventory.append(unit.accessory_id)
			unit.accessory_id = item_id

	last_notice = "%s 装备了【%s】" % [unit.unit_name, it.display_name]
	save_to_disk()
	return true


func unequip_item(unit: UnitData, item_type: int) -> bool:
	if unit == null:
		return false
	var removed_id: String = ""
	match item_type:
		ItemData.ItemType.WEAPON:
			removed_id = unit.weapon_id
			unit.weapon_id = ""
		ItemData.ItemType.ARMOR:
			removed_id = unit.armor_id
			unit.armor_id = ""
		ItemData.ItemType.ACCESSORY:
			removed_id = unit.accessory_id
			unit.accessory_id = ""
	if removed_id == "":
		return false
	equipment_inventory.append(removed_id)
	var it: ItemData = ItemCatalog.get_item(removed_id)
	last_notice = "%s 卸下了【%s】" % [unit.unit_name, it.display_name if it != null else removed_id]
	save_to_disk()
	return true


# ==============================================================================
# Part-Time Jobs (Credits + Char EXP + Job EXP + DP)
# ==============================================================================

func get_part_time_jobs() -> Array[Dictionary]:
	return [
		{
			"id": "convenience_store",
			"title": "24h 便利店收银轮班",
			"desc": "稳定赚取活动经费，顺便积攒日常经验与职业心得。",
			"credits": 100,
			"exp": 20,
			"job_exp": 20,
			"hp_bonus": 0,
		},
		{
			"id": "cargo_shift",
			"title": "商店街货仓理货兼职",
			"desc": "报酬丰厚的体力兼职，带队伙伴额外获得 +1 基础最大 HP。",
			"credits": 130,
			"exp": 15,
			"job_exp": 20,
			"hp_bonus": 1,
		},
		{
			"id": "intel_broker",
			"title": "图书馆资料整理志愿",
			"desc": "协助整理社区档案与活动企划，全员获得大量角色 EXP 与职业 EXP（含 DP）。",
			"credits": 85,
			"exp": 35,
			"job_exp": 35,
			"hp_bonus": 0,
		},
	]


func do_part_time_job(job_id: String, focus_unit: UnitData = null) -> Dictionary:
	var chosen: Dictionary = {}
	for j in get_part_time_jobs():
		if str(j["id"]) == job_id:
			chosen = j
			break
	if chosen.is_empty():
		return {}

	var c_bonus_pct: int = int(get_time_slot_info().get("part_time_credits_pct", 0)) + int(get_weekday_info().get("part_time_credits_pct", 0))
	var c_gain: int = int(round(float(chosen["credits"]) * (1.0 + float(c_bonus_pct) / 100.0)))
	var e_gain: int = int(chosen["exp"])
	var je_gain: int = int(chosen.get("job_exp", e_gain))
	var hp_gain: int = int(chosen["hp_bonus"])
	credits += c_gain

	if hp_gain > 0 and focus_unit != null:
		focus_unit.max_hp += hp_gain

	var prog: Dictionary = _grant_party_rewards(e_gain, je_gain, "兼职打工 · %s" % str(chosen["title"]))
	var level_ups: Array[String] = prog["level_ups"]
	increment_bounty_progress("do_part_time", 1)
	advance_time(true)

	var bonus_tag: String = " (含时段/周历 +%d%%)" % c_bonus_pct if c_bonus_pct > 0 else ""
	var lv_text: String = " | 升级: " + ", ".join(level_ups) if level_ups.size() > 0 else ""
	last_notice = "完成打工【%s】：+%d 经费%s，全员 +%d EXP / +%d 职业EXP%s" % [str(chosen["title"]), c_gain, bonus_tag, e_gain, je_gain, lv_text]
	save_to_disk()
	return {
		"credits_gained": c_gain,
		"exp_gained": e_gain,
		"job_exp_gained": je_gain,
		"level_ups": level_ups,
		"level_up_records": prog["level_up_records"],
	}


# ==============================================================================
# Dungeon Lifecycle, Carryover, Checkpoints & Battle Settlement
# ==============================================================================

func is_in_dungeon() -> bool:
	return not active_dungeon.is_empty() and str(active_dungeon.get("dungeon_id", "")) != ""


func _build_full_party_state() -> Array[Dictionary]:
	var arr: Array[Dictionary] = []
	for u in roster:
		arr.append({
			"id": u.id,
			"hp": u.get_eff_max_hp(),
			"mp": u.get_eff_max_mp(),
		})
	return arr


func start_dungeon(dungeon_id: String) -> bool:
	var party_st: Array[Dictionary] = _build_full_party_state()
	active_dungeon = DungeonCatalog.create_dungeon_run(dungeon_id, party_st)
	var def: Dictionary = DungeonCatalog.get_dungeon_def(dungeon_id)
	last_notice = "进入迷宫【%s】！" % str(def.get("title", dungeon_id))
	save_to_disk()
	return true


func heal_dungeon_party_full() -> void:
	if not is_in_dungeon():
		return
	active_dungeon["party_state"] = _build_full_party_state()
	save_to_disk()


func save_dungeon_checkpoint() -> void:
	if not is_in_dungeon():
		return
	var p_arr: Array = active_dungeon.get("player_pos", [1, 1])
	active_dungeon["checkpoint_pos"] = p_arr.duplicate()
	active_dungeon["checkpoint_snapshot"] = {
		"player_pos": p_arr.duplicate(),
		"revealed_tiles": active_dungeon.get("revealed_tiles", []).duplicate(),
		"cleared_encounters": active_dungeon.get("cleared_encounters", []).duplicate(),
		"opened_chests": active_dungeon.get("opened_chests", []).duplicate(),
		"used_springs": active_dungeon.get("used_springs", []).duplicate(),
		"resolved_events": active_dungeon.get("resolved_events", []).duplicate(),
		"used_terminals": active_dungeon.get("used_terminals", []).duplicate(),
		"next_battle_buffs": active_dungeon.get("next_battle_buffs", []).duplicate(true),
		"party_state": active_dungeon.get("party_state", []).duplicate(true),
	}
	save_to_disk()


func restore_dungeon_checkpoint() -> bool:
	if not is_in_dungeon():
		return false
	var snap: Dictionary = active_dungeon.get("checkpoint_snapshot", {})
	if not snap.is_empty():
		active_dungeon["player_pos"] = snap.get("player_pos", [1, 1]).duplicate()
		active_dungeon["revealed_tiles"] = snap.get("revealed_tiles", []).duplicate()
		active_dungeon["cleared_encounters"] = snap.get("cleared_encounters", []).duplicate()
		active_dungeon["opened_chests"] = snap.get("opened_chests", []).duplicate()
		active_dungeon["used_springs"] = snap.get("used_springs", []).duplicate()
		active_dungeon["resolved_events"] = snap.get("resolved_events", []).duplicate()
		active_dungeon["used_terminals"] = snap.get("used_terminals", []).duplicate()
		active_dungeon["next_battle_buffs"] = snap.get("next_battle_buffs", []).duplicate(true)
		active_dungeon["party_state"] = _build_full_party_state()
	else:
		var cp: Array = active_dungeon.get("checkpoint_pos", [1, 1])
		active_dungeon["player_pos"] = cp.duplicate()
		active_dungeon["party_state"] = _build_full_party_state()
	active_dungeon["pending_encounter_id"] = ""
	active_dungeon["pending_encounter_tile"] = ""
	active_dungeon["pending_is_boss"] = false
	save_to_disk()
	return true


func use_consumable_in_dungeon(item_id: String, target_unit_id: String) -> bool:
	if not is_in_dungeon():
		return false
	var it: ItemData = ItemCatalog.get_item(item_id)
	if it == null or it.item_type != ItemData.ItemType.CONSUMABLE:
		return false
	if not consume_item(item_id):
		return false

	var p_states: Array = active_dungeon.get("party_state", [])
	for ps in p_states:
		var uid: String = str(ps.get("id", ""))
		if not it.aoe_allies and uid != target_unit_id:
			continue
		var u: UnitData = _find_unit_by_id(uid)
		if u == null:
			continue
		var cur_hp: int = int(ps.get("hp", 0))
		var cur_mp: int = int(ps.get("mp", 0))
		if cur_hp <= 0 and not it.revive:
			continue
		if cur_hp <= 0 and it.revive:
			cur_hp = mini(u.get_eff_max_hp(), maxi(1, it.heal_hp))
		elif it.heal_hp > 0:
			cur_hp = mini(u.get_eff_max_hp(), cur_hp + it.heal_hp)
		if it.heal_mp > 0:
			cur_mp = mini(u.get_eff_max_mp(), cur_mp + it.heal_mp)
		ps["hp"] = cur_hp
		ps["mp"] = cur_mp

	active_dungeon["party_state"] = p_states
	last_notice = "在迷宫中使用了补剂【%s】" % it.display_name
	save_to_disk()
	return true


func has_discovered_event_choice(event_id: String, choice_id: String) -> bool:
	return discovered_event_choices.has(DungeonEventCatalog.choice_key(event_id, choice_id))


func mark_event_choice_discovered(event_id: String, choice_id: String) -> void:
	var ck: String = DungeonEventCatalog.choice_key(event_id, choice_id)
	if not discovered_event_choices.has(ck):
		discovered_event_choices.append(ck)


func use_dungeon_hot_spring(tile_key_str: String) -> Dictionary:
	if not is_in_dungeon():
		return {}
	var used: Array = active_dungeon.get("used_springs", [])
	if used.has(tile_key_str):
		return {}
	used.append(tile_key_str)
	active_dungeon["used_springs"] = used

	var p_states: Array = active_dungeon.get("party_state", [])
	var revived_names: Array[String] = []
	for ps in p_states:
		var u: UnitData = _find_unit_by_id(str(ps.get("id", "")))
		if u == null:
			continue
		var cur_hp: int = int(ps.get("hp", 0))
		if cur_hp <= 0:
			ps["hp"] = maxi(1, int(round(float(u.get_eff_max_hp()) * 0.5)))
			ps["mp"] = maxi(1, int(round(float(u.get_eff_max_mp()) * 0.5)))
			revived_names.append(u.unit_name)
		else:
			ps["hp"] = u.get_eff_max_hp()
			ps["mp"] = u.get_eff_max_mp()
	active_dungeon["party_state"] = p_states

	var buffs: Array = active_dungeon.get("next_battle_buffs", [])
	buffs.append({"label": "♨ 温泉暖身(防+2 盾+6)", "def_up": 2, "shield": 6, "turns": 3})
	active_dungeon["next_battle_buffs"] = buffs

	last_notice = "浸泡地下温泉！全队恢复满 HP/MP，并获得下场战斗【防+2 护盾+6】"
	save_to_disk()
	return {
		"revived": revived_names,
		"buff_label": "♨ 温泉暖身(防+2 盾+6)",
	}


func activate_dungeon_recon_terminal(tile_key_str: String) -> Dictionary:
	if not is_in_dungeon():
		return {}
	var used: Array = active_dungeon.get("used_terminals", [])
	if used.has(tile_key_str):
		return {}
	used.append(tile_key_str)
	active_dungeon["used_terminals"] = used

	var def: Dictionary = DungeonCatalog.get_dungeon_def(str(active_dungeon.get("dungeon_id", "")))
	active_dungeon["revealed_tiles"] = DungeonCatalog.get_all_tile_keys(def)

	var bp_gain: int = 25
	grant_bp_to_all(bp_gain)
	active_dungeon["earned_bp"] = int(active_dungeon.get("earned_bp", 0)) + bp_gain
	var prog: Dictionary = _grant_party_rewards(0, 20)
	last_notice = "骇入侦察终端！已点亮本层全部迷雾地图，全员各获 +%d BP 与 +20 职业EXP！" % bp_gain
	save_to_disk()
	return {
		"bp_gained": bp_gain,
		"job_exp_gained": 20,
		"level_ups": prog.get("level_ups", []),
	}


func _heal_dungeon_party_pct(hp_pct: int, mp_pct: int, revive_pct: int) -> void:
	var p_states: Array = active_dungeon.get("party_state", [])
	for ps in p_states:
		var u: UnitData = _find_unit_by_id(str(ps.get("id", "")))
		if u == null:
			continue
		var max_hp_v: int = u.get_eff_max_hp()
		var max_mp_v: int = u.get_eff_max_mp()
		var cur_hp: int = int(ps.get("hp", 0))
		var cur_mp: int = int(ps.get("mp", 0))
		if cur_hp <= 0:
			if revive_pct > 0:
				ps["hp"] = mini(max_hp_v, maxi(1, int(round(float(max_hp_v) * float(revive_pct) / 100.0))))
				ps["mp"] = mini(max_mp_v, cur_mp + int(round(float(max_mp_v) * float(mp_pct) / 100.0)))
			continue
		if hp_pct > 0:
			ps["hp"] = mini(max_hp_v, cur_hp + maxi(1, int(round(float(max_hp_v) * float(hp_pct) / 100.0))))
		if mp_pct > 0:
			ps["mp"] = mini(max_mp_v, cur_mp + maxi(1, int(round(float(max_mp_v) * float(mp_pct) / 100.0))))
	active_dungeon["party_state"] = p_states


func apply_dungeon_event_choice(tile_key_str: String, event_id: String, choice_id: String) -> Dictionary:
	if not is_in_dungeon():
		return {}
	var resolved: Array = active_dungeon.get("resolved_events", [])
	if resolved.has(tile_key_str):
		return {}
	var choice: Dictionary = DungeonEventCatalog.get_choice(event_id, choice_id)
	if choice.is_empty():
		return {}

	mark_event_choice_discovered(event_id, choice_id)
	resolved.append(tile_key_str)
	active_dungeon["resolved_events"] = resolved

	var effects: Dictionary = choice.get("effects", {})
	var details: Array[String] = []

	var c_gain: int = int(effects.get("credits", 0))
	if c_gain > 0:
		credits += c_gain
		active_dungeon["earned_credits"] = int(active_dungeon.get("earned_credits", 0)) + c_gain
		details.append("+%d 信用点" % c_gain)

	var bp_gain: int = int(effects.get("bp", 0))
	if bp_gain > 0:
		grant_bp_to_all(bp_gain)
		active_dungeon["earned_bp"] = int(active_dungeon.get("earned_bp", 0)) + bp_gain
		details.append("全员各 +%d BP" % bp_gain)

	var dp_gain: int = int(effects.get("dp", 0))
	if dp_gain > 0:
		for u in roster:
			u.dp += dp_gain
		details.append("全员 +%d DP" % dp_gain)

	var exp_g: int = int(effects.get("exp", 0))
	var jexp_g: int = int(effects.get("job_exp", 0))
	if exp_g > 0 or jexp_g > 0:
		_grant_party_rewards(exp_g, jexp_g)
		if exp_g > 0:
			details.append("全员 +%d EXP" % exp_g)
		if jexp_g > 0:
			details.append("全员 +%d 职业EXP" % jexp_g)

	var hp_pct: int = int(effects.get("heal_hp_pct", 0))
	var mp_pct: int = int(effects.get("heal_mp_pct", 0))
	var rev_pct: int = int(effects.get("revive_pct", 0))
	if hp_pct > 0 or mp_pct > 0 or rev_pct > 0:
		_heal_dungeon_party_pct(hp_pct, mp_pct, rev_pct)
		details.append("队伍状态恢复")

	var item_list: Array = effects.get("items", [])
	for iid in item_list:
		var item_id: String = str(iid)
		add_consumable(item_id, 1)
		var it: ItemData = ItemCatalog.get_item(item_id)
		if it != null:
			details.append("获得【%s】" % it.display_name)

	if bool(effects.get("random_rare_equip", false)):
		var rare_pool: Array[String] = [
			"carbon_katana", "heavy_tonfa", "longshot_rifle", "trauma_kit_pro",
			"emp_gauntlet", "breach_launcher", "brawler_pro_gloves", "fx_espresso_shaker",
			"stealth_jacket", "m_tailored_suit", "f_trench_dress", "sprint_boots",
		]
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		var picked_id: String = rare_pool[rng.randi_range(0, rare_pool.size() - 1)]
		equipment_inventory.append(picked_id)
		var eq: ItemData = ItemCatalog.get_item(picked_id)
		if eq != null:
			details.append("获得精良装备【%s】" % eq.display_name)

	var rev_rad: int = int(effects.get("reveal_radius", 0))
	if rev_rad > 0:
		var def: Dictionary = DungeonCatalog.get_dungeon_def(str(active_dungeon.get("dungeon_id", "")))
		var p_arr: Array = active_dungeon.get("player_pos", [1, 1])
		var center := Vector2i(int(p_arr[0]), int(p_arr[1]))
		var revealed: Array = active_dungeon.get("revealed_tiles", [])
		for tk in DungeonCatalog.get_revealed_around(def, center, rev_rad):
			if not revealed.has(tk):
				revealed.append(tk)
		active_dungeon["revealed_tiles"] = revealed
		details.append("周边视野扩大")

	var buff: Variant = effects.get("next_battle_buff", {})
	if typeof(buff) == TYPE_DICTIONARY and not buff.is_empty():
		var buffs: Array = active_dungeon.get("next_battle_buffs", [])
		buffs.append(buff)
		active_dungeon["next_battle_buffs"] = buffs
		details.append("下战增益【%s】" % str(buff.get("label", "强化")))

	var summary: String = str(choice.get("effect_summary", ", ".join(details)))
	last_notice = "奇遇抉择【%s】→ %s" % [str(choice.get("label", "")), summary]
	save_to_disk()
	return {
		"choice_label": str(choice.get("label", "")),
		"effect_summary": summary,
		"details": details,
	}


func buy_from_dungeon_merchant(tile_key_str: String, stock_index: int) -> bool:
	if not is_in_dungeon():
		return false
	var stocks: Dictionary = active_dungeon.get("merchant_stocks", {})
	if not stocks.has(tile_key_str):
		return false
	var list: Array = stocks[tile_key_str]
	if stock_index < 0 or stock_index >= list.size():
		return false
	var entry: Dictionary = list[stock_index]
	var item_id: String = str(entry.get("item_id", ""))
	var price: int = int(entry.get("price", 0))
	var it: ItemData = ItemCatalog.get_item(item_id)
	if it == null or price <= 0 or credits < price:
		return false
	if it.item_type != ItemData.ItemType.CONSUMABLE and bool(entry.get("bought", false)):
		return false

	credits -= price
	if it.item_type == ItemData.ItemType.CONSUMABLE:
		add_consumable(item_id, 1)
	else:
		equipment_inventory.append(item_id)
		entry["bought"] = true
		list[stock_index] = entry
		stocks[tile_key_str] = list
		active_dungeon["merchant_stocks"] = stocks

	last_notice = "向地下游商特价购入【%s】(-%d 信用点)" % [it.display_name, price]
	save_to_disk()
	return true


func consume_dungeon_next_battle_buffs() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not is_in_dungeon():
		return out
	for b in active_dungeon.get("next_battle_buffs", []):
		if typeof(b) == TYPE_DICTIONARY:
			out.append(b)
	active_dungeon["next_battle_buffs"] = []
	save_to_disk()
	return out


func _find_unit_by_id(uid: String) -> UnitData:
	for u in roster:
		if u.id == uid:
			return u
	return null


func exit_dungeon(advance_clock: bool = true) -> void:
	var earned_c: int = int(active_dungeon.get("earned_credits", 0))
	var earned_bp: int = int(active_dungeon.get("earned_bp", 0))
	var d_id: String = str(active_dungeon.get("dungeon_id", ""))
	active_dungeon = {}
	if advance_clock:
		advance_time(true)
	if d_id != "":
		last_notice = "已从迷宫返回城区！本次累计战利品：+%d 信用点, +%d BP" % [earned_c, earned_bp]
	save_to_disk()


func _grant_party_rewards(exp_gain: int, job_exp_gain: int, source_label: String = "实战成长") -> Dictionary:
	var level_ups: Array[String] = []
	var level_up_records: Array[Dictionary] = []
	var dp_gained: int = 0
	for u in roster:
		var old_dp: int = u.dp
		var old_lv: int = u.level
		var old_jlv: int = u.get_job_level(u.job_key)
		var exp_res: Dictionary = u.add_exp_detailed(exp_gain)
		var jexp_res: Dictionary = u.add_job_exp_detailed(job_exp_gain)
		dp_gained = u.dp - old_dp
		var g: int = int(exp_res.get("levels_gained", 0))
		var jg: int = int(jexp_res.get("jlevels_gained", 0))
		if g > 0:
			level_ups.append("%s Lv.%d→%d" % [u.unit_name, old_lv, u.level])
		if jg > 0:
			level_ups.append("%s(%s) JLv.%d→%d" % [u.unit_name, u.job_name, old_jlv, u.get_job_level(u.job_key)])
		if g > 0 or jg > 0:
			var rec: Dictionary = _build_unit_level_up_record(u, exp_res, jexp_res, source_label)
			if not rec.is_empty():
				level_up_records.append(rec)
				pending_level_up_records.append(rec)
	return {
		"level_ups": level_ups,
		"level_up_records": level_up_records,
		"dp_gained_sample": dp_gained,
	}


func _collect_party_economy_bonuses() -> Dictionary:
	var cred_pct: int = 0
	var bp_pct: int = 0
	for u in roster:
		for m in u.get_all_active_masteries():
			cred_pct += m.credits_bonus_pct
			bp_pct += m.bp_bonus_pct
		for syn in u.get_active_synergies():
			var eff: Dictionary = syn.get("effects", {})
			cred_pct += int(eff.get("credits_bonus_pct", 0))
			bp_pct += int(eff.get("bp_bonus_pct", 0))
	return {"credits_pct": cred_pct, "bp_pct": bp_pct}


func record_dungeon_battle_victory(battle_units: Array[UnitState], encounter: Dictionary) -> Dictionary:
	var wd: Dictionary = get_weekday_info()
	var ts: Dictionary = get_time_slot_info()
	var wi: Dictionary = get_weather_info()
	var mi: Dictionary = get_morale_info()
	var econ_b: Dictionary = _collect_party_economy_bonuses()

	var cred_pct: int = int(wd.get("battle_credits_pct", 0)) + int(wi.get("credits_pct", 0)) + int(econ_b["credits_pct"])
	var bp_pct: int = int(ts.get("battle_bp_pct", 0)) + int(econ_b["bp_pct"])
	var exp_pct: int = int(wd.get("battle_exp_pct", 0)) + int(mi.get("exp_pct", 0))
	var jexp_pct: int = int(wd.get("battle_jexp_pct", 0)) + int(ts.get("battle_jexp_pct", 0)) + int(mi.get("exp_pct", 0))

	var c_gain: int = int(round(float(encounter.get("reward_credits", 120)) * (1.0 + float(cred_pct) / 100.0)))
	var exp_gain: int = int(round(float(encounter.get("reward_exp", 50)) * (1.0 + float(exp_pct) / 100.0)))
	var jexp_gain: int = int(round(float(encounter.get("reward_job_exp", 45)) * (1.0 + float(jexp_pct) / 100.0)))
	var bp_gain: int = int(round(float(encounter.get("victory_bp", 20)) * (1.0 + float(bp_pct) / 100.0)))
	var is_boss: bool = bool(encounter.get("is_boss", false))
	var drop_ids: Array = encounter.get("boss_drop_ids", [])

	credits += c_gain
	grant_bp_to_all(bp_gain)
	var prog: Dictionary = _grant_party_rewards(exp_gain, jexp_gain, "头目战胜利" if is_boss else "街区战斗胜利")
	increment_bounty_progress("win_battles", 1)
	if is_boss:
		increment_bounty_progress("defeat_boss", 1)

	var dropped_names: Array[String] = []
	for did in drop_ids:
		var item_id: String = str(did)
		equipment_inventory.append(item_id)
		var it: ItemData = ItemCatalog.get_item(item_id)
		if it != null:
			dropped_names.append(it.display_name)

	if is_in_dungeon():
		# Persist surviving HP/MP back into dungeon party_state
		var new_party_st: Array[Dictionary] = []
		for u in roster:
			var matched: UnitState = null
			for bu in battle_units:
				if bu.is_ally() and bu.data.id == u.id:
					matched = bu
					break
			var saved_hp: int = matched.hp if matched != null else u.get_eff_max_hp()
			var saved_mp: int = matched.mp if matched != null else u.get_eff_max_mp()
			new_party_st.append({
				"id": u.id,
				"hp": clampi(saved_hp, 0, u.get_eff_max_hp()),
				"mp": clampi(saved_mp, 0, u.get_eff_max_mp()),
			})
		active_dungeon["party_state"] = new_party_st

		var enc_tile: String = str(active_dungeon.get("pending_encounter_tile", ""))
		var cleared: Array = active_dungeon.get("cleared_encounters", [])
		if enc_tile != "" and not cleared.has(enc_tile):
			cleared.append(enc_tile)
		active_dungeon["cleared_encounters"] = cleared
		active_dungeon["earned_credits"] = int(active_dungeon.get("earned_credits", 0)) + c_gain
		active_dungeon["earned_bp"] = int(active_dungeon.get("earned_bp", 0)) + bp_gain
		active_dungeon["pending_encounter_id"] = ""
		active_dungeon["pending_encounter_tile"] = ""
		active_dungeon["pending_is_boss"] = false

		if is_boss:
			var did: String = str(active_dungeon.get("dungeon_id", ""))
			if did != "" and not completed_dungeon_ids.has(did):
				completed_dungeon_ids.append(did)

	var drop_str: String = " | 唯一掉落: " + ", ".join(dropped_names) if dropped_names.size() > 0 else ""
	last_notice = "战斗胜利！+%d 经费, 全员各 +%d BP, +%d EXP, +%d 职业EXP%s" % [c_gain, bp_gain, exp_gain, jexp_gain, drop_str]
	save_to_disk()
	return {
		"credits_gained": c_gain,
		"bp_gained": bp_gain,
		"exp_gained": exp_gain,
		"job_exp_gained": jexp_gain,
		"dp_gained": int(prog["dp_gained_sample"]),
		"level_ups": prog["level_ups"],
		"level_up_records": prog["level_up_records"],
		"dropped_names": dropped_names,
		"is_boss": is_boss,
		"bonus_notes": _format_reward_bonus_notes(cred_pct, bp_pct, exp_pct, jexp_pct),
	}


func _format_reward_bonus_notes(cred_pct: int, bp_pct: int, exp_pct: int, jexp_pct: int) -> String:
	var parts: PackedStringArray = []
	if cred_pct > 0:
		parts.append("经费+%d%%" % cred_pct)
	if bp_pct > 0:
		parts.append("BP+%d%%" % bp_pct)
	if exp_pct > 0:
		parts.append("EXP+%d%%" % exp_pct)
	if jexp_pct > 0:
		parts.append("职EXP+%d%%" % jexp_pct)
	return " · ".join(parts)


func record_battle_defeat(encounter: Dictionary) -> Dictionary:
	var bp_gain: int = int(encounter.get("defeat_bp", 20))
	var exp_gain: int = maxi(15, int(int(encounter.get("reward_exp", 40)) / 3))
	var jexp_gain: int = maxi(15, int(int(encounter.get("reward_job_exp", 40)) / 3))
	grant_bp_to_all(bp_gain)
	var prog: Dictionary = _grant_party_rewards(exp_gain, jexp_gain, "虽败犹荣")
	last_notice = "虽败犹荣！全员各获得保底 +%d BP, +%d EXP, +%d 职业EXP（可用于道场永久强化！）" % [bp_gain, exp_gain, jexp_gain]
	save_to_disk()
	return {
		"bp_gained": bp_gain,
		"exp_gained": exp_gain,
		"job_exp_gained": jexp_gain,
		"dp_gained": int(prog["dp_gained_sample"]),
		"level_ups": prog["level_ups"],
		"level_up_records": prog["level_up_records"],
	}


# Legacy compatibility wrapper
func complete_current_mission(reward_credits: int, reward_exp: int = 60) -> Dictionary:
	return record_dungeon_battle_victory([], {
		"reward_credits": reward_credits,
		"reward_exp": reward_exp,
		"reward_job_exp": reward_exp,
		"victory_bp": 20,
		"is_boss": false,
		"boss_drop_ids": [],
	})


# ==============================================================================
# JSON Persistence (Save Version 2)
# ==============================================================================

func save_to_disk() -> void:
	var roster_arr: Array = []
	for u in roster:
		var m_ids: Array = []
		for m in u.masteries:
			m_ids.append(m.id)
		roster_arr.append({
			"id": u.id,
			"job_key": u.job_key,
			"level": u.level,
			"exp": u.exp,
			"dp": u.dp,
			"bp": u.bp,
			"max_hp": u.max_hp,
			"max_mp": u.max_mp,
			"atk": u.atk,
			"def": u.def,
			"spd": u.spd,
			"skl": u.skl,
			"job_levels": u.job_levels,
			"job_exps": u.job_exps,
			"visited_jobs": u.visited_jobs,
			"jlv5_milestones": u.jlv5_milestones,
			"mastered_jobs": u.mastered_jobs,
			"learned_skill_ids": u.learned_skill_ids,
			"equipped_skill_ids": u.equipped_skill_ids,
			"learned_mastery_ids": u.learned_mastery_ids,
			"masteries": m_ids,
			"max_skill_slots": u.max_skill_slots,
			"max_mastery_slots": u.max_mastery_slots,
			"weapon_id": u.weapon_id,
			"armor_id": u.armor_id,
			"accessory_id": u.accessory_id,
			"bp_upgrades_count": u.bp_upgrades_count,
			"bp_stat_levels": u.bp_stat_levels,
			"growth_accum": u.growth_accum,
		})

	var payload: Dictionary = {
		"save_version": SAVE_VERSION,
		"day": day,
		"time_slot": time_slot,
		"credits": credits,
		"bp": bp,
		"morale": morale,
		"consecutive_work_slots": consecutive_work_slots,
		"weather_id": weather_id,
		"sunday_picnic_used_day": sunday_picnic_used_day,
		"daily_shop_deals": daily_shop_deals,
		"active_bounties": active_bounties,
		"bounty_serial": bounty_serial,
		"consumables": consumables,
		"equipment_inventory": equipment_inventory,
		"completed_dungeon_ids": completed_dungeon_ids,
		"discovered_event_choices": discovered_event_choices,
		"active_dungeon": active_dungeon,
		"unlocked_mastery_ids": unlocked_mastery_ids,
		"completed_mission_ids": completed_mission_ids,
		"current_mission_id": current_mission_id,
		"roster": roster_arr,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload, "\t"))


func load_from_disk() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var data: Dictionary = parsed
	var loaded_ver: int = int(data.get("save_version", 1))
	if loaded_ver < 2 or loaded_ver > SAVE_VERSION:
		return false

	reset_to_defaults(false)
	day = int(data.get("day", day))
	time_slot = int(data.get("time_slot", time_slot))
	credits = int(data.get("credits", credits))
	bp = int(data.get("bp", bp))
	morale = int(data.get("morale", CalendarCatalog.Morale.NORMAL))
	consecutive_work_slots = int(data.get("consecutive_work_slots", 0))
	weather_id = str(data.get("weather_id", CalendarCatalog.pick_weather_for_day(day)))
	sunday_picnic_used_day = int(data.get("sunday_picnic_used_day", -1))
	daily_shop_deals.clear()
	for d_id in data.get("daily_shop_deals", CalendarCatalog.pick_daily_evening_deals(day)):
		daily_shop_deals.append(str(d_id))
	active_bounties.clear()
	for b_entry in data.get("active_bounties", []):
		if typeof(b_entry) == TYPE_DICTIONARY:
			active_bounties.append((b_entry as Dictionary).duplicate(true))
	bounty_serial = int(data.get("bounty_serial", 1))
	if active_bounties.is_empty():
		_refresh_bounties_for_day()
	current_mission_id = str(data.get("current_mission_id", current_mission_id))

	var saved_cons: Variant = data.get("consumables", {})
	if typeof(saved_cons) == TYPE_DICTIONARY:
		consumables.clear()
		for k in saved_cons.keys():
			consumables[str(k)] = int(saved_cons[k])

	equipment_inventory.clear()
	for eq in data.get("equipment_inventory", []):
		equipment_inventory.append(str(eq))

	completed_dungeon_ids.clear()
	for did in data.get("completed_dungeon_ids", []):
		completed_dungeon_ids.append(str(did))

	discovered_event_choices.clear()
	for ck in data.get("discovered_event_choices", []):
		discovered_event_choices.append(str(ck))

	var saved_dng: Variant = data.get("active_dungeon", {})
	if typeof(saved_dng) == TYPE_DICTIONARY:
		active_dungeon = saved_dng
	else:
		active_dungeon = {}

	unlocked_mastery_ids.clear()
	for mid in data.get("unlocked_mastery_ids", []):
		unlocked_mastery_ids.append(str(mid))

	completed_mission_ids.clear()
	for cid in data.get("completed_mission_ids", []):
		completed_mission_ids.append(str(cid))

	var saved_roster: Array = data.get("roster", [])
	for entry in saved_roster:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var ed: Dictionary = entry
		var uid: String = str(ed.get("id", ""))
		for u in roster:
			if u.id == uid:
				u.job_key = str(ed.get("job_key", u.job_key))
				var jd: JobData = JobCatalog.get_job(u.job_key)
				if jd != null:
					u.job_name = jd.display_name
					u.move_range = jd.move_range
					u.min_attack_range = jd.min_attack_range
					u.max_attack_range = jd.max_attack_range
				u.level = int(ed.get("level", u.level))
				u.exp = int(ed.get("exp", u.exp))
				u.dp = int(ed.get("dp", u.dp))
				if loaded_ver >= 3:
					u.bp = int(ed.get("bp", u.bp))
				else:
					# Migrate legacy shared BP generously to each unit
					u.bp = maxi(50, bp)
				u.max_hp = int(ed.get("max_hp", u.max_hp))
				u.max_mp = int(ed.get("max_mp", u.max_mp))
				u.atk = int(ed.get("atk", u.atk))
				u.def = int(ed.get("def", u.def))
				u.spd = int(ed.get("spd", u.spd))
				u.skl = int(ed.get("skl", u.skl))
				u.max_skill_slots = int(ed.get("max_skill_slots", u.max_skill_slots))
				u.max_mastery_slots = int(ed.get("max_mastery_slots", u.max_mastery_slots))
				u.weapon_id = str(ed.get("weapon_id", u.weapon_id))
				u.armor_id = str(ed.get("armor_id", u.armor_id))
				u.accessory_id = str(ed.get("accessory_id", u.accessory_id))
				u.bp_upgrades_count = int(ed.get("bp_upgrades_count", u.bp_upgrades_count))

				var bsl: Variant = ed.get("bp_stat_levels", {})
				if typeof(bsl) == TYPE_DICTIONARY:
					for sk in JobCatalog.STAT_KEYS:
						u.bp_stat_levels[sk] = int(bsl.get(sk, 0))

				var gacc: Variant = ed.get("growth_accum", {})
				if typeof(gacc) == TYPE_DICTIONARY:
					for sk in JobCatalog.STAT_KEYS:
						u.growth_accum[sk] = int(gacc.get(sk, 0))

				u.jlv5_milestones.clear()
				for j5 in ed.get("jlv5_milestones", []):
					u.jlv5_milestones.append(str(j5))

				u.mastered_jobs.clear()
				for mj in ed.get("mastered_jobs", []):
					u.mastered_jobs.append(str(mj))

				var jl: Variant = ed.get("job_levels", {})
				if typeof(jl) == TYPE_DICTIONARY:
					u.job_levels.clear()
					for jk in jl.keys():
						u.job_levels[str(jk)] = int(jl[jk])

				var je: Variant = ed.get("job_exps", {})
				if typeof(je) == TYPE_DICTIONARY:
					u.job_exps.clear()
					for jk in je.keys():
						u.job_exps[str(jk)] = int(je[jk])

				u.visited_jobs.clear()
				for vj in ed.get("visited_jobs", []):
					u.visited_jobs.append(str(vj))

				u.learned_skill_ids.clear()
				for ls in ed.get("learned_skill_ids", []):
					u.learned_skill_ids.append(str(ls))

				u.equipped_skill_ids.clear()
				for es in ed.get("equipped_skill_ids", []):
					u.equipped_skill_ids.append(str(es))

				u.learned_mastery_ids.clear()
				for lm in ed.get("learned_mastery_ids", []):
					u.learned_mastery_ids.append(str(lm))

				u.masteries.clear()
				for mid in ed.get("masteries", []):
					var m: MasteryData = MasteryCatalog.get_mastery(str(mid))
					if m != null:
						u.masteries.append(m)
				break
	_sanitize_unit_equipment()
	sync_total_bp()
	return true


func _sanitize_unit_equipment() -> void:
	for u in roster:
		var prof: Dictionary = JobCatalog.get_character_profile(u.id)
		u.gender = int(prof.get("gender", u.gender))
		if u.weapon_id != "" and not can_unit_equip_item(u, u.weapon_id):
			equipment_inventory.append(u.weapon_id)
			u.weapon_id = ""
		if u.weapon_id == "":
			var best_w: String = find_best_compatible_weapon_in_inventory(u.job_key)
			if best_w != "":
				var idx: int = equipment_inventory.find(best_w)
				if idx != -1:
					equipment_inventory.remove_at(idx)
				u.weapon_id = best_w
			else:
				u.weapon_id = ItemCatalog.get_basic_weapon_id(u.job_key)
		if u.armor_id != "" and not can_unit_equip_item(u, u.armor_id):
			equipment_inventory.append(u.armor_id)
			u.armor_id = ""
		if u.accessory_id != "" and not can_unit_equip_item(u, u.accessory_id):
			equipment_inventory.append(u.accessory_id)
			u.accessory_id = ""
