"""하늘, 언덕, 마을, 땅, 발판, 소품"""
import math
import random

from canvas import Canvas, sheet


def sky(bands, morning):
    c = Canvas(640, 240)                          # 넓은 화면에서도 모자라지 않게 크게 그린다
    n = len(bands) - 1
    for y in range(240):
        t = min(max(y - 40, 0) / 200, .999) * n
        for x in range(640):
            c.px(x, y, bands[int(t) + (1 if c.dither(x, y, t - int(t)) else 0)])
    r = random.Random(7)
    mx, my = 436, 146
    if morning:
        c.ellipse(320, 196, 34, 34, "fire5"); c.ellipse(320, 196, 28, 28, "snow4")
    else:
        for _ in range(190):
            x, y = r.randrange(640), r.randrange(180)
            c.px(x, y, r.choice(["night5", "snow0", "snow2", "fire5"]))
        for x, y in ((60, 60), (150, 130), (210, 80), (290, 120), (356, 70), (455, 140), (520, 50), (600, 110), (245, 24)):
            c.px(x, y, "snow4")
            for d in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                c.px(x + d[0], y + d[1], "night5")
        for x, y in c.inside(mx, my, 25, 25):      # 달무리는 망점으로
            if c.dither(x, y, .3):
                c.px(x, y, "night4")
        c.ball(mx, my, 15, 15, "fire4", "fire5", "snow4", .5)
        for x, y, q in ((-5, -3, 3), (4, 5, 2), (-3, 7, 2)):
            c.ellipse(mx + x, my + y, q, q, "fire4")
    return c


def hills():
    c = Canvas(760, 180)
    for amp, base, f, body, cap in ((16, 96, .021, "night2", "night3"), (11, 116, .034, "night3", "night4")):
        for x in range(760):
            y = base - amp * math.sin(x * f + amp) - amp * .5 * math.sin(x * f * 2.3 + 1)
            for j in range(int(y), 180):
                d = j - int(y)
                c.px(x, j, cap if d < 3 or (d < 8 and c.dither(x, j, .5)) else body)
    return c


def pine(c, x, base, h, cols, snow, lights=False):
    lv = max(3, h // 11)
    c.rect(x - 2, base - 5, 4, 5, "wood0")
    for i in range(lv):
        top = base - h + i * (h - 5) / (lv + .6)
        hh = (h - 5) / lv * 1.35
        for j in range(int(hh)):
            w = (j + 2) * (.42 + .1 * i)
            for q in range(-round(w), round(w) + 1):
                k = q / max(w, 1)
                col = cols[0] if k < -.35 else cols[2] if k > .5 else cols[1]
                if j < hh * .35 and k > -.3:
                    col = snow
                c.px(x + q, top + j, col)
    if lights:
        r = random.Random(3)
        for _ in range(13):
            j = r.uniform(.3, .92)
            w = j * h * .25
            c.rect(x + r.uniform(-w, w), base - h + j * h, 2, 2, r.choice(["fire4", "fire2", "fire5", "blue2", "pink0"]))
        for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1), (0, -2), (2, 0), (-2, 0), (1, 1), (-1, 1), (-2, 2), (2, 2)):
            c.px(x + dx, base - h - 1 + dy, "fire5" if dx + dy == 0 else "fire4")


def house(c, x, base, w, h, r):
    c.rect(x, base - h, w, h, "night2")
    c.rect(x + w - 3, base - h, 3, h, "night3")
    rh = w // 2 - 2
    for j in range(rh):
        c.rect(x - 3 + j, base - h - j, w + 6 - 2 * j, 1, "wood1")
        c.rect(x + w - 2 - j, base - h - j, 5, 1, "snow2")
        c.rect(x - 3 + j, base - h - j, 4, 1, "snow0")
    c.rect(x + w - 10, base - h - rh + 1, 5, 9, "night2"); c.rect(x + w - 11, base - h - rh, 7, 2, "snow1")
    for i in range(max(1, w // 14)):
        wx = x + 5 + i * 13
        c.rect(wx, base - h + 6, 7, 8, "fire4"); c.rect(wx + 4, base - h + 6, 3, 4, "fire5")
        c.rect(wx + 3, base - h + 6, 1, 8, "wood1"); c.rect(wx, base - h + 9, 7, 1, "wood1")
        c.rect(wx - 1, base - h + 14, 9, 1, "snow1")


def village():
    c = Canvas(760, 180)
    r = random.Random(11)
    cols = ("green0", "green0", "green1")
    for x in range(8, 760, 21):
        pine(c, x + r.randrange(-6, 6), 151, r.randrange(26, 48), cols, "night5")
    for x, w, h in ((40, 32, 22), (150, 40, 26), (262, 30, 20), (352, 42, 28), (470, 34, 22), (570, 40, 26), (680, 32, 22)):
        house(c, x, 151, w, h, r)
    c.rect(0, 148, 760, 32, "night4")
    return c


def ground():
    """16칸 타일 4종 (세로 3칸)"""
    r = random.Random(5)
    out = []
    for v in range(4):
        c = Canvas(16, 48)
        for y in range(48):
            for x in range(16):
                if y < 3:
                    col = "snow4" if y == 0 else "snow3"
                elif y < 10:
                    col = "snow2" if c.dither(x, y, (y - 2) / 8) else "snow3"
                elif y < 20:
                    col = "snow1" if c.dither(x, y, (y - 9) / 10) else "snow2"
                else:
                    col = "snow0" if c.dither(x, y, (y - 19) / 9) else "snow1"
                c.px(x, y, col)
        for _ in range(v):
            x, y = r.randrange(2, 12), r.randrange(8, 26)
            c.rect(x, y, 3, 1, "snow0"); c.rect(x + 1, y - 1, 2, 1, "snow4")
        out.append(c)
    return sheet(out)


def platform():
    c = Canvas(88, 48)
    for x in (12, 72):
        c.rect(x, 12, 5, 32, "wood1"); c.rect(x + 3, 12, 2, 32, "wood2"); c.rect(x - 1, 41, 7, 3, "snow2")
    for i in range(18):
        c.px(17 + i, 14 + i // 1 if i < 9 else 30 - i, "wood1")
    c.rect(2, 7, 84, 6, "wood2"); c.rect(2, 11, 84, 2, "wood1"); c.rect(2, 7, 84, 1, "wood3")
    for x in range(12, 86, 15):
        c.rect(x, 7, 1, 6, "wood0")
    for x in range(88):
        h = round(1.4 + math.sin(x * .45) * 1.4)
        c.rect(x, 4 + (x in (0, 87)), 1, 4 + h, "snow3"); c.px(x, 4 + (x in (0, 87)), "snow4"); c.px(x, 7 + h, "snow1")
    for x, n in ((8, 4), (27, 6), (33, 3), (52, 5), (66, 4), (81, 6)):
        c.rect(x, 13, 2, n - 2, "blue2"); c.rect(x, 13 + n - 2, 1, 2, "snow3")
    c.outline("night1")
    return c


def lamp():
    c = Canvas(40, 72)
    for x, y in c.inside(20, 16, 19, 16):
        d = math.hypot((x - 20) / 19, (y - 16) / 16)
        if c.dither(x, y, .55 * (1 - d)):
            c.px(x, y, "fire4")
    c.rect(19, 24, 3, 47, "night1"); c.rect(21, 24, 1, 47, "night4"); c.rect(17, 68, 7, 3, "night1")
    c.rect(15, 9, 11, 14, "night0"); c.rect(16, 11, 9, 10, "fire4"); c.rect(18, 12, 6, 8, "fire5"); c.rect(20, 13, 3, 5, "snow4")
    c.rect(14, 7, 13, 2, "night0"); c.rect(15, 5, 11, 2, "snow3"); c.rect(17, 4, 7, 1, "snow4")
    return c


def tree():
    c = Canvas(64, 92)
    pine(c, 32, 90, 84, ("green0", "green1", "green2"), "snow2", True)
    c.outline("night1")
    for i, (x, col, rib) in enumerate(((10, "fire2", "fire5"), (43, "blue1", "snow4"), (52, "green2", "fire4"))):
        h = 9 - i
        c.rect(x, 91 - h, 10, h, col); c.rect(x + 4, 91 - h, 2, h, rib); c.rect(x + 2, 90 - h, 2, 1, rib); c.rect(x + 6, 90 - h, 2, 1, rib)
    return c


def build():
    return {"sky_night": sky(["night0", "night1", "night2", "night3", "night4"], False),
            "sky_morning": sky(["blue1", "blue2", "snow2", "skin2", "fire5"], True),
            "hills": hills(), "village": village(), "ground": ground(), "platform": platform(),
            "lamp": lamp(), "tree": tree()}
