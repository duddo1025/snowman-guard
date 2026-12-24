class_name DefendPhase
extends Phase
## 2단계: 양옆에서 오는 불씨 몬스터를 눈덩이로 막는다.

var elapsed := 0.0
var spawn_timer := 2.0
var monsters: Array[Monster] = []


func _ready() -> void:
	snowman.start_defend()
	player.can_move = true
	player.can_throw = true
	player.threw.connect(_on_player_threw)
	hud.show_banner("불씨로부터 눈사람을 지켜라!")


func _process(delta: float) -> void:
	elapsed += delta
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		var progress := elapsed / Config.DEFEND_TIME
		spawn_timer += lerpf(Config.SPAWN_INTERVAL_START, Config.SPAWN_INTERVAL_END, progress)
		_spawn_monster()
	hud.show_defend(Config.DEFEND_TIME - elapsed, snowman.hp, snowman.max_hp)
	if snowman.hp <= 0 or elapsed >= Config.DEFEND_TIME:
		set_process(false)
		finished.emit()


func _spawn_monster() -> void:
	var is_log := elapsed >= Config.LOG_START_TIME and randf() < Config.LOG_CHANCE
	var monster := Monster.create(Monster.Kind.LOG if is_log else Monster.Kind.EMBER)
	var from_left := randf() < 0.5
	monster.position = Vector2(-12.0 if from_left else Config.SCREEN.x + 12.0, Config.GROUND_Y)
	monster.direction = 1 if from_left else -1
	monster.snowman = snowman
	monster.speed_scale = 1.0 + Config.MONSTER_SPEEDUP * elapsed / Config.DEFEND_TIME
	monster.died.connect(func() -> void: monsters.erase(monster))
	monsters.append(monster)
	add_child(monster)


func _on_player_threw(from: Vector2, direction: int) -> void:
	var ball := Snowball.new()
	ball.position = from
	ball.direction = direction
	ball.monsters = monsters
	add_child(ball)
