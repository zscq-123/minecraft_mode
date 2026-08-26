extends CanvasLayer
## 快捷栏 HUD：底部 9 格，跟随玩家背包与选中格刷新。

signal hotbar_clicked(index: int)
signal wheel_changed(direction: int)

var _slots: Array = []
var _selected := 0

func _ready() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -260.0
	panel.offset_right = 260.0
	panel.offset_top = -68.0
	panel.offset_bottom = -14.0
	add_child(panel)
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(box)
	for i in range(9):
		var slot := SlotControl.new()
		slot.slot_index = i
		box.add_child(slot)
		_slots.append(slot)
		slot.slot_clicked.connect(func(idx, btn):
			hotbar_clicked.emit(idx))


func refresh(inventory: Inventory) -> void:
	for i in range(_slots.size()):
		var s := inventory.get_slot(i)
		(_slots[i] as SlotControl).refresh(s["id"], s["count"])


func set_selected(index: int) -> void:
	_selected = clampi(index, 0, 8)
	for i in range(_slots.size()):
		(_slots[i] as SlotControl).set_selected(i == _selected)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_UP:
		wheel_changed.emit(-1)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		wheel_changed.emit(1)
