class_name KillstreakCatalog
extends RefCounted

## Cross-Mode CoD-Style Tactical Support & Consumable WMD Ordinance Registry (V6).
## Purchasable in Trader Pod OR unlocked free via continuous Scorestreak Combo!

const KS_ORDER: Array[String] = [
	"valkyrie_rpg",
	"precision_airstrike",
	"orbital_emp",
	"attack_chopper",
	"orbital_ion",
	"micro_nuke",
]

## Automatic Scorestreak unlock milestones (score -> ks_id)
const SCORESTREAK_MILESTONES: Array[Dictionary] = [
	{"score": 450, "id": "valkyrie_rpg"},
	{"score": 850, "id": "precision_airstrike"},
	{"score": 1350, "id": "attack_chopper"},
	{"score": 2100, "id": "orbital_ion"},
	{"score": 3000, "id": "micro_nuke"},
]

static func get_all() -> Dictionary:
	return {
		"valkyrie_rpg": {
			"id": "valkyrie_rpg",
			"name": "瓦尔基里单兵核弹筒",
			"short": "核弹筒",
			"tier": 1,
			"price": 380,
			"score_req": 450,
			"targeting": "direct_rpg",
			"shots": 2,
			"damage": 1450.0,
			"radius": 11.0,
			"armor_pierce": 0.78,
			"accent": Color(1.0, 0.34, 0.24),
			"icon_svg": "res://assets/ui/support/wmd_valkyrie_rpg.svg",
			"viewmodel_glb": "res://assets/generated/weapons/wpn_valkyrie_rpg.glb",
			"desc": "切出一次性单兵重型发射器（2发温压弹）：11m 超大爆破清屏，对重甲与巨神 Boss 造成 78% 穿甲斩杀伤害！",
		},
		"precision_airstrike": {
			"id": "precision_airstrike",
			"name": "战术强击机定点轰炸",
			"short": "定点轰炸",
			"tier": 2,
			"price": 550,
			"score_req": 850,
			"targeting": "ground_laser",
			"bombs": 5,
			"damage": 820.0,
			"radius": 9.5,
			"armor_pierce": 0.65,
			"accent": Color(1.0, 0.58, 0.16),
			"icon_svg": "res://assets/ui/support/wmd_precision_airstrike.svg",
			"viewmodel_glb": "res://assets/generated/weapons/wpn_laser_designator.glb",
			"desc": "激光标定目标区域，1.1秒后 3D 隐形强击机低空掠过，沿指向线连续投下 5 枚串联高爆航弹地毯式洗地！",
		},
		"orbital_emp": {
			"id": "orbital_emp",
			"name": "天基 EMP 电磁黑幕",
			"short": "EMP黑幕",
			"tier": 2,
			"price": 620,
			"score_req": 950,
			"targeting": "ground_laser",
			"damage": 280.0,
			"radius": 26.0,
			"stun_dur": 5.5,
			"vuln_dur": 10.0,
			"accent": Color(0.72, 0.42, 1.0),
			"icon_svg": "res://assets/ui/support/wmd_orbital_emp.svg",
			"viewmodel_glb": "res://assets/generated/weapons/wpn_laser_designator.glb",
			"desc": "释放 26m 巨型电磁穹顶：瞬间瘫痪范围内杂兵 5.5 秒、破除隐身并永久剥离 70% 护甲，Boss 附加 10 秒 +50% 易伤！",
		},
		"attack_chopper": {
			"id": "attack_chopper",
			"name": "重装武装直升机支援",
			"short": "武直支援",
			"tier": 3,
			"price": 780,
			"score_req": 1350,
			"targeting": "instant",
			"duration": 25.0,
			"cannon_dmg": 115.0,
			"rocket_dmg": 520.0,
			"accent": Color(0.22, 0.86, 1.0),
			"icon_svg": "res://assets/ui/support/wmd_attack_chopper.svg",
			"viewmodel_glb": "res://assets/generated/weapons/wpn_laser_designator.glb",
			"desc": "呼叫 3D 武装直升机入场盘旋 25 秒：自主锁定密集敌潮倾泻 30mm 机炮弹幕，并定期齐射九头蛇高爆火箭弹！",
		},
		"orbital_ion": {
			"id": "orbital_ion",
			"name": "黎明之锤·轨道离子炮",
			"short": "离子光柱",
			"tier": 4,
			"price": 980,
			"score_req": 2100,
			"targeting": "ground_laser",
			"duration": 5.5,
			"dps": 680.0,
			"radius": 6.5,
			"armor_pierce": 0.82,
			"accent": Color(0.18, 0.96, 1.0),
			"icon_svg": "res://assets/ui/support/wmd_orbital_ion.svg",
			"viewmodel_glb": "res://assets/generated/weapons/wpn_laser_designator.glb",
			"desc": "天空垂下 6.5m 粗毁灭蓝白离子光柱持续 5.5 秒，并实时追踪你的准星扫射地面，杂兵瞬间汽化、Boss 疯狂融毁！",
		},
		"micro_nuke": {
			"id": "micro_nuke",
			"name": "战术微核清场弹",
			"short": "战术微核",
			"tier": 5,
			"price": 1450,
			"score_req": 3000,
			"targeting": "instant",
			"delay": 2.4,
			"flat_damage": 2200.0,
			"boss_pct": 0.35,
			"accent": Color(1.0, 0.84, 0.24),
			"icon_svg": "res://assets/ui/support/wmd_micro_nuke.svg",
			"viewmodel_glb": "res://assets/generated/weapons/wpn_laser_designator.glb",
			"desc": "防线终极底牌：2.4秒防空警报后引爆全图蘑菇云，清空全屏杂兵、直接削减 Boss 35% 最大生命并赋予 8 秒极速狂飙！",
		},
	}

static func get_item(ks_id: String) -> Dictionary:
	var all := get_all()
	return all.get(ks_id, all["valkyrie_rpg"])
