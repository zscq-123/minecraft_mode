# 凯尔迪亚：剑与魔法（Fabric 模组工程）

> 路线：方案 A（Minecraft Java 1.21.11 + Fabric），个人自用模组。
> 完整世界观与里程碑见仓库根目录 `计划书.md`。

## 技术栈

| 项 | 版本 |
| --- | --- |
| Minecraft | Java 版 1.21.11 |
| 模组框架 | Fabric Loader 0.19.3 + Fabric API 0.141.6+1.21.11 |
| 构建 | Gradle 9.5.1（wrapper）+ Fabric Loom 1.17 |
| 语言 | Java 21 |
| 映射 | Mojang 官方映射（Official Mojang Mappings） |

## 目录结构

```
src/main/java/com/kaldea/mc/     # 主入口、mixin、后续注册逻辑
src/client/java/com/kaldea/mc/   # 客户端入口、客户端 mixin
src/main/resources/              # fabric.mod.json、mixin 配置、资源
datapack/                        # 数据包（M1 世界原型起启用）
resourcepack/                    # 资源包（M1 起启用）
```

## 常用命令（在 mcmod/ 下执行）

```powershell
.\gradlew.bat build        # 编译并打包（产物在 build/libs/kaldea-0.1.0-m0.jar）
.\gradlew.bat runClient    # 直接启动带本模组的开发客户端
```

首次运行会自动下载 Gradle 与 Minecraft 依赖，需要联网。

## 验收（M0）

- [x] `.\gradlew.bat build` 成功，产出 `build/libs/kaldea-0.1.0-m0.jar`（2026-08-26 验证）
- [ ] 启动客户端不崩溃，日志出现 `[凯尔迪亚] 模组加载完成`
- [ ] 能正常进入一个测试世界游玩

## M1（世界原型）验收

数据包已随模组打包（`src/main/resources/data/kaldea/`），Fabric 服务器实测：

- [x] `datapack list` 显示 `[kaldea (Fabric mod)]` 已启用
- [x] `/locate structure` 找到三种结构：灵脉祭坛 / 村庄 / 沙漠遗迹
- [x] `/locate biome` 找到全部五个自定义群系
- [ ] 本地客户端进世界肉眼验收（进入命令见仓库根 README）

说明：M1 矿物为原版方块占位（秘银=铜矿、精金=铁矿、龙晶=钻石、暗影水晶=紫水晶、金砂=金矿），
M2/M3 起再替换为自定义物品与贴图。

## M2（人类社会 v1）验收

- [x] 铜币 / 银币 / 金币物品 + 贴图/模型/中英文名，6 个铸币与兑换配方（服务器实测加载 1476 个配方）
- [x] 12 个职业接入铜币计价交易菜单（铁匠/药剂师/法师/农民/屠户/猎人/牧民/工匠/皮匠/渔夫/商人）
- [x] 声望计分板：交易 +1 / 攻击 -5 / 击杀 -15，`/kaldea reputation [玩家]` 查询
- [ ] 客户端进世界与村民交易肉眼验收（交易面板、铜币图标、声望提示）

### 玩法说明

- 获得铜币：熔炼铜矿石（4 铜币/块）或用铜锭合成（9 铜币/锭）。
- 兑换：9 铜币 = 1 银币，9 银币 = 1 金币（`silver_coin_from_copper` 等配方）。
- 声望：与村民交易 +1，伤害村民 -5，击杀 -15；声望影响交易价格。

## M3（魔法系统 v1）验收

- [x] 法力值：100 上限，每秒回复 2（灵脉区域 4），灵脉 = 紫水晶方块标签
- [x] 六大法术：火球术 / 冰霜新星 / 闪电链 / 石肤术 / 圣光治愈 / 暗影步（法力消耗 + 冷却）
- [x] 法杖右键施法、R 键切换法术、HUD 显示法力条与当前法术（客户端代码已就绪）
- [x] 6 种法术卷轴（配方：纸 + 对应材料）与法师职业卷轴/法杖交易
- [x] `/kaldea mana`、`/kaldea learn <法术>` 命令（服务器实测生效）
- [ ] 客户端进游戏实测：学卷轴 → 持法杖 → R 切换 → 右键施法，看特效与法力消耗

### 玩法说明（魔法）

- 合成法杖：紫水晶碎片 + 木棍（`wand` 配方）；卷轴：纸 + 对应材料（烈焰粉/雪球/火药/圆石/金粒/煤炭）。
- 使用卷轴学习法术（右键）；按 R 切换当前法术；持法杖右键施放。
- 法师（图书馆管理员）L2/L3 会出售部分卷轴与法杖（铜币）。
