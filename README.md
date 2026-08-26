# 凯尔迪亚：剑与魔法

个人独立体素沙盒游戏项目（路线：方案 B，Godot 4，不依赖 Minecraft）。

- [计划书.md](计划书.md)：世界观、系统设计、技术方案、里程碑与验收标准
- [设计prompt.md](设计prompt.md)：AI 美术生成提示词 + Godot 开发提示词

## 当前状态

- [x] 路线确定：方案 B（Godot 4 独立引擎）
- [x] M0 技术验证（体素地形 + 挖掘/放置 + 基础存档）
- [x] M1 世界生成（五大生物群系 + 昼夜天气 + 三类结构 + 四种矿物）
- 后续里程碑见计划书第 5 节

## 环境

- Godot 4.7.2（.NET 版）本地路径：`tools/godot/Godot_v4.7.2-stable_mono_win64/`
- Voxel Tools GDExtension 1.7：`addons/zylann.voxel/`
- .NET SDK 10（当前为 GDScript-only，暂未启用 C#）

> `tools/` 目录已被 .gitignore 排除（本地工具链，不纳入版本库）。

## 运行

1. 把 Voxel Tools 插件解压到工程根目录（其中应包含
   `addons/zylann.voxel/voxel.gdextension`）。
2. 用 Godot 4.7.2（.NET）打开本目录（`project.godot`）。
3. F5 运行主场景 `scenes/main.tscn`。

### 操作

| 按键 | 功能 |
| --- | --- |
| WASD / 空格 / Shift | 移动 / 跳跃 / 疾跑 |
| 鼠标 | 视角 |
| 左键 / 右键 | 挖掘 / 放置 |
| 1 / 2 / 3 | 选块：草 / 土 / 石 |
| F5 | 手动存档 |
| Esc | 释放 / 捕获鼠标 |

### M1 新增内容

- 五大生物群系：晨曦平原、迷雾森林、霜脊山脉、烈日沙漠、幽暗地窟
  （各自地形起伏、地表方块与洞穴强度不同）
- 昼夜循环（12 分钟一天）+ 晴/雨天气，HUD 显示时间/天气/所在群系
- 结构：村庄（广场+井+4 栋小屋）、废墟、灵脉祭坛，确定性生成
- 矿物：秘银 / 精金 / 龙晶 / 暗影水晶，按深度与群系分布
- 模板制作说明见 `docs/结构模板说明.md`

### 存档

- 世界数据保存在 `user://world/`（Windows 下为
  `%APPDATA%\Godot\app_userdata\凯尔迪亚：剑与魔法\world\`）。
- 编辑后 2 秒自动落盘；每 30 秒自动存档；退出时保存；F5 手动存档。

## M0 自动化验收

```powershell
$godot = "tools/godot/Godot_v4.7.2-stable_mono_win64/Godot_v4.7.2-stable_mono_win64.exe"
# 第一轮：修改出生点附近一个方块并存档
& $godot --path . -- --verify-m0
# 第二轮：重启校验改动仍然存在
& $godot --path . -- --verify-m0 --verify-m0-restart
```

第二轮输出 `[M0验证] 重启一致性：PASS` 即验收通过。

## M1 自动化验收

```powershell
$godot = "tools/godot/Godot_v4.7.2-stable_mono_win64/Godot_v4.7.2-stable_mono_win64.exe"
& $godot --headless --path . -- --verify-m1
```

输出 `[M1验证] ===== 结果：PASS =====` 即验收通过
（5 群系实际地形、3 类结构、4 种矿物全部校验）。

视觉巡游截图：

```powershell
& $godot --path . -- --autoshot-tour
```

截图保存在 `user://` 下（`screenshot_m1_*.png`）。

## 目录结构

```
project.godot
scenes/        # main / player
scripts/
  world/       # 地形生成、世界装配、存档、方块 ID
               # biome_map（群系）/ structures（结构模板）
  player/      # 第一人称控制器
  ui/          # HUD
resources/world/  # 生成器等资源
assets/        # 美术素材（M0 暂无外部素材）
tools/         # 本地 Godot（gitignored）
addons/        # Voxel Tools 插件
docs/          # 结构模板制作说明
```
