extends CanvasLayer
## HUD：操作提示 + 快捷栏 + 时间/天气/群系 + 存档消息。

@onready var info_label: Label = $InfoLabel

var selected_block := BlockIds.DIRT
var _message := ""
var _message_timer := 0.0
var _poll_timer := 0.0


func _ready() -> void:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Microsoft YaHei", "SimHei", "PingFang SC", "Noto Sans CJK SC"])
	info_label.add_theme_font_override("font", font)
	_update_label()


func _process(delta: float) -> void:
	_poll_timer += delta
	if _poll_timer >= 0.5:
		_poll_timer = 0.0
		_update_label()
	if _message_timer > 0.0:
		_message_timer -= delta
		if _message_timer <= 0.0:
			_message = ""


func set_selected_block(block_id: int) -> void:
	selected_block = block_id
	_update_label()


func show_message(msg: String) -> void:
	_message = msg
	_message_timer = 3.0
	_update_label()


func _update_label() -> void:
	var world := get_tree().root.find_child("Main", true, false)
	var info: Dictionary = world.get_hud_info() if world != null and world.has_method("get_hud_info") else {}
	var lines := PackedStringArray()
	if not info.is_empty():
		lines.append("第 %d 天 %02d:%02d ｜ %s ｜ %s" % [
			info["day"], info["hour"], info["minute"], info["weather"], info["biome"],
		])

	var hotbar_parts := PackedStringArray()
	for i in range(BlockIds.HOTBAR.size()):
		var marker := "▶" if BlockIds.HOTBAR[i] == selected_block else " "
		hotbar_parts.append("%s%d:%s" % [marker, i + 1, BlockIds.HOTBAR_NAMES[i]])
	lines.append("快捷栏：%s" % "  ".join(hotbar_parts))
	lines.append("左键挖掘 | 右键放置 | F5 存档 | Esc 释放鼠标")
	if _message != "":
		lines.append(_message)
	info_label.text = "\n".join(lines)
