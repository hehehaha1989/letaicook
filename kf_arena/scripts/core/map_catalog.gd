class_name MapCatalog
extends RefCounted

## Data-Driven Multi-Arena Registry (V5):
## 3 large-scale 3D arenas with distinct dimensions, verticality, lighting moods,
## interactive jump pads, directional breach sectors & SVG tactical blueprints.

const MAP_ORDER: Array[String] = [
	"foundry_atrium",
	"cryo_vault",
	"skybridge_transit",
	"aegis_conduit",
]

static func get_all_maps() -> Dictionary:
	return {
		"foundry_atrium": {
			"id": "foundry_atrium",
			"name": "熔炉中庭·扩建版",
			"name_en": "THERMAL FOUNDRY EXPANSION",
			"size_label": "84×84m 双层中庭",
			"accent": Color(1.0, 0.58, 0.16),
			"tags": ["84×84m (2.25×扩建)", "东西双高台+天桥", "2 动能弹射垫 · 8 闸门"],
			"desc": "大幅扩建的工业聚变中庭：双侧二层高架走廊由北侧跨桥贯通，适合炮塔十字火力网与立体拉扯。",
			"shell_glb": "res://assets/generated/map/arena_shell.glb",
			"props_glb": "res://assets/generated/map/arena_cover_props.glb",
			"layout_json": "res://assets/generated/map/arena_layout_foundry_atrium.json",
			"blueprint_svg": "res://assets/ui/maps/map_foundry_atrium.svg",
		},
		"cryo_vault": {
			"id": "cryo_vault",
			"name": "零度冷库枢纽",
			"name_en": "CRYO-CORE VAULT",
			"size_label": "92×92m 四角高台",
			"accent": Color(0.22, 0.86, 1.0),
			"tags": ["92×92m 超大冰库", "4 独立四角二层阁楼", "4 弹射垫 · 8 闸门"],
			"desc": "极寒液氮储存中心：中央巨型冷冻塔配四角高架阁楼与四向弹射垫，视野通透，极度适合神射与暴走拉扯。",
			"shell_glb": "res://assets/generated/map/map_cryo_vault_shell.glb",
			"props_glb": "res://assets/generated/map/map_cryo_vault_props.glb",
			"layout_json": "res://assets/generated/map/arena_layout_cryo_vault.json",
			"blueprint_svg": "res://assets/ui/maps/map_cryo_vault.svg",
		},
		"skybridge_transit": {
			"id": "skybridge_transit",
			"name": "高空磁轨枢纽",
			"name_en": "SKYBRIDGE RAIL TERMINAL",
			"size_label": "108×68m 磁轨站台",
			"accent": Color(0.74, 0.44, 1.0),
			"tags": ["108×68m 狭长车站", "4 停靠磁轨列车掩体", "中央高架大厅 · 3 弹射垫"],
			"desc": "黄昏高空磁悬浮车站：超长东西双轨配四节列车掩体与中央高架站厅，兼顾百米冲刺长廊与咽喉堡垒阵地。",
			"shell_glb": "res://assets/generated/map/map_skybridge_transit_shell.glb",
			"props_glb": "res://assets/generated/map/map_skybridge_transit_props.glb",
			"layout_json": "res://assets/generated/map/arena_layout_skybridge_transit.json",
			"blueprint_svg": "res://assets/ui/maps/map_skybridge_transit.svg",
		},
		"aegis_conduit": {
			"id": "aegis_conduit",
			"name": "圣盾核心走廊 · 塔防防线",
			"name_en": "AEGIS CONDUIT TD",
			"size_label": "116×72m 双线塔防",
			"is_td_map": true,
			"accent": Color(0.18, 0.92, 1.0),
			"tags": ["116×72m 双兵线汇流", "14 战略基座 · 6 辅助塔", "高架狙击桥 · 4 弹射垫"],
			"desc": "专署第一人称塔防防线：双侧 S 弯兵线汇入中央咽喉直逼圣盾聚变核心，配备 14 座固定基座与高架狙击天桥，尽情突突突并呼叫毁灭级火力支援！",
			"shell_glb": "res://assets/generated/map/map_aegis_conduit_shell.glb",
			"props_glb": "res://assets/generated/map/map_aegis_conduit_props.glb",
			"layout_json": "res://assets/generated/map/arena_layout_aegis_conduit.json",
			"blueprint_svg": "res://assets/ui/maps/map_aegis_conduit.svg",
		},
	}

static func get_map(map_id: String) -> Dictionary:
	var all := get_all_maps()
	return all.get(map_id, all["foundry_atrium"])
