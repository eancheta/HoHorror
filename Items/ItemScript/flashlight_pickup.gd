extends Node3D
class_name FlashlightPickup

@export var item_name: String = "Flashlight"
@export var pickup_distance: float = 20.0  # how far player can pick up
@export var max_pickup_angle: float = 60.0  # Degrees; how far off-center

var player_camera: Camera3D = null

func _ready() -> void:
	$Area3D.body_entered.connect(_on_body_entered)
	$Area3D.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node) -> void:
	if not body:
		return
	if body.name == "Player":
		player_camera = body.get_node_or_null("Head/Camera3D")
		if not player_camera:
			player_camera = body.get_node_or_null("Camera3D")

		if player_camera:
			print("[DEBUG] Player entered pickup area. Camera found:", player_camera)
		else:
			print("[DEBUG] Player entered pickup area. WARNING: Camera NOT found!")


func _on_body_exited(body: Node) -> void:
	if not body:
		return
	if body.name == "Player":
		print("[DEBUG] Player exited pickup area")
		player_camera = null


func _process(delta: float) -> void:
	if not player_camera:
		return

	if Input.is_action_just_pressed("Interact"):
		var camera_pos: Vector3 = player_camera.global_transform.origin
		var forward: Vector3 = -player_camera.global_transform.basis.z
		var item_pos: Vector3 = global_transform.origin
		var to_item: Vector3 = item_pos - camera_pos
		var distance: float = to_item.length()

		print("\n=== PICKUP ATTEMPT ===")
		print("Camera pos:", camera_pos, " Item pos:", item_pos, " Distance:", distance)

		# Check distance first
		if distance > pickup_distance:
			print(">> Too far to pick up.")
			return

		# Check if item is roughly in front of the player
		var dir_norm: Vector3 = to_item.normalized()
		var angle_deg: float = rad_to_deg(forward.angle_to(dir_norm))
		print(">> Angle to item:", angle_deg)
		if angle_deg > max_pickup_angle:
			print(">> Not looking at item enough.")
			return

		# Pickup item
		var player_node = player_camera.get_parent()
		if player_node != null and player_node.has_method("pickup_item"):
			print(">> SUCCESS: calling player's pickup_item(", item_name, ")")
			player_node.pickup_item(item_name)
		else:
			print(">> SUCCESS: player node has no pickup_item() method")
		queue_free()
