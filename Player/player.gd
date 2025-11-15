extends CharacterBody3D

# ============================
# CONFIGURABLE OPTIONS
# ============================

const SPEED = 4.0                  # Normal walking speed
const SPRINT_SPEED = 9.0           # ← Change sprint speed here
const SPRINT_DURATION = 3.0        # ← How many seconds you can sprint continuously
const SPRINT_RECOVERY_RATE = 1.0   # ← How fast stamina recovers per second
const SLOWDOWN_SPEED = 2.0         # ← Movement speed when exhausted
const EXHAUST_DURATION = 3.0       # ← How many seconds player stays slowed after exhaustion
# ============================

const JUMP_VELOCITY = 4.5

var sprint_timer = SPRINT_DURATION
var is_exhausted = false
var exhaust_timer = 0.0   # Timer to control how long slowdown lasts


func _physics_process(delta: float) -> void:
	# ---------------------------------------
	# Handle Jump
	# ---------------------------------------
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# ---------------------------------------
	# Get player movement direction
	# ---------------------------------------
	var input_dir := Input.get_vector("Left", "Right", "Forward", "Backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	# ---------------------------------------
	# Sprint logic
	# ---------------------------------------
	var is_sprinting = Input.is_action_pressed("Sprint") and sprint_timer > 0 and not is_exhausted

	if is_sprinting:
		sprint_timer -= delta  # Reduce stamina while sprinting
	else:
		sprint_timer += SPRINT_RECOVERY_RATE * delta  # Recover stamina when not sprinting

	# Clamp sprint stamina between -1 and max
	sprint_timer = clamp(sprint_timer, -1.0, SPRINT_DURATION)

	# ---------------------------------------
	# Exhaustion trigger
	# ---------------------------------------
	if sprint_timer <= 0 and not is_exhausted:
		is_exhausted = true
		exhaust_timer = EXHAUST_DURATION  # ← Start slow-duration timer

	# ---------------------------------------
	# Exhaustion countdown
	# ---------------------------------------
	if is_exhausted:
		exhaust_timer -= delta
		if exhaust_timer <= 0:
			is_exhausted = false  # Done being exhausted

	# ---------------------------------------
	# Choose movement speed based on state
	# ---------------------------------------
	var current_speed = SPEED

	if is_exhausted:
		current_speed = SLOWDOWN_SPEED   # Slowed because player overused sprint
	elif is_sprinting:
		current_speed = SPRINT_SPEED     # Sprinting normally

	# ---------------------------------------
	# Apply movement
	# ---------------------------------------
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	move_and_slide()
