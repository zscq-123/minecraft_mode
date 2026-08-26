extends VoxelTerrain
## 自定义体素地形：编辑后自动节流存档（防抖 2 秒）。

const SAVE_THROTTLE := 2.0

var _save_cooldown := 0.0


func _ready() -> void:
	area_edit_notification_enabled = true


func _process(delta: float) -> void:
	if _save_cooldown > 0.0:
		_save_cooldown -= delta
		if _save_cooldown <= 0.0:
			save_modified_blocks()


func _on_area_edited(_area_origin: Vector3i, _area_size: Vector3i) -> void:
	_save_cooldown = SAVE_THROTTLE
