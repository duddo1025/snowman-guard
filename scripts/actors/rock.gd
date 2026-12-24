class_name Rock
extends Node2D
## 굴러오는 돌멩이. 플레이어가 맞으면 하트가 하나 줄고, 눈사람에 닿으면 부서진다.

const RADIUS := 9.0

var direction := 1
var player: Player
var snowman: Snowman
var sprite := GameSprite.create(Art.ROCK)
var dust_wait := 0.0


func _ready() -> void:
	sprite.position.y = 2
	sprite.flip_h = direction < 0
	add_child(sprite)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	var old_x := position.x
	position.x += direction * Config.ROCK_SPEED * delta
	dust_wait -= delta
	if dust_wait <= 0.0:
		dust_wait = 0.08
		Fx.current.particles.snow_puff(position, -direction, 2, 35.0)
	var body := Rect2(position - Vector2(RADIUS - 2, RADIUS * 2 - 3), Vector2(RADIUS * 2 - 4, RADIUS * 2 - 3))
	if body.intersects(player.get_rect().grow(-2)) and player.take_damage(position.x):
		_break()
		return
	var edge := snowman.position.x - direction * snowman.half_width()
	if (old_x - edge) * direction < 0.0 and (position.x - edge) * direction >= 0.0:
		_break()
	elif position.x < -40 or position.x > Config.WORLD_WIDTH + 40:
		queue_free()


func _break() -> void:
	Sound.play("rock_break")
	Fx.current.camera.shake(3.0)
	Fx.current.particles.burst(position - Vector2(0, 9), 16, Particles.STONE, 100.0)
	queue_free()
