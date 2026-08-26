class_name BlockIds
## 方块 ID 全局常量表（M0：草/土/石）。
## 之后扩展方块时在这里追加，保持 ID 稳定（旧存档兼容）。

const AIR := 0
const GRASS := 1
const DIRT := 2
const STONE := 3

const BLOCK_NAMES := {
	AIR: "空气",
	GRASS: "草方块",
	DIRT: "泥土",
	STONE: "石头",
}

const FIRST_PLACEABLE := DIRT
const LAST_PLACEABLE := STONE
