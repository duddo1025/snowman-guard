class_name Outfit
extends RefCounted
## 꾸미기에서 고른 모습. 게임을 껐다 켜도 남도록 저장한다.

const PATH := "user://outfit.cfg"
const PARTS := ["hair", "hat", "coat"]
const PART_NAMES := { "hair": "머리", "hat": "모자", "coat": "옷" }
const CHOICES := {
	"hair": ["단발", "긴 머리", "양갈래"],
	"hat": ["털모자", "산타 모자", "루돌프 뿔"],
	"coat": ["파랑", "분홍", "초록", "하양"],
}

static var picked := { "hair": 0, "hat": 0, "coat": 0 }


## player.png에서 몇 번째 줄인지
static func row() -> int:
	return picked.hair * 12 + picked.hat * 4 + picked.coat


static func change(part: String, step: int) -> void:
	picked[part] = posmod(picked[part] + step, CHOICES[part].size())


static func choice_name(part: String) -> String:
	return CHOICES[part][picked[part]]


static func save() -> void:
	var file := ConfigFile.new()
	for part: String in PARTS:
		file.set_value("outfit", part, picked[part])
	file.save(PATH)


static func load_saved() -> void:
	var file := ConfigFile.new()
	if file.load(PATH) != OK:
		return
	for part: String in PARTS:
		picked[part] = clampi(int(file.get_value("outfit", part, 0)), 0, CHOICES[part].size() - 1)
