"""타격 효과, 아이콘, 경고 띠"""
import math

from PIL import Image, ImageDraw, ImageFont

from canvas import Canvas, sheet
from palette import ROOT


def spark():
    out = []
    for i in range(5):
        c = Canvas(48, 48)
        for k in range(8):
            a = k * math.tau / 8 + .2
            r0, r1 = (2 + i * 4.5, 9 + i * 3.6) if k % 2 else (1 + i * 4.8, 14 + i * 2.2)
            for q in range(int(r0 * 2), int(max(r1, r0 + 1) * 2)):
                t = (q / 2 - r0) / max(r1 - r0, 1)
                w = 3 - i * .5 - t * 2
                x, y = 24 + math.cos(a) * q / 2, 24 + math.sin(a) * q / 2
                c.rect(round(x), round(y), max(1, round(w)), max(1, round(w)), "snow4" if t < .5 else "fire5" if t < .8 else "fire4")
        if i < 2:
            c.ellipse(24, 24, 8 - i * 3, 8 - i * 3, "snow4")
        out.append(c)
    return sheet(out)


def ring(w, h):
    out = []
    n = 6
    for i in range(n):
        c = Canvas(w, h)
        t = 1 - (1 - (i + 1) / n) ** 2
        rx, ry = (w / 2 - 1) * t, (h / 2 - 1) * t
        th = max(1, 4 - i * .6)
        for x, y in c.inside(w / 2, h / 2, rx, ry):
            u, v = x + .5 - w / 2, y + .5 - h / 2
            if rx > th and ry > th * h / w and (u / (rx - th)) ** 2 + (v / max(ry - th * h / w, .5)) ** 2 < 1:
                continue
            if i < 4 or c.dither(x, y, .5 if i == 4 else .25):
                c.px(x, y, ["snow4", "fire5", "fire5", "snow3", "snow2", "snow1"][i])
        out.append(c)
    return sheet(out)


def art(rows, key, line="night0"):
    c = Canvas(len(rows[0]) + 2, len(rows) + 2)
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch in key:
                c.px(x + 1, y + 1, key[ch])
    if line:
        c.outline(line)
    return c


HEART = [".aa.bb.", "aaaabbb", "aaaaaba", "aaaaaaa", ".aaaaa.", "..aaa..", "...a..."]


def icons():
    snow = ["..s..", "s.s.s", ".sss.", "sssss", ".sss.", "s.s.s", "..s.."]
    dash = ["b..b...", ".b..b..", "..b..b.", "...b..b", "..b..b.", ".b..b..", "b..b..."]
    return {
        "heart": sheet([art(HEART, {"a": "fire2", "b": "pink0"}), art(HEART, {"a": "night3", "b": "night3"})]),
        "icon_dash": sheet([art(dash, {"b": "fire5"}), art(dash, {"b": "night4"})]),
        "arrow": art(["...a", "..aa", ".aaa", "aaaa", ".aaa", "..aa", "...a"], {"a": "fire4"}),
        "alert": art(["aaa", "aaa", "aaa", "aaa", ".a.", "...", "aaa", "aaa"], {"a": "fire5"}, "fire1"),
        "snowball": art([".aab.", "aabbb", "caabb", "ccaaa", ".cca."], {"a": "snow3", "b": "snow4", "c": "snow1"}),
        "flake": sheet([art(snow, {"s": "snow4"}, "blue1"),
                        art(["s...s", ".s.s.", "..s..", "sssss", "..s..", ".s.s.", "s...s"], {"s": "snow3"}, "blue1")]),
        "star": art(["..a..", ".aaa.", "aaaaa", ".aaa.", ".a.a."], {"a": "fire5"}, "wood1"),
    }


def banner():
    c = Canvas(640, 32)
    c.rect(0, 0, 640, 32, "fire1"); c.rect(0, 6, 640, 20, "night0")
    for x in range(-8, 640, 12):
        for j in range(5):
            c.rect(x + j, j, 6, 1, "fire4"); c.rect(x + 4 - j, 27 + j, 6, 1, "fire4")
    im = Image.new("1", (640, 40))
    d = ImageDraw.Draw(im)
    d.fontmode = "1"
    f = ImageFont.truetype(str(ROOT / "assets/fonts/Galmuri11.ttf"), 24)
    b = d.textbbox((0, 0), "W A R N I N G", font=f)
    d.text((320 - (b[0] + b[2]) // 2, 16 - (b[1] + b[3]) // 2), "W A R N I N G", font=f, fill=1)
    d.text((321 - (b[0] + b[2]) // 2, 16 - (b[1] + b[3]) // 2), "W A R N I N G", font=f, fill=1)
    for y in range(32):
        for x in range(640):
            if im.getpixel((x, y)):
                c.px(x, y, "fire5" if y < 16 else "fire4")
    return c


def touch():
    """아이폰 버튼: 왼쪽, 오른쪽, 점프, 대시, 던지기 / 윗줄 보통, 아랫줄 눌림"""
    out = Canvas(36 * 5, 72)
    for k in range(5):
        for down in (0, 1):
            c = Canvas(36, 36)
            for x, y in c.inside(18, 18, 16, 16):
                if down or c.dither(x, y, .5):
                    c.px(x, y, "night4" if down else "night1")
            for x, y in c.inside(18, 18, 17, 17):
                if ((x + .5 - 18) / 15.5) ** 2 + ((y + .5 - 18) / 15.5) ** 2 > 1:
                    c.px(x, y, "fire5" if down else "snow2")
            i = Canvas(36, 36)
            if k < 3:
                for j in range(8):
                    for q in range(-j, j + 1):
                        x, y = ((13 + j, 18 + q), (22 - j, 18 + q), (18 + q, 13 + j))[k]
                        i.px(x, y, "snow4")
            elif k == 3:
                for ox in (0, 7):
                    for q in range(-6, 7):
                        i.rect(17 + ox - abs(q) - 2, 18 + q, 3, 1, "fire5")
            else:
                i.ball(19, 18, 6, 6, "snow1", "snow3", "snow4")
                for y, n in ((14, 4), (18, 5), (22, 4)):
                    i.rect(11 - n, y, n, 1, "blue2")
            i.outline("night0")
            c.paste(i, 0, 0)
            out.paste(c, k * 36, down * 36)
    return out


def build():
    return {"spark": spark(), "ring": ring(64, 64), "ring_floor": ring(128, 32), "banner": banner(), "touch": touch(), **icons()}
