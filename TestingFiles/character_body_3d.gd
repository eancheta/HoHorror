extends CharacterBody3D

const LOCAL_LOOP_NAME := "WalkLoop"
const IMPORTED_NAME := "metarigAction"  # change if needed

func _ready():
	var source := _find_animation_provider($DOCTOR40)
	if source == null:
		push_error("No animation provider found under DOCTOR40.")
		return

	# DEBUG: print available animation names
	if source.has_method("get_animation_list"):
		var available: Array = source.get_animation_list()
		print("Available animations:", available)

	# try to get the imported animation
	var imported_anim: Animation = null
	if source.has_method("get_animation"):
		imported_anim = source.get_animation(IMPORTED_NAME)
	
	# fallback: first animation if named one not found
	if imported_anim == null and source.has_method("get_animation_list"):
		var list: Array = source.get_animation_list()
		if list.size() > 0:
			imported_anim = source.get_animation(list[0])
			print("Using first animation:", list[0])

	if imported_anim == null:
		push_warning("Couldn't find any imported animation.")
		return

	# duplicate and make it loop
	var loop_anim: Animation = imported_anim.duplicate(true) as Animation
	loop_anim.loop = true

	# create local AnimationPlayer under DOCTOR40
	var local_player := AnimationPlayer.new()
	local_player.name = "LocalAnimPlayer"
	$DOCTOR40.add_child(local_player)

	# add duplicated looping animation and play it
	local_player.add_animation(LOCAL_LOOP_NAME, loop_anim)
	local_player.play(LOCAL_LOOP_NAME)

	# keep NPC stationary
	velocity = Vector3.ZERO
	move_and_slide()

	# rotate model to face forward
	$DOCTOR40.look_at(global_transform.origin + Vector3.FORWARD, Vector3.UP)

func _physics_process(delta):
	velocity = Vector3.ZERO
	move_and_slide()

# recursively find an AnimationPlayer or any node exposing animation functions
func _find_animation_provider(parent: Node) -> Node:
	if parent == null:
		return null
	for child in parent.get_children():
		if typeof(child) == TYPE_OBJECT:
			if child is AnimationPlayer:
				return child
			if child.has_method("get_animation") and child.has_method("get_animation_list"):
				return child
			var res := _find_animation_provider(child)
			if res != null:
				return res
	return null
