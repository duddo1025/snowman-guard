class_name Stage
extends Node2D
## 무대: 배경, 눈사람, 플레이어, 효과, 카메라를 한데 모은 곳.

var background := Background.new()
var snowman := Snowman.new()
var player := Player.new()
var fx := Fx.new()
var camera := CameraRig.new()


func _ready() -> void:
	snowman.z_index = 1
	player.z_index = 5
	fx.z_index = 10
	camera.player = player
	fx.camera = camera
	background.camera = camera
	for node: Node in [background, snowman, player, fx, camera]:
		add_child(node)
	camera.make_current()


func reset() -> void:
	background.set_morning(false)
	snowman.reset()
	player.reset()
	camera.reset()
