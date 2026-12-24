class_name ResultPhase
extends Phase
## 결과 화면. 지켜냈으면 엔딩, 녹았으면 다시 도전.

const INPUT_LOCK := 1.2  # 눈덩이를 연타하다 엔딩을 넘기지 않도록 잠깐 막는 초

var age := 0.0


func _ready() -> void:
	player.can_move = false
	player.can_throw = false
	if snowman.hp > 0:
		hud.show_title("메리 크리스마스", "")
	else:
		hud.show_title("눈사람이 녹았어요", "눌러서 다시 도전")


func _process(delta: float) -> void:
	age += delta


func _unhandled_input(event: InputEvent) -> void:
	if age >= INPUT_LOCK and Hud.is_confirm(event):
		hud.clear()
		finished.emit()
