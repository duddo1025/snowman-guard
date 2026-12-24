class_name PlayerThrow
extends Node
## 던지기 동작: 예비 동작 -> 스미어(이때 눈덩이가 나간다) -> 마무리

enum Step { NONE, WINDUP, SMEAR, FOLLOW }

var player: Player
var step := Step.NONE
var step_time := 0.0
var cooldown := 0.0


func cancel() -> void:
	step = Step.NONE


func _process(delta: float) -> void:
	cooldown -= delta
	step_time += delta
	match step:
		Step.NONE:
			if player.can_throw and cooldown <= 0.0 and not player.is_busy() and Input.is_action_pressed("throw"):
				cooldown = Config.THROW_COOLDOWN
				_go(Step.WINDUP)
		Step.WINDUP:
			if step_time >= Config.THROW_WINDUP:
				_go(Step.SMEAR)
				Sound.play("throw")
				player.threw.emit(player.position + Vector2(12 * player.facing, -13), player.facing)
		Step.SMEAR:
			if step_time >= Config.THROW_SMEAR:
				_go(Step.FOLLOW)
		Step.FOLLOW:
			if step_time >= Config.THROW_FOLLOW:
				_go(Step.NONE)


func _go(next: Step) -> void:
	step = next
	step_time = 0.0
