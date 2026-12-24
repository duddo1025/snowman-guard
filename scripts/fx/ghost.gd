class_name Ghost
extends RefCounted
## 대시할 때 뒤에 남는 잔상.


static func spawn(parent: Node, source: GameSprite, at: Vector2) -> void:
	var ghost := GameSprite.create(source.sheet)
	ghost.play(source.anim)
	ghost.set_row(source.row)
	ghost.flip_h = source.flip_h
	ghost.position = at.round()
	ghost.set_process(false)          # 찍힌 순간의 자세로 멈춰 있는다
	ghost.set_solid(true, Palette.C.blue2)
	parent.add_child(ghost)
	var tween := ghost.create_tween()
	tween.tween_interval(Config.GHOST_LIFE / 3)
	tween.tween_callback(ghost.set_solid.bind(true, Palette.C.blue1))
	tween.tween_callback(ghost.set_dither.bind(1))
	tween.tween_interval(Config.GHOST_LIFE / 3)
	tween.tween_callback(ghost.set_dither.bind(2))
	tween.tween_interval(Config.GHOST_LIFE / 3)
	tween.tween_callback(ghost.queue_free)
