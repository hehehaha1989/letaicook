# Aether Foundry - KF Arena (`kf_arena/`)

独立于仓库 `game/` 目录的 **Godot 4.8 + Blender 4.4.3** 第一人称波次生存原型（Killing Floor 2 × Payday 2 构筑风）。

## 快速运行

- 直接用 Godot 4.8 打开 `kf_arena/project.godot` 并运行（主场景为 `res://scenes/lobby.tscn`）。
- 完整设计与数值说明见 [docs/DESIGN.md](docs/DESIGN.md)。

## 操作键位

| 按键 | 功能 |
| --- | --- |
| `WASD` | 移动 |
| `Shift` / `Ctrl` 或 `C` / `Space` | 疾跑 / 蹲伏（触发神射手专注） / 跳跃 |
| `鼠标左键` / `鼠标右键` | 开火或近战挥砍 / 瞄准（医疗与佣兵副手发射治疗镖；近战武器按住右键格挡减伤 65%） |
| `1` `2` `3` / 滚轮 | 切换副手 / 主手 / 特殊武器（含 24 把武器与 5 种特化改装套件） |
| `R` / `V` | 换弹 / 快速近战重击 |
| `Q` / `G` | 职业注射器或爆破兵 Stoic 净化酒壶 / 投掷战术手榴弹（5 种型号） |
| `X` | 智能 Overclock / Overdrive 极速狂飙（≥75% 手动启动；场上无敌自动转纯极速狂飙；慢动作中再按 `[X]` 提前退出慢动作并保留 8s 狂飙增益！） |
| `E` / `B` | 与军火舱交互 / 快捷打开军火商（波间或随时补给） |
| `F11` | 切换全屏 / 高分屏自适应窗口 |
| `Esc` | 暂停 / 灵敏度与 FOV 设置 / 撤离结算 |

## 一键重新生成 UI SVG 与 3D 资产（Python + Blender 4.4.3）

```powershell
python kf_arena/tools/generate_ui_svgs.py
$BLENDER = "E:\Program Files\Blender Foundation\Blender 4.4\blender.exe"
& $BLENDER --background --python kf_arena/tools/blender/generate_arena_map.py -- kf_arena/assets/generated/map
& $BLENDER --background --python kf_arena/tools/blender/generate_weapons.py -- kf_arena/assets/generated/weapons
& $BLENDER --background --python kf_arena/tools/blender/generate_enemies.py -- kf_arena/assets/generated/enemies
```

## 无头自动化验证（Godot 4.8）

```powershell
$GODOT = "E:\Godot_v4.8-stable_win64\Godot_v4.8-stable_win64_console.exe"
& $GODOT --headless --path kf_arena --import --quit
& $GODOT --headless --path kf_arena --script tools/godot/test_data_and_balance.gd
& $GODOT --headless --path kf_arena --script tools/godot/test_combat_simulation.gd
& $GODOT --headless --path kf_arena --script tools/godot/test_scenes_smoke.gd
```
