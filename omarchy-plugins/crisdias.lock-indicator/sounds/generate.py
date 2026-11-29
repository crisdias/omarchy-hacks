#!/usr/bin/env python3
"""Gera os bipes do lock-indicator. Síntese portada de StateSounds.cs do
Clec Tec (https://github.com/crisdias/clec-tec-key-monitor): duas notas de
65 ms com 10 ms de pausa, seno + 10% de 3º harmônico, ataque de 6 ms,
amplitude 0,07. Rode de novo depois de ajustar."""
import math, struct, wave, os

RATE = 44100
HERE = os.path.dirname(os.path.abspath(__file__))

# Timbre original do Clec Tec: seno + 10% de 3º harmônico, amplitude 0,07.
CLEC = (.07, (.9, 0, .1))
# Num: mesmas notas, mas mais brilhante e com o dobro da amplitude (+6 dB).
# Alto-falante de notebook quase não reproduz 392-698 Hz; os harmônicos
# (2x e 3x) caem numa faixa que ele toca e o ouvido ainda percebe a nota grave.
NUM = (.14, (.55, .3, .15))

CUES = {
    "caps-on":  (880, 1174.66, CLEC),
    "caps-off": (880, 659.25, CLEC),
    "num-on":   (523.25, 698.46, NUM),
    "num-off":  (523.25, 392, NUM),
}

def note(freq, amp, mix):
    length = int(RATE * .065)
    out = []
    for i in range(length):
        t = i / RATE
        phase = 2 * math.pi * freq * t
        env = min(1, t / .006) * (1 - i / (length - 1)) ** 1.4
        w = sum(m * math.sin((k + 1) * phase) for k, m in enumerate(mix))
        out.append(round(32767 * amp * env * w))
    return out

for name, (a, b, (amp, mix)) in CUES.items():
    samples = note(a, amp, mix) + [0] * (RATE * 10 // 1000) + note(b, amp, mix)
    with wave.open(os.path.join(HERE, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", s) for s in samples))
