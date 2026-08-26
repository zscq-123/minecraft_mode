extends VoxelGeneratorScript
## M0 程序化地形生成器（VoxelGeneratorScript）。
## 生成逻辑：2D 高度噪声（FBM）决定地表，3D 噪声在表层下方挖洞穴。
## 方块：草(1) / 土(2) / 石(3)，空气(0)。

const CHANNEL_TYPE := VoxelBuffer.CHANNEL_TYPE

@export var seed: int = 20260826:
	set(value):
		seed = value
		_init_noises()

var _height_noise: FastNoiseLite
var _hill_noise: FastNoiseLite
var _cave_noise: FastNoiseLite
var _initialized := false


func _init() -> void:
	_init_noises()


func _init_noises() -> void:
	if _initialized:
		return
	_height_noise = FastNoiseLite.new()
	_height_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	_height_noise.frequency = 0.008
	_height_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	_height_noise.fractal_octaves = 5
	_height_noise.fractal_gain = 0.5
	_height_noise.fractal_lacunarity = 2.0
	_height_noise.seed = seed

	_hill_noise = FastNoiseLite.new()
	_hill_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_hill_noise.frequency = 0.004
	_hill_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	_hill_noise.fractal_octaves = 3
	_hill_noise.seed = seed + 1000

	_cave_noise = FastNoiseLite.new()
	_cave_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_cave_noise.frequency = 0.055
	_cave_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	_cave_noise.fractal_octaves = 2
	_cave_noise.seed = seed + 2000

	_initialized = true


func _get_used_channels_mask() -> int:
	return 1 << CHANNEL_TYPE


## 供外部（出生点定位等）查询地表高度。
func get_height_at(wx: int, wz: int) -> float:
	_init_noises()
	var h := 24.0
	h += _height_noise.get_noise_2d(float(wx), float(wz)) * 18.0
	h += _hill_noise.get_noise_2d(float(wx), float(wz)) * 6.0
	return h


func _generate_block(out_buffer: VoxelBuffer, origin_in_voxels: Vector3i, lod: int) -> void:
	_init_noises()
	var size := out_buffer.get_size()
	var step := 1 << lod

	for z in range(size.z):
		var wz: int = origin_in_voxels.z + z * step
		for x in range(size.x):
			var wx: int = origin_in_voxels.x + x * step
			var height := get_height_at(wx, wz)
			var surface_y := int(floor(height))

			for y in range(size.y):
				var wy: int = origin_in_voxels.y + y * step
				var id := BlockIds.AIR
				if wy <= surface_y:
					id = BlockIds.STONE
					if wy > surface_y - 4:
						id = BlockIds.DIRT
						if wy == surface_y:
							id = BlockIds.GRASS
					# 洞穴：只在表层下方一定深度内挖，避免把地表掏穿
					if wy > 2 and wy < surface_y - 4:
						if _cave_noise.get_noise_3d(float(wx), float(wy), float(wz)) > 0.52:
							id = BlockIds.AIR
				out_buffer.set_voxel(id, x, y, z, CHANNEL_TYPE)
