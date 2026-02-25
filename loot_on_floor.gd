extends Area2D

# We will try the Inspector one last time for this, but if it doesn't work, 
# you can use the preload() trick we just used for the apple!
@export var item_data: InvItem 

var player_in_range = false
var player_ref = null

func _process(_delta):
	# If player is near AND presses "E"
	if player_in_range and Input.is_action_just_pressed("e"):
		if item_data != null:
			player_ref.collect(item_data)
			queue_free() # Delete from floor
		else:
			print("Error: item_data is empty!")

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_range = true
		player_ref = body

func _on_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_range = false
		player_ref = null
