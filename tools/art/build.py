"""그림 전부 다시 만들기:  python tools/art/build.py"""
import effects
import monsters
import player
import scenery
import snowman
from palette import ROOT

OUT = ROOT / "assets/sprites"

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for module in (player, monsters, snowman, scenery, effects):
        for name, canvas in module.build().items():
            canvas.image().save(OUT / f"{name}.png")
            print(name, canvas.w, "x", canvas.h)
