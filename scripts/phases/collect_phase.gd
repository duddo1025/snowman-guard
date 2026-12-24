class_name CollectPhase
extends Phase
## 1단계: 떨어지는 눈을 받아 눈사람을 만든다.

var time_left := Config.COLLECT_TIME
var spawn_timer := 0.0


func _ready() -> void:
	player.can_move = true
	player.can_throw = false
	hud.show_banner("눈을 모아 눈사람을 만들자!")


func _process(delta: float) -> void:
	time_left -= delta
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer += Config.FLAKE_INTERVAL
		_spawn_flake()
	hud.show_collect(time_left, snowman.snow)
	if time_left <= 0.0:
		set_process(false)
		finished.emit()


func _spawn_flake() -> void:
	var flake := Snowflake.new()
	flake.position = Vector2(randf_range(16, Config.SCREEN.x - 16), 14)
	flake.player = player
	flake.caught.connect(snowman.add_snow)
	add_child(flake)
