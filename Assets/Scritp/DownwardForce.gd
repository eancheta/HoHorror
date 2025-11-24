extends Area3D

@export var downward_force = 2.0

var players_inside = []

func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))
	connect("body_exited", Callable(self, "_on_body_exited"))

func _process(delta):
	for player in players_inside:
		if not player: 
			continue
		if player.is_class("CharacterBody3D"):
			# Force player to stick to floor
			if player.is_on_floor() == false:
				player.velocity.y = -downward_force
			else:
				player.velocity.y = 0

func _on_body_entered(body):
	if body.is_class("CharacterBody3D"):
		players_inside.append(body)
		body.set_meta("downhill_assist", true)
		print("Downhill assist ON")

func _on_body_exited(body):
	if body.is_class("CharacterBody3D"):
		players_inside.erase(body)
		body.set_meta("downhill_assist", false)
		print("Downhill assist OFF")
