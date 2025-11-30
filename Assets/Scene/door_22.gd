extends Node3D

# --- CONFIG ---
var open_duration: float = 10.0       # Seconds the door stays open
var open_distance: float = 1.5        # Distance within which player can open

# --- STATE ---
var opened: bool = false

# --- EXPORTS ---
@export var door_hint: Label = null
@export var player: Node3D = null
@export var task_title_label: Label = null   # the label that becomes "All tasks complete ✔"
@export var debug: bool = true

@onready var anim_player: AnimationPlayer = $AnimationPlayer

# --- HELPERS ---
func find_node_recursive(root: Node, target_name: String) -> Node:
	if not root:
		return null
	if String(root.name).to_lower() == target_name.to_lower():
		return root
	for child in root.get_children():
		if child and child is Node:
			var found = find_node_recursive(child, target_name)
			if found:
				return found
	return null

func find_label_with_text_fragment(root: Node, fragment: String) -> Label:
	if not root:
		return null
	if root is Label:
		var lab := root as Label
		if lab.text.to_lower().findn(fragment.to_lower()) != -1:
			return lab
	for child in root.get_children():
		var found = find_label_with_text_fragment(child, fragment)
		if found:
			return found
	return null

# --- READY ---
func _ready() -> void:
	if debug:
		print("[Door] _ready on", get_path())

	set_process_input(true)

	# Auto-find player
	if not player:
		var root := get_tree().get_current_scene()
		if root:
			player = find_node_recursive(root, "Player")
			if not player:
				player = find_node_recursive(root, "CharacterBody3D")

	if debug:
		print("[Door] player ->", player)

	# Auto-find task title label
	if not task_title_label:
		var root := get_tree().get_current_scene()
		if root:
			task_title_label = find_label_with_text_fragment(root, "all tasks")
			if not task_title_label:
				task_title_label = find_label_with_text_fragment(root, "complete")

	if debug:
		print("[Door] task_title_label ->", task_title_label)
		if task_title_label:
			print("[Door] task_title_label text -> '", task_title_label.text, "'")

	if door_hint:
		door_hint.visible = false

# --- INPUT ---
func _input(event: InputEvent) -> void:
	if opened:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			_try_open()


# --- CHECKS AND OPEN ---
func _try_open() -> void:
	if debug:
		print("[Door] _try_open called")

	if not player:
		if debug:
			print("[Door] No player found.")
		return

	# ---- TASK CHECK ----
	var tasks_done := false

	if task_title_label:
		var txt := task_title_label.text.strip_edges().to_lower()

		if debug:
			print("[Door] Task label text ->", txt)

		if txt.findn("all tasks complete") != -1:
			tasks_done = true
		elif txt.findn("all tasks") != -1 and txt.findn("complete") != -1:
			tasks_done = true
		elif txt.findn("complete") != -1 and txt.findn("tasks") != -1:
			tasks_done = true
	else:
		if debug:
			print("[Door] task_title_label not set and not auto-found.")
		return

	if not tasks_done:
		if debug:
			print("[Door] Tasks NOT complete. Door locked.")
		if door_hint:
			door_hint.text = "Complete all tasks first."
			door_hint.visible = true
			await get_tree().create_timer(1.5).timeout
			door_hint.visible = false
		return

	# ---- DISTANCE CHECK ----
	var distance := global_transform.origin.distance_to(player.global_transform.origin)

	if debug:
		print("[Door] distance:", distance)

	if distance > open_distance:
		if debug:
			print("[Door] Too far.")
		if door_hint:
			door_hint.text = "Move closer."
			door_hint.visible = true
			await get_tree().create_timer(1.0).timeout
			door_hint.visible = false
		return

	# ---- OPEN DOOR ----
	if debug:
		print("[Door] Opening door.")
	open_door()

# --- DOOR LOGIC ---
func open_door() -> void:
	if opened:
		return

	opened = true

	# Play door open animation
	if anim_player and anim_player.has_animation("open"):
		anim_player.play("open")
	else:
		print("[Door] No 'open' animation found.")

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# --- SAFE SCENE TREE REFERENCE ---
	var tree := get_tree()
	if tree == null:
		tree = Engine.get_main_loop() as SceneTree
	if tree == null:
		printerr("[Door] ERROR: No SceneTree available.")
		return

	# Small delay
	await tree.create_timer(0.2).timeout

	# --- LOAD END STORY SCENE ---
	var end_story_instance: Node = null
	var end_story_scene := load("res://MainFolder/Dialog/end_story.tscn")

	if end_story_scene:
		end_story_instance = end_story_scene.instantiate()

		var parent := tree.get_current_scene()
		if parent == null:
			parent = tree.root
		parent.add_child(end_story_instance)

		print("[Door] End story scene displayed.")
	else:
		printerr("[Door] Could not load end_story scene.")

	# --- WAIT 50 SECONDS ---
	await tree.create_timer(50.0).timeout

	# Remove end story scene if still present
	if end_story_instance and end_story_instance.is_inside_tree():
		end_story_instance.queue_free()

	# --- CHANGE TO TITLE SCREEN ---
	var err := tree.change_scene_to_file("res://MainFolder/TitleScreen/title_screen.tscn")
	if err != OK:
		printerr("[Door] Failed to change scene: ", err)

	# After scene change, the door scene may be gone, so no further logic needed.



func close_door() -> void:
	if anim_player and anim_player.has_animation("open"):
		anim_player.play_backwards("open")

	opened = false
	if debug:
		print("[Door] Door closed.")
