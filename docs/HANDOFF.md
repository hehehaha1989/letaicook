# HANDOFF.md — 多 Agent 接力状态板

> 新会话接手时，请先阅读 `AGENTS.md` 与本文件，再继续推进工作。

## 当前阶段

- **Phase 3：Persona 3 / Galgame 风格 2D 平面城市地图 Hub + 美术资产 + 经验等级与打工系统已完成**（分支：`chore/init-workspace`）
- **下一阶段（Phase 4）**：待用户试玩后决定方向（可选：战棋主动技能/AP 系统、特质套装羁绊、更多职业/敌人与新地图）。

## 已完成事项

1. **2D 风格化美术资产生成与导入**（`game/assets/art/`）：
   - `city_map.jpg`：16:9 都市奇幻夜间/霓虹平面城区地图。
   - `portrait_kyle.jpg`、`portrait_linche.jpg`、`portrait_suwan.jpg`：3 名干员半身立绘头像。
2. **Persona 3 / Galgame 风格平面地图 Hub（`game/scripts/ui/hub_controller.gd`）**：
   - 全屏城区地图底图 + 分区锚点按钮：
     - **4 个功能/养成地点**：`🏢 事务所总部`（队伍整备与特质装配）、`🏋 特训道场`（全属性强化 + 实战模拟演练）、`💼 商业街广场`（3 种打工赚取信用点与全员 EXP）、`🛒 黑市商店`（购买 6 种特质芯片）。
     - **3 个醒目红色出击热点**：`⚔ 出击 · 街区清剿 ★` / `仓库伏击 ★★` / `霓虹天台决战 ★★★`，点击弹出作战简报与一键出击。
   - 底部常驻 3 名干员立绘卡片，实时展示 `Lv.X`、`EXP/100`、核心属性与已装配特质数。
3. **等级经验、职业成长与昼夜时段系统**（`unit_data.gd`、`game_state.gd`）：
   - 每 100 EXP 自动升级并触发职业专属属性成长（先锋侧重 HP/ATK/DEF，剑士/狙击手侧重 HP/ATK/SPD/SKL）。
   - 新增「第 X 天 · 白天/黄昏/夜晚」时段推进（出击、打工、演练均推进 1 时段），全状态自动持久化至 `user://project_vigil_save.json`。
4. **无头验证**：
   - Godot 4.8 `--headless --import --quit` 成功导入 4 张 `.jpg` 美术资产。
   - `tools/godot/test_combat_core.gd` → `ALL_TESTS_PASSED`。
   - `tools/godot/test_meta_hub.gd` → `META_HUB_TESTS_PASSED`（含升级、打工、实战演练与时段推进）。
   - `Godot --headless --path game --quit` 验证主场景 `hub.tscn` 与立绘/地图资源加载无报错。

## 环境与工具链状态

- **Blender 4.4.3**：
  - Windows：`E:\Program Files\Blender Foundation\Blender 4.4\blender.exe`
  - Linux 云端环境：`~/.local/bin/blender`（由 `.agents/environment.json` → `tools/setup_linux_env.sh` 自动安装）
- **Godot 4.8**：
  - Windows：`E:\Godot_v4.8-stable_win64\Godot_v4.8-stable_win64_console.exe`
  - Linux 云端环境：`~/.local/bin/godot`（由 `.agents/environment.json` → `tools/setup_linux_env.sh` 自动安装）

## 下一位 Agent 接力指引

1. 根据用户试玩新城市地图 Hub 与战斗后的反馈，微调地点坐标、UI 排版或数值平衡。
2. 若继续深化方向 B（Phase 4），建议优先做：**战斗内主动技能（AP/冷却）** 或 **特质套装共鸣（同系特质激活额外羁绊）**。

---

## 交接日志

- **2026-12-14（Phase 0）**：完成工作区初始化、Git 配置、两个方向评估文档与 Blender 冒烟测试。
- **2026-12-14（Phase 1）**：完成方向 B 战棋战斗核心垂直切片与 7 个 Blender `.glb` 资产。
- **2026-12-14（Phase 2）**：完成敌方回合战斗预测面板、局外资源管理主界面（`hub.tscn`）、`GameState` JSON 存档与 3 个递增任务关卡。
- **2026-12-14（Phase 3）**：生成 2D 城区地图与 3 名干员立绘，将 Hub 升级为 Persona 3 / Galgame 风格平面地图与地点交互界面，并实装角色 EXP 升级、3 种打工与昼夜时段系统。
