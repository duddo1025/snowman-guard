class_name CameraRig
extends Camera2D
## 카메라 규칙
## - camera-window: 가운데 칸 안에서는 움직이지 않는다
## - dual-forward-focus: 칸을 벗어난 쪽(가는 쪽)을 더 넓게 보여준다
## - platform-snapping: 높이는 발이 땅이나 발판에 닿았을 때만 바꾼다
## - 0.1초 전 플레이어 위치를 따라간다
## - 보스전에는 보스와 눈사람이 함께 보이는 자리로 옮긴다

const SHAKE_FADE := 0.86      # 한 프레임마다 흔들림이 남는 비율
const KICK_FADE := 0.72

var player: Player
var boss: Node2D              # 보스가 있을 때만 채워진다
var history: Array[Vector2] = []
var window_x := 0.0
var look_side := 0.0
var look_now := 0.0
var floor_y := Config.GROUND_Y
var base := Vector2.ZERO      # 흔들림을 뺀 카메라 위치
var shake_power := 0.0
var kick := Vector2.ZERO


func _ready() -> void:
	process_priority = 10     # 플레이어가 움직인 다음에 따라간다


func reset() -> void:
	boss = null
	history.clear()
	window_x = Config.CENTER_X - 34
	look_side = 0.0
	look_now = 0.0
	floor_y = Config.GROUND_Y
	base = Vector2(window_x, rest_y())
	shake_power = 0.0
	kick = Vector2.ZERO
	position = base


func shake(power: float) -> void:
	shake_power = maxf(shake_power, minf(power * Config.CAM_SHAKE, Config.CAM_SHAKE_MAX))


## 때린 방향으로 카메라를 툭 민다
func push(direction: Vector2) -> void:
	kick = (kick + direction * Config.CAM_SHAKE).limit_length(Config.CAM_SHAKE_MAX)


func view_rect() -> Rect2:
	return Rect2((position - ScreenFit.size / 2).floor(), ScreenFit.size)


## 땅에 서 있을 때의 카메라 높이. 화면 아래에 눈밭이 일정하게 보이게 한다.
func rest_y() -> float:
	return floorf(Config.GROUND_Y + Config.SNOW_HEIGHT - ScreenFit.size.y / 2)


func can_see(x: float, margin := 0.0) -> bool:
	return absf(x - position.x) <= ScreenFit.size.x / 2 + margin


func _process(delta: float) -> void:
	if delta > 0.0:
		_follow(delta)
	# 히트스톱으로 게임이 멈춰도 흔들림은 계속된다
	var shake_offset := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_power
	position = (base + kick + shake_offset).round()
	shake_power = shake_power * SHAKE_FADE if shake_power > 0.4 else 0.0
	kick = kick * KICK_FADE if kick.length() > 0.4 else Vector2.ZERO


func _follow(delta: float) -> void:
	var seen := _delayed_position(delta)
	if seen.x > window_x + Config.CAM_WINDOW:
		window_x = seen.x - Config.CAM_WINDOW
		look_side = 1.0
	elif seen.x < window_x - Config.CAM_WINDOW:
		window_x = seen.x + Config.CAM_WINDOW
		look_side = -1.0
	look_now = Easing.approach(look_now, look_side * Config.CAM_LOOK_AHEAD, 1.5, delta)
	var target_x := window_x + look_now
	if is_instance_valid(boss):
		target_x = _boss_view_x()
	if player.on_floor:
		floor_y = player.position.y
	var target_y := rest_y() - (Config.GROUND_Y - floor_y) * Config.CAM_HEIGHT
	var half := minf(ScreenFit.size.x, Config.WORLD_WIDTH) / 2
	target_x = clampf(target_x, half, Config.WORLD_WIDTH - half)
	var step := Easing.approach(base.x, target_x, Config.CAM_SPEED, delta) - base.x
	var limit := Config.CAM_MAX_SPEED * delta      # 보스가 나올 때 화면이 휙 돌지 않게 막는다
	base.x += clampf(step, -limit, limit)
	base.y = Easing.approach(base.y, target_y, Config.CAM_SPEED, delta)


func _delayed_position(delta: float) -> Vector2:
	history.append(player.position)
	var frames := maxi(roundi(Config.CAM_DELAY / delta), 0)
	while history.size() > frames + 1:
		history.pop_front()
	return history[0]


func _boss_view_x() -> float:
	var middle := (boss.position.x + Config.CENTER_X) / 2
	var room := ScreenFit.size.x / 2 - 24
	# 플레이어가 화면 밖으로 나가면 안 되므로 플레이어를 우선한다
	return clampf(middle, player.position.x - room, player.position.x + room)
