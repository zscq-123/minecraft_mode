extends CharacterBody3D
## 第一人称控制器：WASD 移动、空格跳跃、Shift 疾跑、鼠标视角、
## 左键挖掘、右键放置（1-8 选快捷栏方块）、F5 手动存档、Esc 释放鼠标。

@export var move_speed := 5.0
@export var sprint_multiplier := 1.8
@export var jump_velocity := 7.5
@export var gravity := 24.0
@export var mouse_sensitivity := 0.0025
@export var reach := 6.0

var selected_block := BlockIds.DIRT

var _pitch := 0.0

@onready var camera: Camera3D = $Camera3D


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		_pitch = clampf(_pitch - event.relative.y * mouse_sensitivity, deg_to_rad(-89.0), deg_to_rad(89.0))
		camera.rotation.x = _pitch
	elif event.is_action_pressed("dig"):
		_edit_voxel(false)
	elif event.is_action_pressed("place"):
		_edit_voxel(true)
	elif event.is_action_pressed("save_world"):
		var world := get_tree().root.find_child("Main", true, false)
		if world != null and world.has_method("save_world"):
			world.save_world("手动存档")
	elif event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1:
				_set_hotbar_block(0)
			KEY_2:
				_set_hotbar_block(1)
			KEY_3:
				_set_hotbar_block(2)
			KEY_4:
				_set_hotbar_block(3)
			KEY_5:
				_set_hotbar_block(4)
			KEY_6:
				_set_hotbar_block(5)
			KEY_7:
				_set_hotbar_block(6)
			KEY_8:
				_set_hotbar_block(7)
			KEY_ESCAPE:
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


func _edit_voxel(placing: bool) -> void:
	var world := get_tree().root.find_child("Main", true, false)
	if world == null:
		return
	var voxel_terrain: VoxelTerrain = world.get("terrain")
	if voxel_terrain == null:
		return

	var tool := voxel_terrain.get_voxel_tool()
	var origin := camera.global_position
	var direction := -camera.global_transform.basis.z
	var hit: VoxelRaycastResult = tool.raycast(origin, direction, reach)
	if hit == null:
		return

	tool.mode = VoxelTool.MODE_SET
	if placing:
		var target := hit.previous_position
		if _voxel_intersects_player(target):
			return
		tool.value = selected_block
		tool.do_point(target)
	else:
		tool.value = BlockIds.AIR
		tool.do_point(hit.position)


func _voxel_intersects_player(voxel_pos: Vector3i) -> bool:
	var voxel_box := AABB(Vector3(voxel_pos), Vector3.ONE)
	var player_box := AABB(global_position - Vector3(0.3, 0.0, 0.3), Vector3(0.6, 1.8, 0.6))
	return voxel_box.intersects(player_box)


func _update_hud_selection() -> void:
	var hud := get_tree().root.find_child("HUD", true, false)
	if hud != null and hud.has_method("set_selected_block"):
		hud.set_selected_block(selected_block)


func _set_hotbar_block(index: int) -> void:
	if index < 0 or index >= BlockIds.HOTBAR.size():
		return
	selected_block = BlockIds.HOTBAR[index]
	_update_hud_selection()
