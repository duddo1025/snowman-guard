class_name DefendPhase
extends Phase
## 2단계: 몬스터를 막다가 60초에 나오는 보스를 쓰러뜨린다.
## 돌멩이는 rock_spawner.gd, 보스 등장은 boss_intro.gd가 맡는다.

var elapsed := 0.0
var spawn_timer := 1.5
var enemies: Array[Enemy] = []
var boss: Boss
var rocks := RockSpawner.new()
var intro: BossIntro


func _ready() -> void:
	snowman.start_defend()
	player.can_move = true
	player.can_throw = true
	player.threw.connect(_on_player_threw)
	rocks.phase = self
	add_child(rocks)
	Sound.music("defend")
	hud.touch.set_buttons(true, true)
	hud.show_banner("불씨로부터 눈사람을 지켜라!")


func _process(delta: float) -> void:
	elapsed += delta
	if intro == null:
		_spawn_monsters(delta)
		if elapsed >= Config.BOSS_TIME:
			_call_boss()
	_update_hud()
	if snowman.hp <= 0:
		_finish()


func _spawn_monsters(delta: float) -> void:
	spawn_timer -= delta
	if spawn_timer > 0.0:
		return
	var progress := elapsed / Config.BOSS_TIME
	spawn_timer += lerpf(Config.SPAWN_INTERVAL_START, Config.SPAWN_INTERVAL_END, progress)
	var is_log := elapsed >= Config.LOG_START_TIME and randf() < Config.LOG_CHANCE
	var x := -16.0 if randf() < 0.5 else Config.WORLD_WIDTH + 16.0
	_add_monster(Monster.Kind.LOG if is_log else Monster.Kind.EMBER, x, 1.0 + Config.MONSTER_SPEEDUP * progress)


func _add_monster(kind: Monster.Kind, x: float, speed_scale: float) -> void:
	var monster := Monster.create(kind)
	monster.position = Vector2(x, Config.GROUND_Y)
	monster.speed_scale = speed_scale
	_add_enemy(monster)


func _add_enemy(enemy: Enemy) -> void:
	enemy.snowman = snowman
	enemy.died.connect(func() -> void: enemies.erase(enemy))
	enemies.append(enemy)
	add_child(enemy)


func _call_boss() -> void:
	intro = BossIntro.new()
	intro.warning = hud.warning
	intro.ready_to_fall.connect(_drop_boss)
	add_child(intro)


func _drop_boss() -> void:
	boss = Boss.create()
	var side := -1.0 if player.position.x > Config.CENTER_X else 1.0
	boss.position = Vector2(Config.CENTER_X + side * 150, Boss.FALL_FROM)
	boss.player = player
	boss.landed.connect(hud.warning.split)
	boss.landed.connect(Sound.music.bind("boss"))
	boss.spit_ember.connect(func(at: Vector2) -> void: _add_monster(Monster.Kind.EMBER, at.x, 1.0))
	boss.died.connect(_finish)
	stage.camera.boss = boss
	_add_enemy(boss)


func _update_hud() -> void:
	hud.show_defend(Config.BOSS_TIME - elapsed, snowman, player, boss)
	var left := false
	var right := false
	for enemy in enemies:
		if not stage.camera.can_see(enemy.position.x, 6):
			left = left or enemy.position.x < stage.camera.position.x
			right = right or enemy.position.x > stage.camera.position.x
	hud.edges.show_arrows(left, right)


func _finish() -> void:
	if not is_processing():
		return
	set_process(false)
	stage.camera.boss = null
	hud.edges.show_arrows(false, false)
	finished.emit()


func _on_player_threw(from: Vector2, direction: int) -> void:
	var ball := Snowball.new()
	ball.position = from
	ball.direction = direction
	ball.enemies = enemies
	add_child(ball)
