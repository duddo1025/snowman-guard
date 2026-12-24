class_name Snowball
extends Node2D
## 플레이어가 던진 눈덩이. 처음 닿은 몬스터 하나만 맞히고, 땅에 닿으면 사라진다.

var direction := 1
var fall_speed := 0.0
var monsters: Array[Monster]


func _process(delta: float) -> void:
	position.x += direction * Config.SNOWBALL_SPEED * delta
	fall_speed += Config.SNOWBALL_GRAVITY * delta
	position.y += fall_speed * delta
	var rect := Rect2(position - Vector2(3, 3), Vector2(6, 6))
	for monster in monsters:
		if rect.intersects(monster.get_rect()):
			monster.take_hit()
			queue_free()
			return
	if position.y >= Config.GROUND_Y:
		queue_free()


func _draw() -> void:
	draw_rect(Rect2(-2, -2, 4, 4), Palette.C.snow4)
