extends CharacterBody2D

var damage_text = preload("res://scene/damage_indicator.tscn")

@export var itemRes: InvItem # MAKE SURE TO DRAG THE SLIME.TRES HERE IN INSPECTOR
@onready var slime_visual = $slime_collectable

var speed = 50 
var health = 100
var dead = false

# Combat variables
var slime_damage = 15
var can_attack = true
var player_in_attack_zone = false

# Loot variables
var player_in_collect_range = false
var player_ref = null 

func _ready() -> void:
	dead = false
	$HealthBar.max_value = health
	$HealthBar.value = health
	# Hide loot and disable its collision at the start
	slime_visual.visible = false
	$slime_collect_area/CollisionShape2D.disabled = true
	
func _physics_process(delta):
	if !dead:
		# --- CHASE LOGIC ---
		if player_ref and not player_in_attack_zone:
			var direction = (player_ref.global_position - global_position).normalized()
			velocity = direction * speed
			$AnimatedSprite2D.play("move")
			
		elif player_ref and player_in_attack_zone:
			velocity = Vector2.ZERO
			$AnimatedSprite2D.play("idle") 
			
		else:
			velocity = Vector2.ZERO
			$AnimatedSprite2D.play("idle")
			
		move_and_slide()

		# --- ATTACK LOGIC ---
		if player_in_attack_zone and can_attack:
			deal_damage_to_player()
	
	else:
		# --- NEW: LOOT PICKUP LOGIC ---
		# This part runs ONLY when the slime is dead
		if player_in_collect_range:
			if Input.is_action_just_pressed("e"): # Matches your key name
				collect_slime_item()

func take_dmg(damage_taken):
	health = health - damage_taken
	$HealthBar.value = health
	
	var text_instance = damage_text.instantiate()
	get_tree().current_scene.add_child(text_instance)
	text_instance.global_position = global_position
	text_instance.set_damage(damage_taken)
	
	if health <= 0 and !dead:
		death()

func deal_damage_to_player():
	if player_ref:
		player_ref.take_damage(slime_damage)
		can_attack = false
		await get_tree().create_timer(1.5).timeout 
		can_attack = true

func death():
	dead = true
	# Stop the slime from moving
	velocity = Vector2.ZERO
	$HealthBar.visible = false
	$AnimatedSprite2D.play("death")
	
	# Disable combat collisions so player can walk through
	$hitbox/CollisionShape2D.disabled = true
	$detection_area/CollisionShape2D.disabled = true
	$CollisionShape2D.disabled = true # This stops the "sticking" feeling
	
	await get_tree().create_timer(1).timeout
	$AnimatedSprite2D.visible = false
	drop_slime()

# --- LOOT FUNCTIONS ---

func drop_slime():
	slime_visual.visible = true
	$slime_collect_area/CollisionShape2D.disabled = false
	
	# Wait 5 seconds, then delete if not picked up
	await get_tree().create_timer(5.0).timeout
	if is_instance_valid(self):
		queue_free()
	
func collect_slime_item():
	# Check if we have the player and the item resource
	if player_ref != null and itemRes != null:
		player_ref.collect(itemRes)
		queue_free() # Remove the slime loot from the world
	else:
		print("ERROR: itemRes is empty in Inspector or Player lost")

# --- SIGNAL CONNECTIONS ---

func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player_ref = body

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body.has_method("player") and !player_in_collect_range:
		player_ref = null

func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_attack_zone = true

func _on_attack_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_attack_zone = false

func _on_slime_collect_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_collect_range = true
		player_ref = body 

func _on_slime_collect_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_collect_range = false

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.has_method("arrow_deal_dmg"):
		take_dmg(30)
