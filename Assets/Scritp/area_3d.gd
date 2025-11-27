extends Area3D

func _on_area_entered(body):
	if body.is_in_group("player"):
		get_node("..").get_node("AnimationPlayer").play("open")
