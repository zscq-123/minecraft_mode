extends CanvasLayer
## HUD：时间/天气/群系信息、存档消息、挖掘进度条。

@onready var info_label: Label = $InfoLabel

var _message := ""
var _message_timer := 0.0
var _poll_timer := 0.0
var _progress_bar: ColorRect
var _progress_base_w := 120.0


func _ready() -> void:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Microsoft YaHei", "SimHei", "PingFang SC", "Noto Sans CJK SC"])
	info_label.add_theme_font_override("font", font)

	_progress_bar = ColorRect.new()
	_progress_bar.color = Color(0.9, 0.9, 0.9, 0.9)
	_progress_bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_progress_bar.offset_left = -_progress_base_w / 2.0
	_progress_bar.offset_right = _progress_base_w / 2.0
	_progress_bar.offset_top = -96.0
	_progress_bar.offset_bottom = -90.0
	_progress_bar.visible = false
	add_child(_progress_bar)
	_update_label()


func set_mining_progress(progress: float) -> void:
	if progress < 0.0:
		_progress_bar.visible = false
		return
	_progress_bar.visible = true
	_progress_bar.offset_right = -_progress_base_w / 2.0 + _progress_base_w * clampf(progress, 0.0, 1.0)


func _process(delta: float) -> void:
	_poll_timer += delta
	if _poll_timer >= 0.5:
		_poll_timer = 0.0
		_update_label()
	if _message_timer > 0.0:
		_message_timer -= delta
		if _message_timer <= 0.0:
			_message = ""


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
	lines.append("左键挖掘 | 右键放置/使用 | E 背包 | 1-9/滚轮选格 | F5 存档")
	if _message != "":
		lines.append(_message)
	info_label.text = "\n".join(lines)
