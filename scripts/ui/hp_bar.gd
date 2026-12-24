class_name HpBar
extends Node2D
## 눈사람 체력 막대.

const SIZE := Vector2(100, 6)

var ratio := 1.0


func set_ratio(value: float) -> void:
	if value != ratio:
		ratio = value
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Palette.C.night0)
	var color: Color = Palette.C.blue2 if ratio > 0.3 else Palette.C.fire2
	draw_rect(Rect2(1, 1, roundf((SIZE.x - 2) * ratio), SIZE.y - 2), color)
