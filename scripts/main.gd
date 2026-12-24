extends Node2D
## 게임 순서 담당: 시작 화면 -> 눈 모으기 -> 지키기 -> 결과 -> 시작 화면

var background: Background
var snowman: Snowman
var player: Player
var hud: Hud
var phase: Phase


func _ready() -> void:
	InputSetup.register()
	background = Background.new()
	snowman = Snowman.new()
	player = Player.new()
	hud = Hud.new()
	for node: Node in [background, snowman, player, hud]:
		add_child(node)
	_go_title()


func _change_phase(next: Phase, on_finished: Callable) -> void:
	if phase:
		phase.queue_free()
	phase = next
	phase.setup(player, snowman, hud)
	phase.finished.connect(on_finished, CONNECT_ONE_SHOT)
	add_child(phase)


func _go_title() -> void:
	snowman.reset()
	player.reset()
	_change_phase(TitlePhase.new(), _go_collect)


func _go_collect() -> void:
	_change_phase(CollectPhase.new(), _go_defend)


func _go_defend() -> void:
	_change_phase(DefendPhase.new(), _go_result)


func _go_result() -> void:
	_change_phase(ResultPhase.new(), _go_title)
