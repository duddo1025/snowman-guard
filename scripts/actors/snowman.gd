class_name Snowman
extends Node2D
## 눈사람: 모은 눈의 양이 크기와 체력이 된다. position은 바닥 가운데다.

# 크기 단계별 너비와 높이: 없음, 작음, 중간, 큼
const SIZES: Array[Vector2] = [Vector2.ZERO, Vector2(18, 22), Vector2(26, 34), Vector2(34, 46)]

var snow := 0
var hp := 0
var max_hp := 0
var stage := 0
var flash := 0.0


func reset() -> void:
	position = Vector2(Config.CENTER_X, Config.GROUND_Y)
	snow = 0
	hp = 0
	max_hp = 0
	_set_stage(0)


func add_snow() -> void:
	snow += 1
	if snow >= Config.SNOWMAN_LARGE_AT:
		_set_stage(3)
	elif snow >= Config.SNOWMAN_MEDIUM_AT:
		_set_stage(2)
	else:
		_set_stage(1)


func start_defend() -> void:
	max_hp = Config.SNOWMAN_BASE_HP + snow * Config.HP_PER_SNOW
	hp = max_hp
	_set_stage(maxi(stage, 1))


func take_damage(amount: int) -> void:
	hp = maxi(hp - amount, 0)
	flash = 0.12
	if hp == 0:
		_set_stage(0)
	queue_redraw()


func half_width() -> float:
	return SIZES[stage].x / 2


func _set_stage(value: int) -> void:
	stage = value
	queue_redraw()


func _process(delta: float) -> void:
	if flash > 0.0:
		flash -= delta
		if flash <= 0.0:
			queue_redraw()


func _draw() -> void:
	if stage == 0:
		return
	var s := SIZES[stage]
	var body_h := roundf(s.y * 0.6)
	var head_w := roundf(s.x * 0.35) * 2
	var color: Color = Palette.C.fire4 if flash > 0.0 else Palette.C.snow3
	draw_rect(Rect2(-s.x / 2, -body_h, s.x, body_h), color)
	draw_rect(Rect2(-head_w / 2, -s.y, head_w, s.y - body_h), color)
	draw_rect(Rect2(-4, -s.y + 4, 2, 2), Palette.C.night0)
	draw_rect(Rect2(2, -s.y + 4, 2, 2), Palette.C.night0)
