class_name Phase
extends Node2D
## 모든 단계의 공통 틀. 단계가 끝나면 finished 신호를 보낸다.

signal finished

var player: Player
var snowman: Snowman
var hud: Hud


func setup(p: Player, s: Snowman, h: Hud) -> void:
	player = p
	snowman = s
	hud = h
