class_name TitlePhase
extends Phase
## 시작 화면. 누르면 시작한다. (아이폰은 한 번 눌러야 소리가 나온다)


func _ready() -> void:
	player.can_move = false
	player.can_throw = false
	hud.show_title("눈사람 지키기", "눌러서 시작")


func _unhandled_input(event: InputEvent) -> void:
	if Hud.is_confirm(event):
		hud.clear()
		finished.emit()
