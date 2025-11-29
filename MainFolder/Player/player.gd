extends CharacterBody3D

# ================================
# --- CONFIG: MOVEMENT ---
# ================================
const SPEED = 4.0
const SPRINT_SPEED = 7.0
const SPRINT_DURATION = 3.0
const SPRINT_RECOVERY_RATE = 3.0
const SLOWDOWN_SPEED = 2.0
const GRAVITY = 9.8

# Movement State
var sprint_timer = SPRINT_DURATION
var is_exhausted = false
var exhaust_timer = 0.0

# ================================
# --- CONFIG: CAMERA ---
# ================================
var sensitivity := 0.2
var x_rotation := 0.0
var mouse_delta := Vector2.ZERO

@onready var head = $Head
@onready var camera = $Head/Camera3D
@onready var hand_socket = $Head/Camera3D/HandSocket

# ================================
# --- INVENTORY SYSTEM ---
# ================================
var inventory := {
	1: null,
	2: null,
	3: null,
	4: null
}

var equipped_slot: int = -1
var equipped_item: Node3D = null

var item_scenes := {
	"Key": preload("res://Items/KeyRoot.tscn")
}

# ================================
# READY
# ================================
func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# ================================
# INPUT
# ================================
func _input(event):
	if event is InputEventMouseMotion:
		mouse_delta = event.relative

	if event.is_action_pressed("Equip Item 1"):
		_try_equip_from_slot(1)

	if event.is_action_pressed("Equip Item 2"):
		_try_equip_from_slot(2)

# ================================
# MOVEMENT
# ================================
func _physics_process(delta):
	# Mouse look
	if mouse_delta != Vector2.ZERO:
		rotate_y(deg_to_rad(-mouse_delta.x * sensitivity))
		x_rotation = clamp(x_rotation - mouse_delta.y * sensitivity, -90, 90)
		head.rotation_degrees.x = x_rotation
		mouse_delta = Vector2.ZERO

	# Movement
	var input_dir = Input.get_vector("Left", "Right", "Forward", "Backward")
	var direction = Vector3.ZERO

	var forward = -head.global_transform.basis.z
	forward.y = 0
	forward = forward.normalized()

	var right = head.global_transform.basis.x
	right.y = 0
	right = right.normalized()

	direction = (right * input_dir.x + forward * -input_dir.y).normalized()

	# Sprint system
	var is_sprinting = Input.is_action_pressed("Sprint") and sprint_timer > 0 and not is_exhausted

	if is_sprinting:
		sprint_timer -= delta
	else:
		sprint_timer += SPRINT_RECOVERY_RATE * delta

	sprint_timer = clamp(sprint_timer, 0, SPRINT_DURATION)

	if sprint_timer <= 0 and not is_exhausted:
		is_exhausted = true
		exhaust_timer = SPRINT_DURATION

	if is_exhausted:
		exhaust_timer -= delta
		if exhaust_timer <= 0:
			is_exhausted = false

	var current_speed = SPEED
	if is_sprinting:
		current_speed = SPRINT_SPEED
	elif is_exhausted:
		current_speed = SLOWDOWN_SPEED

	if direction != Vector3.ZERO:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	move_and_slide()

# ================================
# INVENTORY FUNCTIONS
# ================================

func has_item(item_name: String) -> bool:
	for slot in inventory:
		if inventory[slot] == item_name:
			return true
	return false


func remove_item(item_name: String) -> void:
	for slot in inventory:
		if inventory[slot] == item_name:
			inventory[slot] = null

			# If equipped, unequip it
			if equipped_slot == slot:
				unequip_item()

			print("[Inventory] Removed: ", item_name)
			return


func pickup_item(item_name: String):
	for slot in inventory:
		if inventory[slot] == null:
			inventory[slot] = item_name
			print("Picked up ", item_name, " → Slot ", slot)
			return
	print("Inventory full!")


func _try_equip_from_slot(slot: int):
	var item_name = inventory[slot]
	if item_name == null:
		return

	if equipped_slot == slot:
		unequip_item()  # toggle off
	else:
		equip_item(item_name, slot)


func equip_item(item_name: String, slot: int):
	unequip_item()

	if not item_scenes.has(item_name):
		print("ERROR: Scene missing for ", item_name)
		return

	equipped_item = item_scenes[item_name].instantiate()
	hand_socket.add_child(equipped_item)
	equipped_item.position = Vector3.ZERO
	equipped_item.rotation = Vector3.ZERO

	equipped_slot = slot
	print("Equipped ", item_name)


func unequip_item():
	if equipped_item:
		equipped_item.queue_free()

	equipped_item = null
	equipped_slot = -1
