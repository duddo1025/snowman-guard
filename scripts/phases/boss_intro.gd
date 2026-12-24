class_name BossIntro
extends Node
## 보스 등장 순서: 경고 띠 깜빡임 -> 잠시 뒤 보스가 떨어진다.

signal ready_to_fall

var warning: WarningBanner
var time := 0.0


func _ready() -> void:
	warning.start()
	Sound.music("")
	Sound.play("warning")


func _process(delta: float) -> void:
	time += delta
	if time >= Config.BOSS_FALL_DELAY:
		set_process(false)
		ready_to_fall.emit()
