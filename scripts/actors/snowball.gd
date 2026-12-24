class_name Snowball
extends Node2D
## 던진 눈덩이. 처음 닿은 적 하나만 맞히고, 땅에 닿으면 부서진다.

var direction := 1
var fall_speed := -8.0
var enemies: Array[Enemy]


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	fall_speed += Config.SNOWBALL_GRAVITY * delta
	position += Vector2(direction * Config.SNOWBALL_SPEED, fall_speed) * delta
	Fx.current.particles.add(position, Vector2.ZERO, 0.15, 2, Particles.SNOW, 0.0)
	var rect := Rect2(position - Vector2(5, 3), Vector2(10, 6))
	for enemy in enemies:
		if rect.intersects(enemy.get_rect()):
			enemy.take_hit(position, direction)
			_break()
			return
	if position.y >= Config.GROUND_Y:
		_break()


func _break() -> void:
	Fx.current.particles.burst(position, 7, Particles.SNOW, 60.0)
	queue_free()


func _draw() -> void:
	draw_texture(Art.SNOWBALL, Vector2(-3, -3))
