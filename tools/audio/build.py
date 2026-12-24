"""소리 전부 다시 만들기 (numpy와 ffmpeg 필요):  python tools/audio/build.py"""
import pathlib
import subprocess
import wave

import numpy as np

import effects
import songs
from synth import SR

OUT = pathlib.Path(__file__).resolve().parents[2] / "assets/audio"


def save(path, x):
    with wave.open(str(path), "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR)
        f.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())


for name, x in effects.build().items():
    x = x / np.abs(x).max() * .8
    save(OUT / "sfx" / f"{name}.wav", x)
    print(f"sfx {name:10} {len(x) / SR:.2f}s")
for name, x in songs.build().items():
    x = np.tanh(x * (.13 / np.sqrt(np.mean(x ** 2))) * 1.1) / 1.1    # 곡마다 크기를 맞춘다
    tmp = OUT / f"{name}.wav"
    save(tmp, x)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-c:a", "libvorbis", "-q:a", "3", OUT / "music" / f"{name}.ogg"], check=True)
    tmp.unlink()
    print(f"music {name:8} {len(x) / SR:.1f}s peak {np.abs(x).max():.2f}")
