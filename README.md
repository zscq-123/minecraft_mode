# 凯尔迪亚：剑与魔法

个人体素沙盒游戏项目（路线：方案 A，Minecraft Java 1.21.11 + Fabric，基于 Minecraft 原版）。

- [计划书.md](计划书.md)：世界观、系统设计、技术方案、里程碑与验收标准
- [设计prompt.md](设计prompt.md)：AI 美术生成提示词 + Fabric 开发提示词
- [mcmod/README.md](mcmod/README.md)：Fabric 模组工程说明（构建 / 运行 / 验收）

## 当前状态

- [x] 路线确定：方案 A（Minecraft Java 1.21.11 + Fabric）
- [x] M0 环境搭建（Fabric 工程骨架 + 数据包/资源包占位目录，构建通过）
- [x] M1 世界原型（自定义维度 `kaldea:kaldea` + 5 区域 + 村庄/废墟/祭坛，服务器实测 PASS）
- [x] M2 人类社会 v1（铜/银/金币 + 12 职业交易菜单 + 声望系统，服务器实测 PASS）
- [x] M3 剑与魔法 v1（法力/法杖/6 大法术/卷轴 + 精钢·秘银·精金·龙晶四阶剑，服务器实测 PASS）
- [x] M4 任务与事件（任务链 + 村庄袭击 + 深渊领主 Boss，服务器实测 PASS）
- [x] M5 打磨（法术音效 + 平衡 + 一键启动整合包，已安装到本机启动器）
- [ ] 后续里程碑见计划书第 5 节

## 方案变更说明

- v2.3 及之前为**方案 B**（Godot 4 独立引擎），已完成 M0–M2（体素地形 / 5 区域 / 背包·合成·工具），
  代码保留在 git 分支 `codex/m0-voxel-slice`、`codex/m1-world-gen`、`codex/m2-survival`；本机仍可用
  Godot 4.7.2 打开工程游玩，但已不再推进。
- v3.0 起改为**方案 A**：在 Minecraft Java 1.21.11 上以 Fabric 模组 + 数据包 + 资源包实现《凯尔迪亚》。

## 环境

- Minecraft Java 版 1.21.11（本机已安装，路径 `%APPDATA%\.minecraft`）
- JDK 21（Microsoft Build of OpenJDK，已安装）
- Fabric Loader 0.19.3 + Fabric API 0.141.6+1.21.11
- Gradle 9.5.1 wrapper（首次构建自动下载）

## 构建与运行

```powershell
cd mcmod
.\gradlew.bat build        # 编译并打包
.\gradlew.bat runClient    # 启动带模组的开发客户端（首次需联网下载依赖）
```

或一键启动（构建 + 装 Fabric Loader + 装模组 + 打开启动器）：

```powershell
.\start_kaldea.bat -Launch
```

本机已完成安装：Minecraft 启动器里选择 **fabric-loader-1.21.11** 配置档即可直接游玩。
手动安装同样可行：用 Fabric 安装器为 1.21.11 建加载器配置档，把
`mcmod/build/libs/kaldea-*.jar` 放入 `%APPDATA%\.minecraft\mods\`。

进入凯尔迪亚大陆（游戏内命令）：

```
/execute in kaldea:kaldea run tp @s 0 100 0
```

找结构：`/locate structure kaldea:kaldea_village`、
`/locate structure kaldea:kaldea_ley_line_altar`、
`/locate structure kaldea:kaldea_desert_ruins`。

## 目录结构

```
mcmod/           # 方案 A 活动工程：Fabric 模组 + 数据包 + 资源包
计划书.md        # 世界观、里程碑、验收标准
设计prompt.md    # 美术与开发提示词
```
