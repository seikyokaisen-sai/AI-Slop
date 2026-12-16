"""Create original, reproducible Briar March music and field audio.

Standard-library synthesis only; no samples, network access, or third-party
material. The 48 s score and 36 s ambience are independent loopable WAVs. The
ferry-chain cue is a separate one-shot SFX, never baked into the score.
"""
from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path

RATE = 22_050
OUT = Path(__file__).resolve().parents[1] / "audio"
TAU = 2.0 * math.pi
BEAT = 0.75  # 80 BPM; 16 four-beat bars = 48 seconds.
ROOT = 103.83  # G#2; distinct from Valdris A2, Blackpine A2 and Greyfen Bb2.
SCALE = [0, 2, 3, 5, 7, 9, 10]  # G# Dorian color, with open fifths.


def hz(degree: int, octave: int = 0) -> float:
    octaves, index = divmod(degree, len(SCALE))
    return ROOT * 2.0 ** ((SCALE[index] + 12 * octaves + 12 * octave) / 12.0)


def note(buf: list[float], start: float, duration: float, freq: float,
         gain: float, voice: str) -> None:
    begin = int(start * RATE)
    count = max(1, int(duration * RATE))
    limit = len(buf)
    for i in range(count):
        absolute = begin + i
        if absolute >= limit:
            break
        t = i / RATE
        remain = duration - t
        phase = TAU * freq * t
        if voice == "reed":
            env = min(1.0, t / 0.16) * min(1.0, max(0.0, remain / 0.28))
            wobble = 0.012 * math.sin(TAU * 4.2 * t)
            tone = (math.sin(phase + wobble) + 0.22 * math.sin(phase * 2.01)
                    + 0.045 * math.sin(phase * 3.02 + 0.2))
        elif voice == "bow":
            env = min(1.0, t / 0.34) * min(1.0, max(0.0, remain / 0.45))
            wobble = 0.009 * math.sin(TAU * 4.7 * t)
            tone = (math.sin(phase + wobble) + 0.25 * math.sin(phase * 2.0 + 0.12)
                    + 0.07 * math.sin(phase * 3.0))
        elif voice == "pluck":
            env = min(1.0, t * 75.0) * math.exp(-t * 3.4)
            tone = math.sin(phase) + 0.28 * math.sin(phase * 2.003) + 0.08 * math.sin(phase * 3.01)
        elif voice == "drum":
            env = min(1.0, t * 100.0) * math.exp(-t * 10.0)
            sweep = 1.0 - min(1.0, t / 0.10)
            tone = math.sin(TAU * (66.0 - 22.0 * sweep) * t) + 0.12 * math.sin(phase * 2.0)
        else:
            raise ValueError(voice)
        buf[absolute] += gain * env * tone


def crossfade_loop(source: list[float], fade_seconds: float = 0.14) -> list[float]:
    fade = max(2, int(fade_seconds * RATE))
    out = source[fade:len(source) - fade]
    for i in range(fade):
        blend = i / float(fade - 1)
        out.append(source[len(source) - fade + i] * (1.0 - blend) + source[i] * blend)
    return out


def write_pcm(path: Path, samples: list[float], max_gain: float = 4.0) -> None:
    peak = max(max(abs(s) for s in samples), 1e-9)
    # Leave headroom for game mixing and inexpensive laptop speakers.
    gain = min(0.72 / peak, max_gain)
    ints = [max(-32768, min(32767, int(s * gain * 32767))) for s in samples]
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(b"".join(struct.pack("<h", sample) for sample in ints))


def compose_theme() -> list[float]:
    length = 48.0
    signal = [0.0] * int(length * RATE)
    bar = BEAT * 4.0
    chord_paths = [
        [0, 5, 3, 1],  # the local account's open fifth and dark third
        [0, 4, 3, 6],  # a slightly altered return, keeping the disagreement audible
        [0, 5, 2, 1],
        [0, 4, 3, 0],  # the road motif returns, without a triumphal cadence
    ]
    for measure in range(16):
        section = measure // 4
        degree = chord_paths[section][measure % 4]
        at = measure * bar
        # Low string bed; intentionally sparse below 100 Hz.
        for chord_degree, amount in ((degree, 0.030), (degree + 2, 0.018), (degree + 4, 0.012)):
            note(signal, at, bar + 0.1, hz(chord_degree, -1), amount, "bow")
        note(signal, at, bar * 0.92, hz(degree, -2), 0.036, "bow")

        # Muted pluck resembles worked rope and wooden road markers, not a drum loop.
        if measure % 2 == 0:
            note(signal, at + 1.5 * BEAT, 0.92, hz(degree + 4, 1), 0.055, "pluck")
        if section == 2:
            # One quiet work pulse in the middle section only.
            note(signal, at, 0.28, hz(degree, -2), 0.025, "drum")
            note(signal, at + 2.0 * BEAT, 0.24, hz(degree + 2, -2), 0.016, "drum")

    # A wooden two-note ferry/toll call, separated from the Valdris bell figure.
    for phrase_start in (0.6, 12.6, 24.6, 36.6):
        note(signal, phrase_start, 1.55, hz(4, 1), 0.070, "reed")
        note(signal, phrase_start + 2.25, 2.0, hz(1, 1), 0.064, "reed")

    # The three-note rising question appears only after the first road call.
    for start, third in ((16.1, 3), (28.1, 4)):
        note(signal, start, 0.92, hz(0, 1), 0.058, "reed")
        note(signal, start + 1.15, 0.92, hz(2, 1), 0.057, "reed")
        note(signal, start + 2.3, 1.25, hz(third, 1), 0.053, "reed")

    # A lower bowed answer answers the question after a breath.
    note(signal, 20.0, 2.2, hz(5, 0), 0.060, "bow")
    note(signal, 23.0, 3.0, hz(0, 0), 0.057, "bow")
    note(signal, 32.0, 2.2, hz(4, 0), 0.056, "bow")
    note(signal, 35.0, 3.0, hz(0, 0), 0.054, "bow")

    return crossfade_loop(signal)


def compose_ambience() -> list[float]:
    length = 36.0
    count = int(length * RATE)
    rng = random.Random(24031)
    out = [0.0] * count
    lowpass = 0.0
    # Rain-on-bracken air: filtered deterministic noise, with no sharp gusts.
    for i in range(count):
        t = i / RATE
        white = rng.random() * 2.0 - 1.0
        lowpass = lowpass * 0.998 + white * 0.002
        wind_shape = 0.70 + 0.18 * math.sin(TAU * t / 13.4) + 0.08 * math.sin(TAU * t / 7.1 + 1.4)
        bed = lowpass * 0.100 + white * 0.00005
        bed += math.sin(TAU * 43.7 * t + 0.18 * math.sin(TAU * t / 10.0)) * 0.010
        bed += math.sin(TAU * 65.4 * t + 0.12 * math.sin(TAU * t / 8.0)) * 0.005
        out[i] = bed * wind_shape

    # Sparse canopy drips: quiet, non-melodic, and not synchronized like music.
    for drip_time, freq, amp in ((2.7, 810, .035), (8.4, 620, .028), (15.3, 940, .030),
                                 (22.1, 720, .026), (29.7, 875, .032), (34.0, 560, .024)):
        start = int(drip_time * RATE)
        duration = 0.18
        for j in range(int(duration * RATE)):
            idx = start + j
            if idx >= count:
                break
            t = j / RATE
            env = math.exp(-t * 22.0) * min(1.0, t * 250.0)
            out[idx] += amp * env * math.sin(TAU * (freq - 190.0 * t) * t)
    return crossfade_loop(out, 0.75)


def compose_chain_sfx() -> list[float]:
    length = 2.2
    count = int(length * RATE)
    rng = random.Random(984)
    out = [0.0] * count
    # Two soft wood/iron pulls with a short chain rattle; kept modest for mix headroom.
    for onset, pitch, amp in ((0.12, 146.8, 0.20), (0.64, 174.6, 0.16), (1.33, 130.8, 0.13)):
        begin = int(onset * RATE)
        for j in range(int(0.34 * RATE)):
            idx = begin + j
            if idx >= count:
                break
            t = j / RATE
            envelope = math.exp(-t * 10.0) * min(1.0, t * 80.0)
            metallic = math.sin(TAU * pitch * t) + 0.28 * math.sin(TAU * pitch * 2.76 * t + 0.4)
            grit = (rng.random() * 2.0 - 1.0) * 0.16 * math.exp(-t * 18.0)
            out[idx] += amp * envelope * (metallic + grit)
    return out


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    write_pcm(OUT / "music_briar_march.wav", compose_theme())
    write_pcm(OUT / "ambience_briar_march.wav", compose_ambience(), max_gain=8.0)
    write_pcm(OUT / "sfx_briar_ferry_chain.wav", compose_chain_sfx())
    print("Wrote original Briar March music, ambience and ferry-chain SFX to", OUT)


if __name__ == "__main__":
    main()
