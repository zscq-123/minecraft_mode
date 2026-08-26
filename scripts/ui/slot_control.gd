class_name SlotControl
extends PanelContainer
## 通用物品槽控件：图标 + 数量 + 选中高亮，点击/悬停信号。

signal slot_clicked(index: int, button: int)
signal slot_hovered(index: int)
signal slot_unhovered

var slot_index := 0
var selected := false

var _icon: TextureRect
var _count_label: Label
var _base_style: StyleBoxFlat
var _sel_style: StyleBoxFlat


func _init() -> void:
	custom_minimum_size = Vector2(46, 46)


func _ready() -> void:
	_base_style = StyleBoxFlat.new()
	_base_style.bg_color = Color(0.12, 0.12, 0.14, 0.92)
	_base_style.border_color = Color(0.35, 0.35, 0.4)
	_base_style.set_border_width_all(1)
	_base_style.set_corner_radius_all(3)

	_sel_style = StyleBoxFlat.new()
	_sel_style.bg_color = Color(0.16, 0.2, 0.28, 0.95)
	_sel_style.border_color = Color(0.95, 0.8, 0.35)
	_sel_style.set_border_width_all(2)
	_sel_style.set_corner_radius_all(3)

	_icon = TextureRect.new()
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.custom_minimum_size = Vector2(34, 34)
	add_child(_icon)

	_count_label = Label.new()
	_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_count_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_count_label.add_theme_font_size_override("font_size", 13)
	_count_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_count_label)

	mouse_entered.connect(func(): slot_hovered.emit(slot_index))
	mouse_exited.connect(func(): slot_unhovered.emit())
	_update_style()


func refresh(item_id: int, count: int) -> void:
	if item_id == BlockIds.AIR or count <= 0:
		_icon.texture = null
		_count_label.text = ""
	else:
		_icon.texture = ItemData.get_icon(item_id)
		_count_label.text = str(count)


func set_selected(value: bool) -> void:
	selected = value
	_update_style()


func _update_style() -> void:
	add_theme_stylebox_override("panel", _sel_style if selected else _base_style)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		slot_clicked.emit(slot_index, event.button_index)
		accept_event()
