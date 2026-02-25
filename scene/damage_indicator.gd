extends Node2D


func _ready():
	# This code creates an animation (Tween) to make the text float and fade
	var tween = get_tree().create_tween()
	
	# Move the text UP by 50 pixels over 1 second
	tween.tween_property(self, "position", position - Vector2(0, 50), 1.0)
	
	# Fade the text out over 1 second at the same time
	tween.parallel().tween_property($Label, "modulate:a", 0.0, 1.0)
	
	# Delete the text when the animation finishes
	tween.tween_callback(queue_free)

# The player or slime will call this to tell the text what number to show
func set_damage(amount: int):
	$Label.text = "-" + str(amount)
