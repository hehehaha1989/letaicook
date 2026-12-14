# HANDOFF.md — 多 Agent 接力状态板

> 新会话接手时，请先阅读 `AGENTS.md` 与本文件，再继续推进工作。

## 当前阶段

- **Phase 1：方向 B 战棋战斗核心垂直切片（Combat Core Vertical Slice）已完成**（分支：`chore/init-workspace`）
- **下一阶段（Phase 2）**：接入局外资源管理主界面（两屏结构：`主界面 Hub ↔ 战棋战斗`）

## 已完成事项

1. **锁定方向与极简架构**（[DECISIONS.md](DECISIONS.md) `ADR-003`）：
   - 方向 B：火纹式格子战棋 + Troubleshooter 都市奇幻职业/特质构筑。
   - 极简两屏结构（局外资源管理主界面 ↔ 战棋战斗），省去剧情与大世界探索。
2. **Blender 4.4.3 程序化生成 7 个低多边形战术 `.glb` 资产**（`tools/blender/generate_tactics_assets.py` → `game/assets/generated/`）：
   - 地形：`tile_floor.glb`、`tile_cover.glb`、`tile_wall.glb`
   - 单位：`unit_vanguard.glb`、`unit_striker.glb`、`unit_sniper.glb`、`unit_enemy.glb`
3. **Godot 4.8 战斗核心工程初始化与实现**（`game/`）：
   - 纯逻辑核心（`game/scripts/core/`）：`mastery_data.gd`、`unit_data.gd`、`unit_state.gd`、`grid_map.gd`（10×8 网格、掩体 DEF+2/AVO+20%、BFS 移动与路径）、`combat_resolver.gd`（火纹命中/暴击/追击/反击 + Troubleshooter 特质触发链）、`enemy_ai.gd`（Utility AI 评分决策）、`roster_factory.gd`（3 名我方职业 + 4 名敌方单位）。
   - 3D 表现与 HUD：`unit_view.gd`、`battle_hud.gd`、`battle_controller.gd`、`scenes/battle.tscn`。
4. **自动化与无头验证**：
   - Blender 无头生成 7 个 `.glb` 全部成功。
   - Godot 4.8 `--headless --import --quit` 成功导入全部脚本（9 个全局类）与 7 个 `.glb` 资产。
   - Godot 4.8 `--headless --script tools/godot/test_combat_core.gd` 输出 `ALL_TESTS_PASSED`（覆盖地形加成、墙体阻挡、追击、鹰眼射程/无反击、铁壁减伤、斩击势能击杀再行动、EnemyAI）。
   - Godot 4.8 `--headless --path game --quit` 验证主场景 `res://scenes/battle.tscn` 加载无报错。

## 环境与工具链状态

- **Blender 4.4.3**：`E:\Program Files\Blender Foundation\Blender 4.4\blender.exe`（沙箱内可正常执行）
- **Godot 4.8**：`E:\Godot_v4.8-stable_win64\Godot_v4.8-stable_win64_console.exe`（`--headless` 导入、测试、主场景加载均已验证通过）

## 下一位 Agent 接力指引

1. 根据用户试玩 `game/scenes/battle.tscn` 后的战斗手感/数值反馈，微调战斗核心或特质联动。
2. 推进 **Phase 2：局外资源管理主界面（Meta Hub）**：
   - 设计 `GameState`（Autoload 单例）保存信用点、已解锁特质库、小队编成与关卡进度。
   - 新建主界面场景 `hub.tscn`：小队面板、特质装配（Mastery Loadout）、商店/招募、出击关卡选择，与 `battle.tscn` 形成完整两屏闭环。

---

## 交接日志

- **2026-12-14（Phase 0）**：完成工作区初始化、Git 配置、两个方向评估文档与 Blender 冒烟测试。
- **2026-12-14（Phase 1）**：完成方向 B 战棋战斗核心垂直切片（3 职业 vs 4 敌人、火纹战斗预测、特质系统、EnemyAI、7 个 Blender `.glb` 资产），并通过 Godot 4.8 无头单元测试与主场景加载验证。
