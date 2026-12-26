class_name MetaCatalog
extends RefCounted

## Meta Vault (局外成长研究所) — Zero Overlap with Perk Passives!
##   - 8 Global Account Hardware Modules (baseline HP/Cash/Reload/Ammo/Armor/Speed/Discount/Exchange)
##   - 8 Unique Class Tactical Relics (1 signature mechanic amplifier per class, Lv 0->5 — NO duplicate HP/Cash/Reload!)

const CASH_PER_VAULT_CORE: int = 1000

const GLOBAL_ORDER: Array[String] = [
	"meta_hp",
	"meta_start_cash",
	"meta_reload",
	"meta_reserve_ammo",
	"meta_armor",
	"meta_move_speed",
	"meta_trader_discount",
	"meta_exchange_rate",
]

static func get_global_upgrades() -> Dictionary:
	return {
		"meta_hp": {
			"id": "meta_hp", "name": "体能强化", "desc": "每级 +4 生命上限",
			"max_lv": 10, "base_cost": 1, "cost_step": 1, "per_lv": 4.0, "unit": " HP",
		},
		"meta_start_cash": {
			"id": "meta_start_cash", "name": "军费储备", "desc": "每级开局 +$75 初始现金",
			"max_lv": 10, "base_cost": 1, "cost_step": 1, "per_lv": 75.0, "unit": "$",
		},
		"meta_reload": {
			"id": "meta_reload", "name": "机械熟练", "desc": "每级 +2.5% 换弹速度",
			"max_lv": 10, "base_cost": 2, "cost_step": 1, "per_lv": 0.025, "unit": "%",
		},
		"meta_reserve_ammo": {
			"id": "meta_reserve_ammo", "name": "战术携行具", "desc": "每级 +3% 备弹上限",
			"max_lv": 10, "base_cost": 1, "cost_step": 1, "per_lv": 0.03, "unit": "%",
		},
		"meta_armor": {
			"id": "meta_armor", "name": "复合防弹衣", "desc": "每级 +4 护甲上限 / +5 开局护甲",
			"max_lv": 10, "base_cost": 1, "cost_step": 1, "per_lv": 4.0, "unit": " 护甲",
		},
		"meta_move_speed": {
			"id": "meta_move_speed", "name": "轻量化义体", "desc": "每级 +1.5% 移动速度",
			"max_lv": 10, "base_cost": 2, "cost_step": 1, "per_lv": 0.015, "unit": "%",
		},
		"meta_trader_discount": {
			"id": "meta_trader_discount", "name": "军火商信誉", "desc": "每级 -1.5% 军火与改枪价格",
			"max_lv": 10, "base_cost": 2, "cost_step": 1, "per_lv": 0.015, "unit": "%",
		},
		"meta_exchange_rate": {
			"id": "meta_exchange_rate", "name": "黑市结算汇率", "desc": "每级结算兑换核心 +5%",
			"max_lv": 10, "base_cost": 2, "cost_step": 1, "per_lv": 0.05, "unit": "%",
		},
	}

static func get_class_relics() -> Dictionary:
	return {
		"medic": {
			"name": "纳米催化仪", "icon": "syringe", "max_lv": 5, "base_cost": 2, "cost_step": 2,
			"desc": "每级：呼吸回血启动缩短 -0.25s · 治疗光环稳定度提升",
		},
		"pyro": {
			"name": "热能回收炉", "icon": "mod_barrel", "max_lv": 5, "base_cost": 2, "cost_step": 2,
			"desc": "每级：灼烧持续时间 +10% · 连锁引爆伤害 +10%",
		},
		"breacher": {
			"name": "破门护盾电容", "icon": "armor", "max_lv": 5, "base_cost": 2, "cost_step": 2,
			"desc": "每级：Anarchist 回盾 +1.5 护甲 · 穿甲穿透 +0.3",
		},
		"phantom": {
			"name": "相位反射镜", "icon": "speed", "max_lv": 5, "base_cost": 2, "cost_step": 2,
			"desc": "每级：基础闪避 +1.5% · Overdrive 超频持续 +0.5s",
		},
		"demo": {
			"name": "酒壶稳压阀", "icon": "flask", "max_lv": 5, "base_cost": 2, "cost_step": 2,
			"desc": "每级：Stoic 净化回血率 +4% · 爆炸半径 +6%",
		},
		"marksman": {
			"name": "弹道演算核", "icon": "headshot", "max_lv": 5, "base_cost": 2, "cost_step": 2,
			"desc": "每级：Graze 爆头溅射范围 +0.25m · 专注后坐再 -4%",
		},
		"berserker": {
			"name": "高频震荡刃", "icon": "mod_core", "max_lv": 5, "base_cost": 2, "cost_step": 2,
			"desc": "每级：近战击杀吸血 +1.5 HP · 挥砍攻击距离 +0.16m",
		},
		"freelancer": {
			"name": "全能战术芯片", "icon": "exchange", "max_lv": 5, "base_cost": 2, "cost_step": 2,
			"desc": "每级：跨职武器适配率 +3% · 全武器装填再 +3%",
		},
		"engineer": {
			"name": "量子蓝图核", "icon": "turret", "max_lv": 5, "base_cost": 2, "cost_step": 2,
			"desc": "每级：炮塔伤害 +8% · 炮塔生命与备弹上限 +12%",
		},
		"strider": {
			"name": "霓虹运动手环", "icon": "steps", "max_lv": 5, "base_cost": 2, "cost_step": 2,
			"desc": "每级：基础移速 +3.5% · 步数转化与步威冲击伤害 +15%",
		},
	}

static func get_class_relic(perk_id: String) -> Dictionary:
	var all := get_class_relics()
	return all.get(perk_id, all["medic"])

static func get_upgrade_cost(info: Dictionary, current_lv: int) -> int:
	if current_lv >= int(info.get("max_lv", 10)):
		return 0
	return int(info.get("base_cost", 1)) + current_lv * int(info.get("cost_step", 1))

static func calculate_exchange_cores(cash_amount: int, exchange_meta_lv: int = 0) -> Dictionary:
	var usable_cash: int = maxi(0, cash_amount)
	var base_cores: int = usable_cash / CASH_PER_VAULT_CORE
	var spent_cash: int = base_cores * CASH_PER_VAULT_CORE
	var bonus_ratio: float = float(exchange_meta_lv) * 0.05
	var total_cores: int = int(floor(float(base_cores) * (1.0 + bonus_ratio) + 0.0001))
	return {
		"spent_cash": spent_cash,
		"base_cores": base_cores,
		"bonus_cores": maxi(0, total_cores - base_cores),
		"total_cores": total_cores,
		"remaining_cash": usable_cash - spent_cash,
		"ratio": CASH_PER_VAULT_CORE,
	}
