extends Node3D

# --- CONFIG ---
@export var required_key: String = "KeyPickup"  # NAME MUST MATCH YOUR ITEM NAME EXACTLY
@export var open_duration: float = 4.0
@export var open_distance: float = 10.0
@export var locked_message: String = "Locked. I need a key."

# --- REFS ---
@export var door_hint: Label          # Optional: Drag your Label here
@export var player: Node3D            # Optional: Drag Player here (or let auto-find work)
@onready var anim_player = $AnimationPlayer

var opened = false

func _ready() -> void:
	# Auto-find player if not assigned
	if not player:
		player = get_tree().get_first_node_in_group("Player")
		# Fallback if you don't use groups, try to find by name in root
		if not player:
			player = get_tree().root.find_child("Player", true, false)

func _input(event: InputEvent) -> void:
	if not player or opened:
		return

	if event is InputEventKey:
		var key_event := event as InputEventKey
		# Check for E press
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_E:
			
			var dist = global_transform.origin.distance_to(player.global_transform.origin)
			
			if dist <= open_distance:
				check_key_and_open()

func check_key_and_open():
	# 1. Check if Player has the specific item
	if player.has_method("has_item") and player.has_item(required_key):
		open_door()
	else:
		# 2. Player does NOT have key
		print(locked_message)
		if door_hint:
			door_hint.text = locked_message
			door_hint.visible = true
			await get_tree().create_timer(2.0).timeout
			door_hint.visible = false

func open_door() -> void:
	opened = true
	print("Key used! Door opening.")
	
	if anim_player and anim_player.has_animation("open"):
		anim_player.play("open")
	
	await get_tree().create_timer(open_duration).timeout
	close_door()

func close_door() -> void:
	if anim_player and anim_player.has_animation("open"):
		anim_player.play_backwards("open")
	opened = false
