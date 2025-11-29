extends Node3D
class_name KeyPickup

@export var item_name: String = "Key"
@export var pickup_distance: float = 20.0
@export var max_pickup_angle: float = 60.0
@export var task_ui: VBoxContainer = null
@export var task_index: int = 0

# runtime references
var player_camera: Camera3D = null
var player_root: Node = null   # <--- store the Player root node here

func _ready() -> void:
	$Area3D.body_entered.connect(_on_body_entered)
	$Area3D.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if not body:
		return
	# body is the object that entered the Area (usually the Player root)
	# store it so we can call pickup_item on the correct node later
	if body.name == "Player":
		player_root = body
		player_camera = body.get_node_or_null("Head/Camera3D")
		if player_camera:
			print("[KEY] Player entered pickup area. Camera found:", player_camera)
		else:
			print("[KEY] Player entered pickup area. WARNING: Camera NOT found!")
	else:
		# not the player, ignore
		pass

func _on_body_exited(body: Node) -> void:
	if not body:
		return
	if body == player_root:
		print("[KEY] Player exited pickup area")
		player_root = null
		player_camera = null

func _process(delta: float) -> void:
	if not player_camera and not player_root:
		return

	# check interact pressed
	if Input.is_action_just_pressed("Interact"):
		# prefer player_camera for aiming checks, fall back to player_root if needed
		var camera_pos: Vector3
		var forward: Vector3
		if player_camera:
			camera_pos = player_camera.global_transform.origin
			forward = -player_camera.global_transform.basis.z
		elif player_root and player_root.has_node("Head/Camera3D"):
			var cam = player_root.get_node("Head/Camera3D")
			camera_pos = cam.global_transform.origin
			forward = -cam.global_transform.basis.z
		else:
			# cannot determine camera, abort
			print("[KEY] No camera available for pickup check.")
			return

		var item_pos: Vector3 = global_transform.origin
		var to_item: Vector3 = item_pos - camera_pos
		var distance: float = to_item.length()

		# distance check
		if distance > pickup_distance:
			print(">> Too far to pick up.")
			return

		# angle check
		var angle_deg: float = rad_to_deg(forward.angle_to(to_item.normalized()))
		if angle_deg > max_pickup_angle:
			print(">> Not looking at item enough.")
			return

		# OK — now find the correct Player node to call pickup_item on
		var caller = _resolve_player_for_pickup()
		if caller == null:
			print(">> ERROR: Could not find Player node to call pickup_item() on.")
			return

		# call pickup_item() on the resolved player node
		if caller.has_method("pickup_item"):
			caller.pickup_item(item_name)
			print(">> SUCCESS: called pickup_item(", item_name, ") on ", caller.get_path())
		else:
			print(">> ERROR: Resolved node does not have pickup_item()")

		# task handling (unchanged)
		if task_ui != null:
			if task_ui.current_task_index == task_index:
				task_ui.complete_current_task()
				print(">> Task #", task_index, " completed!")
			else:
				print(">> Cannot complete task #", task_index, " yet. Current task is #", task_ui.current_task_index)

		# remove the key from the scene
		queue_free()

# Helper: try to return the Player root node we should call pickup on.
func _resolve_player_for_pickup() -> Node:
	# 1) If we already have player_root from Area enter, use it
	if player_root != null:
		return player_root

	# 2) Try to climb from camera if available
	if player_camera:
		var node = player_camera
		# climb parents up to a few levels to find a node with pickup_item()
		for i in range(5):
			if node == null:
				break
			if node.has_method("pickup_item"):
				return node
			node = node.get_parent()
	# 3) As a last resort, search current scene for a node named "Player"
	var scene_root = get_tree().get_current_scene()
	if scene_root:
		var p = scene_root.get_node_or_null("Player")
		if p and p.has_method("pickup_item"):
			return p
	# 4) nothing found
	return null
