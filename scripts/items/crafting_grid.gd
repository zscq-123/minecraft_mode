class_name CraftingGrid
extends RefCounted
## 合成网格（2x2 背包合成 / 3x3 工作台合成）+ 结果槽。

signal changed

var grid_size := 3
var slots: Array = []
var result_id := BlockIds.AIR
var result_count := 0


func _init(size: int = 3) -> void:
	grid_size = size
	for i in range(size * size):
		slots.append({ "id": BlockIds.AIR, "count": 0 })


func get_slot(i: int) -> Dictionary:
	if i < 0 or i >= slots.size():
		return { "id": BlockIds.AIR, "count": 0 }
	var s: Dictionary = slots[i]
	return { "id": int(s.get("id", BlockIds.AIR)), "count": int(s.get("count", 0)) }


func set_slot(i: int, item_id: int, count: int) -> void:
	if i < 0 or i >= slots.size():
		return
	slots[i] = { "id": item_id, "count": count }
	_update_result()
	changed.emit()


func can_craft() -> bool:
	return result_id != BlockIds.AIR


## 取出结果：清空材料格并重置结果。
func take_result() -> Dictionary:
	if not can_craft():
		return { "id": BlockIds.AIR, "count": 0 }
	var recipe := Recipes.match(slots, grid_size)
	if not recipe.is_empty():
		Recipes.consume(slots, grid_size, recipe)
		var out := { "id": result_id, "count": result_count }
		result_id = BlockIds.AIR
		result_count = 0
		_update_result()
		changed.emit()
		return out
	return { "id": BlockIds.AIR, "count": 0 }


func _update_result() -> void:
	var recipe := Recipes.match(slots, grid_size)
	if recipe.is_empty():
		result_id = BlockIds.AIR
		result_count = 0
	else:
		result_id = int(recipe["result_id"])
		result_count = int(recipe["result_count"])
