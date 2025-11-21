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

# Player inventory slots (null means empty)
var inventory := {
	1: null,
	2: null,
	3: null,
	4: null
}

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
	camera = get_node_or_null("Camera3D")
	hand_socket = get_node_or_null("Camera3D/HandSocket")

# ================================
# --- Input Handling ---
# ================================
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_action_pressed("Change POV"):
		mouse_delta = event.relative

	# Equip slot 1 → if inventory[1] has item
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

	# Toggle unequip if the same item is equipped
	if equipped_item and equipped_item.name == item_name:
		unequip_item()
		return

	equip_item(item_name)

# ================================
# --- Frame Update ---
# ================================
func _process(delta):
	if mouse_delta != Vector2.ZERO:
		get_parent().rotate_y(deg_to_rad(-mouse_delta.x * sensitivity))

		if camera:
			x_rotation = clamp(x_rotation - mouse_delta.y * sensitivity, -90, 90)
			camera.rotation_degrees.x = x_rotation

		mouse_delta = Vector2.ZERO

# ================================
# --- Pick Up Item Function ---
# ================================
func pickup_item(item_name:String):
	# Find empty slot
	for slot in inventory.keys():
		if inventory[slot] == null:
			inventory[slot] = item_name
			print("Picked up ", item_name, " → Slot ", slot)
			return

	print("Inventory Full! Cannot pick up ", item_name)

# ================================
# --- Equip Item Function ---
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
# --- Unequip Item Function ---
# ================================
func unequip_item():
	if equipped_item:
		print("Unequipped: ", equipped_item.name)
		equipped_item.queue_free()
		equipped_item = null
