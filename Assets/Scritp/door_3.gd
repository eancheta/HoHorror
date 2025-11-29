extends Node3D

# --- CONFIG ---
var open_duration: float = 10.0       # Seconds the door stays open
var open_distance: float = 3.0        # Distance within which player/NPC can open

# --- STATE ---
var opened = false

# --- EXPORTS ---
@export var door_hint: Label          
@export var player: Node3D            
@export var debug: bool = true        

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

# --- PHYSICS PROCESS (NEW: Auto-Detect NPC) ---
func _physics_process(delta: float) -> void:
	# If the door is already open, we don't need to check anything
	if opened:
		return

	# Check distance to all NPCs
	var npcs = get_tree().get_nodes_in_group("npc")
	for npc in npcs:
		var dist = global_position.distance_to(npc.global_position)
		if dist <= open_distance:
			if debug: print("[Door] NPC nearby. Opening.")
			open_door()
			return # Stop checking, we are opening

# --- INPUT HANDLER (Player Manual) ---
func _input(event: InputEvent) -> void:
	if not player or opened:
		return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo:
			if key_event.keycode == KEY_E:  
				var distance = global_transform.origin.distance_to(player.global_transform.origin)
				if distance <= open_distance:
					if debug:
						print("[Door] F pressed within range. Opening door.")
					open_door()

# --- DOOR LOGIC ---
func open_door() -> void:
	if opened:
		return
	opened = true
	if anim_player and anim_player.has_animation("open"):
		anim_player.play("open")
	if debug:
		print("[Door] Door opened.")
	await get_tree().create_timer(open_duration).timeout
	close_door()

func close_door() -> void:
	# SAFETY CHECK: Don't close if NPC is still nearby!
	var npcs = get_tree().get_nodes_in_group("npc")
	for npc in npcs:
		var dist = global_position.distance_to(npc.global_position)
		if dist <= open_distance:
			# NPC is still here. Wait 1 second and try closing again.
			if debug: print("[Door] NPC still here, waiting...")
			await get_tree().create_timer(1.0).timeout
			close_door()
			return

	if anim_player and anim_player.has_animation("open"):
		anim_player.play_backwards("open")
	if debug:
		print("[Door] Door closed.")
	opened = false
