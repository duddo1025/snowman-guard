class_name HpBar
extends Node2D
## 눈사람과 보스의 체력 막대. 줄어든 만큼은 잠깐 노랗게 남았다가 따라 줄어든다.

const SNOWMAN_RECT := Rect2(110, 20, 100, 7)
const BOSS_RECT := Rect2(90, 0, 140, 8)     # 높이는 화면 크기에 맞춰 정한다

var snowman_now := 1.0
var snowman_late := 1.0
var boss_now := 0.0
var boss_late := 0.0


func show_snowman(ratio: float) -> void:
	if not visible:
		snowman_late = ratio
		boss_late = 0.0
	show()
	snowman_now = ratio


func show_boss(ratio: float) -> void:
	boss_now = ratio


func _process(delta: float) -> void:
	snowman_late = Easing.approach(snowman_late, snowman_now, 4.0, delta)
	boss_late = Easing.approach(boss_late, boss_now, 4.0, delta)
	queue_redraw()


func _draw() -> void:
	_bar(SNOWMAN_RECT, snowman_now, snowman_late, "fire2" if snowman_now < 0.4 else "blue2", "snow4")
	if boss_now > 0.0:
		var rect := Rect2(Vector2(BOSS_RECT.position.x, ScreenFit.size.y - 16), BOSS_RECT.size)
		_bar(rect, minf(boss_now, boss_late), boss_late, "fire3", "fire5")


func _bar(rect: Rect2, now: float, late: float, color: String, shine: String) -> void:
	draw_rect(rect.grow(1), Palette.C.snow3)
	draw_rect(rect, Palette.C.night0)
	var inner := rect.grow(-1)
	draw_rect(Rect2(inner.position, Vector2(roundf(inner.size.x * late), inner.size.y)), Palette.C.fire4)
	var width := roundf(inner.size.x * now)
	draw_rect(Rect2(inner.position, Vector2(width, inner.size.y)), Palette.C[color])
	draw_rect(Rect2(inner.position, Vector2(width, 1)), Palette.C[shine])
