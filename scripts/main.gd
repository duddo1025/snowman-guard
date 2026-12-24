extends Node2D
## 게임 순서 담당: 시작 화면 -> 꾸미기 -> 눈 모으기 -> 지키기(보스) -> 결과 -> 시작 화면

var stage: Stage
var hud: Hud
var phase: Phase


func _ready() -> void:
	InputSetup.register()
	Outfit.load_saved()
	add_child(ScreenFit.new())
	add_child(Sound.new())
	stage = Stage.new()
	hud = Hud.new()
	add_child(stage)
	add_child(hud)
	_go_title()


func _change_phase(next: Phase, on_finished: Callable) -> void:
	if phase:
		phase.queue_free()
	phase = next
	phase.setup(stage, hud)
	phase.finished.connect(on_finished, CONNECT_ONE_SHOT)
	stage.add_child(phase)


func _go_title() -> void:
	stage.reset()
	_change_phase(TitlePhase.new(), _go_customize)


func _go_customize() -> void:
	_change_phase(CustomizePhase.new(), _go_collect)


func _go_collect() -> void:
	_change_phase(CollectPhase.new(), _go_defend)


func _go_defend() -> void:
	_change_phase(DefendPhase.new(), _go_result)


func _go_result() -> void:
	_change_phase(ResultPhase.new(), _go_title)
