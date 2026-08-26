class_name BlockIds
## 方块 ID 全局常量表。
## 之后扩展方块时在这里追加，保持 ID 稳定（旧存档兼容）。

const AIR := 0
const GRASS := 1
const DIRT := 2
const STONE := 3
const SNOW := 4
const SAND := 5
const SANDSTONE := 6
const DARKSTONE := 7
const WOOD := 8
const LEAVES := 9
const MUSHROOM := 10
const COBBLE := 11
const PLANKS := 12
const RUNESTONE := 13
const ORE_MYTHRIL := 14
const ORE_ADAMANT := 15
const ORE_DRAGON_CRYSTAL := 16
const ORE_SHADOW_CRYSTAL := 17

const BLOCK_NAMES := {
	AIR: "空气",
	GRASS: "草方块",
	DIRT: "泥土",
	STONE: "石头",
	SNOW: "雪",
	SAND: "沙子",
	SANDSTONE: "砂岩",
	DARKSTONE: "暗石",
	WOOD: "原木",
	LEAVES: "树叶",
	MUSHROOM: "发光蘑菇",
	COBBLE: "圆石",
	PLANKS: "木板",
	RUNESTONE: "符文石",
	ORE_MYTHRIL: "秘银矿石",
	ORE_ADAMANT: "精金矿石",
	ORE_DRAGON_CRYSTAL: "龙晶矿石",
	ORE_SHADOW_CRYSTAL: "暗影水晶",
}

## 快捷栏可选方块（1-8 键），只放“可手工放置”的方块。
const HOTBAR := [
	DIRT,
	STONE,
	WOOD,
	PLANKS,
	COBBLE,
	SAND,
	SNOW,
	DARKSTONE,
]

const HOTBAR_NAMES := [
	"泥土", "石头", "原木", "木板",
	"圆石", "沙子", "雪", "暗石",
]
