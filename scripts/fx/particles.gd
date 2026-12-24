class_name Particles
extends Node2D
## 눈가루, 불똥 같은 작은 네모 알갱이.

const SNOW := ["snow4", "snow3", "snow2", "snow1"]
const FIRE := ["snow4", "fire5", "fire4", "fire2"]
const SMOKE := ["snow1", "snow0", "night5", "night4"]
const STONE := ["snow1", "snow0", "night5", "night4"]


class Bit:
	var pos: Vector2
	var vel: Vector2
	var gravity: float
	var life: float
	var age := 0.0
	var size: int
	var colors: Array


var bits: Array[Bit] = []


func add(pos: Vector2, vel: Vector2, life: float, size: int, colors: Array, gravity := 120.0) -> void:
	var b := Bit.new()
	b.pos = pos
	b.vel = vel
	b.life = life
	b.size = size
	b.colors = colors
	b.gravity = gravity
	bits.append(b)


## 발밑에서 흩날리는 눈가루. direction이 0이면 양쪽으로 퍼진다.
func snow_puff(at: Vector2, direction: int, count: int, speed := 45.0) -> void:
	for i in count:
		var side := float(direction) if direction != 0 else (1.0 if i % 2 == 0 else -1.0)
		var vel := Vector2(side * randf_range(0.2, 1.0) * speed, -randf_range(10, 25 + speed * 0.6))
		add(at + Vector2(randf_range(-4, 4), -1), vel, randf_range(0.25, 0.6), randi_range(1, 3), SNOW, 90.0)


func sparks(at: Vector2, direction: int, count: int) -> void:
	for i in count:
		var vel := Vector2(direction * randf_range(30, 130), randf_range(-90, 40))
		add(at, vel, randf_range(0.2, 0.45), randi_range(1, 3), FIRE)


func burst(at: Vector2, count: int, colors: Array, speed := 80.0) -> void:
	for i in count:
		var vel := Vector2.from_angle(randf() * TAU) * randf_range(0.3, 1.0) * speed
		add(at, vel, randf_range(0.3, 0.8), randi_range(1, 4), colors, 60.0)


func _process(delta: float) -> void:
	if bits.is_empty():
		return
	for b in bits:
		b.age += delta
		b.vel.y += b.gravity * delta
		b.vel.x *= 1.0 - 2.0 * delta
		b.pos += b.vel * delta
		b.pos.y = minf(b.pos.y, Config.GROUND_Y + 2)
	bits = bits.filter(func(b: Bit) -> bool: return b.age < b.life)
	queue_redraw()


func _draw() -> void:
	for b in bits:
		var t := b.age / b.life
		var size := maxi(1, roundi(b.size * (1.0 - Easing.in_quad(t))))
		var color: Color = Palette.C[b.colors[mini(int(t * b.colors.size()), b.colors.size() - 1)]]
		draw_rect(Rect2((b.pos - Vector2.ONE * size / 2.0).round(), Vector2(size, size)), color)
