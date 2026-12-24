class_name Fx
extends Node2D
## 타격감 담당. 어디서든 Fx.current.hit(...)처럼 부른다.

static var current: Fx

var camera: CameraRig
var particles := Particles.new()
var stop_frames := 0


func _ready() -> void:
	current = self
	process_priority = -10    # 다른 것보다 먼저 멈춤을 푼다
	add_child(particles)


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _process(_delta: float) -> void:
	if stop_frames > 0:
		stop_frames -= 1
		if stop_frames == 0:
			Engine.time_scale = 1.0


## 히트스톱: 몇 프레임 동안 게임을 멈춘다
func hitstop(frames: int) -> void:
	stop_frames = maxi(stop_frames, frames + 1)
	Engine.time_scale = 0.0


## 맞았을 때 효과 한 묶음. power 1 = 보통, 2 = 강함, 3 = 보스급
func hit(at: Vector2, direction: int, damage: int, power: float) -> void:
	hitstop(1 + int(power))
	camera.shake(power * 1.6)
	camera.push(Vector2(direction * (1.0 + power * 1.5), 0))
	OneShot.spawn(self, Art.SPARK, at + Vector2(0, 24))
	if power >= 2.0:
		OneShot.spawn(self, Art.RING, at + Vector2(0, 32))
	particles.sparks(at, direction, 5 + int(power * 3))
	number(at, damage, Palette.C.fire5)


func number(at: Vector2, value: int, color: Color) -> void:
	var label := DamageNumber.new()
	label.start(at, value, color)
	add_child(label)


## 큰 것이 땅에 떨어질 때: 충격파 링, 눈가루, 큰 흔들림
func slam(at: Vector2, power: float) -> void:
	hitstop(1 + int(power))
	camera.shake(power * 2.5)
	camera.push(Vector2(0, power * 2.5))
	OneShot.spawn(self, Art.RING_FLOOR, at + Vector2(0, 14))
	particles.snow_puff(at, 0, 10 + int(power * 6), 90.0)
