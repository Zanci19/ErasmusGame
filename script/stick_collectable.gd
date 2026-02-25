extends StaticBody2D

@export var item: InvItem
var player = null
var player_in_range = false

func _process(delta):
	# If player is close AND presses the button
	if player_in_range and Input.is_action_just_pressed("e"):
		playercollect()

func _on_interactable_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player = body
		player_in_range = true
		# We REMOVED the automatic playercollect() here!

func _on_interactable_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_range = false
		player = null

func playercollect():
	player.collect(item)
	queue_free()
