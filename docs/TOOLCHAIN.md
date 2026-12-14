# TOOLCHAIN.md — Godot 4.8 + Blender 4.4.3 脚本化指南

本文件记录当前工作区的本地工具链探测结果，以及 AI 如何通过 CLI/脚本驱动 Godot 与 Blender。

---

## 1. 已探测到的本地工具路径

| 工具 | 版本 | 可执行文件路径 | 当前状态 |
| :--- | :--- | :--- | :--- |
| **Blender** | 4.4.3 | `E:\Program Files\Blender Foundation\Blender 4.4\blender.exe` | 沙箱内 CLI 与无头 `.glb` 导出已验证通过 |
| **Godot** | 4.8-stable | `E:\Godot_v4.8-stable_win64\Godot_v4.8-stable_win64_console.exe` | 已定位；默认沙箱下执行返回 `Access is denied` |

> **关于 Godot 沙箱权限的小贴士**：
> 当前 Godot 放在 `E:\Godot_v4.8-stable_win64\`（非 `Program Files` 目录），默认终端沙箱对其没有执行权限。
> 若希望后续 AI 能直接无障碍运行 Godot 无头检查与自动化测试，建议二选一：
> 1. 将 `Godot_v4.8-stable_win64` 移动到 `E:\Program Files\Godot\`；
> 2. 或在 AI 需要调用 Godot CLI 时授权非沙箱运行。

---

## 2. Blender 脚本化产出管线（已跑通）

AI 无法像人类一样用鼠标在 Blender 里点选建模，但可以通过 **Python (`bpy`) + 无头模式** 100% 自动化产出 3D 资产：

```powershell
& "E:\Program Files\Blender Foundation\Blender 4.4\blender.exe" --background --python tools\blender\<script>.py -- <output_path.glb>
```

### 适合 AI 脚本化的产出物
- **场景模块与棋盘地形**：网格地板、掩体箱、路灯、墙体、建筑白盒、模块化城市街区。
- **风格化角色/单位**：低多边形机械体、无人机、几何棋子、武器配件（步枪、盾牌、近战刃）。
- **材质与视觉自检**：通过 `Principled BSDF` 设置金属度/粗糙度/自发光颜色；必要时可用 Eevee/Workbench 无头渲染一张 `.png` 预览图给 AI 或你检查外观。

---

## 3. Godot 4.8 脚本化与无头协作

Godot 4 的所有核心工程文件都是**纯文本**：
- `project.godot`：项目配置
- `*.gd`：GDScript 逻辑脚本
- `*.tscn`：场景树文本序列化
- `*.tres`：自定义 `Resource` 数据资产（非常适合存职业、特质、技能、武器数值）

### 常用无头 CLI 模式（待 `game/project.godot` 创建后启用）
- **脚本语法与项目校验**：
  `Godot_v4.8-stable_win64_console.exe --headless --path game --check-only`（或运行指定测试脚本）
- **自动化测试 / 战斗数值模拟**：
  `Godot_v4.8-stable_win64_console.exe --headless --path game --script res://tests/run_tests.gd`
- **场景/资源批量生成**：
  用编辑器工具脚本（`@tool` / `SceneTree` 脚本）批量从 JSON/CSV 生成 `.tres` 资源文件。
