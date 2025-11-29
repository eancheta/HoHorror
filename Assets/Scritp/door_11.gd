extends Node3D

# CONFIGURATION
@export var open_distance: float = 2.0
@export var door_hint: Label
@export var player: Node3D
@export var debug: bool = true
@export var tasks_ui: VBoxContainer = null

@onready var anim_player = $AnimationPlayer
var opened: bool = false

# ------------------------------------------------------
# RECURSIVE FIND FUNCTION (Auto-detect player)
# ------------------------------------------------------
func find_node_recursive(root: Node, target_name: String) -> Node:
	if not root:
		return null
	if root.name == target_name:
		return root
	for child in root.get_children():
		if child is Node:
			var found = find_node_recursive(child, target_name)
			if found:
				return found
	return null

# ------------------------------------------------------
# READY
# ------------------------------------------------------
func _ready() -> void:
	if door_hint:
		door_hint.visible = false

	if not player:
		var scene_root := get_tree().get_current_scene()
		if scene_root:
			player = find_node_recursive(scene_root, "Player")
			if debug:
				print("[Door] Auto-found player:", player)

# ------------------------------------------------------
# INPUT — Press E
# ------------------------------------------------------
func _input(event: InputEvent) -> void:
	if opened or not player:
		return

	if event is InputEventKey:
		var key_event := event as InputEventKey

		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_E:
			var distance := global_transform.origin.distance_to(player.global_transform.origin)

			if debug:
				print("[Door] E pressed, distance =", distance)

			if distance > open_distance:
				if debug:
					print("[Door] Too far:", distance)
				return

			# Must be equipped key
			if _player_has_equipped_key():
				if debug:
					print("[Door] Key EQUIPPED → opening door.")
				open_door()
			else:
				if debug:
					print("[Door] Key NOT equipped. Cannot open.")
					_print_player_inventory()
				_show_need_key_hint()

# ------------------------------------------------------
# CHECK EQUIPPED KEY ONLY
# ------------------------------------------------------
func _player_has_equipped_key() -> bool:
	# Make sure player has inventory + equipped slot
	if not ("inventory" in player and "equipped_slot" in player):
		return false

	var inv: Dictionary = player.inventory
	var slot: int = player.equipped_slot

	if not inv.has(slot):
		return false

	var item = inv[slot]

	# If stored as string
	if typeof(item) == TYPE_STRING:
		return item == "Key"

	# If stored as Node or resource
	if typeof(item) == TYPE_OBJECT and item != null:
		if str(item.name).findn("Key") != -1:
			return true
		if item.has_method("get") and item.get("item_name", "") == "Key":
			return true

	return false

# ------------------------------------------------------
# DEBUG
# ------------------------------------------------------
func _print_player_inventory() -> void:
	if not player:
		return

	print("\n[DEBUG INVENTORY]")
	if "inventory" in player:
		var inv: Dictionary = player.inventory
		print("Inventory:", inv)

	if "equipped_slot" in player:
		print("Equipped Slot:", player.equipped_slot)

	if "equipped_item" in player:
		print("Equipped Item:", player.equipped_item)

# ------------------------------------------------------
# UI HINT
# ------------------------------------------------------
func _show_need_key_hint() -> void:
	if door_hint:
		door_hint.text = "You need to EQUIP the key!"
		door_hint.visible = true
		await get_tree().create_timer(1.4).timeout
		door_hint.visible = false

# ------------------------------------------------------
# ANIMATION
# ------------------------------------------------------
func open_door() -> void:
	if opened:
		return

	opened = true

	if anim_player and anim_player.has_animation("open"):
		anim_player.play("open")

	if debug:
		print("[Door] OPENED")
	
		# 🔥 ADVANCE TASK
	if tasks_ui and tasks_ui.has_method("complete_current_task"):
		tasks_ui.complete_current_task()

func close_door() -> void:
	if anim_player and anim_player.has_animation("open"):
		anim_player.play_backwards("open")

	opened = false

	if debug:
		print("[Door] CLOSED")
		
func _notify_task_update():
	# Get the task UI (it must be in group "TasksUI")
	var tasks_ui_list = get_tree().get_nodes_in_group("TasksUI")
	if tasks_ui_list.size() > 0:
		var tasks_ui = tasks_ui_list[0]
		tasks_ui.complete_current_task()
