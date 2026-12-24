"""눈사람 3단계 x (보통, 납작, 길쭉, 걱정)"""
from canvas import Canvas, sheet

W, H = 56, 64


def snow_ball(c, cx, cy, rx, ry):
    for x, y in c.inside(cx, cy, rx, ry):
        u, v = (x + .5 - cx) / rx, (y + .5 - cy) / ry
        s = u * .6 - v * .8
        c.px(x, y, "snow4" if s > .5 else "snow3" if s > -.25 else "snow2" if s > -.55 else "snow1" if s > -.8 else "snow0")


def draw(stage, pose):
    c = Canvas(W, H)
    body, head = {1: (10, 7), 2: (14, 10), 3: (19, 13)}[stage]
    kx, ky = {"idle": (1, 1), "squash": (1.18, .8), "stretch": (.88, 1.14), "sad": (1.04, .95)}[pose]
    brx, bry, hrx, hry = body * kx, body * .82 * ky, head * kx, head * .9 * ky
    cx, by = 28, H - 1 - bry
    hy = by - bry - hry + 3 * stage ** .5
    if stage >= 2:                                 # 나뭇가지 팔
        up = 8 if pose != "sad" else -3
        for s in (-1, 1):
            x0, y0 = cx + s * (brx - 3), by - 3
            x1, y1 = cx + s * (brx + 6), by - 3 - up
            c.line(x0, y0, x1, y1, "wood2", 2)
            c.line(x1 - s * 2, y1 + (2 if up > 0 else -1), x1 + s * 2, y1 + 1, "wood2")
    snow_ball(c, cx, by, brx, bry)
    snow_ball(c, cx, hy, hrx, hry)
    e = round(head * .42)
    y = round(hy - 1)
    big = 2 if stage > 1 else 1
    for s in (-1, 1):
        x = cx + s * e - (big if s < 0 else 0)
        c.rect(x, y - big, big, big + 1, "night0")
        if pose == "sad":
            c.rect(x - (0 if s < 0 else 1), y - big - 3 + (1 if s < 0 else 1), big + 1, 1, "night2")
    c.rect(cx - e - 2, y + 2, 2, 1, "pink0"); c.rect(cx + e + 1, y + 2, 2, 1, "pink0")
    c.rect(cx, y + 1, 2 + stage, 2 if stage > 1 else 1, "fire3"); c.px(cx, y + 1, "fire4")
    if stage > 1:
        if pose == "sad":
            c.rect(cx - 2, y + 5, 4, 1, "night0"); c.px(cx - 3, y + 6, "night0"); c.px(cx + 2, y + 6, "night0")
            c.rect(cx + e + 3, y - 3, 2, 3, "blue2")
        else:
            c.px(cx - 3, y + 4, "night0"); c.rect(cx - 2, y + 5, 4, 1, "night0"); c.px(cx + 2, y + 4, "night0")
        n = round(hy + hry - 2)                    # 목도리
        w = round(hrx * .85)
        c.rect(cx - w, n, w * 2, 3, "fire2"); c.rect(cx - w, n + 2, w * 2, 1, "fire1")
        c.rect(cx + w - 6, n + 2, 4, 7, "fire2"); c.rect(cx + w - 6, n + 8, 4, 1, "fire4")
        for i in range(2):
            c.rect(cx - 1, round(by - 2 + i * 6 * ky), 2, 2, "night2")
    if stage == 3:                                 # 모자
        t = round(hy - hry + 2)
        c.rect(cx - 11, t, 22, 2, "night2")
        c.rect(cx - 7, t - 9, 14, 9, "night2"); c.rect(cx + 4, t - 9, 3, 7, "night4"); c.rect(cx - 7, t - 3, 14, 2, "fire2")
        c.rect(cx - 7, t - 10, 14, 1, "snow3")
    c.outline("night3")
    return c


def build():
    return {"snowman": sheet([draw(s, p) for s in (1, 2, 3) for p in ("idle", "squash", "stretch", "sad")])}
