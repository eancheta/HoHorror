extends Node3D

@export var item_name: String = "hammer"

var player_in_range = null

func _ready():
	$Area3D.body_entered.connect(_on_body_entered)
	$Area3D.body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.name == "Player": # adjust if your player name differs
		player_in_range = body
		print("Player can pick up ", item_name)

func _on_body_exited(body):
	if body == player_in_range:
		player_in_range = null

func _process(delta):
	if player_in_range and Input.is_action_just_pressed("Pickup"):
		player_in_range.pickup_item(item_name)
		queue_free()  # Remove from world


func _on_area_3d_body_entered(body: Node3D) -> void:
	pass # Replace with function body.


func _on_area_3d_body_exited(body: Node3D) -> void:
	pass # Replace with function body.
