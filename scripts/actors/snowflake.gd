class_name Snowflake
extends Node2D
## 1단계에서 떨어지는 눈송이. 플레이어에 닿으면 모인다.

signal caught

var player: Player
var speed := randf_range(Config.FLAKE_SPEED_MIN, Config.FLAKE_SPEED_MAX)
var kind := randi() % 2
var age := randf() * 3.0


func _process(delta: float) -> void:
	age += delta
	position += Vector2(sin(age * 3.0) * 10.0, speed) * delta
	if player.get_rect().grow(5).has_point(position):
		Fx.current.particles.burst(position, 6, Particles.SNOW, 50.0)
		caught.emit()
		queue_free()
	elif position.y >= Config.GROUND_Y:
		Fx.current.particles.snow_puff(position, 0, 3, 25.0)
		queue_free()


func _draw() -> void:
	draw_texture_rect_region(Art.FLAKE, Rect2(-3, -4, 7, 9), Rect2(kind * 7, 0, 7, 9))
