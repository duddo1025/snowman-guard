"""효과음"""
from synth import bell, env, hz, mix, noise, sweep, t_, wave


def tune(notes, step, d, duty=.25):
    return mix(*[(i * step, env(wave(hz(n), d, "pulse", duty), .003, 9), .6) for i, n in enumerate(notes)])


def build():
    boom = mix((0, env(sweep(140, 32, .5, "sine", curve=.5), .002, 6), 1), (0, env(noise(.35, 700), .002, 11), .7))
    return {
        "ui_move": env(wave(hz("E5"), .06, "pulse", .25), .002, 30),
        "ui_ok": tune(["C5", "E5", "G5", "C6"], .06, .16),
        "catch": mix((0, env(bell(hz("E6"), .22), .002), .7), (.05, env(bell(hz("B6"), .25), .002), .5)),
        "grow": tune(["G4", "C5", "E5", "G5"], .07, .2),
        "jump": env(sweep(280, 720, .15, "pulse", .25, .7), .003, 9),
        "land": env(noise(.09, 900), .002, 34),
        "slide": env(noise(.22, 5000, 1500), .02, 9, .1),
        "dash": mix((0, env(noise(.22, 6000, 900), .01, 13), .8), (0, env(sweep(900, 240, .18, "tri"), .004, 10), .4)),
        "throw": mix((0, env(noise(.1, 5000, 1200), .012, 24), .7), (0, env(sweep(520, 900, .08, "tri"), .004, 14), .4)),
        "hit": mix((0, env(noise(.1, 4200), .001, 30), .8), (0, env(sweep(420, 110, .11, "pulse", .5), .001, 18), .6)),
        "kill": mix((0, env(noise(.32, 7000, 2200), .003, 10), .6), (0, env(sweep(700, 90, .2, "pulse", .25), .002, 12), .6)),
        "melt": mix((0, env(noise(.35, 8000, 2800), .01, 8), .6), (0, env(sweep(330, 150, .22, "tri"), .003, 9), .8)),
        "hurt": mix((0, env(sweep(620, 170, .24, "pulse", .5), .002, 7), .7), (0, env(noise(.08, 3000), .001, 34), .5)),
        "stun": mix(*[(i * .13, env(sweep(900 - i * 110, 700 - i * 110, .12, "tri"), .004, 6), .7) for i in range(5)]),
        "alert": mix(*[(i * .2, env(wave(hz("A5"), .11, "pulse", .25), .003, 8), .6) for i in range(4)]),
        "rock_break": mix((0, env(noise(.25, 1600), .001, 14), 1), (.05, env(noise(.18, 2600), .001, 20), .6)),
        "warning": mix(*[(i * .34, env(sweep(420, 760, .3, "pulse", .5), .01, 1, .04), .55) for i in range(3)]),
        "boss_jump": env(sweep(90, 330, .32, "tri", curve=1.3), .01, 4),
        "boss_land": boom,
        "boss_die": mix(*[(i * .15, boom[:9000] * (1 - i * .05), .55) for i in range(8)],
                        (1.25, env(noise(1.2, 3000), .003, 3.5), .8), (1.25, env(sweep(200, 28, 1, "sine", curve=.5), .003, 3), 1)),
        "lose": tune(["E5", "D5", "C5", "B4", "A4"], .2, .42),
    }
