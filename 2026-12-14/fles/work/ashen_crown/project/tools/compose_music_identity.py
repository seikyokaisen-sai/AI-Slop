"""Rebuild the Ashen Crown's five signature cues with original motifs.

Pure Python / standard-library only. Outputs small 22.05 kHz mono WAVs and does
not touch the existing sound effects, regional ambience, gameplay scripts, or
other music cues. The four-bar-ish thematic cells quote a shared bell theme in
the opening and Valdris, then transform it into each region's musical language.
"""
from __future__ import annotations

import math
import struct
import wave
from pathlib import Path


RATE = 22_050
LENGTH = 36.0
BEAT = 0.75  # 80 BPM; twelve 4/4 bars per loop.
OUT = Path(__file__).resolve().parents[1] / "audio"


def degree_hz(root: float, scale: list[int], degree: int, octave: int = 0) -> float:
    octaves, index = divmod(degree, len(scale))
    semitones = scale[index] + 12 * (octaves + octave)
    return root * 2.0 ** (semitones / 12.0)


def add_note(
    signal: list[float], start: float, duration: float, frequency: float,
    gain: float, voice: str,
) -> None:
    """Add one deterministic voice, wrapping its release across the loop edge."""
    total = len(signal)
    begin = int(start * RATE)
    count = max(1, int(duration * RATE))
    two_pi = 2.0 * math.pi
    for offset in range(count):
        t = offset / RATE
        remaining = duration - t
        if voice == "pluck":
            envelope = min(1.0, t * 90.0) * math.exp(-t * 3.7)
            phase = two_pi * frequency * t
            tone = math.sin(phase) + 0.34 * math.sin(phase * 2.003) + 0.12 * math.sin(phase * 3.01)
        elif voice == "bell":
            attack = min(1.0, t * 110.0)
            envelope = attack * math.exp(-t * 2.4)
            phase = two_pi * frequency * t
            tone = (math.sin(phase) + 0.21 * math.sin(phase * 2.71 + 0.19)
                    + 0.075 * math.sin(phase * 5.43 + 0.7))
        elif voice == "reed":
            attack = min(1.0, t / 0.15)
            release = min(1.0, max(0.0, remaining / 0.32))
            envelope = attack * release * (0.88 + 0.12 * math.sin(two_pi * 3.7 * t))
            phase = two_pi * frequency * t + 0.012 * math.sin(two_pi * 4.1 * t)
            tone = math.sin(phase) + 0.16 * math.sin(phase * 2.0 + 0.1) + 0.045 * math.sin(phase * 3.0)
        elif voice == "bow":
            attack = min(1.0, t / 0.26)
            release = min(1.0, max(0.0, remaining / 0.4))
            envelope = attack * release * (0.82 + 0.18 * math.sin(two_pi * 0.22 * t))
            phase = two_pi * frequency * t + 0.018 * math.sin(two_pi * 4.6 * t)
            tone = math.sin(phase) + 0.28 * math.sin(phase * 2.0 + 0.16) + 0.09 * math.sin(phase * 3.0)
        elif voice == "hammer":
            envelope = min(1.0, t * 130.0) * math.exp(-t * 5.0)
            phase = two_pi * frequency * t
            tone = (math.sin(phase) + 0.39 * math.sin(phase * 2.08 + 0.2)
                    + 0.18 * math.sin(phase * 3.83 + 0.6)
                    + 0.12 * math.sin(two_pi * 1_480.0 * t) * math.exp(-t * 36.0))
        elif voice == "drop":
            envelope = min(1.0, t * 150.0) * math.exp(-t * 6.4)
            phase = two_pi * frequency * t
            tone = math.sin(phase) + 0.24 * math.sin(phase * 2.72 + 0.2) + 0.08 * math.sin(phase * 5.4)
        elif voice == "stick":
            envelope = min(1.0, t * 200.0) * math.exp(-t * 18.0)
            phase = two_pi * frequency * t
            tone = math.sin(phase) * 0.6 + 0.25 * math.sin(two_pi * 1_780.0 * t) * math.exp(-t * 70.0)
        elif voice == "pad":
            attack = min(1.0, t / 0.8)
            release = min(1.0, max(0.0, remaining / 0.75))
            envelope = attack * release * (0.76 + 0.24 * math.sin(two_pi * 0.13 * t))
            phase = two_pi * frequency * t
            tone = math.sin(phase) + 0.18 * math.sin(phase * 2.0 + 0.25)
        else:
            raise ValueError(f"Unknown voice: {voice}")
        index = (begin + offset) % total
        signal[index] += gain * envelope * tone


def add_bed(signal: list[float], root: float, scale: list[int], mode: str, color: str) -> None:
    # Harmonic changes keep the loop moving; each chord is deliberately quiet
    # so the melody remains intelligible on laptop speakers.
    bar_seconds = BEAT * 4.0
    progression = [0, 5, 3, 4]
    for bar in range(12):
        start = bar * bar_seconds
        chord = progression[bar % len(progression)]
        if color == "greyfen":
            chord = [0, 3, 1, 4][bar % 4]  # avoid a comfortable tonic resolution
        elif color == "blackpine":
            chord = [0, 3, 4, 1][bar % 4]
        elif color == "cinderwatch":
            chord = [0, 3, 4, 2][bar % 4]
        for stack_degree, gain in ((chord, 0.035), (chord + 2, 0.019), (chord + 4, 0.014)):
            add_note(signal, start, bar_seconds + 0.18, degree_hz(root, scale, stack_degree, -1),
                     gain, "pad")
        add_note(signal, start, bar_seconds + 0.08, degree_hz(root, scale, chord, -2),
                 0.055 if mode != "prologue" else 0.035, "bow")


def add_motif(signal: list[float], root: float, scale: list[int], color: str, mode: str) -> None:
    # The A-minor bell figure [A C E D C A] becomes the opening/Valdris theme.
    # Each biome keeps its own contour, register, rhythm and instrument color.
    if mode == "prologue":
        main = [(0.0, 0), (1.0, 2), (2.0, 4), (3.0, 3), (4.0, 2), (6.0, 0)]
        answer = [(8.0, 4), (9.0, 3), (10.0, 2), (12.0, 1), (14.0, 0)]
        voice, octave, duration, gain = "bell", 1, 1.55, 0.105
    elif mode == "valdris":
        main = [(0.0, 0), (0.75, 2), (1.5, 4), (2.5, 3), (3.5, 2), (5.0, 0), (6.5, 1)]
        answer = [(8.0, 4), (9.0, 3), (10.0, 2), (12.0, 1), (13.0, 2), (14.5, 0)]
        voice, octave, duration, gain = "pluck", 2, 0.86, 0.11
    elif mode == "greyfen":
        main = [(0.0, 0), (1.5, 2), (2.0, 1), (4.0, 5), (6.0, 2), (7.5, 0)]
        answer = [(8.0, 3), (10.0, 1), (11.5, 2), (13.0, 4), (15.0, 0)]
        voice, octave, duration, gain = "reed", 2, 1.8, 0.085
    elif mode == "cinderwatch":
        main = [(0.0, 0), (0.5, 0), (1.5, 2), (2.0, 3), (3.5, 2), (4.5, 0), (6.0, 4), (7.0, 3)]
        answer = [(8.0, 0), (8.5, 2), (10.0, 3), (11.0, 5), (12.5, 4), (14.5, 0)]
        voice, octave, duration, gain = "hammer", 2, 0.68, 0.07
    elif mode == "blackpine":
        main = [(0.0, 0), (1.0, 3), (2.0, 2), (3.0, 1), (5.0, 4), (6.0, 3), (7.5, 0)]
        answer = [(8.0, 5), (9.5, 3), (11.0, 2), (13.0, 4), (14.0, 1), (15.5, 0)]
        voice, octave, duration, gain = "bow", 2, 1.1, 0.07
    else:
        raise ValueError(mode)

    for phrase in range(3):
        phrase_start = phrase * 16.0 * BEAT
        # Phrase two turns one note into a question; the final phrase closes on
        # the original cell so a loop returns naturally to its first note.
        for event_index, (beat_at, degree) in enumerate(main + answer):
            if phrase == 1 and event_index in (4, 10):
                degree = (degree + 1) % len(scale)
            if phrase == 2 and event_index in (3, 8):
                degree = (degree + 2) % len(scale)
            when = phrase_start + beat_at * BEAT
            target = degree_hz(root, scale, degree, octave)
            add_note(signal, when, duration, target, gain, voice)
            if mode in ("prologue", "valdris") and event_index in (0, 2, 4, 10):
                # A quiet high bell makes the shared six-note story motif audible
                # without turning the region cue into a generic chime loop.
                add_note(signal, when, 1.05, target * 2.0, 0.024, "bell")


def add_rhythm(signal: list[float], root: float, scale: list[int], mode: str) -> None:
    bar_seconds = BEAT * 4.0
    for bar in range(12):
        start = bar * bar_seconds
        if mode == "cinderwatch":
            # Muted forge hammer on the first beat, with a softer answering
            # strike on beat three and off-beat sparks.
            for offset, gain in ((0.0, 0.105), (1.5, 0.048), (2.75, 0.034)):
                add_note(signal, start + offset * BEAT, 0.42,
                         degree_hz(root, scale, 0, 0) * (2.15 if offset == 2.75 else 1.0), gain, "hammer")
            add_note(signal, start, 0.54, degree_hz(root, scale, 0, -1), 0.12, "stick")
        elif mode == "greyfen":
            for offset, degree in ((1.0, 5), (3.0, 3)):
                add_note(signal, start + offset * BEAT, 0.95,
                         degree_hz(root, scale, degree, 3), 0.022, "drop")
        elif mode == "blackpine":
            for offset in (2.5,):
                add_note(signal, start + offset * BEAT, 0.32,
                         degree_hz(root, scale, (bar + 2) % len(scale), 3), 0.018, "stick")
        elif mode == "valdris":
            add_note(signal, start + 2.0 * BEAT, 0.52,
                     degree_hz(root, scale, 0, 0), 0.028, "pluck")


def circular_reverb(signal: list[float], seconds: float, amount: float) -> None:
    delay = int(seconds * RATE)
    second = int((seconds * 1.73) * RATE)
    total = len(signal)
    source = signal.copy()
    for i in range(total):
        signal[i] = source[i] + source[(i - delay) % total] * amount
        signal[i] += source[(i - second) % total] * (amount * 0.38)


def prepare_loop(signal: list[float], crossfade_seconds: float = 0.075) -> list[float]:
    """Overlap the tail into the head so the last sample joins the first."""
    fade = max(2, int(crossfade_seconds * RATE))
    total = len(signal)
    loop = signal[fade:total - fade]
    denominator = fade - 1
    for i in range(fade):
        blend = i / denominator
        loop.append(signal[total - fade + i] * (1.0 - blend) + signal[i] * blend)
    return loop


def write_wav(name: str, signal: list[float]) -> None:
    peak = max(max(abs(value) for value in signal), 1e-9)
    gain = min(0.88 / peak, 1.8)
    path = OUT / name
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(b"".join(
            struct.pack("<h", int(max(-1.0, min(1.0, sample * gain)) * 32767))
            for sample in signal
        ))


def compose(name: str, root: float, scale: list[int], mode: str, reverb: float) -> None:
    signal = [0.0] * int(LENGTH * RATE)
    add_bed(signal, root, scale, mode, mode)
    add_motif(signal, root, scale, mode, mode)
    add_rhythm(signal, root, scale, mode)
    circular_reverb(signal, 0.19 if mode in ("greyfen", "blackpine") else 0.14, reverb)
    write_wav(name, prepare_loop(signal))


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    compose("music_prologue.wav", 110.0, [0, 2, 3, 5, 7, 10], "prologue", 0.22)
    compose("music_valdris.wav", 110.0, [0, 2, 3, 5, 7, 10], "valdris", 0.16)
    compose("music_greyfen.wav", 116.54, [0, 1, 5, 7, 8, 10], "greyfen", 0.31)
    compose("music_cinderwatch.wav", 98.0, [0, 2, 3, 7, 8, 11], "cinderwatch", 0.18)
    compose("music_blackpine.wav", 110.0, [0, 2, 3, 6, 7, 10], "blackpine", 0.27)


if __name__ == "__main__":
    main()
