# HANDOFF.md — 多 Agent 接力状态板

> 新会话接手时，请先阅读 `AGENTS.md` 与本文件，再继续推进工作。

## 当前阶段

- **Phase 0：选题讨论与工作区初始化**（分支：`chore/init-workspace`）

## 已完成事项

1. 创建工作分支 `chore/init-workspace`（保留 `main` 干净，未推送远端）。
2. 初始化 Git 配置：`.gitignore`（适配 Godot 4、Blender、Python，保留 `*.import` / `*.uid`）与 `.gitattributes`（统一 LF 换行与二进制资产标记）。
3. 建立多 Agent 协作与项目文档：`AGENTS.md`、`docs/HANDOFF.md`、`docs/DECISIONS.md`、`docs/IDEA_EVALUATION.md`、`docs/TOOLCHAIN.md`。
4. 建立目录骨架：`tools/blender/`、`tools/godot/`、`assets/`、`game/`。
5. 编写并验证 Blender 4.4.3 无头脚本导出 `.glb` 冒烟测试（`tools/blender/smoke_test_export.py`）。

## 环境与工具链状态

- **仓库路径**：`\\wsl.localhost\Ubuntu\home\fisher\repo\from_github\letaicook`（SHA-256 Git 对象格式）
- **Blender 4.4.3**：`E:\Program Files\Blender Foundation\Blender 4.4\blender.exe`
  - 状态：沙箱内 CLI `--version` 与无头 Python 导出 `.glb` **已验证通过**。
- **Godot 4.8**：`E:\Godot_v4.8-stable_win64\Godot_v4.8-stable_win64_console.exe`
  - 状态：可执行文件已定位，但在默认沙箱下运行返回 `Access is denied`（位于 `E:\Godot_v4.8-stable_win64\` 而非 `Program Files`）。后续如需在 CLI 下跑无头测试，需用户将 Godot 移至 `E:\Program Files\Godot\` 或对相关命令授权非沙箱运行。

## 待决策项（等待用户拍板）

1. **核心玩法方向**：
   - 方向 A：类《Killing Floor》波次生存 FPS（风格化换皮，如机械/几何异象主题）
   - 方向 B：类《火焰纹章》战棋战斗 + 类《Troubleshooter: Abandoned Children》现代都市奇幻题材与深度职业/特质构筑（**当前评估推荐方向**）
   - 或先针对某个方向做一个 1 周内的最小原型（Spike）。
2. **美术呈现形式**（取决于方向选择）：
   - 若选方向 B：3D 低多边形微缩棋盘 vs 2.5D/HD-2D 纸片人立绘棋盘。
   - 若选方向 A：具体的换皮主题（推荐机械无人机/赛博故障体等非人形，降低骨骼动画门槛）。
3. **Godot CLI 路径与权限**：是否将 Godot 4.8 移动到 `E:\Program Files\Godot\` 或加入系统 `PATH`。

## 下一位 Agent 接力指引

1. 根据用户在对话中确认的游戏方向，更新 `docs/DECISIONS.md` 记录玩法与美术技术选型 ADR。
2. 新建原型分支（例如 `proto/tactics-core` 或 `proto/kf-spike`）。
3. 在 `game/` 下初始化 `project.godot`（Godot 4.8），搭建最小可玩切片（Vertical Slice），并用 `tools/blender/` 生成首批占位/风格化 3D `.glb` 资产。

---

## 交接日志

- **2026-12-14**：完成 Phase 0 工作区初始化、Git 配置、两个方向评估文档、工具链探测与 Blender 4.4.3 无头 `.glb` 导出验证。
