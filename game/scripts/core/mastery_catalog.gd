class_name MasteryCatalog
extends RefCounted

const SHOP_IDS: Array[String] = [
	"overclock",
	"heavy_caliber",
	"evasive_step",
	"counter_stance",
	"precision_optics",
	"fortress_plate",
]


static func _make(
	p_id: String,
	p_name: String,
	p_desc: String,
	p_trigger: int,
	p_atk: int = 0,
	p_def: int = 0,
	p_hit: int = 0,
	p_crit: int = 0,
	p_avo: int = 0,
	p_spd: int = 0,
	p_min_dist: int = 0,
	p_refresh: bool = false
) -> MasteryData:
	var m := MasteryData.new()
	m.id = p_id
	m.display_name = p_name
	m.description = p_desc
	m.trigger = p_trigger
	m.atk_bonus = p_atk
	m.def_bonus = p_def
	m.hit_bonus = p_hit
	m.crit_bonus = p_crit
	m.avo_bonus = p_avo
	m.spd_bonus = p_spd
	m.min_distance = p_min_dist
	m.refresh_on_kill = p_refresh
	return m


static func get_mastery(id: String) -> MasteryData:
	match id:
		"iron_guard":
			return _make("iron_guard", "铁壁", "被攻击防御时 DEF+3", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 3)
		"momentum":
			return _make("momentum", "斩击势能", "击杀敌人后可再行动1次（每回合限1次）", MasteryData.Trigger.TRIGGER_ON_KILL, 0, 0, 0, 0, 0, 0, 0, true)
		"ambush_strike":
			return _make("ambush_strike", "突袭", "主动攻击时暴击率+15%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 0, 15)
		"deadeye":
			return _make("deadeye", "鹰眼", "距离≥2格攻击时命中+15%、暴击+15%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 15, 15, 0, 0, 2)
		"overclock":
			return _make("overclock", "神经超频", "常驻 SPD+3（更容易触发追击/防追击）", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 0, 0, 0, 3)
		"heavy_caliber":
			return _make("heavy_caliber", "大口径弹药", "主动攻击时 ATK+3", MasteryData.Trigger.TRIGGER_ON_ATTACK, 3)
		"evasive_step":
			return _make("evasive_step", "疾步闪避", "被攻击防御时回避+20%", MasteryData.Trigger.TRIGGER_ON_DEFEND, 0, 0, 0, 0, 20)
		"counter_stance":
			return _make("counter_stance", "反击架势", "反击时 ATK+4、命中+10%", MasteryData.Trigger.TRIGGER_ON_COUNTER, 4, 0, 10)
		"precision_optics":
			return _make("precision_optics", "精密瞄具", "常驻命中+15%、暴击+10%", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 0, 15, 10)
		"fortress_plate":
			return _make("fortress_plate", "复合装甲", "常驻 DEF+2", MasteryData.Trigger.TRIGGER_ALWAYS, 0, 2)
		"brute_force":
			return _make("brute_force", "蛮力", "主动攻击时伤害+2", MasteryData.Trigger.TRIGGER_ON_ATTACK, 2)
		"suppression":
			return _make("suppression", "火力压制", "主动攻击时命中+10%", MasteryData.Trigger.TRIGGER_ON_ATTACK, 0, 0, 10)
		"vengeful_counter":
			return _make("vengeful_counter", "复仇反击", "反击时伤害+3", MasteryData.Trigger.TRIGGER_ON_COUNTER, 3)
	return null


static func get_cost(id: String) -> int:
	match id:
		"overclock":
			return 120
		"heavy_caliber":
			return 140
		"evasive_step":
			return 110
		"counter_stance":
			return 150
		"precision_optics":
			return 130
		"fortress_plate":
			return 120
	return 0


static func get_shop_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for id in SHOP_IDS:
		var m: MasteryData = get_mastery(id)
		if m != null:
			entries.append({
				"id": id,
				"data": m,
				"cost": get_cost(id),
			})
	return entries
