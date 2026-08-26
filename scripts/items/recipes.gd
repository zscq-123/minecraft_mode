class_name Recipes
## M2 合成配方：从 JSON 加载，支持 3x3 / 2x2 网格匹配（平移匹配，不旋转）。

const RECIPES_PATH := "res://resources/items/recipes.json"

static var _recipes: Array = []
static var _loaded := false


static func load_all() -> Array:
	if _loaded:
		return _recipes
	_loaded = true
	var f := FileAccess.open(RECIPES_PATH, FileAccess.READ)
	if f == null:
		push_error("无法读取配方文件：%s" % RECIPES_PATH)
		return _recipes
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if data == null or not data.has("recipes"):
		push_error("配方 JSON 解析失败")
		return _recipes
	for r in data["recipes"]:
		var pattern: Array = r["pattern"]
		var key: Dictionary = {}
		for k in r["key"]:
			key[k] = _parse_item_ref(r["key"][k])
		var result_ref: Array = _parse_item_ref(r["result"])
		_recipes.append({
			"id": r["id"],
			"pattern": pattern,
			"key": key,
			"result_id": int(result_ref[0]),
			"result_count": int(result_ref[1]),
		})
	return _recipes


## 匹配一个 grid_size x grid_size 的网格；返回配方字典或空。
## slots: Array[Dictionary]（{id,count}），每个非空格子需 count>=1。
static func match(slots: Array, grid_size: int) -> Dictionary:
	load_all()
	for recipe in _recipes:
		var pattern: Array = recipe["pattern"]
		if pattern.size() > grid_size:
			continue
		var width := 0
		for row in pattern:
			width = maxi(width, (row as String).length())
		if width > grid_size:
			continue
		# 平移匹配：尝试所有左上角偏移
		for oy in range(grid_size - pattern.size() + 1):
			for ox in range(grid_size - width + 1):
				if _match_at(slots, grid_size, recipe, pattern, width, ox, oy):
					return recipe
	return {}


static func _match_at(slots: Array, grid_size: int, recipe: Dictionary, pattern: Array,
		width: int, ox: int, oy: int) -> bool:
	# 配方占据区域必须与网格完全对应：区域内的空格必须为空，区域外必须为空
	for y in range(grid_size):
		for x in range(grid_size):
			var slot: Dictionary = slots[y * grid_size + x]
			var in_pattern := x >= ox and x < ox + width and y >= oy and y < oy + pattern.size()
			if not in_pattern:
				if slot["count"] > 0:
					return false
				continue
			var ch := (pattern[y - oy] as String)[x - ox]
			if ch == " ":
				if slot["count"] > 0:
					return false
				continue
			if not recipe["key"].has(ch):
				return false
			var need: Array = recipe["key"][ch]
			if slot["count"] < int(need[1]):
				return false
			if slot["id"] != int(need[0]):
				return false
	return true


## 消耗配方占用的材料（每格 1 份），返回消耗是否成功。
static func consume(slots: Array, grid_size: int, recipe: Dictionary) -> bool:
	var pattern: Array = recipe["pattern"]
	var width := 0
	for row in pattern:
		width = maxi(width, (row as String).length())
	for oy in range(grid_size - pattern.size() + 1):
		for ox in range(grid_size - width + 1):
			if _match_at(slots, grid_size, recipe, pattern, width, ox, oy):
				for y in range(grid_size):
					for x in range(grid_size):
						var in_pattern := x >= ox and x < ox + width and y >= oy and y < oy + pattern.size()
						if not in_pattern:
							continue
						var ch := (pattern[y - oy] as String)[x - ox]
						if ch == " ":
							continue
						var idx := y * grid_size + x
						slots[idx] = { "id": int(slots[idx]["id"]), "count": int(slots[idx]["count"]) - 1 }
				return true
	return false


static func _parse_item_ref(s: String) -> Array:
	var parts := s.split(":")
	return [int(parts[0]), int(parts[1])]
