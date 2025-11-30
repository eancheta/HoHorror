extends Node3D

# CONFIGURATION
@export var open_distance: float = 5.0
@export var door_hint: Label
@export var player_head: Node3D  # <-- now reference the Head node
@export var debug: bool = true
@export var tasks_ui: VBoxContainer = null

@onready var anim_player = $AnimationPlayer
var opened: bool = false

# ------------------------------------------------------
# RECURSIVE FIND FUNCTION (Auto-detect player head)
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

	if not player_head:
		var scene_root := get_tree().get_current_scene()
		if scene_root:
			var player_node = find_node_recursive(scene_root, "Player")
			if player_node:
				player_head = player_node.get_node_or_null("Head")
				if debug:
					print("[Door] Auto-found player head:", player_head)

# ------------------------------------------------------
# INPUT — Press E
# ------------------------------------------------------
func _input(event: InputEvent) -> void:
	if opened or not player_head:
		return

	if event is InputEventKey:
		var key_event := event as InputEventKey

		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_E:
			var distance := global_transform.origin.distance_to(player_head.global_transform.origin)

			if debug:
				print("[Door] E pressed, distance =", distance)

			if distance > open_distance:
				if debug:
					print("[Door] Too far:", distance)
				return

			# Must be equipped key
			if _head_has_equipped_key():
				if debug:
					print("[Door] Key EQUIPPED → opening door.")
				open_door()
			else:
				if debug:
					print("[Door] Key NOT equipped. Cannot open.")
					_print_head_inventory()
				_show_need_key_hint()

# ------------------------------------------------------
# CHECK EQUIPPED KEY ONLY
# ------------------------------------------------------
func _head_has_equipped_key() -> bool:
	# Make sure Head has inventory + equipped_slot
	if not ("inventory" in player_head and "equipped_slot" in player_head):
		return false

	var inv: Dictionary = player_head.inventory
	var slot: int = player_head.equipped_slot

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
func _print_head_inventory() -> void:
	if not player_head:
		return

	print("\n[DEBUG INVENTORY] (Head)")
	if "inventory" in player_head:
		var inv: Dictionary = player_head.inventory
		print("Inventory:", inv)

	if "equipped_slot" in player_head:
		print("Equipped Slot:", player_head.equipped_slot)

	if "equipped_item" in player_head:
		print("Equipped Item:", player_head.equipped_item)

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
