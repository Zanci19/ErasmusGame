extends Area2D

var item: InvItem = null
var collected := false

func set_item(new_item: InvItem) -> void:
	item = new_item

func _ready() -> void:
	$AnimationPlayer.play("fallingfromtree")
	await get_tree().create_timer(1.5).timeout
	$AnimationPlayer.stop(false) # hold position after falling
	$pick_up_area.position = Vector2(0, 18) # align collision area with fallen sprite

func _on_body_entered(body: Node) -> void:
	if collected:
		return
	if item == null:
		push_warning("Apple has no item assigned!")
		return
	if body.has_method("collect"):
		collected = true
		body.collect(item)
		$AnimationPlayer.play("fade")
		await get_tree().create_timer(0.3).timeout
		queue_free()
