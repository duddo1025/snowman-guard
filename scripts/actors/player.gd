class_name Player
extends Node2D
## 플레이어의 움직임(걷기, 점프, 대시)과 다침. position은 발 가운데다.
## 던지기는 player_throw.gd, 어떤 그림을 보여줄지는 player_look.gd가 맡는다.

signal threw(from: Vector2, direction: int)

enum State { IDLE, CROUCH, RUN, SLIDE, DASH, HURT, STUN }

const SIZE := Vector2(12, 24)
const KNOCKBACK := 150.0
const HURT_TIME := 0.3

var state := State.IDLE
var state_time := 0.0
var can_move := false
var can_throw := false
var facing := 1
var velocity := Vector2.ZERO
var on_floor := true
var air_time := 0.0
var jump_buffer := 0.0
var coyote := 0.0
var slide_from := 0.0
var dash_wait := 0.0
var ghosts_left := 0
var hearts := Config.MAX_HEARTS
var invincible := 0.0
var cheering := false
var dust_wait := 0.0
var thrower := PlayerThrow.new()
var look := PlayerLook.new()


func _ready() -> void:
	thrower.player = self
	look.player = self
	add_child(thrower)
	add_child(look)


func reset() -> void:
	position = Vector2(Config.CENTER_X - 56, Config.GROUND_Y)
	velocity = Vector2.ZERO
	facing = 1
	hearts = Config.MAX_HEARTS
	invincible = 0.0
	dash_wait = 0.0
	on_floor = true
	cheering = false
	can_move = false
	can_throw = false
	thrower.cancel()
	_set_state(State.IDLE)


## 조작을 막고 그 자리에 선다 (결과 화면)
func stop() -> void:
	can_move = false
	can_throw = false


func get_rect() -> Rect2:
	return Rect2(position - Vector2(SIZE.x / 2, SIZE.y), SIZE)


func is_busy() -> bool:
	return state in [State.DASH, State.HURT, State.STUN]


## 다치면 true. 대시 중이거나 방금 다친 뒤라면 피한다.
func take_damage(from_x: float) -> bool:
	if invincible > 0.0 or state in [State.DASH, State.STUN]:
		return false
	hearts -= 1
	invincible = Config.INVINCIBLE_TIME
	var direction := 1 if position.x >= from_x else -1
	facing = -direction
	velocity = Vector2(direction * KNOCKBACK, -120)
	thrower.cancel()
	look.sprite.flash(0.1)
	Fx.current.hit(position - Vector2(0, 14), direction, 1, 2.0)
	Sound.play("hurt")
	if hearts <= 0:
		Sound.play("stun")
	_set_state(State.HURT if hearts > 0 else State.STUN)
	return true


func _set_state(next: State) -> void:
	state = next
	state_time = 0.0


func _process(delta: float) -> void:
	_read_buttons()          # 히트스톱 중에 누른 버튼도 놓치지 않는다
	if delta <= 0.0:
		return
	state_time += delta
	jump_buffer -= delta
	coyote -= delta
	dash_wait -= delta
	invincible -= delta
	_update_state(Input.get_axis("move_left", "move_right") if can_move else 0.0, delta)
	_try_jump()
	_move(delta)


func _read_buttons() -> void:
	if not can_move:
		return
	if Input.is_action_just_pressed("jump"):
		jump_buffer = Config.JUMP_GRACE
	if Input.is_action_just_pressed("dash") and dash_wait <= 0.0 and not is_busy():
		_start_dash()


func _update_state(axis: float, delta: float) -> void:
	match state:
		State.IDLE:
			velocity.x = 0.0
			if axis != 0.0:
				_face(axis)
				_set_state(State.CROUCH if on_floor else State.RUN)
		State.CROUCH:
			velocity.x = 0.0
			if state_time >= Config.START_CROUCH:
				_set_state(State.RUN)
				Fx.current.particles.snow_puff(position, -facing, 4)
		State.RUN:
			if axis == 0.0:
				slide_from = velocity.x
				if on_floor and absf(slide_from) > 60.0:
					Sound.play("slide")
				_set_state(State.SLIDE)
			else:
				if signf(axis) != facing:
					_face(axis)
					state_time = 0.0
					_dust(3)
				velocity.x = facing * Config.PLAYER_SPEED * Easing.out_cubic(state_time / Config.ACCEL_TIME)
		State.SLIDE:
			velocity.x = slide_from * (1.0 - Easing.out_quad(state_time / Config.STOP_SLIDE))
			dust_wait -= delta
			if dust_wait <= 0.0:
				dust_wait = 0.033
				_dust(3)
			if axis != 0.0:
				_face(axis)
				_set_state(State.RUN)
			elif state_time >= Config.STOP_SLIDE:
				_set_state(State.IDLE)
		State.DASH:
			velocity = Vector2(facing * Config.DASH_SPEED * (1.0 - 0.6 * Easing.in_quad(state_time / Config.DASH_TIME)), 0)
			_leave_ghosts(delta)
			if state_time >= Config.DASH_TIME:
				slide_from = velocity.x
				_set_state(State.SLIDE)
		State.HURT:
			velocity.x *= 1.0 - 5.0 * delta
			if state_time >= HURT_TIME:
				_set_state(State.IDLE)
		State.STUN:
			velocity.x *= 1.0 - 6.0 * delta
			if state_time >= Config.STUN_TIME:
				hearts = Config.MAX_HEARTS
				invincible = Config.INVINCIBLE_TIME
				_set_state(State.IDLE)


func _face(axis: float) -> void:
	facing = 1 if axis > 0.0 else -1


func _dust(count: int) -> void:
	if on_floor:
		Fx.current.particles.snow_puff(position, facing, count, 50.0)


func _start_dash() -> void:
	var axis := Input.get_axis("move_left", "move_right")
	if axis != 0.0:
		_face(axis)
	dash_wait = Config.DASH_COOLDOWN
	ghosts_left = Config.GHOST_COUNT
	thrower.cancel()
	Sound.play("dash")
	_set_state(State.DASH)
	look.update_look()
	Fx.current.particles.snow_puff(position, -facing, 8, 80.0)


## 0.04초마다 잔상을 남긴다. 프레임 사이의 시각이면 그때 있던 위치를 계산해 찍는다.
func _leave_ghosts(delta: float) -> void:
	var made := Config.GHOST_COUNT - ghosts_left
	while ghosts_left > 0 and state_time >= made * Config.GHOST_INTERVAL:
		var late := minf(state_time - made * Config.GHOST_INTERVAL, delta)
		Ghost.spawn(get_parent(), look.sprite, position - Vector2(velocity.x * late, 0))
		ghosts_left -= 1
		made += 1


func _try_jump() -> void:
	if jump_buffer > 0.0 and coyote > 0.0 and not is_busy():
		jump_buffer = 0.0
		coyote = 0.0
		velocity.y = -Config.JUMP_SPEED
		Sound.play("jump")
		on_floor = false
		Fx.current.particles.snow_puff(position, 0, 6)


func _move(delta: float) -> void:
	if state != State.DASH:
		velocity.y += Config.GRAVITY * delta
		if velocity.y < -120.0 and not Input.is_action_pressed("jump") and not is_busy():
			velocity.y = -120.0      # 짧게 누르면 낮게 뛴다
	var old_y := position.y
	position += velocity * delta
	position.x = clampf(position.x, 10, Config.WORLD_WIDTH - 10)
	var floor_y := _floor_under(old_y)
	if velocity.y >= 0.0 and position.y >= floor_y:
		position.y = floor_y
		if not on_floor and air_time > 0.15:
			look.landed()
			Sound.play("land")
			Fx.current.particles.snow_puff(position, 0, 8, 60.0)
		velocity.y = 0.0
		on_floor = true
		air_time = 0.0
		coyote = Config.JUMP_GRACE
	else:
		on_floor = false
		air_time += delta


## 발판은 위에서 내려올 때만 밟을 수 있다
func _floor_under(old_y: float) -> float:
	for p in Config.PLATFORMS:
		if old_y <= p.position.y and position.x > p.position.x - 4 and position.x < p.end.x + 4:
			return p.position.y
	return Config.GROUND_Y
