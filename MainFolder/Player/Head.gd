extends Node3D

# ================================
# --- Camera / Mouse Look ---
# ================================
var sensitivity := 0.2        # Mouse sensitivity
var x_rotation := 0.0         # Vertical rotation tracker (pitch)

# ================================
# --- Items / Inventory ---
# ================================
var equipped_item: Node3D = null
var item_scenes := {
	"hammer": preload("res://Items/HammerRoot.tscn")
}

# ================================
# --- Mouse Movement ---
# ================================
var mouse_delta := Vector2.ZERO

# ================================
# --- References ---
# ================================
var camera: Camera3D
var hand_socket: Node3D

func _ready():
	# Cache camera and hand socket references
	camera = get_node_or_null("Camera3D")
	if camera == null:
		push_error("Camera3D node not found! Check Player hierarchy.")

	hand_socket = get_node_or_null("Camera3D/HandSocket")
	if hand_socket == null:
		push_error("HandSocket node not found! Check Player hierarchy.")

# ================================
# --- Input Handling ---
# ================================
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_action_pressed("Change POV"):
		mouse_delta = event.relative

	if event.is_action_pressed("Equip Item 1"):
		print("DEBUG: Equip key pressed")
		equip_item("hammer")
	if event.is_action_pressed("Unequip Item 1"):
		print("DEBUG: Unequip key pressed")
		unequip_item()

# ================================
# --- Frame Update ---
# ================================
func _process(delta):
	if mouse_delta != Vector2.ZERO:
		# Rotate player (yaw) for horizontal mouse movement
		get_parent().rotate_y(deg_to_rad(-mouse_delta.x * sensitivity))

		# Rotate camera (pitch) for vertical mouse movement
		if camera != null:
			x_rotation = clamp(x_rotation - mouse_delta.y * sensitivity, -90, 90)
			camera.rotation_degrees.x = x_rotation

		# Reset mouse delta
		mouse_delta = Vector2.ZERO

# ================================
# --- Equip Item Function ---
# ================================
func equip_item(item_name: String):
	if item_name in item_scenes:
		# Remove currently equipped item
		if equipped_item:
			equipped_item.queue_free()
			print("DEBUG: Removed old item")

		# Instantiate new item and add it to HandSocket
		if hand_socket != null:
			equipped_item = item_scenes[item_name].instantiate()
			hand_socket.add_child(equipped_item)

			# Reset transform and scale
			equipped_item.transform = Transform3D.IDENTITY
			equipped_item.scale = Vector3.ONE

			# --- Specific adjustment for hammer ---
			if item_name == "hammer":
				var t = equipped_item.transform
				t.origin.y -= 0.15        # Lower hammer slightly
				equipped_item.transform = t
				equipped_item.rotation_degrees = Vector3(-10, 0, 0)  # Rotate hammer slightly

			# Debug information
			print("DEBUG: Instantiated item: ", equipped_item.name)
			print("DEBUG: HandSocket global position: ", hand_socket.global_transform.origin)
			print("DEBUG: Item global position: ", equipped_item.global_transform.origin)
			print("DEBUG: Item rotation: ", equipped_item.rotation_degrees)
			print("DEBUG: Item scale: ", equipped_item.scale)

			# Debug children
			for child in equipped_item.get_children():
				if child != null:
					print("   Name:", child.name, " Visible:", child.visible if "visible" in child else "N/A")
					if child is MeshInstance3D:
						print("      Mesh bounds: ", child.get_aabb())
		else:
			print("DEBUG: Cannot equip item; HandSocket is null")

# ================================
# --- Unequip Item Function ---
# ================================
func unequip_item():
	if equipped_item:
		equipped_item.queue_free()
		print("DEBUG: Item unequipped: ", equipped_item.name)
		equipped_item = null
