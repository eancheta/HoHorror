extends Node3D

# --- CONFIG ---
var open_duration: float = 10.0       # Seconds the door stays open
var open_distance: float = 10.0        # Distance within which player/NPC can open

# --- STATE ---
var opened = false

# --- EXPORTS ---
@export var door_hint: Label          # Optional: assign a Label to show hints
@export var player: Node3D            # Optional: assign your player node
@export var debug: bool = true        # Enable debug prints

# --- NPC VARIABLES (New) ---
var npc_doctor: Node3D = null         # Variable to store the Doctor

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

	var scene_root := get_tree().get_current_scene()
	
	# 1. Find Player
	if not player and scene_root:
		player = find_node_recursive(scene_root, "Player")
		if debug:
			if player: print("[Door] Player auto-detected.")
			else: print("[Door] Player NOT found.")

	# 2. Find DOCTOR (New Logic)
	if scene_root:
		npc_doctor = find_node_recursive(scene_root, "DOCTOR")
		if debug and npc_doctor:
			print("[Door] DOCTOR NPC auto-detected.")

# --- PROCESS LOOP (New Logic for NPC) ---
func _process(delta: float) -> void:
	# If the door is already open or we haven't found the doctor, do nothing
	if opened or not npc_doctor:
		return

	# Check distance to Doctor
	var dist = global_transform.origin.distance_to(npc_doctor.global_transform.origin)
	
	# If Doctor is inside the "Open Distance", trigger the door
	if dist <= open_distance:
		if debug:
			print("[Door] Doctor is near (", dist, "). Opening.")
		open_door()

# --- INPUT HANDLER (For Human Player) ---
func _input(event: InputEvent) -> void:
	if not player or opened:
		return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo:
			if key_event.keycode == KEY_E:  # Correct constant in Godot 4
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
