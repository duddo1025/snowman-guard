"""불씨, 장작불, 거대 모닥불, 돌멩이"""
import math

from canvas import Canvas, sheet

FIRE = ("fire1", "fire2", "fire3", "fire4", "fire5")


def flame(c, cx, base, w, h, ph, cols=FIRE, sway=.16):
    """아래가 둥글고 위가 뾰족한 불꽃을 바깥색부터 겹쳐 그린다."""
    for k, col in enumerate(cols):
        s = 1 - k * .19
        ww, hh, bb = w * s, h * s * (1 - k * .04), base - k * .5
        for j in range(max(int(hh), 1)):
            t = j / hh
            half = ww / 2 * (math.sqrt(max(0, 1 - ((.32 - t) / .42) ** 2)) if t < .32 else (1 - (t - .32) / .68) ** .75)
            off = math.sin(ph + t * 4.5) * t * w * sway
            for x in range(round(cx + off - half), round(cx + off + half)):
                c.px(x, int(bb) - j - 1, col)


def face(c, x, y, big=1, mad=True, open_=False):
    g = 2 + big
    for i, s in ((x - g - big, -1), (x + g, 1)):
        c.rect(i, y, 1 + big, 2 + big, "night0")
        c.px(i + big, y, "snow4")
        if mad:
            for q in range(2 + big):
                c.px(i + (q if s < 0 else big - q), y - 2 - (0 if q > big // 2 else 1), "fire0")
    if open_:
        c.rect(x - big, y + 2 + big, 1 + 2 * big, 1 + big, "fire0")
    else:
        c.rect(x - big + 1, y + 3 + big, 2 * big - 1, 1, "fire0")


def ember():
    out = []
    specs = [(14, 19, 0, 0), (13, 21, 2, 1.6), (14, 19, 1, 3.1), (15, 17, 0, 4.7),   # 걷기 4
             (19, 13, 0, 1), (11, 23, 1, 0)]                                          # 납작, 길쭉(공격)
    for i, (w, h, lift, ph) in enumerate(specs):
        c = Canvas(28, 28)
        b = 26 - lift
        flame(c, 14, b, w, h, ph)
        d = 1 if i % 2 else -1
        c.rect(10 + d, 26 - (lift if d > 0 else 0), 3, 1, "fire0"); c.rect(15 - d, 26 - (lift if d < 0 else 0), 3, 1, "fire0")
        face(c, 14, b - 7 if h > 14 else b - 6, 1, True, i >= 4)
        c.outline("fire0")
        out.append(c)
    return sheet(out)


def log_body(c, cx, base, w, h):
    for y in range(h):
        inset = 1 if y in (0, h - 1) else 0
        for x in range(inset, w - inset):
            col = "wood3" if y < 2 else "wood1" if y > h - 4 else "wood2"
            if y in (4, h - 5) and x % 7 < 4 and x > 8:
                col = "wood1"
            c.px(cx - w // 2 + x, base - h + y, col)
    c.ellipse(cx - w / 2 + 3, base - h / 2, 3.2, h / 2, "wood3")
    c.ellipse(cx - w / 2 + 3, base - h / 2, 2, h / 2 - 2, "skin1")
    c.ellipse(cx - w / 2 + 3, base - h / 2, 1, h / 2 - 4, "wood2")


def log():
    out = []
    specs = [(30, 13, 18, 0, 0), (30, 13, 20, 1, 1.6), (30, 13, 18, 0, 3.1), (30, 13, 19, 1, 4.7),
             (34, 10, 13, 0, 1), (28, 15, 22, 2, 2)]
    for i, (w, h, fh, lift, ph) in enumerate(specs):
        c = Canvas(44, 40)
        b = 37 - lift
        for dx, m in ((-7, 0), (0, 1.3), (8, 2.6)):
            flame(c, 22 + dx, b - h + 4, 13, fh * (1 if dx == 0 else .75), ph + m, FIRE[1:])
        c.rect(14, 37, 4, 2, "wood0"); c.rect(26, 37, 4, 2, "wood0")
        log_body(c, 22, b, w, h)
        face(c, 25, b - h + 4, 1, True, i >= 4)
        c.outline("night0")
        out.append(c)
    return sheet(out)


def boss():
    out = []
    # 너비, 높이, 띄움, 흔들림, 입
    specs = [(60, 74, 0, 0, 0), (59, 77, 0, 1.6, 0), (60, 74, 0, 3.1, 0), (61, 71, 0, 4.7, 0),
             (74, 52, 0, 1, 1), (48, 84, 3, 2, 1), (80, 44, 0, 3, 1), (56, 72, 0, 5.5, 1)]
    for w, h, lift, ph, op in specs:
        c = Canvas(96, 100)
        b = 90 - lift
        flame(c, 48 - w * .30, b - 4, w * .5, h * .62, ph + 1, FIRE[:4])
        flame(c, 48 + w * .30, b - 4, w * .5, h * .56, ph + 2.6, FIRE[:4])
        flame(c, 48, b - 3, w * .86, h, ph)
        for s in (-1, 1):                         # 엇갈린 장작
            for q in range(-w // 2, w // 2):
                y = b + 2 - round(s * q * .14)
                for j in range(9):
                    c.px(48 + q, y - 4 + j, "wood3" if j < 2 else "wood1" if j > 6 else "wood2")
            ex = 48 - s * -1 * (w // 2 - 2)
            ey = b + 2 - round(.14 * (w // 2)) * (1 if s * (ex - 48) > 0 else -1)
            c.ellipse(ex, ey + 1, 4, 5, "wood3"); c.ellipse(ex, ey + 1, 2.5, 3.5, "skin1"); c.ellipse(ex, ey + 1, 1, 1.5, "wood2")
        fy = round(b - h * .40)
        for s in (-1, 1):
            x = 48 + s * 11
            c.ellipse(x, fy, 5, 6 if h > 50 else 5, "night0")
            c.rect(x + 1, fy - 4, 2, 3, "snow4")
            for q in range(-6, 7):
                c.rect(x + q, fy - 9 + round(-s * q * .5), 1, 3, "fire0")
        if op:
            c.ellipse(48, fy + 11, 8, 5, "fire0"); c.rect(44, fy + 7, 3, 3, "snow4"); c.rect(50, fy + 7, 3, 3, "snow4")
        else:
            for q in range(-6, 7):
                c.rect(48 + q, fy + 9 + (abs(q) % 4 > 1), 1, 2, "fire0")
        c.rect(48 - 21, fy + 6, 5, 2, "pink0"); c.rect(48 + 17, fy + 6, 5, 2, "pink0")
        c.outline("night0")
        out.append(c)
    return sheet(out)


def rock():
    out = []
    radii = [9.5, 8.3, 9.2, 8.6, 9.6, 8.2, 9.1, 8.7, 9.4]
    for i in range(8):
        c = Canvas(24, 24)
        a0 = i / 8 * math.tau
        for x, y in c.inside(12, 13, 10, 10):
            dx, dy = x + .5 - 12, y + .5 - 13
            a = (math.atan2(dy, dx) - a0) % math.tau / math.tau * len(radii)
            k = int(a) % len(radii)
            r = radii[k] + (radii[(k + 1) % len(radii)] - radii[k]) * (a - int(a))
            if math.hypot(dx, dy) <= r:
                v = dx / r * .6 - dy / r * .8
                c.px(x, y, "snow1" if v > .55 else "night4" if v < -.35 else "snow0" if v > .1 else "night5")
        for a, d, n in ((.4, 5, 3), (2.4, 4, 2), (4.3, 6, 3)):     # 금 간 자국이 굴러간다
            x, y = 12 + math.cos(a + a0) * d, 13 + math.sin(a + a0) * d
            c.line(x, y, x + math.cos(a0) * n, y + math.sin(a0) * n, "night3")
        c.outline("night0")
        out.append(c)
    return sheet(out)


def build():
    return {"ember": ember(), "log": log(), "boss": boss(), "rock": rock()}
