extends CharacterBody3D

# ================================
# --- Configurable Options ---
# ================================
const SPEED = 4.0
const SPRINT_SPEED = 7.0
const SPRINT_DURATION = 3.0
const SPRINT_RECOVERY_RATE = 3.0
const SLOWDOWN_SPEED = 2.0

const FLOOR_BIAS = 0.3             # small downward stick
const MAX_DOWNWARD_VELOCITY = 2.0  # clamp Y to prevent flying

var GRAVITY = ProjectSettings.get_setting("physics/3d/default_gravity")

var sprint_timer = SPRINT_DURATION
var is_exhausted = false
var exhaust_timer = 0.0

# ================================
func _ready():
	# Snap to floor
	floor_snap_length = 0.5
	floor_max_angle = deg_to_rad(45)

# ================================
func _physics_process(delta: float) -> void:
	# --- Movement Input ---
	var input_dir = Input.get_vector("Left", "Right", "Forward", "Backward")
	var direction = Vector3.ZERO
	var head = get_node_or_null("Head/Camera3D")
	if head:
		var forward = -head.global_transform.basis.z
		forward.y = 0
		forward = forward.normalized()
		var right = head.global_transform.basis.x
		right.y = 0
		right = right.normalized()
		direction = (right * input_dir.x + forward * -input_dir.y).normalized()

	# --- Sprint Logic ---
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

	# --- Determine horizontal speed ---
	var current_speed = SPEED
	if is_exhausted:
		current_speed = SLOWDOWN_SPEED
	elif is_sprinting:
		current_speed = SPRINT_SPEED

	# --- Apply Horizontal Movement ---
	if direction != Vector3.ZERO:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	# --- Stick to floor ---
	if is_on_floor():
		velocity.y = -FLOOR_BIAS
		velocity.y = clamp(velocity.y, -MAX_DOWNWARD_VELOCITY, FLOOR_BIAS)
	else:
		velocity.y -= GRAVITY * delta

	# --- Minor horizontal nudge ---
	if direction != Vector3.ZERO and is_on_floor():
		velocity.x += direction.x * 0.05
		velocity.z += direction.z * 0.05

	# --- Debug Output ---
	if Engine.is_editor_hint():
		print("Vel Y:", velocity.y, "On Floor:", is_on_floor(), "Dir:", direction, "Sprinting:", is_sprinting)

	# --- Move Character ---
	move_and_slide()  # Godot 4: no arguments needed
