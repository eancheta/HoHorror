extends Node3D

var sensitivity = 0.2

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_action_pressed("Hold Right-Mouse Button"):
		get_parent().rotate_y(deg_to_rad(-event.relative.x * sensitivity))
		rotate_x(deg_to_rad(-event.relative.y * sensitivity))
		rotation.x = clamp(rotation.x, deg_to_rad(-90), deg_to_rad(90))
