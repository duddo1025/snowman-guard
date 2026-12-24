class_name PlayerLook
extends Node2D
## 플레이어의 지금 상태에 맞는 그림을 고른다.

const LAND_TIME := 0.1
const THROW_ANIMS := { PlayerThrow.Step.WINDUP: "windup", PlayerThrow.Step.SMEAR: "smear", PlayerThrow.Step.FOLLOW: "follow" }
const STATE_ANIMS := {
	Player.State.IDLE: "idle", Player.State.CROUCH: "crouch", Player.State.RUN: "run", Player.State.SLIDE: "slide",
	Player.State.DASH: "dash", Player.State.HURT: "hurt", Player.State.STUN: "stun",
}

var player: Player
var sprite := GameSprite.create(Art.PLAYER)
var land_left := 0.0
var time := 0.0


func _ready() -> void:
	sprite.position.y = 1
	add_child(sprite)
	wear_outfit()


## 꾸미기에서 고른 모습으로 바꾼다
func wear_outfit() -> void:
	sprite.set_row(Outfit.row())


func landed() -> void:
	land_left = LAND_TIME


func _process(delta: float) -> void:
	land_left -= delta
	time += delta
	update_look()
	sprite.visible = player.invincible <= 0.0 or player.state == Player.State.STUN or int(time * 15) % 2 == 0
	queue_redraw()


func update_look() -> void:
	sprite.flip_h = player.facing < 0
	sprite.play(_pick())


func _pick() -> String:
	if player.is_busy():
		return STATE_ANIMS[player.state]
	if player.thrower.step != PlayerThrow.Step.NONE:
		return THROW_ANIMS[player.thrower.step]
	if player.cheering:
		return "cheer"
	if not player.on_floor:
		return "jump" if player.velocity.y < 0.0 else "fall"
	if land_left > 0.0:
		return "land"
	return STATE_ANIMS[player.state]


## 기절하면 머리 위로 별이 돈다
func _draw() -> void:
	if player.state != Player.State.STUN:
		return
	for i in 3:
		var a := time * 5.0 + i * TAU / 3
		draw_texture(Art.STAR, Vector2(cos(a) * 12 - 3, -32 + sin(a) * 4).round())
