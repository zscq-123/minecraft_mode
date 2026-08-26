class_name Inventory
extends RefCounted
## M2 背包：36 格（0-8 快捷栏，9-35 主背包）。
## 每格 {"id": int, "count": int}，count==0 视为空。

signal changed

const HOTBAR_SIZE := 9
const MAIN_SIZE := 27
const TOTAL_SIZE := HOTBAR_SIZE + MAIN_SIZE

var slots: Array = []


func _init(size: int = TOTAL_SIZE) -> void:
	for i in range(size):
		slots.append({ "id": BlockIds.AIR, "count": 0 })


func size() -> int:
	return slots.size()


func is_hotbar_slot(i: int) -> bool:
	return i >= 0 and i < HOTBAR_SIZE


func get_slot(i: int) -> Dictionary:
	if i < 0 or i >= slots.size():
		return { "id": BlockIds.AIR, "count": 0 }
	var s: Dictionary = slots[i]
	return { "id": int(s.get("id", BlockIds.AIR)), "count": int(s.get("count", 0)) }


func set_slot(i: int, item_id: int, count: int) -> void:
	if i < 0 or i >= slots.size():
		return
	if count <= 0:
		slots[i] = { "id": BlockIds.AIR, "count": 0 }
	else:
		slots[i] = { "id": item_id, "count": count }
	changed.emit()


func is_empty_slot(i: int) -> bool:
	return get_slot(i)["count"] <= 0


## 添加物品，返回放不下的数量（0 表示全部放入）。
func add_item(item_id: int, count: int) -> int:
	if count <= 0:
		return 0
	var remaining := count
	var max_stack := ItemData.get_max_stack(item_id)
	# 先堆到已有格子
	for i in range(slots.size()):
		var s := get_slot(i)
		if s["id"] == item_id and s["count"] < max_stack:
			var can_add := mini(remaining, max_stack - s["count"])
			set_slot(i, item_id, s["count"] + can_add)
			remaining -= can_add
			if remaining <= 0:
				return 0
	# 再放空格子
	for i in range(slots.size()):
		if is_empty_slot(i):
			var can_add := mini(remaining, max_stack)
			set_slot(i, item_id, can_add)
			remaining -= can_add
			if remaining <= 0:
				return 0
	return remaining


## 移除物品，返回是否足够。
func remove_item(item_id: int, count: int) -> bool:
	if count_of(item_id) < count:
		return false
	var remaining := count
	for i in range(slots.size()):
		var s := get_slot(i)
		if s["id"] == item_id:
			var take := mini(remaining, s["count"])
			set_slot(i, item_id, s["count"] - take)
			remaining -= take
			if remaining <= 0:
				return true
	return remaining <= 0


func count_of(item_id: int) -> int:
	var total := 0
	for i in range(slots.size()):
		var s := get_slot(i)
		if s["id"] == item_id:
			total += s["count"]
	return total


func swap(a: int, b: int) -> void:
	if a == b or a < 0 or a >= slots.size() or b < 0 or b >= slots.size():
		return
	var tmp: Dictionary = slots[a]
	slots[a] = slots[b]
	slots[b] = tmp
	changed.emit()


## 把 a 中的物品分一半给 b（b 为空或同物品且有空间）。
func split_to(from_index: int, to_index: int) -> void:
	var a := get_slot(from_index)
	var b := get_slot(to_index)
	if a["count"] <= 0:
		return
	if b["count"] > 0 and b["id"] != a["id"]:
		return
	var half: int = int(a["count"]) >> 1
	if half <= 0:
		return
	var max_stack := ItemData.get_max_stack(a["id"])
	if b["count"] + half > max_stack:
		half = max_stack - b["count"]
	if half <= 0:
		return
	set_slot(from_index, a["id"], a["count"] - half)
	set_slot(to_index, b["id"], b["count"] + half)


func serialize() -> Array:
	var data := []
	for i in range(slots.size()):
		var s := get_slot(i)
		data.append([s["id"], s["count"]])
	return data


static func deserialize(data: Array, size: int = TOTAL_SIZE) -> Inventory:
	var inv := Inventory.new(size)
	for i in range(mini(size, data.size())):
		var entry: Array = data[i]
		inv.set_slot(i, int(entry[0]), int(entry[1]))
	return inv
