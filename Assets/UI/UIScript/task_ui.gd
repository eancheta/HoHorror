extends CanvasLayer

@onready var task_label = $TaskPanel/Panel/TaskLabel

var tasks = [
	"Find the key",
	"Enter the basement",
	"Unlock the metal door",
	"Escape the building"
]

var current_task_index := 0

func _ready():
	show_task(current_task_index)

func show_task(index: int):
	if index < tasks.size():
		task_label.text = tasks[index]
	else:
		task_label.text = "All tasks complete ✔"

func complete_current_task():
	current_task_index += 1
	show_task(current_task_index)
