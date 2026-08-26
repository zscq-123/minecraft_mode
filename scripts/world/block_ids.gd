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
const IRON_ORE := 18
const CRAFTING_TABLE := 19

# ---- 非方块物品（ID >= 100） ----
const STICK := 100
const IRON_INGOT := 101
const MYTHRIL_INGOT := 102
const ADAMANT_INGOT := 103
const DRAGON_CRYSTAL := 104
const SHADOW_CRYSTAL := 105
const APPLE := 106

# 工具（110-139）
const WOOD_PICKAXE := 110
const STONE_PICKAXE := 111
const IRON_PICKAXE := 112
const MYTHRIL_PICKAXE := 113
const ADAMANT_PICKAXE := 114
const WOOD_AXE := 120
const STONE_AXE := 121
const IRON_AXE := 122
const MYTHRIL_AXE := 123
const ADAMANT_AXE := 124
const WOOD_SWORD := 130
const STONE_SWORD := 131
const IRON_SWORD := 132
const MYTHRIL_SWORD := 133
const ADAMANT_SWORD := 134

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
	IRON_ORE: "铁矿石",
	CRAFTING_TABLE: "工作台",
	STICK: "木棍",
	IRON_INGOT: "铁锭",
	MYTHRIL_INGOT: "秘银锭",
	ADAMANT_INGOT: "精金锭",
	DRAGON_CRYSTAL: "龙晶",
	SHADOW_CRYSTAL: "暗影水晶碎片",
	APPLE: "苹果",
	WOOD_PICKAXE: "木镐",
	STONE_PICKAXE: "石镐",
	IRON_PICKAXE: "铁镐",
	MYTHRIL_PICKAXE: "秘银镐",
	ADAMANT_PICKAXE: "精金镐",
	WOOD_AXE: "木斧",
	STONE_AXE: "石斧",
	IRON_AXE: "铁斧",
	MYTHRIL_AXE: "秘银斧",
	ADAMANT_AXE: "精金斧",
	WOOD_SWORD: "木剑",
	STONE_SWORD: "石剑",
	IRON_SWORD: "铁剑",
	MYTHRIL_SWORD: "秘银剑",
	ADAMANT_SWORD: "精金剑",
}
