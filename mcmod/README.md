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
