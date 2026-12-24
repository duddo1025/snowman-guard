class_name Hud
extends CanvasLayer
## 화면 글자와 여러 표시를 모은 곳. 각 표시는 따로 파일이 있다.

const FONT_SIZE := 12       # 갈무리11 글꼴이 가장 또렷한 크기
const BANNER_TIME := 2.5

var status := _make_label(5, FONT_SIZE)
var banner := _make_label(44, FONT_SIZE)
var title := _make_label(3, FONT_SIZE * 2)
var subtitle := _make_label(27, FONT_SIZE)
var bars := HpBar.new()
var player_status := PlayerStatus.new()
var edges := EdgeAlerts.new()
var warning := WarningBanner.new()
var touch := TouchControls.new()
var banner_left := 0.0


## 시작·다시하기 입력인지 확인 (키보드, 마우스, 터치)
static func is_confirm(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		return event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	return event.is_action_pressed("confirm")


func _ready() -> void:
	for node: Node in [touch, edges, bars, player_status, status, banner, title, subtitle, warning]:
		add_child(node)
	clear()


func _process(delta: float) -> void:
	offset.x = ScreenFit.side_space()    # 가운데 320칸을 기준으로 놓는다
	if banner_left > 0.0:
		banner_left -= delta
		if banner_left <= 0.0:
			banner.text = ""


func clear() -> void:
	for label: Label in [status, banner, title, subtitle]:
		label.text = ""
	banner_left = 0.0
	bars.hide()
	player_status.hide()
	warning.stop()


func show_title(main_text: String, sub_text: String) -> void:
	clear()
	title.text = main_text
	subtitle.text = sub_text


func show_banner(text: String) -> void:
	banner.text = text
	banner_left = BANNER_TIME


func show_collect(seconds: float, snow: int, player: Player) -> void:
	status.text = "남은 시간 %d   모은 눈 %d" % [ceili(seconds), snow]
	player_status.show_player(player, false)


func show_defend(seconds: float, snowman: Snowman, player: Player, boss: Boss) -> void:
	var boss_alive := is_instance_valid(boss) and not boss.is_dead
	status.text = "" if boss_alive else "보스까지 %d" % maxi(ceili(seconds), 0)
	if seconds <= 0.0 and not boss_alive:
		status.text = ""
	bars.show_snowman(float(snowman.hp) / snowman.max_hp)
	bars.show_boss(float(boss.hp) / Config.BOSS_HP if boss_alive else 0.0)
	player_status.show_player(player, true)


static func _make_label(y: float, font_size: int) -> Label:
	var label := Label.new()
	label.position = Vector2(0, y)
	label.size = Vector2(Config.SCREEN.x, font_size + 4)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", Art.FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Palette.C.snow4)
	label.add_theme_color_override("font_outline_color", Palette.C.night0)
	label.add_theme_constant_override("outline_size", 4)
	return label
