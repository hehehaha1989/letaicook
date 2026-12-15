class_name DungeonEventCatalog
extends RefCounted

const EVENT_IDS: Array[String] = [
	"vending_machine",
	"street_busker",
	"retro_arcade",
	"midnight_ramen",
	"encrypted_usb",
	"emergency_cabinet",
	"underground_gym",
	"neon_fortune",
]


static func choice_key(event_id: String, choice_id: String) -> String:
	return "%s:%s" % [event_id, choice_id]


static func get_event(event_id: String) -> Dictionary:
	match event_id:
		"vending_machine":
			return {
				"id": "vending_machine",
				"title": "故障的霓虹自动贩卖机",
				"description": "幽暗走廊尽头立着一台仍在闪灯的老式饮料贩卖机，出货口似乎卡着几罐东西。",
				"choices": [
					{
						"id": "kick",
						"label": "用力拍两下出货口",
						"effect_summary": "获得 活力能量饮 x2 + 浓缩黑咖啡 x1",
						"effects": {"items": ["energy_drink", "energy_drink", "espresso_shot"]},
					},
					{
						"id": "coins",
						"label": "撬开零钱回收槽",
						"effect_summary": "获得 +130 信用点",
						"effects": {"credits": 130},
					},
					{
						"id": "scan",
						"label": "接入机器内部终端",
						"effect_summary": "全员 +20 DP & +25 职业EXP",
						"effects": {"dp": 20, "job_exp": 25},
					},
				],
			}

		"street_busker":
			return {
				"id": "street_busker",
				"title": "地下通道的街头吉他手",
				"description": "一名戴墨镜的盲眼流浪乐手靠在柱子旁调音，看到小队经过时微笑着致意。",
				"choices": [
					{
						"id": "song",
						"label": "点一首燃爆的都市摇滚",
						"effect_summary": "下场战斗全员 ATK+3（持续3回合）",
						"effects": {"next_battle_buff": {"label": "街头燃曲(攻+3)", "atk_up": 3, "turns": 3}},
					},
					{
						"id": "listen",
						"label": "坐下来听完即兴独奏",
						"effect_summary": "全队恢复 50% HP 与 50% MP",
						"effects": {"heal_hp_pct": 50, "heal_mp_pct": 50},
					},
					{
						"id": "intel",
						"label": "请教附近帮派的布防规律",
						"effect_summary": "获得 +22 BP 并扩大周边视野",
						"effects": {"bp": 22, "reveal_radius": 4},
					},
				],
			}

		"retro_arcade":
			return {
				"id": "retro_arcade",
				"title": "通着电的复古格斗街机",
				"description": "废弃休息室里竟有一台通电运行的格斗街机，屏幕上滚动着当年的最高连胜纪录。",
				"choices": [
					{
						"id": "play",
						"label": "投币打一局连招挑战",
						"effect_summary": "全员 +35 EXP & +30 职业EXP",
						"effects": {"exp": 35, "job_exp": 30},
					},
					{
						"id": "salvage",
						"label": "拆下高算力定制主板",
						"effect_summary": "随机获得 1 件精良装备",
						"effects": {"random_rare_equip": true},
					},
					{
						"id": "replay",
						"label": "复盘榜首大佬的格斗录像",
						"effect_summary": "获得 +26 BP",
						"effects": {"bp": 26},
					},
				],
			}

		"midnight_ramen":
			return {
				"id": "midnight_ramen",
				"title": "深夜拉面摊的神秘老板",
				"description": "蒸汽缭绕的巷口竟然摆着一架热气腾腾的拉面推车，老板正悠闲地熬着高汤。",
				"choices": [
					{
						"id": "ramen",
						"label": "全员来一碗特浓豚骨拉面",
						"effect_summary": "全队回复 75% HP/MP 并复苏阵亡队友",
						"effects": {"heal_hp_pct": 75, "heal_mp_pct": 75, "revive_pct": 50},
					},
					{
						"id": "bento",
						"label": "打包豪华野战便当",
						"effect_summary": "获得 野战联合补给 x1 + 军用急救包 x1",
						"effects": {"items": ["party_ration", "medkit_pro"]},
					},
					{
						"id": "gossip",
						"label": "与老板聊城区的黑市风声",
						"effect_summary": "获得 +110 信用点 & 全员 +15 DP",
						"effects": {"credits": 110, "dp": 15},
					},
				],
			}

		"encrypted_usb":
			return {
				"id": "encrypted_usb",
				"title": "掉落的加密军用 U 盘",
				"description": "一只印着企业安保徽记的战术 U 盘静静躺在工具箱旁，指示灯还在微微闪烁。",
				"choices": [
					{
						"id": "decrypt",
						"label": "直接用战术终端破译算法",
						"effect_summary": "全员 +25 DP & +35 职业EXP",
						"effects": {"dp": 25, "job_exp": 35},
					},
					{
						"id": "sell",
						"label": "转手卖给城区情报贩子",
						"effect_summary": "获得 +165 信用点",
						"effects": {"credits": 165},
					},
					{
						"id": "exploit",
						"label": "提取防务漏洞做战前部署",
						"effect_summary": "下场战斗全员获得 护盾+8 & SPD+2",
						"effects": {"next_battle_buff": {"label": "弱点预载(盾+8 速+2)", "shield": 8, "spd_up": 2, "turns": 3}},
					},
				],
			}

		"emergency_cabinet":
			return {
				"id": "emergency_cabinet",
				"title": "未上锁的消防急救柜",
				"description": "墙角红白相间的应急物资柜门虚掩着，里面的医疗器械几乎完好无损。",
				"choices": [
					{
						"id": "loot",
						"label": "带走全套军规急救耗材",
						"effect_summary": "获得 军用急救包 x1 + 应急除颤贴片 x1",
						"effects": {"items": ["medkit_pro", "aed_patch"]},
					},
					{
						"id": "bandage",
						"label": "当场为小队进行深度包扎",
						"effect_summary": "全队恢复 100% HP",
						"effects": {"heal_hp_pct": 100},
					},
					{
						"id": "battery",
						"label": "用备用锂电池给装备充能",
						"effect_summary": "全队恢复 100% MP + 神经稳定剂 x1",
						"effects": {"heal_mp_pct": 100, "items": ["neural_tonic"]},
					},
				],
			}

		"underground_gym":
			return {
				"id": "underground_gym",
				"title": "废弃地下拳馆的旧器械",
				"description": "积灰的沙袋、哑铃与战术木人桩整齐排开，空气里还留着松香粉的味道。",
				"choices": [
					{
						"id": "warmup",
						"label": "全员做一轮高强度热身",
						"effect_summary": "获得 +28 BP",
						"effects": {"bp": 28},
					},
					{
						"id": "spar",
						"label": "互相拆招打一场实战演练",
						"effect_summary": "全员 +30 EXP & +25 职业EXP",
						"effects": {"exp": 30, "job_exp": 25},
					},
					{
						"id": "locker",
						"label": "搜寻旧储物柜里的补给",
						"effect_summary": "获得 +95 信用点 + 活力能量饮 x2",
						"effects": {"credits": 95, "items": ["energy_drink", "energy_drink"]},
					},
				],
			}

		"neon_fortune":
			return {
				"id": "neon_fortune",
				"title": "闪烁的赛博自动求签机",
				"description": "一台装饰着招财猫全息投影的霓虹求签机突然自动开机，提示免费赠送一签。",
				"choices": [
					{
						"id": "martial",
						"label": "抽取『武运昌隆』签",
						"effect_summary": "下场战斗全员 ATK+3 & 护盾+6",
						"effects": {"next_battle_buff": {"label": "武运签(攻+3 盾+6)", "atk_up": 3, "shield": 6, "turns": 3}},
					},
					{
						"id": "wealth",
						"label": "抽取『财源滚滚』签",
						"effect_summary": "获得 +150 信用点 & +15 BP",
						"effects": {"credits": 150, "bp": 15},
					},
					{
						"id": "insight",
						"label": "抽取『灵光顿悟』签",
						"effect_summary": "全员 +30 DP",
						"effects": {"dp": 30},
					},
				],
			}

	return get_event("vending_machine")


static func get_choice(event_id: String, choice_id: String) -> Dictionary:
	var ev: Dictionary = get_event(event_id)
	for c in ev.get("choices", []):
		if str(c.get("id", "")) == choice_id:
			return c
	return {}


static func pick_random_event_ids(count: int, rng: RandomNumberGenerator = null) -> Array[String]:
	var pool: Array[String] = EVENT_IDS.duplicate()
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	for i in range(pool.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: String = pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	var picked: Array[String] = []
	for k in range(count):
		picked.append(pool[k % pool.size()])
	return picked
