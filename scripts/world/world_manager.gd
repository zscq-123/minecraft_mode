extends Node3D
## M0 世界管理器：负责装配体素引擎（生成器/网格/存档流）、
## 出生点定位、自动/手动存档，以及 headless 自动化验收。

const SAVE_DIR := "user://world"
const SAVE_INTERVAL := 30.0
const WORLD_SEED := 20260826
const ATLAS_TILE_SIZE := 16
const ATLAS_TILES_X := 4
const ATLAS_TILES_Y := 1

@onready var terrain: VoxelTerrain = $VoxelTerrain
@onready var player: CharacterBody3D = $Player
@onready var hud: CanvasLayer = $HUD

var _generator: VoxelGeneratorScript
var _auto_save_timer := 0.0


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	_setup_terrain()
	_spawn_player()

	if OS.get_cmdline_user_args().has("--verify-m0"):
		_run_m0_verify()
	elif OS.get_cmdline_user_args().has("--autoshot"):
		_run_autoshot()


func _process(delta: float) -> void:
	_auto_save_timer += delta
	if _auto_save_timer >= SAVE_INTERVAL:
		_auto_save_timer = 0.0
		save_world("自动存档")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_quit_after_save()


func _setup_terrain() -> void:
	# 1) 生成器：资源文件里已挂 terrain_generator.gd 并配置种子
	_generator = load("res://resources/world/terrain_generator.tres") as VoxelGeneratorScript
	terrain.generator = _generator

	# 2) 存档流：user://world（增量 region 文件）
	var stream := VoxelStreamRegionFiles.new()
	stream.directory = SAVE_DIR
	stream.block_size_po2 = 4
	stream.region_size_po2 = 4
	terrain.stream = stream

	# 3) 方块库 + 网格器（运行时生成占位贴图）
	var library := _make_blocky_library()
	var mesher := VoxelMesherBlocky.new()
	mesher.library = library
	terrain.mesher = mesher

	# 4) 渲染距离与碰撞
	terrain.max_view_distance = 64
	terrain.generate_collisions = true
	var viewer: VoxelViewer = player.get_node("Camera3D/VoxelViewer")
	viewer.view_distance = 64


func _make_blocky_library() -> VoxelBlockyLibrary:
	var atlas := _make_texture_atlas()
	var material := StandardMaterial3D.new()
	material.albedo_texture = atlas
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.vertex_color_use_as_albedo = true

	var library := VoxelBlockyLibrary.new()
	# 0 空气
	library.add_model(VoxelBlockyModelEmpty.new())

	# 1 草方块：顶=草顶，底=泥土，侧=草侧
	var grass := VoxelBlockyModelCube.new()
	grass.atlas_size_in_tiles = Vector2i(ATLAS_TILES_X, ATLAS_TILES_Y)
	grass.set_tile(VoxelBlockyModel.SIDE_POSITIVE_Y, Vector2i(1, 0))
	grass.set_tile(VoxelBlockyModel.SIDE_NEGATIVE_Y, Vector2i(2, 0))
	grass.set_tile(VoxelBlockyModel.SIDE_POSITIVE_X, Vector2i(0, 0))
	grass.set_tile(VoxelBlockyModel.SIDE_NEGATIVE_X, Vector2i(0, 0))
	grass.set_tile(VoxelBlockyModel.SIDE_POSITIVE_Z, Vector2i(0, 0))
	grass.set_tile(VoxelBlockyModel.SIDE_NEGATIVE_Z, Vector2i(0, 0))
	library.add_model(grass)

	# 2 泥土
	var dirt := VoxelBlockyModelCube.new()
	dirt.atlas_size_in_tiles = Vector2i(ATLAS_TILES_X, ATLAS_TILES_Y)
	for side in [
		VoxelBlockyModel.SIDE_POSITIVE_Y, VoxelBlockyModel.SIDE_NEGATIVE_Y,
		VoxelBlockyModel.SIDE_POSITIVE_X, VoxelBlockyModel.SIDE_NEGATIVE_X,
		VoxelBlockyModel.SIDE_POSITIVE_Z, VoxelBlockyModel.SIDE_NEGATIVE_Z,
	]:
		dirt.set_tile(side, Vector2i(2, 0))
	library.add_model(dirt)

	# 3 石头
	var stone := VoxelBlockyModelCube.new()
	stone.atlas_size_in_tiles = Vector2i(ATLAS_TILES_X, ATLAS_TILES_Y)
	for side in [
		VoxelBlockyModel.SIDE_POSITIVE_Y, VoxelBlockyModel.SIDE_NEGATIVE_Y,
		VoxelBlockyModel.SIDE_POSITIVE_X, VoxelBlockyModel.SIDE_NEGATIVE_X,
		VoxelBlockyModel.SIDE_POSITIVE_Z, VoxelBlockyModel.SIDE_NEGATIVE_Z,
	]:
		stone.set_tile(side, Vector2i(3, 0))
	library.add_model(stone)

	library.bake()
	terrain.material_override = material
	return library


## 运行时生成 64x16 占位贴图集（4 个 16x16 瓦片：草侧/草顶/泥土/石头）。
func _make_texture_atlas() -> ImageTexture:
	var atlas_w := ATLAS_TILE_SIZE * ATLAS_TILES_X
	var atlas_h := ATLAS_TILE_SIZE * ATLAS_TILES_Y
	var img := Image.create(atlas_w, atlas_h, false, Image.FORMAT_RGBA8)

	_paint_tile(img, 0, 0, Color8(110, 158, 74), 0.14, Color8(90, 128, 58))
	_paint_tile(img, 1, 0, Color8(92, 151, 51), 0.18, Color8(120, 178, 70))
	_paint_tile(img, 2, 0, Color8(138, 90, 43), 0.16, Color8(112, 72, 34))
	_paint_tile(img, 3, 0, Color8(140, 140, 140), 0.12, Color8(110, 110, 110))

	return ImageTexture.create_from_image(img)


func _paint_tile(img: Image, tile_x: int, tile_y: int, base: Color, variance: float, dark: Color) -> void:
	var ox := tile_x * ATLAS_TILE_SIZE
	var oy := tile_y * ATLAS_TILE_SIZE
	for y in range(ATLAS_TILE_SIZE):
		for x in range(ATLAS_TILE_SIZE):
			var px := ox + x
			var py := oy + y
			var v := _hash01(px, py, tile_x * 7 + tile_y * 13)
			var c := base
			if v < 0.22:
				c = dark
			c = Color8(
				int(clamp(c.r8 * (0.85 + v * 0.3), 0, 255)),
				int(clamp(c.g8 * (0.85 + v * 0.3), 0, 255)),
				int(clamp(c.b8 * (0.85 + v * 0.3), 0, 255)),
				255
			)
			img.set_pixel(px, py, c)


func _hash01(px: int, py: int, salt: int) -> float:
	var v: int = px * 374761393 + py * 668265263 + salt * 144269504
	v = (v ^ (v >> 13)) * 1274126177
	v = v ^ (v >> 16)
	return float(v & 255) / 255.0


func _spawn_player() -> void:
	var h: float = _generator.get_height_at(0, 0)
	player.global_position = Vector3(0.5, h + 3.0, 0.5)
	player.get_node("Camera3D").global_rotation = Vector3.ZERO


func save_world(reason: String) -> void:
	var tracker := terrain.save_modified_blocks()
	if tracker != null:
		var deadline := Time.get_ticks_msec() + 5000
		while not tracker.is_complete():
			await get_tree().process_frame
			if Time.get_ticks_msec() > deadline:
				break
	hud.show_message("已保存：" + reason)


func _quit_after_save() -> void:
	await save_world("退出")
	get_tree().quit()


## 开发辅助：运行后等待世界加载，截图存档并退出（用于 M0 视觉验收）。
func _run_autoshot() -> void:
	print("[AUTOSHOT] 等待世界加载（10 秒）…")
	await get_tree().create_timer(10.0).timeout
	var img := get_viewport().get_texture().get_image()
	var path := "user://screenshot_m0.png"
	img.save_png(path)
	print("[AUTOSHOT] 截图已保存：%s" % ProjectSettings.globalize_path(path))
	get_tree().quit(0)


# ---------------------------------------------------------------------------
# M0 自动化验收（--verify-m0）：
#   第一次运行：记录出生点附近一个地面方块 → 挖掉再放回泥土 → 存档退出。
#   第二次运行：校验该位置仍是泥土，且相邻位置与程序化生成一致 → 输出 PASS/FAIL。
# ---------------------------------------------------------------------------

const VERIFY_MARKER := "user://m0_verify_marker.json"
const NOT_FOUND_VOXEL := Vector3i(0, -1000000, 0)

func _run_m0_verify() -> void:
	var args := OS.get_cmdline_user_args()
	var is_second_run := args.has("--verify-m0-restart")
	if is_second_run:
		_verify_restart()
	else:
		_verify_first_run()


func _verify_first_run() -> void:
	print("[M0验证] 第一轮：等待地形加载…")
	var target := await _find_surface_voxel(Vector3(0.5, 0.5, 0.5))
	if target == NOT_FOUND_VOXEL:
		print("[M0验证] FAIL：未找到可编辑的地面方块")
		get_tree().quit(1)
		return

	var control := target + Vector3i(8, 0, 8)
	await _wait_for_block(control)
	print("[M0验证] 目标方块：%s" % target)
	var tool := terrain.get_voxel_tool()
	var original: int = tool.get_voxel(target)
	var control_before: int = tool.get_voxel(control)

	# 挖掉 → 放回泥土（模拟挖掘+放置闭环）
	tool.mode = VoxelTool.MODE_SET
	tool.value = BlockIds.AIR
	tool.do_point(target)
	var dug: int = tool.get_voxel(target)

	tool.value = BlockIds.DIRT
	tool.do_point(target)
	var placed: int = tool.get_voxel(target)

	await save_world("M0验证第一轮")
	var marker := {
		"target": [target.x, target.y, target.z],
		"control": [control.x, control.y, control.z],
		"original": original,
		"control_before": control_before,
		"dug": dug,
		"placed": placed,
	}
	var f := FileAccess.open(VERIFY_MARKER, FileAccess.WRITE)
	f.store_string(JSON.stringify(marker))
	f.close()
	print("[M0验证] 第一轮完成：挖=%d → 放=%d，已存档。重启后请加 --verify-m0 --verify-m0-restart 复核" % [dug, placed])
	get_tree().quit(0)


func _verify_restart() -> void:
	print("[M0验证] 第二轮：等待地形加载…")
	var marker := {}
	if FileAccess.file_exists(VERIFY_MARKER):
		var f := FileAccess.open(VERIFY_MARKER, FileAccess.READ)
		marker = JSON.parse_string(f.get_as_text())
		f.close()
	else:
		print("[M0验证] FAIL：找不到第一轮的标记文件")
		get_tree().quit(1)
		return

	var target := Vector3i(int(marker["target"][0]), int(marker["target"][1]), int(marker["target"][2]))
	var expected_placed: int = int(marker["placed"])
	var control := Vector3i(int(marker["control"][0]), int(marker["control"][1]), int(marker["control"][2]))
	var control_before: int = int(marker["control_before"])
	await _wait_for_block(target)
	await _wait_for_block(control)

	var tool := terrain.get_voxel_tool()
	var now_placed: int = tool.get_voxel(target)
	var now_control: int = tool.get_voxel(control)

	var pass_placed := now_placed == expected_placed and now_placed == BlockIds.DIRT
	var pass_control := now_control == control_before
	var ok := pass_placed and pass_control

	print("[M0验证] 目标方块 now=%d (期望 %d) → %s" % [now_placed, expected_placed, "OK" if pass_placed else "FAIL"])
	print("[M0验证] 对照方块 now=%d (原始 %d) → %s" % [now_control, control_before, "OK" if pass_control else "FAIL"])
	print("[M0验证] 重启一致性：%s" % ("PASS" if ok else "FAIL"))
	get_tree().quit(0 if ok else 1)


## 从起点往下找到第一个实体方块。
func _find_surface_voxel(from: Vector3) -> Vector3i:
	var tool := terrain.get_voxel_tool()
	# 从足够高的位置向下扫描，覆盖噪声地形的最高可能值
	var start := Vector3i(floori(from.x), 64, floori(from.z))
	for dy in range(70):
		var pos := start + Vector3i(0, -dy, 0)
		await _wait_for_block(pos)
		if tool.get_voxel(pos) != BlockIds.AIR:
			return pos
	return NOT_FOUND_VOXEL


func _wait_for_block(pos: Vector3i) -> void:
	var block_pos := terrain.voxel_to_data_block(Vector3(pos))
	var deadline := Time.get_ticks_msec() + 20000
	while not terrain.has_data_block(block_pos):
		await get_tree().process_frame
		if Time.get_ticks_msec() > deadline:
			print("[M0验证] 等待数据块超时：%s" % pos)
			break
