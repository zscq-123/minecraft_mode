extends CanvasLayer
## M2 背包 + 合成界面：主背包 3x9、快捷栏、2x2 随身合成、
## 工作台 3x3（使用工作台时显示）；左键拿起/放置、右键拆分、
## Q 丢弃、Esc/E 关闭，悬停显示物品名。

signal closed

var inventory: Inventory

var _open := false
var _show_large := false
var _cursor := { "id": BlockIds.AIR, "count": 0 }
var _cursor_icon: TextureRect
var _cursor_count: Label
var _tooltip: Label
var _dim: ColorRect
var _panel: PanelContainer
var _craft_small: CraftingGrid
var _craft_large: CraftingGrid
var _slot_widgets: Array = []  # {kind, local, control}
var _widget_lookup := {}
var _result_small: SlotControl
var _result_large: SlotControl
var _craft_small_label: Label
var _craft_large_label: Label


func _ready() -> void:
	_build_ui()
	visible = false


func _build_ui() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(0, 0, 0, 0.45)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dim)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.1, 0.1, 0.12, 0.96)
	panel_style.border_color = Color(0.5, 0.42, 0.25)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(6)
	panel_style.content_margin_left = 16.0
	panel_style.content_margin_right = 16.0
	panel_style.content_margin_top = 12.0
	panel_style.content_margin_bottom = 12.0
	_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_panel.add_child(vbox)

	var title := Label.new()
	title.text = "背包"
	title.add_theme_font_size_override("font_size", 20)
	_apply_cjk_font(title)
	vbox.add_child(title)

	# ---- 随身合成 2x2 ----
	_craft_small = CraftingGrid.new(2)
	var small_row := HBoxContainer.new()
	small_row.add_theme_constant_override("separation", 10)
	vbox.add_child(small_row)
	var small_box := VBoxContainer.new()
	small_box.add_theme_constant_override("separation", 4)
	small_row.add_child(small_box)
	_craft_small_label = Label.new()
	_craft_small_label.text = "合成"
	_apply_cjk_font(_craft_small_label)
	small_box.add_child(_craft_small_label)
	var small_grid := GridContainer.new()
	small_grid.columns = 2
	small_grid.add_theme_constant_override("h_separation", 4)
	small_grid.add_theme_constant_override("v_separation", 4)
	small_box.add_child(small_grid)
	for i in range(4):
		small_grid.add_child(_make_slot("craft_small", i))
	small_row.add_child(_make_arrow())
	var small_result_box := VBoxContainer.new()
	small_row.add_child(small_result_box)
	small_result_box.add_child(_make_arrow_label("→"))
	_result_small = _make_slot("result_small", 0)
	small_result_box.add_child(_result_small)

	# ---- 工作台合成 3x3（默认隐藏） ----
	_craft_large = CraftingGrid.new(3)
	var large_row := HBoxContainer.new()
	large_row.add_theme_constant_override("separation", 10)
	large_row.visible = false
	vbox.add_child(large_row)
	_large_row_ref = large_row
	var large_box := VBoxContainer.new()
	large_box.add_theme_constant_override("separation", 4)
	large_row.add_child(large_box)
	_craft_large_label = Label.new()
	_craft_large_label.text = "工作台"
	_apply_cjk_font(_craft_large_label)
	large_box.add_child(_craft_large_label)
	var large_grid := GridContainer.new()
	large_grid.columns = 3
	large_grid.add_theme_constant_override("h_separation", 4)
	large_grid.add_theme_constant_override("v_separation", 4)
	large_box.add_child(large_grid)
	for i in range(9):
		large_grid.add_child(_make_slot("craft_large", i))
	large_row.add_child(_make_arrow())
	var large_result_box := VBoxContainer.new()
	large_row.add_child(large_result_box)
	large_result_box.add_child(_make_arrow_label("→"))
	_result_large = _make_slot("result_large", 0)
	large_result_box.add_child(_result_large)

	# ---- 主背包 ----
	var main_label := Label.new()
	main_label.text = "物品"
	_apply_cjk_font(main_label)
	vbox.add_child(main_label)
	var main_grid := GridContainer.new()
	main_grid.columns = 9
	main_grid.add_theme_constant_override("h_separation", 4)
	main_grid.add_theme_constant_override("v_separation", 4)
	vbox.add_child(main_grid)
	for i in range(Inventory.MAIN_SIZE):
		main_grid.add_child(_make_slot("main", i))

	# ---- 快捷栏（背包内） ----
	var hotbar_grid := GridContainer.new()
	hotbar_grid.columns = 9
	hotbar_grid.add_theme_constant_override("h_separation", 4)
	vbox.add_child(hotbar_grid)
	for i in range(Inventory.HOTBAR_SIZE):
		hotbar_grid.add_child(_make_slot("hotbar", i))

	# ---- 悬浮物品与提示 ----
	_cursor_icon = TextureRect.new()
	_cursor_icon.custom_minimum_size = Vector2(32, 32)
	_cursor_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cursor_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_cursor_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cursor_icon)
	_cursor_count = Label.new()
	_cursor_count.add_theme_font_size_override("font_size", 14)
	_cursor_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cursor_count)

	_tooltip = Label.new()
	_tooltip.add_theme_font_size_override("font_size", 14)
	_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_cjk_font(_tooltip)
	add_child(_tooltip)


var _large_row_ref: Control


func _make_slot(kind: String, local: int) -> SlotControl:
	var slot := SlotControl.new()
	slot.slot_index = _slot_widgets.size()
	slot.set_meta("kind", kind)
	slot.set_meta("local", local)
	_slot_widgets.append({ "kind": kind, "local": local, "control": slot })
	slot.slot_clicked.connect(_on_slot_clicked)
	slot.slot_hovered.connect(_on_slot_hovered)
	slot.slot_unhovered.connect(func(): _tooltip.visible = false)
	return slot


func _make_arrow() -> Control:
	var arrow := Label.new()
	arrow.text = "→"
	arrow.add_theme_font_size_override("font_size", 24)
	arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return arrow


func _make_arrow_label(t: String) -> Control:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _apply_cjk_font(label: Label) -> void:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Microsoft YaHei", "SimHei", "PingFang SC", "Noto Sans CJK SC"])
	label.add_theme_font_override("font", font)


# ---------------------------------------------------------------------------

func open(with_large_crafting: bool) -> void:
	if inventory == null:
		return
	_show_large = with_large_crafting
	_craft_large = CraftingGrid.new(3)
	_large_row_ref.visible = _show_large
	_open = true
	visible = true
	_refresh_all()


func close() -> void:
	if not _open:
		return
	# 合成格材料归还背包
	_return_grid(_craft_small)
	_return_grid(_craft_large)
	if _cursor["count"] > 0:
		inventory.add_item(_cursor["id"], _cursor["count"])
		_cursor = { "id": BlockIds.AIR, "count": 0 }
	_open = false
	visible = false
	_tooltip.visible = false
	closed.emit()


func is_open() -> bool:
	return _open


func _return_grid(grid: CraftingGrid) -> void:
	for i in range(grid.slots.size()):
		var s := grid.get_slot(i)
		if s["count"] > 0:
			inventory.add_item(s["id"], s["count"])
			grid.set_slot(i, BlockIds.AIR, 0)


func _refresh_all() -> void:
	for entry in _slot_widgets:
		var control: SlotControl = entry["control"]
		var kind: String = entry["kind"]
		var local: int = entry["local"]
		var item := _get_slot_item(kind, local)
		control.refresh(item["id"], item["count"])
	# 结果槽
	_refresh_result(_result_small, _craft_small)
	_refresh_result(_result_large, _craft_large)
	_update_cursor_ui()


func _refresh_result(slot: SlotControl, grid: CraftingGrid) -> void:
	if grid.can_craft():
		slot.refresh(grid.result_id, grid.result_count)
	else:
		slot.refresh(BlockIds.AIR, 0)


func _get_slot_item(kind: String, local: int) -> Dictionary:
	match kind:
		"hotbar":
			return inventory.get_slot(local)
		"main":
			return inventory.get_slot(Inventory.HOTBAR_SIZE + local)
		"craft_small":
			return _craft_small.get_slot(local)
		"craft_large":
			return _craft_large.get_slot(local)
	return { "id": BlockIds.AIR, "count": 0 }


func _set_slot_item(kind: String, local: int, item_id: int, count: int) -> void:
	match kind:
		"hotbar":
			inventory.set_slot(local, item_id, count)
		"main":
			inventory.set_slot(Inventory.HOTBAR_SIZE + local, item_id, count)
		"craft_small":
			_craft_small.set_slot(local, item_id, count)
		"craft_large":
			_craft_large.set_slot(local, item_id, count)


func _on_slot_clicked(widget_index: int, button: int) -> void:
	if not _open:
		return
	var meta: Dictionary = _slot_widgets[widget_index]
	var kind: String = meta["kind"]
	var local: int = meta["local"]

	if kind == "result_small" or kind == "result_large":
		var grid: CraftingGrid = _craft_small if kind == "result_small" else _craft_large
		if grid.can_craft() and _cursor_fits(grid.result_id, grid.result_count):
			_put_cursor(grid.result_id, grid.result_count)
			grid.take_result()
			_refresh_all()
		return

	var slot := _get_slot_item(kind, local)
	if button == MOUSE_BUTTON_LEFT:
		_click_left(kind, local, slot)
	elif button == MOUSE_BUTTON_RIGHT:
		_click_right(kind, local, slot)
	_refresh_all()


func _click_left(kind: String, local: int, slot: Dictionary) -> void:
	if _cursor["count"] <= 0:
		# 拿起整组
		_cursor = { "id": slot["id"], "count": slot["count"] }
		_set_slot_item(kind, local, BlockIds.AIR, 0)
		return
	if slot["count"] <= 0:
		# 放下
		_set_slot_item(kind, local, _cursor["id"], _cursor["count"])
		_cursor = { "id": BlockIds.AIR, "count": 0 }
		return
	if slot["id"] == _cursor["id"]:
		var max_stack := ItemData.get_max_stack(_cursor["id"])
		var can_add := mini(_cursor["count"], max_stack - slot["count"])
		if can_add > 0:
			_set_slot_item(kind, local, slot["id"], slot["count"] + can_add)
			_cursor["count"] -= can_add
			if _cursor["count"] <= 0:
				_cursor = { "id": BlockIds.AIR, "count": 0 }
		return
	# 交换
	_set_slot_item(kind, local, _cursor["id"], _cursor["count"])
	_cursor = { "id": slot["id"], "count": slot["count"] }


func _click_right(kind: String, local: int, slot: Dictionary) -> void:
	if _cursor["count"] <= 0:
		if slot["count"] <= 0:
			return
		var take: int = (int(slot["count"]) + 1) >> 1
		_cursor = { "id": slot["id"], "count": take }
		_set_slot_item(kind, local, slot["id"], slot["count"] - take)
		return
	if slot["count"] <= 0:
		_set_slot_item(kind, local, _cursor["id"], 1)
		_cursor["count"] -= 1
		if _cursor["count"] <= 0:
			_cursor = { "id": BlockIds.AIR, "count": 0 }
		return
	if slot["id"] == _cursor["id"] and slot["count"] < ItemData.get_max_stack(_cursor["id"]):
		_set_slot_item(kind, local, slot["id"], slot["count"] + 1)
		_cursor["count"] -= 1
		if _cursor["count"] <= 0:
			_cursor = { "id": BlockIds.AIR, "count": 0 }


func _cursor_fits(item_id: int, count: int) -> bool:
	if _cursor["count"] <= 0:
		return true
	return _cursor["id"] == item_id and _cursor["count"] + count <= ItemData.get_max_stack(item_id)


func _put_cursor(item_id: int, count: int) -> void:
	if _cursor["count"] <= 0:
		_cursor = { "id": item_id, "count": count }
	else:
		_cursor["count"] += count


func drop_cursor() -> void:
	if _cursor["count"] <= 0:
		return
	var world := get_tree().root.find_child("Main", true, false)
	if world != null and world.has_method("spawn_item_entity"):
		world.spawn_item_entity_at_player(_cursor["id"], _cursor["count"])
	_cursor = { "id": BlockIds.AIR, "count": 0 }
	_refresh_all()


func _on_slot_hovered(widget_index: int) -> void:
	var meta: Dictionary = _slot_widgets[widget_index]
	var kind: String = meta["kind"]
	var local: int = meta["local"]
	var item := _get_slot_item(kind, local)
	if item["count"] <= 0:
		_tooltip.visible = false
		return
	_tooltip.text = ItemData.get_name(item["id"])
	_tooltip.visible = true


func _update_cursor_ui() -> void:
	if _cursor["count"] <= 0:
		_cursor_icon.visible = false
		_cursor_count.visible = false
		return
	_cursor_icon.visible = true
	_cursor_count.visible = true
	_cursor_icon.texture = ItemData.get_icon(_cursor["id"])
	_cursor_count.text = str(_cursor["count"])


func _process(_delta: float) -> void:
	if not _open:
		return
	var mouse := get_viewport().get_mouse_position()
	_cursor_icon.position = mouse + Vector2(4, 4)
	_cursor_count.position = mouse + Vector2(10, 22)
	_tooltip.position = mouse + Vector2(14, -30)


func _unhandled_input(event: InputEvent) -> void:
	if not _open:
		return
	if event.is_action_pressed("drop_item"):
		drop_cursor()
	elif event.is_action_pressed("ui_cancel"):
		close()
