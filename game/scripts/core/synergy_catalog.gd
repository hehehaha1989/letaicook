class_name SynergyCatalog
extends RefCounted

# Troubleshooter: Abandoned Children inspired Mastery Set Synergies!
# Equipping passive Masteries that share tactical tags (or golden cross-job combos)
# automatically activates bonus combat effects at zero extra slot cost.

const TAG_META: Dictionary = {
	"guard": {"name": "壁垒", "color": Color(0.20, 0.56, 0.90)},
	"swift": {"name": "疾风", "color": Color(0.16, 0.68, 0.86)},
	"precision": {"name": "精准", "color": Color(0.16, 0.68, 0.50)},
	"medical": {"name": "医护", "color": Color(0.90, 0.36, 0.52)},
	"cyber": {"name": "数码", "color": Color(0.50, 0.38, 0.86)},
	"blast": {"name": "爆破", "color": Color(0.92, 0.54, 0.14)},
	"brawl": {"name": "斗志", "color": Color(0.88, 0.28, 0.34)},
	"charm": {"name": "声望", "color": Color(0.84, 0.58, 0.16)},
	"aerial": {"name": "制空", "color": Color(0.24, 0.60, 0.92)},
	"parkour": {"name": "跑酷", "color": Color(0.18, 0.72, 0.56)},
}


static func get_tag_label(tag_id: String) -> String:
	var info: Dictionary = TAG_META.get(tag_id, {})
	return str(info.get("name", tag_id))


static func get_tag_color(tag_id: String) -> Color:
	var info: Dictionary = TAG_META.get(tag_id, {})
	return info.get("color", Color(0.38, 0.52, 0.70))


static func get_all_synergy_defs() -> Array[Dictionary]:
	return [
		# --- 10 Pure Tag 2-Piece Synergies ---
		{
			"id": "syn_iron_fortress",
			"name": "铁壁防线",
			"req_tags": {"guard": 2},
			"req_text": "壁垒 ×2",
			"desc": "每回合开始获得 +4 护盾，被攻击防御时 DEF +2。",
			"accent": Color(0.20, 0.56, 0.90),
			"effects": {"shield_per_turn": 4, "def_on_defend": 2},
		},
		{
			"id": "syn_gale_stride",
			"name": "风行连步",
			"req_tags": {"swift": 2},
			"req_text": "疾风 ×2",
			"desc": "常驻 SPD +3、回避 +10%，更容易触发二连追击。",
			"accent": Color(0.16, 0.68, 0.86),
			"effects": {"spd": 3, "avo": 10},
		},
		{
			"id": "syn_hawk_sight",
			"name": "鹰眼洞察",
			"req_tags": {"precision": 2},
			"req_text": "精准 ×2",
			"desc": "常驻命中 +12%、暴击 +12%。",
			"accent": Color(0.16, 0.68, 0.50),
			"effects": {"hit": 12, "crit": 12},
		},
		{
			"id": "syn_gentle_pulse",
			"name": "仁心共鸣",
			"req_tags": {"medical": 2},
			"req_text": "医护 ×2",
			"desc": "治疗效果 +20%，每回合开始自动恢复 +2 HP。",
			"accent": Color(0.90, 0.36, 0.52),
			"effects": {"heal_bonus_pct": 20, "hp_regen_per_turn": 2},
		},
		{
			"id": "syn_overclock_bus",
			"name": "算力超频",
			"req_tags": {"cyber": 2},
			"req_text": "数码 ×2",
			"desc": "全部主动技能耗蓝 -1，每回合额外回复 +2 MP。",
			"accent": Color(0.50, 0.38, 0.86),
			"effects": {"mp_cost_reduction": 1, "mp_regen_per_turn": 2},
		},
		{
			"id": "syn_chain_detonation",
			"name": "链式引爆",
			"req_tags": {"blast": 2},
			"req_text": "爆破 ×2",
			"desc": "范围技能 (AOE) 伤害 +4，常驻暴击 +10%。",
			"accent": Color(0.92, 0.54, 0.14),
			"effects": {"aoe_dmg_bonus": 4, "crit": 10},
		},
		{
			"id": "syn_burning_soul",
			"name": "燃血沸腾",
			"req_tags": {"brawl": 2},
			"req_text": "斗志 ×2",
			"desc": "常驻 ATK +2，攻击附带 15% 吸血回复。",
			"accent": Color(0.88, 0.28, 0.34),
			"effects": {"atk": 2, "lifesteal_pct": 0.15},
		},
		{
			"id": "syn_star_aura",
			"name": "明星气场",
			"req_tags": {"charm": 2},
			"req_text": "声望 ×2",
			"desc": "常驻回避 +12%，战后全队经费与个人 BP 额外 +15%。",
			"accent": Color(0.84, 0.58, 0.16),
			"effects": {"avo": 12, "credits_bonus_pct": 15, "bp_bonus_pct": 15},
		},
		{
			"id": "syn_sky_lock",
			"name": "空域制导",
			"req_tags": {"aerial": 2},
			"req_text": "制空 ×2",
			"desc": "距离 ≥2 格攻击时命中 +15%、ATK +2。",
			"accent": Color(0.24, 0.60, 0.92),
			"effects": {"ranged_hit": 15, "ranged_atk": 2},
		},
		{
			"id": "syn_urban_acrobat",
			"name": "立体机动",
			"req_tags": {"parkour": 2},
			"req_text": "跑酷 ×2",
			"desc": "常驻 SPD +2、回避 +15%，主动进攻 ATK +2。",
			"accent": Color(0.18, 0.72, 0.56),
			"effects": {"spd": 2, "avo": 15, "atk_on_attack": 2},
		},
		# --- 4 Cross-Job Golden Hybrid Synergies (Troubleshooter Cross-Class Builds!) ---
		{
			"id": "syn_hybrid_juggernaut",
			"name": "★ 不动明王",
			"req_tags": {"guard": 1, "brawl": 1},
			"req_text": "跨职共鸣：壁垒 + 斗志",
			"desc": "反击时 ATK +4、防御时 DEF +2，且每回合开始获得 +3 护盾。",
			"accent": Color(0.86, 0.55, 0.14),
			"effects": {"atk_on_counter": 4, "def_on_defend": 2, "shield_per_turn": 3},
		},
		{
			"id": "syn_hybrid_phantom_ace",
			"name": "★ 瞬影狙击",
			"req_tags": {"swift": 1, "precision": 1},
			"req_text": "跨职共鸣：疾风 + 精准",
			"desc": "主动进攻时暴击 +15%、命中 +10%，攻击穿透 15% 防御。",
			"accent": Color(0.18, 0.66, 0.78),
			"effects": {"crit_on_attack": 15, "hit_on_attack": 10, "ignore_def_pct": 0.15},
		},
		{
			"id": "syn_hybrid_sunlit_breeze",
			"name": "★ 晴空治愈之风",
			"req_tags": {"medical": 1, "charm": 1},
			"req_text": "跨职共鸣：医护 + 声望",
			"desc": "每回合自动回复 +3 HP 与 +2 MP，治疗技能效果额外 +15%。",
			"accent": Color(0.88, 0.42, 0.58),
			"effects": {"hp_regen_per_turn": 3, "mp_regen_per_turn": 2, "heal_bonus_pct": 15},
		},
		{
			"id": "syn_hybrid_overload_grid",
			"name": "★ 过载脉冲网",
			"req_tags": {"cyber": 1, "blast": 1},
			"req_text": "跨职共鸣：数码 + 爆破",
			"desc": "AOE 技能伤害 +5、主动技能耗蓝 -1、每次攻击额外回蓝 +2 MP。",
			"accent": Color(0.62, 0.42, 0.88),
			"effects": {"aoe_dmg_bonus": 5, "mp_cost_reduction": 1, "mp_on_attack": 2},
		},
	]


static func count_tags(active_masteries: Array[MasteryData]) -> Dictionary:
	var counts: Dictionary = {}
	for m in active_masteries:
		if m == null:
			continue
		for t in m.tags:
			counts[t] = int(counts.get(t, 0)) + 1
	return counts


static func compute_active_synergies(active_masteries: Array[MasteryData]) -> Array[Dictionary]:
	var counts: Dictionary = count_tags(active_masteries)
	var active: Array[Dictionary] = []
	for syn in get_all_synergy_defs():
		var reqs: Dictionary = syn.get("req_tags", {})
		var ok: bool = true
		for rk in reqs.keys():
			if int(counts.get(str(rk), 0)) < int(reqs[rk]):
				ok = false
				break
		if ok:
			active.append(syn)
	return active
