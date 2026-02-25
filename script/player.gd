extends CharacterBody2D

var damage_text = preload("res://scene/damage_indicator.tscn")

var is_cutscene = false

signal stick_collected
signal apple_collected
signal slime_collected

var health = 100
var speed = 100
var dead = false

var player_state

@export var inv: Inv

var bow_equiped = false
var bow_cooldown = true
var arrow = preload("res://scene/arrow.tscn")
var mouse_location_from_player = null

@onready var camera = $Camera2D

func _ready() -> void:
	# Hide the death screen when the game starts
	$death_screen.visible = false
	
	# Set up the player health bar
	$HUD/HealthBar.max_value = health
	$HUD/HealthBar.value = health

func _physics_process(delta):
	# --- NEW CUTSCENE CHECK ---
	if is_cutscene:
		velocity = Vector2.ZERO # Stop moving immediately
		$AnimatedSprite2D.play("idle") # Look relaxed
		move_and_slide() # Apply the stop
		return # Stop the function here (don't read input)
	# --------------------------

	# Your existing "dead" check should be here too
	if dead:
		return

	mouse_location_from_player = get_global_mouse_position() - self.position

	
	var direction = Input.get_vector("left","right","up","down")
	
	if direction.x == 0 and direction.y == 0:
		player_state = "idle"
	elif direction.x != 0 and direction.y != 0:
		player_state = "walking"
		
	velocity = direction * speed
	move_and_slide() 
	
	if Input.is_action_just_pressed("bow"):
		if bow_equiped:
			bow_equiped = false
		else:
			bow_equiped = true
	
	var mouse_pos = get_global_mouse_position()
	$Marker2D.look_at(mouse_pos)
	
	if Input.is_action_just_pressed("mouse_left_click") and bow_equiped and bow_cooldown:
		bow_cooldown = false
		var arrow_instance = arrow.instantiate()
		arrow_instance.rotation = $Marker2D.rotation
		arrow_instance.global_position = $Marker2D.global_position
		add_child(arrow_instance)
		
		await get_tree().create_timer(0.5).timeout
		bow_cooldown = true
	
	play_animation(direction)
	
func play_animation(dir):
	if !bow_equiped:
		if player_state == "idle":
			$AnimatedSprite2D.play("idle")
		if player_state == "walking":
			if dir.y == -1:
				$AnimatedSprite2D.play("w-walk")
			if dir.x == 1: 
				$AnimatedSprite2D.play("d-walk")
			if dir.y == 1:
				$AnimatedSprite2D.play("s-walk")
			if dir.x == -1:
				$AnimatedSprite2D.play("a-walk") 
			
			if dir.x > 0.5 and dir.y < -0.5:
				$AnimatedSprite2D.play("wd-walk")
			if dir.x > 0.5 and dir.y > 0.5:
				$AnimatedSprite2D.play("sd-walk")
			if dir.x < -0.5 and dir.y > -0.5:
				$AnimatedSprite2D.play("sa-walk")
			if dir.x < -0.5 and dir.y < -0.5:
				$AnimatedSprite2D.play("wa-walk")
	
	if bow_equiped:
		if mouse_location_from_player.x >= -25 and mouse_location_from_player.x <= 25 and mouse_location_from_player.y < 0:
			$AnimatedSprite2D.play("w-attack")
		if mouse_location_from_player.y >= -25 and mouse_location_from_player.y <= 25 and mouse_location_from_player.x > 0:
			$AnimatedSprite2D.play("d-attack")
		if mouse_location_from_player.x >= -25 and mouse_location_from_player.x <= 25 and mouse_location_from_player.y > 0:
			$AnimatedSprite2D.play("s-attack")
		if mouse_location_from_player.y >= -25 and mouse_location_from_player.y <= 25 and mouse_location_from_player.x < 0:
			$AnimatedSprite2D.play("a-attack")
		
		if mouse_location_from_player.x >= 25 and mouse_location_from_player.y <= -25:
			$AnimatedSprite2D.play("wd-attack")
		if mouse_location_from_player.y >= 0.5 and mouse_location_from_player.y >= 25:
			$AnimatedSprite2D.play("sd-attack")
		if mouse_location_from_player.x <= -0.5 and mouse_location_from_player.y >= 25:
			$AnimatedSprite2D.play("sa-attack")
		if mouse_location_from_player.x <= -25 and mouse_location_from_player.y <= -25:
			$AnimatedSprite2D.play("wa-attack")
	
func player():
	pass

func collect(item):
	inv.insert(item)
	print("Added to bag: ", item.name) # This will now print the actual name!
	
	if item.name == "Apple":
		emit_signal("apple_collected")
	elif item.name == "Stick":
		emit_signal("stick_collected")
	elif item.name == "Slime":
		emit_signal("slime_collected")
		
func take_damage(dmg):
	if dead or is_cutscene: 
		return 
	
	health -= dmg
	$HUD/HealthBar.value = health
	
	# --- SPAWN FLOATING TEXT ---
	var text_instance = damage_text.instantiate()
	get_tree().current_scene.add_child(text_instance)
	text_instance.global_position = global_position
	text_instance.set_damage(dmg)
	# ---------------------------
	
	if health <= 0:
		die()

func die():
	dead = true
	$AnimatedSprite2D.play("death") # Make sure your death animation is named exactly "death"
	
	# Wait for 1 second so the player can see the death animation finish
	await get_tree().create_timer(1.0).timeout 
	
	# Show the gray death screen
	$death_screen.visible = true


func _on_play_again_pressed() -> void:
	get_tree().reload_current_scene()
	



func _on_exit_pressed() -> void:
	get_tree().quit()
