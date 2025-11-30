extends CharacterBody3D

# ================================
# --- CONFIG: MOVEMENT ---
# ================================
const SPEED = 4.0
const SPRINT_SPEED = 7.0
const SPRINT_DURATION = 40.0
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

# ================================
# --- AUDIO ADDITIONS ---
# ================================
@onready var walk_sound = $WalkPlayer
@onready var sprint_sound = $SprintPlayer
@onready var exhaust_sound = $ExhaustPlayer

var footstep_timer := 0.0
const WALK_STEP_RATE := 0.5
const SPRINT_STEP_RATE := 0.3


# ================================
# READY
# ================================
func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# ================================
# --- INPUT ---
# ================================
func _input(event):
	if event is InputEventMouseMotion:
		mouse_delta = event.relative


# ================================
# --- MOVEMENT ---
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
		
		# Play exhaustion sound once
		exhaust_sound.play()

	if is_exhausted:
		exhaust_timer -= delta
		if exhaust_timer <= 0:
			is_exhausted = false

			# Stop exhaustion sound when recovered
			if exhaust_sound.playing:
				exhaust_sound.stop()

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
	# --- FOOTSTEP AUDIO SYSTEM ---
	# ================================
	var is_moving = direction != Vector3.ZERO
	footstep_timer -= delta

	if is_on_floor() and is_moving:
		# Sprint footsteps
		if is_sprinting:
			if footstep_timer <= 0:
				sprint_sound.play()
				footstep_timer = SPRINT_STEP_RATE

		# Normal walking footsteps
		elif not is_exhausted:
			if footstep_timer <= 0:
				walk_sound.play()
				footstep_timer = WALK_STEP_RATE

	else:
		# Reset when not moving
		footstep_timer = 0

		# Stop walking sound
		if walk_sound.playing:
			walk_sound.stop()

		# Stop sprinting sound
		if sprint_sound.playing:
			sprint_sound.stop()
