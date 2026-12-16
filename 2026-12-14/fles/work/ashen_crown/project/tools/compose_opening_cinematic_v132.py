"""Compose the Ashen Crown ensemble prologue cue from scratch.

The ~56.7 second, 22.05 kHz mono cue is a linear cinematic score, not a
regional loop. It follows the current Valdris ensemble scene and leaves room
for the existing in-game crossfade to the looping Valdris exploration theme.
All tones are synthesized here with the Python standard library: no samples,
third-party assets, or voice acting are included.
"""
from __future__ import annotations

import math
import struct
import wave
from pathlib import Path


RATE = 22_050
BPM = 72.0
BEAT = 60.0 / BPM
BAR = 4.0 * BEAT
BARS = 17
DURATION = BAR * BARS
OUT = Path(__file__).resolve().parents[1] / "audio" / "music_opening_cinematic.wav"
TAU = math.tau
ROOT = 110.0  # A2: the opening and Valdris home theme share a tonal center.
MINOR = (0, 2, 3, 5, 7, 8, 10)


def hz(note: int) -> float:
    return ROOT * (2.0 ** (note / 12.0))


def scale_note(degree: int, octave: int = 0) -> int:
    octaves, index = divmod(degree, len(MINOR))
    return MINOR[index] + 12 * (octave + octaves)


def note(signal: list[float], at: float, length: float, semitones: int,
         gain: float, voice: str, seed: float = 0.0) -> None:
    start = max(0, int(at * RATE))
    count = min(int(length * RATE), len(signal) - start)
    if count <= 0:
        return
    frequency = hz(semitones)
    phase = 0.0
    for i in range(count):
        t = i / RATE
        remain = length - t
        if voice == "bow":
            attack, release = 0.42, 0.65
            envelope = min(1.0, t / attack) * min(1.0, remain / release)
            vibrato = 0.016 * math.sin(TAU * 4.65 * t + seed)
            phase += TAU * frequency * (1.0 + vibrato) / RATE
            tone = (math.sin(phase) + 0.25 * math.sin(phase * 2.006 + 0.12)
                    + 0.065 * math.sin(phase * 3.01 + 0.34))
            tone *= 0.91 + 0.09 * math.sin(TAU * 0.17 * t + seed)
        elif voice == "bass":
            attack, release = 0.62, 0.55
            envelope = min(1.0, t / attack) * min(1.0, remain / release)
            phase += TAU * frequency / RATE
            tone = math.sin(phase) + 0.12 * math.sin(phase * 2.0 + 0.1)
        elif voice == "bell":
            envelope = min(1.0, t * 120.0) * math.exp(-t * 1.75)
            phase += TAU * frequency / RATE
            tone = (math.sin(phase) + 0.28 * math.sin(phase * 2.71 + 0.13)
                    + 0.09 * math.sin(phase * 5.43 + 0.42))
        elif voice == "harp":
            envelope = min(1.0, t * 85.0) * math.exp(-t * 2.15)
            phase += TAU * frequency / RATE
            tone = (math.sin(phase) + 0.24 * math.sin(phase * 2.003 + 0.08)
                    + 0.07 * math.sin(phase * 3.01 + 0.2))
        elif voice == "horn":
            attack, release = 0.30, 0.40
            envelope = min(1.0, t / attack) * min(1.0, remain / release)
            vibrato = 0.010 * math.sin(TAU * 5.0 * t + seed)
            phase += TAU * frequency * (1.0 + vibrato) / RATE
            tone = (math.sin(phase) + 0.34 * math.sin(phase * 2.0 + 0.08)
                    + 0.12 * math.sin(phase * 3.0 + 0.26))
        else:
            raise ValueError(voice)
        signal[start + i] += gain * envelope * tone


def add_chord(signal: list[float], bar_index: int, degrees: tuple[int, ...],
              intensity: float, duration_bars: float = 0.93) -> None:
    start = bar_index * BAR
    length = BAR * duration_bars
    for lane, degree in enumerate(degrees):
        semitone = MINOR[degree % len(MINOR)] + 12 * (degree // len(MINOR))
        # The pad stays low in the mix so subtitles and character performance
        # remain the center of the scene on small laptop speakers.
        note(signal, start, length, semitone - 12, intensity * (0.78 if lane == 0 else 0.48),
             "bow", bar_index * 0.31 + lane * 0.7)
    bass_degree = MINOR[degrees[0] % len(MINOR)] + 12 * (degrees[0] // len(MINOR)) - 24
    note(signal, start, length * 0.92, bass_degree, intensity * 0.62, "bass")


def soft_swell(signal: list[float], at: float, length: float,
               semitones: tuple[int, int], gain: float, seed: float) -> None:
    # Two held bow notes form an intimate, non-vocal rise under the dialogue.
    for index, pitch in enumerate(semitones):
        note(signal, at, length, pitch, gain * (0.64 if index == 0 else 0.44), "bow", seed + index)


def add_room_taps(signal: list[float]) -> None:
    # Short, quiet early reflections add space without a long or muddy tail.
    dry = signal.copy()
    delay_a = int(0.17 * RATE)
    delay_b = int(0.29 * RATE)
    for i in range(len(signal)):
        if i >= delay_a:
            signal[i] += dry[i - delay_a] * 0.095
        if i >= delay_b:
            signal[i] += dry[i - delay_b] * 0.035


def compose() -> list[float]:
    signal = [0.0] * int(DURATION * RATE)

    # The first two bars preserve silence around the title; the bell-like
    # figure enters as a question, not as a triumphant fanfare.
    chords = [
        (0, 4, 0), (6, 2, 5), (5, 2, 4), (4, 1, 3),
        (0, 2, 4), (5, 2, 4), (3, 1, 5), (4, 2, 4),
        (0, 2, 5), (5, 2, 4), (3, 1, 4), (4, 2, 5),
        (5, 2, 4), (4, 2, 3), (0, 2, 4), (0, 4, 0),
        (0, 2, 4),
    ]
    for bar_index, chord in enumerate(chords):
        if bar_index < 2:
            intensity = 0.042
        elif bar_index < 4:
            intensity = 0.052
        elif bar_index < 7:
            intensity = 0.034  # give Nessa, Bram and Elowen clear space
        elif bar_index < 10:
            intensity = 0.060  # Mira's missing-brother reveal
        elif bar_index < 12:
            intensity = 0.047
        elif bar_index < 14:
            intensity = 0.053  # the voice remembers its sister
        else:
            intensity = 0.043  # settle into the chapter card and handoff
        add_chord(signal, bar_index, chord, intensity)

    # The story cell is a six-note A-minor witness motif. Its fragments recur
    # around the census question, the memory in the bell and Mira's last line.
    # All timings follow the current authored cutscene (about 52.7 seconds).
    motif = [0, 3, 7, 5, 3, 0]
    for i, (offset, degree) in enumerate(zip((1.8, 2.9, 4.15, 5.35, 7.2, 9.1), motif)):
        note(signal, offset, 1.8 if i < 4 else 2.2,
             scale_note(degree, 2), 0.038 if i < 4 else 0.032, "bell", i * 0.4)
    # A home-colored answer rests between the village shot and first speaker.
    for at, degree in ((9.4, 4), (10.75, 2), (12.0, 0)):
        note(signal, at, 1.05, MINOR[degree] + 24, 0.026, "harp", at)

    # Subtle harmonic turns are timed to the dialogue's emotional changes.
    soft_swell(signal, 22.6, 5.8, (-12, -5), 0.020, 1.4)
    soft_swell(signal, 27.6, 5.6, (-10, -3), 0.029, 2.1)
    soft_swell(signal, 33.1, 3.3, (-12, -5), 0.021, 3.2)

    # Aldric's humane response gets warmth; the missing census entry then
    # changes the motif's last note so the mystery remains unresolved.
    note(signal, 34.0, 2.3, 12, 0.055, "horn", 0.7)
    note(signal, 35.4, 2.0, 15, 0.040, "bow", 1.1)
    for at, degree in ((38.0, 7), (39.25, 5), (40.4, 3)):
        note(signal, at, 1.7, scale_note(degree, 1), 0.030, "harp", at)
    note(signal, 41.0, 2.2, -12, 0.039, "bass")

    # The bell's memory returns one octave higher and slower, with no sung
    # syllables or synthetic speech. Its high notes stay quiet under captions.
    for at, degree in ((44.8, 0), (46.0, 3), (47.2, 7), (48.55, 5)):
        note(signal, at, 2.25, scale_note(degree, 3), 0.032, "bell", at * 0.1)
    soft_swell(signal, 47.0, 5.7, (-12, -5), 0.018, 5.1)
    # Mira's final thought changes the phrase from question to costly hope.
    for at, degree in ((49.1, 7), (50.0, 5), (50.9, 3), (51.9, 0)):
        note(signal, at, 1.9, scale_note(degree, 2), 0.026, "harp", at * 0.2)
    note(signal, 50.0, 4.8, 0, 0.031, "bass")
    note(signal, 50.0, 4.8, 7, 0.021, "bow", 2.7)

    # A soft low punctuation just before the visible bell SFX, never another
    # bell hit; this avoids masking the actual in-world clapper recording.
    note(signal, 11.9, 0.62, -24, 0.022, "bass")

    add_room_taps(signal)

    # The game changes back to Valdris at roughly 52.7s and crossfades over
    # 2.8s. Let the cinematic cue breathe into that handoff and end quietly.
    fade_start = int(51.9 * RATE)
    fade_end = len(signal)
    for i in range(fade_start, fade_end):
        amount = (i - fade_start) / max(1, fade_end - fade_start - 1)
        # cosine keeps both loudness and slope gentle at the end
        signal[i] *= 0.5 + 0.5 * math.cos(math.pi * amount)
    return signal


def main() -> None:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    samples = compose()
    peak = max(max(abs(sample) for sample in samples), 1e-9)
    gain = min(0.78 / peak, 4.0)
    normalized = [max(-1.0, min(1.0, sample * gain)) for sample in samples]
    rms = math.sqrt(sum(sample * sample for sample in normalized) / len(normalized))
    with wave.open(str(OUT), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(b"".join(struct.pack("<h", int(sample * 32767)) for sample in normalized))
    print(f"{OUT.name}: {len(samples) / RATE:.2f}s 22050 Hz mono PCM, peak={max(abs(s) for s in normalized):.3f}, rms={rms:.3f}")


if __name__ == "__main__":
    main()
