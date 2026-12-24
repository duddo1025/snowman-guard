class_name RockSpawner
extends Node2D
## 가끔 돌멩이를 굴린다. 굴러오기 전에 화면 끝에서 느낌표로 알려준다.

var phase: DefendPhase
var wait := Config.ROCK_START_TIME
var warning_left := 0.0
var side := 1


func _process(delta: float) -> void:
	if warning_left > 0.0:
		warning_left -= delta
		if warning_left <= 0.0:
			phase.hud.edges.stop_alert()
			_roll()
		return
	wait -= delta
	if wait <= 0.0:
		wait = randf_range(Config.ROCK_INTERVAL_MIN, Config.ROCK_INTERVAL_MAX)
		warning_left = Config.ROCK_WARNING
		# 플레이어가 있는 쪽 바깥에서 굴러온다
		side = -1 if phase.player.position.x < Config.CENTER_X else 1
		Sound.play("alert")
		phase.hud.edges.start_alert(side)


func _roll() -> void:
	var rock := Rock.new()
	var camera := phase.stage.camera
	rock.position = Vector2(camera.position.x + side * (ScreenFit.size.x / 2 + 16), Config.GROUND_Y)
	rock.direction = -side
	rock.player = phase.player
	rock.snowman = phase.snowman
	add_child(rock)


func _exit_tree() -> void:
	phase.hud.edges.stop_alert()
