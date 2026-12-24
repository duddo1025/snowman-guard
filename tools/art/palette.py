"""scripts/core/palette.gd 의 32색을 그대로 읽어 온다 (색은 그 파일 한 곳에서만 고친다)."""
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parents[2]
TEXT = (ROOT / "scripts/core/palette.gd").read_text(encoding="utf-8")
COLORS = {n: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
          for n, h in re.findall(r'"(\w+)": Color\("([0-9a-f]{6})"\)', TEXT)}
