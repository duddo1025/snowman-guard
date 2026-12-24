class_name Hud
extends CanvasLayer
## 화면 글자와 눈사람 체력 막대.

const FONT := preload("res://assets/fonts/Galmuri11.ttf")
const FONT_SIZE := 12       # 갈무리11 글꼴이 가장 또렷한 크기
const BANNER_TIME := 2.5

var status := _make_label(8, FONT_SIZE)
var banner := _make_label(34, FONT_SIZE)
var title := _make_label(44, FONT_SIZE * 2)
var subtitle := _make_label(80, FONT_SIZE)
var hp_bar := HpBar.new()
var banner_left := 0.0


## 시작·다시하기 입력인지 확인 (키보드, 마우스, 터치)
static func is_confirm(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		return event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	return event.is_action_pressed("confirm")


func _ready() -> void:
	for node: Node in [status, banner, title, subtitle, hp_bar]:
		add_child(node)
	hp_bar.position = Vector2(110, 24)
	clear()


func _process(delta: float) -> void:
	if banner_left > 0.0:
		banner_left -= delta
		if banner_left <= 0.0:
			banner.text = ""


func clear() -> void:
	for label: Label in [status, banner, title, subtitle]:
		label.text = ""
	banner_left = 0.0
	hp_bar.hide()


func show_title(main_text: String, sub_text: String) -> void:
	clear()
	title.text = main_text
	subtitle.text = sub_text


func show_banner(text: String) -> void:
	banner.text = text
	banner_left = BANNER_TIME


func show_collect(seconds: float, snow: int) -> void:
	status.text = "남은 시간 %d   모은 눈 %d" % [ceili(seconds), snow]


func show_defend(seconds: float, hp: int, max_hp: int) -> void:
	status.text = "아침까지 %d" % ceili(seconds)
	hp_bar.show()
	hp_bar.set_ratio(float(hp) / max_hp)


static func _make_label(y: float, font_size: int) -> Label:
	var label := Label.new()
	label.position = Vector2(0, y)
	label.size = Vector2(Config.SCREEN.x, font_size + 4)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Palette.C.snow4)
	label.add_theme_color_override("font_shadow_color", Palette.C.night0)
	return label
