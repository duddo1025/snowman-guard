class_name ScreenFit
extends Node
## 화면 채우기. 그림은 2배, 3배처럼 딱 떨어지게만 키우고,
## 남는 자리는 검은 테두리 대신 게임 세상을 더 넓게 보여줘서 채운다.

## 지금 보이는 칸 수. 가로 320, 세로 180보다 작아지지 않는다.
static var size := Config.SCREEN


func _ready() -> void:
	get_window().size_changed.connect(_fit)
	_fit()


func _fit() -> void:
	var window := get_window()
	var pixels := Vector2(window.size)
	var times := maxf(1.0, floorf(minf(pixels.x / Config.SCREEN.x, pixels.y / Config.SCREEN.y)))
	var next := (pixels / times).floor().max(Config.SCREEN)
	if next != size or window.content_scale_size != Vector2i(next):
		size = next
		window.content_scale_size = Vector2i(next)


## 가운데 320칸 바깥으로 한쪽에 남는 칸 수
static func side_space() -> float:
	return floorf((size.x - Config.SCREEN.x) / 2)
