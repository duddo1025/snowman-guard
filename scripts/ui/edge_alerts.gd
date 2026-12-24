class_name EdgeAlerts
extends Node2D
## 화면 양 끝 알림: 화면 밖에 적이 있으면 화살표, 돌멩이가 오면 느낌표.

var left := false
var right := false
var alert_side := 0
var time := 0.0


func show_arrows(on_left: bool, on_right: bool) -> void:
	left = on_left
	right = on_right


func start_alert(side: int) -> void:
	alert_side = side
	time = 0.0


func stop_alert() -> void:
	alert_side = 0


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var space := ScreenFit.side_space()
	var y := ScreenFit.size.y - 120
	var nudge := 1 if int(time * 4) % 2 == 0 else 0
	if left:
		draw_texture(Art.ARROW, Vector2(4 + nudge - space, y))
	if right:
		draw_texture_rect(Art.ARROW, Rect2(310 - nudge + space, y, -6, 9), false)
	if alert_side != 0 and int(time * 10) % 2 == 0:
		var x := 14 - space if alert_side < 0 else 301 + space
		draw_texture(Art.ALERT, Vector2(x, y))
