extends Node2D

@onready var animation_player = $world2openingcutscene/AnimationPlayer
@onready var camera = $world2openingcutscene/Path2D/PathFollow2D/Camera2D

var is_opening_cut_scene = false

var has_player_entered = false 
var player = null

var is_path_following = false

func _physics_process(delta: float) -> void:
	if is_opening_cut_scene:
		var pathfollower = $world2openingcutscene/Path2D/PathFollow2D
		
		# --- NEW SKIP LOGIC ---
		# "ui_accept" is usually Enter, Space, or gamepad A button
		if Input.is_action_just_pressed("ui_accept"):
			print("Cutscene skipped!")
			cutsceneending()
			return # Stop processing the rest of the cutscene movement
		# ----------------------
		
		if is_path_following:
			pathfollower.progress_ratio += 0.001
			
			if pathfollower.progress_ratio >= 1:
				cutsceneending()
				

func _on_player_detection_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player = body
		if !has_player_entered:
			has_player_entered = true
			cutsceneopening()
	
	
func cutsceneopening():
	is_opening_cut_scene = true
	animation_player.play("cover_fade")

	# cutscene camera becomes the active one
	camera.make_current()

	is_path_following = true
	
	# --- FIX START ---
	# Don't change speed. Use the flag we created!
	if player:
		player.is_cutscene = true # Freezes player AND makes them invincible
	# --- FIX END ---


func cutsceneending():
	is_path_following = false
	is_opening_cut_scene = false
	
	# Stop the fade animation immediately so it doesn't get stuck
	animation_player.stop() 
	# Reset any fade effects (making the cover invisible manually if needed)
	# $world2openingcutscene/ColorRect.modulate.a = 0 

	# Player camera becomes the active one again
	if player:
		player.camera.make_current()
		player.is_cutscene = false # IMPORTANT: Unfreeze the player!

	$world2openingcutscene.visible = false
	$world2main.visible = true
	# We don't need player.speed = 100 anymore if you are using is_cutscene logic1
