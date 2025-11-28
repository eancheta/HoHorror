extends Node3D

# ================================
# --- Camera / Mouse Look ---
# ================================
var sensitivity := 0.2
var x_rotation := 0.0

# ================================
# --- Items / Inventory ---
# ================================
var equipped_item: Node3D = null

var inventory := {
	1: null,
	2: null,
	3: null,
	4: null
}

var item_scenes := {
	"Hammer": preload("res://Items/HammerRoot.tscn")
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
var crosshair: TextureRect  # Always-visible crosshair

# ================================
# --- Camera Bobbing ---
# ================================
var bob_timer := 0.0
var bob_speed := 8.0
var bob_amount := 0.07
var cam_base_y := 0.0

func _ready():
	camera = get_node_or_null("Camera3D")
	hand_socket = get_node_or_null("Camera3D/HandSocket")
	
	# --- Setup crosshair ---
	var player_node = get_parent()
	if player_node.has_node("CanvasLayer/HandCursor"):
		crosshair = player_node.get_node("CanvasLayer/HandCursor")
		crosshair.visible = true


		# Assign texture
		crosshair.texture = preload("res://Assets/Images/Circle.png")  # small PNG
	else:
		crosshair = null
		print("ERROR: HandCursor (crosshair) not found!")

	if camera:
		cam_base_y = camera.transform.origin.y


# ================================
# --- Input Handling ---
# ================================
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_action_pressed("Change POV"):
		mouse_delta = event.relative

	if event.is_action_pressed("Equip Item 1"):
		_try_equip_from_slot(1)
	if event.is_action_pressed("Equip Item 2"):
		_try_equip_from_slot(2)
	if event.is_action_pressed("Equip Item 3"):
		_try_equip_from_slot(3)
	if event.is_action_pressed("Equip Item 4"):
		_try_equip_from_slot(4)

# ================================
# --- Equip From Slot ---
# ================================
func _try_equip_from_slot(slot:int):
	var item_name = inventory[slot]
	if item_name == null:
		print("Slot ", slot, " is empty")
		return
	if equipped_item and equipped_item.name == item_name:
		unequip_item()
		return
	equip_item(item_name)

# ================================
# --- Frame Update ---
# ================================
func _process(delta):
	var player = get_parent() as CharacterBody3D
	if not player or not camera:
		return

	# --- Mouse look ---
	if mouse_delta != Vector2.ZERO:
		player.rotate_y(deg_to_rad(-mouse_delta.x * sensitivity))
		x_rotation = clamp(x_rotation - mouse_delta.y * sensitivity, -90, 90)
		camera.rotation_degrees.x = x_rotation
		mouse_delta = Vector2.ZERO

	# --- Camera bobbing ---
	var horizontal_speed = Vector3(player.velocity.x, 0, player.velocity.z).length()
	if horizontal_speed > 0.1:
		var is_sprinting = Input.is_action_pressed("Sprint")
		bob_timer += delta * bob_speed * (2 if is_sprinting else 1)
		var bob_offset = sin(bob_timer) * bob_amount
		var cam_transform = camera.transform
		cam_transform.origin.y = cam_base_y + bob_offset
		camera.transform = cam_transform
	else:
		bob_timer = 0.0
		var cam_transform = camera.transform
		cam_transform.origin.y = lerp(cam_transform.origin.y, cam_base_y, delta * 5.0)
		camera.transform = cam_transform

# ================================
# --- Pick Up Item ---
# ================================
func pickup_item(item_name:String):
	for slot in inventory.keys():
		if inventory[slot] == null:
			inventory[slot] = item_name
			print("Picked up ", item_name, " → Slot ", slot)
			return
	print("Inventory Full! Cannot pick up ", item_name)

# ================================
# --- Equip Item ---
# ================================
func equip_item(item_name: String):
	if item_name in item_scenes:
		if equipped_item:
			equipped_item.queue_free()
		equipped_item = item_scenes[item_name].instantiate()
		hand_socket.add_child(equipped_item)
		equipped_item.transform = Transform3D.IDENTITY
		equipped_item.scale = Vector3.ONE
		if item_name == "hammer":
			var t = equipped_item.transform
			t.origin.y -= 0.15
			equipped_item.transform = t
			equipped_item.rotation_degrees = Vector3(-10, 0, 0)
		print("Equipped: ", item_name)
	else:
		print("Error: Item not found in item_scenes")

# ================================
# --- Unequip Item ---
# ================================
func unequip_item():
	if equipped_item:
		print("Unequipped: ", equipped_item.name)
		equipped_item.queue_free()
		equipped_item = null
