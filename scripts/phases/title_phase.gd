class_name TitlePhase
extends Phase
## 시작 화면. 누르면 시작한다. (아이폰은 한 번 눌러야 소리가 나온다)


func _ready() -> void:
	player.stop()
	Sound.music("title")
	snowman.show_sample()
	hud.show_title("눈사람 지키기", "눌러서 시작")


func _unhandled_input(event: InputEvent) -> void:
	if Hud.is_confirm(event):
		Sound.play("ui_ok")
		hud.clear()
		snowman.reset()
		get_viewport().set_input_as_handled()   # 같은 입력으로 꾸미기까지 넘기지 않게 한다
		Fx.current.particles.burst(snowman.position - Vector2(0, 24), 50, Particles.SNOW, 110.0)
		finished.emit()
