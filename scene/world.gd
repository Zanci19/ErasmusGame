extends Node2D

var stick_scene = preload("res://scene/stick_collectable.tscn") 
var slime_scene = preload("res://scene/slime.tscn")
var chest_scene = preload("res://scene/chest.tscn") 

# DEFINE YOUR MAP LIMITS HERE
var map_min_x = -400
var map_max_x = 400
var map_min_y = -300
var map_max_y = 300

func _ready():
	spawn_objects(7, stick_scene)
	spawn_objects(4, slime_scene)

func spawn_objects(amount, object_scene):
	for i in range(amount):
		# 1. Ask for a safe position
		var safe_position = get_valid_position()
		
		# 2. If we got Vector2.ZERO, it means we couldn't find a spot
		if safe_position == Vector2.ZERO:
			print("Could not find a spot for " + str(object_scene))
			continue # Skip this one
			
		# 3. Create the object at the safe spot
		var instance = object_scene.instantiate()
		instance.position = safe_position
		add_child(instance)

func get_valid_position():
	# We try 100 times to find a spot. If we fail 100 times, we give up so the game doesn't freeze.
	var max_attempts = 100
	
	for i in range(max_attempts):
		# 1. Pick a random spot
		var random_x = randf_range(map_min_x, map_max_x) 
		var random_y = randf_range(map_min_y, map_max_y)
		var test_position = Vector2(random_x, random_y)
		
		# 2. CHECK PHYSICS: Is there anything at this point?
		var space_state = get_world_2d().direct_space_state
		var query = PhysicsPointQueryParameters2D.new()
		query.position = test_position
		
		# This checks if the point is inside a collider (Wall, Water, etc.)
		var result = space_state.intersect_point(query)
		
		# 3. If result is empty (size 0), it means NO COLLISION found!
		if result.size() == 0:
			return test_position
			
	return Vector2.ZERO # Failed to find a spot
