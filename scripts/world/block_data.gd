class_name BlockData
## 方块显示/物理数据表：每格记录贴图瓦片与是否可放置。
## 贴图集为 8x8 瓦片（16px/片），坐标 (tx, ty)。

const TILE_GRASS_SIDE := Vector2i(0, 0)
const TILE_GRASS_TOP := Vector2i(1, 0)
const TILE_DIRT := Vector2i(2, 0)
const TILE_STONE := Vector2i(3, 0)
const TILE_SNOW := Vector2i(4, 0)
const TILE_SAND := Vector2i(5, 0)
const TILE_SANDSTONE := Vector2i(6, 0)
const TILE_DARKSTONE := Vector2i(7, 0)
const TILE_WOOD_SIDE := Vector2i(0, 1)
const TILE_WOOD_TOP := Vector2i(1, 1)
const TILE_LEAVES := Vector2i(2, 1)
const TILE_MUSHROOM := Vector2i(3, 1)
const TILE_COBBLE := Vector2i(4, 1)
const TILE_PLANKS := Vector2i(5, 1)
const TILE_RUNESTONE := Vector2i(6, 1)
const TILE_MYTHRIL := Vector2i(7, 1)
const TILE_ADAMANT := Vector2i(0, 2)
const TILE_DRAGON_CRYSTAL := Vector2i(1, 2)
const TILE_SHADOW_CRYSTAL := Vector2i(2, 2)

## 方块数据表。字段：名称、顶/侧/底贴图、是否可放置（快捷栏）。
const DATA := {
	BlockIds.AIR: { "name": "空气", "top": Vector2i.ZERO, "side": Vector2i.ZERO, "bottom": Vector2i.ZERO, "placeable": false },
	BlockIds.GRASS: { "name": "草方块", "top": TILE_GRASS_TOP, "side": TILE_GRASS_SIDE, "bottom": TILE_DIRT, "placeable": false },
	BlockIds.DIRT: { "name": "泥土", "top": TILE_DIRT, "side": TILE_DIRT, "bottom": TILE_DIRT, "placeable": true },
	BlockIds.STONE: { "name": "石头", "top": TILE_STONE, "side": TILE_STONE, "bottom": TILE_STONE, "placeable": true },
	BlockIds.SNOW: { "name": "雪", "top": TILE_SNOW, "side": TILE_SNOW, "bottom": TILE_SNOW, "placeable": true },
	BlockIds.SAND: { "name": "沙子", "top": TILE_SAND, "side": TILE_SAND, "bottom": TILE_SAND, "placeable": true },
	BlockIds.SANDSTONE: { "name": "砂岩", "top": TILE_SANDSTONE, "side": TILE_SANDSTONE, "bottom": TILE_SANDSTONE, "placeable": true },
	BlockIds.DARKSTONE: { "name": "暗石", "top": TILE_DARKSTONE, "side": TILE_DARKSTONE, "bottom": TILE_DARKSTONE, "placeable": true },
	BlockIds.WOOD: { "name": "原木", "top": TILE_WOOD_TOP, "side": TILE_WOOD_SIDE, "bottom": TILE_WOOD_TOP, "placeable": true },
	BlockIds.LEAVES: { "name": "树叶", "top": TILE_LEAVES, "side": TILE_LEAVES, "bottom": TILE_LEAVES, "placeable": true },
	BlockIds.MUSHROOM: { "name": "发光蘑菇", "top": TILE_MUSHROOM, "side": TILE_MUSHROOM, "bottom": TILE_MUSHROOM, "placeable": false },
	BlockIds.COBBLE: { "name": "圆石", "top": TILE_COBBLE, "side": TILE_COBBLE, "bottom": TILE_COBBLE, "placeable": true },
	BlockIds.PLANKS: { "name": "木板", "top": TILE_PLANKS, "side": TILE_PLANKS, "bottom": TILE_PLANKS, "placeable": true },
	BlockIds.RUNESTONE: { "name": "符文石", "top": TILE_RUNESTONE, "side": TILE_RUNESTONE, "bottom": TILE_RUNESTONE, "placeable": true },
	BlockIds.ORE_MYTHRIL: { "name": "秘银矿石", "top": TILE_MYTHRIL, "side": TILE_MYTHRIL, "bottom": TILE_MYTHRIL, "placeable": false },
	BlockIds.ORE_ADAMANT: { "name": "精金矿石", "top": TILE_ADAMANT, "side": TILE_ADAMANT, "bottom": TILE_ADAMANT, "placeable": false },
	BlockIds.ORE_DRAGON_CRYSTAL: { "name": "龙晶矿石", "top": TILE_DRAGON_CRYSTAL, "side": TILE_DRAGON_CRYSTAL, "bottom": TILE_DRAGON_CRYSTAL, "placeable": false },
	BlockIds.ORE_SHADOW_CRYSTAL: { "name": "暗影水晶", "top": TILE_SHADOW_CRYSTAL, "side": TILE_SHADOW_CRYSTAL, "bottom": TILE_SHADOW_CRYSTAL, "placeable": false },
}


static func is_placeable(id: int) -> bool:
	return DATA.has(id) and DATA[id]["placeable"]
