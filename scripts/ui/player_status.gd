class_name PlayerStatus
extends Node2D
## 왼쪽 위의 하트와 대시 표시.

var hearts := 0
var hearts_visible := false
var dash_ready := true


func show_player(player: Player, with_hearts: bool) -> void:
	show()
	position.x = -ScreenFit.side_space()
	hearts = player.hearts
	hearts_visible = with_hearts
	dash_ready = player.dash_wait <= 0.0
	queue_redraw()


func _draw() -> void:
	var size := Vector2(9, 9)
	draw_texture_rect_region(Art.ICON_DASH, Rect2(Vector2(6, 18 if hearts_visible else 6), size), Rect2(Vector2(0 if dash_ready else 9, 0), size))
	if hearts_visible:
		for i in Config.MAX_HEARTS:
			draw_texture_rect_region(Art.HEART, Rect2(Vector2(6 + i * 11, 6), size), Rect2(Vector2(0 if i < hearts else 9, 0), size))
