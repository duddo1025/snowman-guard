class_name WarningBanner
extends Node2D
## 보스 경고 띠: 0.3초 동안 3번 깜빡이고, 보스가 착지하면 위아래로 갈라진다.

enum State { OFF, WAIT, SPLIT }

const SIZE := Vector2(640, 32)
const CENTER_Y := 78.0
const SPLIT_TIME := 0.25
const HOLD_TIME := 0.35
const LEAVE_TIME := 0.25

var state := State.OFF
var time := 0.0


func start() -> void:
	state = State.WAIT
	time = 0.0


func split() -> void:
	state = State.SPLIT
	time = 0.0


func stop() -> void:
	state = State.OFF


func _process(delta: float) -> void:
	time += delta
	if state == State.SPLIT and time > SPLIT_TIME + HOLD_TIME + LEAVE_TIME:
		stop()
	queue_redraw()


func _draw() -> void:
	match state:
		State.WAIT:
			if _is_lit():
				_draw_half(0, 0.0, 0.0)
				_draw_half(1, 0.0, 0.0)
		State.SPLIT:
			var gap := Config.WARNING_SPLIT / 2 * Easing.out_cubic(time / SPLIT_TIME)
			var leave := SIZE.x * Easing.in_quad((time - SPLIT_TIME - HOLD_TIME) / LEAVE_TIME)
			_draw_half(0, -gap, -leave)
			_draw_half(1, gap, leave)


## 켜짐-꺼짐을 3번 반복한 다음에는 계속 켜 둔다
func _is_lit() -> bool:
	if time >= Config.WARNING_BLINK_TIME:
		return true
	var step := Config.WARNING_BLINK_TIME / (Config.WARNING_BLINKS * 2)
	return int(time / step + 0.001) % 2 == 0


func _draw_half(index: int, dy: float, dx: float) -> void:
	var half := Vector2(SIZE.x, SIZE.y / 2)
	var at := Vector2(dx - 160, CENTER_Y - half.y + index * half.y + dy).round()
	draw_texture_rect_region(Art.BANNER, Rect2(at, half), Rect2(Vector2(0, index * half.y), half))
