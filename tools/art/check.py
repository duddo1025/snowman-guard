"""그림 검사: 색 개수, 칸 크기, 흑백에서도 캐릭터가 보이는지.  python tools/art/check.py"""
from PIL import Image

from palette import COLORS, ROOT

S = ROOT / "assets/sprites"
CELLS = {"player": (40, 36), "ember": (28, 28), "log": (44, 40), "boss": (96, 100), "rock": (24, 24),
         "snowman": (56, 64), "spark": (48, 48), "ring": (64, 64), "ring_floor": (128, 32), "ground": (16, 48), "touch": (36, 36)}


def gray(c):
    return .299 * c[0] + .587 * c[1] + .114 * c[2]


def pixels(im):
    return [p for p in im.convert("RGBA").getdata() if p[3]]


used, half, ok = set(), 0, True
for f in sorted(S.glob("*.png")):
    ps = pixels(Image.open(f))
    used |= {p[:3] for p in ps}
    half += sum(p[3] < 255 for p in ps)
    if f.stem in CELLS:
        w, h = Image.open(f).size
        good = w % CELLS[f.stem][0] == 0 and h % CELLS[f.stem][1] == 0
        ok &= good
        print(f"칸 {f.stem:10} {CELLS[f.stem]} x {w // CELLS[f.stem][0]}장 {'OK' if good else '어긋남'}")
print("쓴 색", len(used), "/ 팔레트", len(COLORS), "/ 팔레트 밖", len(used - set(COLORS.values())), "/ 반투명 점", half)

# 캐릭터 뒤에 오는 마을 배경과 밝기를 비교한다
back = [gray(p) for p in pixels(Image.open(S / "village.png").crop((0, 100, 560, 148)))]
mid = sorted(back)[len(back) // 2]
for n in ("player", "ember", "log", "boss", "rock", "snowman"):
    w, h = CELLS[n]
    g = [gray(p) for p in pixels(Image.open(S / f"{n}.png").crop((0, 0, w, h)))]
    bright = sum(v > mid + 40 for v in g) / len(g)
    print(f"흑백 {n:8} 배경보다 뚜렷이 밝은 부분 {bright:.0%} {'OK' if bright > .3 else '약함'}")
