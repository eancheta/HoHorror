extends Node3D
class_name HammerPickup

@export var item_name: String = "Hammer"
@export var pickup_distance: float = 20.0
@export var max_pickup_angle: float = 60.0
@export var task_ui: VBoxContainer = null
@export var task_index: int = 0

# runtime reference
var player_camera: Camera3D = null

func _ready() -> void:
	$Area3D.body_entered.connect(_on_body_entered)
	$Area3D.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if not body:
		return
	if body.name == "Player":
		# prefer Head node's camera
		player_camera = body.get_node_or_null("Head/Camera3D")
		if not player_camera:
			player_camera = body.get_node_or_null("Camera3D")

		if player_camera:
			print("[HAMMER] Player entered pickup area. Camera found:", player_camera)
		else:
			print("[HAMMER] Player entered pickup area. WARNING: Camera NOT found!")

func _on_body_exited(body: Node) -> void:
	if not body:
		return
	if body.name == "Player":
		print("[HAMMER] Player exited pickup area")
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

		print("\n=== HAMMER PICKUP ATTEMPT ===")
		print("Camera pos:", camera_pos, " Item pos:", item_pos, " Distance:", distance)

		# Distance check
		if distance > pickup_distance:
			print(">> Too far to pick up.")
			return

		# Angle check
		var angle_deg: float = rad_to_deg(forward.angle_to(to_item.normalized()))
		print(">> Angle to item:", angle_deg)
		if angle_deg > max_pickup_angle:
			print(">> Not looking at item enough.")
			return

		# Pickup item via Head node
		var head_node = player_camera.get_parent()
		if head_node != null and head_node.has_method("pickup_item"):
			print(">> SUCCESS: calling pickup_item(", item_name, ")")
			head_node.pickup_item(item_name)
		else:
			print(">> ERROR: Head node has no pickup_item() method")

		# Complete the task if applicable
		if task_ui != null:
			if task_ui.current_task_index == task_index:
				task_ui.complete_current_task()
				print(">> Task #", task_index, " completed!")
			else:
				print(">> Cannot complete task #", task_index, " yet. Current task is #", task_ui.current_task_index)

		# Remove the hammer from the scene
		queue_free()
