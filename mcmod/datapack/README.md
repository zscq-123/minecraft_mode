# 凯尔迪亚数据包

> 数据包内容直接放在模组 jar 的 `data/` 目录下，由 Fabric 自动加载：
> `mcmod/src/main/resources/data/kaldea/`，随 `gradlew build` 一并打包进
> `build/libs/kaldea-*.jar`，无需单独安装数据包。

## M1 已实现内容（世界原型）

### 自定义维度 `kaldea:kaldea`

- 主世界风格地形（复用小地图噪声设置），多噪声生物群系分布：
  5 大区域 + 海洋/海滩海岸线。
- 进入方式（游戏内命令）：

```
/execute in kaldea:kaldea run tp @s 0 100 0
```

### 五大区域

| 区域 | 生物群系 ID | 生态特征 |
| --- | --- | --- |
| 晨曦平原 | `kaldea:dawn_plains` | 草原、疏树、村庄、秘银矿脉 |
| 迷雾森林 | `kaldea:misty_forest` | 浓雾、桦树橡树混交林、蘑菇 |
| 霜脊山脉 | `kaldea:frostridge_mountains` | 雪山、山羊、精金/龙晶矿脉 |
| 烈日沙漠 | `kaldea:blazing_desert` | 沙漠、仙人掌、金矿脉、遗迹 |
| 幽暗地窟 | `kaldea:dark_caverns` | 地下洞穴、暗影水晶、荧光石矿脉 |

### 结构（`/locate structure` 可查）

- `kaldea:kaldea_village`：晨曦平原的村庄（复用原版平原村庄模板）
- `kaldea:kaldea_desert_ruins`：烈日沙漠的残破传送门遗迹
- `kaldea:kaldea_ley_line_altar`：灵脉祭坛（自定义 NBT 模板，紫水晶核心 + 海晶灯石柱）

### 特色矿物（M1 用原版方块占位，M2+ 替换为自定义物品）

| 凯尔迪亚资源 | 占位方块 |
| --- | --- |
| 秘银矿脉 | 铜矿石 / 深层铜矿石 |
| 精金矿脉 | 铁矿石 / 深层铁矿石 |
| 龙晶 | 钻石矿石 / 深层钻石矿石 |
| 暗影水晶 | 紫水晶块脉 + 紫水晶晶洞 |
| 金砂 | 金矿石 |

### 目录约定（后续里程碑沿用）

```
src/main/resources/data/kaldea/
  dimension/                # 维度定义
  dimension_type/           # 维度类型
  worldgen/biome/           # 自定义生物群系
  worldgen/configured_feature/   # 地物（矿脉、晶洞）
  worldgen/placed_feature/       # 地物放置规则
  worldgen/structure/            # 结构定义
  worldgen/structure_set/        # 结构分布
  worldgen/template_pool/        # jigsaw 模板池
  structure/                # NBT 结构模板（由 tools/gen_kaldea_structures.py 生成）
  tags/                     # 生物群系标签等
  advancement/ recipe/      # M2/M4 起：任务与配方
```

如需把数据包独立装进某个存档：把 `src/main/resources/data/` 与一个
`pack.mcmeta`（M1 后可补）一起放入存档的 `datapacks/` 目录即可。

## M2 已实现内容（人类社会 v1）

### 货币（模组物品 + 数据包配方）

- `kaldea:copper_coin` / `kaldea:silver_coin` / `kaldea:gold_coin`，
  贴图由 `tools/gen_kaldea_assets.py` 生成，模型/语言文件在 `assets/kaldea/`。
- 配方（`recipe/`）：铜锭→9 铜币、熔炼铜矿→4 铜币、9 铜币↔银币、9 银币↔金币。

### 职业交易（模组 Java）

- 12 个原版职业接入铜币计价菜单（铁匠/药剂师/法师/农民/屠户/猎人/牧民/工匠/皮匠/渔夫/商人），
  注册逻辑在 `src/main/java/com/kaldea/mc/village/KaldeaTrades.java`。

### 声望（模组 Java）

- 计分板 `kaldea_rep`（-100~100）：交易 +1、攻击村民 -5、击杀 -15。
- 命令：`/kaldea reputation [玩家]`；价格随声望浮动（声望越高买越便宜、卖越贵）。

## M3 已实现内容（魔法系统 v1）

### 法力与法术（模组 Java）

- 法力计分板 `kaldea_mana`（100 上限，每秒回复 2，灵脉区域 4）。
- 六大法术定义在 `src/main/java/com/kaldea/mc/magic/KaldeaSpells.java`：
  火球术 / 冰霜新星 / 闪电链 / 石肤术 / 圣光治愈 / 暗影步。
- 法杖（`kaldea:wand`）右键施法；R 键切换法术；HUD 显示法力与当前法术。

### 卷轴（模组物品 + 数据包配方）

- 6 种卷轴：`recipe/scroll_*.json`（纸 + 对应材料），右键学习。
- 灵脉方块标签：`tags/block/ley_line.json`（紫水晶块/簇/晶芽），用于法力加速回复。

### 剑之阶梯（模组物品 + 数据包配方）

- 4 阶自定义剑：精钢剑 / 秘银剑 / 精金剑 / 龙晶剑（`recipe/*_sword.json`），
  属性注册在 `src/main/java/com/kaldea/mc/weapon/KaldeaWeapons.java`。

## M4 已实现内容（任务与事件）

### 任务链（进度驱动，`advancement/quest/`）

- 凯尔迪亚的冒险 → 帮助村长（收集 5 原木）→ 讨伐哥布林（击杀 5 僵尸）→ 深渊领主 → 英雄。
- 奖励通过 `function/quest/reward_*.mcfunction` 发放（银币/金币/龙晶剑）。

### 村庄袭击（`function/raid/`）

- 每 6000 刻（5 分钟）一波：僵尸（哥布林）+ 骷髅射手在玩家周围生成，全服标题告警。
- 击杀数由计分板 `kaldea_goblin_kills`（`minecraft.killed:minecraft.zombie`）统计。

### Boss 深渊领主（`function/boss/`）

- `/kaldea boss` 召唤：掠夺者 + 名称/标签 + 高血量（基础 200 + 倍率加成）+ 力量/抗性。

## M5 已实现内容（打磨）

- 音效：施法音效在 `KaldeaSpells.java` 中随法术施放播放；Boss 咆哮在 `function/boss/spawn.mcfunction`。
- 平衡：袭击间隔 7200 刻（6 分钟）；新增 `recipe/silver_coin_from_smelting_iron.json`、
  `recipe/gold_coin_from_smelting_gold.json` 矿石铸币。
