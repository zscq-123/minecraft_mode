extends Node3D
## M1 世界管理器：装配体素引擎（生成器/网格/存档流）、出生点定位、
## 自动/手动存档、昼夜天气接线，以及 M0/M1 自动化验收与截图辅助。

const SAVE_DIR := "user://world"
const PLAYER_SAVE := "user://player.json"
const SAVE_INTERVAL := 30.0
const WORLD_SEED := 20260826
const ATLAS_TILE_SIZE := 16
const ATLAS_TILES_X := 8
const ATLAS_TILES_Y := 8

@onready var terrain: VoxelTerrain = $VoxelTerrain
@onready var player: CharacterBody3D = $Player
@onready var hud: CanvasLayer = $HUD
@onready var day_night: Node = $DayNight

var _generator: VoxelGeneratorScript
var _biome_map: BiomeMap
var _auto_save_timer := 0.0


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	_setup_terrain()
	_load_player()
	_spawn_player()

	var args := OS.get_cmdline_user_args()
	if args.has("--verify-m0"):
		_run_m0_verify()
	elif args.has("--verify-m0-restart"):
		_run_m0_verify_restart()
	elif args.has("--verify-m1"):
		_run_m1_verify()
	elif args.has("--verify-m2"):
		_run_m2_verify()
	elif args.has("--autoshot"):
		_run_autoshot()
	elif args.has("--autoshot-tour"):
		_run_autoshot_tour()
	elif args.has("--autoshot-ui"):
		_run_autoshot_ui()


func _process(delta: float) -> void:
	_auto_save_timer += delta
	if _auto_save_timer >= SAVE_INTERVAL:
		_auto_save_timer = 0.0
		save_world("自动存档")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_quit_after_save()


func _setup_terrain() -> void:
	# 1) 生成器：生物群系图 + 种子
	_generator = load("res://resources/world/terrain_generator.tres") as VoxelGeneratorScript
	_biome_map = BiomeMap.new(WORLD_SEED)
	_generator.biome_map = _biome_map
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
	library.add_model(VoxelBlockyModelEmpty.new())  # 0 空气

	for block_id in BlockIds.BLOCK_NAMES:
		if block_id == BlockIds.AIR or not BlockData.DATA.has(block_id):
			continue
		var d: Dictionary = BlockData.DATA[block_id]
		var cube := VoxelBlockyModelCube.new()
		cube.atlas_size_in_tiles = Vector2i(ATLAS_TILES_X, ATLAS_TILES_Y)
		cube.set_tile(VoxelBlockyModel.SIDE_POSITIVE_Y, d["top"])
		cube.set_tile(VoxelBlockyModel.SIDE_NEGATIVE_Y, d["bottom"])
		cube.set_tile(VoxelBlockyModel.SIDE_POSITIVE_X, d["side"])
		cube.set_tile(VoxelBlockyModel.SIDE_NEGATIVE_X, d["side"])
		cube.set_tile(VoxelBlockyModel.SIDE_POSITIVE_Z, d["side"])
		cube.set_tile(VoxelBlockyModel.SIDE_NEGATIVE_Z, d["side"])
		library.add_model(cube)

	library.bake()
	terrain.material_override = material
	return library


## 运行时生成 128x128 占位贴图集（8x8 瓦片，16px/片）。
func _make_texture_atlas() -> ImageTexture:
	var atlas_w := ATLAS_TILE_SIZE * ATLAS_TILES_X
	var atlas_h := ATLAS_TILE_SIZE * ATLAS_TILES_Y
	var img := Image.create(atlas_w, atlas_h, false, Image.FORMAT_RGBA8)

	# (tx, ty, 基色, 色差, 暗色, 图案, 点缀色/位置)
	var tiles := [
		[0, 0, Color8(110, 158, 74), 0.14, Color8(90, 128, 58), "speckle", Color8(150, 190, 90)],
		[1, 0, Color8(92, 151, 51), 0.18, Color8(120, 178, 70), "speckle", Color8(140, 200, 90)],
		[2, 0, Color8(138, 90, 43), 0.16, Color8(112, 72, 34), "speckle", Color.BLACK],
		[3, 0, Color8(140, 140, 140), 0.12, Color8(110, 110, 110), "speckle", Color.BLACK],
		[4, 0, Color8(235, 240, 248), 0.06, Color8(200, 210, 225), "speckle", Color.BLACK],
		[5, 0, Color8(228, 200, 140), 0.10, Color8(200, 170, 110), "speckle", Color.BLACK],
		[6, 0, Color8(214, 186, 128), 0.10, Color8(178, 150, 96), "lines_h", Color.BLACK],
		[7, 0, Color8(84, 76, 96), 0.12, Color8(64, 58, 76), "speckle", Color.BLACK],
		[0, 1, Color8(122, 88, 50), 0.12, Color8(92, 64, 36), "stripes_v", Color8(150, 112, 66)],
		[1, 1, Color8(150, 112, 66), 0.10, Color8(120, 88, 52), "rings", Color8(104, 76, 44)],
		[2, 1, Color8(66, 128, 56), 0.20, Color8(46, 96, 40), "checker", Color.BLACK],
		[3, 1, Color8(120, 70, 140), 0.15, Color8(88, 48, 108), "speckle", Color8(190, 130, 220)],
		[4, 1, Color8(126, 126, 126), 0.12, Color8(100, 100, 100), "cobble", Color.BLACK],
		[5, 1, Color8(184, 148, 96), 0.10, Color8(150, 118, 72), "lines_h", Color8(120, 94, 58)],
		[6, 1, Color8(128, 132, 142), 0.08, Color8(104, 108, 118), "rune", Color8(90, 200, 210)],
		[7, 1, Color8(138, 138, 140), 0.10, Color8(108, 108, 112), "ore", Color8(160, 200, 220)],
		[0, 2, Color8(138, 138, 140), 0.10, Color8(108, 108, 112), "ore", Color8(230, 110, 90)],
		[1, 2, Color8(138, 138, 140), 0.10, Color8(108, 108, 112), "ore", Color8(90, 220, 230)],
		[2, 2, Color8(84, 76, 96), 0.10, Color8(64, 58, 76), "ore", Color8(150, 80, 220)],
		[3, 2, Color8(138, 138, 140), 0.10, Color8(108, 108, 112), "ore", Color8(225, 190, 160)],
		[4, 2, Color8(184, 148, 96), 0.10, Color8(150, 118, 72), "lines_h", Color.BLACK],
		[5, 2, Color8(160, 130, 85), 0.10, Color8(130, 104, 66), "checker", Color.BLACK],
	]
	for t in tiles:
		_paint_tile(img, t)

	return ImageTexture.create_from_image(img)


func _paint_tile(img: Image, t: Array) -> void:
	var tx: int = t[0]
	var ty: int = t[1]
	var base: Color = t[2]
	var variance: float = t[3]
	var dark: Color = t[4]
	var pattern: String = t[5]
	var accent: Color = t[6]
	var ox := tx * ATLAS_TILE_SIZE
	var oy := ty * ATLAS_TILE_SIZE

	for y in range(ATLAS_TILE_SIZE):
		for x in range(ATLAS_TILE_SIZE):
			var px := ox + x
			var py := oy + y
			var v := _hash01(px, py, tx * 7 + ty * 13)
			var c := base

			match pattern:
				"stripes_v":
					if x % 4 == 3:
						c = dark
				"lines_h":
					if y % 4 == 3:
						c = dark
				"checker":
					if (x / 4 + y / 4) % 2 == 0:
						c = dark
				"rings":
					var dist := maxi(absi(x - 8), absi(y - 8))
					if dist % 3 == 0:
						c = dark
				"cobble":
					var cx2 := (x / 4 + y / 4) % 2
					if x % 4 == 0 or y % 4 == 0:
						c = dark
					elif cx2 == 0:
						c = base.lightened(0.06)
				"rune":
					if (x == 7 or x == 8) and y >= 4 and y <= 11:
						c = accent
					elif (y == 7 or y == 8) and x >= 4 and x <= 11:
						c = accent
				"ore":
					if (x == 4 and y == 4) or (x == 11 and y == 6) or (x == 6 and y == 11) or (x == 12 and y == 12):
						c = accent
				_:
					if v < 0.22:
						c = dark

			var bright := 0.85 + v * 0.3
			c = Color8(
				int(clampf(c.r8 * bright, 0, 255)),
				int(clampf(c.g8 * bright, 0, 255)),
				int(clampf(c.b8 * bright, 0, 255)),
				255
			)
			img.set_pixel(px, py, c)


func _hash01(px: int, py: int, salt: int) -> float:
	var v: int = px * 374761393 + py * 668265263 + salt * 144269504
	v = (v ^ (v >> 13)) * 1274126177
	v = v ^ (v >> 16)
	return float(v & 255) / 255.0


func save_world(reason: String) -> void:
	_save_player()
	var tracker := terrain.save_modified_blocks()
	if tracker != null:
		var deadline := Time.get_ticks_msec() + 5000
		while not tracker.is_complete():
			await get_tree().process_frame
			if Time.get_ticks_msec() > deadline:
				break
	hud.show_message("已保存：" + reason)


func _load_player() -> void:
	if not FileAccess.file_exists(PLAYER_SAVE):
		return
	var f := FileAccess.open(PLAYER_SAVE, FileAccess.READ)
	if f == null:
		return
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if data is Dictionary:
		player.apply_save(data)


func _save_player() -> void:
	var f := FileAccess.open(PLAYER_SAVE, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(player.get_save_data()))
	f.close()


# ---------------------------------------------------------------------------
# M2 世界交互
# ---------------------------------------------------------------------------

func spawn_item_entity(pos: Vector3, item_id: int, count: int) -> void:
	var scene: PackedScene = load("res://scenes/item_entity.tscn")
	var entity: ItemEntity = scene.instantiate()
	entity.global_position = pos
	entity.setup(item_id, count)
	get_tree().current_scene.add_child(entity)


func spawn_item_entity_at_player(item_id: int, count: int) -> void:
	spawn_item_entity(player.global_position + Vector3(0, 1.0, 0), item_id, count)


func notify_pickup(item_id: int, count: int) -> void:
	hud.show_message("拾取 %s ×%d" % [ItemData.get_name(item_id), count])


func open_crafting() -> void:
	player.open_inventory(true)


func set_mining_progress(progress: float) -> void:
	hud.set_mining_progress(progress)


func _spawn_player() -> void:
	# 已有存档时不重置位置（load_player 已应用）
	if FileAccess.file_exists(PLAYER_SAVE):
		return
	var h: float = _generator.get_height_at(0, 0)
	player.global_position = Vector3(0.5, h + 3.0, 0.5)
	player.get_node("Camera3D").global_rotation = Vector3.ZERO


func _quit_after_save() -> void:
	await save_world("退出")
	get_tree().quit()


## HUD 轮询信息：时间/天气/群系。
func get_hud_info() -> Dictionary:
	if player == null or _generator == null:
		return {}
	var pos := player.global_position
	var biome: int = _generator.get_biome_at(floori(pos.x), floori(pos.z))
	var info: Dictionary = day_night.get_info() if day_night != null else {}
	return {
		"biome": BiomeMap.BIOME_NAMES.get(biome, "未知"),
		"day": info.get("day", 1),
		"hour": info.get("hour", 8),
		"minute": info.get("minute", 0),
		"weather": info.get("weather_text", "晴"),
	}


# ---------------------------------------------------------------------------
# M0 自动化验收（--verify-m0 / --verify-m0-restart）
# ---------------------------------------------------------------------------

const VERIFY_MARKER := "user://m0_verify_marker.json"
const NOT_FOUND_VOXEL := Vector3i(0, -1000000, 0)

func _run_m0_verify() -> void:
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
	print("[M0验证] 第一轮完成：挖=%d → 放=%d，已存档" % [dug, placed])
	get_tree().quit(0)


func _run_m0_verify_restart() -> void:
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


func _find_surface_voxel(from: Vector3) -> Vector3i:
	var tool := terrain.get_voxel_tool()
	var start := Vector3i(floori(from.x), 100, floori(from.z))
	for dy in range(120):
		var pos := start + Vector3i(0, -dy, 0)
		await _wait_for_block(pos)
		if tool.get_voxel(pos) != BlockIds.AIR:
			return pos
	return NOT_FOUND_VOXEL


func _wait_for_block(pos: Vector3i) -> void:
	var block_pos := terrain.voxel_to_data_block(Vector3(pos))
	var deadline := Time.get_ticks_msec() + 30000
	while not terrain.has_data_block(block_pos):
		await get_tree().process_frame
		if Time.get_ticks_msec() > deadline:
			print("[验证] 等待数据块超时：%s" % pos)
			break


# ---------------------------------------------------------------------------
# M1 自动化验收（--verify-m1）：
# 1) 五大群系都存在且实际地形次表层正确
# 2) 三类结构都能找到且实际方块与模板一致
# 3) 四种矿物都能在生成逻辑中产出
# ---------------------------------------------------------------------------

func _run_m1_verify() -> void:
	print("[M1验证] ===== 开始 =====")
	var failures: Array = []

	# 1) 生物群系分布 + 每个群系取一个样本点
	var found_biomes := {}
	var biome_samples := {}
	for gx in range(-1600, 1601, 64):
		for gz in range(-1600, 1601, 64):
			var b: int = _generator.get_biome_at(gx, gz)
			found_biomes[b] = true
			if not biome_samples.has(b):
				biome_samples[b] = Vector2i(gx, gz)
	var missing := []
	for b in [
		BiomeMap.Biome.PLAINS, BiomeMap.Biome.FOREST, BiomeMap.Biome.MOUNTAINS,
		BiomeMap.Biome.DESERT, BiomeMap.Biome.DARK_CAVERNS,
	]:
		if not found_biomes.has(b):
			missing.append(BiomeMap.BIOME_NAMES[b])
	if missing.is_empty():
		print("[M1验证] 群系分布：全部 5 个群系存在 ✓")
	else:
		failures.append("缺少群系: %s" % ", ".join(missing))
		print("[M1验证] 群系分布：FAIL（缺少 %s）" % ", ".join(missing))

	# 2) 实际地形抽查（每个群系传送到样本点，核对次表层方块）
	for b in biome_samples:
		var p: Vector2i = biome_samples[b]
		var h: float = _generator.get_height_at(p.x, p.y)
		var sub_y := int(floor(h)) - 1
		var expected := BiomeMap.get_subsoil_block(b)
		await _teleport_to(p.x, p.y, h)
		await _wait_for_block(Vector3i(p.x, sub_y, p.y))
		var actual := terrain.get_voxel_tool().get_voxel(Vector3i(p.x, sub_y, p.y))
		var biome_ok := actual == expected
		print("[M1验证] 群系 %s @(%d,%d) 次表层 %s（期望 %s）→ %s" % [
			BiomeMap.BIOME_NAMES[b], p.x, p.y,
			BlockIds.BLOCK_NAMES.get(actual, "?"), BlockIds.BLOCK_NAMES.get(expected, "?"),
			"OK" if biome_ok else "FAIL",
		])
		if not biome_ok:
			failures.append("群系 %s 实际地形不符" % BiomeMap.BIOME_NAMES[b])

	# 3) 结构：锚点 + 实际方块比对
	for type in [Structures.Type.VILLAGE, Structures.Type.RUINS, Structures.Type.ALTAR]:
		var entry := await _find_structure(type)
		var name: String = Structures.TYPE_INFO[type]["name"]
		if entry.is_empty():
			failures.append("找不到结构 %s" % name)
			print("[M1验证] 结构 %s：找不到锚点 → FAIL" % name)
			continue
		var anchor: Vector2i = entry["anchor"]
		var floor_y: int = entry["floor_y"]
		var variant: int = entry["variant"]
		var h2: float = _generator.get_height_at(anchor.x, anchor.y)
		await _teleport_to(anchor.x, anchor.y, h2)
		await _wait_for_block(Vector3i(anchor.x, floor_y, anchor.y))
		await _wait_for_block(Vector3i(anchor.x + 4, floor_y + 1, anchor.y + 4))
		var ok := await _check_structure_voxels(type, anchor, floor_y, variant)
		print("[M1验证] 结构 %s @(%d,%d) → %s" % [name, anchor.x, anchor.y, "OK" if ok else "FAIL"])
		if not ok:
			failures.append("结构 %s 方块不一致" % name)

	# 4) 矿物：生成逻辑 + 实际方块
	var ore_list := [
		BlockIds.ORE_MYTHRIL, BlockIds.ORE_ADAMANT,
		BlockIds.ORE_DRAGON_CRYSTAL, BlockIds.ORE_SHADOW_CRYSTAL,
	]
	for ore in ore_list:
		var sample := await _find_ore_in_terrain(ore)
		var ore_name: String = BlockIds.BLOCK_NAMES.get(ore, "?")
		if sample == NOT_FOUND_VOXEL:
			failures.append("找不到矿物 %s" % ore_name)
			print("[M1验证] 矿物 %s：未找到 → FAIL" % ore_name)
			continue
		await _teleport_to(sample.x, sample.z, _generator.get_height_at(sample.x, sample.z))
		await _wait_for_block(sample)
		var actual_ore := terrain.get_voxel_tool().get_voxel(sample)
		var ore_ok: bool = actual_ore == ore
		print("[M1验证] 矿物 %s @%s 实际 %s → %s" % [
			ore_name, sample, BlockIds.BLOCK_NAMES.get(actual_ore, "?"), "OK" if ore_ok else "FAIL",
		])
		if not ore_ok:
			failures.append("矿物 %s 实际方块不符" % ore_name)

	print("[M1验证] ===== 结果：%s =====" % ("PASS" if failures.is_empty() else "FAIL（%d 项）" % failures.size()))
	for f in failures:
		print("  - " + f)
	get_tree().quit(0 if failures.is_empty() else 1)


# ---------------------------------------------------------------------------
# M2 自动化验收（--verify-m2）：背包 / 合成链 / 工具速度 / 存档往返
# ---------------------------------------------------------------------------

func _run_m2_verify() -> void:
	print("[M2验证] ===== 开始 =====")
	var failures: Array = []

	# 1) 背包：堆叠上限、计数、移除、序列化往返
	var inv := Inventory.new()
	var left := inv.add_item(BlockIds.WOOD, 2400)
	if left != 96:
		failures.append("堆叠/容量错误（剩余 %d，期望 96）" % left)
	if inv.count_of(BlockIds.WOOD) != 2304:
		failures.append("背包计数错误")
	if not inv.remove_item(BlockIds.WOOD, 10):
		failures.append("移除失败")
	var inv2 := Inventory.deserialize(inv.serialize())
	if inv2.count_of(BlockIds.WOOD) != 2294:
		failures.append("序列化往返计数错误")
	print("[M2验证] 背包 堆叠/移除/序列化 → %s" % ("OK" if failures.is_empty() else "FAIL"))

	# 2) 合成链：原木 → 木板 → 木棍 → 木镐
	var chain_ok := _verify_craft_chain()
	if not chain_ok:
		failures.append("合成链失败")
	print("[M2验证] 合成链 原木→木板→木棍→木镐 → %s" % ("OK" if chain_ok else "FAIL"))

	# 3) 工具：材质决定挖掘速度，矿石要求对应工具
	var speed_ok := _verify_tool_speeds()
	if not speed_ok:
		failures.append("工具速度校验失败")
	print("[M2验证] 工具 材质速度/硬性要求 → %s" % ("OK" if speed_ok else "FAIL"))

	# 4) 玩家存档往返（含 JSON 序列化）
	var save_ok := _verify_player_save()
	if not save_ok:
		failures.append("玩家存档往返失败")
	print("[M2验证] 玩家存档 往返 → %s" % ("OK" if save_ok else "FAIL"))

	print("[M2验证] ===== 结果：%s =====" % ("PASS" if failures.is_empty() else "FAIL（%d 项）" % failures.size()))
	for f in failures:
		print("  - " + f)
	get_tree().quit(0 if failures.is_empty() else 1)


func _verify_craft_chain() -> bool:
	# 原木 → 木板 ×4
	var grid := CraftingGrid.new(3)
	grid.set_slot(4, BlockIds.WOOD, 1)
	if not grid.can_craft() or grid.result_id != BlockIds.PLANKS or grid.result_count != 4:
		return false
	var out := grid.take_result()
	if out["id"] != BlockIds.PLANKS or out["count"] != 4:
		return false
	# 木板 → 木棍 ×4（竖排两格）
	grid.set_slot(3, BlockIds.PLANKS, 1)
	grid.set_slot(6, BlockIds.PLANKS, 1)
	if not grid.can_craft() or grid.result_id != BlockIds.STICK or grid.result_count != 4:
		return false
	grid.take_result()
	# 木板×3 + 木棍×2 → 木镐
	grid.set_slot(0, BlockIds.PLANKS, 1)
	grid.set_slot(1, BlockIds.PLANKS, 1)
	grid.set_slot(2, BlockIds.PLANKS, 1)
	grid.set_slot(4, BlockIds.STICK, 1)
	grid.set_slot(7, BlockIds.STICK, 1)
	if not grid.can_craft() or grid.result_id != BlockIds.WOOD_PICKAXE:
		return false
	var tool := grid.take_result()
	return tool["id"] == BlockIds.WOOD_PICKAXE and tool["count"] == 1


func _verify_tool_speeds() -> bool:
	var stone_info := BlockData.get_block(BlockIds.STONE)
	var hardness: float = float(stone_info["hardness"])
	var required: String = stone_info["tool"]
	if hardness != 3.0 or required != "pickaxe":
		return false
	# 铁镐挖石头比木镐快，木镐比空手快
	var iron := ItemData.get_tool_info(BlockIds.IRON_PICKAXE)
	var wood := ItemData.get_tool_info(BlockIds.WOOD_PICKAXE)
	if iron.is_empty() or wood.is_empty():
		return false
	var iron_time := hardness / float(iron["mine_speed"])
	var wood_time := hardness / float(wood["mine_speed"])
	var hand_time := hardness * 2.0
	if not (iron_time < wood_time and wood_time < hand_time):
		return false
	# 石头/铁矿石必须用镐才会掉落；木头空手可掉
	var wood_info := BlockData.get_block(BlockIds.WOOD)
	if bool(wood_info["require_tool"]) or wood_info["tool"] != "axe":
		return false
	var ore_info := BlockData.get_block(BlockIds.IRON_ORE)
	if ore_info["tool"] != "pickaxe" or not bool(ore_info["require_tool"]) \
			or int(ore_info["drop"]) != BlockIds.IRON_INGOT:
		return false
	return true


func _verify_player_save() -> bool:
	player.inventory = Inventory.new()
	player.inventory.add_item(BlockIds.STICK, 7)
	player.inventory.add_item(BlockIds.IRON_PICKAXE, 1)
	player.global_position = Vector3(12.5, 30.0, -8.5)
	var data: Dictionary = player.get_save_data()
	var round = JSON.parse_string(JSON.stringify(data))
	if round == null:
		return false
	var inv3 := Inventory.deserialize(round["inventory"])
	if inv3.count_of(BlockIds.STICK) != 7 or inv3.count_of(BlockIds.IRON_PICKAXE) != 1:
		return false
	var p: Array = round["pos"]
	return float(p[0]) == 12.5 and float(p[2]) == -8.5


func _teleport_to(x: int, z: int, height: float) -> void:
	player.global_position = Vector3(float(x) + 0.5, height + 5.0, float(z) + 0.5)
	await get_tree().process_frame
	await get_tree().process_frame


## 找第一个条件成立的结构锚点（网格扫描）。
func _find_structure(type: int) -> Dictionary:
	var info: Dictionary = Structures.TYPE_INFO[type]
	for cz in range(-6, 7):
		for cx in range(-6, 7):
			var anchor := Structures.get_anchor_for(type, cx, cz)
			var biome: int = _generator.get_biome_at(anchor.x, anchor.y)
			if not (info["biomes"] as Array).has(biome):
				continue
			var h: float = _generator.get_height_at(anchor.x, anchor.y)
			if h < float(info["min_height"]) or h > float(info["max_height"]):
				continue
			# 用生成器同款入口取回 floor_y / variant，保证一致
			var entries := Structures.get_anchors_near(
				type, Vector3i(anchor.x - 8, 0, anchor.y - 8), Vector3i(16, 16, 16),
				_biome_map, Callable(_generator, "get_height_at"))
			for e in entries:
				if (e["anchor"] as Vector2i) == anchor:
					return e
	return {}


## 结构关键方块与模板逐点核对（取模板中非空气的采样点）。
func _check_structure_voxels(type: int, anchor: Vector2i, floor_y: int, variant: int) -> bool:
	var tool := terrain.get_voxel_tool()
	var checked := 0
	var matched := 0
	var extent := mini(Structures.TYPE_INFO[type]["extent"], 8)
	for dy in range(Structures.TYPE_INFO[type]["height"]):
		for dz in range(-extent, extent + 1):
			for dx in range(-extent, extent + 1):
				var expected := Structures.get_voxel_at(type, anchor, floor_y, variant,
					anchor.x + dx, floor_y + dy, anchor.y + dz)
				if expected == BlockIds.AIR:
					continue
				checked += 1
				var pos := Vector3i(anchor.x + dx, floor_y + dy, anchor.y + dz)
				await _wait_for_block(pos)
				var actual := tool.get_voxel(pos)
				if actual == expected:
					matched += 1
				if checked >= 24:
					break
			if checked >= 24:
				break
		if checked >= 24:
			break
	if checked == 0:
		return false
	return matched == checked


## 找一块实际生成（含洞穴/结构覆盖）为指定矿物的方块。
func _find_ore_in_terrain(ore: int) -> Vector3i:
	var targets: Array = _ORE_BIOMES[ore]
	# 先粗扫定位目标群系区域
	var center := Vector2i(0, 0)
	var found_biome := false
	for gx in range(-1200, 1201, 128):
		for gz in range(-1200, 1201, 128):
			if targets.has(_generator.get_biome_at(gx, gz)):
				center = Vector2i(gx, gz)
				found_biome = true
				break
		if found_biome:
			break
	if not found_biome:
		return NOT_FOUND_VOXEL
	# 在目标群系区域附近密扫
	for gx in range(center.x - 256, center.x + 257, 8):
		for gz in range(center.y - 256, center.y + 257, 8):
			if not targets.has(_generator.get_biome_at(gx, gz)):
				continue
			var h: float = _generator.get_height_at(gx, gz)
			var surface_y := int(floor(h))
			for wy in range(2, mini(surface_y, 40) + 1, 2):
				var v: int = _generator.get_terrain_block_at(gx, wy, gz)
				if v == ore:
					return Vector3i(gx, wy, gz)
	return NOT_FOUND_VOXEL


const _ORE_BIOMES := {
	BlockIds.ORE_MYTHRIL: [BiomeMap.Biome.PLAINS, BiomeMap.Biome.MOUNTAINS],
	BlockIds.ORE_ADAMANT: [BiomeMap.Biome.MOUNTAINS],
	BlockIds.ORE_DRAGON_CRYSTAL: [BiomeMap.Biome.MOUNTAINS],
	BlockIds.ORE_SHADOW_CRYSTAL: [BiomeMap.Biome.DARK_CAVERNS],
}


# ---------------------------------------------------------------------------
# 截图辅助（--autoshot / --autoshot-tour）
# ---------------------------------------------------------------------------

func _run_autoshot() -> void:
	print("[AUTOSHOT] 等待世界加载（10 秒）…")
	await get_tree().create_timer(10.0).timeout
	_save_screenshot("screenshot_m1_spawn.png")
	get_tree().quit(0)


## 巡游截图：五个群系 + 三类结构各一张。
func _run_autoshot_tour() -> void:
	# 巡游期间禁用玩家物理：避免低帧率下重力把观察者拖入虚空
	player.velocity = Vector3.ZERO
	player.process_mode = Node.PROCESS_MODE_DISABLED
	var biome_samples := {}
	for gx in range(-1600, 1601, 64):
		for gz in range(-1600, 1601, 64):
			var b: int = _generator.get_biome_at(gx, gz)
			if not biome_samples.has(b):
				biome_samples[b] = Vector2i(gx, gz)
	# 山脉挑一个雪线以上（更高）的点，取景更典型
	if biome_samples.has(BiomeMap.Biome.MOUNTAINS):
		var best := biome_samples[BiomeMap.Biome.MOUNTAINS] as Vector2i
		for gx in range(-1600, 1601, 32):
			for gz in range(-1600, 1601, 32):
				if _generator.get_biome_at(gx, gz) != BiomeMap.Biome.MOUNTAINS:
					continue
				if _generator.get_height_at(gx, gz) > 50.0:
					best = Vector2i(gx, gz)
		biome_samples[BiomeMap.Biome.MOUNTAINS] = best

	for b in biome_samples:
		var p: Vector2i = biome_samples[b]
		var h: float = _generator.get_height_at(p.x, p.y)
		await _tour_teleport(p.x, p.y, h)
		await _tour_wait_for_view()
		_save_screenshot("screenshot_m1_biome_%s.png" % BiomeMap.BIOME_NAMES[b])

	for type in [Structures.Type.VILLAGE, Structures.Type.RUINS, Structures.Type.ALTAR]:
		var entry := await _find_structure(type)
		if entry.is_empty():
			continue
		var anchor: Vector2i = entry["anchor"]
		var h: float = _generator.get_height_at(anchor.x, anchor.y)
		await _tour_teleport(anchor.x, anchor.y, h)
		await _tour_wait_for_view()
		_save_screenshot("screenshot_m1_struct_%s.png" % str(type))

	get_tree().quit(0)


## UI 截图：往背包塞演示物品，打开背包+合成界面截图。
func _run_autoshot_ui() -> void:
	player.velocity = Vector3.ZERO
	player.process_mode = Node.PROCESS_MODE_DISABLED
	print("[AUTOSHOT] 等待世界加载（4 秒）…")
	await get_tree().create_timer(4.0).timeout

	var inv: Inventory = player.inventory
	inv.add_item(BlockIds.WOOD, 5)
	inv.add_item(BlockIds.PLANKS, 16)
	inv.add_item(BlockIds.STICK, 8)
	inv.add_item(BlockIds.COBBLE, 16)
	inv.add_item(BlockIds.IRON_INGOT, 8)
	inv.add_item(BlockIds.IRON_PICKAXE, 1)
	inv.add_item(BlockIds.IRON_SWORD, 1)
	inv.add_item(BlockIds.APPLE, 3)
	player.set_hotbar(1)

	player.open_inventory(true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await get_tree().create_timer(1.0).timeout
	_save_screenshot("screenshot_m2_inventory.png")

	player.inventory_ui.close()
	await get_tree().create_timer(0.5).timeout
	_save_screenshot("screenshot_m2_hotbar.png")
	get_tree().quit(0)


## 巡游专用传送：站高一点并俯视，取景更开阔。
func _tour_teleport(x: int, z: int, height: float) -> void:
	player.global_position = Vector3(float(x) + 0.5, height + 10.0, float(z) + 0.5)
	player.rotation = Vector3.ZERO
	var cam: Camera3D = player.get_node("Camera3D")
	cam.rotation = Vector3(-0.35, 0.0, 0.0)
	await get_tree().process_frame
	await get_tree().process_frame


## 等待相机前方可见区域网格生成完毕（最多 15 秒）。
func _tour_wait_for_view() -> void:
	await get_tree().create_timer(0.5).timeout
	var cam: Camera3D = player.get_node("Camera3D")
	var forward := -cam.global_transform.basis.z
	var center := cam.global_position + forward * 24.0
	var area := AABB(center - Vector3(24, 16, 24), Vector3(48, 32, 48))
	var deadline := Time.get_ticks_msec() + 15000
	while not terrain.is_area_meshed(area):
		await get_tree().process_frame
		if Time.get_ticks_msec() > deadline:
			print("[AUTOSHOT] 等待网格超时，直接截图")
			break


func _save_screenshot(file_name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	var path := "user://" + file_name
	img.save_png(path)
	print("[AUTOSHOT] %s → %s" % [file_name, ProjectSettings.globalize_path(path)])
