extends Node3D

# --- RESOURCES ---
# We preload the scene here so we can use it later
const SEE_MAP_SCENE = preload("res://MainFolder/Dialog/see_map.tscn")

# --- CONFIG ---      # Seconds the door stays open
var open_distance: float = 10.0        # Distance within which player can open

# --- STATE ---
var opened = false

# --- EXPORTS ---
@export var door_hint: Label          # Optional: assign a Label to show hints
@export var player: Node3D            # Optional: assign your player node
@export var debug: bool = true   
@export var tasks_ui: VBoxContainer = null     # Enable debug prints

@onready var anim_player = $AnimationPlayer

# --- HELPER: recursive name search ---
func find_node_recursive(root: Node, target_name: String) -> Node:
	if not root:
		return null
	if root.name == target_name:
		return root
	for child in root.get_children():
		if child and child is Node:
			var found = find_node_recursive(child, target_name)
			if found:
				return found
	return null

# --- READY ---
func _ready() -> void:
	if debug:
		print("[Door] ready on node:", get_path())
		print("[Door] anim_player found:", anim_player != null)

	if door_hint:
		door_hint.visible = false

	if not player:
		var scene_root := get_tree().get_current_scene()
		if scene_root:
			player = find_node_recursive(scene_root, "Player")
			if debug and player:
				print("[Door] player auto-detected:", player)
			elif debug:
				print("[Door] player NOT found in current_scene")

# --- INPUT HANDLER ---
func _input(event: InputEvent) -> void:
	if not player or opened:
		return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo:
			# Note: Your comment said F, but code checks KEY_E. Kept as KEY_E.
			if key_event.keycode == KEY_E:  
				var distance = global_transform.origin.distance_to(player.global_transform.origin)
				if distance <= open_distance:
					if debug:
						print("[Door] E pressed within range. Opening door.")
					open_door()
				elif debug:
					print("[Door] E pressed but player too far:", distance)

# --- DOOR LOGIC ---
func open_door() -> void:
	if opened:
		return
	opened = true
	
	if anim_player and anim_player.has_animation("open"):
		anim_player.play("open")
		
	if debug:
		print("[Door] Door opened.")

	# ---------------------------------------------------------
	# NEW LOGIC: Show See Map Scene for 12 Seconds
	# ---------------------------------------------------------
	if SEE_MAP_SCENE:
		var map_instance = SEE_MAP_SCENE.instantiate()
		
		# Add it to the current scene so it shows up on screen
		get_tree().current_scene.add_child(map_instance)
		
		if debug: print("[Door] Map displayed. Waiting 12 seconds...")

		# Create a temporary timer that waits 12 seconds
		await get_tree().create_timer(12.0).timeout
		
		# Remove the map instance
		if is_instance_valid(map_instance):
			map_instance.queue_free()
			if debug: print("[Door] Map removed.")
	# ---------------------------------------------------------

	# 🔥 ADVANCE TASK
	if tasks_ui and tasks_ui.has_method("complete_current_task"):
		tasks_ui.complete_current_task()
	else:
		# Fallback to group search if tasks_ui wasn't assigned manually
		_notify_task_update()
		
func _notify_task_update():
	# Get the task UI (it must be in group "TasksUI")
	var tasks_ui_list = get_tree().get_nodes_in_group("TasksUI")
	if tasks_ui_list.size() > 0:
		var tasks_ui_found = tasks_ui_list[0]
		if tasks_ui_found.has_method("complete_current_task"):
			tasks_ui_found.complete_current_task()
