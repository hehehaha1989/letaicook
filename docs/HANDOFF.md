# HANDOFF.md — 多 Agent 接力状态板

> 新会话接手时，请先阅读 `AGENTS.md` 与本文件，再继续推进工作。

## 当前阶段

- **Phase 4 & 4.5：现代都市 RPG 全循环 + 丰富迷宫地点扩充已完成并推送至远端 `main`**
- **下一阶段（Phase 5）**：待用户实机试玩后根据体感反馈微调数值平衡、UI 细节，或扩展更多迷宫事件/职业技能视觉特效。

## 已完成事项

1. **职业系统（3 专属 + 5 都市通用）+ 蓝条 MP + 双等级成长**：
   - 新增 `JobData` / `JobCatalog`（`防暴盾卫`、`夜行剑客`、`战术狙击手` 3 个专属职业 + `急救医师`、`网络骇客`、`爆破技师`、`地下拳手`、`公关顾问` 5 个通用职业）。
   - 新增 `SkillData` / `SkillCatalog`（24 个玩家职业主动技能 + 4 个敌方/Boss 专属技能，涵盖单体/AOE 伤害、破甲、护盾、治疗、回蓝、复苏等）。
   - `MasteryData` / `MasteryCatalog` 扩充至 16 个职业被动特质（吸血、回蓝、减耗、治疗增幅、AOE 增伤、残血狂暴等），并保留原有特质 ID 用于兼容与唯一装备词条。
   - `UnitData` / `UnitState` 新增角色等级（100 EXP）与职业等级（80 Job EXP）双轨升级、蓝条 MP 与回合自动回蓝、护盾与增益/减益状态效果。
2. **三轨经济与局外成长重构（`GameStateData`、`HubController`）**：
   - **个人 DP（研习点）**：随角色 EXP 与职业 EXP 同步产出；在【事务所总部】低 DP 学习已转职职业的主/被动技能（支持跨职业继承装配），高 DP 扩容主动技能栏/被动特质栏上限（3→4→5→6 格）。
   - **BP（战历点）**：战斗胜利给予大量 BP、战败/撤退给予中等保底 BP；在【特训道场】花费 BP 永久提升基础属性（类 Rogue 局外成长），同时保留信用点演练与打工双 EXP 产出。
   - **信用点（Credits）**：原黑市商店改为【军火与补给商行】，专卖 6 种消耗品补剂与 15 件常规/精良武器、防具与饰品（武器按近战/远程/战术大类匹配职业，防具饰品通用；暂不做装备等级强化）。
   - `SAVE_VERSION` 升级至 `2`，完整序列化职业等级、已学/已装技能、DP/BP、背包消耗品与装备、迷宫进度、安全屋快照与已发现的奇遇事件选项。
3. **2D 网格迷宫探索、连战与丰富互动地点（`DungeonCatalog`、`DungeonEventCatalog`、`scenes/dungeon.tscn`、`dungeon_controller.gd`）**：
   - 将原 3 个单场任务升级为 3 座主题 2D 网格迷宫：`废弃地铁线 ★`、`港口货仓迷宫 ★★`、`霓虹企业塔 ★★★`。
   - 迷宫内含：战争迷雾、WASD/方向键/点击自动寻路、宝箱（`C`）、安全屋存档点（`R`）、Boss 战必掉 5 件唯一金色装备（`B`）。
   - **新增 4 类丰富迷宫地点**：
     - **地下温泉 / 霓虹钱汤 (`H`)**：满回 HP/MP（阵亡复苏 50%），并赋予下场战斗【DEF +2、护盾 +6】。
     - **随机奇遇事件 (`?`)**：`DungeonEventCatalog` 提供 8 个都市奇遇（每事件 3 个正面抉择，含回复/信用点/BP/DP/装备/下战增益等）；选过的选项永久记忆，下次再遇直接高亮标明已知效果。
     - **迷宫地下游商 (`M`)**：8 折出售应急补剂与装备。
     - **城区侦察终端 (`T`)**：全图战争迷雾一键点亮，并额外获得 BP 与职业 EXP。
   - 战间保留 HP/MP，战前自动结算温泉/奇遇增益，战败回安全屋或撤退回城均保留 BP 成长。

## 已执行验证与结果

全部命令在仓库根目录执行（2026-12-15）：

1. `godot --headless --path game --import --quit` → 退出码 `0`，全脚本与场景类缓存刷新无报错。
2. `godot --headless --path game -s ../tools/godot/test_combat_core.gd` → `ALL_TESTS_PASSED`。
3. `godot --headless --path game -s ../tools/godot/test_meta_hub.gd` → `META_HUB_TESTS_PASSED`。
4. `godot --headless --path game -s ../tools/godot/test_phase4_rpg.gd` → `PHASE4_RPG_TESTS_PASSED`（含 3 座迷宫 8 类 POI 全连通性 BFS 校验、温泉/奇遇选项记忆与存档持久化/8折游商/侦察终端/Buff 消费/Boss 掉落）。
5. `godot --headless --path game -s ../tools/godot/test_scenes_smoke.gd` → `SCENE_SMOKE_TESTS_PASSED`（`hub.tscn`、`dungeon.tscn`、`battle.tscn` 实例化与运行无报错）。

## 新增与修改文件清单

- **新增核心脚本**：
  - `game/scripts/core/skill_data.gd`、`game/scripts/core/skill_catalog.gd`
  - `game/scripts/core/job_data.gd`、`game/scripts/core/job_catalog.gd`
  - `game/scripts/core/item_data.gd`、`game/scripts/core/item_catalog.gd`
  - `game/scripts/core/dungeon_catalog.gd`、`game/scripts/core/dungeon_event_catalog.gd`
- **新增迷宫场景与控制器**：
  - `game/scenes/dungeon.tscn`、`game/scripts/dungeon/dungeon_controller.gd`
- **更新核心、战斗与界面脚本**：
  - `game/scripts/core/mastery_data.gd`、`game/scripts/core/mastery_catalog.gd`
  - `game/scripts/core/unit_data.gd`、`game/scripts/core/unit_state.gd`
  - `game/scripts/core/grid_map.gd`、`game/scripts/core/combat_resolver.gd`、`game/scripts/core/enemy_ai.gd`
  - `game/scripts/core/game_state.gd`
  - `game/scripts/battle/battle_controller.gd`、`game/scripts/battle/unit_view.gd`
  - `game/scripts/ui/battle_hud.gd`、`game/scripts/ui/hub_controller.gd`
- **测试与文档**：
  - `tools/godot/test_meta_hub.gd`、`tools/godot/test_phase4_rpg.gd`、`tools/godot/test_scenes_smoke.gd`
  - `docs/DECISIONS.md`（ADR-004、ADR-005）、`docs/HANDOFF.md`

## 环境与工具链状态

- **Blender 4.4.3**：
  - Windows：`E:\Program Files\Blender Foundation\Blender 4.4\blender.exe`
  - Linux 云端环境：`~/.local/bin/blender`
- **Godot 4.8**：
  - Windows：`E:\Godot_v4.8-stable_win64\Godot_v4.8-stable_win64_console.exe`
  - Linux 云端环境：`~/.local/bin/godot`

## 下一位 Agent 接力指引

1. 根据用户实际游玩 Phase 4 / 4.5 后的反馈，调优各职业技能蓝耗、DP/BP 定价、温泉/奇遇数值与迷宫节奏。
2. 可选后续扩展：为战棋主动技能/Boss 战补全 3D 特效或自定义图标、扩展更多随机奇遇与迷宫地图。

---

## 交接日志

- **2026-12-14（Phase 0）**：完成工作区初始化、Git 配置、两个方向评估文档与 Blender 冒烟测试。
- **2026-12-14（Phase 1）**：完成方向 B 战棋战斗核心垂直切片与 7 个 Blender `.glb` 资产。
- **2026-12-14（Phase 2）**：完成敌方回合战斗预测面板、局外资源管理主界面（`hub.tscn`）、`GameState` JSON 存档与 3 个递增任务关卡。
- **2026-12-14（Phase 3）**：生成 2D 城区地图与 3 名干员立绘，将 Hub 升级为 Persona 3 / Galgame 风格平面地图与地点交互界面，并实装角色 EXP 升级、3 种打工与昼夜时段系统。
- **2026-12-15（Phase 4 & 4.5）**：完成专属/通用转职与 MP 主动技能、DP/BP/信用点三轨经济与装备道具系统、3 座 2D 网格迷宫（含温泉、带选项记忆的正面奇遇事件、8 折游商、侦察终端、安全屋、宝箱与 Boss 唯一掉落）全闭环实装、无头测试与远端推送。
