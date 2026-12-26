class_name CalendarCatalog
extends RefCounted

# Calendar-Driven Urban Action Economy (Phase 6)
# Connects Day, Weekday (Mon-Sun), Time Slot (Day/Evening/Night), Daily Weather,
# Squad Morale Rhythm, and Timed Urban Bounties into a cohesive strategic loop.

enum Morale {
	TIRED = 0,
	NORMAL = 1,
	HIGH = 2,
}

const TIME_SLOTS: Array[Dictionary] = [
	{
		"slot": 0,
		"name": "白天",
		"icon": "☀",
		"tag": "兼职经费+20% · 道馆演练EXP+25%",
		"part_time_credits_pct": 20,
		"drill_exp_pct": 25,
		"tea_dp_pct": 0,
		"battle_bp_pct": 0,
		"battle_jexp_pct": 0,
		"evening_deals": false,
		"accent": Color(0.20, 0.58, 0.90),
	},
	{
		"slot": 1,
		"name": "黄昏",
		"icon": "🌇",
		"tag": "商店街黄昏85折特卖 · 茶话会DP+30%",
		"part_time_credits_pct": 0,
		"drill_exp_pct": 0,
		"tea_dp_pct": 30,
		"battle_bp_pct": 0,
		"battle_jexp_pct": 0,
		"evening_deals": true,
		"accent": Color(0.90, 0.50, 0.22),
	},
	{
		"slot": 2,
		"name": "夜晚",
		"icon": "🌙",
		"tag": "夜间街区高回报 · 战斗BP+25% 职EXP+20%",
		"part_time_credits_pct": 0,
		"drill_exp_pct": 0,
		"tea_dp_pct": 10,
		"battle_bp_pct": 25,
		"battle_jexp_pct": 20,
		"evening_deals": false,
		"accent": Color(0.46, 0.36, 0.84),
	},
]

const WEEKDAYS: Array[Dictionary] = [
	{
		"index": 0,
		"short": "周一",
		"title": "补给特惠日",
		"desc": "便利店饮品与医药补给全面 8 折优惠！",
		"accent": Color(0.15, 0.66, 0.46),
		"consumable_discount_pct": 20,
	},
	{
		"index": 1,
		"short": "周二",
		"title": "道馆特训日",
		"desc": "健身道馆个人 BP 永久强化费用直降 15%！",
		"accent": Color(0.20, 0.56, 0.90),
		"bp_discount_pct": 15,
	},
	{
		"index": 2,
		"short": "周三",
		"title": "沙龙开放日",
		"desc": "职业沙龙技能/特质研习与进阶认证 DP 消耗 -15%！",
		"accent": Color(0.88, 0.30, 0.43),
		"dp_discount_pct": 15,
	},
	{
		"index": 3,
		"short": "周四",
		"title": "商业双薪日",
		"desc": "中心商业广场所有兼职打工经费 +35%！",
		"accent": Color(0.86, 0.55, 0.14),
		"part_time_credits_pct": 35,
	},
	{
		"index": 4,
		"short": "周五",
		"title": "街区幸运日",
		"desc": "街区战斗与探索战利品经费额外 +25%！",
		"accent": Color(0.90, 0.48, 0.18),
		"battle_credits_pct": 25,
	},
	{
		"index": 5,
		"short": "周六",
		"title": "联合演习日",
		"desc": "周六实战日：所有战斗获得角色 EXP 与职业 EXP +25%！",
		"accent": Color(0.50, 0.38, 0.84),
		"battle_exp_pct": 25,
		"battle_jexp_pct": 25,
	},
	{
		"index": 6,
		"short": "周日",
		"title": "晴空休整日",
		"desc": "主城开放免费【周日晴空野餐】：立刻恢复干劲十足并获赠全员 DP 与补给！",
		"accent": Color(0.18, 0.64, 0.78),
		"free_picnic": true,
	},
]

const WEATHERS: Array[Dictionary] = [
	{
		"id": "sunny",
		"icon": "☀",
		"name": "晴空万里",
		"desc": "视野通透：战斗中全员命中 +5%。",
		"hit_bonus": 5,
		"avo_bonus": 0,
		"crit_bonus": 0,
		"mp_regen": 0,
		"credits_pct": 0,
		"accent": Color(0.20, 0.58, 0.90),
	},
	{
		"id": "sakura",
		"icon": "🌸",
		"name": "樱花微风",
		"desc": "步履轻盈：战斗中全员回避 +6%。",
		"hit_bonus": 0,
		"avo_bonus": 6,
		"crit_bonus": 0,
		"mp_regen": 0,
		"credits_pct": 0,
		"accent": Color(0.90, 0.42, 0.56),
	},
	{
		"id": "drizzle",
		"icon": "🌦",
		"name": "微风细雨",
		"desc": "静心专注：战斗中全员每回合额外回蓝 +1 MP。",
		"hit_bonus": 0,
		"avo_bonus": 0,
		"crit_bonus": 0,
		"mp_regen": 1,
		"credits_pct": 0,
		"accent": Color(0.24, 0.62, 0.74),
	},
	{
		"id": "festival",
		"icon": "✨",
		"name": "庆典彩灯",
		"desc": "街区氛围火热：全员暴击 +6% 且战后经费 +10%。",
		"hit_bonus": 0,
		"avo_bonus": 0,
		"crit_bonus": 6,
		"mp_regen": 0,
		"credits_pct": 10,
		"accent": Color(0.86, 0.55, 0.14),
	},
]

const BOUNTY_TEMPLATES: Array[Dictionary] = [
	{
		"template_id": "b_win_2",
		"title": "街区秩序巡防",
		"desc": "在街区探索中累计赢得 2 场战术对抗。",
		"kind": "win_battles",
		"target": 2,
		"duration_days": 3,
		"reward_credits": 220,
		"reward_bp": 45,
		"reward_dp": 25,
		"reward_item_id": "medkit_pro",
	},
	{
		"template_id": "b_work_2",
		"title": "商店街人气帮手",
		"desc": "在中心商业广场完成 2 次兼职打工。",
		"kind": "do_part_time",
		"target": 2,
		"duration_days": 3,
		"reward_credits": 240,
		"reward_bp": 30,
		"reward_dp": 30,
		"reward_item_id": "espresso_shot",
	},
	{
		"template_id": "b_tea_1",
		"title": "社团默契茶话会",
		"desc": "举办 1 次社团茶话会或周日晴空野餐，提振小队士气。",
		"kind": "tea_party",
		"target": 1,
		"duration_days": 2,
		"reward_credits": 140,
		"reward_bp": 35,
		"reward_dp": 35,
		"reward_item_id": "party_ration",
	},
	{
		"template_id": "b_bp_3",
		"title": "道馆极限突破",
		"desc": "在健身道馆为任意同伴进行 3 次个人 BP 强化。",
		"kind": "spend_bp",
		"target": 3,
		"duration_days": 4,
		"reward_credits": 180,
		"reward_bp": 60,
		"reward_dp": 20,
		"reward_item_id": "energy_drink",
	},
	{
		"template_id": "b_boss_1",
		"title": "片区头目切磋邀约",
		"desc": "击败任意街区迷宫的压轴头目。",
		"kind": "defeat_boss",
		"target": 1,
		"duration_days": 5,
		"reward_credits": 380,
		"reward_bp": 90,
		"reward_dp": 50,
		"reward_item_id": "aed_patch",
	},
	{
		"template_id": "b_promote_1",
		"title": "职场高阶晋升考核",
		"desc": "让任意同伴完成 1 次 Tier 2 进阶子职业转职。",
		"kind": "promote_job",
		"target": 1,
		"duration_days": 6,
		"reward_credits": 420,
		"reward_bp": 100,
		"reward_dp": 60,
		"reward_item_id": "sprint_boots",
	},
	{
		"template_id": "b_drill_2",
		"title": "联合实战演练",
		"desc": "在健身道馆完成 2 次社团模拟切磋。",
		"kind": "do_drill",
		"target": 2,
		"duration_days": 3,
		"reward_credits": 190,
		"reward_bp": 45,
		"reward_dp": 30,
		"reward_item_id": "neural_tonic",
	},
]


static func get_weekday_info(day_num: int) -> Dictionary:
	var idx: int = posmod(day_num - 1, WEEKDAYS.size())
	return WEEKDAYS[idx]


static func get_time_slot_info(slot: int) -> Dictionary:
	var idx: int = posmod(slot, TIME_SLOTS.size())
	return TIME_SLOTS[idx]


static func get_weather_info(weather_id: String) -> Dictionary:
	for w in WEATHERS:
		if str(w["id"]) == weather_id:
			return w
	return WEATHERS[0]


static func pick_weather_for_day(day_num: int) -> String:
	# Deterministic pleasant daily rotation (Day 1 always sunny!)
	if day_num <= 1:
		return "sunny"
	var pattern: Array[String] = ["sunny", "sakura", "sunny", "drizzle", "sakura", "festival", "sunny"]
	return pattern[posmod(day_num - 1, pattern.size())]


static func get_morale_info(morale_val: int) -> Dictionary:
	match morale_val:
		Morale.HIGH:
			return {
				"id": Morale.HIGH,
				"label": "★ 干劲十足",
				"desc": "战斗开局全员 +4 护盾、命中 +8%、战斗 EXP/职业EXP +15%！",
				"color": Color(0.15, 0.66, 0.46),
				"start_shield": 4,
				"hit_bonus": 8,
				"exp_pct": 15,
				"start_mp_delta": 0,
			}
		Morale.TIRED:
			return {
				"id": Morale.TIRED,
				"label": "◔ 略有疲惫",
				"desc": "连续高强度日程：下战初始 MP -2（过夜休息或举办茶话会即可恢复并提振士气）",
				"color": Color(0.88, 0.42, 0.24),
				"start_shield": 0,
				"hit_bonus": 0,
				"exp_pct": 0,
				"start_mp_delta": -2,
			}
	return {
		"id": Morale.NORMAL,
		"label": "● 状态平稳",
		"desc": "小队状态良好；举办茶话会或周日野餐可提升至【干劲十足】获得战斗增益。",
		"color": Color(0.20, 0.56, 0.90),
		"start_shield": 0,
		"hit_bonus": 0,
		"exp_pct": 0,
		"start_mp_delta": 0,
	}


static func pick_daily_evening_deals(day_num: int) -> Array[String]:
	var pool: Array[String] = []
	for id in ItemCatalog.SHOP_WEAPON_IDS:
		pool.append(id)
	for id in ItemCatalog.SHOP_GEAR_IDS:
		pool.append(id)
	for id in ItemCatalog.SHOP_CONSUMABLE_IDS:
		pool.append(id)
	if pool.is_empty():
		return []
	var deals: Array[String] = []
	var seed_v: int = (day_num * 37 + 13) % pool.size()
	var step: int = 7
	for i in range(4):
		var pick_id: String = pool[(seed_v + i * step) % pool.size()]
		if not deals.has(pick_id):
			deals.append(pick_id)
	return deals


static func make_bounty_instance(template: Dictionary, start_day: int, uid_serial: int) -> Dictionary:
	return {
		"uid": "bounty_%d" % uid_serial,
		"template_id": str(template["template_id"]),
		"title": str(template["title"]),
		"desc": str(template["desc"]),
		"kind": str(template["kind"]),
		"target": int(template["target"]),
		"progress": 0,
		"start_day": start_day,
		"deadline_day": start_day + int(template["duration_days"]),
		"reward_credits": int(template["reward_credits"]),
		"reward_bp": int(template["reward_bp"]),
		"reward_dp": int(template["reward_dp"]),
		"reward_item_id": str(template.get("reward_item_id", "")),
		"claimed": false,
	}
