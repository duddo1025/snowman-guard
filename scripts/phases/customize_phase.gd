class_name CustomizePhase
extends Phase
## 캐릭터 꾸미기. 화면 그리기는 ui/customize_panel.gd가 맡는다.

var panel := CustomizePanel.new()


func _ready() -> void:
	panel.changed.connect(player.look.wear_outfit)
	panel.done.connect(_on_done)
	hud.add_child(panel)


func _on_done() -> void:
	Outfit.save()
	finished.emit()


func _exit_tree() -> void:
	panel.queue_free()
