class_name Boss
extends Enemy
## 거대 모닥불. 하늘에서 떨어져 눈사람 쪽으로 쿵쿵 뛰어온다.
## 착지할 때마다 충격파가 나가서, 땅에 있는 플레이어가 가까우면 다친다.

signal landed
signal spit_ember(from: Vector2)

enum State { FALL, REST, WINDUP, HOP, LAND, DYING }

const REST_TIME := 0.9
const WINDUP_TIME := 0.4
const HOP_TIME := 0.5
const HOP_HEIGHT := 34.0
const LAND_TIME := 0.25
const DYING_TIME := 1.3
const FALL_FROM := -40.0

var state := State.FALL
var state_time := 0.0
var player: Player
var hop_from := 0.0
var hop_to := 0.0
var hop_count := 0
var boom_wait := 0.0


static func create() -> Boss:
	var b := Boss.new()
	b.hp = Config.BOSS_HP
	b.body_size = Vector2(52, 56)
	b.knock_distance = 2.0
	b.hit_power = 1.0
	b.flash_time = 0.03          # 몸집이 커서 하얗게 번쩍이면 눈이 아프다
	b.flash_color = Palette.C.fire4
	b.use_art(Art.BOSS)
	b.sprite.position.y = 6
	b.sprite.play("attack")
	return b


func take_hit(at: Vector2, direction: int) -> void:
	if state != State.FALL:
		super(at, direction)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	state_time += delta
	if not is_dead:
		update_reaction(delta)
	match state:
		State.FALL:
			var t := state_time / Config.BOSS_FALL_TIME
			position.y = lerpf(FALL_FROM, Config.GROUND_Y, Easing.in_quad(t))
			if t >= 1.0:
				_land(3.5)
				landed.emit()
		State.REST:
			sprite.play("hurt" if hurt_left > 0.0 else "move")
			if state_time >= REST_TIME:
				_set_state(State.WINDUP, "windup")
		State.WINDUP:
			if state_time >= WINDUP_TIME:
				_start_hop()
		State.HOP:
			var t := state_time / HOP_TIME
			position.x = lerpf(hop_from, hop_to, Easing.in_out_sine(t))
			position.y = Config.GROUND_Y - HOP_HEIGHT * sin(PI * minf(t, 1.0))
			if t >= 1.0:
				_land(2.0)
				_hurt_snowman()
				hop_count += 1
				if hop_count % 2 == 0:
					spit_ember.emit(position)
		State.LAND:
			if state_time >= LAND_TIME:
				_set_state(State.REST, "move")
		State.DYING:
			_burn_out(delta)


func _set_state(next: State, anim: String) -> void:
	state = next
	state_time = 0.0
	sprite.play(anim)


func _start_hop() -> void:
	Sound.play("boss_jump")
	var side := signf(position.x - snowman.position.x)
	var stop_x := snowman.position.x + side * _reach()
	hop_from = position.x
	hop_to = move_toward(position.x, stop_x, Config.BOSS_HOP)
	_set_state(State.HOP, "attack")


func _reach() -> float:
	return snowman.half_width() + body_size.x / 2


func _land(power: float) -> void:
	position.y = Config.GROUND_Y
	_set_state(State.LAND, "land")
	Sound.play("boss_land")
	Fx.current.slam(position, power)
	var near := absf(player.position.x - position.x) <= Config.BOSS_SHOCK_RANGE
	if near and player.position.y > Config.GROUND_Y - 6:
		player.take_damage(position.x)


func _hurt_snowman() -> void:
	if absf(position.x - snowman.position.x) <= _reach() + 6:
		snowman.take_damage(Config.BOSS_DAMAGE, int(signf(position.x - snowman.position.x)))


func _on_killed() -> void:
	_set_state(State.DYING, "hurt")
	Sound.music("")
	Sound.play("boss_die")
	Fx.current.hitstop(8)
	Fx.current.camera.shake(8.0)


func _burn_out(delta: float) -> void:
	position.y = minf(position.y + 120.0 * delta, Config.GROUND_Y)
	boom_wait -= delta
	if boom_wait <= 0.0:
		boom_wait = 0.15
		var at := position + Vector2(randf_range(-26, 26), randf_range(-56, -8))
		OneShot.spawn(Fx.current, Art.SPARK, at + Vector2(0, 24))
		Fx.current.particles.burst(at, 10, Particles.SMOKE)
		Fx.current.camera.shake(3.0)
		sprite.flash(0.03, flash_color)
	if state_time >= DYING_TIME:
		Fx.current.slam(position, 4.0)
		Fx.current.particles.burst(position - Vector2(0, 30), 60, Particles.FIRE, 170.0)
		Fx.current.particles.burst(position - Vector2(0, 30), 40, Particles.SNOW, 130.0)
		died.emit()
		queue_free()
