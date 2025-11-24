extends Node3D

var player_near = false
var opened = false
@onready var door_hint = get_node("/root/Hospital_2/DoorHint")

func _process(delta):
	if player_near and not opened and Input.is_action_just_pressed("interact"):
		$AnimationPlayer.play("open")
		opened = true

func _on_area_3d_body_entered(body):
	if body.name == "Player":
		player_near = true

func _on_area_3d_body_exited(body):
	if body.name == "Player":
		player_near = false

func _on_Area3D_mouse_entered():
	door_hint.text = "Door ready to open"
	door_hint.visible = true

func _on_Area3D_mouse_exited():
	door_hint.visible = false
