# AGENTS.md — 多 Agent 协作与接力规范

本仓库是一个**由 AI 深度参与开发、多 Agent 接力推进**的独立游戏 side-project（`letaicook`）。任何新开启的 Agent 会话必须严格遵守以下协作契约，确保上下文无缝衔接、代码与资产可复现。

---

## 1. 新会话启动必读清单（Startup Checklist）

在动手修改任何代码或资产之前，必须按顺序阅读：
1. `AGENTS.md`（本文件：协作规范与目录边界）
2. `docs/HANDOFF.md`（当前进度、环境状态、待决策项与下一棒指引）
3. `docs/DECISIONS.md`（已锁定的架构决策 ADR，避免推翻或重复讨论）

---

## 2. 会话结束必做清单（Wrap-up Checklist）

在结束当前任务或交付阶段性成果前，必须：
1. **更新 `docs/HANDOFF.md`**：
   - 更新「当前阶段」与「已完成事项」。
   - 记录实际执行过的验证命令与结果（严禁虚构未运行的测试）。
   - 明确列出修改/新增的文件清单，以及「下一位 Agent 接力指引」。
2. **如有架构/玩法/管线决策变更**：在 `docs/DECISIONS.md` 追加一条 ADR。
3. **保持工作区整洁**：临时文件（如测试导出的 `.glb`/`.png`）不要留在仓库内；确认 `git status` 无意外残留。

---

## 3. 分支与提交规范（Branching & Git）

- **保护 `main` 分支**：日常探索、原型、功能开发一律在功能分支进行，禁止直接在 `main` 上提交未验证代码。
- **分支命名**：
  - `chore/<topic>`：工作区、文档、工具链配置
  - `proto/<topic>`：玩法原型与技术验证（Vertical Slice / Spike）
  - `feat/<topic>`：正式功能模块
  - `fix/<topic>`：Bug 修复与数值修正
- **提交原则**：每次提交应保持最小可用单元，不提交明显损坏的场景或语法错误脚本；未经用户明确要求，不自动 `git push`。

---

## 4. 目录职责边界（Directory Ownership）

- `docs/`：设计文档、想法评估、ADR 决策记录、多 Agent 交接日志、工具链文档。
- `tools/blender/`：Blender Python (`bpy`) 程序化建模、材质与批量导出脚本。
- `tools/godot/`：Godot 无头校验、自动化战斗模拟、数值回归与构建辅助脚本。
- `assets/raw/`：原始参考图、手动制作的 `.blend` 源文件等（如有）。
- `assets/generated/`：由 `tools/blender/` 脚本确定性生成的 `.glb` / `.png` 等导出资产。
- `game/`：Godot 4 游戏工程根目录（待游戏方向确定后初始化 `project.godot`）。

---

## 5. Godot 4 + Blender 4.4 脚本化原则

- **纯文本优先（AI 友好）**：Godot 的 `.gd`、`.tscn`、`.tres` 均为纯文本，尽量通过脚本与结构化资源（`Resource`）驱动数据，避免把大量业务逻辑硬编码在难以 diff 的复杂节点配置中。
- **资产可复现**：凡是能用 `tools/blender/` Python 脚本程序化生成的低多边形/风格化模型，都保留生成脚本并在脚本头部注明导出参数，确保后续任何 Agent 都能一键重新生成或微调。
- **无头验证优先**：修改逻辑后优先用 Godot `--headless` 跑语法检查与单元测试/模拟，再让用户打开编辑器试玩体感。
