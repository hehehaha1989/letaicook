class_name UtilityCatalog
extends RefCounted

## Tactical Throwables ([G]) & Utility Gear purchasable in Trader Pod.

const GRENADE_ORDER: Array[String] = [
	"frag_grenade",
	"thermite_grenade",
	"med_gas_grenade",
	"cryo_grenade",
	"emp_flash_grenade",
]

static func get_all_grenades() -> Dictionary:
	return {
		"frag_grenade": {
			"id": "frag_grenade", "name": "破片高爆手雷", "short": "破片雷",
			"price": 85, "radius": 6.2, "damage": 260.0, "duration": 0.0,
			"color": Color(1.0, 0.56, 0.16),
			"desc": "宽范围高爆破片，造成重度伤害与群体硬直（爆破兵额外+35%伤/半径）。",
		},
		"thermite_grenade": {
			"id": "thermite_grenade", "name": "铝热燃烧弹", "short": "燃烧弹",
			"price": 90, "radius": 5.5, "damage": 90.0, "burn_dps": 34.0, "duration": 6.0,
			"color": Color(1.0, 0.36, 0.10),
			"desc": "在地面生成 6 秒铝热火池，持续灼烧踏入敌机并触发纵火者回血虹吸。",
		},
		"med_gas_grenade": {
			"id": "med_gas_grenade", "name": "纳米医疗烟雾弹", "short": "医疗弹",
			"price": 95, "radius": 5.8, "damage": 45.0, "heal_hps": 16.0, "dot_dps": 22.0, "duration": 6.0,
			"color": Color(0.18, 0.96, 0.64),
			"desc": "经典 KF2 医疗雷：释放 6 秒绿色纳米雾，站入持续回血同时腐蚀范围内敌机！",
		},
		"cryo_grenade": {
			"id": "cryo_grenade", "name": "液氮急冻手雷", "short": "急冻雷",
			"price": 95, "radius": 6.5, "damage": 115.0, "cryo_slow": 0.65, "duration": 4.5,
			"color": Color(0.22, 0.88, 1.0),
			"desc": "6.5m 液氮爆裂，令敌机减速 65% 持续 4.5 秒，绝佳神射手点名起手。",
		},
		"emp_flash_grenade": {
			"id": "emp_flash_grenade", "name": "EMP 电磁震爆弹", "short": "EMP雷",
			"price": 90, "radius": 7.0, "damage": 95.0, "stagger_dur": 3.2, "duration": 4.5,
			"color": Color(0.76, 0.34, 1.0),
			"desc": "7m 强电磁脉冲，瘫痪僵直重甲/冲锋机 3.2 秒并附加 4.5 秒破甲易伤！",
		},
	}

static func get_grenade(gid: String) -> Dictionary:
	var all := get_all_grenades()
	return all.get(gid, all["frag_grenade"])

static func default_grenade_for_perk(perk_id: String) -> String:
	match perk_id:
		"medic": return "med_gas_grenade"
		"pyro": return "thermite_grenade"
		"marksman": return "cryo_grenade"
		"phantom", "berserker", "engineer": return "emp_flash_grenade"
		"strider": return "cryo_grenade"
		_: return "frag_grenade"
