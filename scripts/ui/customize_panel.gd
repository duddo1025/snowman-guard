class_name CustomizePanel
extends Node2D
## 꾸미기 창. 화살표를 누르거나, 방향키로 고르고 엔터로 시작한다.

signal changed
signal done

const PANEL := Rect2(12, 8, 296, 164)
const PREVIEW := Rect2(26, 44, 84, 80)
const START := Rect2(106, 136, 108, 28)
const ROW_X := 122.0
const ROW_Y := 42.0
const ROW_HEIGHT := 29.0
const ARROW_SIZE := Vector2(30, 27)
const RIGHT_ARROW_X := 268.0
const POSES := ["idle", "run", "cheer"]
const POSE_TIME := 1.6

var selected := 0
var time := 0.0
var preview := GameSprite.create(Art.PLAYER)
var values: Array[Label] = []


func _ready() -> void:
	_add_label("캐릭터 꾸미기", Rect2(PANEL.position + Vector2(0, 9), Vector2(PANEL.size.x, 16)))
	_add_label("시작!", Rect2(START.position + Vector2(0, 6), Vector2(START.size.x, 16)))
	for i in Outfit.PARTS.size():
		values.append(_add_label("", Rect2(ROW_X + 30, _row_y(i) + 5, RIGHT_ARROW_X - ROW_X - 30, 16)))
	preview.position = Vector2(PREVIEW.get_center().x, PREVIEW.end.y - 13)
	add_child(preview)
	_refresh()


func _process(delta: float) -> void:
	time += delta
	position.y = floorf((ScreenFit.size.y - Config.SCREEN.y) / 2)
	preview.play(POSES[int(time / POSE_TIME) % POSES.size()])


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_tap(event.position - Vector2(ScreenFit.side_space(), position.y))
	elif event.is_action_pressed("confirm"):
		_finish()
	elif event.is_action_pressed("move_left"):
		_change(selected, -1)
	elif event.is_action_pressed("move_right"):
		_change(selected, 1)
	elif event.is_action_pressed("ui_up"):
		_select(selected - 1)
	elif event.is_action_pressed("ui_down"):
		_select(selected + 1)


func _tap(at: Vector2) -> void:
	if START.has_point(at):
		_finish()
		return
	for i in Outfit.PARTS.size():
		if Rect2(Vector2(ROW_X, _row_y(i)), ARROW_SIZE).has_point(at):
			_change(i, -1)
		elif Rect2(Vector2(RIGHT_ARROW_X, _row_y(i)), ARROW_SIZE).has_point(at):
			_change(i, 1)


func _finish() -> void:
	Sound.play("ui_ok")
	set_process_unhandled_input(false)
	get_viewport().set_input_as_handled()
	done.emit()


func _select(index: int) -> void:
	Sound.play("ui_move", 0.8)
	selected = posmod(index, Outfit.PARTS.size())
	queue_redraw()


func _change(index: int, step: int) -> void:
	Sound.play("ui_move")
	selected = index
	Outfit.change(Outfit.PARTS[index], step)
	_refresh()
	changed.emit()


func _refresh() -> void:
	preview.set_row(Outfit.row())
	for i in values.size():
		var part: String = Outfit.PARTS[i]
		values[i].text = "%s: %s" % [Outfit.PART_NAMES[part], Outfit.choice_name(part)]
	queue_redraw()


func _row_y(index: int) -> float:
	return ROW_Y + index * ROW_HEIGHT


func _draw() -> void:
	_box(PANEL, "night2", "snow3")
	_box(PREVIEW, "night0", "night5")
	draw_rect(Rect2(PREVIEW.position + Vector2(2, PREVIEW.size.y - 14), Vector2(PREVIEW.size.x - 4, 12)), Palette.C.snow2)
	draw_rect(Rect2(PREVIEW.position + Vector2(2, PREVIEW.size.y - 14), Vector2(PREVIEW.size.x - 4, 2)), Palette.C.snow4)
	for i in Outfit.PARTS.size():
		var y := _row_y(i)
		_box(Rect2(ROW_X, y, RIGHT_ARROW_X + ARROW_SIZE.x - ROW_X, ARROW_SIZE.y), "night1", "fire4" if i == selected else "night4")
		_arrow(Vector2(ROW_X + 15, y + 13), -1)
		_arrow(Vector2(RIGHT_ARROW_X + 14, y + 13), 1)
	_box(START, "fire1", "fire5")


func _box(rect: Rect2, fill: String, line: String) -> void:
	draw_rect(rect, Palette.C[line])
	draw_rect(rect.grow(-2), Palette.C[fill])


func _arrow(center: Vector2, direction: int) -> void:
	for i in 6:
		draw_rect(Rect2(center.x + direction * (3 - i), center.y - i, 1, i * 2 + 1), Palette.C.fire5)


func _add_label(text: String, rect: Rect2) -> Label:
	var label := Hud._make_label(rect.position.y, Hud.FONT_SIZE)
	label.position = rect.position
	label.size = rect.size
	label.text = text
	add_child(label)
	return label
