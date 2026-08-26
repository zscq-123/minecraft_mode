extends CanvasLayer
## M0 HUD：操作提示 + 当前选块 + 存档消息。

@onready var info_label: Label = $InfoLabel

var selected_block := BlockIds.DIRT
var _message := ""
var _message_timer := 0.0


func _ready() -> void:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Microsoft YaHei", "SimHei", "PingFang SC", "Noto Sans CJK SC"])
	info_label.add_theme_font_override("font", font)
	_update_label()


func _process(delta: float) -> void:
	if _message_timer > 0.0:
		_message_timer -= delta
		if _message_timer <= 0.0:
			_message = ""
			_update_label()


func set_selected_block(block_id: int) -> void:
	selected_block = block_id
	_update_label()


func show_message(msg: String) -> void:
	_message = msg
	_message_timer = 3.0
	_update_label()


func _update_label() -> void:
	var lines := PackedStringArray([
		"选块：%s（1 草 / 2 土 / 3 石）" % BlockIds.BLOCK_NAMES.get(selected_block, "?"),
		"左键挖掘 | 右键放置 | F5 存档 | Esc 释放鼠标",
	])
	if _message != "":
		lines.append(_message)
	info_label.text = "\n".join(lines)
