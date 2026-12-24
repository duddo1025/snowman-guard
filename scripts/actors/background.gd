class_name Background
extends Node2D
## 배경. 멀리 있는 그림일수록 카메라를 천천히 따라와서 깊이가 느껴진다.

const HILLS_DEPTH := 0.25     # 0에 가까울수록 멀다
const VILLAGE_DEPTH := 0.55
const MARGIN := 40.0          # 화면이 흔들려도 끝이 보이지 않게 두는 여유
const SNOW_COUNT := 36

var camera: CameraRig
var sky := Sprite2D.new()
var hills := _sprite(Art.HILLS, -30)
var village := _sprite(Art.VILLAGE, -20)
var snow: Array[Vector3] = []   # x, y, 빠르기
var time := 0.0


func _ready() -> void:
	process_priority = 20   # 카메라가 움직인 다음에 따라간다
	var layer := CanvasLayer.new()
	layer.layer = -10
	sky.centered = false
	layer.add_child(sky)
	for node: Node in [layer, hills, village]:
		add_child(node)
	_add_prop(Art.LAMP, Vector2(96, Config.GROUND_Y))
	_add_prop(Art.TREE, Vector2(272, Config.GROUND_Y))
	_add_prop(Art.LAMP, Vector2(362, Config.GROUND_Y))
	_add_prop(Art.LAMP, Vector2(550, Config.GROUND_Y))
	for i in SNOW_COUNT:
		snow.append(Vector3(randf() * 320, randf() * 180, randf_range(12, 34)))
	set_morning(false)


func set_morning(on: bool) -> void:
	sky.texture = Art.SKY_MORNING if on else Art.SKY_NIGHT


func _add_prop(texture: Texture2D, foot: Vector2) -> void:
	var prop := _sprite(texture, -10)
	prop.position = foot - Vector2(texture.get_width() / 2, texture.get_height() - 1)
	add_child(prop)


func _process(delta: float) -> void:
	time += delta
	var view := camera.view_rect()
	hills.position = _parallax(view, HILLS_DEPTH)
	village.position = _parallax(view, VILLAGE_DEPTH)
	for i in SNOW_COUNT:
		snow[i].y = fmod(snow[i].y + snow[i].z * delta, 184.0)
	queue_redraw()


func _parallax(view: Rect2, depth: float) -> Vector2:
	return Vector2(view.position.x * (1.0 - depth) - MARGIN, view.position.y * (1.0 - depth)).round()


func _draw() -> void:
	var tile := Vector2(16, 48)
	for i in range(-3, 43):
		var kind := absi(i * 7 + i / 3) % 4
		draw_texture_rect_region(Art.GROUND, Rect2(Vector2(i * 16, Config.GROUND_Y), tile), Rect2(Vector2(kind * 16, 0), tile))
	for p in Config.PLATFORMS:
		draw_texture(Art.PLATFORM, p.position - Vector2(0, 6))
	var origin := camera.view_rect().position
	for s in snow:
		var x := fposmod(s.x + sin(time * 0.8 + s.z) * 6.0 - origin.x * 0.7, 320.0)
		var color: Color = Palette.C.snow3 if s.z > 24.0 else Palette.C.snow0
		draw_rect(Rect2((origin + Vector2(x, s.y - 2)).round(), Vector2.ONE * (2 if s.z > 29.0 else 1)), color)


static func _sprite(texture: Texture2D, z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture
	s.centered = false
	s.z_index = z
	return s
