"""칩튠 소리 재료: 네모파, 세모파, 종소리, 잡음"""
import numpy as np

SR = 32000
RNG = np.random.default_rng(12)
NAMES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def hz(note):
    n = NAMES[note[0]] + (1 if "#" in note else -1 if "b" in note else 0) + 12 * (int(note[-1]) + 1)
    return 440 * 2 ** ((n - 69) / 12)


def t_(d):
    return np.arange(int(d * SR)) / SR


def wave(freq, d, kind="pulse", duty=.5):
    f = np.broadcast_to(np.asarray(freq, float), (int(d * SR),))
    ph = np.cumsum(f) / SR
    if kind == "sine":
        return np.sin(2 * np.pi * ph)
    if kind == "tri":
        return 4 * np.abs(ph % 1 - .5) - 1
    out = np.zeros(len(ph))                      # 배음을 더해 만든 네모파 (지직거림 방지)
    top = f.max()
    for k in range(1, 24):
        if k * top > SR * .45:
            break
        out += 2 / (k * np.pi) * np.sin(np.pi * k * duty) * np.cos(2 * np.pi * k * ph)
    return out


def bell(f, d):
    t = t_(d)
    return sum(a * np.sin(2 * np.pi * f * m * t) * np.exp(-t * q) for m, a, q in ((1, .7, 3.5), (2, .25, 6), (4.1, .16, 12)))


def noise(d, low=None, high=None):
    n = int(d * SR)
    s = np.fft.rfft(RNG.standard_normal(n))
    f = np.fft.rfftfreq(n, 1 / SR)
    if low:
        s *= 1 / (1 + (f / low) ** 4)
    if high:
        s *= 1 - 1 / (1 + (f / high) ** 4)
    o = np.fft.irfft(s, n)
    return o / np.abs(o).max()


def env(x, attack=.004, decay=None, release=.02):
    t = np.arange(len(x)) / SR
    e = np.minimum(t / attack, 1)
    if decay:
        e = e * np.exp(-t * decay)
    return x * e * np.clip((len(x) / SR - t) / release, 0, 1)


def sweep(a, b, d, kind="pulse", duty=.5, curve=1.0):
    return wave(a * (b / a) ** (np.linspace(0, 1, int(d * SR)) ** curve), d, kind, duty)


def mix(*parts):
    """(시작 초, 소리, 크기)를 겹친다"""
    n = max(int(s * SR) + len(x) for s, x, _ in parts)
    o = np.zeros(n)
    for s, x, g in parts:
        i = int(s * SR)
        o[i:i + len(x)] += x * g
    return o
