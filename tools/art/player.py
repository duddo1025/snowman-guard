"""플레이어 그림. 장마다 자세를 따로 그린다 (늘리거나 돌리지 않음)."""
import math

from canvas import Canvas, sheet

W, H = 40, 36
CX, FOOT = 20, 35
SKIN = ("skin0", "skin1", "skin2")
HAT = ("fire1", "fire2", "fire3")
COATS = (("blue0", "blue1", "blue2"), ("fire1", "pink0", "skin2"), ("green1", "green2", "green3"), ("snow0", "snow2", "snow4"))
HAIRS = ("short", "long", "tails")
HATS = ("beanie", "santa", "deer")
COAT, HAIR, HATKIND = COATS[0], "short", "beanie"      # 지금 그리는 차림


def back_hair(c, x, y, rx, ry):
    """머리 뒤로 내려오는 긴 머리와 양갈래"""
    if HAIR == "long":
        for j in range(round(ry * 2)):
            c.rect(x - rx - (j > 3), y - 2 + j, 6 - (j > ry * 2 - 3), 1, "wood1" if j % 5 == 4 else "wood2")
    elif HAIR == "tails":
        c.ball(x - rx - 2, y + 5, 2.3, 4.5, "wood1", "wood2", "wood3")
        c.rect(x - rx - 1, y - 1, 3, 2, "pink0")


def front_hair(c, x, y, rx, ry):
    if HAIR == "long":
        c.rect(x - rx + 1, y, 3, ry + 3, "wood2"); c.rect(x - rx + 1, y, 1, ry + 3, "wood1")
    elif HAIR == "tails":
        c.ball(x + rx + 1, y + 6, 1.6, 3.5, "wood1", "wood2", "wood3")
        c.rect(x + rx - 1, y, 2, 2, "pink0")


def hat(c, x, y, rx, ry):
    brim = round(y - ry * .42)
    if HATKIND == "deer":
        for s in (-1, 1):
            bx, by = round(x + s * 4), round(y - ry)
            c.line(bx, by, bx + s * 2, by - 6, "wood3", 2)
            c.line(bx + s, by - 2, bx + s * 4, by - 4, "wood3")
            c.rect(bx + s * 5 - 1, by + 1, 3, 3, "wood2")
        c.rect(x - rx + 1, brim - 2, rx * 2 - 1, 2, "fire2")
        c.rect(x + 1, brim - 3, 3, 3, "fire4")
        return
    for px, py in c.inside(x, y - 1, rx + .5, ry + 1):
        u, v = (px + .5 - x) / rx, (py + .5 - y) / ry
        if v < -.42:
            c.px(px, py, HAT[0] if u < -.45 else HAT[2] if u > .35 else HAT[1])
    if HATKIND == "santa":                       # 뒤로 접혀 내려오는 고깔
        for i in range(9):
            c.rect(x - 2 - i, y - ry - 2 + i * i * .11, 4, 5 - i * .35, HAT[0] if i > 5 else HAT[1])
        c.ball(x - 11, y - ry + 7, 2.5, 2.5, "snow1", "snow3", "snow4")
    else:
        c.ball(x - 1, y - ry - 1.5, 2.5, 2.5, "snow1", "snow3", "snow4")
    c.rect(x - rx + .5, brim - 1, rx * 2, 2, "snow3")
    c.rect(x - rx + .5, brim, rx * .8, 1, "snow1")


def draw(hx=0, hy=0, hrx=7.5, hry=6.5, bw=11, bh=8, by=0, feet=((-3, 0), (3, 0)),
         arm_f=(4, -8), arm_b=(-5, -8), eye="open", tail=(-7, 1), smear=None, lean=0):
    c = Canvas(W, H)
    base = FOOT - 3 + by                      # 몸통 아래쪽
    top = base - bh
    bx = CX + lean
    head_y = top - hry + 2 + hy
    head_x = bx + 1 + hx
    back_hair(c, head_x, head_y, hrx, hry)
    # 목도리 꼬리 (뒤)
    c.line(bx - 2, top + 1, bx + tail[0], top + tail[1], "fire3", 2)
    c.rect(bx + tail[0] - 1, top + tail[1], 2, 3, "fire4")
    # 뒤쪽 팔과 발
    c.line(bx - 2, top + 3, bx + arm_b[0], base + arm_b[1] + 5, COAT[0], 2)
    c.ellipse(bx + arm_b[0] + .5, base + arm_b[1] + 6, 2, 2, "fire1")
    for i, (fx, lift) in enumerate(feet):
        c.rect(CX + fx - 2, FOOT - 4 - lift, 4, 2, COAT[0] if i == 0 else "wood1")
        c.rect(CX + fx - 2, FOOT - 3 - lift, 5, 2, "wood1" if i == 0 else "wood2")
    # 몸통
    for y in range(int(bh)):
        t = y / max(bh - 1, 1)
        w = bw - 2 + round(2 * t)
        for x in range(w):
            k = x / w
            c.px(bx - w // 2 + x, top + y, COAT[0] if k < .25 else COAT[2] if k > .8 and t < .7 else COAT[1])
    c.rect(bx - bw // 2, base - 1, bw, 1, "snow2")
    # 머리
    c.ball(head_x, head_y, hrx, hry, "skin1", "skin2", "skin2", .75)
    # 머리카락: 뒤통수와 앞머리
    for x, y in c.inside(head_x, head_y, hrx, hry):
        u, v = (x + .5 - head_x) / hrx, (y + .5 - head_y) / hry
        if u < -.42 or v < -.12 or (u < -.2 and v < .3):
            c.px(x, y, "wood1" if u < -.6 else "wood2")
        elif v < .08 and u > .55:
            c.px(x, y, "wood3")
    hat(c, head_x, head_y, hrx, hry)
    front_hair(c, head_x, head_y, hrx, hry)
    # 얼굴
    ex, ey = int(head_x), int(round(head_y + hry * .18))
    if eye == "open":
        for x in (ex, ex + 4):
            c.rect(x, ey, 1, 3, "night0")
        c.px(ex + 2, ey + 3, "skin0")
    elif eye == "happy":
        for x in (ex, ex + 4):
            c.px(x - 1, ey + 1, "night0"); c.px(x, ey, "night0"); c.px(x + 1, ey + 1, "night0")
        c.rect(ex + 1, ey + 3, 2, 1, "fire1")
    elif eye == "shut":
        for x in (ex - 1, ex + 3):
            c.rect(x, ey + 1, 2, 1, "night0")
        c.rect(ex + 1, ey + 3, 2, 1, "fire1")
    elif eye == "dizzy":
        for x in (ex, ex + 4):
            s = 1 if x == ex else -1             # > < 모양
            c.px(x - s, ey, "night0"); c.px(x, ey + 1, "night0"); c.px(x - s, ey + 2, "night0")
        c.rect(ex + 1, ey + 4, 2, 1, "fire1")
    c.px(ex - 2, ey + 3, "pink0"); c.px(ex - 1, ey + 3, "pink0"); c.px(ex + 5, ey + 3, "pink0")
    # 목도리와 앞팔
    c.rect(bx - 4, top, 10, 2, "fire4"); c.rect(bx - 4, top + 1, 4, 1, "fire3")
    c.line(bx + 1, top + 3, bx + arm_f[0], base + arm_f[1] + 5, COAT[1], 2)
    c.ball(bx + arm_f[0] + 1, base + arm_f[1] + 6, 2, 2, "fire1", "fire2", "fire2")
    c.outline("night0")
    if smear:
        smear(c)
    return c


def throw_smear(c):
    """던지는 순간 팔이 지나간 자리 (스미어)"""
    for a in range(-80, 50, 3):
        r = math.radians(a)
        for d in range(11, 11 + round(5 * (a + 80) / 130) + 1):
            x, y = CX + 3 + math.cos(r) * d, FOOT - 11 + math.sin(r) * d * .95
            c.px(x, y, "snow4" if d < 14 else "blue2")


def dash_smear(c):
    """대시: 뒤로 길게 번진 선"""
    for y, n, col in ((8, 10, "fire2"), (12, 7, "snow3"), (15, 13, "wood2"), (19, 9, "skin2"),
                      (23, 14, "fire4"), (26, 11, COAT[1]), (29, 12, COAT[2])):
        for x in range(CX - 7 - n, CX - 6):
            if (x, y) not in c.p or c.p[x, y] == "night0":
                c.px(x, y, col)
                if x > CX - 7 - n // 2:
                    c.px(x, y + 1, col)


def frames():
    out = []
    # 0-3 서 있기
    for b in (0, 0, 1, 1):
        out.append(draw(hy=b, tail=(-7, 2 + b)))
    # 4-11 걷기 8장
    for i in range(8):
        a = i / 8 * math.tau
        f = [(round(math.cos(a + o) * 4), max(0, round(math.sin(a + o) * 3))) for o in (math.pi, 0)]
        bob = -1 if i % 4 in (1, 2) else 0
        s = round(math.cos(a) * 3)
        out.append(draw(by=bob, feet=f, arm_f=(3 - s, -8), arm_b=(-4 + s, -8), tail=(-8, 1 + i % 2 * 2), lean=1))
    # 12 웅크리기
    out.append(draw(hrx=8, hry=6, bw=13, bh=6, hy=1, feet=((-4, 0), (4, 0)), arm_f=(3, -7), arm_b=(-7, -7), tail=(-7, 3), eye="shut", lean=-1))
    # 13 뛰어오르기(길쭉) 14 떨어지기 15 착지(납작)
    out.append(draw(hrx=7, hry=7.5, bw=9, bh=9, by=-1, feet=((-3, 0), (2, 1)), arm_f=(6, -12), arm_b=(-6, -5), tail=(-6, 6)))
    out.append(draw(hrx=7.5, hry=7, bh=8, by=-2, feet=((-4, 1), (4, 2)), arm_f=(7, -13), arm_b=(-7, -13), tail=(-7, -5)))
    out.append(draw(hrx=9, hry=5.5, bw=15, bh=5, hy=1, feet=((-6, 0), (5, 0)), arm_f=(8, -5), arm_b=(-9, -5), tail=(-9, 1), eye="shut"))
    # 16-17 대시
    for t in (0, 2):
        out.append(draw(hrx=8.5, hry=6, hx=3, hy=1, bw=13, bh=7, by=-1, feet=((-7, 1), (-3, 0)), arm_f=(9, -8), arm_b=(-8, -6), tail=(-11, t), eye="shut", smear=dash_smear, lean=2))
    # 18 미끄러지기
    out.append(draw(hx=-2, bh=7, feet=((1, 0), (7, 1)), arm_f=(6, -11), arm_b=(-8, -9), tail=(4, -3), lean=-3))
    # 19 던지기 준비 20 던지는 순간 21 마무리
    out.append(draw(hx=-1, feet=((-4, 0), (4, 0)), arm_f=(-6, -13), arm_b=(6, -8), lean=-2))
    out.append(draw(hx=2, feet=((-6, 0), (5, 0)), arm_f=(9, -8), arm_b=(-7, -9), tail=(-9, 0), lean=2, smear=throw_smear, eye="shut"))
    out.append(draw(hx=2, hy=1, bh=7, feet=((-6, 0), (5, 0)), arm_f=(6, -4), arm_b=(-8, -10), tail=(-9, -1), lean=2))
    # 22 맞음
    out.append(draw(hx=-3, hy=-1, feet=((-1, 1), (5, 2)), by=-1, arm_f=(7, -12), arm_b=(-8, -12), tail=(6, -2), eye="dizzy", lean=-2))
    # 23-24 기절
    for b in (0, 1):
        out.append(draw(hx=b, hy=2, hrx=8, hry=6, bw=13, bh=5, feet=((-2, 0), (6, 0)), arm_f=(6, -5), arm_b=(-7, -5), tail=(-8, 3), eye="dizzy"))
    # 25 기쁨
    out.append(draw(by=-1, feet=((-3, 0), (3, 0)), arm_f=(8, -15), arm_b=(-8, -15), eye="happy", bh=9))
    return out


def build():
    """줄 번호 = 머리 x 12 + 모자 x 4 + 옷 (scripts/core/outfit.gd와 같은 순서)"""
    global COAT, HAIR, HATKIND
    rows = []
    for HAIR in HAIRS:
        for HATKIND in HATS:
            for COAT in COATS:
                rows.append(sheet(frames()))
    out = Canvas(rows[0].w, H * len(rows))
    for i, row in enumerate(rows):
        out.paste(row, 0, i * H)
    return {"player": out}
