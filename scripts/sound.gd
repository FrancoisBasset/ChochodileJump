extends Node

const FXS := {
	"land": preload("res://assets/audio/spring.wav"),
	"pick": preload("res://assets/audio/collect.wav"),
	"break": preload("res://assets/audio/crack.wav"),
	"fire": preload("res://assets/audio/fire.wav"),
	"lost": preload("res://assets/audio/lose.wav")
}
var song := AudioStreamPlayer.new()
var voices: Array[AudioStreamPlayer] = []
var slot := 0
var sfx_volume := 0.0

func _ready():
	song.stream = preload("res://assets/audio/theme.ogg")
	add_child(song)
	for n in 8:
		var voice := AudioStreamPlayer.new()
		voices.append(voice)
		add_child(voice)

func configure(settings: Dictionary, playing: bool, boosted: bool, paused: bool):
	if DisplayServer.get_name() == "headless":
		return
	sfx_volume = settings.sfx
	var target := 0.49 if playing else 0.34
	song.volume_db = linear_to_db(maxf(settings.music * target, 0.00001))
	song.pitch_scale = 1.08 if boosted else 1.0
	song.stream_paused = paused or settings.music == 0.0
	if not song.playing and not paused and settings.music > 0.0:
		song.play()

func play(key: String, pitch := 1.0, volume := 0.78):
	if sfx_volume <= 0.0:
		return
	var voice := voices[slot]
	slot = (slot + 1) % voices.size()
	voice.stream = FXS[key]
	voice.volume_db = linear_to_db(sfx_volume * volume)
	voice.pitch_scale = pitch
	voice.play()

func silence():
	song.stream_paused = false
	song.stop()
	for voice in voices:
		voice.stop()

func _exit_tree():
	silence()
