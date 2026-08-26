class_name Structures
## 结构生成（M1）：村庄 / 废墟 / 灵脉祭坛。
##
## 设计要点：
## - 锚点由网格单元 + 确定性哈希得出，同一种子永远一致；
## - 模板以“层字符串”表示（见 docs/结构模板说明.md）；
## - get_voxel_at() 是唯一的事实来源：生成器逐格写入、验收脚本逐格核对，
##   两者永远一致。

enum Type {
	VILLAGE,
	RUINS,
	ALTAR,
}

const TYPE_INFO := {
	Type.VILLAGE: {
		"name": "村庄",
		"spacing": 180,
		"offset": 60,
		"biomes": [BiomeMap.Biome.PLAINS],
		"min_height": 18.0,
		"max_height": 36.0,
		"extent": 12,
		"height": 7,
	},
	Type.RUINS: {
		"name": "废墟",
		"spacing": 130,
		"offset": 45,
		"biomes": [BiomeMap.Biome.DESERT, BiomeMap.Biome.MOUNTAINS],
		"min_height": 14.0,
		"max_height": 42.0,
		"extent": 7,
		"height": 5,
	},
	Type.ALTAR: {
		"name": "灵脉祭坛",
		"spacing": 210,
		"offset": 75,
		"biomes": [BiomeMap.Biome.FOREST, BiomeMap.Biome.PLAINS, BiomeMap.Biome.DARK_CAVERNS],
		"min_height": 16.0,
		"max_height": 40.0,
		"extent": 4,
		"height": 4,
	},
}

# ---- 模板字符表 ----
const CHAR_MAP := {
	"W": BlockIds.PLANKS,
	"X": BlockIds.WOOD,
	"C": BlockIds.COBBLE,
	"S": BlockIds.STONE,
	"R": BlockIds.RUNESTONE,
	"G": BlockIds.ORE_DRAGON_CRYSTAL,
	"P": BlockIds.SANDSTONE,
	"D": BlockIds.AIR,  # 门/入口
	".": BlockIds.AIR,
}

## 小屋：6 层（从底到顶），每层 5x5 字符串（行=z，字符=x）。
const HOUSE_LAYERS := [
	[
		"WWWWW",
		"W...W",
		"W...W",
		"W...W",
		"WWWWW",
	],
	[
		"WXXXW",
		"X...X",
		"X.D.X",
		"X...X",
		"WXXXW",
	],
	[
		"WXXXW",
		"X...X",
		"X...X",
		"X...X",
		"WXXXW",
	],
	[
		"WXXXW",
		"X...X",
		"X...X",
		"X...X",
		"WXXXW",
	],
	[
		".XXX.",
		"XXXXX",
		"XXXXX",
		"XXXXX",
		".XXX.",
	],
	[
		"..X..",
		".XXX.",
		"XXXXX",
		".XXX.",
		"..X..",
	],
]

## 井：3 层，3x3。
const WELL_LAYERS := [
	[
		"CCC",
		"C.C",
		"CCC",
	],
	[
		"C.C",
		"C.C",
		"C.C",
	],
	[
		"C.C",
		"C.C",
		"C.C",
	],
]

## 废墟 A（环形残墙）。
const RUINS_A_LAYERS := [
	[
		"..CCC..",
		".C...C.",
		"C..C..C",
		"C..C..C",
		"C..C..C",
		".C...C.",
		"..CCC..",
	],
	[
		"...C...",
		"......C",
		"..C....",
		"......C",
		"C......",
		".......",
		"...C...",
	],
	[
		".......",
		".....C.",
		".......",
		"...C...",
		".......",
		".......",
		".......",
	],
]

## 废墟 B（残墙 + 石柱）。
const RUINS_B_LAYERS := [
	[
		".........",
		".C.C.C.C.",
		".........",
		"..C...C..",
		".........",
		".C.C.C.C.",
		".........",
	],
	[
		"......C..",
		".........",
		"..C......",
		".......C.",
		"C........",
		".........",
		".....C...",
	],
	[
		".........",
		".........",
		".........",
		".......C.",
		".........",
		".........",
		"....C....",
	],
]

## 灵脉祭坛：4 层（平台、符文环、立柱、晶核）。
const ALTAR_LAYERS := [
	[
		"SSSSS",
		"SSSSS",
		"SSSSS",
		"SSSSS",
		"SSSSS",
	],
	[
		".RRR.",
		"R...R",
		"R.G.R",
		"R...R",
		".RRR.",
	],
	[
		".RRR.",
		"R...R",
		"R.G.R",
		"R...R",
		".RRR.",
	],
	[
		".....",
		".....",
		"..G..",
		".....",
		".....",
	],
]

## 村庄房屋摆放偏移（相对锚点）。
const VILLAGE_HOUSES := [
	Vector2i(-9, -9),
	Vector2i(4, -9),
	Vector2i(-9, 4),
	Vector2i(4, 4),
]


## 返回类型在给定方块范围内、且条件（群系 + 地形高度）成立的结构锚点。
## height_func(x, z) -> float 由调用方提供（生成器或验收脚本）。
static func get_anchors_near(type: int, block_origin: Vector3i, block_size: Vector3i,
		biome_map: BiomeMap, height_func: Callable) -> Array:
	var info: Dictionary = TYPE_INFO[type]
	var spacing: int = info["spacing"]
	var extent: int = info["extent"]
	var min_height: float = info["min_height"]
	var max_height: float = info["max_height"]
	var allowed_biomes: Array = info["biomes"]

	var result: Array = []
	var min_cx := int(floor(float(block_origin.x - extent) / spacing))
	var max_cx := int(floor(float(block_origin.x + block_size.x + extent) / spacing))
	var min_cz := int(floor(float(block_origin.z - extent) / spacing))
	var max_cz := int(floor(float(block_origin.z + block_size.z + extent) / spacing))

	for cz in range(min_cz, max_cz + 1):
		for cx in range(min_cx, max_cx + 1):
			var anchor := get_anchor_for(type, cx, cz)
			# 粗筛：锚点模板是否与方块 xz 范围相交
			if anchor.x + extent < block_origin.x or anchor.x - extent > block_origin.x + block_size.x:
				continue
			if anchor.y + extent < block_origin.z or anchor.y - extent > block_origin.z + block_size.z:
				continue
			var biome: int = biome_map.get_biome_at(anchor.x, anchor.y)
			if not allowed_biomes.has(biome):
				continue
			var h: float = height_func.call(anchor.x, anchor.y)
			if h < min_height or h > max_height:
				continue
			result.append({
				"anchor": anchor,
				"floor_y": int(floor(h)),
				"variant": _variant_hash(type, cx, cz),
			})
	return result


## 由网格单元计算锚点（确定性）。
static func get_anchor_for(type: int, cell_x: int, cell_z: int) -> Vector2i:
	var info: Dictionary = TYPE_INFO[type]
	var spacing: int = info["spacing"]
	var offset: int = info["offset"]
	var h1 := _hash(cell_x, cell_z, type)
	var h2 := _hash(cell_x + 777, cell_z - 333, type + 13)
	var ox := (h1 % (offset * 2 + 1)) - offset
	var oz := (h2 % (offset * 2 + 1)) - offset
	return Vector2i(cell_x * spacing + ox, cell_z * spacing + oz)


## 单格查询：结构在 (wx, y, wz) 处是什么方块；不在结构内返回空气。
## floor_y 是模板第 0 层所在高度（由调用方传入地表整数值）。
static func get_voxel_at(type: int, anchor: Vector2i, floor_y: int, variant: int,
		wx: int, y: int, wz: int) -> int:
	var dx := wx - anchor.x
	var dz := wz - anchor.y
	var dy := y - floor_y
	if dy < 0 or dy >= TYPE_INFO[type]["height"]:
		return BlockIds.AIR

	match type:
		Type.VILLAGE:
			# 中心广场
			if dx == 0 and dz == 0 and dy == 0:
				return BlockIds.COBBLE
			# 井
			if absi(dx) <= 1 and absi(dz) <= 1 and dy < WELL_LAYERS.size():
				if _is_hole(dx, dz):
					return BlockIds.AIR
				return _layer_char(WELL_LAYERS, dy, dx + 1, dz + 1)
			# 四栋小屋
			for house in VILLAGE_HOUSES:
				var hx: int = (house as Vector2i).x
				var hz: int = (house as Vector2i).y
				if dx >= hx and dx < hx + 5 and dz >= hz and dz < hz + 5 and dy < HOUSE_LAYERS.size():
					return _layer_char(HOUSE_LAYERS, dy, dx - hx, dz - hz)
			return BlockIds.AIR
		Type.RUINS:
			var layers: Array = RUINS_A_LAYERS if variant % 2 == 0 else RUINS_B_LAYERS
			if dy >= layers.size():
				return BlockIds.AIR
			var w: int = (layers[dy] as Array)[0].length()
			var ox := dx + (w >> 1)
			var oz := dz + (w >> 1)
			if ox < 0 or ox >= w or oz < 0 or oz >= w:
				return BlockIds.AIR
			return _layer_char(layers, dy, ox, oz)
		Type.ALTAR:
			if dy >= ALTAR_LAYERS.size():
				return BlockIds.AIR
			var w := 5
			var ox := dx + (w >> 1)
			var oz := dz + (w >> 1)
			if ox < 0 or ox >= w or oz < 0 or oz >= w:
				return BlockIds.AIR
			return _layer_char(ALTAR_LAYERS, dy, ox, oz)
	return BlockIds.AIR


static func _layer_char(layers: Array, dy: int, lx: int, lz: int) -> int:
	if dy < 0 or dy >= layers.size():
		return BlockIds.AIR
	var row: Array = layers[dy] as Array
	if lz < 0 or lz >= row.size():
		return BlockIds.AIR
	var layer: String = row[lz]
	if lx < 0 or lx >= layer.length():
		return BlockIds.AIR
	var ch := layer[lx]
	if not CHAR_MAP.has(ch):
		return BlockIds.AIR
	return CHAR_MAP[ch]


## 井中心是洞。
static func _is_hole(dx: int, dz: int) -> bool:
	return dx == 0 and dz == 0


static func _variant_hash(type: int, cell_x: int, cell_z: int) -> int:
	return _hash(cell_x * 31 + type, cell_z * 17, type + 7)


static func _hash(a: int, b: int, c: int) -> int:
	var h: int = a * 374761393 + b * 668265263 + c * 1442695040
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return h & 0x7FFFFFFF
