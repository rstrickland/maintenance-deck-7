## AudioManager (Autoload)
## Handles ambient sound, music, and UI sound effects.
extends Node

var music_player: AudioStreamPlayer
var ambient_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer

var music_volume: float = 0.7
var sfx_volume: float = 0.8
var ambient_volume: float = 0.5

func _ready() -> void:
	# Create audio players
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	music_player.volume_db = linear_to_db(music_volume)
	add_child(music_player)

	ambient_player = AudioStreamPlayer.new()
	ambient_player.bus = "Master"
	ambient_player.volume_db = linear_to_db(ambient_volume)
	add_child(ambient_player)

	sfx_player = AudioStreamPlayer.new()
	sfx_player.bus = "Master"
	sfx_player.volume_db = linear_to_db(sfx_volume)
	add_child(sfx_player)

## Play a sound effect (one-shot)
func play_sfx(stream: AudioStream) -> void:
	if stream:
		sfx_player.stream = stream
		sfx_player.play()

## Play background music (looping)
func play_music(stream: AudioStream) -> void:
	if stream:
		music_player.stream = stream
		music_player.play()

## Stop music
func stop_music() -> void:
	music_player.stop()

## Play ambient sound (looping)
func play_ambient(stream: AudioStream) -> void:
	if stream:
		ambient_player.stream = stream
		ambient_player.play()

## Stop ambient
func stop_ambient() -> void:
	ambient_player.stop()

## Play a UI click sound (generated procedurally)
func play_ui_click() -> void:
	# Generate a simple click tone procedurally
	var sample_rate := 22050
	var duration := 0.05
	var samples := int(sample_rate * duration)
	var audio := AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_8_BITS
	audio.mix_rate = sample_rate
	audio.stereo = false
	var data := PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t := float(i) / sample_rate
		var value := sin(t * 800.0 * TAU) * (1.0 - t / duration)
		data[i] = int((value * 0.5 + 0.5) * 255)
	audio.data = data
	sfx_player.stream = audio
	sfx_player.play()

## Play a success chime (procedural)
func play_success() -> void:
	var sample_rate := 22050
	var duration := 0.3
	var samples := int(sample_rate * duration)
	var audio := AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_8_BITS
	audio.mix_rate = sample_rate
	audio.stereo = false
	var data := PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t := float(i) / sample_rate
		var freq := 440.0 if t < 0.15 else 660.0
		var value := sin(t * freq * TAU) * (1.0 - t / duration)
		data[i] = int((value * 0.5 + 0.5) * 255)
	audio.data = data
	sfx_player.stream = audio
	sfx_player.play()

## Generate and play ambient spaceship hum
func play_ship_ambient() -> void:
	var sample_rate := 22050
	var duration := 4.0
	var samples := int(sample_rate * duration)
	var audio := AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_8_BITS
	audio.mix_rate = sample_rate
	audio.stereo = false
	audio.loop_mode = AudioStreamWAV.LOOP_FORWARD
	audio.loop_begin = 0
	audio.loop_end = samples
	var data := PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t := float(i) / sample_rate
		# Low rumble + slight warble
		var value := sin(t * 55.0 * TAU) * 0.3
		value += sin(t * 82.5 * TAU) * 0.15
		value += sin(t * 40.0 * TAU + sin(t * 0.5 * TAU) * 0.5) * 0.2
		data[i] = int((value * 0.3 + 0.5) * 255)
	audio.data = data
	ambient_player.stream = audio
	ambient_player.volume_db = linear_to_db(0.15)
	ambient_player.play()
