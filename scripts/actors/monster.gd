class_name Monster
extends Node2D
## 불씨 몬스터 2종. 불씨는 부딪히고 사라지고, 장작불은 옆에서 계속 녹인다.

signal died

enum Kind { EMBER, LOG }

# 종류별 능력치
const STATS := {
	Kind.EMBER: { "size": Vector2(10, 12), "speed": 46.0, "hp": 1, "damage": 6 },
	Kind.LOG: { "size": Vector2(22, 20), "speed": 20.0, "hp": 4, "damage": 8 },
}
const ATTACK_INTERVAL := 1.2

var kind := Kind.EMBER
var hp := 1
var direction := 1
var speed_scale := 1.0
var snowman: Snowman
var attack_timer := 0.0
var flash := 0.0


static func create(new_kind: Kind) -> Monster:
	var monster := Monster.new()
	monster.kind = new_kind
	monster.hp = STATS[new_kind].hp
	return monster


func get_rect() -> Rect2:
	var s: Vector2 = STATS[kind].size
	return Rect2(position - Vector2(s.x / 2, s.y), s)


func take_hit() -> void:
	hp -= 1
	flash = 0.1
	queue_redraw()
	if hp <= 0:
		_die()


func _process(delta: float) -> void:
	if flash > 0.0:
		flash -= delta
		if flash <= 0.0:
			queue_redraw()
	var reach: float = snowman.half_width() + STATS[kind].size.x / 2
	if absf(position.x - snowman.position.x) > reach:
		position.x += direction * STATS[kind].speed * speed_scale * delta
	else:
		_attack(delta)


func _attack(delta: float) -> void:
	attack_timer -= delta
	if attack_timer > 0.0:
		return
	attack_timer = ATTACK_INTERVAL
	snowman.take_damage(STATS[kind].damage)
	if kind == Kind.EMBER:
		_die()


func _die() -> void:
	died.emit()
	queue_free()


func _draw() -> void:
	var s: Vector2 = STATS[kind].size
	var body: Color = Palette.C.fire3 if kind == Kind.EMBER else Palette.C.wood2
	if flash > 0.0:
		body = Palette.C.snow4
	draw_rect(Rect2(-s.x / 2, -s.y, s.x, s.y), body)
	if kind == Kind.LOG:
		draw_rect(Rect2(-s.x / 2 + 3, -s.y, s.x - 6, 8), Palette.C.fire4)
	draw_rect(Rect2(-3, -7, 2, 2), Palette.C.night0)
	draw_rect(Rect2(1, -7, 2, 2), Palette.C.night0)
