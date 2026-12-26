# DECISIONS.md — 架构与设计决策记录 (ADR)

本文件记录项目关键决策，避免多 Agent 接力时反复推翻已定方案。

---

## ADR-001：引擎与资产管线采用 Godot 4.8 + Blender 4.4.3（脚本化/无头优先）

- **日期**：2026-12-14
- **状态**：已采纳
- **背景**：用户已安装 Godot 4.8 与 Blender 4.4.3，拥有程序开发经验但无游戏开发经验，希望以高 AI 额度驱动开发。
- **决策**：
  - 使用 **Godot 4.8** 作为游戏引擎：`.gd` / `.tscn` / `.tres` 均为纯文本，极易被 AI 阅读、生成、diff 和用 `--headless` 自动化测试。
  - 使用 **Blender 4.4.3** 作为 3D 资产管线：通过 `blender --background --python` 无头脚本程序化生成网格、材质与 `.glb` 导出，避免 AI 无法直接操作 GUI 建模软件的瓶颈。
- **影响**：所有程序化资产需保留生成脚本在 `tools/blender/`，导出产物放在 `assets/generated/`，确保可复现。

---

## ADR-002：多 Agent 接力机制

- **日期**：2026-12-14
- **状态**：已采纳
- **背景**：本项目为长期 side-project，会跨多个对话与 Agent 会话持续推进，需要防止上下文丢失。
- **决策**：建立 `AGENTS.md`（规范）+ `docs/HANDOFF.md`（状态板与交接日志）+ `docs/DECISIONS.md`（决策日志）三件套，要求每次会话开始先读、结束必更。
- **影响**：后续所有功能分支与原型开发均需遵循该交接流程。

---

## ADR-003：选定方向 B（火纹战斗 × Troubleshooter 职业/特质）与极简两屏架构

- **日期**：2026-12-14
- **状态**：已采纳
- **背景**：用户希望降低美术与剧情负担，先做出好玩的战棋战斗核心，后续再补齐局外资源管理主界面。
- **决策**：
  - 核心玩法锁定**方向 B**：类《火焰纹章》格子战棋战斗（移动、掩体地形、透明战斗预测、命中/暴击/追击/反击）+ 类《Troubleshooter: Abandoned Children》现代都市奇幻职业与特质（Mastery）构筑。
  - 整体采用**极简两屏结构**（局外资源管理主界面 ↔ 战棋战斗），省去剧情演出、角色个人故事与大世界探索系统。
  - **Phase 1** 聚焦战斗核心垂直切片（Combat Core Vertical Slice）；**Phase 2** 再接入局外资源管理主界面。
- **影响**：`game/` 工程以 `scenes/battle.tscn` 为 Phase 1 主入口，所有数值与特质通过 `Resource` 数据驱动以便后续与局外界面衔接。

---

## ADR-004：Phase 4 现代都市 RPG 全循环重构（转职/蓝条 + DP/BP/信用点三轨经济 + 2D 网格迷宫连战）

- **日期**：2026-12-15
- **状态**：已采纳
- **背景**：在既有战棋核心与都市 Hub 基础上，用户希望建立完整的现代都市 RPG 养成与探索循环，同时暂缓高成本剧情演出与精细 3D 角色建模。
- **决策**：
  - **职业与蓝条系统**：保留每名干员 1 个专属职业（防暴盾卫/夜行剑客/战术狙击手），新增 5 个现代都市通用职业（急救医师/网络骇客/爆破技师/地下拳手/公关顾问）；引入单位蓝条 MP 与主动技能（单体/AOE/治疗/增益/减益/复苏），实行「角色等级 + 职业等级」双轨成长。
  - **三轨经济与局外成长**：
    - **个人 DP（研习点）**：随角色 EXP 与职业 EXP 同步产出，低 DP 学习已转职职业的主/被动技能（支持跨职业继承装配），高 DP 扩容技能栏/特质栏上限。
    - **BP（战历点）**：战斗胜利给予大量 BP、战败/撤退也给予中等保底 BP，用于在特训道场永久提升基础属性（类 Rogue 局外成长）。
    - **信用点（Credits）**：用于购买恢复/复苏补剂与武器（按近战/远程/战术大类匹配职业）、通用防具、通用饰品；**暂不引入装备等级强化**，通过稀有度词条与 Boss 唯一掉落装备区分强度。
  - **2D 网格迷宫连战**：城市地图出击点升级为 3 座 2D 网格地下城（迷雾、WASD/点击寻路、宝箱、安全屋存档点、Boss 战），战间保留 HP/MP，战败可回到安全屋读档或回城并保留 BP 成长。
- **影响**：新增 `SkillData`/`JobData`/`ItemData` 与对应 Catalog、`dungeon.tscn` 与 `dungeon_controller.gd`，`GameState` 存档版本升级为 `save_version = 2`。

---

## ADR-005：迷宫地点扩充（地下温泉 / 正向奇遇抉择与记忆标识 / 8折游商 / 侦察终端）

- **日期**：2026-12-15
- **状态**：已采纳
- **背景**：为丰富 2D 网格迷宫连战途中的探索乐趣与战术决策，需要增加除宝箱与安全屋外的多元地点，并减少玩家面对重复随机事件选项时的记忆负担。
- **决策**：
  - **地下温泉 / 霓虹钱汤 (`H`)**：一次性免费满回全队 HP/MP（阵亡队友复苏 50%），并附加下场战斗【DEF +2、护盾 +6】。
  - **随机奇遇事件 (`?`)**：共 8 个现代都市奇遇，每处包含 3 个**正面收益选项**；未曾选过的选项显示「未知效果 · 首次抉择」，一旦选过即永久记录至 `discovered_event_choices` 并持久化到存档，再次遇到同一选项时直接高亮标明已知效果。
  - **迷宫地下游商 (`M`)**：8 折出售紧急恢复补剂与适配装备，支持迷宫内按需补仓。
  - **城区侦察终端 (`T`)**：破除本层全部战争迷雾（全图点亮，可直接点击任意地板寻路），并奖励 BP 与全员职业 EXP。
- **影响**：新增 `DungeonEventCatalog`，扩展 `DungeonCatalog`、`GameStateData`、`DungeonController`、`BattleController` 与 `HubController`。

---

## ADR-006：Phase 5 掌机级界面美术升级、独立角色/转职殿堂页、个人 BP 独立通胀与火纹式直观战棋血条预览

- **日期**：2026-12-18
- **状态**：已采纳
- **背景**：Phase 4/4.5 跑通了玩法闭环，但 Hub 全部功能挤在单一弹窗、纯文字战斗预测分散玩家视线、共用 BP 池产出偏低且跨角色连带通胀、通用职业在不同角色上缺乏个性差异，整体体感偏向廉价网页小游戏。
- **决策**：
  1. **掌机级统一 UI 主题与定制美术资源**：建立 `UITheme`（`game/scripts/ui/ui_theme.gd`）统一深海蓝黑玻璃卡片、高亮徽章、属性进度条与交互按钮样式；生成 4 张场景背景图（`bg_roster`/`bg_class_hall`/`bg_dojo`/`bg_armory`）与 8 枚职业徽章（`game/assets/art/jobs/job_*.jpg`）。
  2. **独立【干员档案页】与【职业殿堂页】**：
     - `scenes/character_page.tscn`：展示大立绘、双轨经验条、综合属性条、角色天赋、升级成长率、跨职业技能/特质装配与装备整备。
     - `scenes/class_hall.tscn`：展示 8 职业详细介绍、角色适配特化预览、转职属性/成长率对比条、以及 `JLv.1 → JLv.2 → JLv.3 → JLv.4 精通印记` 四阶段可视化职业技能路线图（支持路线图内一键 DP 研习与装配）。
  3. **角色属性成长率与通用职业角色特化**：为 3 名干员设定差异化个人成长率，并建立 3×5 = 15 组通用职业角色特化矩阵（`JobCatalog.get_character_job_affinity`），使同一通用职业在不同角色身上拥有不同子称号、属性/命中/暴击/回避修正与成长倾向；升级采用确定性固定成长累加器（`growth_accum`），JLv.4 自动解锁永久精通印记加成。
  4. **分角色 BP 经济与独立通胀机制**：BP 从全队共用改为每名干员独立钱包（初始 50 BP，战斗胜利每名干员获 40~160 BP、战败保底 20~80 BP），且强化通胀公式 `15 + bp_upgrades_count * 3 + stat_lv * 3` 严格按单角色独立计算（A 强化多次后 B/C 通胀度仍为 0）。存档版本升级为 `SAVE_VERSION = 3` 并兼容迁移 v2 存档。
  5. **推荐等级与火纹式直观战棋预览**：全部迷宫与遭遇战补充 `recommended_level` 及相对小队均级的危险度评级；战棋战场升级为 2D 世界投影血条（`BattleHUD.OnGridOverlayLayer`），悬停/选敌或瞄准单体/AOE 技能时直接在目标与反击方的战场血条上以高对比度金琥珀脉冲段显示预计扣血比例与 `☠必杀` 提示，配套底部技能快捷栏（悬停预览全射程与 AOE 溅射区）、蓝移动+红攻击外圈、移动路径预览及 `[R]` 敌方危险区开关。
- **影响**：新增 `UITheme`、`character_page.tscn/.gd`、`class_hall.tscn/.gd` 与 12 张美术资产；升级 `JobData`、`JobCatalog`、`UnitData`、`GameStateData`（v3）、`DungeonCatalog`、`CombatResolver`、`HubController`、`DungeonController`、`UnitView`、`BattleHUD`、`BattleController`。

---

## ADR-007：基底画风转向明亮日系 Galgame 视觉小说风，全职业/技能/商品/迷宫现代都市日常化重命名

- **日期**：2026-12-18
- **状态**：已采纳
- **背景**：暗黑赛博霓虹风格与硬核军事/科幻命名（如“爆破技师”“防暴外骨骼”“脉冲手套”）带有较重古早 Flash/AI 味，用户希望趁工程初期将整体基底转向参考《高考恋爱一百天》《甜蜜女友》的明亮清爽现代都市 Galgame 视觉小说画风，并将职业、技能与商品全面替换为贴近日常现代都市生活的称谓。
- **决策**：
  1. **明亮晴空 Galgame UI 基底**：重构 `UITheme` 为暖白毛玻璃卡片（`#FFFDF9`）、天蓝/樱粉/蜜杏/薄荷柔和点缀色与深炭蓝正文字体；3D 战场天空切换为晴朗日间蓝天；新增可复现脚本 `tools/generate_galgame_art.py` 生成晴空小镇地图与 4 张日间室内背景（`city_map.svg`、`bg_roster.svg`、`bg_class_hall.svg`、`bg_dojo.svg`、`bg_armory.svg`）及柔和奶油徽章职业图标（`job_*.svg` + `job_netrunner.png`），并替换凯尔立绘为日系 Galgame 日间街景风（林澈/苏晚立绘待图像生成额度重置后同步替换）。
  2. **现代都市日常化命名体系（保留全部内部 ID 兼容）**：
     - 8 大职业：`社区安保队长`、`剑道社主将`、`射箭馆教练`（专属）+ `急诊护士`、`全栈程序员`、`舞台特效师`、`拳击健身教练`、`咖啡馆主理人`（通用），配套 15 组日常化角色特化称号（如骨科男护、机房运维老哥、重型搭台技师、温柔特护护士长等）。
     - 同步重命名全部 28 个主动技能、25 个被动特质、26 件补给/器材/服饰/配饰/限定纪念品、3 座街区探索场景及全部对手/头目称谓。
- **影响**：新增 `tools/generate_galgame_art.py` 与原生 Godot SVG 资产，更新 `UITheme`、全部 5 个 UI/战斗场景与核心 Catalog 文件。

---

## ADR-008：隔离原型 `kf_arena/`（Killing Floor 2 × Payday 2 构筑风 3D FPS 波次生存）

- **日期**：2026-12-19
- **状态**：已采纳
- **背景**：用户希望在仓库内新开一个与现有战棋工程（`game/`）完全隔离的文件夹，快速搭建类 Killing Floor 玩法但更换主题（非丧尸）的第一人称波次生存完整骨架，包含场地建模、FPS HUD 与小地图、6 大职业与专属副武器惩罚、18 把枪械与改枪、慷慨经济 + `1000:1` 局外货币兑换以及与职业等级构筑分离的局外成长系统。
- **决策**：
  1. **完全隔离工程**：在仓库根目录新建独立 Godot 4.8 工程 `kf_arena/`（不修改 `game/` 下任何文件）。
  2. **非丧尸主题——失控机核工厂（Aether Foundry）**：使用无头 Blender 4.4.3 脚本一键生成 30 个 `.glb`（6 场地/交互/拾取物 + 18 枪械 + 6 敌方自律机核）及 `arena_layout.json`、`weapon_anchors.json`，坐标统一按 `(bx, by, bz) -> (bx, bz, -by)` 对齐视觉、物理碰撞体、斜坡与小地图。
  3. **6 大职业 × 专属副武器惩罚 × KF2/Payday 核心机制**：`medic`（Inspire/治疗镖）、`pyro`（爆燃抗性 -55%/Grinder/余火）、`breacher`（Anarchist 护甲闸门/穿透）、`phantom`（Rogue 闪避/Rack 'Em Up）、`demo`（Stoic 延迟伤害池 + `[Q]` 净化酒壶/低血震荡波）、`marksman`（Graze 爆头溅射/显血显隐/专注）。非本职使用专属副武器显式受限（如治疗量 32%、短喷伤害 55%/射程 42%/换弹慢 2 倍等）。
  4. **经济与局外成长彻底分离**：局内现金击杀/波次慷慨给付，支持 4 轨改枪与 `1000 Cash = 1 Vault Core` 兑换；`Meta Vault` 存放 8 项全局渐进升级与 6 职业专精，与职业 Lv 2/4/6/8/10 构筑天赋解耦。
- **影响**：新增 `kf_arena/` 目录（完整工程、Blender 脚本、30 个 GLB、GDScript 核心/FPS/UI 及 3 组无头测试脚本）。

---

## ADR-009：如龙 7/8 式严格职业绑定武器体系、男女/通用服饰配饰、全屏装备百货与多页无缝直达导航

- **日期**：2026-12-19
- **状态**：已采纳
- **背景**：原有装备系统仅按近战/远程/战术 3 大类粗分且商品数量偏少，服装饰品无性别区分，商店挤在 Hub 小弹窗中既无法一目了然看到队伍适配与属性涨跌，也无法与同伴档案页、职业沙龙页直接互通。
- **决策**：
  1. **严格职业绑定武器树（8 职业 × T1→T3 商店阶梯 + T4 头目传世限定）**：
     - `ItemData` 新增 `required_job_key`、`gear_tier`（1~4）与 `gender_req`（`ANY / MALE / FEMALE`）；`UnitData` 新增 `gender`（凯尔/林澈为 `♂男性`，苏晚为 `♀女性`）。
     - 为全部 8 个职业分别打造专属武器系（防暴棍盾 / 剑道竹剑 / 竞技长弓 / 急诊医疗具 / 移动开发终端 / 舞台声光筒 / 拳击格斗套 / 手冲咖啡器），每职业提供严格递增的 T1 入门 → T2 进阶 → T3 专业商店武器（共 24 把）及 3 把 T4 头目限定武器；转职严格按 `required_job_key` 退回旧武器并优先换上储物柜最强本职武器或免费补发本职 T1 基础武器。
  2. **服装饰品区分男女或不限**：
     - 扩充至 9 件服饰与 9 件配饰（分别覆盖 `男女通用`、`♂ 仅限男性`、`♀ 仅限女性` 各 3 档），并在装备与商店界面强制校验并明示性别徽章。
  3. **独立全屏【商店街装备百货】与实时 `↑` / `↓` 对比**：
     - 新增 `scenes/armory_shop.tscn` + `scripts/ui/armory_shop.gd`（同步纳入后台预热缓存），每件武器显式标注职业限定与当前队伍可装备角色，每件装备按角色已装备物品实时计算逐项属性差并显示绿色 `↑` / 红色 `↓` 徽章，支持右侧栏实时对比、一键「购买并立即给 XX 装备」以及闲置装备 50% 回售（头目限定受保护不可误卖）。
     - 同步升级迷宫 8 折流动小摊、休息站整备及同伴档案页仓库，统一显示职业/性别标签与 `↑`/`↓` 数值对比。
  4. **多页面无缝直达导航**：
     - 抽象 `UITheme.add_town_nav_buttons()`，在街区地图、同伴档案、职业沙龙、装备百货四大页面顶部提供统一一键直达导航与统一快捷键（`[1] 同伴档案`、`[2] 职业沙龙`、`[3] 装备百货`、`[ESC] 街区地图`、`[TAB] 切换干员`），并支持职业沙龙/同伴档案/主城小队条带职业筛选条件一键直跳商店对应武器栏。
  5. **存档兼容迁移（`SAVE_VERSION = 4`）**：读取 v2/v3 旧存档时自动执行 `_sanitize_unit_equipment()` 清洗不合职业/性别的旧装备并安全退回储物柜，确保绝不空手或报错。
- **影响**：升级 `ItemData`、`UnitData`、`JobCatalog`、`ItemCatalog`、`GameStateData`（v4）、`DungeonCatalog`、`UITheme`、`character_page.gd`、`class_hall.gd`、`hub_controller.gd`、`dungeon_controller.gd`，新增 `scenes/armory_shop.tscn` 与 `scripts/ui/armory_shop.gd`，扩充 `test_phase4_rpg.gd` 与 `test_scenes_smoke.gd`。

---

## ADR-010：Phase 6 升级差分演出弹窗、30 职业分叉进阶树（`JLv.1→10`）、Troubleshooter 特质共鸣套装与晴空周历行动经济

- **日期**：2026-12-26
- **状态**：已采纳
- **背景**：在 Phase 5.9 跑通如龙 7/8 职业武器与装备百货后，游戏仍存在四大成长与循环短板：（1）升级时缺少直观页面展示六维属性增量与新解锁项；（2）职业池仅 8 个平级职业且 `JLv.1→4` 纵深过短；（3）缺少类《Troubleshooter: Abandoned Children》基础职业向上分叉成多条进阶子职业的进阶树与跨职特质构筑共鸣；（4）天数与昼夜时段仅作为装饰计数器，没有任何策略差异、限制或阶段目标。
- **决策**：
  1. **事件驱动升级差分快照 + 全局火纹式升级演出 (`LevelUpOverlay`)**：
     - `UnitData` 新增 `add_exp_detailed()` / `add_job_exp_detailed()`，精确捕获升级前后六维快照、属性增量、DP 收益、新解锁技能/特质、JLv.5 进阶解锁与 JLv.10 宗师冠冕；`GameStateData` 统一维护 `pending_level_up_records` 队列，确保战斗胜利、兼职打工、道馆演练、社团茶话会与迷宫奇遇/导览屏升级全部弹出统一的双色属性增量庆典弹窗。
  2. **30 职业 DAG 进阶分叉树（10 基础 + 20 进阶）+ `JLv.1→10` 纵深**：
     - 在原有 8 基础职业外新增 `无人机摄影师 (drone_pilot)` 与 `街头跑酷教练 (parkour_coach)` 共 10 大基础职业，全部职业上限拉长至 `JLv.10`（渐进经验曲线 `60→190`，`JLv.5` 里程碑 + 双分支进阶解锁，`JLv.10` 永久宗师冠冕）。
     - 每个基础职业向上分叉为 **2 条机制迥异的 Tier 2 进阶子职业**（共 20 个进阶职业，合计 30 职业、104 个技能、79 个带标签特质），`tools/generate_galgame_art.py` 同步生成全部 30 枚徽章图标（进阶职带金色皇冠虚线环）。
     - **武器系无缝传承**：Tier 2 子职业通过 `weapon_family_key` 自动继承母职业的 T1~T3 专属武器并解锁全 10 系 **T4 宗师神兵**（共 40 把商店武器 + 3 把头目限定）。
  3. **Troubleshooter 灵魂机制——特质共鸣套装 (`SynergyCatalog`)**：
     - 全部玩家被动特质引入 10 类战术标签，实装 **14 套免费激活的特质共鸣套装**（10 套同系 2 件套 + 4 套跨职黄金双系组合：`★ 不动明王 / ★ 瞬影狙击 / ★ 晴空治愈之风 / ★ 过载脉冲网`），由 `UnitState` 与 `CombatResolver` 实时结算。
  4. **晴空周历与都市行动经济 (`CalendarCatalog`)**：
     - 区分「自由整备（0 时段消耗）」与「都市日程行动（耗 1 时段，每日 白天/黄昏/夜晚 3 时段）」，引入 **昼夜差异**（白天打工/演练加成、黄昏 85 折特卖与茶话会 DP+30%、夜晚战斗 BP+25%/职EXP+20%）、**周一~周日七日节律**（补给8折/BP-15%/DP-15%/双薪/幸运/演习/免费周日野餐）、**每日天气 Buff**、**小队士气与连轴疲惫节律**（新增【社团茶话会】与【休整至次日】）以及 **3 个滚动倒计时限时都市委托板**。
  5. **存档升级 `SAVE_VERSION = 5`**：向下兼容 v2/v3/v4 旧存档无损迁移。
- **影响**：新增 `SynergyCatalog`、`CalendarCatalog`、`LevelUpOverlay` 与 `test_phase6_systems.gd`；全面升级 `JobData`、`JobCatalog`、`MasteryData`、`MasteryCatalog`、`SkillCatalog`、`ItemCatalog`、`UnitData`、`UnitState`、`CombatResolver`、`GameStateData`（v5）、`BattleController`、`BattleHUD`、`ClassHall`、`CharacterPage`、`ArmoryShop`、`HubController`、`DungeonController` 及 `tools/generate_galgame_art.py`。

---

## ADR-011：隔离原型 `kf_arena/` V5 多地图大尺度扩建 + 自律炮塔「堡垒机工」 + 反世界观计步「暴走万步王」

- **日期**：2026-12-26
- **状态**：已采纳
- **背景**：用户希望在隔离 3D FPS 工程 `kf_arena/` 中大幅扩展地图规模并新增多张可选地图，同时加入一个放置机枪塔的防御/阵地职业，以及一个打破科幻世界观、靠走路积攒资源并可通过 Build 走向“极限移速流”或“走路威力流”的娱乐向职业。
- **决策**：
  1. **数据驱动多战场架构（`MapCatalog`）与 3 张大尺度 3D 地图**：
     - 彻底解耦硬编码场地尺寸/照明/刷怪扇区/斜坡寻路，统一由 `MapCatalog` + 每张地图专属 `arena_layout_<map_id>.json` 驱动。
     - 扩建 `foundry_atrium`（56×56m → **84×84m**，2.25× 面积，东西双高台+北侧跨桥+4 斜坡+2 弹射垫），并新增 `cryo_vault`（**92×92m** 零度冷库枢纽，四角高台+4 弹射垫+冰蓝光照）与 `skybridge_transit`（**108×68m** 黄昏高空磁轨站，4 节停靠磁轨列车掩体+中央高架大厅+3 弹射垫）。全 3 图统一支持 8 破拆闸门、8 物资点、动态小地图缩放与跨图斜坡寻路。
  2. **第 9 职业「堡垒机工 (`engineer`)」与 3D 自律炮塔实体（`DeployableTurret`）**：
     - Blender 导出双部件可旋转 3D 炮塔（`turret_sentry_base.glb` + `turret_sentry_head.glb`），`[Q]` 地面射线部署/近距维护超频；专属副手 `rivet_wrench_gun` 右键发射远程维修超频束或优先集火标记（全塔 +35% 伤）；配套 60 发主武 `smart_pulse_lmg` 及 5 层双分支天赋（三联微塔阵 vs 重装堡垒炮、弹药再生仪 vs 电弧防御塔、纳米自修嘲讽甲 vs 微型导弹巢、EMP 自毁核 vs 猎杀协同网、全塔超频协议 vs 宙斯盾力场）。
  3. **第 10 职业「暴走万步王 (`strider`)」与动能位移资源引擎**：
     - 刻意反科幻基调的微信步数霸榜战神：实时累积步行/疾跑步数，每 100 步自动印钞（+$25/+$60）+ 回血 + 回甲 + 充能 OC；移速线性转化为全武器伤害。
     - 专属副手 `selfie_power_stick`（钛合金霓虹粉补光自拍杆，右键消耗 80 步引爆 360° 朋友圈闪光波）与复古主武 `boombox_woofer`（广场舞低音炮，穿透声波震晕机核）；5 层天赋严格分叉为**左线·极限移速流**（碳板竞速跑鞋/破风滑步/多普勒动能弹/极限心率200/闪电侠十万步）与**右线·步威毁天流**（负重沙袋震地步/万步红包翻倍/广场舞震地步/人肉战车撞击/每 500 步微信榜一金色核爆）。
  4. **存档升级至 `version = 3`**：持久化 `selected_map`、10 职业等级/转生与 10 项独有职业圣物（零重复）。
- **影响**：新增 `map_catalog.gd`、`deployable_turret.gd`、3 张大型地图 GLB/JSON 与战术蓝图 SVG、4 把新武器 3D/SVG 资产；升级 `arena_builder.gd`、`wave_director.gd`、`enemy_unit.gd`、`player_controller.gd`、`arena_controller.gd`、`weapon_viewmodel.gd`、`perk_catalog.gd`、`weapon_catalog.gd`、`meta_catalog.gd`、`save_manager.gd`、`asset_cache.gd`、`minimap_control.gd`、`fps_hud.gd`、`lobby_deploy_page.gd`、`lobby_armory_page.gd`、`lobby_vault_page.gd` 及全部 3 组测试套件。

---

## ADR-012：隔离原型 `kf_arena/` V6 — 第一人称兵线塔防模式「圣盾防线 (AEGIS TD)」+ 跨全模式 CoD 式战术连杀与一次性大规模杀伤性武器 (WMD)

- **日期**：2026-12-26
- **状态**：已采纳
- **背景**：用户希望在 `kf_arena/` 中新增两项高度契合的爽游大系统：（1）类 CoD 可采购/连杀解锁的一次性大规模杀伤性武器（单兵核弹筒、武装直升机支援、定点轰炸等）；（2）嵌在 `kf_arena` 内作为独立模式的「王国保卫战 × 猴子扎气球」风格第一人称固定基座兵线塔防（非兽人必须死地形陷阱），玩家作为核心 FPS 射手正面突突突海量密集敌潮，防御塔主打辅助增幅/控场/漏网兜底，对抗 Boss 与海啸级怪潮时呼叫 WMD 清场。
- **决策**：
  1. **共享成长基底的多模式架构（`aegis_td` / `aegis_td_endless`）**：在 `LobbyDeployPage` 扩展为 4 玩法模式（标准 5 波生存 / 无尽生存 / 圣盾防线 10 波塔防 / 圣盾防线无尽塔防），100% 复用 10 大职业、Lv.25 转生、28 把改枪武器与 1000:1 金库核心循环。
  2. **专属 116×72m 双兵线 3D 塔防战场（`aegis_conduit`）**：新增 `kf_arena/tools/blender/generate_v6_assets.py` 程序化生成双侧 S 弯汇流发光兵线、中央 4.2m 高架狙击天桥、4 座动能弹射垫、14 座固定全息基座（`P01..P14`）及 5m 圣盾聚变核心（`aegis_core.glb` · 20 耐久）。
  3. **6 大「玩家主 C × 塔做乘数」辅助协同防御塔（`TowerCatalog` + `DefenseTower`）**：实装脉冲补刀哨塔、液氮脆化力场塔、电弧破甲线圈、纳米补给共振塔（站内射速/换弹/回血/免耗弹/量子印钞 + WMD 75 折）、重力奇点聚怪塔、跨线重型导弹巢；每塔均支持 **T1→T3 + Kingdom Rush 式二选一终极分支**、**Bloons 4 档索敌优先级（First/Strong/Close/Fast）**，以及堡垒机工扳手枪远程超频联动。
  4. **零打断双模态管塔交互（`TowerDefenseManager` + `TowerCommandUI`）**：支持 24m 准星隔空按 `[F]` 秒建/秒升（空基座支持 `[1..6]` 快捷键）以及随时按 `[Tab]` 切入 45° 高清俯瞰指挥沙盘（战斗中自动 0.25× 缓时，左键直点任意基座 + 一键全塔超频）。
  5. **高密度 Bloons 分层敌潮引擎**：在 `EnemyCatalog` / `EnemyUnit` 新增 4 种高密度塔防敌机（`micro_swarmer` 蜂群微核、`splitter_carrier` 死亡裂变 4 只微核的分裂母舰、`hover_skimmer` 3.6m 空中悬浮无人机、`phase_runner` 高速相位破盾舰）及高性能航点样条跟随器（支持同屏 42+ 敌机流畅割草）。
  6. **跨全模式 CoD 战术连杀与 6 大 3D 实景 WMD（`KillstreakCatalog` + `KillstreakManager`）**：支持现金采购（军火商新增第 4 页签 `🚀 战略支援 WMD (6)`）与连续击杀 Scorestreak 积分免费解锁，装入 `[4][5][6]` 槽位；实装 3D 瓦尔基里单兵核弹筒（2 发）、3D 隐形强击机串联定点轰炸、3D 武装直升机盘旋 25s 支援（双旋翼高速旋转 + 30mm 机炮 + 九头蛇火箭）、26m 天基 EMP 黑幕、可准星实时引导的 6.5m 轨道离子光柱，以及全图蘑菇云战术微核。
- **影响**：新增 `generate_v6_assets.py`（26 个新 GLB + `arena_layout_aegis_conduit.json`）、`killstreak_catalog.gd`、`tower_catalog.gd`、`killstreak_manager.gd`、`defense_tower.gd`、`tower_defense_manager.gd`、`tower_radial_ui.gd`、`test_v6_td_and_wmd.gd`；升级 `generate_ui_svgs.py`（67→84 SVG）、`map_catalog.gd`、`enemy_catalog.gd`、`economy_manager.gd`、`asset_cache.gd`、`sfx_synth.gd`、`weapon_viewmodel.gd`、`enemy_unit.gd`、`wave_director.gd`、`player_controller.gd`、`arena_controller.gd`、`trader_ui.gd`、`lobby_deploy_page.gd`、`fps_hud.gd`、`minimap_control.gd`、`project.godot` 及全套 4 组自动化测试。





