class_name Phase
extends Node2D
## 모든 단계의 공통 틀. 단계가 끝나면 finished 신호를 보낸다.

signal finished

var stage: Stage
var player: Player
var snowman: Snowman
var hud: Hud


func setup(new_stage: Stage, new_hud: Hud) -> void:
	stage = new_stage
	player = stage.player
	snowman = stage.snowman
	hud = new_hud
	z_index = 4
