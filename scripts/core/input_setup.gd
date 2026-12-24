class_name InputSetup
extends RefCounted
## 조작 키 등록. 터치 버튼도 같은 이름(move_left 등)을 쓰면 된다.

const KEYS := {
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"jump": [KEY_UP, KEY_W],
	"dash": [KEY_SHIFT, KEY_X],
	"throw": [KEY_SPACE, KEY_Z],
	"confirm": [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE],
}


static func register() -> void:
	for action: String in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: Key in KEYS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)
