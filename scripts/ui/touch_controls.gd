class_name TouchControls
extends Node2D
## 휴대폰 터치 버튼. 화면을 손가락으로 만지면 나타나고, 키보드를 쓰면 사라진다.
## 여러 손가락을 함께 쓸 수 있고, 누른 채 옆 버튼으로 밀어도 된다.

const CELL := Vector2(36, 36)
const REACH := 30.0          # 버튼 가운데에서 이만큼 안이면 눌린 것으로 본다
# 화면 아래 모서리에서 떨어진 칸 수. 왼쪽 둘은 왼쪽 끝, 나머지는 오른쪽 끝에서 잰다.
# 버튼 위치를 바꾸고 싶으면 여기 숫자만 고치면 된다. 순서는 touch.png의 그림 순서와 같다.
const ACTIONS := ["move_left", "move_right", "jump", "dash", "throw"]
const FROM_CORNER: Array[Vector2] = [Vector2(28, 40), Vector2(72, 40), Vector2(72, 40), Vector2(28, 84), Vector2(28, 40)]

var fingers := {}            # 손가락 번호 -> 위치
var held := {}               # 지금 눌린 동작
var playing := false
var with_throw := false
var using_touch := DisplayServer.is_touchscreen_available()


func set_buttons(on: bool, show_throw: bool) -> void:
	playing = on
	with_throw = show_throw
	_update_held()


## 화면 크기가 바뀌면 버튼도 다시 그린다
func _process(_delta: float) -> void:
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		using_touch = true
		if event.pressed:
			fingers[event.index] = event.position
		else:
			fingers.erase(event.index)
		_update_held()
	elif event is InputEventScreenDrag:
		fingers[event.index] = event.position
		_update_held()
	elif event is InputEventKey:
		using_touch = false
		queue_redraw()


## 다른 앱으로 나가면 손을 뗀 것으로 본다
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		fingers.clear()
		_update_held()


func _update_held() -> void:
	var now := {}
	if playing:
		for at: Vector2 in fingers.values():
			var index := _button_at(at)
			if index >= 0:
				now[ACTIONS[index]] = true
	for action: String in ACTIONS:
		if now.has(action) and not held.has(action):
			Input.action_press(action)
		elif held.has(action) and not now.has(action):
			Input.action_release(action)
	held = now
	queue_redraw()


func _button_at(at: Vector2) -> int:
	# 화면 둘레의 빈 테두리를 만져도 가장 가까운 화면 끝으로 친다
	var point := at.clamp(Vector2.ZERO, ScreenFit.size)
	var best := -1
	var best_distance := REACH
	for i in ACTIONS.size():
		var distance := point.distance_to(_center(i))
		if _is_shown(i) and distance < best_distance:
			best = i
			best_distance = distance
	return best


func _center(index: int) -> Vector2:
	var d := FROM_CORNER[index]
	return Vector2(d.x if index < 2 else ScreenFit.size.x - d.x, ScreenFit.size.y - d.y)


func _is_shown(index: int) -> bool:
	return with_throw or ACTIONS[index] != "throw"


func _draw() -> void:
	if not (playing and using_touch):
		return
	for i in ACTIONS.size():
		if _is_shown(i):
			var source := Rect2(Vector2(i, 1 if held.has(ACTIONS[i]) else 0) * CELL, CELL)
			draw_texture_rect_region(Art.TOUCH, Rect2(_center(i) - CELL / 2 - Vector2(ScreenFit.side_space(), 0), CELL), source)
