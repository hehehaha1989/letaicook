class_name TowerCatalog
extends RefCounted

## 6 Force-Multiplier Support Towers for Aegis TD (Kingdom Rush T1->T3 Branching + Bloons Targeting).
## Designed to amplify player gunplay (slow/brittle, armor shred, vortex grouping, player ammo/buff aura,
## leak cleanup, cross-lane AA missiles) rather than stealing the FPS spotlight.

const TOWER_ORDER: Array[String] = [
	"pulse",
	"cryo",
	"arc",
	"beacon",
	"vortex",
	"mortar",
]

const TARGET_MODES: Array[String] = ["first", "strong", "close", "fast"]
const TARGET_MODE_LABELS: Dictionary = {
	"first": "最靠前 First",
	"strong": "血最厚 Strong",
	"close": "最近 Close",
	"fast": "高速/防空 Fast",
}

static func get_all() -> Dictionary:
	return {
		"pulse": {
			"id": "pulse",
			"name": "脉冲补刀哨塔",
			"short": "脉冲塔",
			"role_tag": "清杂防漏",
			"accent": Color(1.0, 0.62, 0.16),
			"base_cost": 160,
			"upgrade_costs": [220, 360],
			"range": 22.0,
			"fire_rate": 6.5,
			"damage": 24.0,
			"armor_pierce": 0.15,
			"can_hit_air": true,
			"base_glb": "res://assets/generated/towers/tower_pulse_base.glb",
			"head_glb": "res://assets/generated/towers/tower_pulse_head.glb",
			"icon_svg": "res://assets/ui/towers/tower_pulse.svg",
			"desc": "高射速精准补刀哨塔：专收残血微核与漏网高速单位，可对空拦截，为你守住最后防线。",
			"branches": {
				"a": {
					"id": "gatling", "name": "双联加特林风暴",
					"desc": "射速翻倍至 14/s，弹幕洗地彻底锁死微核蜂群。",
					"fire_rate_mult": 2.15, "dmg_mult": 1.15, "range_bonus": 2.5,
				},
				"b": {
					"id": "rail_pierce", "name": "贯穿磁轨补刀炮",
					"desc": "发射高穿甲贯穿射线，一发同时穿透直线上 4 台敌机！",
					"fire_rate_mult": 0.55, "dmg_mult": 3.4, "armor_pierce": 0.70, "pierce_count": 4, "range_bonus": 6.0,
				},
			},
		},
		"cryo": {
			"id": "cryo",
			"name": "液氮脆化力场塔",
			"short": "液氮塔",
			"role_tag": "减速+脆化",
			"accent": Color(0.22, 0.86, 1.0),
			"base_cost": 200,
			"upgrade_costs": [240, 380],
			"range": 15.5,
			"fire_rate": 1.25,
			"damage": 18.0,
			"slow_ratio": 0.48,
			"brittle_bonus": 0.35,
			"can_hit_air": true,
			"base_glb": "res://assets/generated/towers/tower_cryo_base.glb",
			"head_glb": "res://assets/generated/towers/tower_cryo_head.glb",
			"icon_svg": "res://assets/ui/towers/tower_cryo.svg",
			"desc": "大范围低温脉冲令怪群减速 48% 并附加「脆化」（受玩家子弹伤害 +35%），让你轻松爆头收割！",
			"branches": {
				"a": {
					"id": "absolute_zero", "name": "绝对零度碎冰环",
					"desc": "减速升至 65% 并周期冻结 1.4s，被击杀时引发 5m 碎冰连锁爆破！",
					"slow_ratio": 0.65, "freeze_dur": 1.4, "shatter_dmg": 140.0, "range_bonus": 3.5,
				},
				"b": {
					"id": "weakspot_amp", "name": "过冷弱点增幅塔",
					"desc": "脆化增伤跃升至 +65% 且额外赋予敌机受爆头倍率放大！",
					"slow_ratio": 0.52, "brittle_bonus": 0.65, "range_bonus": 4.5,
				},
			},
		},
		"arc": {
			"id": "arc",
			"name": "电弧破甲线圈",
			"short": "电弧塔",
			"role_tag": "破甲+反隐",
			"accent": Color(0.72, 0.44, 1.0),
			"base_cost": 220,
			"upgrade_costs": [260, 400],
			"range": 19.0,
			"fire_rate": 1.8,
			"damage": 42.0,
			"chain_count": 3,
			"armor_shred": 0.55,
			"can_hit_air": true,
			"base_glb": "res://assets/generated/towers/tower_arc_base.glb",
			"head_glb": "res://assets/generated/towers/tower_arc_head.glb",
			"icon_svg": "res://assets/ui/towers/tower_arc.svg",
			"desc": "链式闪电跳跃 3 名敌人，剥离 55% 护甲抗性并显形潜行机，专克重甲与分裂母舰！",
			"branches": {
				"a": {
					"id": "tesla_grid", "name": "特斯拉高压电网",
					"desc": "闪电链跳增至 6 名目标并周期在邻近电塔间拉起高压电弧，持续灼伤过路怪潮！",
					"chain_count": 6, "dmg_mult": 1.65, "armor_shred": 0.70, "range_bonus": 3.0,
				},
				"b": {
					"id": "emp_breaker", "name": "EMP 过载破盾信标",
					"desc": "剥甲升至 85% + 每次命中施加 0.8s 强硬直，直接打断高速突防与重甲冲锋！",
					"chain_count": 4, "armor_shred": 0.85, "stagger_dur": 0.85, "range_bonus": 4.0,
				},
			},
		},
		"beacon": {
			"id": "beacon",
			"name": "纳米补给共振塔",
			"short": "补给塔",
			"role_tag": "玩家光环+印钞",
			"accent": Color(0.18, 0.96, 0.64),
			"base_cost": 210,
			"upgrade_costs": [260, 420],
			"range": 17.5,
			"fire_rate": 0.5,
			"damage": 0.0,
			"aura_fire_rate": 0.22,
			"aura_heal_hps": 9.0,
			"aura_bounty_bonus": 0.20,
			"can_hit_air": false,
			"base_glb": "res://assets/generated/towers/tower_beacon_base.glb",
			"head_glb": "res://assets/generated/towers/tower_beacon_head.glb",
			"icon_svg": "res://assets/ui/towers/tower_beacon.svg",
			"desc": "FPS 塔防专属外挂：站进光环获得 +22% 射速/换弹、每秒回血回甲并持续补备弹，击杀额外 +20% 现金！",
			"branches": {
				"a": {
					"id": "ammo_overclock", "name": "无限弹链超频站",
					"desc": "光环内 +35% 射速、40% 概率不耗弹匣并每秒 +4% Overclock 充能，化身人形机枪！",
					"aura_fire_rate": 0.35, "ammo_save_chance": 0.40, "oc_per_sec": 4.0, "range_bonus": 5.0,
				},
				"b": {
					"id": "quantum_mint", "name": "量子印钞雷达",
					"desc": "每波结束派发 +$350 分红，全图购买战略大杀器 (WMD) 永久享 75 折！",
					"wave_cash_bonus": 350, "wmd_discount": 0.25, "aura_bounty_bonus": 0.35, "range_bonus": 4.0,
				},
			},
		},
		"vortex": {
			"id": "vortex",
			"name": "重力奇点聚怪塔",
			"short": "聚怪塔",
			"role_tag": "黑洞聚堆",
			"accent": Color(1.0, 0.26, 0.72),
			"base_cost": 240,
			"upgrade_costs": [280, 430],
			"range": 16.5,
			"fire_rate": 0.42,
			"damage": 26.0,
			"pull_radius": 9.5,
			"pull_strength": 6.8,
			"can_hit_air": true,
			"base_glb": "res://assets/generated/towers/tower_vortex_base.glb",
			"head_glb": "res://assets/generated/towers/tower_vortex_head.glb",
			"icon_svg": "res://assets/ui/towers/tower_vortex.svg",
			"desc": "周期生成重力奇点将 9.5m 内蜂群强行拉扯聚成一团球，留给你用霰弹/火神/核弹筒一发全清！",
			"branches": {
				"a": {
					"id": "collapse_core", "name": "奇点坍缩黑洞",
					"desc": "聚怪半径扩至 13m，牵引结束触发高爆内爆与 1.8s 群体眩晕！",
					"pull_radius": 13.0, "implode_dmg": 195.0, "stagger_dur": 1.8, "range_bonus": 3.0,
				},
				"b": {
					"id": "stasis_barrier", "name": "硬光能量拦截墙",
					"desc": "KR 兵营变体：周期展开硬光力场原地强锁前排敌潮 2.4s，彻底卡死冲锋路线！",
					"pull_radius": 10.5, "root_dur": 2.4, "dmg_mult": 1.5, "range_bonus": 3.5,
				},
			},
		},
		"mortar": {
			"id": "mortar",
			"name": "跨线重型导弹巢",
			"short": "导弹巢",
			"role_tag": "超远跨线+防空",
			"accent": Color(1.0, 0.42, 0.14),
			"base_cost": 260,
			"upgrade_costs": [300, 460],
			"range": 44.0,
			"fire_rate": 0.48,
			"damage": 145.0,
			"blast_radius": 5.5,
			"can_hit_air": true,
			"base_glb": "res://assets/generated/towers/tower_mortar_base.glb",
			"head_glb": "res://assets/generated/towers/tower_mortar_head.glb",
			"icon_svg": "res://assets/ui/towers/tower_mortar.svg",
			"desc": "44m 超视距跨线支援火力：你在 A 线血战时自动轰炸 B 线密集敌潮，带震撼抛物线尾焰与溅射！",
			"branches": {
				"a": {
					"id": "thermite_cluster", "name": "铝热集束迫击炮",
					"desc": "爆炸半径扩至 8.5m 并留存 5s 铝热火池持续灼烧，封锁整个咽喉弯道！",
					"blast_radius": 8.5, "dmg_mult": 1.65, "burn_dps": 42.0, "range_bonus": 8.0,
				},
				"b": {
					"id": "swarm_aa", "name": "蜂群追踪导弹阵",
					"desc": "单轮齐射 4 枚高速追踪微型导弹，对空中悬浮机与 Boss 造成 +45% 斩杀伤！",
					"salvo_count": 4, "dmg_mult": 0.72, "air_boss_bonus": 1.45, "fire_rate_mult": 1.25, "range_bonus": 10.0,
				},
			},
		},
	}

static func get_tower(tid: String) -> Dictionary:
	var all := get_all()
	return all.get(tid, all["pulse"])

static func resolve_tower_stats(tid: String, level: int, branch_key: String = "") -> Dictionary:
	var base := get_tower(tid).duplicate(true)
	var lv := clampi(level, 1, 3)
	var lv_dmg := 1.0 + float(lv - 1) * 0.45
	var lv_rate := 1.0 + float(lv - 1) * 0.18
	var lv_rng := float(lv - 1) * 2.2
	base["level"] = lv
	base["branch_key"] = branch_key
	base["branch_name"] = ""
	base["damage"] = float(base.get("damage", 0.0)) * lv_dmg
	base["fire_rate"] = float(base.get("fire_rate", 1.0)) * lv_rate
	base["range"] = float(base.get("range", 18.0)) + lv_rng
	if base.has("slow_ratio"):
		base["slow_ratio"] = minf(0.60, float(base["slow_ratio"]) + float(lv - 1) * 0.06)
	if base.has("brittle_bonus"):
		base["brittle_bonus"] = float(base["brittle_bonus"]) + float(lv - 1) * 0.10
	if base.has("armor_shred"):
		base["armor_shred"] = minf(0.75, float(base["armor_shred"]) + float(lv - 1) * 0.10)
	if base.has("aura_fire_rate"):
		base["aura_fire_rate"] = float(base["aura_fire_rate"]) + float(lv - 1) * 0.06
	if base.has("aura_heal_hps"):
		base["aura_heal_hps"] = float(base["aura_heal_hps"]) + float(lv - 1) * 4.0

	if lv >= 3 and branch_key != "" and base.get("branches", {}).has(branch_key):
		var br: Dictionary = base["branches"][branch_key]
		base["branch_name"] = String(br.get("name", ""))
		if br.has("dmg_mult"):
			base["damage"] = float(base["damage"]) * float(br["dmg_mult"])
		if br.has("fire_rate_mult"):
			base["fire_rate"] = float(base["fire_rate"]) * float(br["fire_rate_mult"])
		if br.has("range_bonus"):
			base["range"] = float(base["range"]) + float(br["range_bonus"])
		for k in ["armor_pierce", "pierce_count", "slow_ratio", "freeze_dur", "shatter_dmg",
			"brittle_bonus", "chain_count", "armor_shred", "stagger_dur", "aura_fire_rate",
			"ammo_save_chance", "oc_per_sec", "wave_cash_bonus", "wmd_discount", "aura_bounty_bonus",
			"pull_radius", "implode_dmg", "root_dur", "blast_radius", "burn_dps", "salvo_count", "air_boss_bonus"]:
			if br.has(k):
				base[k] = br[k]
	return base

static func get_upgrade_cost(tid: String, cur_level: int) -> int:
	var t := get_tower(tid)
	var costs: Array = t.get("upgrade_costs", [220, 360])
	if cur_level == 1:
		return int(costs[0])
	elif cur_level == 2:
		return int(costs[1])
	return 0
