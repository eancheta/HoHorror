extends Node3D

# ================================
# --- Camera / Mouse Look ---
# ================================
var sensitivity := 0.2
var x_rotation := 0.0
var mouse_delta := Vector2.ZERO

# ================================
# --- Items / Inventory ---
# ================================
var equipped_item: Node3D = null
var equipped_slot: int = -1

var inventory := {
	1: null,
	2: null,
	3: null,
	4: null
}

var item_scenes := {
	"Hammer": preload("res://Items/HammerRoot.tscn"),
	"Flashlight": preload("res://Items/FlashlightRoot.tscn"),
	"Key": preload("res://Items/KeyRoot.tscn"),
	"LockPick": preload("res://Items/LockPickPickup.tscn")
}

# ================================
# --- References ---
# ================================
var camera: Camera3D
var hand_socket: Node3D
var crosshair: TextureRect

# ================================
# --- Camera Bobbing ---
# ================================
var bob_timer := 0.0
var bob_speed := 8.0
var bob_amount := 0.07
var cam_base_y := 0.0

# ================================
# --- Hammer hit detection ---
# ================================
var hammer_ray_length: float = 3.0  # How far the hammer can reach

# ================================
# --- Ready ---
# ================================
func _ready():
	camera = get_node_or_null("Camera3D")
	hand_socket = get_node_or_null("Camera3D/HandSocket")

	var player_node = get_parent()
	if player_node.has_node("CanvasLayer/HandCursor"):
		crosshair = player_node.get_node("CanvasLayer/HandCursor")
		crosshair.visible = true
		crosshair.texture = preload("res://Assets/Images/Circle.png")
	else:
		crosshair = null
		print("ERROR: No crosshair found!")

	if camera:
		cam_base_y = camera.transform.origin.y

# ================================
# --- Input ---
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
# --- Toggle Equip / Unequip ---
# ================================
func _try_equip_from_slot(slot:int):
	var item_name = inventory[slot]
	if item_name == null:
		print("Slot ", slot, " is empty")
		return

	if equipped_slot == slot:
		print("Toggling: Unequip slot ", slot)
		unequip_item()
		return

	print("Toggling: Equip slot ", slot)
	equip_item(item_name, slot)

# ================================
# --- Process ---
# ================================
func _process(delta):
	var player = get_parent() as CharacterBody3D
	if not player or not camera:
		return

	if mouse_delta != Vector2.ZERO:
		player.rotate_y(deg_to_rad(-mouse_delta.x * sensitivity))
		x_rotation = clamp(x_rotation - mouse_delta.y * sensitivity, -90, 90)
		camera.rotation_degrees.x = x_rotation
		mouse_delta = Vector2.ZERO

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

	if equipped_item and inventory[equipped_slot] == "Flashlight":
		var light_node = equipped_item.get_node_or_null("SpotLight3D")
		if light_node and Input.is_action_just_pressed("Use"):
			light_node.visible = !light_node.visible
			print("Flashlight toggled: ", light_node.visible)

	# ----------------------
	# Hammer attack / plank hit
	# ----------------------
	if equipped_item and inventory[equipped_slot] == "Hammer":
		if Input.is_action_just_pressed("Use"):
			print("Use pressed, attempting hammer swing")  # Debug
			if equipped_item.has_method("_swing_hammer"):
				equipped_item._swing_hammer()
				print("HammerRoot swing executed")  # Debug
			else:
				print("Error: equipped_item has no _swing_hammer() method")  # Debug

# ================================
# --- Pick Up Item ---
# ================================
func pickup_item(item_name:String):
	for slot in inventory.keys():
		if inventory[slot] == null:
			inventory[slot] = item_name
			print("Picked up ", item_name, " → Slot ", slot)
			return
	print("Inventory full! Cannot pick up ", item_name)

# ================================
# --- Equip Item ---
# ================================
func equip_item(item_name: String, slot:int):
	if not item_scenes.has(item_name):
		print("Error: Item not found: ", item_name)
		return

	if equipped_item:
		equipped_item.queue_free()

	equipped_item = item_scenes[item_name].instantiate()
	hand_socket.add_child(equipped_item)
	equipped_item.transform = Transform3D.IDENTITY
	equipped_item.scale = Vector3.ONE

	if item_name == "Hammer":
		var t = equipped_item.transform
		t.origin.y -= 0.1
		equipped_item.transform = t
		equipped_item.rotation_degrees = Vector3(-10, 0, 0)

	elif item_name == "Flashlight":
		var t = equipped_item.transform
		t.origin.y += 0.1
		t.origin.z += 0.3
		equipped_item.transform = t
		equipped_item.rotation_degrees = Vector3(0, 95, 0)

	elif item_name == "Key":
		var t = equipped_item.transform
		t.origin.y += 0.08
		t.origin.x += 0.10
		t.origin.z += 0.10
		equipped_item.transform = t
		equipped_item.rotation_degrees = Vector3(6.4, 80, -59.2)

	elif item_name == "LockPick":
		var t = equipped_item.transform
		t.origin.y += 0.08
		t.origin.x += 0.1
		t.origin.z += 0.1
		equipped_item.transform = t
		equipped_item.rotation_degrees = Vector3(6.4, 100, 92.8)

	equipped_slot = slot
	print("Equipped ", item_name, " from slot ", slot)

# ================================
# --- Unequip Item ---
# ================================
func unequip_item():
	if equipped_item:
		print("Unequipped slot ", equipped_slot)
		equipped_item.queue_free()
	equipped_item = null
	equipped_slot = -1
