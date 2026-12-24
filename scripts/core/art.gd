class_name Art
extends RefCounted
## 그림 파일 목록과, 그림마다 몇 번째 장을 쓰는지 적어 둔 곳.
## 동작 하나 = [장 번호들, 1초에 넘기는 장 수, 반복 여부]

const FONT := preload("res://assets/fonts/Galmuri11.ttf")

const PLAYER := {
	"texture": preload("res://assets/sprites/player.png"), "cell": Vector2i(40, 36),
	"anims": {
		"idle": [[0, 1, 2, 3], 6, true], "run": [[4, 5, 6, 7, 8, 9, 10, 11], 15, true],
		"crouch": [[12], 1, false], "jump": [[13], 1, false], "fall": [[14], 1, false],
		"land": [[15], 1, false], "dash": [[16, 17], 15, true], "slide": [[18], 1, false],
		"windup": [[19], 1, false], "smear": [[20], 1, false], "follow": [[21], 1, false],
		"hurt": [[22], 1, false], "stun": [[23, 24], 4, true], "cheer": [[25, 0], 3, true],
	},
}
const EMBER := {
	"texture": preload("res://assets/sprites/ember.png"), "cell": Vector2i(28, 28),
	"anims": {
		"move": [[0, 1, 2, 3], 8, true], "hurt": [[4], 1, false],
		"windup": [[4], 1, false], "attack": [[5], 1, false],
	},
}
const LOG := {
	"texture": preload("res://assets/sprites/log.png"), "cell": Vector2i(44, 40),
	"anims": {
		"move": [[0, 1, 2, 3], 6, true], "hurt": [[4], 1, false],
		"windup": [[4], 1, false], "attack": [[5], 1, false],
	},
}
const BOSS := {
	"texture": preload("res://assets/sprites/boss.png"), "cell": Vector2i(96, 100),
	"anims": {
		"move": [[0, 1, 2, 3], 6, true], "windup": [[4], 1, false], "attack": [[5], 1, false],
		"land": [[6], 1, false], "hurt": [[7], 1, false],
	},
}
const ROCK := {
	"texture": preload("res://assets/sprites/rock.png"), "cell": Vector2i(24, 24),
	"anims": { "roll": [[0, 1, 2, 3, 4, 5, 6, 7], 15, true] },
}
const SNOWMAN := {
	"texture": preload("res://assets/sprites/snowman.png"), "cell": Vector2i(56, 64),
	"anims": {
		"idle1": [[0], 1, true], "squash1": [[1], 1, false], "stretch1": [[2], 1, false], "sad1": [[3], 1, true],
		"idle2": [[4], 1, true], "squash2": [[5], 1, false], "stretch2": [[6], 1, false], "sad2": [[7], 1, true],
		"idle3": [[8], 1, true], "squash3": [[9], 1, false], "stretch3": [[10], 1, false], "sad3": [[11], 1, true],
	},
}
const SPARK := {
	"texture": preload("res://assets/sprites/spark.png"), "cell": Vector2i(48, 48),
	"anims": { "play": [[0, 1, 2, 3, 4], 20, false] },
}
const RING := {
	"texture": preload("res://assets/sprites/ring.png"), "cell": Vector2i(64, 64),
	"anims": { "play": [[0, 1, 2, 3, 4, 5], 18, false] },
}
const RING_FLOOR := {
	"texture": preload("res://assets/sprites/ring_floor.png"), "cell": Vector2i(128, 32),
	"anims": { "play": [[0, 1, 2, 3, 4, 5], 15, false] },
}

const SKY_NIGHT := preload("res://assets/sprites/sky_night.png")
const SKY_MORNING := preload("res://assets/sprites/sky_morning.png")
const HILLS := preload("res://assets/sprites/hills.png")
const VILLAGE := preload("res://assets/sprites/village.png")
const GROUND := preload("res://assets/sprites/ground.png")
const PLATFORM := preload("res://assets/sprites/platform.png")
const LAMP := preload("res://assets/sprites/lamp.png")
const TREE := preload("res://assets/sprites/tree.png")
const SNOWBALL := preload("res://assets/sprites/snowball.png")
const FLAKE := preload("res://assets/sprites/flake.png")
const STAR := preload("res://assets/sprites/star.png")
const HEART := preload("res://assets/sprites/heart.png")
const ICON_DASH := preload("res://assets/sprites/icon_dash.png")
const ARROW := preload("res://assets/sprites/arrow.png")
const ALERT := preload("res://assets/sprites/alert.png")
const TOUCH := preload("res://assets/sprites/touch.png")
const BANNER := preload("res://assets/sprites/banner.png")
