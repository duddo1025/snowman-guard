class_name OneShot
extends RefCounted
## 한 번 재생하고 사라지는 그림 효과.


static func spawn(parent: Node, art: Dictionary, foot: Vector2) -> void:
	var sprite := GameSprite.create(art)
	sprite.position = foot.round()
	sprite.finished.connect(sprite.queue_free)
	parent.add_child(sprite)
