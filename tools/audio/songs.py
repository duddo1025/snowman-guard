"""배경 음악 5곡. 표기는 '음:박자', R은 쉼표, | 는 마디.
고요한 밤(1818), 징글벨(1857), 덱 더 홀(옛 웨일스 민요)은 저작권이 끝난 곡이고, defend와 boss는 새로 지었다."""
import numpy as np

from synth import SR, bell, env, hz, noise, t_, wave

CHORDS = {"C": "C3 E3 G3", "F": "F3 A3 C4", "G": "G3 B3 D4", "Am": "A3 C4 E4", "Dm": "D3 F3 A3", "E": "E3 G#3 B3",
          "Bb": "Bb3 D4 F4", "A": "A3 C#4 E4", "Gm": "G3 Bb3 D4"}

SILENT = """G4:1.5 A4:.5 G4:1 | E4:3 | G4:1.5 A4:.5 G4:1 | E4:3 | D5:2 D5:1 | B4:3 | C5:2 C5:1 | G4:3 |
A4:2 A4:1 | C5:1.5 B4:.5 A4:1 | G4:1.5 A4:.5 G4:1 | E4:3 | A4:2 A4:1 | C5:1.5 B4:.5 A4:1 | G4:1.5 A4:.5 G4:1 | E4:3 |
D5:2 D5:1 | F5:1.5 D5:.5 B4:1 | C5:3 | E5:3 | C5:1 G4:1 E4:1 | G4:1.5 F4:.5 D4:1 | C4:3 | C4:3"""
JINGLE = """E5:1 E5:1 E5:2 | E5:1 E5:1 E5:2 | E5:1 G5:1 C5:1.5 D5:.5 | E5:4 | F5:1 F5:1 F5:1.5 F5:.5 | F5:1 E5:1 E5:1 E5:.5 E5:.5 | E5:1 D5:1 D5:1 E5:1 | D5:2 G5:2 |
E5:1 E5:1 E5:2 | E5:1 E5:1 E5:2 | E5:1 G5:1 C5:1.5 D5:.5 | E5:4 | F5:1 F5:1 F5:1.5 F5:.5 | F5:1 E5:1 E5:1 E5:.5 E5:.5 | G5:1 G5:1 F5:1 D5:1 | C5:4 |
G4:1 E5:1 D5:1 C5:1 | G4:4 | G4:1 E5:1 D5:1 C5:1 | A4:4 | A4:1 F5:1 E5:1 D5:1 | B4:4 | G5:1 G5:1 F5:1 D5:1 | E5:4 |
G4:1 E5:1 D5:1 C5:1 | G4:4 | G4:1 E5:1 D5:1 C5:1 | A4:4 | A4:1 F5:1 E5:1 D5:1 | G5:1 G5:1 G5:1 G5:1 | A5:1 G5:1 F5:1 D5:1 | C5:2 G5:2"""
DECK = """G5:1.5 F5:.5 E5:1 D5:1 | C5:1 D5:1 E5:1 C5:1 | D5:.5 E5:.5 F5:.5 D5:.5 E5:1.5 D5:.5 | C5:1 B4:1 C5:2 |
G5:1.5 F5:.5 E5:1 D5:1 | C5:1 D5:1 E5:1 C5:1 | D5:.5 E5:.5 F5:.5 D5:.5 E5:1.5 D5:.5 | C5:1 B4:1 C5:2 |
D5:1.5 E5:.5 F5:1 D5:1 | E5:1.5 F5:.5 G5:1 D5:1 | E5:.5 F#5:.5 G5:1 A5:.5 B5:.5 C6:1 | B5:1 A5:1 G5:2 |
G5:1.5 F5:.5 E5:1 D5:1 | C5:1 D5:1 E5:1 C5:1 | A5:.5 A5:.5 A5:.5 A5:.5 G5:1.5 F5:.5 | E5:1 D5:1 C5:2"""
DEFEND = """A4:.5 C5:.5 E5:1 D5:.5 C5:.5 D5:1 | C5:.5 A4:.5 F4:1 A4:2 | G4:.5 C5:.5 E5:1 G5:.5 E5:.5 C5:1 | D5:1.5 B4:.5 G4:2 |
A4:.5 C5:.5 E5:1 A5:.5 G5:.5 E5:1 | F5:.5 E5:.5 C5:1 A4:2 | B4:.5 D5:.5 G5:1 F5:.5 D5:.5 B4:1 | E5:1 D5:.5 B4:.5 G#4:2 |
C5:1 E5:.5 C5:.5 F5:1 E5:1 | D5:1 B4:.5 D5:.5 G5:2 | E5:.5 E5:.5 G5:1 C6:1 B5:1 | A5:1.5 G5:.5 E5:2 |
F5:1 A5:.5 F5:.5 E5:1 C5:1 | D5:.5 E5:.5 F5:1 D5:2 | E5:1 G#4:1 B4:1 D5:1 | C5:.5 B4:.5 A4:1 R:2"""
BOSS = """D5:.5 R:.5 D5:.5 F5:.5 E5:.5 D5:.5 C#5:1 | D5:.5 R:.5 D5:.5 A5:.5 G#5:1 A5:1 | Bb5:.5 A5:.5 F5:.5 D5:.5 Bb4:1 D5:1 | C#5:.5 E5:.5 A5:1 G5:.5 E5:.5 C#5:1 |
D5:.5 R:.5 D5:.5 F5:.5 E5:.5 D5:.5 C#5:1 | G5:.5 F5:.5 E5:.5 D5:.5 G5:1 Bb5:1 | A5:.5 G5:.5 F5:.5 E5:.5 F5:.5 D5:.5 Bb4:1 | A4:1 C#5:1 E5:1 G5:1 |
F5:1.5 E5:.5 D5:2 | Bb5:1.5 A5:.5 G5:2 | E5:1 G5:1 C#5:1 E5:1 | D5:.5 A4:.5 F4:.5 A4:.5 D5:2 |
F5:.5 F5:.5 A5:1 F5:.5 D5:.5 A4:1 | G5:.5 G5:.5 Bb5:1 G5:.5 D5:.5 Bb4:1 | A5:.5 G5:.5 E5:.5 C#5:.5 A4:.5 C#5:.5 E5:.5 G5:.5 | A5:1 G#5:1 A5:2"""


def parse(text, beats):
    out, pos = [], 0.0
    for bar in text.replace("\n", " ").split("|"):
        start = pos
        for token in bar.split():
            n, b = token.split(":")
            out.append((pos, n, float(b)))
            pos += float(b)
        assert abs(pos - start - beats) < 1e-9, ("박자가 안 맞는 마디", bar)
    return out, pos


def render(text, chords, beats, bpm, lead, style):
    notes, total = parse(text, beats)
    chords = chords.split()
    assert len(chords) * beats == total, (len(chords), total)
    spb = 60 / bpm
    out = np.zeros(round(total * spb * SR))

    def put(beat, x, g):
        # 끝을 넘는 여운은 처음으로 돌려서 반복이 끊기지 않게 한다
        np.add.at(out, (int(beat * spb * SR) + np.arange(len(x))) % len(out), x * g)

    for at, n, b in notes:
        if n == "R":
            continue
        d = b * spb
        if lead == "bell":
            put(at, env(bell(hz(n) * 2, max(d, 1.4)), .002, None, .3), .5)
        else:
            t = t_(d * .92)
            f = hz(n) * (1 + .004 * np.sin(2 * np.pi * 5.5 * t) * np.clip(t * 5 - .8, 0, 1))
            x = env(wave(f, len(t) / SR, "pulse", lead), .005, 1.6, .03)
            put(at, x, .34); put(at + .75, x, .07)
    kick = env(wave(150 * np.exp(-t_(.14) * 22) + 42, .14, "sine"), .002, 18)
    snare = env(noise(.13, None, 1300), .001, 26)
    hat = env(noise(.04, None, 6000), .001, 70)
    jingle = env(noise(.11, None, 5200) * (.6 + .4 * np.sin(2 * np.pi * 3100 * t_(.11))), .002, 30)
    for i, name in enumerate(chords):
        tones = [hz(x) for x in CHORDS[name].split()]
        bar = i * beats
        for b in range(beats):
            low = tones[0] / 2 if b % 2 == 0 else tones[2] / 2 if tones[2] < 300 else tones[2] / 4
            if style == "calm":
                put(bar + b, env(bell(tones[b % 3], 1.0), .003, None, .2), .22)
                if b == 0:
                    put(bar, env(wave(tones[0] / 2, spb * beats * .95, "tri"), .03, .8, .1), .3)
                continue
            if style == "boss":
                for h in range(2):
                    put(bar + b + h * .5, env(wave(tones[0] / 2 * (1 if h == 0 else 2), spb * .42, "tri"), .003, 4), .5)
            else:
                put(bar + b, env(wave(low, spb * .8, "tri"), .004, 3), .46)
            for q in range(4):
                put(bar + b + q / 4, env(wave(tones[(b * 4 + q) % 3] * 2, spb * .2, "pulse", .125), .003, 9), .075)
            if style == "jolly":
                put(bar + b, jingle, .13); put(bar + b + .5, jingle, .07)
                put(bar + b, kick if b % 2 == 0 else snare, .42 if b % 2 == 0 else .12)
            else:
                put(bar + b, kick, .5) if style == "boss" or b % 2 == 0 else None
                put(bar + b, snare, .2) if b % 2 else None
                put(bar + b, hat, .07); put(bar + b + .5, hat, .11)
    return out


def build():
    return {
        "title": render(SILENT, "C C C C G G C C F F C C F F C C G G C C C G C C", 3, 104, "bell", "calm"),
        "collect": render(JINGLE, "C C C C F C G G C C C C F C G C C C C F F G G C C C C F F G G C", 4, 196, .25, "jolly"),
        "defend": render(DEFEND, "Am F C G Am F G E F G C Am F Dm E Am", 4, 150, .25, "drive"),
        "boss": render(BOSS, "Dm Dm Bb A Dm Gm Dm A Dm Gm A Dm Dm Gm A A", 4, 176, .5, "boss"),
        "ending": render(DECK, "C C G C C C G C G C G G C C F C", 4, 168, .25, "jolly"),
    }
