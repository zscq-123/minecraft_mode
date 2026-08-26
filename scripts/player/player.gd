extends CharacterBody3D
## M2 玩家：WASD/跳跃/疾跑/视角，按住左键挖掘（工具定速）、
## 右键放置/使用工作台，1-9 与滚轮选快捷栏，E 背包，Q 丢弃。

@export var move_speed := 5.0
@export var sprint_multiplier := 1.8
@export var jump_velocity := 7.5
@export var gravity := 24.0
@export var mouse_sensitivity := 0.0025
@export var reach := 6.0

var inventory := Inventory.new()
var hotbar_index := 0

var _pitch := 0.0
var _mining_pos := Vector3i(0, -999999, 0)
var _mining_progress := 0.0

@onready var camera: Camera3D = $Camera3D
@onready var world: Node3D = get_parent()
@onready var hotbar_ui: CanvasLayer = get_node("../HotbarUI")
@onready var inventory_ui: CanvasLayer = get_node("../InventoryUI")


func _ready() -> void:
	add_to_group("player")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hotbar_ui.refresh(inventory)
	hotbar_ui.set_selected(hotbar_index)
	hotbar_ui.hotbar_clicked.connect(_on_hotbar_clicked)
	hotbar_ui.wheel_changed.connect(_on_wheel)
	inventory_ui.closed.connect(func():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED)
	inventory.changed.connect(func():
		hotbar_ui.refresh(inventory))


func apply_save(data: Dictionary) -> void:
	if data.has("pos"):
		var p: Array = data["pos"]
		global_position = Vector3(float(p[0]), float(p[1]), float(p[2]))
	if data.has("inventory"):
		inventory = Inventory.deserialize(data["inventory"])
		hotbar_ui.refresh(inventory)


func get_save_data() -> Dictionary:
	return {
		"pos": [global_position.x, global_position.y, global_position.z],
		"inventory": inventory.serialize(),
	}


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		_pitch = clampf(_pitch - event.relative.y * mouse_sensitivity, deg_to_rad(-89.0), deg_to_rad(89.0))
		camera.rotation.x = _pitch
	elif event.is_action_pressed("toggle_inventory"):
		_toggle_inventory(false)
	elif event.is_action_pressed("drop_item") and not inventory_ui.is_open():
		_drop_selected()
	elif event.is_action_pressed("place"):
		_try_interact_or_place()
	elif event is InputEventKey and event.pressed:
		if event.keycode >= KEY_1 and event.keycode <= KEY_9:
			_set_hotbar(event.keycode - KEY_1)
		elif event.keycode == KEY_ESCAPE:
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			else:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		velocity.x = 0.0
		velocity.z = 0.0
		velocity.y = 0.0
		move_and_slide()
		return

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input.x, 0.0, input.y)).normalized()
	var speed := move_speed
	if Input.is_action_pressed("sprint"):
		speed *= sprint_multiplier

	if not is_on_floor():
		velocity.y -= gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	move_and_slide()


func _process(delta: float) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		_reset_mining()
		return
	if Input.is_action_pressed("dig"):
		_try_mine(delta)
	else:
		_reset_mining()


# ---------------------------------------------------------------------------
# 挖掘
# ---------------------------------------------------------------------------

func _try_mine(delta: float) -> void:
	var terrain_node := _get_terrain()
	if terrain_node == null:
		return
	var tool := terrain_node.get_voxel_tool()
	var hit: VoxelRaycastResult = tool.raycast(camera.global_position, -camera.global_transform.basis.z, reach)
	if hit == null:
		_reset_mining()
		return
	var pos := hit.position
	if pos != _mining_pos:
		_mining_pos = pos
		_mining_progress = 0.0
	var block_id := tool.get_voxel(pos)
	if block_id == BlockIds.AIR:
		_reset_mining()
		return
	var mine_time := _mine_time_for(block_id)
	if mine_time <= 0.0:
		return
	_mining_progress += delta / mine_time
	world.call("set_mining_progress", clampf(_mining_progress, 0.0, 1.0))
	if _mining_progress >= 1.0:
		_break_block(pos, block_id)
		_reset_mining()


func _break_block(pos: Vector3i, block_id: int) -> void:
	var terrain_node := _get_terrain()
	if terrain_node == null:
		return
	var tool := terrain_node.get_voxel_tool()
	tool.mode = VoxelTool.MODE_SET
	tool.value = BlockIds.AIR
	tool.do_point(pos)
	var info: Dictionary = BlockData.get_block(block_id)
	var drop: int = int(info.get("drop", -1))
	var required: String = info.get("tool", "")
	var require_tool: bool = bool(info.get("require_tool", false))
	if drop < 0:
		return
	if require_tool and not _has_matching_tool(required):
		return  # 没有对应工具不掉落
	var drop_pos := Vector3(pos) + Vector3(0.5, 0.2, 0.5)
	world.call("spawn_item_entity", drop_pos, drop, 1)


func _mine_time_for(block_id: int) -> float:
	var info: Dictionary = BlockData.get_block(block_id)
	var hardness: float = float(info.get("hardness", 1.0))
	var required: String = info.get("tool", "")
	if required == "":
		return hardness
	var tool := ItemData.get_tool_info(inventory.get_slot(hotbar_index)["id"])
	if tool.is_empty() or tool["tool"] != required:
		return hardness * 2.0  # 空手/错误工具较慢（但仍可挖）
	return hardness / float(tool["mine_speed"])


func _has_matching_tool(required: String) -> bool:
	var tool := ItemData.get_tool_info(inventory.get_slot(hotbar_index)["id"])
	return not tool.is_empty() and tool["tool"] == required


func _reset_mining() -> void:
	_mining_pos = Vector3i(0, -999999, 0)
	_mining_progress = 0.0
	world.call("set_mining_progress", -1.0)


# ---------------------------------------------------------------------------
# 交互与放置
# ---------------------------------------------------------------------------

func _try_interact_or_place() -> void:
	var terrain_node := _get_terrain()
	if terrain_node == null:
		return
	var tool := terrain_node.get_voxel_tool()
	var hit: VoxelRaycastResult = tool.raycast(camera.global_position, -camera.global_transform.basis.z, reach)
	if hit == null:
		return
	# 工作台交互
	if tool.get_voxel(hit.position) == BlockIds.CRAFTING_TABLE:
		world.call("open_crafting")
		return
	# 放置
	var sel := inventory.get_slot(hotbar_index)
	if not ItemData.is_placeable_block(sel["id"]):
		return
	var target := hit.previous_position
	if _voxel_intersects_player(target):
		return
	tool.mode = VoxelTool.MODE_SET
	tool.value = sel["id"]
	tool.do_point(target)
	inventory.remove_item(sel["id"], 1)


func _voxel_intersects_player(voxel_pos: Vector3i) -> bool:
	var voxel_box := AABB(Vector3(voxel_pos), Vector3.ONE)
	var player_box := AABB(global_position - Vector3(0.3, 0.0, 0.3), Vector3(0.6, 1.8, 0.6))
	return voxel_box.intersects(player_box)


func _get_terrain() -> VoxelTerrain:
	if world == null:
		return null
	return world.get("terrain") as VoxelTerrain


# ---------------------------------------------------------------------------
# 快捷栏 / 背包
# ---------------------------------------------------------------------------

func _set_hotbar(index: int) -> void:
	hotbar_index = clampi(index, 0, Inventory.HOTBAR_SIZE - 1)
	hotbar_ui.set_selected(hotbar_index)


func _on_hotbar_clicked(index: int) -> void:
	_set_hotbar(index)


func _on_wheel(direction: int) -> void:
	_set_hotbar(hotbar_index + direction)


func _toggle_inventory(with_large: bool) -> void:
	if inventory_ui.is_open():
		inventory_ui.close()
	else:
		inventory_ui.open(with_large)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _drop_selected() -> void:
	var sel := inventory.get_slot(hotbar_index)
	if sel["count"] <= 0:
		return
	inventory.remove_item(sel["id"], 1)
	var drop_pos := global_position + -camera.global_transform.basis.z * 1.5 + Vector3(0, 0.5, 0)
	world.call("spawn_item_entity", drop_pos, sel["id"], 1)


func open_inventory(with_large: bool) -> void:
	_toggle_inventory(with_large)


func set_hotbar(index: int) -> void:
	_set_hotbar(index)
