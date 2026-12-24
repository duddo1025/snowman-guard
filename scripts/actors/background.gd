class_name Background
extends Node2D
## 배경 (지금은 임시 그림)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 320, 180), Palette.C.night1)
	draw_rect(Rect2(0, 110, 320, 40), Palette.C.night2)
	draw_rect(Rect2(0, Config.GROUND_Y, 320, 30), Palette.C.snow1)
	draw_rect(Rect2(0, Config.GROUND_Y, 320, 2), Palette.C.snow2)
