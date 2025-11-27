extends CharacterBody3D

@export var speed := 3.0
@export var chase_speed := 6.0
@export var detection_range := 10.0
@export var roam_radius := 8.0

@export var player: Node3D        # Assign your Player node
@onready var nav = get_tree().get_first_node_in_group("nav")  # NavigationRegion3D

var target_position: Vector3
var is_chasing := false

func _ready():
	randomize()
	set_new_roam_point()

func _physics_process(delta):
	if not nav or not player:
		return

	var npc_pos = global_transform.origin
	var player_pos = player.global_transform.origin

	var distance = npc_pos.distance_to(player_pos)

	# --- CHASE MODE ---
	if distance < detection_range:
		is_chasing = true
		target_position = player_pos
	else:
		is_chasing = false

	# --- PATHFINDING ---
	var path = nav.get_simple_path(npc_pos, target_position)

	if path.size() > 1:
		var direction = (path[1] - npc_pos).normalized()

		if is_chasing:
			velocity = direction * chase_speed
		else:
			velocity = direction * speed

		move_and_slide()

	# --- REACHED ROAM POINT ---
	if not is_chasing and npc_pos.distance_to(target_position) < 1.5:
		set_new_roam_point()

	# --- DEBUG PRINT ---
	print("Chasing:", is_chasing, " Target:", target_position)

# --- RANDOM ROAM POINT ---
func set_new_roam_point():
	var origin = global_transform.origin
	var random_offset = Vector3(
		randf_range(-roam_radius, roam_radius),
		0,
		randf_range(-roam_radius, roam_radius)
	)
	target_position = origin + random_offset
