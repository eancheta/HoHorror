extends VBoxContainer

@onready var title_label = $Label
@onready var description_label = $Label2

var tasks = [
	{
		"desc": "Find the Room Key"
	},
	{
		"desc": "Open the Room"
	},
	{
		"desc": "Find the Security Room"
	},
	{
		"desc": "Use the map to get a clue about the exit."
	},
	{
		"desc": "Find the Hammer"
	},
	{
		"desc": "Use the Hammer to destroy the planks"
	}
]

var current_task_index := 0

func _ready():
	show_task(current_task_index)

func show_task(index: int):
	if index < tasks.size():
		description_label.text = tasks[index]["desc"]
	else:
		title_label.text = "All tasks complete ✔"
		description_label.text = "You survived… for now."

func complete_current_task():
	current_task_index += 1
	show_task(current_task_index)
