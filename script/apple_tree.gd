extends Node2D

var state = "no apples"
var player_in_area = false

var apple = preload("res://scene/apple_collectable.tscn")
var player = null

@export var item: InvItem

func _ready() -> void:
	if state == "no apples":
		$growth_timer.start()

func _process(delta):
	if state == "no apples":
		$AnimatedSprite2D.play("no_apples")
	if state == "apples":
		$AnimatedSprite2D.play("apples")
		if player_in_area:
			if Input.is_action_just_pressed("e"):
				drop_apple()
				state = "no apples"
				
func _on_pickable_area_body_entered(body):
	if body.has_method("player"):
		player_in_area = true
		player = body


func _on_pickable_area_body_exited(body):
	if body.has_method("player"):
		player_in_area = false


func _on_growth_timer_timeout() -> void:
	if state == "no apples":
		state = "apples"
		
func drop_apple():
	var apple_instance = apple.instantiate()
	apple_instance.global_position = $Marker2D.global_position

	# give the apple the InvItem so it knows what to add
	if apple_instance.has_method("set_item"):
		apple_instance.set_item(item)
	elif "item" in apple_instance:
		apple_instance.item = item
	else:
		push_warning("apple_collectable has no 'item' var or set_item() method!")

	get_parent().add_child(apple_instance)

	state = "no apples"
	await get_tree().create_timer(3).timeout
	$growth_timer.start()
