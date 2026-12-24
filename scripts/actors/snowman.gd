class_name Snowman
extends Node2D
## 눈사람: 모은 눈의 양이 크기와 체력이 된다. position은 바닥 가운데다.

const HALF_WIDTHS := [0.0, 10.0, 14.0, 19.0]
const POSE_TIME := 0.12

var snow := 0
var hp := 0
var max_hp := 0
var stage := 0
var pose_left := 0.0
var sprite := GameSprite.create(Art.SNOWMAN)


func _ready() -> void:
	sprite.position.y = 1
	add_child(sprite)


func reset() -> void:
	position = Vector2(Config.CENTER_X, Config.GROUND_Y)
	snow = 0
	hp = 0
	max_hp = 0
	_set_stage(0)


## 시작 화면에 다 만든 눈사람을 보여준다
func show_sample() -> void:
	_set_stage(3)


func add_snow() -> void:
	snow += 1
	var next := 3 if snow >= Config.SNOWMAN_LARGE_AT else 2 if snow >= Config.SNOWMAN_MEDIUM_AT else 1
	Sound.play("catch", 1.0 + 0.04 * (snow % 8))   # 모을수록 음이 올라간다
	if next != stage:
		Sound.play("grow")
		Fx.current.particles.snow_puff(position, 0, 24, 80.0)
		Fx.current.camera.shake(2.0)
	_set_stage(next)
	_pose("stretch")


func start_defend() -> void:
	max_hp = Config.SNOWMAN_BASE_HP + snow * Config.HP_PER_SNOW
	hp = max_hp
	_set_stage(maxi(stage, 1))


func take_damage(amount: int, direction: int) -> void:
	if hp <= 0:
		return
	hp = maxi(hp - amount, 0)
	var middle := position - Vector2(0, 14 + stage * 6)
	sprite.flash(0.1)
	_pose("squash")
	Sound.play("melt")
	Fx.current.hitstop(2)
	Fx.current.camera.shake(3.0)
	Fx.current.particles.burst(middle, 10, Particles.SNOW)
	Fx.current.number(middle + Vector2(direction * 6, 0), amount, Palette.C.blue2)
	if hp == 0:
		Fx.current.slam(position, 3.0)
		Fx.current.particles.burst(middle, 50, Particles.SNOW, 120.0)
		_set_stage(0)


## 엔딩에서는 다친 눈사람도 웃는다
func celebrate() -> void:
	hp = max_hp
	_rest()
	_pose("stretch")


func half_width() -> float:
	return HALF_WIDTHS[stage]


func _set_stage(value: int) -> void:
	stage = value
	sprite.visible = stage > 0
	_rest()


func _pose(pose: String) -> void:
	pose_left = POSE_TIME
	if stage > 0:
		sprite.play(pose + str(stage))


func _rest() -> void:
	if stage > 0:
		var worried := max_hp > 0 and hp < max_hp * 0.4
		sprite.play(("sad" if worried else "idle") + str(stage))


func _process(delta: float) -> void:
	if pose_left > 0.0:
		pose_left -= delta
		if pose_left <= 0.0:
			_rest()
