class_name SkillCatalog
extends RefCounted

const ALL_PLAYER_SKILL_IDS: Array[String] = [
	# === Tier 1 Base Jobs (10 jobs x 4 skills = 40) ===
	"shield_bash", "aegis_wall", "shock_ram", "bastion_oath",
	"twin_slash", "shadow_lunge", "blade_tempest", "crescent_draw",
	"piercing_shot", "weakpoint_mark", "rail_snipe", "volley_pin",
	"first_aid", "group_triage", "defibrillator", "vital_infusion",
	"sys_overload", "breach_protocol", "overclock_link", "firewall_surge",
	"flash_grenade", "breach_charge", "napalm_barrage", "encore_salvo",
	"haymaker", "blood_rush", "fighting_spirit", "meteor_upper",
	"pep_talk", "bribe_distract", "vip_toast", "espresso_rush",
	"drone_recon_shot", "drone_mark_ping", "drone_swarm_dive", "drone_airdrop",
	"parkour_vault_kick", "parkour_smoke_dash", "parkour_flank_combo", "parkour_rally_run",

	# === Tier 2 Promoted Subclasses (20 jobs x 3 signature skills = 60) ===
	# riot_guard branches
	"bulwark_fortress", "bulwark_quake_slam", "bulwark_titan_guard",
	"cmd_tactical_order", "cmd_spearhead_charge", "cmd_aegis_formation",
	# street_blade branches
	"iaido_flash_cut", "iaido_sever_stance", "iaido_zen_execution",
	"duelist_gale_flurry", "duelist_phantom_step", "duelist_typhoon_dance",
	# tactical_sniper branches
	"olympian_gold_arrow", "olympian_horizon_snipe", "olympian_perfect_release",
	"spotter_wide_scan", "spotter_pinpoint_burst", "spotter_command_sight",
	# paramedic branches
	"icu_barrier_care", "icu_miracle_pulse", "icu_full_stabilize",
	"rehab_adrenaline_shot", "rehab_pressure_point", "rehab_peak_recovery",
	# netrunner branches
	"whitehat_zero_day", "whitehat_lockdown_net", "whitehat_root_purge",
	"aiops_auto_pipeline", "aiops_hyper_thread", "aiops_neural_matrix",
	# demolitionist branches
	"pyro_grand_finale", "pyro_ember_cascade", "pyro_sky_flower",
	"strobe_blinding_arc", "strobe_bass_drop", "strobe_spotlight_trap",
	# street_brawler branches
	"champ_knockout_hook", "champ_title_rush", "champ_undying_roar",
	"mma_clinch_suplex", "mma_counter_elbow", "mma_submission_lock",
	# fixer branches
	"roaster_single_origin", "roaster_aroma_wave", "roaster_grand_blend",
	"neg_silver_tongue", "neg_hostile_takeover", "neg_vip_dividend",
	# drone_pilot branches
	"racer_fpv_blitz", "racer_dive_bomb", "racer_afterburner",
	"surveyor_lidar_sweep", "surveyor_supply_drop", "surveyor_orbital_lock",
	# parkour_coach branches
	"stunt_wall_rebound", "stunt_daredevil_drop", "stunt_wire_counter",
	"courier_express_relay", "courier_med_drop", "courier_sonic_sprint",
]


static func _make(
	p_id: String,
	p_name: String,
	p_desc: String,
	p_job: String,
	p_lv: int,
	p_dp: int,
	p_mp: int,
	p_min_r: int,
	p_max_r: int,
	p_aoe: int,
	p_target: int,
	p_effect: int,
	p_mult: float = 1.0,
	p_flat: int = 0,
	p_hit: int = 0,
	p_crit: int = 0,
	p_ign_def: float = 0.0,
	p_ign_cover: bool = false,
	p_no_counter: bool = false,
	p_hits: int = 1,
	p_lifesteal: float = 0.0,
	p_status: String = "",
	p_sval: int = 0,
	p_sturns: int = 2,
	p_mp_restore: int = 0,
	p_shield: int = 0
) -> SkillData:
	var s := SkillData.new()
	s.id = p_id
	s.display_name = p_name
	s.description = p_desc
	s.job_key = p_job
	s.unlock_job_lv = p_lv
	s.dp_cost = p_dp
	s.mp_cost = p_mp
	s.min_range = p_min_r
	s.max_range = p_max_r
	s.aoe_radius = p_aoe
	s.target_type = p_target
	s.effect_kind = p_effect
	s.power_mult = p_mult
	s.flat_power = p_flat
	s.hit_bonus = p_hit
	s.crit_bonus = p_crit
	s.ignore_def_pct = p_ign_def
	s.ignore_cover = p_ign_cover
	s.no_counter = p_no_counter
	s.multi_hits = p_hits
	s.lifesteal_pct = p_lifesteal
	s.status_effect = p_status
	s.status_value = p_sval
	s.status_turns = p_sturns
	s.mp_restore = p_mp_restore
	s.shield_amount = p_shield
	return s


static func get_skill(id: String) -> SkillData:
	match id:
		# =====================================================================
		# TIER 1 BASE JOBS (10 x 4 = 40 skills)
		# =====================================================================
		# --- 1. 社区安保队长 (riot_guard) ---
		"shield_bash":
			return _make("shield_bash", "警戒撞击", "1.25倍正面顶击，震散对手架势（DEF -3，持续2回合）", "riot_guard", 1, 20, 4, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.25, 0, 10, 0, 0.0, false, false, 1, 0.0, "def_down", 3, 2)
		"aegis_wall":
			return _make("aegis_wall", "应急警戒线", "稳固防守架势：自身获得8点护盾且 DEF +4（持续2回合）", "riot_guard", 2, 30, 5, 0, 0, 0, SkillData.TargetType.SELF, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "def_up", 4, 2, 0, 8)
		"shock_ram":
			return _make("shock_ram", "驱散前压", "1.5倍无法反击的强力突进，令对手重心失衡（SPD -4，持续2回合）", "riot_guard", 4, 40, 7, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.5, 0, 10, 5, 0.0, false, true, 1, 0.0, "spd_down", 4, 2)
		"bastion_oath":
			return _make("bastion_oath", "街区守护誓言", "全队展开警戒阵型：全员获得 6 点护盾与 DEF +3（2回合）", "riot_guard", 6, 55, 8, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "def_up", 3, 2, 0, 6)

		# --- 2. 剑道社主将 (street_blade) ---
		"twin_slash":
			return _make("twin_slash", "二段连打", "迅捷连续挥击2次（每次0.85倍伤害，暴击+10%）", "street_blade", 1, 20, 5, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.85, 0, 5, 10, 0.0, false, false, 2)
		"shadow_lunge":
			return _make("shadow_lunge", "踏步突刺", "1-2格疾步前刺（1.35倍伤害，暴击+20%，无法反击）", "street_blade", 2, 30, 6, 1, 2, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.35, 0, 10, 20, 0.0, false, true)
		"blade_tempest":
			return _make("blade_tempest", "回旋扫击", "对1格中心周围半径1格敌人发动1.3倍横扫（暴击+15%）", "street_blade", 4, 40, 9, 1, 1, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.3, 0, 10, 15, 0.0, false, true)
		"crescent_draw":
			return _make("crescent_draw", "残心斩月", "蓄势拔剑斩击（1.65倍伤害，穿透30%防御，暴击+25%，无法反击）", "street_blade", 6, 55, 8, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.65, 0, 15, 25, 0.30, false, true)

		# --- 3. 射箭馆教练 (tactical_sniper) ---
		"piercing_shot":
			return _make("piercing_shot", "满弓贯射", "2-3格蓄力精准远射：1.35倍伤害，无视障碍物并穿透50%防御", "tactical_sniper", 1, 20, 5, 2, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.35, 0, 15, 10, 0.5, true, true)
		"weakpoint_mark":
			return _make("weakpoint_mark", "视线锁定", "2-3格精准点射（0.9倍伤害，命中+25%）并看破破绽（DEF -4）", "tactical_sniper", 2, 30, 4, 2, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.9, 0, 25, 5, 0.0, false, true, 1, 0.0, "def_down", 4, 2)
		"rail_snipe":
			return _make("rail_snipe", "百步穿杨", "2-4格超距狙射：1.75倍伤害，穿透40%防御且暴击+25%", "tactical_sniper", 4, 40, 9, 2, 4, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.75, 0, 15, 25, 0.4, true, true)
		"volley_pin":
			return _make("volley_pin", "压制箭雨", "2-4格范围箭矢压制（半径1格）：1.15倍伤害，附加迟滞（SPD -3）", "tactical_sniper", 6, 55, 8, 2, 4, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.15, 0, 20, 10, 0.15, true, true, 1, 0.0, "spd_down", 3, 2)

		# --- 4. 急诊护士 (paramedic) ---
		"first_aid":
			return _make("first_aid", "快速清创包扎", "为0-2格内1名同伴温和恢复 14 + 0.6×SKL 体力", "paramedic", 1, 20, 4, 0, 2, 0, SkillData.TargetType.ALLY_SINGLE, SkillData.EffectKind.HEAL, 0.6, 14)
		"group_triage":
			return _make("group_triage", "全员理疗护理", "为全体存活同伴恢复 10 + 0.4×SKL 体力", "paramedic", 2, 30, 7, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.HEAL, 0.4, 10)
		"defibrillator":
			return _make("defibrillator", "AED 应急复苏", "唤醒1-2格内倒地同伴（或深度护理）并恢复 24 + 0.8×SKL 体力", "paramedic", 4, 40, 9, 1, 2, 0, SkillData.TargetType.ALLY_SINGLE, SkillData.EffectKind.REVIVE, 0.8, 24)
		"vital_infusion":
			return _make("vital_infusion", "营养维稳滴注", "为0-3格内同伴恢复 16 + 0.7×SKL 体力并赋予 6 点护盾与 DEF +3", "paramedic", 6, 55, 7, 0, 3, 0, SkillData.TargetType.ALLY_SINGLE, SkillData.EffectKind.HEAL, 0.7, 16, 0, 0, 0.0, false, false, 1, 0.0, "def_up", 3, 2, 0, 6)

		# --- 5. 全栈程序员 (netrunner) ---
		"sys_overload":
			return _make("sys_overload", "信号干扰脉冲", "1-3格数码设备干扰：1.2倍伤害，无视障碍并穿透60%防御", "netrunner", 1, 20, 5, 1, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.2, 0, 15, 5, 0.6, true, true)
		"breach_protocol":
			return _make("breach_protocol", "群发弹窗轰炸", "1-3格范围信息过载（半径1格）：0.85倍伤害且全体手忙脚乱（DEF -3）", "netrunner", 2, 30, 5, 1, 3, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 0.85, 0, 20, 0, 0.3, true, true, 1, 0.0, "def_down", 3, 2)
		"overclock_link":
			return _make("overclock_link", "效率脚本加速", "全队协同提速：ATK +3（2回合）且全员立即回复 3 MP", "netrunner", 4, 40, 6, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 3, 2, 3)
		"firewall_surge":
			return _make("firewall_surge", "热点断流冲击", "1-3格高精度穿透打击（1.55倍伤害，穿透65%防御，降攻 ATK -3）", "netrunner", 6, 55, 8, 1, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.55, 0, 20, 10, 0.65, true, true, 1, 0.0, "atk_down", 3, 2)

		# --- 6. 舞台特效师 (demolitionist) ---
		"flash_grenade":
			return _make("flash_grenade", "强光镁粉闪光包", "1-3格投掷舞台强光闪光包（半径1格）：1.1倍声光震慑，无视掩体", "demolitionist", 1, 20, 6, 1, 3, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.1, 0, 15, 0, 0.0, true, true)
		"breach_charge":
			return _make("breach_charge", "定向气爆筒", "1-2格舞台高压气浪冲击：1.45倍伤害，无视掩体并震散防备（DEF -3）", "demolitionist", 2, 30, 6, 1, 2, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.45, 0, 10, 5, 0.25, true, true, 1, 0.0, "def_down", 3, 2)
		"napalm_barrage":
			return _make("napalm_barrage", "压轴礼花齐射", "1-3格豪华演出礼花齐发（半径1格）：1.45倍范围冲击，无视掩体，暴击+10%", "demolitionist", 4, 40, 9, 1, 3, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.45, 0, 10, 10, 0.2, true, true)
		"encore_salvo":
			return _make("encore_salvo", "安可烟花连发", "1-3格双响连发舞台烟花（2次0.95倍伤害，无视掩体，暴击+15%）", "demolitionist", 6, 55, 8, 1, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.95, 0, 15, 15, 0.25, true, true, 2)

		# --- 7. 拳击健身教练 (street_brawler) ---
		"haymaker":
			return _make("haymaker", "招牌重摆拳", "近身1.45倍扎实摆拳（暴击+15%）", "street_brawler", 1, 20, 4, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.45, 0, 5, 15)
		"blood_rush":
			return _make("blood_rush", "燃脂组合连拳", "连续重拳2次（每次0.85倍伤害），并将35%伤害转化为自身体力恢复", "street_brawler", 2, 30, 6, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.85, 0, 5, 10, 0.0, false, false, 2, 0.35)
		"fighting_spirit":
			return _make("fighting_spirit", "赛前热身激励", "自身获得6点护盾并进入巅峰竞技状态（ATK +4，持续2回合）", "street_brawler", 4, 40, 5, 0, 0, 0, SkillData.TargetType.SELF, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 4, 2, 0, 6)
		"meteor_upper":
			return _make("meteor_upper", "升龙重勾拳", "全力贴身上勾拳：1.7倍伤害，穿透30%防御，暴击+20%，无法反击", "street_brawler", 6, 55, 8, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.7, 0, 10, 20, 0.30, false, true)

		# --- 8. 咖啡馆主理人 (fixer) ---
		"pep_talk":
			return _make("pep_talk", "特调提神拉花", "全队恢复 6 HP 并获得 ATK +3 士气鼓舞（持续2回合）", "fixer", 1, 20, 5, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 6, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 3, 2)
		"bribe_distract":
			return _make("bribe_distract", "招牌话术周旋", "1-3格巧妙话术牵制：1.0倍伤害，无法反击，令对手迟疑（SPD -4）", "fixer", 2, 30, 4, 1, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.0, 0, 20, 0, 0.0, false, true, 1, 0.0, "spd_down", 4, 2)
		"vip_toast":
			return _make("vip_toast", "手冲精品款待", "为0-2格内1名同伴恢复 12 HP、8 MP 并赋予 ATK +3 满血状态", "fixer", 4, 40, 8, 0, 2, 0, SkillData.TargetType.ALLY_SINGLE, SkillData.EffectKind.HEAL, 0.3, 12, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 3, 2, 8)
		"espresso_rush":
			return _make("espresso_rush", "双倍浓缩提速", "全队提神提速：全员获得 SPD +4（2回合）并回复 4 MP", "fixer", 6, 55, 7, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "spd_up", 4, 2, 4)

		# --- 9. 无人机摄影师 (drone_pilot · 新增基础职业) ---
		"drone_recon_shot":
			return _make("drone_recon_shot", "航拍俯冲突袭", "2-3格无人机俯冲撞击：1.25倍伤害，无视掩体、命中+15%、无法反击", "drone_pilot", 1, 20, 4, 2, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.25, 0, 15, 10, 0.20, true, true)
		"drone_mark_ping":
			return _make("drone_mark_ping", "高空全景标定", "1-4格俯拍标定（半径1格）：0.8倍伤害，无视掩体并暴露弱点（DEF -4）", "drone_pilot", 2, 30, 5, 1, 4, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 0.8, 0, 25, 5, 0.0, true, true, 1, 0.0, "def_down", 4, 2)
		"drone_swarm_dive":
			return _make("drone_swarm_dive", "双机编队穿插", "2-3格双机连击（2次0.8倍伤害，无视掩体，暴击+15%，无法反击）", "drone_pilot", 4, 40, 7, 2, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.8, 0, 15, 15, 0.20, true, true, 2)
		"drone_airdrop":
			return _make("drone_airdrop", "精准空投补给", "为0-4格内1名同伴空投应急包：恢复 12 + 0.5×SKL 体力、+5 MP 与 5 点护盾", "drone_pilot", 6, 55, 7, 0, 4, 0, SkillData.TargetType.ALLY_SINGLE, SkillData.EffectKind.HEAL, 0.5, 12, 0, 0, 0.0, false, false, 1, 0.0, "spd_up", 2, 2, 5, 5)

		# --- 10. 街头跑酷教练 (parkour_coach · 新增基础职业) ---
		"parkour_vault_kick":
			return _make("parkour_vault_kick", "撑跃飞踢", "1-2格翻越障碍飞踢：1.3倍伤害，无视掩体，暴击+15%", "parkour_coach", 1, 20, 4, 1, 2, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.3, 0, 10, 15, 0.0, true, false)
		"parkour_smoke_dash":
			return _make("parkour_smoke_dash", "疾影折返步", "调整呼吸进入极限跑酷状态：自身 SPD +5、护盾 +6（2回合）", "parkour_coach", 2, 30, 4, 0, 0, 0, SkillData.TargetType.SELF, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "spd_up", 5, 2, 0, 6)
		"parkour_flank_combo":
			return _make("parkour_flank_combo", "绕背连踢", "1-2格侧翼突袭2连击（每次0.85倍伤害，穿透25%防御，无法反击）", "parkour_coach", 4, 40, 7, 1, 2, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.85, 0, 15, 15, 0.25, true, true, 2)
		"parkour_rally_run":
			return _make("parkour_rally_run", "领跑节拍呼应", "带动全队加速冲刺：全体获得 SPD +4 与 ATK +2（2回合）", "parkour_coach", 6, 55, 7, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "spd_up", 4, 2, 2)

		# =====================================================================
		# TIER 2 PROMOTED SUBCLASSES (20 x 3 = 60 signature skills)
		# =====================================================================
		# --- 1A. 重装特勤教官 (riot_bulwark) ---
		"bulwark_fortress":
			return _make("bulwark_fortress", "钢铁壁垒阵", "自身展开重型护盾：获得 16 点护盾、DEF +6（3回合）并恢复 8 HP", "riot_bulwark", 1, 45, 6, 0, 0, 0, SkillData.TargetType.SELF, SkillData.EffectKind.BUFF, 1.0, 8, 0, 0, 0.0, false, false, 1, 0.0, "def_up", 6, 3, 0, 16)
		"bulwark_quake_slam":
			return _make("bulwark_quake_slam", "震地盾压", "以自身前方1格为中心半径1格重击：1.35倍伤害并震碎防御（DEF -5）", "riot_bulwark", 4, 60, 8, 1, 1, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.35, 0, 15, 5, 0.20, true, true, 1, 0.0, "def_down", 5, 2)
		"bulwark_titan_guard":
			return _make("bulwark_titan_guard", "不动如山冲撞", "1.9倍毁灭性重盾顶击，无法反击，削弱敌方攻击（ATK -5，2回合）", "riot_bulwark", 7, 80, 10, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.9, 0, 15, 10, 0.30, false, true, 1, 0.0, "atk_down", 5, 2)

		# --- 1B. 街区应急指挥官 (riot_commander) ---
		"cmd_tactical_order":
			return _make("cmd_tactical_order", "全场总攻号令", "全队协同突击：全员 ATK +5（2回合）、护盾 +6 并回复 3 MP", "riot_commander", 1, 45, 7, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 5, 2, 3, 6)
		"cmd_spearhead_charge":
			return _make("cmd_spearhead_charge", "尖刀破阵突击", "1-2格先锋突进：1.6倍伤害，穿透40%防御并撕裂防线（DEF -5）", "riot_commander", 4, 60, 7, 1, 2, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.6, 0, 15, 10, 0.40, false, true, 1, 0.0, "def_down", 5, 2)
		"cmd_aegis_formation":
			return _make("cmd_aegis_formation", "晴空联合防线", "全体同伴恢复 10 HP、获得 12 点护盾与 DEF +4（2回合）", "riot_commander", 7, 80, 10, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 10, 0, 0, 0.0, false, false, 1, 0.0, "def_up", 4, 2, 0, 12)

		# --- 2A. 居合剑豪 (blade_iaido) ---
		"iaido_flash_cut":
			return _make("iaido_flash_cut", "一闪·拔刀", "极速居合拔刀：1.65倍伤害，暴击+35%，穿透45%防御，无法反击", "blade_iaido", 1, 45, 6, 1, 2, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.65, 0, 20, 35, 0.45, false, true)
		"iaido_sever_stance":
			return _make("iaido_sever_stance", "明镜止水架势", "收敛气息蓄势待发：自身 ATK +6（2回合）、护盾 +6 并回复 4 MP", "blade_iaido", 4, 60, 5, 0, 0, 0, SkillData.TargetType.SELF, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 6, 2, 4, 6)
		"iaido_zen_execution":
			return _make("iaido_zen_execution", "奥义·无明斩", "终极单体绝杀：2.25倍伤害，无视掩体、穿透60%防御、暴击+40%、无法反击", "blade_iaido", 7, 80, 11, 1, 2, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 2.25, 0, 25, 40, 0.60, true, true)

		# --- 2B. 疾风连斩手 (blade_tempest_duelist) ---
		"duelist_gale_flurry":
			return _make("duelist_gale_flurry", "疾风三连击", "狂风暴雨般连续挥击3次（每次0.72倍伤害，暴击+18%）", "blade_tempest_duelist", 1, 45, 7, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.72, 0, 12, 18, 0.15, false, false, 3)
		"duelist_phantom_step":
			return _make("duelist_phantom_step", "燕返穿梭斩", "1-3格高速穿梭连斩2次（每次0.95倍伤害，无视掩体、无法反击）", "blade_tempest_duelist", 4, 60, 8, 1, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.95, 0, 15, 20, 0.20, true, true, 2)
		"duelist_typhoon_dance":
			return _make("duelist_typhoon_dance", "暴风剑舞", "半径1格高速剑刃风暴2连横扫（每次0.9倍伤害，暴击+20%）", "blade_tempest_duelist", 7, 80, 11, 1, 2, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 0.90, 0, 15, 20, 0.20, true, true, 2)

		# --- 3A. 国手级神射手 (sniper_olympian) ---
		"olympian_gold_arrow":
			return _make("olympian_gold_arrow", "十环决胜箭", "2-4格王者之箭：1.7倍伤害，命中+30%、暴击+30%、穿透55%防御", "sniper_olympian", 1, 45, 7, 2, 4, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.7, 0, 30, 30, 0.55, true, true)
		"olympian_horizon_snipe":
			return _make("olympian_horizon_snipe", "超视距狙杀", "2-5格极限远射：1.95倍伤害，无视掩体、穿透60%防御、暴击+25%", "sniper_olympian", 4, 60, 9, 2, 5, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.95, 0, 25, 25, 0.60, true, true)
		"olympian_perfect_release":
			return _make("olympian_perfect_release", "天穹流星双箭", "2-5格极速双发连射（2次1.15倍伤害，穿透50%防御，暴击+30%）", "sniper_olympian", 7, 80, 12, 2, 5, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.15, 0, 25, 30, 0.50, true, true, 2)

		# --- 3B. 战术观察员 (sniper_spotter) ---
		"spotter_wide_scan":
			return _make("spotter_wide_scan", "全域弱点标绘", "2-4格范围侦察射击（半径2格）：0.95倍伤害，全目标 DEF -5（3回合）", "sniper_spotter", 1, 45, 6, 2, 4, 2, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 0.95, 0, 30, 10, 0.20, true, true, 1, 0.0, "def_down", 5, 3)
		"spotter_pinpoint_burst":
			return _make("spotter_pinpoint_burst", "弱点连环点射", "2-4格精准点射2次（每次0.95倍伤害，命中+30%，降攻 ATK -4）", "sniper_spotter", 4, 60, 7, 2, 4, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.95, 0, 30, 15, 0.35, true, true, 2, 0.0, "atk_down", 4, 2)
		"spotter_command_sight":
			return _make("spotter_command_sight", "全队火控共享", "共享全场破绽情报：全员 ATK +5（3回合）并回复 4 MP", "sniper_spotter", 7, 80, 8, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 5, 3, 4)

		# --- 4A. 重症监护医师 (medic_icu) ---
		"icu_barrier_care":
			return _make("icu_barrier_care", "重症监护护盾", "为0-3格同伴恢复 22 + 0.8×SKL 体力并赋予 12 点防护盾", "medic_icu", 1, 45, 6, 0, 3, 0, SkillData.TargetType.ALLY_SINGLE, SkillData.EffectKind.HEAL, 0.8, 22, 0, 0, 0.0, false, false, 1, 0.0, "def_up", 4, 2, 0, 12)
		"icu_miracle_pulse":
			return _make("icu_miracle_pulse", "全院级生命维持", "全体存活同伴恢复 18 + 0.65×SKL 体力并赋予 8 点护盾", "medic_icu", 4, 60, 9, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.HEAL, 0.65, 18, 0, 0, 0.0, false, false, 1, 0.0, "def_up", 3, 2, 0, 8)
		"icu_full_stabilize":
			return _make("icu_full_stabilize", "奇迹全效复苏", "0-3格复活或满护1名同伴：恢复 38 + 1.0×SKL 体力、+8 MP 与 10 点护盾", "medic_icu", 7, 80, 11, 0, 3, 0, SkillData.TargetType.ALLY_SINGLE, SkillData.EffectKind.REVIVE, 1.0, 38, 0, 0, 0.0, false, false, 1, 0.0, "def_up", 4, 2, 8, 10)

		# --- 4B. 运动康复理疗师 (medic_rehab) ---
		"rehab_adrenaline_shot":
			return _make("rehab_adrenaline_shot", "机能激活理疗", "为0-3格同伴恢复 18 + 0.6×SKL 体力并附加 ATK +5（3回合）", "medic_rehab", 1, 45, 6, 0, 3, 0, SkillData.TargetType.ALLY_SINGLE, SkillData.EffectKind.HEAL, 0.6, 18, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 5, 3)
		"rehab_pressure_point":
			return _make("rehab_pressure_point", "精准穴位制敌", "1-2格精准理疗点穴：1.5倍伤害，穿透65%防御并令敌方迟滞（SPD -5）", "medic_rehab", 4, 60, 6, 1, 2, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.5, 0, 25, 20, 0.65, false, true, 1, 0.0, "spd_down", 5, 2)
		"rehab_peak_recovery":
			return _make("rehab_peak_recovery", "全员巅峰体能", "全体恢复 14 + 0.5×SKL 体力并赋予 SPD +5 与 +4 MP", "medic_rehab", 7, 80, 9, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.HEAL, 0.5, 14, 0, 0, 0.0, false, false, 1, 0.0, "spd_up", 5, 2, 4)

		# --- 5A. 白帽安全架构师 (net_whitehat) ---
		"whitehat_zero_day":
			return _make("whitehat_zero_day", "零日漏洞注入", "1-4格致命信息冲击：1.65倍伤害，无视掩体、穿透80%防御、DEF -5", "net_whitehat", 1, 45, 7, 1, 4, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.65, 0, 25, 15, 0.80, true, true, 1, 0.0, "def_down", 5, 2)
		"whitehat_lockdown_net":
			return _make("whitehat_lockdown_net", "全域熔断封锁", "1-3格范围封锁（半径2格）：1.1倍伤害，穿透50%防御，全员降攻 ATK -5", "net_whitehat", 4, 60, 9, 1, 3, 2, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.1, 0, 25, 5, 0.50, true, true, 1, 0.0, "atk_down", 5, 2)
		"whitehat_root_purge":
			return _make("whitehat_root_purge", "内核权限清除", "1-4格双重穿透轰击（2次1.05倍伤害，穿透75%防御，暴击+20%）", "net_whitehat", 7, 80, 11, 1, 4, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.05, 0, 25, 20, 0.75, true, true, 2)

		# --- 5B. AI 自动化工程师 (net_ai_ops) ---
		"aiops_auto_pipeline":
			return _make("aiops_auto_pipeline", "全队算力供能", "全体回复 8 MP 并获得 6 点护盾与 SPD +3（2回合）", "net_ai_ops", 1, 45, 5, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "spd_up", 3, 2, 8, 6)
		"aiops_hyper_thread":
			return _make("aiops_hyper_thread", "多线程协同指令", "1-3格高频三连数码脉冲（3次0.68倍伤害，穿透55%防御，无法反击）", "net_ai_ops", 4, 60, 8, 1, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.68, 0, 20, 10, 0.55, true, true, 3)
		"aiops_neural_matrix":
			return _make("aiops_neural_matrix", "晴空智算矩阵", "全队 ATK +6（3回合）、回复 6 MP 与 10 HP", "net_ai_ops", 7, 80, 10, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 10, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 6, 3, 6)

		# --- 6A. 烟火艺术大师 (demo_pyro) ---
		"pyro_grand_finale":
			return _make("pyro_grand_finale", "盛夏烟火大赏", "1-4格超大范围（半径2格）1.45倍礼花齐爆，无视掩体、穿透25%防御", "demo_pyro", 1, 45, 9, 1, 4, 2, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.45, 0, 15, 15, 0.25, true, true)
		"pyro_ember_cascade":
			return _make("pyro_ember_cascade", "连环星火齐发", "1-3格范围双响爆破（半径1格，2次0.88倍伤害，无视掩体）", "demo_pyro", 4, 60, 10, 1, 3, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 0.88, 0, 15, 15, 0.25, true, true, 2)
		"pyro_sky_flower":
			return _make("pyro_sky_flower", "尺玉·天华乱舞", "1-4格终极烟火礼炮（半径2格）：1.85倍范围巨伤，无视掩体，暴击+25%", "demo_pyro", 7, 80, 13, 1, 4, 2, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.85, 0, 15, 25, 0.35, true, true)

		# --- 6B. 声光电控场总监 (demo_strobe) ---
		"strobe_blinding_arc":
			return _make("strobe_blinding_arc", "极光频闪矩阵", "1-3格范围强光压制（半径2格）：1.1倍伤害，敌方降攻 ATK -5（2回合）", "demo_strobe", 1, 45, 7, 1, 3, 2, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.1, 0, 25, 5, 0.15, true, true, 1, 0.0, "atk_down", 5, 2)
		"strobe_bass_drop":
			return _make("strobe_bass_drop", "超低音气浪冲击", "1-3格定向重低音炮（半径1格）：1.4倍伤害，无视掩体并迟滞（SPD -5）", "demo_strobe", 4, 60, 8, 1, 3, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.4, 0, 20, 10, 0.30, true, true, 1, 0.0, "spd_down", 5, 2)
		"strobe_spotlight_trap":
			return _make("strobe_spotlight_trap", "主舞台聚光聚焦", "1-4格聚光锁定：1.8倍高伤点爆，穿透50%防御并令目标 DEF -6", "demo_strobe", 7, 80, 10, 1, 4, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.8, 0, 30, 20, 0.50, true, true, 1, 0.0, "def_down", 6, 3)

		# --- 7A. 职业拳王 (brawler_champion) ---
		"champ_knockout_hook":
			return _make("champ_knockout_hook", "金腰带KO重拳", "1.85倍毁灭重拳，暴击+25%，穿透35%防御，无法反击", "brawler_champion", 1, 45, 7, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.85, 0, 10, 25, 0.35, false, true)
		"champ_title_rush":
			return _make("champ_title_rush", "卫冕战三连炮拳", "连续轰出3记重拳（每次0.78倍伤害，暴击+20%，附带25%吸血）", "brawler_champion", 4, 60, 9, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.78, 0, 10, 20, 0.15, false, false, 3, 0.25)
		"champ_undying_roar":
			return _make("champ_undying_roar", "拳王终场战吼", "自身瞬间恢复 16 HP、获得 14 点护盾与 ATK +7（3回合）", "brawler_champion", 7, 80, 8, 0, 0, 0, SkillData.TargetType.SELF, SkillData.EffectKind.BUFF, 1.0, 16, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 7, 3, 0, 14)

		# --- 7B. 综合格斗教头 (brawler_mma) ---
		"mma_clinch_suplex":
			return _make("mma_clinch_suplex", "贴身过肩摔", "1.55倍擒拿重摔，穿透50%防御，附带40%吸血并破防（DEF -5）", "brawler_mma", 1, 45, 6, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.55, 0, 15, 10, 0.50, false, true, 1, 0.40, "def_down", 5, 2)
		"mma_counter_elbow":
			return _make("mma_counter_elbow", "泰拳肘膝连击", "贴身双段肘膝爆发（2次0.95倍伤害，附带45%吸血，暴击+15%）", "brawler_mma", 4, 60, 8, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.95, 0, 15, 15, 0.25, false, false, 2, 0.45)
		"mma_submission_lock":
			return _make("mma_submission_lock", "八角笼终结锁技", "1.95倍精准关节压制，穿透60%防御、50%吸血、无法反击且降攻 ATK -6", "brawler_mma", 7, 80, 10, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.95, 0, 20, 20, 0.60, false, true, 1, 0.50, "atk_down", 6, 2)

		# --- 8A. 精品烘焙大师 (fixer_roaster) ---
		"roaster_single_origin":
			return _make("roaster_single_origin", "瑰夏手冲秘酿", "为0-3格同伴恢复 20 HP、+12 MP 并赋予 ATK +5（3回合）", "fixer_roaster", 1, 45, 7, 0, 3, 0, SkillData.TargetType.ALLY_SINGLE, SkillData.EffectKind.HEAL, 0.4, 20, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 5, 3, 12)
		"roaster_aroma_wave":
			return _make("roaster_aroma_wave", "满室醇香振奋", "全队恢复 14 HP、+6 MP 与 6 点护盾，并获得 SPD +4（2回合）", "fixer_roaster", 4, 60, 9, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 14, 0, 0, 0.0, false, false, 1, 0.0, "spd_up", 4, 2, 6, 6)
		"roaster_grand_blend":
			return _make("roaster_grand_blend", "晴空冠军拼配", "全队恢复 22 HP、+8 MP 并赋予全员 ATK +6（3回合）", "fixer_roaster", 7, 80, 12, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 22, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 6, 3, 8)

		# --- 8B. 商圈谈判专家 (fixer_negotiator) ---
		"neg_silver_tongue":
			return _make("neg_silver_tongue", "王牌心理博弈", "1-3格范围话术瓦解（半径1格）：1.1倍伤害，无法反击，全敌 ATK -5", "fixer_negotiator", 1, 45, 6, 1, 3, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.1, 0, 25, 10, 0.25, true, true, 1, 0.0, "atk_down", 5, 2)
		"neg_hostile_takeover":
			return _make("neg_hostile_takeover", "强势筹码压迫", "1-3格致命攻心：1.65倍伤害，穿透45%防御、暴击+25%，令对手 DEF -5", "fixer_negotiator", 4, 60, 8, 1, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.65, 0, 25, 25, 0.45, true, true, 1, 0.0, "def_down", 5, 2)
		"neg_vip_dividend":
			return _make("neg_vip_dividend", "黑卡全员分红", "全队恢复 12 HP、+6 MP、+8 护盾，并进入士气高涨（ATK +5）", "fixer_negotiator", 7, 80, 10, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 12, 0, 0, 0.0, false, false, 1, 0.0, "atk_up", 5, 2, 6, 8)

		# --- 9A. 竞速穿越机飞手 (drone_racer) ---
		"racer_fpv_blitz":
			return _make("racer_fpv_blitz", "FPV 贴地飙速", "1-4格高速穿越机三连俯冲（3次0.68倍伤害，无视掩体、暴击+18%、无法反击）", "drone_racer", 1, 45, 7, 1, 4, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.68, 0, 20, 18, 0.25, true, true, 3)
		"racer_dive_bomb":
			return _make("racer_dive_bomb", "高速俯冲拦截", "2-4格范围俯冲冲击（半径1格）：1.35倍伤害，无视掩体并降速 SPD -5", "drone_racer", 4, 60, 8, 2, 4, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.35, 0, 20, 15, 0.25, true, true, 1, 0.0, "spd_down", 5, 2)
		"racer_afterburner":
			return _make("racer_afterburner", "极速超频穿越", "2-5格极致贯穿俯冲：2.05倍伤害，无视掩体、穿透50%防御、暴击+30%", "drone_racer", 7, 80, 11, 2, 5, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 2.05, 0, 25, 30, 0.50, true, true)

		# --- 9B. 测绘巡检专家 (drone_surveyor) ---
		"surveyor_lidar_sweep":
			return _make("surveyor_lidar_sweep", "激光雷达全域测绘", "2-5格大范围扫描（半径2格）：1.05倍伤害，无视掩体，全敌 DEF -5", "drone_surveyor", 1, 45, 7, 2, 5, 2, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.05, 0, 30, 10, 0.30, true, true, 1, 0.0, "def_down", 5, 3)
		"surveyor_supply_drop":
			return _make("surveyor_supply_drop", "编队全员空投", "全队恢复 14 + 0.5×SKL 体力、+5 MP 与 8 点护盾", "drone_surveyor", 4, 60, 9, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.HEAL, 0.5, 14, 0, 0, 0.0, false, false, 1, 0.0, "def_up", 3, 2, 5, 8)
		"surveyor_orbital_lock":
			return _make("surveyor_orbital_lock", "卫星级精准制导", "2-5格必中穿甲打击：1.85倍伤害，命中+40%、穿透70%防御、无法反击", "drone_surveyor", 7, 80, 10, 2, 5, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.85, 0, 40, 20, 0.70, true, true)

		# --- 10A. 极限特技替身 (parkour_stunt) ---
		"stunt_wall_rebound":
			return _make("stunt_wall_rebound", "蹬墙回旋踢", "1-3格借力飞跃踢击：1.65倍伤害，无视掩体、暴击+30%、无法反击", "parkour_stunt", 1, 45, 6, 1, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.65, 0, 15, 30, 0.30, true, true)
		"stunt_daredevil_drop":
			return _make("stunt_daredevil_drop", "天降特技重落", "1-3格高空飞扑（半径1格）：1.4倍范围伤害，暴击+20%，附带30%吸血", "parkour_stunt", 4, 60, 8, 1, 3, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.4, 0, 15, 20, 0.25, true, true, 1, 0.30)
		"stunt_wire_counter":
			return _make("stunt_wire_counter", "威亚极限绝杀", "1-3格三段凌空特技连击（3次0.78倍伤害，暴击+25%，穿透40%防御）", "parkour_stunt", 7, 80, 11, 1, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 0.78, 0, 20, 25, 0.40, true, true, 3)

		# --- 10B. 城市疾行信使 (parkour_courier) ---
		"courier_express_relay":
			return _make("courier_express_relay", "极速接力号角", "全队加速冲锋：全员 SPD +6、ATK +3（2回合）并回复 4 MP", "parkour_courier", 1, 45, 6, 0, 0, 0, SkillData.TargetType.ALLY_ALL, SkillData.EffectKind.BUFF, 1.0, 0, 0, 0, 0.0, false, false, 1, 0.0, "spd_up", 6, 2, 4)
		"courier_med_drop":
			return _make("courier_med_drop", "闪送战地急救", "为0-3格同伴疾速投送急救包：复苏或恢复 26 + 0.7×SKL 体力并 +6 MP", "parkour_courier", 4, 60, 8, 0, 3, 0, SkillData.TargetType.ALLY_SINGLE, SkillData.EffectKind.REVIVE, 0.7, 26, 0, 0, 0.0, false, false, 1, 0.0, "spd_up", 4, 2, 6)
		"courier_sonic_sprint":
			return _make("courier_sonic_sprint", "音速穿梭连踢", "1-3格超高速突击（2次1.05倍伤害，无法反击，降速 SPD -5）", "parkour_courier", 7, 80, 9, 1, 3, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.05, 0, 20, 20, 0.30, true, true, 2, 0.0, "spd_down", 5, 2)

		# --- 敌方与头目专属技能 ---
		"boss_crusher":
			return _make("boss_crusher", "铁臂重勾拳", "头目技：1.45倍势大力沉的重拳并震散防御（DEF -3）", "enemy", 1, 0, 5, 1, 1, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.45, 0, 15, 10, 0.0, false, false, 1, 0.0, "def_down", 3, 2)
		"boss_snipe_barrage":
			return _make("boss_snipe_barrage", "绝杀三连飞镖", "头目技：2-4格高伤点射（1.35倍伤害，无视障碍且穿透35%防御）", "enemy", 1, 0, 6, 2, 4, 0, SkillData.TargetType.ENEMY_SINGLE, SkillData.EffectKind.DAMAGE, 1.35, 0, 20, 15, 0.35, true, true)
		"boss_emp_wave":
			return _make("boss_emp_wave", "高分贝扩音冲击", "头目技：1-3格范围声浪震慑（半径1格，1.15倍伤害，无视障碍并降速 SPD -3）", "enemy", 1, 0, 7, 1, 3, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 1.15, 0, 20, 5, 0.25, true, true, 1, 0.0, "spd_down", 3, 2)
		"enemy_grenade":
			return _make("enemy_grenade", "恶作剧烟雾礼炮", "1-2格范围声光骚扰（半径1格）：0.95倍伤害，无视障碍", "enemy", 1, 0, 5, 1, 2, 1, SkillData.TargetType.ENEMY_AOE, SkillData.EffectKind.DAMAGE, 0.95, 0, 15, 0, 0.0, true, true)
	return null


static func get_skills_for_job(job_key: String) -> Array[SkillData]:
	var result: Array[SkillData] = []
	for sid in ALL_PLAYER_SKILL_IDS:
		var s: SkillData = get_skill(sid)
		if s != null and s.job_key == job_key:
			result.append(s)
	return result
