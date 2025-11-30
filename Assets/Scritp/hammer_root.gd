extends Node3D

@onready var anim_player = $AnimationPlayer
@onready var hammer_area = $HammerArea

var can_swing := true
@export var swing_cooldown := 0.5  # seconds between swings

func _ready():
	var hammer_area = $HammerArea

	# Check if already connected
	var conn = false
	for c in hammer_area.body_entered.get_connections():
		if c.target == self and c.method_name == "_on_HammerArea_body_entered":
			conn = true
			break

	if not conn:
		hammer_area.body_entered.connect(Callable(self, "_on_HammerArea_body_entered"))

	print("HammerRoot ready. HammerArea connected:", hammer_area.body_entered.is_connected(Callable(self, "_on_HammerArea_body_entered")))



# Called from Head when player clicks "Use"
func _swing_hammer():
	if not can_swing:
		print("Hammer is on cooldown")
		return

	print("Swinging hammer!")
	can_swing = false
	anim_player.play("Using item")
	hammer_area.monitoring = true  # start detecting collisions
	# Wait for hit frame (adjust 0.2 to match animation)
	await get_tree().create_timer(0.2).timeout
	hammer_area.monitoring = false
	print("Hammer swing ended, hit window closed")
	# Cooldown before next swing
	await get_tree().create_timer(swing_cooldown).timeout
	can_swing = true
	print("Hammer ready again")

func _on_HammerArea_body_entered(body: Node) -> void:
	var target = body
	while target and not target.is_in_group("Plank"):
		target = target.get_parent()

	if target and target.is_in_group("Plank"):
		print("HammerArea detected plank:", target.name)
		if target.has_method("hit_by_hammer"):
			target.hit_by_hammer()
