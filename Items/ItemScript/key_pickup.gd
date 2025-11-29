extends Node3D
class_name KeyPickup

@export var item_name: String = "Key"
@export var pickup_distance: float = 20.0  # How far player can pick up
@export var max_pickup_angle: float = 60.0  # Degrees; how far off-center

# ✅ Exported reference to Task UI (VBoxContainer)
@export var task_ui: VBoxContainer = null

# ✅ Which task this key completes
@export var task_index: int = 0

# Reference to the player's camera
var player_camera: Camera3D = null

func _ready() -> void:
	# Connect Area3D signals
	$Area3D.body_entered.connect(_on_body_entered)
	$Area3D.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body == null:
		return
	if body.name == "Player":
		player_camera = body.get_node_or_null("Head/Camera3D")
		if player_camera:
			print("[DEBUG] Player entered pickup area. Camera found:", player_camera)
		else:
			print("[DEBUG] Player entered pickup area. WARNING: Camera NOT found!")

func _on_body_exited(body: Node) -> void:
	if body == null:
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

		# Check distance
		if distance > pickup_distance:
			print(">> Too far to pick up.")
			return

		# Check if looking at item
		var angle_deg: float = rad_to_deg(forward.angle_to(to_item.normalized()))
		if angle_deg > max_pickup_angle:
			print(">> Not looking at item enough.")
			return

		# Pickup item
		var player_node = player_camera.get_parent()
		if player_node != null and player_node.has_method("pickup_item"):
			player_node.pickup_item(item_name)
			print(">> SUCCESS: called pickup_item(", item_name, ")")

			# ✅ Complete the current task only if this is the correct task
			if task_ui != null:
				if task_ui.current_task_index == task_index:
					task_ui.complete_current_task()
					print(">> Task #", task_index, " completed!")
				else:
					print(">> Cannot complete task #", task_index, " yet. Current task is #", task_ui.current_task_index)

		else:
			print(">> Player node has no pickup_item() method")

		# Remove the key from the scene
		queue_free()
