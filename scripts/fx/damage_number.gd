class_name DamageNumber
extends Label
## 튀어 올랐다가 사라지는 데미지 숫자.

const LIFE := 0.6

var age := 0.0
var origin := Vector2.ZERO
var drift := randf_range(-8, 8)


func start(at: Vector2, value: int, color: Color) -> void:
	text = str(value)
	origin = at - Vector2(20, 20)
	size = Vector2(40, 16)
	position = origin
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_theme_font_override("font", Art.FONT)
	add_theme_font_size_override("font_size", 12)
	add_theme_color_override("font_color", color)
	add_theme_color_override("font_outline_color", Palette.C.night0)
	add_theme_constant_override("outline_size", 4)


func _process(delta: float) -> void:
	age += delta
	var t := age / LIFE
	position = (origin + Vector2(drift * t, -20.0 * Easing.out_back(t * 1.6))).round()
	visible = t < 0.7 or int(age * 30) % 2 == 0   # 끝날 때 깜빡이며 사라진다
	if t >= 1.0:
		queue_free()
