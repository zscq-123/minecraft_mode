class_name ItemEntity
extends Area3D
## M2 掉落物实体：方块形小模型 + 图标贴图，玩家靠近自动拾取。

var item_id := BlockIds.AIR
var item_count := 1
var _life := 300.0
var _spin := 0.0
var _bob := 0.0

@onready var mesh: MeshInstance3D = $Mesh


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func setup(id: int, count: int) -> void:
	item_id = id
	item_count = count
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ItemData.get_icon(id)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var box := BoxMesh.new()
	box.size = Vector3(0.4, 0.4, 0.4)
	mesh.mesh = box
	mesh.material_override = mat


func _process(delta: float) -> void:
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return
	_spin += delta * 2.0
	_bob += delta * 3.0
	mesh.rotation.y = _spin
	mesh.position.y = sin(_bob) * 0.08


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		var inv: Inventory = body.get("inventory")
		if inv != null and inv.add_item(item_id, item_count) == 0:
			var world := get_tree().root.find_child("Main", true, false)
			if world != null and world.has_method("notify_pickup"):
				world.notify_pickup(item_id, item_count)
			queue_free()
