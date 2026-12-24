class_name Player
extends Node2D
## 플레이어: 좌우 이동과 눈덩이 던지기. position은 발 가운데다.

signal threw(from: Vector2, direction: int)

const SIZE := Vector2(12, 24)

var can_move := false
var can_throw := false
var facing := 1
var cooldown := 0.0


func reset() -> void:
	position = Vector2(110, Config.GROUND_Y)
	facing = 1
	cooldown = 0.0
	queue_redraw()


func get_rect() -> Rect2:
	return Rect2(position - Vector2(SIZE.x / 2, SIZE.y), SIZE)


func _process(delta: float) -> void:
	cooldown = maxf(cooldown - delta, 0.0)
	if can_move:
		_move(Input.get_axis("move_left", "move_right"), delta)
	if can_throw and cooldown <= 0.0 and Input.is_action_pressed("throw"):
		cooldown = Config.THROW_COOLDOWN
		threw.emit(position + Vector2(8 * facing, -9), facing)


func _move(axis: float, delta: float) -> void:
	if axis == 0.0:
		return
	var new_facing := 1 if axis > 0.0 else -1
	if new_facing != facing:
		facing = new_facing
		queue_redraw()
	position.x = clampf(position.x + axis * Config.PLAYER_SPEED * delta, 8, Config.SCREEN.x - 8)


func _draw() -> void:
	draw_rect(Rect2(-6, -14, 12, 14), Palette.C.fire1)
	draw_rect(Rect2(-5, -24, 10, 10), Palette.C.skin2)
	draw_rect(Rect2(2 if facing > 0 else -4, -20, 2, 3), Palette.C.night0)
