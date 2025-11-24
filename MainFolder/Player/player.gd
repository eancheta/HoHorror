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

const STAIR_LIFT = 2.0      # upward boost for stairs
const FLOOR_BIAS = 0.3      # normal downward bias
const SPRINT_FLOOR_STICK = 10  # stronger downward stick while sprinting downhill

var GRAVITY = ProjectSettings.get_setting("physics/3d/default_gravity")

var sprint_timer = SPRINT_DURATION
var is_exhausted = false
var exhaust_timer = 0.0

func _physics_process(delta: float) -> void:
	# --- Jump ---
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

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

	# --- Gravity & Slope Handling ---
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		var floor_normal = get_floor_normal()
		var move_along_slope = direction - floor_normal * direction.dot(floor_normal)
		var uphill = move_along_slope.dot(Vector3.UP) > 0.01
		var downhill = move_along_slope.dot(Vector3.UP) < -0.01

		if direction != Vector3.ZERO:
			if uphill and velocity.y <= 0:
				velocity.y = STAIR_LIFT
			elif downhill:
				# Stick more strongly when sprinting downhill
				if Input.is_action_pressed("Sprint") and sprint_timer > 0 and not is_exhausted:
					velocity.y = -SPRINT_FLOOR_STICK
				else:
					velocity.y = -FLOOR_BIAS
			else:
				velocity.y = 0
		else:
			# No input, stick gently to floor
			velocity.y = -FLOOR_BIAS

	# --- Sprint Logic ---
	var is_sprinting = Input.is_action_pressed("Sprint") and sprint_timer > 0 and not is_exhausted
	if is_sprinting:
		sprint_timer -= delta
	else:
		sprint_timer += SPRINT_RECOVERY_RATE * delta
	sprint_timer = clamp(sprint_timer, 0, SPRINT_DURATION)

	if sprint_timer <= 0 and not is_exhausted:
		is_exhausted = true
		exhaust_timer = EXHAUST_DURATION
	if is_exhausted:
		exhaust_timer -= delta
		if exhaust_timer <= 0:
			is_exhausted = false

	# --- Speed Selection ---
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

	# --- Stair / Slope Fixes ---
	floor_snap_length = 0.5
	floor_max_angle = deg_to_rad(60)

	# --- Minor horizontal nudge to prevent sticking ---
	if direction != Vector3.ZERO and is_on_floor():
		velocity.x += direction.x * 0.05
		velocity.z += direction.z * 0.05

	# --- Physics ---
	move_and_slide()
