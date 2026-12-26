class_name WeaponCatalog
extends RefCounted

## All 24 weapons across 7 categories (sidearm, smg, ar, shotgun, sniper, launcher, melee)
## + 4 Gunsmith Upgrade Tracks (Lv 0->3) + 5 Specialized Conversion Kits!
## Also implements Freelancer Hybrid Mastery (sitting cleanly between Specialist & Off-Perk!).

const WEAPON_ORDER: Array[String] = [
	# Signature starters (10)
	"med_dart_pistol",
	"hand_flamer",
	"pocket_shotgun",
	"twin_tactical_pistols",
	"micro_grenade_pistol",
	"heavy_revolver",
	"katana_blade",
	"tactical_carbine_pistol",
	"rivet_wrench_gun",
	"selfie_power_stick",
	# Extra sidearms (2)
	"desert_cannon",
	"auto_machine_pistol",
	# SMGs (2)
	"vector_smg",
	"med_smg",
	# Assault Rifles, Arc Rifle & LMG (5)
	"tactical_ar",
	"incendiary_carbine",
	"arc_tesla_rifle",
	"smart_pulse_lmg",
	"boombox_woofer",
	# Shotguns (2)
	"pump_shotgun",
	"auto_shotgun",
	# Sniper / DMR (2)
	"rail_sniper",
	"dmr_marksman",
	# Melee Primary & Special (2)
	"fire_axe",
	"industrial_chainsaw",
	# Special Heavy Launchers & Minigun (3)
	"rpg_launcher",
	"plasma_cryo_cannon",
	"rotary_minigun",
]

const MOD_TRACKS: Dictionary = {
	"barrel": {"name": "枪管/刃口强化", "desc": "每级 +10% 伤害 · +10% 射程", "base_price": 320, "step": 220, "max_lv": 3},
	"magazine": {"name": "扩容弹匣/动力", "desc": "每级 +18% 弹匣容量 · +12% 备弹 · +8% 装填", "base_price": 280, "step": 200, "max_lv": 3},
	"optic": {"name": "精密瞄具/平衡", "desc": "每级 -16% 散布与后坐 · +10% 爆头倍率", "base_price": 300, "step": 210, "max_lv": 3},
	"core_mod": {"name": "机核超频模组", "desc": "每级 +12% 射速/攻速 · +0.6 穿透 / +12% 半径", "base_price": 420, "step": 280, "max_lv": 3},
}

const CONVERSION_KIT_ORDER: Array[String] = [
	"standard",
	"incendiary_kit",
	"vampiric_kit",
	"pierce_kit",
	"overclock_kit",
]

const CONVERSION_KITS: Dictionary = {
	"standard": {
		"id": "standard", "name": "原厂制式", "price": 0, "color": Color(0.62, 0.70, 0.80),
		"desc": "标准出厂配置，无额外特化词条。",
	},
	"incendiary_kit": {
		"id": "incendiary_kit", "name": "龙息燃烧套件", "price": 450, "color": Color(1.0, 0.44, 0.14),
		"desc": "附加 +14 灼烧 DPS，令任意武器都能点燃机核！",
	},
	"vampiric_kit": {
		"id": "vampiric_kit", "name": "纳米吸血套件", "price": 520, "color": Color(0.18, 0.94, 0.64),
		"desc": "击杀回复 +4 HP 与 +3 护甲，续航神器。",
	},
	"pierce_kit": {
		"id": "pierce_kit", "name": "钨芯穿甲套件", "price": 480, "color": Color(0.95, 0.76, 0.24),
		"desc": "穿透 +2.0 且额外无视 25% 重甲/Boss 减伤。",
	},
	"overclock_kit": {
		"id": "overclock_kit", "name": "超频加速套件", "price": 500, "color": Color(0.24, 0.86, 1.0),
		"desc": "射速/攻速 +15%，击杀 Overclock 充能再 +25%。",
	},
}

static func get_all_weapons() -> Dictionary:
	return {
		"med_dart_pistol": {
			"id": "med_dart_pistol", "name": "纳米医疗镖枪", "category": "sidearm", "slot": "secondary",
			"price": 350, "ammo_price": 30, "damage": 26.0, "fire_rate": 4.2, "mag_size": 15, "max_reserve": 120,
			"reload_time": 1.35, "pellets": 1, "spread_deg": 1.2, "recoil_pitch": 1.1, "headshot_mult": 1.65,
			"range": 48.0, "penetration": 0.0, "fire_mode": "hitscan", "alt_fire": "heal_dart",
			"heal_amount": 38.0, "heal_cooldown": 2.4, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["medic"], "signature_perk": "medic",
			"off_perk_penalties": {"heal_mult": 0.32, "heal_cd_mult": 2.8, "note": "非医疗：治疗量仅32%，充能慢2.8倍"},
			"desc": "医疗官专属副手；右键发射纳米治疗镖形成范围治疗波。",
		},
		"hand_flamer": {
			"id": "hand_flamer", "name": "手持熔火喷射器", "category": "sidearm", "slot": "secondary",
			"price": 400, "ammo_price": 42, "damage": 16.0, "fire_rate": 10.5, "mag_size": 45, "max_reserve": 270,
			"reload_time": 1.9, "pellets": 1, "spread_deg": 5.5, "recoil_pitch": 0.35, "headshot_mult": 1.0,
			"range": 13.0, "penetration": 2.0, "fire_mode": "flame", "alt_fire": "none",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 18.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["pyro"], "signature_perk": "pyro",
			"off_perk_penalties": {"dmg_mult": 0.55, "range_mult": 0.50, "burn_mult": 0.45, "note": "非纵火：伤害55%、射程减半、无余火"},
			"desc": "纵火者专属副手；喷射高温熔火点燃机核并触发回血虹吸。",
		},
		"pocket_shotgun": {
			"id": "pocket_shotgun", "name": "袖珍破门短喷", "category": "sidearm", "slot": "secondary",
			"price": 420, "ammo_price": 38, "damage": 14.0, "fire_rate": 2.1, "mag_size": 4, "max_reserve": 44,
			"reload_time": 1.6, "pellets": 8, "spread_deg": 6.2, "recoil_pitch": 3.4, "headshot_mult": 1.35,
			"range": 18.0, "penetration": 1.5, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["breacher"], "signature_perk": "breacher",
			"off_perk_penalties": {"dmg_mult": 0.55, "range_mult": 0.42, "reload_mult": 2.0, "spread_mult": 1.9, "note": "非破门：伤害55%、射程42%、换弹慢2倍"},
			"desc": "破门重锤专属副手；高破甲近战爆发并触发护甲闸门。",
		},
		"twin_tactical_pistols": {
			"id": "twin_tactical_pistols", "name": "双持战术手枪", "category": "sidearm", "slot": "secondary",
			"price": 450, "ammo_price": 36, "damage": 31.0, "fire_rate": 7.5, "mag_size": 24, "max_reserve": 168,
			"reload_time": 1.55, "pellets": 1, "spread_deg": 2.2, "recoil_pitch": 1.35, "headshot_mult": 1.85,
			"range": 52.0, "penetration": 0.5, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["phantom"], "signature_perk": "phantom",
			"off_perk_penalties": {"hs_mult_factor": 0.65, "reload_mult": 1.35, "note": "非游侠：爆头倍率65%，无爆头叠层"},
			"desc": "幻影游侠专属副手；超高射速双枪，配合爆头叠层清场。",
		},
		"micro_grenade_pistol": {
			"id": "micro_grenade_pistol", "name": "微型榴弹手枪", "category": "sidearm", "slot": "secondary",
			"price": 480, "ammo_price": 55, "damage": 135.0, "fire_rate": 1.1, "mag_size": 2, "max_reserve": 24,
			"reload_time": 1.75, "pellets": 1, "spread_deg": 1.4, "recoil_pitch": 3.0, "headshot_mult": 1.15,
			"range": 42.0, "penetration": 0.0, "fire_mode": "projectile_explosive", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 4.8, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["demo"], "signature_perk": "demo",
			"off_perk_penalties": {"dmg_mult": 0.55, "radius_mult": 0.45, "reload_mult": 1.9, "note": "非爆破：伤害55%、半径45%、换弹慢1.9倍"},
			"desc": "爆破工兵专属副手；紧凑型高爆榴弹，群体破甲利器。",
		},
		"heavy_revolver": {
			"id": "heavy_revolver", "name": "重型战术左轮", "category": "sidearm", "slot": "secondary",
			"price": 460, "ammo_price": 42, "damage": 88.0, "fire_rate": 2.4, "mag_size": 6, "max_reserve": 54,
			"reload_time": 1.75, "pellets": 1, "spread_deg": 0.7, "recoil_pitch": 3.6, "headshot_mult": 2.25,
			"range": 75.0, "penetration": 1.5, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["marksman"], "signature_perk": "marksman",
			"off_perk_penalties": {"hs_mult_factor": 0.62, "reload_mult": 1.65, "note": "非神射：爆头倍率62%、换弹慢1.65倍"},
			"desc": "神射手专属副手；极高爆头倍率并触发 Graze 范围溅射。",
		},
		"katana_blade": {
			"id": "katana_blade", "name": "高频离子武士刀", "category": "melee", "slot": "secondary",
			"price": 460, "ammo_price": 0, "damage": 92.0, "fire_rate": 2.5, "mag_size": 1, "max_reserve": 1,
			"reload_time": 0.5, "pellets": 1, "spread_deg": 0.0, "recoil_pitch": 0.4, "headshot_mult": 1.75,
			"range": 3.6, "penetration": 4.0, "fire_mode": "melee_slash", "alt_fire": "melee_parry",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["berserker"], "signature_perk": "berserker",
			"off_perk_penalties": {"dmg_mult": 0.58, "fr_mult": 0.68, "note": "非狂战：伤害58%、挥砍慢32%、无嗜血"},
			"desc": "狂战刀锋专属利刃；左键广角横斩多人，右键格挡减伤 65%！",
		},
		"tactical_carbine_pistol": {
			"id": "tactical_carbine_pistol", "name": "全能脉冲战术枪", "category": "sidearm", "slot": "secondary",
			"price": 440, "ammo_price": 34, "damage": 38.0, "fire_rate": 5.6, "mag_size": 20, "max_reserve": 160,
			"reload_time": 1.35, "pellets": 1, "spread_deg": 1.0, "recoil_pitch": 1.2, "headshot_mult": 1.85,
			"range": 58.0, "penetration": 1.0, "fire_mode": "hitscan", "alt_fire": "heal_dart",
			"heal_amount": 22.0, "heal_cooldown": 5.5, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["freelancer"], "signature_perk": "freelancer",
			"off_perk_penalties": {"dmg_mult": 0.78, "heal_mult": 0.50, "note": "非佣兵：伤害78%、微针自疗减半"},
			"desc": "自由佣兵专属副手；高精度速射且右键自带微针应急自疗。",
		},
		"rivet_wrench_gun": {
			"id": "rivet_wrench_gun", "name": "气动铆钉扳手枪", "category": "sidearm", "slot": "secondary",
			"price": 450, "ammo_price": 36, "damage": 56.0, "fire_rate": 3.4, "mag_size": 12, "max_reserve": 108,
			"reload_time": 1.45, "pellets": 1, "spread_deg": 1.1, "recoil_pitch": 1.6, "headshot_mult": 1.85,
			"range": 54.0, "penetration": 1.6, "fire_mode": "hitscan", "alt_fire": "turret_link",
			"heal_amount": 0.0, "heal_cooldown": 1.5, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["engineer"], "signature_perk": "engineer",
			"off_perk_penalties": {"dmg_mult": 0.60, "reload_mult": 1.50, "note": "非机工：铆钉伤害60%、换弹慢1.5倍、无法远程超频炮塔"},
			"desc": "堡垒机工专属副手；高穿甲重型铆钉，右键发射纳米光束修理/超频炮塔或标记集火目标！",
		},
		"selfie_power_stick": {
			"id": "selfie_power_stick", "name": "钛合金补光自拍杆", "category": "sidearm", "slot": "secondary",
			"price": 420, "ammo_price": 24, "damage": 48.0, "fire_rate": 4.8, "mag_size": 18, "max_reserve": 180,
			"reload_time": 1.15, "pellets": 1, "spread_deg": 1.4, "recoil_pitch": 0.55, "headshot_mult": 1.80,
			"range": 42.0, "penetration": 1.2, "fire_mode": "kinetic_flash", "alt_fire": "stride_burst",
			"heal_amount": 0.0, "heal_cooldown": 3.0, "blast_radius": 4.5, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["strider"], "signature_perk": "strider",
			"off_perk_penalties": {"dmg_mult": 0.55, "fr_mult": 0.72, "note": "非暴走：伤害55%、射速慢28%、无步数增幅与闪光爆破"},
			"desc": "暴走万步王专属【打破世界观】神兵！射出炫目补光脉冲并随移速增伤；右键消耗 80 步引爆 360° 朋友圈闪光波！",
		},
		"smart_pulse_lmg": {
			"id": "smart_pulse_lmg", "name": "智能协同轻机枪", "category": "ar", "slot": "primary",
			"price": 1680, "ammo_price": 72, "damage": 35.0, "fire_rate": 11.4, "mag_size": 60, "max_reserve": 360,
			"reload_time": 2.35, "pellets": 1, "spread_deg": 1.85, "recoil_pitch": 0.92, "headshot_mult": 1.75,
			"range": 68.0, "penetration": 1.4, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["engineer", "breacher"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "60 发弹鼓战术轻机枪，每次击杀为周围友方炮塔补充弹药并延长超频时间！",
		},
		"boombox_woofer": {
			"id": "boombox_woofer", "name": "广场舞低音炮", "category": "ar", "slot": "primary",
			"price": 1560, "ammo_price": 62, "damage": 84.0, "fire_rate": 2.8, "mag_size": 16, "max_reserve": 128,
			"reload_time": 1.75, "pellets": 1, "spread_deg": 2.4, "recoil_pitch": 1.2, "headshot_mult": 1.45,
			"range": 34.0, "penetration": 5.0, "fire_mode": "sonic_wave", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 4.2, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["strider", "demo"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "【打破世界观】80年代复古霓虹录音机！轰出 4.2m 穿透型广场舞重低音声波，震晕机核并随你的移动速度增伤！",
		},
		"desert_cannon": {
			"id": "desert_cannon", "name": "赤隼大口径手炮", "category": "sidearm", "slot": "secondary",
			"price": 880, "ammo_price": 56, "damage": 112.0, "fire_rate": 2.8, "mag_size": 7, "max_reserve": 63,
			"reload_time": 1.65, "pellets": 1, "spread_deg": 1.0, "recoil_pitch": 4.0, "headshot_mult": 2.1,
			"range": 68.0, "penetration": 1.8, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["phantom", "marksman"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "通用大口径手炮，中近距离一枪穿透轻甲机核。",
		},
		"auto_machine_pistol": {
			"id": "auto_machine_pistol", "name": "消音冲锋手枪", "category": "sidearm", "slot": "secondary",
			"price": 760, "ammo_price": 46, "damage": 24.0, "fire_rate": 13.0, "mag_size": 30, "max_reserve": 210,
			"reload_time": 1.45, "pellets": 1, "spread_deg": 2.8, "recoil_pitch": 0.95, "headshot_mult": 1.6,
			"range": 38.0, "penetration": 0.4, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["phantom", "medic"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "高射速副手，贴身防卫与快速清扫小型蜘蛛机核。",
		},
		"vector_smg": {
			"id": "vector_smg", "name": "矢量脉冲冲锋枪", "category": "smg", "slot": "primary",
			"price": 1150, "ammo_price": 52, "damage": 27.0, "fire_rate": 14.5, "mag_size": 36, "max_reserve": 288,
			"reload_time": 1.5, "pellets": 1, "spread_deg": 2.1, "recoil_pitch": 0.72, "headshot_mult": 1.65,
			"range": 42.0, "penetration": 0.6, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["phantom", "medic"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "超高射速稳定冲锋枪，倾泻弹雨瞬间融化中甲单位。",
		},
		"med_smg": {
			"id": "med_smg", "name": "圣愈医疗冲锋枪", "category": "smg", "slot": "primary",
			"price": 1280, "ammo_price": 54, "damage": 25.0, "fire_rate": 11.2, "mag_size": 38, "max_reserve": 304,
			"reload_time": 1.55, "pellets": 1, "spread_deg": 1.9, "recoil_pitch": 0.78, "headshot_mult": 1.6,
			"range": 46.0, "penetration": 0.5, "fire_mode": "hitscan", "alt_fire": "heal_dart",
			"heal_amount": 44.0, "heal_cooldown": 2.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["medic"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "主手级医疗冲锋枪，兼具压制火力与高速右键治疗镖。",
		},
		"tactical_ar": {
			"id": "tactical_ar", "name": "苍穹突击步枪", "category": "ar", "slot": "primary",
			"price": 1350, "ammo_price": 60, "damage": 42.0, "fire_rate": 9.2, "mag_size": 32, "max_reserve": 256,
			"reload_time": 1.7, "pellets": 1, "spread_deg": 1.35, "recoil_pitch": 1.05, "headshot_mult": 1.85,
			"range": 68.0, "penetration": 1.0, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["medic", "marksman"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "全能主力步枪，精准度与穿透力均衡。",
		},
		"incendiary_carbine": {
			"id": "incendiary_carbine", "name": "熔核燃烧卡宾枪", "category": "ar", "slot": "primary",
			"price": 1480, "ammo_price": 68, "damage": 38.0, "fire_rate": 8.6, "mag_size": 30, "max_reserve": 240,
			"reload_time": 1.8, "pellets": 1, "spread_deg": 1.6, "recoil_pitch": 1.15, "headshot_mult": 1.7,
			"range": 58.0, "penetration": 1.0, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 16.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["pyro"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "每发子弹附带铝热灼烧，中远距离点燃整片机核群。",
		},
		"arc_tesla_rifle": {
			"id": "arc_tesla_rifle", "name": "特斯拉链式电弧枪", "category": "ar", "slot": "primary",
			"price": 1780, "ammo_price": 76, "damage": 54.0, "fire_rate": 5.5, "mag_size": 24, "max_reserve": 192,
			"reload_time": 1.9, "pellets": 1, "spread_deg": 0.9, "recoil_pitch": 0.85, "headshot_mult": 1.55,
			"range": 52.0, "penetration": 1.0, "fire_mode": "tesla_arc", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 3,
			"preferred_perks": ["medic", "marksman"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "高压电弧击中目标后自动向周围 3 台机核连锁跳跃并硬直！",
		},
		"pump_shotgun": {
			"id": "pump_shotgun", "name": "铸铁泵动霰弹枪", "category": "shotgun", "slot": "primary",
			"price": 1220, "ammo_price": 56, "damage": 19.0, "fire_rate": 1.55, "mag_size": 8, "max_reserve": 64,
			"reload_time": 2.0, "pellets": 9, "spread_deg": 4.8, "recoil_pitch": 3.5, "headshot_mult": 1.45,
			"range": 28.0, "penetration": 2.2, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["breacher", "pyro"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "经典重型泵喷，单发威力骇人且可贯通多名敌人。",
		},
		"auto_shotgun": {
			"id": "auto_shotgun", "name": "风暴弹鼓连喷", "category": "shotgun", "slot": "primary",
			"price": 1980, "ammo_price": 78, "damage": 17.5, "fire_rate": 4.4, "mag_size": 20, "max_reserve": 120,
			"reload_time": 2.4, "pellets": 8, "spread_deg": 5.2, "recoil_pitch": 2.3, "headshot_mult": 1.4,
			"range": 24.0, "penetration": 2.5, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["breacher"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "20 发弹鼓全自动连喷，贴脸清扫重甲熔炉冲锋机。",
		},
		"rail_sniper": {
			"id": "rail_sniper", "name": "磁轨穿甲狙击枪", "category": "sniper", "slot": "primary",
			"price": 2150, "ammo_price": 84, "damage": 235.0, "fire_rate": 0.95, "mag_size": 5, "max_reserve": 35,
			"reload_time": 2.15, "pellets": 1, "spread_deg": 0.15, "recoil_pitch": 4.8, "headshot_mult": 2.6,
			"range": 120.0, "penetration": 4.0, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["marksman"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "电磁加速重狙，贯穿整条直线并炸裂 Boss 冠核。",
		},
		"dmr_marksman": {
			"id": "dmr_marksman", "name": "猎鹰精确射手步枪", "category": "sniper", "slot": "primary",
			"price": 1520, "ammo_price": 62, "damage": 94.0, "fire_rate": 3.4, "mag_size": 14, "max_reserve": 98,
			"reload_time": 1.85, "pellets": 1, "spread_deg": 0.4, "recoil_pitch": 2.2, "headshot_mult": 2.3,
			"range": 95.0, "penetration": 2.0, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["marksman"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "高射速半自动精确步枪，适合东侧高架天桥点名。",
		},
		"fire_axe": {
			"id": "fire_axe", "name": "重型破拆消防斧", "category": "melee", "slot": "primary",
			"price": 1180, "ammo_price": 0, "damage": 185.0, "fire_rate": 1.45, "mag_size": 1, "max_reserve": 1,
			"reload_time": 0.5, "pellets": 1, "spread_deg": 0.0, "recoil_pitch": 0.8, "headshot_mult": 2.0,
			"range": 3.8, "penetration": 5.0, "fire_mode": "melee_slash", "alt_fire": "melee_parry",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["berserker"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "沉重锻钢消防斧，一记重劈直接碎裂重甲与冲锋机头颅！",
		},
		"industrial_chainsaw": {
			"id": "industrial_chainsaw", "name": "熔炉重型工业链锯", "category": "melee", "slot": "special",
			"price": 1950, "ammo_price": 48, "damage": 38.0, "fire_rate": 12.0, "mag_size": 80, "max_reserve": 320,
			"reload_time": 1.8, "pellets": 1, "spread_deg": 0.0, "recoil_pitch": 0.25, "headshot_mult": 1.5,
			"range": 3.5, "penetration": 4.0, "fire_mode": "melee_saw", "alt_fire": "melee_parry",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 8.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["berserker", "pyro"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "按住左键持续高速锯切撕裂 Boss，附带高温摩擦火花灼烧！",
		},
		"rpg_launcher": {
			"id": "rpg_launcher", "name": "裁决者火箭发射器", "category": "launcher", "slot": "special",
			"price": 2450, "ammo_price": 125, "damage": 390.0, "fire_rate": 0.58, "mag_size": 1, "max_reserve": 12,
			"reload_time": 2.35, "pellets": 1, "spread_deg": 0.8, "recoil_pitch": 5.2, "headshot_mult": 1.2,
			"range": 85.0, "penetration": 0.0, "fire_mode": "projectile_explosive", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 7.2, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["demo"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "终极反重甲火箭炮，一发清扫成群自律机械。",
		},
		"plasma_cryo_cannon": {
			"id": "plasma_cryo_cannon", "name": "零度等离子冷冻炮", "category": "launcher", "slot": "special",
			"price": 2250, "ammo_price": 110, "damage": 165.0, "fire_rate": 1.4, "mag_size": 6, "max_reserve": 36,
			"reload_time": 2.2, "pellets": 1, "spread_deg": 0.9, "recoil_pitch": 2.4, "headshot_mult": 1.35,
			"range": 62.0, "penetration": 0.0, "fire_mode": "projectile_cryo", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 5.2, "burn_dps": 0.0, "cryo_slow": 0.55, "chain_arcs": 0,
			"preferred_perks": ["demo", "marksman", "medic"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "发射低温等离子球造成范围爆炸并冻结减速敌群。",
		},
		"rotary_minigun": {
			"id": "rotary_minigun", "name": "火神六管加特林", "category": "launcher", "slot": "special",
			"price": 2580, "ammo_price": 105, "damage": 29.0, "fire_rate": 18.0, "mag_size": 120, "max_reserve": 480,
			"reload_time": 3.0, "pellets": 1, "spread_deg": 3.2, "recoil_pitch": 0.55, "headshot_mult": 1.5,
			"range": 65.0, "penetration": 1.5, "fire_mode": "hitscan", "alt_fire": "ads_zoom",
			"heal_amount": 0.0, "heal_cooldown": 0.0, "blast_radius": 0.0, "burn_dps": 0.0, "cryo_slow": 0.0, "chain_arcs": 0,
			"preferred_perks": ["breacher", "demo"], "signature_perk": "",
			"off_perk_penalties": {},
			"desc": "120 发弹链六管火神炮，金属弹幕倾泻彻底压制整条走廊！",
		},
	}

static func get_weapon(weapon_id: String) -> Dictionary:
	var all := get_all_weapons()
	return all.get(weapon_id, all["med_dart_pistol"])

static func get_mod_upgrade_cost(track: String, current_lv: int, discount: float = 0.0) -> int:
	if not MOD_TRACKS.has(track):
		return 0
	var info: Dictionary = MOD_TRACKS[track]
	if current_lv >= int(info["max_lv"]):
		return 0
	var raw: float = float(info["base_price"]) + float(current_lv) * float(info["step"])
	return maxi(50, int(round(raw * (1.0 - clampf(discount, 0.0, 0.45)))))

static func get_kit_price(kit_id: String, discount: float = 0.0) -> int:
	if not CONVERSION_KITS.has(kit_id):
		return 0
	var raw := float(CONVERSION_KITS[kit_id]["price"])
	if raw <= 0.0:
		return 0
	return maxi(100, int(round(raw * (1.0 - clampf(discount, 0.0, 0.45)))))

static func resolve_effective_weapon_stats(
	weapon_id: String,
	perk_id: String,
	perk_level: int,
	selected_talents: Array,
	mod_levels: Dictionary = {},
	meta_bonuses: Dictionary = {},
	prestige_rank: int = 0
) -> Dictionary:
	var base := get_weapon(weapon_id)
	var pm := PerkCatalog.compute_perk_modifiers(perk_id, perk_level, selected_talents, meta_bonuses, prestige_rank)

	var barrel_lv: int = clampi(int(mod_levels.get("barrel", 0)), 0, 3)
	var mag_lv: int = clampi(int(mod_levels.get("magazine", 0)), 0, 3)
	var optic_lv: int = clampi(int(mod_levels.get("optic", 0)), 0, 3)
	var core_lv: int = clampi(int(mod_levels.get("core_mod", 0)), 0, 3)
	var kit_id: String = String(mod_levels.get("kit", "standard"))
	if not CONVERSION_KITS.has(kit_id):
		kit_id = "standard"

	var sig_perk: String = String(base.get("signature_perk", ""))
	var pref_perks: Array = base.get("preferred_perks", [])
	var is_melee := String(base["category"]) == "melee"
	var tier := "neutral"
	var tier_label := "通用武器"
	var penalty_note := ""

	var dmg_mult: float = float(pm["damage_mult"])
	var range_mult: float = 1.0
	var reload_time_mult: float = 1.0 / maxf(0.25, float(pm["reload_speed_mult"]))
	var spread_mult: float = 1.0
	var recoil_mult: float = 1.0
	var hs_mult: float = float(base["headshot_mult"]) + float(pm["headshot_mult_bonus"])
	var fire_rate_mult: float = float(pm["fire_rate_mult"])
	var mag_mult: float = float(pm["mag_size_mult"])
	var reserve_mult: float = float(pm["reserve_ammo_mult"])
	var blast_radius_mult: float = 1.0
	var heal_amount: float = float(base["heal_amount"]) * float(pm["heal_dealt_mult"])
	var heal_cd: float = float(base["heal_cooldown"])
	var burn_dps: float = float(base["burn_dps"]) * float(pm["burn_dps_mult"])
	var ground_fire: bool = (perk_id == "pyro" and String(base["fire_mode"]) == "flame")
	var pen: float = float(base["penetration"]) + float(pm["penetration_bonus"])
	var pellets: int = int(base["pellets"])
	var kit_armor_pierce: float = 0.0
	var kit_vamp_heal: float = 0.0
	var kit_vamp_armor: float = 0.0
	var kit_oc_bonus: float = 0.0

	if is_melee:
		dmg_mult *= float(pm.get("melee_dmg_mult", 1.0))
		fire_rate_mult *= float(pm.get("melee_speed_mult", 1.0))
		range_mult += float(pm.get("melee_range_bonus", 0.0)) / maxf(1.0, float(base["range"]))

	# Gunsmith 4-track upgrades
	dmg_mult *= (1.0 + barrel_lv * 0.10)
	range_mult *= (1.0 + barrel_lv * 0.10)
	mag_mult *= (1.0 + mag_lv * 0.18)
	reserve_mult *= (1.0 + mag_lv * 0.12)
	reload_time_mult /= (1.0 + mag_lv * 0.08)
	spread_mult *= pow(0.84, optic_lv)
	recoil_mult *= pow(0.84, optic_lv)
	hs_mult *= (1.0 + optic_lv * 0.10)
	fire_rate_mult *= (1.0 + core_lv * 0.12)
	pen += core_lv * 0.6
	blast_radius_mult *= (1.0 + core_lv * 0.12)

	# 5 Specialized Conversion Kits
	match kit_id:
		"incendiary_kit":
			burn_dps += 14.0
		"vampiric_kit":
			kit_vamp_heal = 4.0
			kit_vamp_armor = 3.0
		"pierce_kit":
			pen += 2.0
			kit_armor_pierce = 0.25
		"overclock_kit":
			fire_rate_mult *= 1.15
			kit_oc_bonus = 0.25

	if String(base["category"]) == "shotgun":
		spread_mult *= float(pm["shotgun_spread_mult"])
		pellets += int(pm["shotgun_extra_pellets"])
	if String(base["fire_mode"]) in ["projectile_explosive", "projectile_cryo"]:
		dmg_mult *= float(pm["explosive_damage_mult"])
		blast_radius_mult *= float(pm["explosive_radius_mult"])

	# Signature vs Freelancer Hybrid vs On-Perk vs Off-Perk resolution
	if sig_perk != "" and sig_perk == perk_id:
		tier = "signature"
		tier_label = "★ 本职专属"
		dmg_mult *= 1.12
		if perk_id == "pyro" and weapon_id == "hand_flamer" and PerkCatalog.has_talent(selected_talents, "pyro_range"):
			range_mult *= 1.35
	elif perk_id == "freelancer":
		# Freelancer sits strictly between Specialist & Off-Perk on ALL other weapons!
		var hm: float = clampf(float(pm.get("hybrid_mastery_ratio", 0.78)), 0.70, 0.94)
		tier = "hybrid"
		tier_label = "◈ 佣兵通才 (%d%%)" % int(round(hm * 100.0))
		if sig_perk != "":
			var pens: Dictionary = base.get("off_perk_penalties", {})
			dmg_mult *= lerpf(float(pens.get("dmg_mult", 1.0)), 1.04, hm)
			range_mult *= lerpf(float(pens.get("range_mult", 1.0)), 1.0, hm)
			reload_time_mult *= lerpf(float(pens.get("reload_mult", 1.0)), 0.96, hm)
			spread_mult *= lerpf(float(pens.get("spread_mult", 1.0)), 1.0, hm)
			hs_mult *= lerpf(float(pens.get("hs_mult_factor", 1.0)), 1.0, hm)
			blast_radius_mult *= lerpf(float(pens.get("radius_mult", 1.0)), 1.0, hm)
			heal_amount *= lerpf(float(pens.get("heal_mult", 1.0)), 0.92, hm)
			heal_cd *= lerpf(float(pens.get("heal_cd_mult", 1.0)), 1.15, hm)
			burn_dps *= lerpf(float(pens.get("burn_mult", 1.0)), 0.95, hm)
			fire_rate_mult *= lerpf(float(pens.get("fr_mult", 1.0)), 1.0, hm)
		else:
			dmg_mult *= 1.05
			reload_time_mult *= 0.95
	elif sig_perk != "" and sig_perk != perk_id:
		tier = "off_perk_signature"
		tier_label = "⚠ 非本职受限"
		var pens: Dictionary = base.get("off_perk_penalties", {})
		dmg_mult *= float(pens.get("dmg_mult", 1.0))
		range_mult *= float(pens.get("range_mult", 1.0))
		reload_time_mult *= float(pens.get("reload_mult", 1.0))
		spread_mult *= float(pens.get("spread_mult", 1.0))
		hs_mult *= float(pens.get("hs_mult_factor", 1.0))
		blast_radius_mult *= float(pens.get("radius_mult", 1.0))
		heal_amount *= float(pens.get("heal_mult", 1.0))
		heal_cd *= float(pens.get("heal_cd_mult", 1.0))
		burn_dps *= float(pens.get("burn_mult", 1.0))
		fire_rate_mult *= float(pens.get("fr_mult", 1.0))
		ground_fire = false
		penalty_note = String(pens.get("note", "非专属职业使用性能受限"))
	elif pref_perks.has(perk_id):
		tier = "on_perk"
		tier_label = "◆ 职业适配"
		dmg_mult *= 1.10
		reload_time_mult *= 0.90

	var eff := base.duplicate(true)
	eff["damage"] = snappedf(float(base["damage"]) * dmg_mult, 0.1)
	eff["range"] = snappedf(float(base["range"]) * range_mult, 0.1)
	eff["reload_time"] = snappedf(maxf(0.45, float(base["reload_time"]) * reload_time_mult), 0.01)
	eff["spread_deg"] = snappedf(maxf(0.0, float(base["spread_deg"]) * spread_mult), 0.05)
	eff["recoil_pitch"] = snappedf(maxf(0.15, float(base["recoil_pitch"]) * recoil_mult), 0.05)
	eff["headshot_mult"] = snappedf(maxf(1.0, hs_mult), 0.05)
	eff["fire_rate"] = snappedf(float(base["fire_rate"]) * fire_rate_mult, 0.05)
	eff["mag_size"] = maxi(1, int(round(float(base["mag_size"]) * mag_mult)))
	eff["max_reserve"] = maxi(eff["mag_size"], int(round(float(base["max_reserve"]) * reserve_mult)))
	eff["blast_radius"] = snappedf(float(base["blast_radius"]) * blast_radius_mult, 0.1)
	eff["heal_amount"] = snappedf(heal_amount, 0.1)
	eff["heal_cooldown"] = snappedf(heal_cd, 0.1)
	eff["burn_dps"] = snappedf(burn_dps, 0.1)
	eff["ground_fire"] = ground_fire
	eff["penetration"] = snappedf(pen, 0.1)
	eff["pellets"] = pellets
	eff["proficiency_tier"] = tier
	eff["tier_label"] = tier_label
	eff["penalty_note"] = penalty_note
	eff["kit_id"] = kit_id
	eff["kit_name"] = String(CONVERSION_KITS[kit_id]["name"])
	eff["kit_armor_pierce"] = kit_armor_pierce
	eff["kit_vamp_heal"] = kit_vamp_heal
	eff["kit_vamp_armor"] = kit_vamp_armor
	eff["kit_oc_bonus"] = kit_oc_bonus
	eff["mod_levels"] = {"barrel": barrel_lv, "magazine": mag_lv, "optic": optic_lv, "core_mod": core_lv, "kit": kit_id}
	return eff
