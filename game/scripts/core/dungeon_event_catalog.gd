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
				"title": "街角老式自动贩卖机",
				"description": "走廊尽头立着一台复古饮料贩卖机，出货口旁边贴着一张老板手写的「拍一拍有惊喜」便签。",
				"choices": [
					{
						"id": "kick",
						"label": "轻轻拍两下出货口",
						"effect_summary": "获得 冰镇运动饮料 x2 + 冰美式特浓咖啡 x1",
						"effects": {"items": ["energy_drink", "energy_drink", "espresso_shot"]},
					},
					{
						"id": "coins",
						"label": "帮老板整理卡住的零钱槽",
						"effect_summary": "获得 +130 经费",
						"effects": {"credits": 130},
					},
					{
						"id": "scan",
						"label": "研究机身上的怀旧设计图",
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
						"effect_summary": "全员各获得 +30 BP 并扩大周边视野",
						"effects": {"bp": 30, "reveal_radius": 4},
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
						"effect_summary": "全员各获得 +35 BP",
						"effects": {"bp": 35},
					},
				],
			}

		"midnight_ramen":
			return {
				"id": "midnight_ramen",
				"title": "人气拉面摊的热心大叔",
				"description": "香气扑鼻的巷口摆着一架热气腾腾的拉面推车，大叔正笑眯眯地招呼着路过的街坊。",
				"choices": [
					{
						"id": "ramen",
						"label": "全员来一碗招牌豚骨拉面",
						"effect_summary": "全队回复 75% HP/MP 并唤醒倒地同伴",
						"effects": {"heal_hp_pct": 75, "heal_mp_pct": 75, "revive_pct": 50},
					},
					{
						"id": "bento",
						"label": "打包商店街豪华便当",
						"effect_summary": "获得 商店街豪华便当盒 x1 + 便携家用医药箱 x1",
						"effects": {"items": ["party_ration", "medkit_pro"]},
					},
					{
						"id": "gossip",
						"label": "帮大叔发传单顺便聊街区近况",
						"effect_summary": "获得 +110 经费 & 全员 +15 DP",
						"effects": {"credits": 110, "dp": 15},
					},
				],
			}

		"encrypted_usb":
			return {
				"id": "encrypted_usb",
				"title": "失物招领处的记事本与U盘",
				"description": "长椅旁落着一只贴满便利贴的职场手账和配套 U 盘，里面记满了不少实用的职场技巧。",
				"choices": [
					{
						"id": "decrypt",
						"label": "整理手账里的职业心得笔记",
						"effect_summary": "全员 +25 DP & +35 职业EXP",
						"effects": {"dp": 25, "job_exp": 35},
					},
					{
						"id": "sell",
						"label": "物归原主收下失主的答谢礼",
						"effect_summary": "获得 +165 经费",
						"effects": {"credits": 165},
					},
					{
						"id": "exploit",
						"label": "参考里面的街区路线做好准备",
						"effect_summary": "下场对抗全员获得 护盾+8 & SPD+2",
						"effects": {"next_battle_buff": {"label": "提前踩点(盾+8 速+2)", "shield": 8, "spd_up": 2, "turns": 3}},
					},
				],
			}

		"emergency_cabinet":
			return {
				"id": "emergency_cabinet",
				"title": "社区便民急救箱站",
				"description": "墙角红白相间的社区便民医药柜干干净净，里面整齐摆放着常用包扎用品与补给。",
				"choices": [
					{
						"id": "loot",
						"label": "领取一份便携应急补给包",
						"effect_summary": "获得 便携家用医药箱 x1 + 迷你急救唤醒包 x1",
						"effects": {"items": ["medkit_pro", "aed_patch"]},
					},
					{
						"id": "bandage",
						"label": "当场为小队细心冰敷包扎",
						"effect_summary": "全队恢复 100% HP",
						"effects": {"heal_hp_pct": 100},
					},
					{
						"id": "battery",
						"label": "在旁边的便民充电座充好电并泡杯咖啡",
						"effect_summary": "全队恢复 100% MP + 精品手冲挂耳包 x1",
						"effects": {"heal_mp_pct": 100, "items": ["neural_tonic"]},
					},
				],
			}

		"underground_gym":
			return {
				"id": "underground_gym",
				"title": "社区免费体能健身角",
				"description": "阳光洒在干净的塑胶健身区，沙袋、哑铃与拉伸器械一应俱全。",
				"choices": [
					{
						"id": "warmup",
						"label": "全员做一轮活力拉伸热身",
						"effect_summary": "全员各获得 +40 BP",
						"effects": {"bp": 40},
					},
					{
						"id": "spar",
						"label": "互相配合切磋一轮步法",
						"effect_summary": "全员 +30 EXP & +25 职业EXP",
						"effects": {"exp": 30, "job_exp": 25},
					},
					{
						"id": "locker",
						"label": "参加门口运动品牌的试饮活动",
						"effect_summary": "获得 +95 经费 + 冰镇运动饮料 x2",
						"effects": {"credits": 95, "items": ["energy_drink", "energy_drink"]},
					},
				],
			}

		"neon_fortune":
			return {
				"id": "neon_fortune",
				"title": "商店街招财猫御神签亭",
				"description": "街口神社分社的小木亭前摆着可爱的招财猫签筒，写着「今日免费赠一签」。",
				"choices": [
					{
						"id": "martial",
						"label": "抽到『元气大吉』签",
						"effect_summary": "下场对抗全员 ATK+3 & 护盾+6",
						"effects": {"next_battle_buff": {"label": "元气大吉(攻+3 盾+6)", "atk_up": 3, "shield": 6, "turns": 3}},
					},
					{
						"id": "wealth",
						"label": "抽到『财运亨通』签",
						"effect_summary": "获得 +150 经费 & 全员各 +25 BP",
						"effects": {"credits": 150, "bp": 25},
					},
					{
						"id": "insight",
						"label": "抽到『学业有成』签",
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
