extends StaticBody2D

var player_in_range = false
var is_open = false

@export var possible_loot: Array[PackedScene]

func _ready():
	# Force the chest to start closed
	$AnimatedSprite2D.play("closed") 

func _process(_delta):
	# We rely on the signals below to know if the player is near!
	# We just check for the "e" key here.
	if player_in_range and Input.is_action_just_pressed("e") and !is_open:
		open_chest()

func open_chest():
	is_open = true
	print("chest was opened")
	$AnimatedSprite2D.play("opened") 
	
	await get_tree().create_timer(1).timeout 
	
	if possible_loot.size() > 0:
		var item_scene = possible_loot.pick_random()
		var item_instance = item_scene.instantiate()
		get_parent().add_child(item_instance)
		# Spawns item slightly below/above the chest
		item_instance.global_position = global_position + Vector2(0, 20)
	else:
		print("Error: No loot in Chest Inspector!")

func _on_interaction_area_body_entered(body):
	if body.has_method("player"):
		print("Player entered chest range")
		player_in_range = true

func _on_interaction_area_body_exited(body):
	if body.has_method("player"):
		print("Player left chest range")
		player_in_range = false
