extends CharacterBody3D

# ================================
# --- Configurable Options ---
# ================================
const SPEED = 4.0
const SPRINT_SPEED = 9.0
const SPRINT_DURATION = 3.0
const SPRINT_RECOVERY_RATE = 1.0
const SLOWDOWN_SPEED = 2.0
const EXHAUST_DURATION = 3.0
const JUMP_VELOCITY = 4.5

# --- Sprint / exhaustion state ---
var sprint_timer = SPRINT_DURATION
var is_exhausted = false
var exhaust_timer = 0.0

# ================================
# --- Physics Process ---
# ================================
func _physics_process(delta: float) -> void:
	# --- Handle Jump ---
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# --- Get input vector ---
	var input_dir := Input.get_vector("Left", "Right", "Forward", "Backward")
	
	# --- Compute movement direction based on camera ---
	var direction := Vector3.ZERO  # Must exist in outer scope
	var head = get_node_or_null("Head/Camera3D")
	if head != null:
		# Camera forward vector
		var forward = -head.global_transform.basis.z
		forward.y = 0
		forward = forward.normalized()

		# Camera right vector
		var right = head.global_transform.basis.x
		right.y = 0
		right = right.normalized()

		# Multiply input by camera vectors
		# FIX: Flip input_dir.y to correct forward/backward movement
		direction = (right * input_dir.x + forward * -input_dir.y).normalized()
	else:
		push_error("Head/Camera3D not found; movement may be incorrect")

	# --- Sprint Logic ---
	var is_sprinting = Input.is_action_pressed("Sprint") and sprint_timer > 0 and not is_exhausted
	if is_sprinting:
		sprint_timer -= delta
	else:
		sprint_timer += SPRINT_RECOVERY_RATE * delta
	sprint_timer = clamp(sprint_timer, -1.0, SPRINT_DURATION)

	# --- Exhaustion ---
	if sprint_timer <= 0 and not is_exhausted:
		is_exhausted = true
		exhaust_timer = EXHAUST_DURATION
	if is_exhausted:
		exhaust_timer -= delta
		if exhaust_timer <= 0:
			is_exhausted = false

	# --- Determine speed based on state ---
	var current_speed = SPEED
	if is_exhausted:
		current_speed = SLOWDOWN_SPEED
	elif is_sprinting:
		current_speed = SPRINT_SPEED

	# --- Apply movement ---
	if direction != Vector3.ZERO:
		# Move in the calculated direction
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		# Gradually slow down when no input
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	# --- Move the character ---
	move_and_slide()
