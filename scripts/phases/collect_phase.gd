class_name CollectPhase
extends Phase
## 1단계: 떨어지는 눈을 받아 눈사람을 만든다.

const SPREAD := 140.0    # 화면 가운데에서 좌우로 이만큼 안에 눈이 내린다

var time_left := Config.COLLECT_TIME
var spawn_timer := 0.0


func _ready() -> void:
	player.can_move = true
	Sound.music("collect")
	hud.touch.set_buttons(true, false)
	hud.show_banner("눈을 모아 눈사람을 만들자!")


func _process(delta: float) -> void:
	time_left -= delta
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer += Config.FLAKE_INTERVAL
		_spawn_flake()
	hud.show_collect(time_left, snowman.snow, player)
	if time_left <= 0.0:
		set_process(false)
		finished.emit()


func _spawn_flake() -> void:
	var flake := Snowflake.new()
	var view := stage.camera.view_rect()
	flake.position = Vector2(view.get_center().x + randf_range(-SPREAD, SPREAD), view.position.y - 6)
	flake.player = player
	flake.caught.connect(snowman.add_snow)
	add_child(flake)
