extends Area2D

var item: InvItem = null
var collected := false
var player_in_range := false
var player_ref = null
var on_floor := false

func set_item(new_item: InvItem) -> void:
	item = new_item

func _ready() -> void:
	$AnimationPlayer.play("fallingfromtree")
	await get_tree().create_timer(1.5).timeout
	$AnimationPlayer.stop() # hold position after falling
	on_floor = true

func _process(_delta) -> void:
	if on_floor and player_in_range and Input.is_action_just_pressed("e"):
		if collected:
			return
		if item == null:
			push_warning("Apple has no item assigned!")
			return
		collected = true
		player_ref.collect(item)
		$AnimationPlayer.play("fade")
		await get_tree().create_timer(0.3).timeout
		queue_free()

func _on_body_entered(body: Node) -> void:
	if body.has_method("collect"):
		player_in_range = true
		player_ref = body

func _on_body_exited(body: Node) -> void:
	if body.has_method("collect"):
		player_in_range = false
		player_ref = null
