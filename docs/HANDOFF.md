# HANDOFF.md — 多 Agent 接力状态板

> 新会话接手时，请先阅读 `AGENTS.md` 与本文件，再继续推进工作。

## 当前阶段

- **Phase 5.7：试玩体验精修（转职自动配发基础武器 / 初始经费提升至 800 / BP 永久强化单次数值透明化）已完成并通过全量无头测试**
- **下一阶段（Phase 6）**：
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
