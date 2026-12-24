class_name GameSprite
extends Sprite2D
## 움직이는 그림 한 개. 장 넘기기, 번쩍임, 망점 흐리기를 맡는다.
## 기준점은 그림의 아래 가운데(발)다.

signal finished

const SHADER := preload("res://assets/shaders/sprite_fx.gdshader")

var sheet: Dictionary
var anim := ""
var time := 0.0
var row := 0          # 그림 파일의 몇 번째 줄을 쓰는지 (꾸미기)
var flash_left := 0.0


static func create(art: Dictionary) -> GameSprite:
	var s := GameSprite.new()
	s.sheet = art
	s.texture = art.texture
	s.region_enabled = true
	s.centered = false
	s.offset = Vector2(-art.cell.x / 2, -art.cell.y)
	s.material = ShaderMaterial.new()
	s.material.shader = SHADER
	s.play(art.anims.keys()[0])
	return s


func play(next: String) -> void:
	if next == anim:
		return
	anim = next
	time = 0.0
	_update_region()


func set_row(value: int) -> void:
	row = value
	_update_region()


func current_frame() -> int:
	var data: Array = sheet.anims[anim]
	var index := int(time * data[1] + 0.001)
	return data[0][index % data[0].size() if data[2] else mini(index, data[0].size() - 1)]


## 잠깐 한 색으로 번쩍인다
func flash(seconds: float, color: Color = Palette.C.snow4) -> void:
	flash_left = seconds
	set_solid(true, color)


func set_solid(on: bool, color := Color.WHITE) -> void:
	material.set_shader_parameter("solid", on)
	material.set_shader_parameter("solid_color", color)


## 0: 전부 보임, 1: 절반, 2: 4분의 1
func set_dither(level: int) -> void:
	material.set_shader_parameter("dither", level)


func _process(delta: float) -> void:
	if flash_left > 0.0:
		flash_left -= delta
		if flash_left <= 0.0:
			set_solid(false)
	time += delta
	_update_region()
	var data: Array = sheet.anims[anim]
	if not data[2] and time * data[1] >= data[0].size():
		finished.emit()


func _update_region() -> void:
	region_rect = Rect2(Vector2(current_frame() * sheet.cell.x, row * sheet.cell.y), sheet.cell)
