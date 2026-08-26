class_name ItemData
## 物品数据表（M2）：非方块物品（材料/工具/食物）的定义与图标。
## 方块物品直接使用 BlockIds 同号（物品 ID == 方块 ID），图标用方块贴图。

const TOOL_TIERS := {
	"wood": { "name": "木", "mine_speed": 2.0, "damage": 4.0 },
	"stone": { "name": "石", "mine_speed": 3.5, "damage": 6.0 },
	"iron": { "name": "铁", "mine_speed": 6.0, "damage": 8.0 },
	"mythril": { "name": "秘银", "mine_speed": 9.0, "damage": 11.0 },
	"adamant": { "name": "精金", "mine_speed": 12.0, "damage": 15.0 },
}

## 物品数据：名称、最大堆叠、工具类型/等级、图标配色。
## 方块物品由 BlockData 提供数据与贴图，此处不重复。
const DATA := {
	BlockIds.STICK: { "name": "木棍", "max_stack": 64, "icon": Color8(196, 150, 90) },
	BlockIds.IRON_INGOT: { "name": "铁锭", "max_stack": 64, "icon": Color8(220, 220, 225) },
	BlockIds.MYTHRIL_INGOT: { "name": "秘银锭", "max_stack": 64, "icon": Color8(150, 210, 235) },
	BlockIds.ADAMANT_INGOT: { "name": "精金锭", "max_stack": 64, "icon": Color8(235, 150, 90) },
	BlockIds.DRAGON_CRYSTAL: { "name": "龙晶", "max_stack": 64, "icon": Color8(120, 240, 245) },
	BlockIds.SHADOW_CRYSTAL: { "name": "暗影水晶碎片", "max_stack": 64, "icon": Color8(150, 90, 230) },
	BlockIds.APPLE: { "name": "苹果", "max_stack": 64, "icon": Color8(220, 70, 60), "food": 3 },
	BlockIds.WOOD_PICKAXE: { "name": "木镐", "max_stack": 1, "tool": "pickaxe", "tier": "wood", "icon": Color8(196, 150, 90) },
	BlockIds.STONE_PICKAXE: { "name": "石镐", "max_stack": 1, "tool": "pickaxe", "tier": "stone", "icon": Color8(150, 150, 150) },
	BlockIds.IRON_PICKAXE: { "name": "铁镐", "max_stack": 1, "tool": "pickaxe", "tier": "iron", "icon": Color8(220, 220, 225) },
	BlockIds.MYTHRIL_PICKAXE: { "name": "秘银镐", "max_stack": 1, "tool": "pickaxe", "tier": "mythril", "icon": Color8(150, 210, 235) },
	BlockIds.ADAMANT_PICKAXE: { "name": "精金镐", "max_stack": 1, "tool": "pickaxe", "tier": "adamant", "icon": Color8(235, 150, 90) },
	BlockIds.WOOD_AXE: { "name": "木斧", "max_stack": 1, "tool": "axe", "tier": "wood", "icon": Color8(196, 150, 90) },
	BlockIds.STONE_AXE: { "name": "石斧", "max_stack": 1, "tool": "axe", "tier": "stone", "icon": Color8(150, 150, 150) },
	BlockIds.IRON_AXE: { "name": "铁斧", "max_stack": 1, "tool": "axe", "tier": "iron", "icon": Color8(220, 220, 225) },
	BlockIds.MYTHRIL_AXE: { "name": "秘银斧", "max_stack": 1, "tool": "axe", "tier": "mythril", "icon": Color8(150, 210, 235) },
	BlockIds.ADAMANT_AXE: { "name": "精金斧", "max_stack": 1, "tool": "axe", "tier": "adamant", "icon": Color8(235, 150, 90) },
	BlockIds.WOOD_SWORD: { "name": "木剑", "max_stack": 1, "tool": "sword", "tier": "wood", "icon": Color8(196, 150, 90) },
	BlockIds.STONE_SWORD: { "name": "石剑", "max_stack": 1, "tool": "sword", "tier": "stone", "icon": Color8(150, 150, 150) },
	BlockIds.IRON_SWORD: { "name": "铁剑", "max_stack": 1, "tool": "sword", "tier": "iron", "icon": Color8(220, 220, 225) },
	BlockIds.MYTHRIL_SWORD: { "name": "秘银剑", "max_stack": 1, "tool": "sword", "tier": "mythril", "icon": Color8(150, 210, 235) },
	BlockIds.ADAMANT_SWORD: { "name": "精金剑", "max_stack": 1, "tool": "sword", "tier": "adamant", "icon": Color8(235, 150, 90) },
}

static var _icon_cache := {}


static func get_item(id: int) -> Dictionary:
	if BlockData.DATA.has(id):
		return BlockData.get_block(id)
	return DATA.get(id, {})


static func get_name(id: int) -> String:
	if BlockIds.BLOCK_NAMES.has(id):
		return BlockIds.BLOCK_NAMES[id]
	var d := get_item(id)
	return d.get("name", "未知物品")


static func get_max_stack(id: int) -> int:
	if BlockData.DATA.has(id):
		return 64
	var d := get_item(id)
	return int(d.get("max_stack", 64))


static func is_placeable_block(id: int) -> bool:
	return BlockData.is_placeable(id)


## 工具信息：{ "tool": "pickaxe"/"axe"/"sword", "tier": "...", "mine_speed": float, "damage": float }
static func get_tool_info(id: int) -> Dictionary:
	var d := get_item(id)
	if not d.has("tool") or d["tool"] == "":
		return {}
	var tier: String = d["tier"]
	var t: Dictionary = TOOL_TIERS.get(tier, {})
	return {
		"tool": d["tool"],
		"tier": tier,
		"mine_speed": float(t.get("mine_speed", 1.0)),
		"damage": float(t.get("damage", 1.0)),
	}


## 物品图标（16x16 ImageTexture）。方块物品返回贴图集中对应瓦片。
static func get_icon(id: int) -> Texture2D:
	if _icon_cache.has(id):
		return _icon_cache[id]
	var tex := _make_icon(id)
	_icon_cache[id] = tex
	return tex


static func _make_icon(id: int) -> Texture2D:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	if BlockData.DATA.has(id):
		# 方块：画一个带描边的 3D 方块示意
		var tile := BlockData.get_block(id)
		var top: Color = _tile_color(tile["top"])
		var side: Color = _tile_color(tile["side"])
		_draw_cube_icon(img, top, side)
	else:
		var d := get_item(id)
		var base: Color = d.get("icon", Color8(200, 200, 200))
		if d.has("tool"):
			_draw_tool_icon(img, base, d["tool"])
		elif id == BlockIds.STICK:
			_draw_stick_icon(img, base)
		elif id == BlockIds.APPLE:
			_draw_apple_icon(img, base)
		else:
			_draw_ingot_icon(img, base)
	return ImageTexture.create_from_image(img)


static func _tile_color(tile: Vector2i) -> Color:
	# 与贴图集配色一致（近似，仅用于图标示意）
	var palette := {
		BlockData.TILE_GRASS_SIDE: Color8(110, 158, 74),
		BlockData.TILE_GRASS_TOP: Color8(92, 151, 51),
		BlockData.TILE_DIRT: Color8(138, 90, 43),
		BlockData.TILE_STONE: Color8(140, 140, 140),
		BlockData.TILE_SNOW: Color8(235, 240, 248),
		BlockData.TILE_SAND: Color8(228, 200, 140),
		BlockData.TILE_SANDSTONE: Color8(214, 186, 128),
		BlockData.TILE_DARKSTONE: Color8(84, 76, 96),
		BlockData.TILE_WOOD_SIDE: Color8(122, 88, 50),
		BlockData.TILE_WOOD_TOP: Color8(150, 112, 66),
		BlockData.TILE_LEAVES: Color8(66, 128, 56),
		BlockData.TILE_MUSHROOM: Color8(120, 70, 140),
		BlockData.TILE_COBBLE: Color8(126, 126, 126),
		BlockData.TILE_PLANKS: Color8(184, 148, 96),
		BlockData.TILE_RUNESTONE: Color8(128, 132, 142),
		BlockData.TILE_MYTHRIL: Color8(150, 200, 220),
		BlockData.TILE_ADAMANT: Color8(230, 110, 90),
		BlockData.TILE_DRAGON_CRYSTAL: Color8(90, 220, 230),
		BlockData.TILE_SHADOW_CRYSTAL: Color8(150, 80, 220),
		BlockData.TILE_IRON_ORE: Color8(225, 190, 160),
		BlockData.TILE_CRAFTING_TABLE_SIDE: Color8(184, 148, 96),
		BlockData.TILE_CRAFTING_TABLE_TOP: Color8(160, 130, 85),
	}
	return palette.get(tile, Color8(200, 200, 200))


static func _draw_cube_icon(img: Image, top: Color, side: Color) -> void:
	# 顶面（平行四边形）
	for y in range(2, 6):
		for x in range(3, 13):
			var xx := x - (y - 2)
			if xx >= 1 and xx < 14:
				img.set_pixel(xx, y, top)
	# 前面
	for y in range(6, 14):
		for x in range(2, 14):
			img.set_pixel(x, y, side)
	# 右侧面（暗化）
	for y in range(6, 14):
		for x in range(14, 16):
			img.set_pixel(x, y, side.darkened(0.35))
	# 描边
	for x in range(2, 14):
		img.set_pixel(x, 5, Color8(30, 30, 30))
		img.set_pixel(x, 13, Color8(30, 30, 30))
	for y in range(5, 14):
		img.set_pixel(2, y, Color8(30, 30, 30))
		img.set_pixel(14, y, Color8(30, 30, 30))


static func _draw_stick_icon(img: Image, base: Color) -> void:
	for y in range(2, 14):
		var x0 := 7 if y < 8 else 6 + (y - 8)
		for x in range(x0, x0 + 2):
			img.set_pixel(x, y, base)


static func _draw_ingot_icon(img: Image, base: Color) -> void:
	for y in range(4, 12):
		for x in range(3, 13):
			img.set_pixel(x, y, base)
	for x in range(4, 12):
		img.set_pixel(x, 3, base.lightened(0.3))
		img.set_pixel(x, 12, base.darkened(0.3))
	for y in range(4, 12):
		img.set_pixel(3, y, base.darkened(0.3))
		img.set_pixel(12, y, base.darkened(0.3))


static func _draw_apple_icon(img: Image, base: Color) -> void:
	for y in range(4, 12):
		for x in range(3, 13):
			img.set_pixel(x, y, base)
	for x in range(7, 9):
		img.set_pixel(x, 2, Color8(90, 60, 40))
		img.set_pixel(x, 3, Color8(90, 60, 40))


static func _draw_tool_icon(img: Image, base: Color, kind: String) -> void:
	var head := Color8(40, 40, 40)
	if kind == "sword":
		for y in range(2, 12):
			for x in range(6, 10):
				img.set_pixel(x, y, base)
		for x in range(7, 9):
			img.set_pixel(x, 12, Color8(120, 80, 50))
			img.set_pixel(x, 13, Color8(120, 80, 50))
	else:
		# 镐/斧：头部
		if kind == "pickaxe":
			for x in range(2, 14):
				img.set_pixel(x, 5, head)
				img.set_pixel(x, 6, head)
			for y in range(3, 8):
				img.set_pixel(2, y, head)
				img.set_pixel(13, y, head)
		else:
			for x in range(2, 9):
				img.set_pixel(x, 4, head)
				img.set_pixel(x, 5, head)
			for y in range(4, 8):
				img.set_pixel(2, y, head)
		# 柄
		for y in range(6, 14):
			for x in range(7, 9):
				img.set_pixel(x, y, Color8(150, 110, 70))
