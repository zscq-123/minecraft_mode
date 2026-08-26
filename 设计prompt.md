# 设计 Prompt 手册

> 配套《计划书.md》使用。
> 美术 prompt：可直接粘贴给 Codex 的图像生成功能（或 Midjourney 等工具）。
> 开发 prompt：可直接新开一个 Codex 会话使用。

## 0. 使用说明与通用技巧

**风格基座（建议每个美术 prompt 都带上）**
- 主风格：中世纪奇幻 + 温暖手绘质感 + 体素/像素风混合。
- 统一色板：大地色系为主，魔法元素用蓝紫/金色点缀。
- 通用结尾：`high detail, soft lighting, cohesive color palette`。
- 通用负向词：`blurry, low quality, watermark, text, extra limbs, deformed`。

**迭代套路**
1. 第一次生成 → 挑最接近的一张。
2. 微调：说"保持构图，把主色调换成 X，增加 Y 元素"。
3. 定稿后当作统一参考图，后续 prompt 追加："same style as [参考图]"，保证风格一致。

**素材管理规范**
- 目录：`assets/art/原始生成/`、`assets/art/已定稿/`、`assets/art/贴图/`。
- 命名：`区域_类型_名称_v版本.png`，例如 `霜脊山脉_概念图_矮人要塞_v1.png`。
- 每张定稿图旁边记录所用 prompt（方便复现）。

---

## 1. 项目主视觉（封面 / 启动图）

### P1.1 王国全景
```
中世纪奇幻体素风格游戏封面图，广角俯瞰晨曦平原上的王国都城，石质城墙围绕，中央城堡升起旗帜，远处可见迷雾森林与雪山，天空有飞龙剪影，温暖的黄昏光线，云层透出金色阳光，电影感构图，史诗氛围，high detail, soft lighting, cohesive color palette
Negative: blurry, low quality, watermark, text, deformed
16:9
```

### P1.2 剑与魔法对立构图
```
游戏主视觉，左右对称构图：左侧是持剑骑士（金属铠甲、红色披风），右侧是白袍法师（掌心有蓝色魔法球），两人背靠背站在发光符文祭坛前，背景是正在被黑暗吞没的城镇，强对比光影，暗黑奇幻与希望并存，插画质感，high detail, dramatic lighting
Negative: blurry, low quality, watermark, text, extra limbs, deformed
16:9
```

### P1.3 冒险启程横幅
```
宽幅横幅插画：三名冒险者（剑士、法师、弓箭手）在黄昏荒野中走向远处亮灯的村庄，村庄炊烟升起，路边有破损的古代石像，星星开始出现，温暖的篝火色调，冒险感与归属感，21:9, high detail
Negative: blurry, low quality, watermark, text, deformed
21:9
```

---

## 2. 世界概念图（每个区域 1 张，用于统一美术风格）

### P2.1 晨曦平原村庄
```
中世纪奇幻村庄概念图：石木混建房屋围绕中心广场，风车与麦田，溪流木桥，村民忙碌，远处的骑士团城堡剪影，阳光明媚的清晨，柔光，体素风与手绘插画结合，high detail, cohesive color palette
Negative: blurry, low quality, watermark, text, deformed
16:9
```

### P2.2 迷雾森林
```
迷雾森林概念图：巨树与苔藓石阶，发光蘑菇与蓝色萤火虫，雾气弥漫，林间隐约有猎人木屋和魔法泉水，冷绿与蓝紫色调，神秘静谧，手绘插画质感，high detail, soft lighting
Negative: blurry, low quality, watermark, text, deformed
16:9
```

### P2.3 霜脊山脉矮人要塞
```
雪山矮人要塞概念图：山壁凿出的石堡，巨型铁门与熔炉烟囱，雪地矿车轨道，火把暖光与冷蓝雪地对比，远处暴风雪云层，厚重结实的石工质感，high detail, dramatic lighting
Negative: blurry, low quality, watermark, text, deformed
16:9
```

### P2.4 烈日沙漠商队与遗迹
```
沙漠遗迹概念图：烈日下黄沙中的半塌方尖碑与狮身雕像，商队骆驼与帐篷在绿洲边扎营，沙丘纹理清晰，橙黄色调，风中扬沙，古代文明的神秘感，high detail
Negative: blurry, low quality, watermark, text, deformed
16:9
```

### P2.5 幽暗地窟
```
地下溶洞与矿道概念图：钟乳石与地下湖，暗影水晶散发紫光，破损的矿车轨道，远处洞窟中哥布林营地的火光，冷蓝紫主色调配暖色点缀，幽闭压迫感，high detail, volumetric lighting
Negative: blurry, low quality, watermark, text, deformed
16:9
```

### P2.6 灵脉祭坛（魔法节点）
```
魔法灵脉祭坛概念图：石环祭坛中央悬浮发光的水晶柱，地面符文从中心向外扩散，蓝紫色能量流注入大地，周围草木反常地发光，夜晚星空，神秘庄严，high detail, glowing effects
Negative: blurry, low quality, watermark, text, deformed
16:9
```

---

## 3. 角色与生物概念图

### 3.1 玩家剑士套装
```
中世纪奇幻角色概念图：全身立绘，年轻剑士，精钢半身甲配蓝披风，腰间佩剑，站姿自信，三视图风格（正面/侧面/背面），游戏角色设定稿，clean lineart, high detail
Negative: blurry, low quality, watermark, text, extra limbs, deformed
3:4
```

### 3.2 玩家法师套装
```
中世纪奇幻角色概念图：全身立绘，白袍法师，蓝色魔法纹路斗篷，手持镶嵌水晶的法杖，兜帽半遮脸，魔力微光环绕，三视图风格，游戏角色设定稿，clean lineart, high detail
Negative: blurry, low quality, watermark, text, extra limbs, deformed
3:4
```

### 3.3 村民 / 农民
```
中世纪奇幻 NPC 概念图：中年农民，粗布麻衣，草帽与围裙，扛着锄头，憨厚友善的表情，半身像游戏角色设定稿，温暖色调，clean lineart, high detail
Negative: blurry, low quality, watermark, text, extra limbs, deformed
3:4
```

### 3.4 铁匠
```
中世纪奇幻 NPC 概念图：魁梧铁匠，皮围裙与臂甲，手持铁锤，站在铁砧旁，肌肉结实，胡须浓密，暖炉火光映照，半身像游戏角色设定稿，high detail
Negative: blurry, low quality, watermark, text, extra limbs, deformed
3:4
```

### 3.5 商人
```
中世纪奇幻 NPC 概念图：圆润精明的商人，华丽的外套与钱袋，手拿账本，面带生意笑容，身后是堆满货物的摊铺，半身像游戏角色设定稿，high detail
Negative: blurry, low quality, watermark, text, extra limbs, deformed
3:4
```

### 3.6 卫兵 / 骑士
```
中世纪奇幻 NPC 概念图：王国卫兵，全身板甲与蓝色军服，持长矛与盾牌，盾上有王国纹章，站岗姿态，庄重可靠，半身像游戏角色设定稿，high detail
Negative: blurry, low quality, watermark, text, extra limbs, deformed
3:4
```

### 3.7 国王
```
中世纪奇幻 NPC 概念图：年迈国王，王冠与深红金边长袍，手持权杖，坐在王座上，威严中带一丝疲惫，背景是宫殿大厅，半身像游戏角色设定稿，high detail
Negative: blurry, low quality, watermark, text, extra limbs, deformed
3:4
```

### 3.8 法师导师
```
中世纪奇幻 NPC 概念图：睿智老法师，深蓝法师袍与尖帽，长白胡须，漂浮的魔法书围绕身边，手托发光符文，温和微笑，半身像游戏角色设定稿，high detail
Negative: blurry, low quality, watermark, text, extra limbs, deformed
3:4
```

### 3.9 哥布林（普通怪）
```
奇幻游戏怪物概念图：绿色哥布林，尖耳朵，破旧皮甲，手持弯刀与木盾，龇牙咧嘴，弯腰蓄势的进攻姿态，半身像游戏角色设定稿，cartoonish but menacing, high detail
Negative: blurry, low quality, watermark, text, extra limbs, deformed
3:4
```

### 3.10 骷髅法师（精英怪）
```
奇幻游戏怪物概念图：披着残破暗紫斗篷的骷髅法师，眼眶中燃烧蓝色鬼火，手骨握着骨制法杖，周围环绕紫色魔力，漂浮于地面之上，半身像游戏角色设定稿，high detail, glowing effects
Negative: blurry, low quality, watermark, text, extra limbs, deformed
3:4
```

### 3.11 深渊领主（Boss）
```
奇幻游戏 Boss 概念图：深渊领主，全身黑曜石般甲壳，双角与岩浆裂纹，手持巨大双手剑，站在燃烧的祭坛废墟中，猩红与黑紫主色调，压迫感强，电影感仰视构图，high detail, dramatic lighting
Negative: blurry, low quality, watermark, text, extra limbs, deformed
16:9
```

### 3.12 巨龙（最终 Boss）
```
奇幻游戏 Boss 概念图：盘踞在山巅废墟上的巨龙，蓝灰色鳞甲，翅膀张开遮住月光，眼中金色竖瞳，口中有雷电凝聚，周围乌云环绕，史诗感，high detail, dramatic lighting
Negative: blurry, low quality, watermark, text, extra limbs, deformed
16:9
```

---

## 4. UI 与图标

### 4.1 六大魔法系图标（一套 6 张）
```
游戏 UI 图标组：6 枚圆形魔法系图标，火焰（红橙）、冰霜（冰蓝）、雷电（金黄）、大地（土棕）、光明（白金）、暗影（深紫），风格统一，中世纪符文装饰边框，透明背景，居中构图，game asset icon, flat style with subtle gradient, high detail
Negative: blurry, low quality, watermark, text, inconsistent style, deformed
1:1
```

### 4.2 货币图标（铜币 / 银币 / 金币）
```
游戏 UI 图标组：三枚圆形货币图标，铜币、银币、金币，金属质感，正面刻有王国纹章（盾与剑），风格统一，透明背景，game asset icon, high detail
Negative: blurry, low quality, watermark, text, deformed
1:1
```

### 4.3 UI 面板边框（羊皮纸风格）
```
游戏 UI 素材：中世纪羊皮纸风格面板边框，深色木框 + 金色包边，四角有藤蔓纹饰，中央大面积留白，可平铺拼接，游戏界面素材，transparent background, seamless pattern, high detail
Negative: blurry, low quality, watermark, text, deformed
1:1
```

### 4.4 成就 / 徽章
```
游戏 UI 徽章组：6 枚六边形成就徽章，主题分别为探索、贸易、锻造、法术、讨伐、声望，金属与珐琅质感，中世纪风格，风格统一，透明背景，game asset icon, high detail
Negative: blurry, low quality, watermark, text, inconsistent style, deformed
1:1
```

---

## 5. 像素贴图（16×16，Minecraft 资源包用）

> 说明：AI 生成的贴图通常需要后期对格、补帧，生成后导入资源包前先人工检查。

### 5.1 魔法方块
```
16x16 pixel art game texture, single block tile, 魔法水晶矿石方块（紫蓝色水晶从石头中突出）, front view, flat shading, high contrast, game asset, pixel art
Negative: blurry, 3D render, watermark, text, deformed
```

### 5.2 矿石与金属锭
```
16x16 pixel art game texture, single item icon, 秘银锭（银白泛蓝光金属条），居中，带高光与描边，透明背景，game asset, pixel art
Negative: blurry, 3D render, watermark, text, deformed
```

### 5.3 作物与建筑方块
```
16x16 pixel art game texture, single block tile, 魔法小麦（蓝紫色麦穗，微光），正面视图，flat shading，与 Minecraft 原版作物风格匹配，game asset, pixel art
Negative: blurry, 3D render, watermark, text, deformed
```

### 5.4 武器贴图（剑系列，一次出 5 把）
```
16x16 pixel art game textures, five swords in a row on transparent background：铁剑、精钢剑、秘银剑、精金剑、龙晶剑，风格统一，逐把进阶（材质与装饰越来越华丽），game asset, pixel art, sprite sheet
Negative: blurry, 3D render, watermark, text, deformed
```

### 5.5 生物贴图（8 方向行走帧）
```
16x16 pixel art sprite sheet, 哥布林行走动画 8 帧，正反侧四方向，绿色皮肤破旧皮甲，透明背景，game asset, pixel art, sprite sheet
Negative: blurry, 3D render, watermark, text, extra limbs, deformed
```

---

## 6. 开发 Prompt（给 Codex / AI 编程助手，Godot 4 路线）

> 用法：每个 prompt 开一个 Codex 会话即可，最好先让 Codex 读《计划书.md》和本手册。

### 6.1 Godot 体素地形垂直切片（M0）
```
请用 Godot 4.x（.NET 版）+ Voxel Tools 插件创建一个体素地形最小工程：
1. 程序化地形（FastNoiseLite 噪声：高度 + 洞穴 + 3 种方块：草、土、石）
2. 玩家第一人称控制器，可以挖方块、放方块
3. 简单存档：世界变更写入磁盘，重启后保持一致
4. 项目结构清晰（scripts / worlds / ui 分目录）
交付：完整可运行的 Godot 工程 + 启动步骤 README。
验收：进游戏能走能挖能放，重启后地形不变。
```

### 6.2 世界生成（生物群系与结构，M1）
```
在 Godot 4 体素工程中实现世界生成 v1：
1. 5 个生物群系：晨曦平原、迷雾森林、霜脊山脉、烈日沙漠、幽暗地窟，各有地形参数与地表方块
2. 昼夜循环与简单天气
3. 结构生成：村庄、废墟、灵脉祭坛三类模板（预置体素模板 → 按群系条件写入世界）
4. 矿物分布：秘银/精金/龙晶/暗影水晶按深度与群系生成
交付：可运行的生成代码 + 模板制作说明。
验收：走一圈能看到全部 5 个区域和至少 3 种结构。
```

### 6.3 背包与合成系统（M2）
```
为 Godot 4 体素游戏实现生存基础系统：
1. 物品数据（id、名称、图标、堆叠数、可放置/可食用等标签）
2. 背包 + 快捷栏 UI（拖拽、拆分、丢弃）
3. 合成表系统（3x3 / 工作台），用 JSON 定义配方
4. 工具系统：镐/斧/剑，按材质区分速度与伤害
交付：可运行的脚本与示例配方 JSON。
验收：能采集→合成工具→用工具挖更高级方块。
```

### 6.4 战斗系统 v1（M3）
```
为 Godot 4 体素游戏实现战斗 v1：
1. 玩家近战：挥剑动画、命中判定、连击
2. 怪物：哥布林（近战）与骷髅法师（远程），简单状态机（巡逻/追击/攻击/受伤/死亡）
3. 血量/护甲/伤害公式，死亡掉落物品
4. 玩家死亡与重生点
交付：可运行的战斗场景 + 怪物行为说明。
验收：能打死哥布林并捡到掉落物，玩家死亡能重生。
```

### 6.5 魔法系统（M4，核心卖点）
```
为 Godot 4 体素游戏设计魔法系统 v1：
1. Mana 值与恢复（灵脉区域恢复加速）
2. 六大系各 1 个代表法术：火球术、冰霜新星、闪电链、石肤术、圣光治愈、暗影步
3. 法杖施法：装备法杖后按键施法，带冷却与粒子效果
4. 法术学习：卷轴物品右键学习，存入法术栏
交付：可运行的施法核心 + 法术数据脚本 + 粒子说明。
验收：6 个法术都能施放并产生预期效果。
```

### 6.6 NPC 社会系统（M5）
```
为 Godot 4 体素游戏实现人类社会 v1：
1. NPC 生成：村庄模板生成时配套刷出居民（农民/铁匠/商人/卫兵/村长）
2. NPC AI：白天工作、夜间回屋的简单日程 + 寻路（NavigationAgent）
3. 交易 UI：打开商人面板，货币为铜/银/金币，商品由 JSON 配置
4. 声望系统：交易与帮助提升声望，攻击村民降低；声望影响价格与任务解锁
交付：可运行的 NPC 场景 + 交易面板 + 声望数值。
验收：能和商人买卖、声望有可见变化，村民晚上会回家。
```

### 6.7 任务与事件系统（M6）
```
为 Godot 4 体素游戏实现任务与事件 v1：
1. 任务链示例：帮村长收集 5 个木材 → 讨伐 3 只哥布林 → 获得银币与声望奖励
2. 任务日志 UI：当前任务、进度、奖励
3. 袭击事件：村庄每隔一段时间被哥布林波次围攻，村民参与防守
4. Boss 战：深渊领主（多阶段：召唤小怪 → 冲锋 → 狂暴）
交付：可运行的任务脚本 + 事件调度器。
验收：完成一条任务链，村庄成功经历一次袭击。
```

### 6.8 存档系统
```
为 Godot 4 体素游戏设计存档方案：
1. 世界存档：已修改区块增量保存，未修改区块不落盘
2. 玩家存档：位置、背包、血量、Mana、声望
3. 社会存档：NPC 状态、任务进度、已发生事件
4. 自动存档（每 5 分钟）+ 手动存档（退出时）
交付：存档管理器 + 数据格式说明。
验收：重启游戏后世界、玩家与社会状态完全恢复。
```

### 6.9 总开发提示词（一次会话用）
```
我要按《计划书.md》做 Godot 4 独立体素游戏《凯尔迪亚》，当前里程碑为 M0（技术验证）。
请先读计划书，然后：1) 检查环境（Godot 4 是否安装）2) 搭建体素工程 3) 实现程序化地形与挖掘放置 4) 运行验证。
每一步做完给我简要报告；不问我问题，遇到环境问题自行排查并告诉我结果。
```

---

## 7. 每周开工检查清单
- [ ] 打开《计划书.md》确认当前里程碑与验收标准。
- [ ] 需要新素材 → 用本手册对应 prompt 生成并归档。
- [ ] 需要新功能 → 用第 6 节开发 prompt 开 Codex 会话。
- [ ] 收尾：把改动提交 Git，更新计划书状态。
