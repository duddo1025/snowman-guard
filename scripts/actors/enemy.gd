class_name Enemy
extends Node2D
## 적의 공통 부분: 체력, 맞았을 때 반응(번쩍임, 납작해짐, 넉백).

signal died

const HURT_TIME := 0.12
const KNOCK_TIME := 0.16

var snowman: Snowman
var sprite: GameSprite
var hp := 10
var body_size := Vector2(12, 14)
var hit_power := 1.0          # 맞았을 때 효과의 세기
var knock_distance := 14.0
var flash_time := 0.08
var flash_color: Color = Palette.C.snow4
var hurt_left := 0.0
var knock_left := 0.0
var knock_direction := 0
var is_dead := false


func use_art(art: Dictionary) -> void:
	sprite = GameSprite.create(art)
	sprite.position.y = 1
	add_child(sprite)


func get_rect() -> Rect2:
	return Rect2(position - Vector2(body_size.x / 2, body_size.y), body_size)


func take_hit(at: Vector2, direction: int) -> void:
	if is_dead:
		return
	hp -= Config.SNOWBALL_DAMAGE
	hurt_left = HURT_TIME
	knock_left = KNOCK_TIME
	knock_direction = direction
	Sound.play("hit")
	sprite.flash(flash_time, flash_color)
	Fx.current.hit(at, direction, Config.SNOWBALL_DAMAGE, hit_power)
	if hp <= 0:
		is_dead = true
		_on_killed()


## 넉백: 처음에 확 밀리고 점점 느려진다
func update_reaction(delta: float) -> void:
	hurt_left -= delta
	if knock_left > 0.0:
		var before := Easing.out_quad(1.0 - knock_left / KNOCK_TIME)
		knock_left -= delta
		var after := Easing.out_quad(1.0 - knock_left / KNOCK_TIME)
		position.x += knock_direction * knock_distance * (after - before)


func _on_killed() -> void:
	pass
