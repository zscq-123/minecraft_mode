extends VoxelGeneratorScript
## M1 世界生成器：
## - 五大生物群系（平原/森林/山脉/沙漠/幽暗地窟），各自地形参数与地表方块
## - 洞穴（群系差异化，幽暗地窟有大溶洞）
## - 矿物（秘银/精金/龙晶/暗影水晶，按深度与群系）
## - 植被（树/发光蘑菇）与结构（村庄/废墟/灵脉祭坛）确定性写入

const CHANNEL_TYPE := VoxelBuffer.CHANNEL_TYPE
const LEAF_RADIUS := 2

@export var seed: int = 20260826:
	set(value):
		seed = value
		_init_noises()

var biome_map: BiomeMap

var _height_noise: FastNoiseLite
var _hill_noise: FastNoiseLite
var _cave_noise: FastNoiseLite
var _cavern_noise: FastNoiseLite
var _ore_noise: FastNoiseLite
var _ore_2d_noise: FastNoiseLite
var _initialized := false


func _init() -> void:
	_init_noises()


func _init_noises() -> void:
	if _initialized:
		return
	_height_noise = FastNoiseLite.new()
	_height_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	_height_noise.frequency = 0.01
	_height_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	_height_noise.fractal_octaves = 4
	_height_noise.seed = seed

	_hill_noise = FastNoiseLite.new()
	_hill_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_hill_noise.frequency = 0.004
	_hill_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	_hill_noise.fractal_octaves = 3
	_hill_noise.seed = seed + 1000

	_cave_noise = FastNoiseLite.new()
	_cave_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_cave_noise.frequency = 0.05
	_cave_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	_cave_noise.fractal_octaves = 2
	_cave_noise.seed = seed + 2000

	_cavern_noise = FastNoiseLite.new()
	_cavern_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_cavern_noise.frequency = 0.02
	_cavern_noise.seed = seed + 3000

	_ore_noise = FastNoiseLite.new()
	_ore_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_ore_noise.frequency = 0.09
	_ore_noise.seed = seed + 4000

	_ore_2d_noise = FastNoiseLite.new()
	_ore_2d_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	_ore_2d_noise.frequency = 0.02
	_ore_2d_noise.seed = seed + 5000

	_initialized = true


func _get_used_channels_mask() -> int:
	return 1 << CHANNEL_TYPE


func get_biome_at(wx: int, wz: int) -> int:
	if biome_map == null:
		return BiomeMap.Biome.PLAINS
	return biome_map.get_biome_at(wx, wz)


## 地表高度（结构/出生点/植被共用的事实来源）。
func get_height_at(wx: int, wz: int) -> float:
	_init_noises()
	var biome := get_biome_at(wx, wz)
	var p: Dictionary = BiomeMap.get_terrain_params(biome)
	# 用坐标缩放模拟“群系频率”差异（噪声对象频率固定为 0.01）
	var freq: float = p["frequency"]
	var fx := float(wx) * (freq / 0.01)
	var fz := float(wz) * (freq / 0.01)
	var h: float = p["base"]
	h += _height_noise.get_noise_2d(fx, fz) * float(p["amplitude"])
	h += _hill_noise.get_noise_2d(float(wx), float(wz)) * float(p["hills"])
	return h


## 验收/工具用：查询某世界坐标最终生成的方块（含洞穴/矿物/植被判定，不含结构）。
func get_terrain_block_at(wx: int, wy: int, wz: int) -> int:
	_init_noises()
	var biome := get_biome_at(wx, wz)
	var h := get_height_at(wx, wz)
	return _block_at(wx, wy, wz, biome, h, int(floor(h)))



func _generate_block(out_buffer: VoxelBuffer, origin_in_voxels: Vector3i, lod: int) -> void:
	_init_noises()
	if biome_map == null:
		push_warning("terrain_generator: biome_map 未设置，使用默认平原参数")
	# 快速路径：整块都在天空之上 → 全空气
	if origin_in_voxels.y > 96:
		out_buffer.fill(BlockIds.AIR, CHANNEL_TYPE)
		return
	# 快速路径：整块都在 y<2（无洞穴/矿物）→ 按列填深层方块
	if origin_in_voxels.y + 15 < 2:
		out_buffer.fill(BlockIds.STONE, CHANNEL_TYPE)
		var size2 := out_buffer.get_size()
		for z in range(size2.z):
			var wz: int = origin_in_voxels.z + z
			for x in range(size2.x):
				var wx: int = origin_in_voxels.x + x
				if get_biome_at(wx, wz) == BiomeMap.Biome.DARK_CAVERNS:
					for y in range(size2.y):
						out_buffer.set_voxel(BlockIds.DARKSTONE, x, y, z, CHANNEL_TYPE)
		return
	var size := out_buffer.get_size()
	var step := 1 << lod

	for z in range(size.z):
		var wz: int = origin_in_voxels.z + z * step
		for x in range(size.x):
			var wx: int = origin_in_voxels.x + x * step
			var biome := get_biome_at(wx, wz)
			var height := get_height_at(wx, wz)
			var surface_y := int(floor(height))

			# 本列是否被某棵树/蘑菇影响（树干列或树冠列）
			var tree := _find_tree_near(wx, wz, biome)
			var mushroom := _find_mushroom_near(wx, wz, biome)

			for y in range(size.y):
				var wy: int = origin_in_voxels.y + y * step
				var id := _block_at(wx, wy, wz, biome, height, surface_y)
				out_buffer.set_voxel(id, x, y, z, CHANNEL_TYPE)

				if not tree.is_empty():
					var v := _tree_block_at(wx, wy, wz, surface_y, tree)
					if v != BlockIds.AIR:
						out_buffer.set_voxel(v, x, y, z, CHANNEL_TYPE)
				elif not mushroom.is_empty() and wy == surface_y + 1:
					out_buffer.set_voxel(BlockIds.MUSHROOM, x, y, z, CHANNEL_TYPE)

	# 结构：最后写入，覆盖植被与地形
	_stamp_structures(out_buffer, origin_in_voxels)


## 单方块主体（地表/次表层/深层/洞穴/矿物）。
func _block_at(wx: int, wy: int, wz: int, biome: int, height: float, surface_y: int) -> int:
	if wy > surface_y:
		return BlockIds.AIR

	var id: int
	if wy == surface_y:
		id = BiomeMap.get_surface_block(biome, height)
	elif wy > surface_y - BiomeMap.get_subsoil_depth(biome):
		id = BiomeMap.get_subsoil_block(biome)
	else:
		id = BiomeMap.get_deep_block(biome)

	# 洞穴
	if _is_cave(wx, wy, wz, biome, surface_y):
		return BlockIds.AIR

	# 矿物（只在致密岩层中）
	if wy < surface_y:
		var ore := _get_ore_at(wx, wy, wz, biome)
		if ore != BlockIds.AIR:
			return ore
	return id

func _is_cave(wx: int, wy: int, wz: int, biome: int, surface_y: int) -> bool:
	if wy <= 1 or wy > surface_y - 3:
		return false
	var strength: float = BiomeMap.get_cave_strength(biome)
	var threshold := 0.55 - strength * 0.22
	if _cave_noise.get_noise_3d(float(wx), float(wy), float(wz)) > threshold:
		return true
	if strength >= 0.7:
		return _cavern_noise.get_noise_3d(float(wx), float(wy), float(wz)) > 0.32
	return false


func _get_ore_at(wx: int, wy: int, wz: int, biome: int) -> int:
	if wy < 2 or wy > 40:
		return BlockIds.AIR
	var n := _ore_noise.get_noise_3d(float(wx), float(wy), float(wz))
	var n2 := _ore_2d_noise.get_noise_2d(float(wx), float(wz))

	if biome == BiomeMap.Biome.MOUNTAINS:
		if wy <= 14 and n > 0.62:
			return BlockIds.ORE_DRAGON_CRYSTAL
		if wy >= 2 and wy <= 24 and n > 0.55:
			return BlockIds.ORE_ADAMANT
	if biome == BiomeMap.Biome.PLAINS or biome == BiomeMap.Biome.MOUNTAINS:
		if wy >= 6 and wy <= 34 and n > 0.60:
			return BlockIds.ORE_MYTHRIL
	if biome == BiomeMap.Biome.DARK_CAVERNS:
		if wy >= 2 and wy <= 22 and n > 0.62:
			return BlockIds.ORE_SHADOW_CRYSTAL
	# 铁矿石：任何群系常见矿脉（最后兜底）
	if wy >= 4 and wy <= 36 and n > 0.52:
		return BlockIds.IRON_ORE
	return BlockIds.AIR


## 找一棵影响本列的树（树干列或树叶覆盖列）。
func _find_tree_near(wx: int, wz: int, biome: int) -> Dictionary:
	var veg: Dictionary = BiomeMap.get_vegetation(biome)
	var cell: int = veg["cell"]
	if cell <= 0 or veg["kind"] != "tree":
		return {}
	var ccx := floori(float(wx) / cell)
	var ccz := floori(float(wz) / cell)
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var info := _veg_at_cell(ccx + dx, ccz + dz, veg, biome)
			if info.is_empty():
				continue
			var tx: int = info["x"]
			var tz: int = info["z"]
			if absi(wx - tx) > LEAF_RADIUS or absi(wz - tz) > LEAF_RADIUS:
				continue
			# 返回最近匹配（同一列最多一棵树）
			return info
	return {}


func _find_mushroom_near(wx: int, wz: int, biome: int) -> Dictionary:
	var veg: Dictionary = BiomeMap.get_vegetation(biome)
	var cell: int = veg["cell"]
	if cell <= 0 or veg["kind"] != "mushroom":
		return {}
	var ccx := floori(float(wx) / cell)
	var ccz := floori(float(wz) / cell)
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var info := _veg_at_cell(ccx + dx, ccz + dz, veg, biome)
			if not info.is_empty() and wx == int(info["x"]) and wz == int(info["z"]):
				return info
	return {}


func _veg_at_cell(cx: int, cz: int, veg: Dictionary, biome: int) -> Dictionary:
	var cell: int = veg["cell"]
	var h1 := _hash(cx, cz, 91)
	var h2 := _hash(cx + 5, cz - 3, 92)
	var chance := float(h1 & 1023) / 1024.0
	if chance > float(veg["chance"]):
		return {}
	var min_h: int = veg["min_h"]
	var max_h: int = veg["max_h"]
	var height := min_h + (h2 % (max_h - min_h + 1))
	var ox := cx * cell + (h1 % cell)
	var oz := cz * cell + ((h2 >> 3) % cell)
	return { "x": ox, "z": oz, "height": height, "kind": veg["kind"] }


## 树/蘑菇的方块写入：树干列或树冠列都从这里判定。
func _tree_block_at(wx: int, wy: int, wz: int, surface_y: int, tree: Dictionary) -> int:
	var tx: int = tree["x"]
	var tz: int = tree["z"]
	var height: int = tree["height"]
	var dx := absi(wx - tx)
	var dz := absi(wz - tz)
	var trunk_top := surface_y + height

	# 树干
	if dx == 0 and dz == 0:
		if wy > surface_y and wy <= trunk_top:
			return BlockIds.WOOD

	# 树冠：两层，顶层收缩
	if dx > LEAF_RADIUS or dz > LEAF_RADIUS:
		return BlockIds.AIR
	var dy := wy - trunk_top
	if dy == 1:
		return BlockIds.LEAVES
	if dy == 2:
		return BlockIds.LEAVES if dx <= 1 and dz <= 1 else BlockIds.AIR
	return BlockIds.AIR


func _stamp_structures(out_buffer: VoxelBuffer, origin: Vector3i) -> void:
	if biome_map == null:
		return
	for type in [Structures.Type.VILLAGE, Structures.Type.RUINS, Structures.Type.ALTAR]:
		var anchors := Structures.get_anchors_near(type, origin, Vector3i(16, 16, 16), biome_map, get_height_at)
		for entry in anchors:
			_stamp_structure(out_buffer, origin, type, entry)


func _stamp_structure(out_buffer: VoxelBuffer, origin: Vector3i, type: int, entry: Dictionary) -> void:
	var anchor: Vector2i = entry["anchor"]
	var floor_y: int = entry["floor_y"]
	var variant: int = entry["variant"]
	var extent: int = Structures.TYPE_INFO[type]["extent"]
	var max_dy: int = Structures.TYPE_INFO[type]["height"] - 1

	var bx0 := maxi(anchor.x - extent, origin.x)
	var bx1 := mini(anchor.x + extent, origin.x + 15)
	var bz0 := maxi(anchor.y - extent, origin.z)
	var bz1 := mini(anchor.y + extent, origin.z + 15)
	var by0 := maxi(floor_y, origin.y)
	var by1 := mini(floor_y + max_dy, origin.y + 15)

	for y in range(by0, by1 + 1):
		for z in range(bz0, bz1 + 1):
			for x in range(bx0, bx1 + 1):
				var v := Structures.get_voxel_at(type, anchor, floor_y, variant, x, y, z)
				if v != BlockIds.AIR:
					out_buffer.set_voxel(v, x - origin.x, y - origin.y, z - origin.z, CHANNEL_TYPE)


static func _hash(a: int, b: int, c: int) -> int:
	var h: int = a * 374761393 + b * 668265263 + c * 1442695040
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return h & 0x7FFFFFFF
