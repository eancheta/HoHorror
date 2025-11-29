extends Area3D
class_name EscapeArea

@export var task_ui: VBoxContainer = null
@export var task_index: int = 0

func _ready() -> void:
	self.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body == null:
		return
	if body.name != "Player":
		return
	
	print("[ESCAPE] Player entered trigger")

	if task_ui != null:
		if task_ui.current_task_index == task_index:
			task_ui.complete_current_task()
			print("[ESCAPE] Task #", task_index, " completed")
		else:
			print("[ESCAPE] Cannot complete task #", task_index, 
				  "Current task is #", task_ui.current_task_index)

	queue_free()  # optional


func _on_body_exited(body: Node3D) -> void:
	pass # Replace with function body.
