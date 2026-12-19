# HANDOFF.md — 多 Agent 接力状态板

> 新会话接手时，请先阅读 `AGENTS.md` 与本文件，再继续推进工作。

## 当前阶段

- **Phase 5.7：试玩体验精修（`game/`）已完成**
- **隔离原型 `kf_arena/`（Aether Foundry / 失控机核清剿 — 3D FPS 波次生存 V4 刷子/转生/8职业/24武器/零顿卡大扩张）已完成并通过全量 3 组无头测试与实机 GPU 截屏复核**
- **下一阶段**：
  1. 待 Nano Banana 图像生成额度冷却恢复后，可按与新版 `portrait_kyle.jpg` 一致的日系日常休闲服装重绘 `portrait_linche.jpg` 与 `portrait_suwan.jpg`（当前已完成暖阳虚化背景与色调和谐化处理，与 Galgame 主城无缝融合）。
  2. 根据实机试玩反馈扩展音效/BGM、更多都市日常事件、同伴好感度/剧情对话或高阶进阶职业。

## 已完成事项

1. **掌机级美术资源与统一 UI 主题 (`UITheme`)**：
   - 生成 4 张高契合度都市赛博战术场景背景（`bg_roster.jpg`、`bg_class_hall.jpg`、`bg_dojo.jpg`、`bg_armory.jpg`）与 8 枚全职业六边形徽章图标（`game/assets/art/jobs/job_*.jpg`）。
   - 新增 `game/scripts/ui/ui_theme.gd`（`class_name UITheme`），统一深色玻璃卡片、左accent边框、状态徽章、属性进度条与悬停按钮样式，彻底告别廉价默认控件外观。
2. **独立【干员档案页】与【职业殿堂页】（含技能路线图与角色特化）**：
   - 新增 `scenes/character_page.tscn` + `scripts/ui/character_page.gd`：完整呈现干员大立绘、代号/天赋、双轨 EXP 条、综合属性条、角色+职业综合成长率、跨职业技能/特质装配、高 DP 扩栏及装备整备。
   - 新增 `scenes/class_hall.tscn` + `scripts/ui/class_hall.gd`：完整呈现 8 职业介绍、角色适配特化（同一通用职业在凯尔/林澈/苏晚身上呈现不同子称号、属性/命中/暴击/回避修正与成长倾向）、转职前后属性与成长率绿红 Delta 对比条，以及 `JLv.1 → JLv.2 → JLv.3 → JLv.4 精通印记` 四阶段可视化职业技能路线图（支持直接在路线图节点上消费 DP 研习与装配）。
   - `UnitData` 升级为基于角色个人成长率 + 职业成长修正 + 角色适配修正的确定性固定成长累加器（`growth_accum`），并新增 JLv.4 职业精通永久属性奖励（`mastered_jobs`）。
3. **分角色 BP 经济与独立通胀机制（`SAVE_VERSION = 3`）**：
   - BP 改为每名干员独立钱包（初始 50 BP），普通遭遇战胜利全员各获 +40~108 BP、Boss 战全员各获 +90~160 BP（战败保底全员各 +20~80 BP），赢一场即可让每名角色畅爽连点 2~3 次强化。
   - 通胀公式 `15 + unit.bp_upgrades_count * 3 + stat_lv * 3` 严格按单角色独立计算（A 强化多次后，B/C 的通胀度与基础消耗仍保持 0 / 15 BP）。支持旧 v2 存档无缝迁移。
4. **推荐等级系统（`DungeonCatalog` / Hub / Dungeon / Battle）**：
   - 为全部 3 座迷宫及全部遭遇战/Boss 战补充 `recommended_level` 与敌方实际 `level`，并根据小队平均等级自动显示「优势压制 / 推荐适中 / 颇具挑战 / 越级高危」彩色徽章。
5. **火纹式直观战棋血条预览与范围可视化（`UnitView`、`BattleHUD`、`BattleController`）**：
   - 战场单位改用 2D 世界投影高清战术血条（`BattleHUD.OnGridOverlayLayer`），显示等级、名称、血条、护盾条、蓝条与状态标签。
   - **选中/悬停敌人或瞄准技能（含 AOE）时**：直接在战场敌方血条上以高对比度金琥珀脉冲段直观展示预计扣血占生命条的比例与精简命中/伤害胶囊，同时在己方血条同步展示敌方反击扣血比例；下方配套火纹式左右 VS 血条预测横幅，视线无需在格子与大段文字间来回跳转。
   - **攻击范围与技能范围直观化**：选人自动显示「蓝色移动格 + 红色外圈最大攻击触及」，悬停移动格实时绘制移动路径并预览落点攻击范围；底部常驻快捷技能栏（`[1]` 普攻、`[2..N]` 主动技、`[I]` 道具、`[W]` 待机），悬停或点击技能即点亮完整射程域、有效目标与橙色 AOE 溅射区；新增 `[R]` 敌方全图危险区开关与点击敌人查看单体威胁范围。
6. **Phase 5.6 试玩手感与体验精修**：
   - **极速切页与秒进战斗**：`GameState` 新增后台异步多线程预热与场景/贴图/3D 模型内存缓存；`BattleController._build_board_meshes()` 将 80 格独立 `.glb` 改为 3 个 `MultiMeshInstance3D` 合批渲染。
   - **林澈 & 苏晚立绘暖阳和谐化**：合成为与凯尔一致的晴空暖阳日系 Galgame 虚化光斑背景并微调暖阳色温。
   - **连击一击必杀中止**：`CombatResolver` 逐段记录血量并在 `hp <= 0` 时终止多余攻击段数。
   - **诚实概率预测**：移除 `☠必杀` 剧透标签，保留策略博弈不确定性。
   - **战棋悔棋回溯（天刻之脉动）**：顶部栏与战败界面新增 `↩ 悔棋回溯 [Z] (N)`（最多 30 步快照）。
   - **迷宫「奇」及全部弹窗高对比度修复**：9 种弹窗统一为暖白底板 + 深炭灰高对比文字。
7. **Phase 5.7 试玩反馈三项体验修复**：
   - **转职自动配发/换装适配武器（杜绝空手上场）**：
     - `ItemCatalog.get_basic_weapon_id(weapon_category)` 定义三类职业最基础武器：`MELEE -> baton_std`（加厚巡逻橡胶棍）、`RANGED -> tactical_carbine`（入门反曲训练弓）、`TACTICAL -> cyber_deck_v1`（轻薄商务笔记本）。
     - `GameStateData.switch_unit_job()` 退回不兼容旧武器后，若无适配武器：优先从仓库自动换上最强适配武器（防止来回转职无限刷武器）；若仓库无适配武器，则免费补发并直接装备该职业最基础武器，确保转职后绝不空手。
     - `ClassHall` 同步基于 `get_weapon_after_job_switch()` 预览转职后真实属性（计入将换装/补发的武器）并在底部行动栏明确提示将自动换装或补发哪件武器。
   - **初始经费提升至 `800`（`GameStateData.INITIAL_CREDITS = 800`）**：
     - 开局 800 经费精准对齐两种策略流派：既可给 3 名初始同伴补齐全部空缺基础服饰与配饰（如 2 件加厚帆布工装夹克 220 + 2 副防蓝光护目镜 260 + 1 个快充充电宝 150 = 630，余 170 买补剂或基础器材），也可给 1-2 名主力精配精选（RARE）装备（如 1 套全精选 260+270+260 = 790，或 2 人精选核心件 240+260+280 = 780）。
   - **BP 永久强化数值全面透明化**：
     - `GameStateData` 新增 `BP_TRAINING_GAINS` 常量与 `get_bp_training_gain(stat_type)` 单一数据源（HP/MP 每次 `+3`，ATK/DEF/SPD/SKL 每次 `+1`）。
     - `HubController` 健身道馆弹窗顶部说明单次强化规则，6 张属性卡片分别醒目展示 `每次 XX +N` 徽章、修复后的累计收益徽章 `已练 M次 (累计+X)`（原为容易误解的 `已练 +M`）、`强化预览 当前→强化后 (+N)` 属性条，以及按钮直出 `✦ 消耗 C BP · 永久 XX +N`。

## 已执行验证与结果

全部命令在仓库根目录使用 Linux 云端 Godot 4.8（`~/.local/bin/godot`）执行（2026-12-18）：

1. `godot --headless --path game --import --quit` → 退出码 `0`（全局类缓存更新零报错）。
2. `godot --headless --path game --script ../tools/godot/test_combat_core.gd` → `ALL_TESTS_PASSED`（退出码 `0`）。
3. `godot --headless --path game --script ../tools/godot/test_meta_hub.gd` → `META_HUB_TESTS_PASSED`（退出码 `0`，新增 800 初始经费 3 人基础配齐 / 1 人全精选配齐验收与 `get_bp_training_gain` 校验）。
4. `godot --headless --path game --script ../tools/godot/test_phase4_rpg.gd` → `PHASE4_RPG_TESTS_PASSED`（退出码 `0`，新增近战/远程/战术三系转职补发基础武器及仓库已有适配武器自动换装不重复刷取校验）。
5. `godot --headless --path game --script ../tools/godot/test_scenes_smoke.gd` → `SCENE_SMOKE_TESTS_PASSED`（退出码 `0`，新增健身道馆弹窗 6 项 BP 强化按钮显式 `+3/+1` 文案校验）。

## 本轮修改文件清单（Phase 5.7）

- `game/scripts/core/item_catalog.gd`：新增 `get_basic_weapon_id(weapon_category)`。
- `game/scripts/core/game_state.gd`：新增 `INITIAL_CREDITS = 800`、`BP_TRAINING_GAINS`、`get_bp_training_gain()`、`find_best_compatible_weapon_in_inventory()`、`get_weapon_after_job_switch()`，升级 `switch_unit_job()` 与 `train_unit_with_bp()`。
- `game/scripts/core/unit_data.gd`：`get_stats_preview_for_job()` 支持可选 `replacement_weapon_id` 参数以准确预览换装/补发后的面板。
- `game/scripts/ui/class_hall.gd`：接入 `get_weapon_after_job_switch()`，刷新属性预览与底部换装/补发提示文案。
- `game/scripts/ui/hub_controller.gd`：健身道馆 BP 永久强化界面明确展示每次强化增量、前后预览、累计收益与按钮文案。
- `tools/godot/test_meta_hub.gd`、`tools/godot/test_phase4_rpg.gd`、`tools/godot/test_scenes_smoke.gd`：更新并扩展对应自动化验收用例。
- `docs/HANDOFF.md`：更新交接状态与验证记录。

## 环境与工具链状态

- **Blender 4.4.3**：
  - Windows：`E:\Program Files\Blender Foundation\Blender 4.4\blender.exe`
  - Linux 云端环境：`~/.local/bin/blender`
- **Godot 4.8**：
  - Windows：`E:\Godot_v4.8-stable_win64\Godot_v4.8-stable_win64_console.exe`
  - Linux 云端环境：`~/.local/bin/godot`

## 下一位 Agent 接力指引

1. 若用户试玩后提出数值/手感微调（如技能 MP 消耗、BP 通胀步长、敌方伤害曲线），优先调整 `JobCatalog`/`DungeonCatalog`/`GameStateData` 并跑通全部 4 个无头测试。
2. 后续扩展推荐方向：
   - 战斗音效（BGM / 点击 / 斩击 / 枪响 / 暴击 / 升级音效）与 3D 技能粒子光效；
   - 新增第 4~5 名干员或高阶二转进阶职业；
   - 迷宫可视化主题贴图与小队站位阵型预部署。

---

## 交接日志

- **2026-12-14（Phase 0）**：完成工作区初始化、Git 配置、两个方向评估文档与 Blender 冒烟测试。
- **2026-12-14（Phase 1）**：完成方向 B 战棋战斗核心垂直切片与 7 个 Blender `.glb` 资产。
- **2026-12-14（Phase 2）**：完成敌方回合战斗预测面板、局外资源管理主界面（`hub.tscn`）、`GameState` JSON 存档与 3 个递增任务关卡。
- **2026-12-14（Phase 3）**：生成 2D 城区地图与 3 名干员立绘，将 Hub 升级为 Persona 3 / Galgame 风格平面地图与地点交互界面，并实装角色 EXP 升级、3 种打工与昼夜时段系统。
- **2026-12-15（Phase 4 & 4.5）**：完成专属/通用转职与 MP 主动技能、DP/BP/信用点三轨经济与装备道具系统、3 座 2D 网格迷宫（含温泉、带选项记忆的正面奇遇事件、8 折游商、侦察终端、安全屋、宝箱与 Boss 唯一掉落）全闭环实装、无头测试与远端推送。
- **2026-12-18（Phase 5）**：完成掌机级 UI 主题与 12 张定制美术资产（4 场景背景 + 8 职业徽章）、独立【干员档案页】与【职业殿堂与技能路线图页】、角色个人成长率与 3×5 通用职业角色特化、分角色 BP 钱包与独立通胀、推荐等级系统、以及火纹式战场实时血条扣血预览与技能/危险范围可视化，全量无头测试与实机渲染截图 QA 全部通过。
- **2026-12-18（Phase 5.5）**：基底画风整体切换为明亮日系 Galgame 视觉小说风（参考《高考恋爱一百天》《甜蜜女友》：暖白毛玻璃卡片、晴空小镇地图与日间室内 SVG 背景、奶油圆形职业徽章、日间蓝天 3D 战场与新版凯尔立绘），并完成全职业（急诊护士/全栈程序员/舞台特效师/拳击健身教练/咖啡馆主理人等）、技能、特质、商品与街区探索的现代都市日常化命名重构，全套 4 个无头测试与截屏 QA 全部通过。
- **2026-12-18（Phase 5.6）**：完成 6 项实机试玩痛点精修——后台多线程预热 + `MultiMesh` 棋盘合批加速切页与进战、林澈/苏晚立绘暖阳背景和谐化、连击首击秒杀中止多余段数、去除 `☠必杀` 确定性剧透改用诚实概率预览、战棋 `↩ 悔棋回溯 [Z]`（最多 30 步+战败界面直达悔棋）、以及迷宫「奇」与全部 9 类弹窗高对比度配色重做；全部 4 组无头测试与实机 1280×720 截屏 QA 零报错通过。
- **2026-12-18（Phase 5.7）**：完成 3 项实机试玩反馈精修——转职无适配武器自动补发对应职业最基础武器（仓库已有适配武器时优先自动换装防重复刷取）并同步更新职业沙龙预览提示、初始经费由 220 提升至 800（对齐 3 人基础配齐或 1-2 人精选精配）、以及健身道馆 BP 永久强化全面显式标注单次提升值（HP/MP +3，其余 +1）、强化前后预览与累计增量；全套 4 组 Godot 无头测试零报错通过并推送远端。
- **2026-12-19（隔离原型 `kf_arena/` V2 PS3 规格界面/视觉/体验全面重制）**：根据实机试玩反馈，在不触碰 `game/` 的前提下对 `kf_arena/` 完成彻底的 PS3 联机合作射击（KF2 × Payday 2）规格打磨与全量实机 GPU 截屏 QA：
  1. **修复高分屏窗口过小、全屏 HUD 截断与出击卡顿三大痛点**：
     - 基准分辨率升级至 `1600×900` + `window/stretch/aspect="expand"` + `allow_hidpi=true`；新增全局单例 `AssetCache` 启动自动按显示器可用区域 `88%` 居中放大（2880×1800 屏直出 `2534×1500`）并支持全局 `[F11]` 全屏切换，同时后台多线程预热 `arena.tscn` 与全部 31 个 `.glb` 并共享轻量化 `SfxSynth`，彻底消除点 Deploy 卡顿。
     - 修复 `FPSHUD` / `TraderUI` / `RunSummaryUI` / 暂停弹窗在 `CanvasLayer` 下的锚点归零 Bug，全部重构为全屏容器流式响应式布局（`set_anchors_and_offsets_preset(PRESET_FULL_RECT)` + `MarginContainer`），在 `2534×1500`、`1600×900`、`1440×900 (16:10)` 均零裁切。
  2. **47 张定制战术 SVG 矢量资产**（`kf_arena/tools/generate_ui_svgs.py`）：6 枚六边形职业徽章、18 张双色金属枪械蓝图轮廓、6 枚敌机威胁图标、16 枚系统/改枪图标与磁轨狙击镜遮罩，彻底告别纯文字 4399 感。
  3. **联机大厅式 4 大独立专精界面**（`lobby_controller.gd` + `lobby_deploy_page.gd` / `lobby_perks_page.gd` / `lobby_armory_page.gd` / `lobby_vault_page.gd` + `weapon_turntable_3d.gd` + `settings_modal.gd`）：
     - **DEPLOY 战备大厅**：4 人联机风格小队栏 + 6 职业快速切换条 + 实时 3D 武器旋转展台 + 敌机威胁图标 + 难度/波次卡。
     - **PERKS 职业专精页**：左侧 6 职业 SVG 徽章轨 + 中央核心专精卡片与「本职 vs 非本职受限」专属副手进度条对比 + 右侧 5 层双选 KF2 风格天赋树。
     - **ARMORY 3D 军械库**：18 把枪械蓝图网格 + 可拖拽 360° 旋转缩放的实时 3D 武器展台 + 6 职业适配徽章条 + 交互式 4 轨改枪实时属性对比模拟器。
     - **VAULT 局外成长研究所**：8 项 10 格分段式全局硬件模块 + 6 职业 5 格专属精修 + 生涯战绩遥测；顶部栏与局内暂停菜单均接入 `SettingsModal`（鼠标灵敏度 / FOV / 音量 / 伤害数字开关）。
  4. **3D 资产与 FPS 战斗视觉升级**：重做中央反应堆金属笼架、多关节装甲巡逻机甲/熔炉冲锋机/王冠巨神 Boss、带金属带燃料罐的 `hand_flamer`、八角辐条 3D 展台、第一人称装甲护腕手套与近距补光，并实装 3D 投影爆头/灼烧伤害数字、击杀信息流 Killfeed、Boss 进场横幅与命中火花。
  5. **实际执行验证（Windows Godot 4.8.stable Vulkan Forward+ & Headless + Blender 4.4.3）**：
     - `generate_ui_svgs.py`：`GENERATED_UI_SVGS=47`（退出码 `0`）。
     - Blender 3 份生成脚本全量导出：`31` 个 `.glb` + `2` 个 `.json`（退出码 `0`）。
     - `godot --headless --path kf_arena --import --quit` → `IMPORT_EXIT=0`。
     - `test_data_and_balance.gd` → `DATA_AND_BALANCE_TESTS_PASSED`（退出码 `0`）。
     - `test_combat_simulation.gd` → `COMBAT_SIM_TESTS_PASSED`（退出码 `0`）。
     - `test_scenes_smoke.gd` → `SCENE_SMOKE_TESTS_PASSED`（退出码 `0`，含全部 31 个 GLB、4 个大厅子页及 HUD 血量/弹药视口边界零裁切校验）。
     - 实机 Vulkan GPU 截屏 QA（`2534×1500`、`1600×900`、`1440×900` 共 7 张，存放在对话 scratch 目录未污染仓库）全部人工复核通过。
- **2026-12-19（隔离原型 `kf_arena/` V3 战斗体验精修 + 战术道具与高精 3D 重塑）**：针对实机战斗试玩反馈完成 6 项深度升级：
  1. **真·战斗暂停冻结**：重构 `ArenaController` 节点 `process_mode`（控制器与 UI 为 `PROCESS_MODE_ALWAYS`，玩家/波次/敌机/抛射物为 `PROCESS_MODE_PAUSABLE`），暂停/设置/单人军火商开启时彻底置 `get_tree().paused = true`，并移除 `PlayerController` 重复捕获避免双切。
  2. **Overclock 子弹时间机制透明化 + 2.4× 极速换弹**：HUD 实时显示爆头充能进度与触发条件（满 `100%` 击杀自动触发，充能 `≥75%` 可随时按 `[X]` 主动触发）；触发瞬间若正换弹立即推进 `28%` 进度，且慢动作期间换弹以 `2.4×` 真实时间极速完成（装填条变青色高亮）。
  3. **分区波次定向刷怪（解决背后四面偷袭）**：`WaveDirector` 将 6 个闸门编组为 4 个战术突破扇区（北/西/南/东），优先在玩家前方扇区集中出怪并按波段轮换；小地图仅对当前激活的 2 个突破口显示红色脉冲雷达环，HUD 顶部同步播报 `⚠ 敌群突破方向`。
  4. **全职业通用呼吸回血**：全 6 职业脱离受击均自动呼吸回血——医疗官脱战 `3.0s` 后按正常高强度 `+10 HP/s`（叠加受疗加成）回复，其余 5 职业脱战 `5.5s` 后按弱化 `+3.5 HP/s` 稳步回血，触发时血条旁点亮 `+呼吸回血` 翡翠徽章。
  5. **`[G]` 战术手榴弹与军火商第 4 页签「战术军备」**：新增 `UtilityCatalog` 与 3D `tactical_grenade.glb`，实装 5 种差异化投掷物（破片高爆雷、6s 铝热火池燃烧弹、经典 KF2 6s 绿色纳米医疗烟雾弹、液氮急冻雷、EMP 电磁震爆弹）；军火商新增「战术军备」页签，支持购买 `+25` 战术护甲片、`+30` 过载陶瓷甲（突破至 `130%` 护甲上限）、应急强心针（立清 `[Q]` 冷却 +25 HP）及补给/切换全部 5 种投掷物。
  6. **高精细度硬表面 Blender 4.4.3 重塑**：扩充 `blender_common.py`（Picatinny 战术导轨、散热环、多部件瞄具、液压推杆、平滑圆环/圆锥），全量重做 18 把枪械 + `tactical_grenade.glb` 与全部 6 种敌机（巨神 Boss 达 39 独立精细部件含双四联火箭巢、四管加特林与王冠，爬虫机为 6 足多关节蜘蛛构型）。
  7. **实际验证**：`GENERATED_UI_SVGS=48`、`TOTAL_GLBS=32`，`IMPORT_EXIT=0`，`test_data_and_balance` / `test_combat_simulation` / `test_scenes_smoke` 全部零报错通过（退出码 `0`），并完成高精 3D 武器/敌机/HUD/战术军备页实机 Vulkan GPU 截屏复核。
- **2026-12-19（隔离原型 `kf_arena/` V4 寻路/防顿卡/智能超频/双色叠加栏/8职业转生与特化改枪大扩张）**：围绕深度刷子体验与战斗流畅度完成 8 项重磅升级：
  1. **三层敌机防卡死智能寻路**（`kf_arena/scripts/fps/enemy_unit.gd`）：新增节流双须射线避障（`0.12s` 一次 `±32°`+正前方探测掩体/立柱）、`0.6s` 位移停滞监测与 `±78°` 侧移绕行微跳脱困，以及连续 3 次卡滞时的中通道安全脱离兜底。
  2. **根除战斗顿卡与 60Hz 内存抖动**：
     - `enemy_unit.gd`：将 `cloak_stalker` 隐身透明材质改为初始化一次性缓存（不再每帧 `StandardMaterial3D.duplicate()`），血条文本亦改为仅在血量变更时刷新。
     - `fps_hud.gd` & `minimap_control.gd`：缓存全部 `StyleBoxFlat` 与当前武器有效数值，对增益胶囊栏、武器槽位高亮采用状态签名 Diff 更新（彻底消除 60Hz 节点/StyleBox 重建），小地图重绘节流至 ~30Hz。
     - `weapon_viewmodel.gd` & `projectile.gd`：曳光弹、电弧段、命中火花与爆炸波统一复用静态共享 `Mesh` 与着色器材质字典，连发 18 RPS 火神炮零卡顿。
  3. **智能 Overclock 子弹时间 + 8~12s「极速狂飙 Overdrive」双收益**（`wave_director.gd` / `player_controller.gd`）：
     - 满 100% 充能但场上已无活体敌人时，**不再白白弹出空场景慢动作**，而是保持 `100% 待命` 状态；遇敌击杀自动触发，或随时按 `[X]` 直接转化为**纯极速狂飙（无慢动作）**。
     - 无论手动/自动触发均赋予持续 `8s`（自由佣兵终极天赋可延至 `12s`）的 **Overdrive 极速狂飙**（立回 `+15 HP / +15 护甲 / +35% 当前弹匣`，且持续期间 `+25% 移速 / +35% 攻速与换弹`）；慢动作期间再按 `[X]` 可**提前结束慢动作并完整保留剩余狂飙增益**。
  4. **单行双色叠加属性对比条**（新增 `kf_arena/scripts/ui/dual_bar_control.gd` + `UIStyle.make_dual_bar_row`）：军械库与职业专精页将「非本职/基准数值」与「本职专精/改枪加成」融合在同一条双色进度条上——蓝灰为基准，突出亮金/翡翠段直观标出本职与改枪增益，红色缺口标出非本职衰减。
  5. **局外成长彻底去重（8 职业独有机制圣物）**（`meta_catalog.gd` / `save_manager.gd` v2 / `lobby_vault_page.gd`）：移除原分职业重复的 HP/换弹/现金轨，改为 **8 大职业独有机制圣物**（`Lv.0→5`，如医疗纳米催化仪减呼吸延迟、纵火热能回收炉延灼烧、破门护盾电容加回盾、狂战高频震荡刃加吸血与刀距、佣兵全能战术芯片提跨职适配率），与左侧 8 项全局通用底盘强化零重复。
  6. **深度刷子成长曲线 + 职业转生（Lv.1→25 · Prestige P0→P5）**（`perk_catalog.gd` / `save_manager.gd` / `lobby_perks_page.gd`）：
     - 职业满级拉长至 **`LV.25`**（指数 XP 缺口 `180*(lv-1)^1.62`，天赋节点调整为 `LV.3 / 7 / 12 / 18 / 25`）。
     - 满级 25 可在职业页点击发光金色 **`★ 职业转生`**（最高 `P5`）：重置等级换取大额金库核心赏金（`+15/+22/+30/+40/+55◆`）、永久 `+15% 经验 / +6% 全伤 / +$120 初始金`每阶叠加，以及 `P1(+1手雷) / P2(副手自带枪管Lv.1) / P3(+15%OC充能) / P4(副手自带弹匣Lv.1) / P5(+15%爆头冠冕)` 里程碑特权。
  7. **2 大新职业（6→8 职业）+ 6 把新高精 3D 武器（18→24 武器）+ 5 种特化改装套件**：
     - **`狂战刀锋 (berserker)`**：配备真实第一人称近战武士刀（`katana_blade` 无限挥砍 + 右键格挡减伤 `65%`）、重型消防斧（`fire_axe`）与熔炉工业链锯（`industrial_chainsaw`），含挥砍/锯切/格挡第一人称动画与近战击杀嗜血回血回甲。
     - **`自由佣兵 (freelancer)`**：配备全能脉冲战术枪（`tactical_carbine_pistol`），对全部 24 把武器享有**严格介于本职专精与非本职受限之间的跨职通才档位 (`hybrid`)**，兼顾赏金经济与万金油手雷。
     - 新增 **`火神六管加特林 (rotary_minigun)`**（120 发弹链 18 RPS）与 **`特斯拉链式电弧枪 (arc_tesla_rifle)`**（命中后自动向 3 台邻近敌机跳跃闪电并硬直）。
     - 改枪系统在原 4 轨（Lv.0→3）基础上新增 **5 种特化改装套件**（原厂制式 / 龙息燃烧 / 纳米吸血 / 钨芯穿甲 / 超频加速），大厅 3D 军械库与局内军火商改枪台均可自由搭配与热切换。
  8. **实际验证（Windows Blender 4.4.3 + Godot 4.8.stable Vulkan Forward+ & Headless）**：
     - `generate_ui_svgs.py`：`GENERATED_UI_SVGS=56`（退出码 `0`）；`generate_weapons.py` 导出 24 武器 + 手雷，全库 `TOTAL_GLBS=38`（退出码 `0`）。
     - `godot --headless --path kf_arena --import --quit` → 退出码 `0`。
     - `test_data_and_balance.gd` → `DATA_AND_BALANCE_TESTS_PASSED`（退出码 `0`，覆盖 8 职业、24 武器、佣兵 `off_perk < freelancer < signature` 严格夹心校验、5 套件、Lv.25 转生与圣物 v2 存档往返）。
     - `test_combat_simulation.gd` → `COMBAT_SIM_TESTS_PASSED`（退出码 `0`，覆盖狂战近战/格挡/嗜血、吸血套件、智能 Overclock 0 敌转纯狂飙与提前退慢动作保留增益）。
     - `test_scenes_smoke.gd` → `SCENE_SMOKE_TESTS_PASSED`（退出码 `0`，全量校验 38 个 GLB、56 张 SVG、4 大大厅页面、HUD 零裁切、实机暂停、武士刀挥砍与特斯拉电弧枪开火）。
     - 7 张 `2534×1500` Vulkan GPU 实机截屏人工逐张复核，并针对首轮复核发现的武士刀/消防斧坐标对齐、军械库 4 轨短标签与军火商已装套件高亮状态完成二轮精修与复拍确认。
