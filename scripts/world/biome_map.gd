class_name BiomeMap
## 生物群系分布（M1 五大区域）：
## 温度 + 湿度噪声决定 平原/森林/山脉/沙漠，独立噪声标出 幽暗地窟。
## 所有噪声对象只读，可安全用于生成线程。

enum Biome {
	PLAINS,
	FOREST,
	MOUNTAINS,
	DESERT,
	DARK_CAVERNS,
}

const BIOME_NAMES := {
	Biome.PLAINS: "晨曦平原",
	Biome.FOREST: "迷雾森林",
	Biome.MOUNTAINS: "霜脊山脉",
	Biome.DESERT: "烈日沙漠",
	Biome.DARK_CAVERNS: "幽暗地窟",
}

const BIOME_COLORS := {
	Biome.PLAINS: Color8(120, 180, 100),
	Biome.FOREST: Color8(60, 130, 80),
	Biome.MOUNTAINS: Color8(200, 210, 220),
	Biome.DESERT: Color8(230, 190, 110),
	Biome.DARK_CAVERNS: Color8(70, 60, 90),
}

var _temperature: FastNoiseLite
var _humidity: FastNoiseLite
var _darkness: FastNoiseLite


func _init(seed_value: int) -> void:
	_temperature = FastNoiseLite.new()
	_temperature.noise_type = FastNoiseLite.TYPE_PERLIN
	_temperature.frequency = 0.0009
	_temperature.fractal_type = FastNoiseLite.FRACTAL_FBM
	_temperature.fractal_octaves = 3
	_temperature.seed = seed_value + 3000

	_humidity = FastNoiseLite.new()
	_humidity.noise_type = FastNoiseLite.TYPE_PERLIN
	_humidity.frequency = 0.0011
	_humidity.fractal_type = FastNoiseLite.FRACTAL_FBM
	_humidity.fractal_octaves = 3
	_humidity.seed = seed_value + 4000

	_darkness = FastNoiseLite.new()
	_darkness.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_darkness.frequency = 0.00055
	_darkness.fractal_type = FastNoiseLite.FRACTAL_FBM
	_darkness.fractal_octaves = 2
	_darkness.seed = seed_value + 5000


func get_biome_at(x: int, z: int) -> int:
	var dark := _darkness.get_noise_2d(float(x), float(z))
	if dark > 0.55:
		return Biome.DARK_CAVERNS

	var temp := _temperature.get_noise_2d(float(x), float(z))
	var hum := _humidity.get_noise_2d(float(x), float(z))
	if temp < -0.42:
		return Biome.MOUNTAINS
	if temp > 0.45:
		return Biome.DESERT
	if hum > 0.28:
		return Biome.FOREST
	return Biome.PLAINS


## 各群系地表方块（wy == 地表高度的那一格）。
static func get_surface_block(biome: int, height: float) -> int:
	match biome:
		Biome.MOUNTAINS:
			return BlockIds.SNOW if height > 36.0 else BlockIds.STONE
		Biome.DESERT:
			return BlockIds.SAND
		Biome.DARK_CAVERNS:
			return BlockIds.DARKSTONE
		Biome.FOREST:
			return BlockIds.GRASS
		_:
			return BlockIds.GRASS


## 各群系表层下方几格（次表层）。
static func get_subsoil_block(biome: int) -> int:
	match biome:
		Biome.MOUNTAINS:
			return BlockIds.STONE
		Biome.DESERT:
			return BlockIds.SANDSTONE
		Biome.DARK_CAVERNS:
			return BlockIds.DARKSTONE
		_:
			return BlockIds.DIRT


## 次表层厚度（格）。
static func get_subsoil_depth(biome: int) -> int:
	match biome:
		Biome.DESERT:
			return 4
		Biome.MOUNTAINS:
			return 2
		Biome.DARK_CAVERNS:
			return 3
		_:
			return 3


## 深层主体方块。
static func get_deep_block(biome: int) -> int:
	match biome:
		Biome.DARK_CAVERNS:
			return BlockIds.DARKSTONE
		_:
			return BlockIds.STONE


## 地形参数：基准高度、起伏幅度、噪声频率、丘陵幅度。
static func get_terrain_params(biome: int) -> Dictionary:
	match biome:
		Biome.FOREST:
			return { "base": 28.0, "amplitude": 12.0, "frequency": 0.010, "hills": 5.0 }
		Biome.MOUNTAINS:
			return { "base": 34.0, "amplitude": 26.0, "frequency": 0.014, "hills": 10.0 }
		Biome.DESERT:
			return { "base": 22.0, "amplitude": 6.0, "frequency": 0.006, "hills": 7.0 }
		Biome.DARK_CAVERNS:
			return { "base": 18.0, "amplitude": 8.0, "frequency": 0.009, "hills": 4.0 }
		_:
			return { "base": 24.0, "amplitude": 8.0, "frequency": 0.008, "hills": 4.0 }


## 洞穴强度（0..1，越大洞越多/越大）。
static func get_cave_strength(biome: int) -> float:
	match biome:
		Biome.DESERT:
			return 0.15
		Biome.FOREST:
			return 0.45
		Biome.MOUNTAINS:
			return 0.6
		Biome.DARK_CAVERNS:
			return 1.0
		_:
			return 0.5


## 树/蘑菇密度（每格单元的出现概率）。
static func get_vegetation(biome: int) -> Dictionary:
	match biome:
		Biome.FOREST:
			return { "cell": 4, "chance": 0.55, "min_h": 5, "max_h": 8, "kind": "tree" }
		Biome.PLAINS:
			return { "cell": 8, "chance": 0.22, "min_h": 4, "max_h": 6, "kind": "tree" }
		Biome.DARK_CAVERNS:
			return { "cell": 5, "chance": 0.3, "min_h": 2, "max_h": 3, "kind": "mushroom" }
		_:
			return { "cell": 0, "chance": 0.0, "min_h": 0, "max_h": 0, "kind": "none" }
