class_name Palette
extends RefCounted
## 게임 전체가 함께 쓰는 색 32개. 그늘은 보라, 빛은 노랑 쪽이다.
## 여기 없는 색은 쓰지 않는다.

const C := {
	# 밤과 그늘 (보라)
	"night0": Color("1a1230"), "night1": Color("261a45"), "night2": Color("35245c"),
	"night3": Color("493374"), "night4": Color("62478c"), "night5": Color("8062a6"),
	# 눈 (보라 그늘에서 노란 빛까지)
	"snow0": Color("9d86bf"), "snow1": Color("bfb0d8"), "snow2": Color("ddd5ea"),
	"snow3": Color("f4eff0"), "snow4": Color("fffbe0"),
	# 불
	"fire0": Color("6b1f3f"), "fire1": Color("a82f3c"), "fire2": Color("dc5233"),
	"fire3": Color("f58a35"), "fire4": Color("ffc24a"), "fire5": Color("ffe98a"),
	# 나무와 머리카락
	"wood0": Color("331a33"), "wood1": Color("56293f"), "wood2": Color("834548"),
	"wood3": Color("b57052"),
	# 피부
	"skin0": Color("b8736f"), "skin1": Color("e8a987"), "skin2": Color("ffd6a8"),
	# 초록
	"green0": Color("1f2f4a"), "green1": Color("2b5a55"), "green2": Color("4f8a5b"),
	"green3": Color("9cc264"),
	# 파랑
	"blue0": Color("33408a"), "blue1": Color("4f74bd"), "blue2": Color("86b2dc"),
	# 분홍
	"pink0": Color("d9739a"),
}


static func get_color(color_name: String) -> Color:
	return C[color_name]
