extends Node3D

# --- CONFIG ---
var open_duration: float = 10.0       # Seconds the door stays open
var open_distance: float = 10.0        # Distance within which player can open

# --- STATE ---
var opened = false

# --- EXPORTS ---
@export var door_hint: Label          # Optional: assign a Label to show hints
@export var player: Node3D            # Optional: assign your player node
@export var debug: bool = true        # Enable debug prints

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
			# NOTE: You are checking for E, but your logs said F. 
			# I updated the logs to say E below to match the code.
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
	
	# Wait for duration then close
	await get_tree().create_timer(open_duration).timeout
	close_door()

func close_door() -> void:
	if anim_player and anim_player.has_animation("open"):
		anim_player.play_backwards("open")
	if debug:
		print("[Door] Door closed.")
	opened = false
