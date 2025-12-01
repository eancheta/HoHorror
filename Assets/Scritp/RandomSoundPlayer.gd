extends Node

# ================================
# --- CONFIG: RANDOM SOUNDS ---
# ================================
@export var sounds: Array[AudioStream] = []       # Drag your random Audio files here
@export var min_delay: float = 30.0
@export var max_delay: float = 500.0

@export var randomize_pitch := true
@export var pitch_min := 0.95
@export var pitch_max := 1.1

@export var randomize_volume := true
@export var volume_min_db := -6.0
@export var volume_max_db := 0.0

# ================================
# --- INTERNAL VARIABLES ---
# ================================
@onready var audio_player: AudioStreamPlayer = AudioStreamPlayer.new()
@onready var timer: Timer = Timer.new()

# ================================
# --- READY ---
# ================================
func _ready() -> void:
	randomize()
	print("[RandomSoundPlayer] _ready called")

	# Setup AudioStreamPlayer
	add_child(audio_player)
	audio_player.name = "RandomAudioPlayer"
	audio_player.bus = "Master"
	audio_player.autoplay = false
	audio_player.stream = null
	audio_player.volume_db = 0.0

	# Setup Timer
	add_child(timer)
	timer.name = "RandomSoundTimer"
	timer.wait_time = min_delay
	timer.one_shot = true
	timer.autostart = false
	timer.timeout.connect(_on_timer_timeout)

	# Connect finished signal
	audio_player.finished.connect(_on_random_finished)

	_start_random_timer()


# ================================
# --- RANDOM TIMER HELPER ---
# ================================
func _start_random_timer() -> void:
	if sounds.size() == 0:
		print("[RandomSoundPlayer] No sounds assigned!")
		timer.start(min_delay)
		return

	var delay = min_delay if max_delay <= min_delay else randf_range(min_delay, max_delay)
	print("[RandomSoundPlayer] Timer started for", delay, "seconds")
	timer.start(delay)


# ================================
# --- RANDOM SOUND PLAY ---
# ================================
func _on_timer_timeout() -> void:
	if sounds.size() == 0:
		_start_random_timer()
		return

	var idx = randi() % sounds.size()
	audio_player.stream = sounds[idx]

	# Randomize pitch
	if randomize_pitch:
		audio_player.pitch_scale = randf_range(pitch_min, pitch_max)

	# Randomize volume
	if randomize_volume:
		audio_player.volume_db = randf_range(volume_min_db, volume_max_db)

	print("[RandomSoundPlayer] Playing random sound:", audio_player.stream)

	audio_player.play()


# ================================
# --- RANDOM SOUND FINISHED ---
# ================================
func _on_random_finished() -> void:
	print("[RandomSoundPlayer] Random sound finished")
	_start_random_timer()
