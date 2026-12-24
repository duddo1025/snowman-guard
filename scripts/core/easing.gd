class_name Easing
extends RefCounted
## 이징: 0~1로 흐르는 시간 t를 자연스러운 빠르기로 바꿔 준다.


static func in_quad(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	return t * t


static func out_quad(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	return 1.0 - (1.0 - t) * (1.0 - t)


static func out_cubic(t: float) -> float:
	return 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 3.0)


static func in_out_sine(t: float) -> float:
	return 0.5 - 0.5 * cos(PI * clampf(t, 0.0, 1.0))


## 목표를 살짝 지나쳤다가 돌아온다 (통통 튀는 느낌)
static func out_back(t: float) -> float:
	var x := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + 2.7 * x * x * x + 1.7 * x * x


## 매 프레임 목표 쪽으로 부드럽게 다가간다. rate가 클수록 빠르다.
static func approach(from: float, to: float, rate: float, delta: float) -> float:
	return lerpf(from, to, 1.0 - exp(-rate * delta))
