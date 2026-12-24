class_name ResultPhase
extends Phase
## 결과 화면. 지켜냈으면 엔딩, 녹았으면 다시 도전.

const INPUT_LOCK := 1.2  # 눈덩이를 연타하다 엔딩을 넘기지 않도록 잠깐 막는 초

var age := 0.0
var won := false


func _ready() -> void:
	won = snowman.hp > 0
	player.stop()
	hud.touch.set_buttons(false, false)
	if won:
		Sound.music("ending")
		player.cheering = true
		snowman.celebrate()
		stage.background.set_morning(true)
		hud.show_title("메리 크리스마스", "")
	else:
		Sound.music("")
		Sound.play("lose")
		hud.show_title("눈사람이 녹았어요", "눌러서 다시 도전")


func _process(delta: float) -> void:
	age += delta
	if won and randf() < 0.3:
		var view := stage.camera.view_rect()
		var from := Vector2(randf_range(view.position.x, view.end.x), view.position.y)
		Fx.current.particles.add(from, Vector2(randf_range(-15, 15), 20), 4.0, 3, ["fire5", "pink0", "green3", "fire2"], 14.0)


func _unhandled_input(event: InputEvent) -> void:
	if age >= INPUT_LOCK and Hud.is_confirm(event):
		hud.clear()
		finished.emit()
