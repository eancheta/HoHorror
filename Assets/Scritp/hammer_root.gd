extends Node

# This expects the AnimationPlayer to be a direct child of THIS node
@onready var anim_player = $AnimationPlayer

func _unhandled_input(event):
	# Check if the event is a mouse button click
	if event is InputEventMouseButton:
		# Check if it is the LEFT button and if it is PRESSED down
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			anim_player.play("Using item")
