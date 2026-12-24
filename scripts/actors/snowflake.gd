class_name Snowflake
extends Node2D
## 1단계에서 떨어지는 눈송이. 플레이어에 닿으면 모인다.

signal caught

var player: Player
var speed := randf_range(Config.FLAKE_SPEED_MIN, Config.FLAKE_SPEED_MAX)


func _process(delta: float) -> void:
	position.y += speed * delta
	if player.get_rect().grow(3).has_point(position):
		caught.emit()
		queue_free()
	elif position.y >= Config.GROUND_Y:
		queue_free()


func _draw() -> void:
	draw_rect(Rect2(-3, -3, 6, 6), Palette.C.snow3)
