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

## 6. 开发 Prompt（给 Codex / AI 编程助手，Fabric 路线）

> 用法：每个 prompt 开一个 Codex 会话即可，最好先让 Codex 读《计划书.md》和本手册。
> 当前基座：Minecraft Java 1.21.11 + Fabric Loader 0.19.3 + Fabric API 0.141.6+1.21.11，
> 工程在 `mcmod/`，Java 21，Mojang 官方映射，构建用 `.\gradlew.bat build`。

### 6.1 Fabric 模组骨架（M0，已完成）
```
你是资深 Minecraft 模组开发者。请用 Java 21 + Fabric 1.21.11 维护名为 kaldea 的模组工程（位于 mcmod/）：
1. 主入口类、物品注册（秘银锭、法杖、魔法书）
2. 一个简单的 Mana 数据组件（玩家 NBT 存储魔力值与恢复逻辑）
3. fabric.mod.json 与 mixin 配置正确，最小可编译
交付：可编译代码 + 构建命令 + 简要说明。
验收：在 1.21.11 客户端加载不崩溃，/give 能拿到秘银锭。
```

### 6.2 自定义维度与结构数据包（M1）
```
请为 Minecraft Java 1.21.11 数据包创建：
1. 自定义维度 kaldea:overworld_plus（仿主世界，但调整生物群系权重并加入雾气）
2. 5 个区域对应的 5 个 structure，在对应生物群系生成
3. 一个灵脉祭坛结构，内含特殊方块
4. 完整可加载的目录结构与 pack.mcmeta（放在 mcmod/datapack/）
验收：载入数据包后 /locate 能找到祭坛。
```

### 6.3 人类社会系统（NPC / 职业 / 交易 / 声望，M2）
```
基于 Minecraft 村民体系设计人类社会 v1：
1. 扩展 8 个职业（铁匠、商人、药剂师、卫兵、法师等），各有交易菜单
2. 货币系统：铜/银/金币，用数据包实现矿石铸币配方
3. 声望系统：击杀/帮助影响声望，声望解锁折扣与任务
请给出实现方案 + 关键 JSON/Java 示例代码。
验收：与 NPC 交易使用货币，声望有可见变化。
```

### 6.4 魔法系统（M3，核心卖点）
```
设计 Fabric 模组魔法系统 v1：
1. 六大元素系各 1 个代表法术（火球术、冰霜新星、闪电链、石肤术、圣光治愈、暗影步）
2. Mana 值、冷却、法杖施法、吟唱被打断
3. 法术学习（卷轴 / 导师）
请给出注册表设计、施法核心类与 KeyBinding 方案。
验收：6 个法术都能通过按键施放并造成预期效果。
```

### 6.5 任务与事件系统（M4）
```
用数据包 + 轻量模组实现：
1. 任务链（进度链驱动：帮村长 → 讨伐哥布林 → 获得奖励）
2. 袭击事件（村庄周期性被哥布林/亡灵围攻）
3. 任务日志 UI
请给出进度 JSON 结构与事件触发方案。
验收：能完成主线任务链，村庄受到一次袭击。
```

### 6.6 打磨与交付（M5–M6）
```
为 kaldea 模组做上线前打磨：
1. 音效、UI、平衡调整、图鉴（进度/成就）
2. 一键启动整合包：Fabric 安装器 + 模组 jar + 数据包/资源包
3. 中文语言文件齐全
验收：双击启动器 5 分钟内进入游戏，连续玩 3 小时不烦躁。
```

### 6.7 总开发提示词（一次会话用）
```
我要按《计划书.md》做 Minecraft 模组游戏《凯尔迪亚》，当前里程碑为 M1（世界原型）。
请先读计划书和 mcmod/README.md，然后：1) 检查 mcmod 工程能否构建 2) 搭建数据包骨架 3) 生成 5 区域结构 4) 运行验证。
每一步做完给我简要报告；不问我问题，遇到环境问题自行排查并告诉我结果。
```

---

## 7. 每周开工检查清单
- [ ] 打开《计划书.md》确认当前里程碑与验收标准。
- [ ] 需要新素材 → 用本手册对应 prompt 生成并归档。
- [ ] 需要新功能 → 用第 6 节开发 prompt 开 Codex 会话。
- [ ] 收尾：把改动提交 Git，更新计划书状态。
