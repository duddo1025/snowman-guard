"""점을 하나씩 찍는 도화지. 색은 팔레트 이름으로만 쓴다."""
import math

from PIL import Image

from palette import COLORS

BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


class Canvas:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.p = {}

    def px(self, x, y, c):
        x, y = int(x), int(y)
        if 0 <= x < self.w and 0 <= y < self.h:
            if c is None:
                self.p.pop((x, y), None)
            else:
                self.p[x, y] = c

    def rect(self, x, y, w, h, c):
        for j in range(int(h)):
            for i in range(int(w)):
                self.px(x + i, y + j, c)

    def inside(self, cx, cy, rx, ry):
        for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1):
            for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1):
                if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1:
                    yield x, y

    def ellipse(self, cx, cy, rx, ry, c):
        for x, y in self.inside(cx, cy, rx, ry):
            self.px(x, y, c)

    def ball(self, cx, cy, rx, ry, dark, base, light, d=.55):
        """오른쪽 위에서 빛을 받는 둥근 덩어리"""
        for x, y in self.inside(cx, cy, rx, ry):
            v = ((x + .5 - cx) / rx) * .6 - ((y + .5 - cy) / ry) * .8
            self.px(x, y, light if v > d else dark if v < -d else base)

    def line(self, x0, y0, x1, y1, c, t=1):
        n = max(abs(x1 - x0), abs(y1 - y0), 1)
        for i in range(int(n) + 1):
            x, y = x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n
            self.rect(round(x), round(y), t, t, c)

    def outline(self, c):
        for (x, y) in list(self.p):
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if (x + dx, y + dy) not in self.p:
                    self.px(x + dx, y + dy, c)

    def paste(self, o, dx, dy):
        for (x, y), c in o.p.items():
            self.px(x + dx, y + dy, c)

    def dither(self, x, y, level):
        """level 0~1 비율만큼 점을 찍을지 정한다 (반투명 대신 쓰는 망점)"""
        return BAYER[y % 4][x % 4] < level * 16

    def image(self):
        im = Image.new("RGBA", (self.w, self.h))
        for (x, y), c in self.p.items():
            im.putpixel((x, y), COLORS[c] + (255,))
        return im


def sheet(frames):
    w, h = frames[0].w, frames[0].h
    out = Canvas(w * len(frames), h)
    for i, f in enumerate(frames):
        out.paste(f, i * w, 0)
    return out
