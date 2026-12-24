class_name Sound
extends Node
## 효과음과 배경 음악. 어디서든 Sound.play("jump"), Sound.music("boss")처럼 부른다.

const SFX := {
	"ui_move": preload("res://assets/audio/sfx/ui_move.wav"), "ui_ok": preload("res://assets/audio/sfx/ui_ok.wav"),
	"catch": preload("res://assets/audio/sfx/catch.wav"), "grow": preload("res://assets/audio/sfx/grow.wav"),
	"jump": preload("res://assets/audio/sfx/jump.wav"), "land": preload("res://assets/audio/sfx/land.wav"),
	"slide": preload("res://assets/audio/sfx/slide.wav"), "dash": preload("res://assets/audio/sfx/dash.wav"),
	"throw": preload("res://assets/audio/sfx/throw.wav"), "hit": preload("res://assets/audio/sfx/hit.wav"),
	"kill": preload("res://assets/audio/sfx/kill.wav"), "melt": preload("res://assets/audio/sfx/melt.wav"),
	"hurt": preload("res://assets/audio/sfx/hurt.wav"), "stun": preload("res://assets/audio/sfx/stun.wav"),
	"alert": preload("res://assets/audio/sfx/alert.wav"), "rock_break": preload("res://assets/audio/sfx/rock_break.wav"),
	"warning": preload("res://assets/audio/sfx/warning.wav"), "boss_jump": preload("res://assets/audio/sfx/boss_jump.wav"),
	"boss_land": preload("res://assets/audio/sfx/boss_land.wav"), "boss_die": preload("res://assets/audio/sfx/boss_die.wav"),
	"lose": preload("res://assets/audio/sfx/lose.wav"),
}
const MUSIC := {
	"title": preload("res://assets/audio/music/title.ogg"), "collect": preload("res://assets/audio/music/collect.ogg"),
	"defend": preload("res://assets/audio/music/defend.ogg"), "boss": preload("res://assets/audio/music/boss.ogg"),
	"ending": preload("res://assets/audio/music/ending.ogg"),
}
# 자주 나거나 가벼운 소리는 작게 (데시벨)
const QUIET := { "slide": -12.0, "land": -9.0, "throw": -8.0, "catch": -4.0, "jump": -6.0, "hit": -3.0, "ui_move": -6.0, "alert": -5.0, "warning": -3.0 }
const VOICES := 10             # 한꺼번에 낼 수 있는 효과음 수

static var current: Sound

var voices: Array[AudioStreamPlayer] = []
var next_voice := 0
var started_at := {}           # 소리 이름 -> 마지막으로 낸 때
var player := AudioStreamPlayer.new()
var song := ""


static func play(sound_name: String, pitch := 1.0) -> void:
	if current:
		current._play(sound_name, pitch)


## 같은 곡이면 이어서 틀고, 빈 글자면 음악을 끈다
static func music(song_name: String) -> void:
	if current:
		current._music(song_name)


func _ready() -> void:
	current = self
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		voices.append(voice)
		add_child(voice)
	player.volume_db = Config.MUSIC_VOLUME
	add_child(player)


func _play(sound_name: String, pitch: float) -> void:
	var now := Time.get_ticks_msec()
	if now - started_at.get(sound_name, -1000) < 40:
		return                 # 같은 소리가 한순간에 겹쳐 커지는 것을 막는다
	started_at[sound_name] = now
	var voice := voices[next_voice]
	next_voice = (next_voice + 1) % VOICES
	voice.stream = SFX[sound_name]
	voice.volume_db = Config.SFX_VOLUME + QUIET.get(sound_name, 0.0)
	voice.pitch_scale = pitch * randf_range(0.96, 1.04)
	voice.play()


func _music(song_name: String) -> void:
	if song_name == song:
		return
	song = song_name
	player.stop()
	if song != "":
		var stream: AudioStreamOggVorbis = MUSIC[song]
		stream.loop = true
		player.stream = stream
		player.play()
