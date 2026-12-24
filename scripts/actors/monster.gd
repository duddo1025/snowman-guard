class_name Monster
extends Enemy
## 불씨 몬스터 2종. 불씨는 부딪히고 사라지고, 장작불은 옆에서 계속 녹인다.

enum Kind { EMBER, LOG }
enum State { WALK, WINDUP, ATTACK, REST }

const STATS := {
	Kind.EMBER: { "size": Vector2(13, 18), "speed": 48.0, "hp": 10, "damage": 6, "knock": 16.0, "power": 1.0 },
	Kind.LOG: { "size": Vector2(28, 24), "speed": 22.0, "hp": 40, "damage": 8, "knock": 7.0, "power": 1.5 },
}
const WINDUP_TIME := 0.25      # 공격 전 예비 동작
const ATTACK_TIME := 0.12
const REST_TIME := 1.0

var kind := Kind.EMBER
var state := State.WALK
var state_time := 0.0
var direction := 1
var speed_scale := 1.0


static func create(new_kind: Kind) -> Monster:
	var m := Monster.new()
	var stats: Dictionary = STATS[new_kind]
	m.kind = new_kind
	m.hp = stats.hp
	m.body_size = stats.size
	m.knock_distance = stats.knock
	m.hit_power = stats.power
	m.use_art(Art.EMBER if new_kind == Kind.EMBER else Art.LOG)
	return m


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	update_reaction(delta)
	state_time += delta
	direction = 1 if snowman.position.x > position.x else -1
	sprite.flip_h = direction < 0
	match state:
		State.WALK:
			if hurt_left <= 0.0:
				_walk(delta)
		State.WINDUP:
			if state_time >= WINDUP_TIME:
				_set_state(State.ATTACK)
				snowman.take_damage(STATS[kind].damage, -direction)
				if kind == Kind.EMBER:
					_vanish()
		State.ATTACK:
			if state_time >= ATTACK_TIME:
				_set_state(State.REST)
		State.REST:
			if state_time >= REST_TIME:
				_set_state(State.WALK)
	_update_look()


func _walk(delta: float) -> void:
	var reach: float = snowman.half_width() + body_size.x / 2
	if absf(position.x - snowman.position.x) > reach:
		position.x += direction * STATS[kind].speed * speed_scale * delta
	else:
		_set_state(State.WINDUP)


func _set_state(next: State) -> void:
	state = next
	state_time = 0.0


func _update_look() -> void:
	if hurt_left > 0.0:
		sprite.play("hurt")
	elif state == State.WINDUP:
		sprite.play("windup")
	elif state == State.ATTACK:
		sprite.play("attack")
	else:
		sprite.play("move")


func _on_killed() -> void:
	Sound.play("kill", 1.0 if kind == Kind.EMBER else 0.7)
	Fx.current.particles.burst(position - Vector2(0, 9), 14, Particles.FIRE)
	_vanish()


func _vanish() -> void:
	is_dead = true
	Fx.current.particles.burst(position - Vector2(0, 9), 8, Particles.SMOKE, 40.0)
	died.emit()
	queue_free()
