"""Generate six original, loopable regional ambience beds (stdlib only).

Outputs short mono WAV loops for Valdris, Greyfen, Cinderwatch, Blackpine and
the Crownscar/Vesper gates. The loops use filtered deterministic noise, quiet
tonal beds and sparse soft events rather than runtime emitters or heavy assets.
"""
from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path


RATE = 22_050
LOOP_SECONDS = 18.0
OUT = Path(__file__).resolve().parents[1] / "audio"
TAU = 2.0 * math.pi


def lp_alpha(cutoff: float) -> float:
    return 1.0 - math.exp(-TAU * cutoff / RATE)


def add_event(signal: list[float], at: float, duration: float, kind: str,
              frequency: float, gain: float, seed: int) -> None:
    """Add a soft resonant event, wrapping its tail into the next loop."""
    total = len(signal)
    begin = int(at * RATE)
    count = int(duration * RATE)
    rng = random.Random(seed)
    noise_state = 0.0
    noise_alpha = lp_alpha(1_350.0)
    for i in range(count):
        t = i / RATE
        fade = min(1.0, t / 0.012) * min(1.0, max(0.0, (duration - t) / 0.035))
        if kind == "bell":
            tone = (math.sin(TAU * frequency * t)
                    + 0.19 * math.sin(TAU * frequency * 2.71 * t + 0.12)
                    + 0.07 * math.sin(TAU * frequency * 5.43 * t + 0.4))
            envelope = math.exp(-t * 2.0)
            value = tone * envelope
        elif kind == "water":
            wobble = 1.0 + 0.018 * math.sin(TAU * 1.6 * t)
            phase = TAU * frequency * t * wobble
            tone = math.sin(phase) + 0.18 * math.sin(phase * 2.67 + 0.15)
            envelope = math.exp(-t * 4.2)
            value = tone * envelope
        elif kind == "forge":
            tone = (math.sin(TAU * frequency * t)
                    + 0.36 * math.sin(TAU * frequency * 1.93 * t + 0.18)
                    + 0.16 * math.sin(TAU * frequency * 3.37 * t + 0.52))
            envelope = math.exp(-t * 5.4)
            noise_state += noise_alpha * (rng.uniform(-1.0, 1.0) - noise_state)
            value = tone * envelope + noise_state * envelope * 0.16
        elif kind == "branch":
            gliss = frequency * (1.0 + 0.11 * t / duration)
            phase = TAU * (frequency * t + 0.055 * frequency * t * t / duration)
            value = (math.sin(phase) + 0.23 * math.sin(TAU * gliss * 1.51 * t + 0.2)) * math.exp(-t * 2.7)
        elif kind == "glass":
            beating = 0.016 * math.sin(TAU * 0.7 * t)
            phase = TAU * frequency * (1.0 + beating) * t
            value = (math.sin(phase) + 0.28 * math.sin(phase * 2.0 + 0.14)
                     + 0.11 * math.sin(phase * 3.01 + 0.3)) * math.exp(-t * 1.25)
        else:
            raise ValueError(kind)
        index = (begin + i) % total
        signal[index] += gain * value * fade


def loop_crossfade(signal: list[float], seconds: float = 0.72) -> list[float]:
    """Blend tail-to-head, then place the file seam at a quiet zero crossing."""
    overlap = min(int(seconds * RATE), len(signal) // 8)
    result = signal[overlap:len(signal) - overlap]
    for i in range(overlap):
        mix = i / max(1, overlap - 1)
        result.append(signal[len(signal) - overlap + i] * (1.0 - mix) + signal[i] * mix)
    seam = min(
        range(1, len(result)),
        key=lambda i: abs(result[i] - result[i - 1])
        + 0.22 * (abs(result[i]) + abs(result[i - 1])),
    )
    return result[seam:] + result[:seam]


def synth(region: str, seed: int, target_peak: float = 0.30) -> list[float]:
    count = int(LOOP_SECONDS * RATE)
    rng = random.Random(seed)
    signal = [0.0] * count
    a100, a430, a1500 = lp_alpha(105.0), lp_alpha(430.0), lp_alpha(1_500.0)
    low_state = mid_state = high_state = 0.0

    # One shared low-cost noise pass creates a different wind/water/air texture
    # for each region. Filter cutoffs stay below the harsh hiss range.
    for i in range(count):
        t = i / RATE
        raw = rng.uniform(-1.0, 1.0)
        low_state += a100 * (raw - low_state)
        mid_state += a430 * (raw - mid_state)
        high_state += a1500 * (raw - high_state)
        low_band = low_state
        body_band = mid_state - low_state
        leaf_band = high_state - mid_state

        if region == "valdris":
            breathe = 0.72 + 0.17 * math.sin(TAU * t / 8.5) + 0.08 * math.sin(TAU * t / 13.0)
            texture = low_band * 0.15 + body_band * 0.22 + leaf_band * 0.045
            bed = 0.022 * math.sin(TAU * 73.5 * t) + 0.012 * math.sin(TAU * 110.0 * t + 0.2)
            texture *= breathe
        elif region == "greyfen":
            tide = 0.68 + 0.25 * math.sin(TAU * t / 10.5) + 0.07 * math.sin(TAU * t / 4.8)
            texture = low_band * 0.17 + body_band * 0.28 + leaf_band * 0.055
            bed = 0.019 * math.sin(TAU * 55.0 * t + 0.2 * math.sin(TAU * t / 9.0))
            bed += 0.012 * math.sin(TAU * 164.8 * t + 0.16 * math.sin(TAU * t / 5.0))
            texture *= tide
        elif region == "cinderwatch":
            bellows = 0.55 + 0.20 * math.sin(TAU * t / 5.4) + 0.11 * math.sin(TAU * t / 2.7)
            texture = low_band * 0.29 + body_band * 0.17 + leaf_band * 0.035
            bed = 0.026 * math.sin(TAU * 49.0 * t) + 0.013 * math.sin(TAU * 98.0 * t + 0.1)
            texture *= bellows
        elif region == "blackpine":
            gust = 0.62 + 0.22 * math.sin(TAU * t / 7.7) + 0.12 * math.sin(TAU * t / 12.4)
            texture = low_band * 0.105 + body_band * 0.22 + leaf_band * 0.14
            bed = 0.016 * math.sin(TAU * 61.7 * t + 0.18 * math.sin(TAU * t / 11.0))
            bed += 0.008 * math.sin(TAU * 185.0 * t)
            texture *= gust
        elif region == "crownscar_gate":
            ash_breath = 0.62 + 0.21 * math.sin(TAU * t / 9.0) + 0.09 * math.sin(TAU * t / 4.0)
            texture = low_band * 0.23 + body_band * 0.27 + leaf_band * 0.045
            bed = 0.024 * math.sin(TAU * 41.2 * t) + 0.013 * math.sin(TAU * 82.4 * t + 0.1)
            texture *= ash_breath
        elif region == "vesper_gate":
            shimmer = 0.66 + 0.19 * math.sin(TAU * t / 8.0) + 0.09 * math.sin(TAU * t / 3.7)
            texture = low_band * 0.095 + body_band * 0.20 + leaf_band * 0.085
            bed = 0.014 * math.sin(TAU * 73.4 * t)
            bed += 0.013 * math.sin(TAU * 220.0 * t + 0.20 * math.sin(TAU * t / 10.0))
            texture *= shimmer
        else:
            raise ValueError(region)
        signal[i] += texture + bed

    # Sparse, low-velocity events give the loops landmarks without busy chatter.
    events = {
        "valdris": [
            (1.9, 2.2, "bell", 523.25, 0.025), (7.6, 2.6, "bell", 392.0, 0.021),
            (14.0, 2.3, "bell", 466.16, 0.020),
            (4.4, 0.72, "water", 880.0, 0.009), (11.1, 0.72, "water", 987.8, 0.008),
        ],
        "greyfen": [
            (0.9, 0.82, "water", 698.46, 0.018), (3.8, 0.92, "water", 587.33, 0.015),
            (7.2, 0.76, "water", 783.99, 0.017), (12.1, 0.96, "water", 659.25, 0.014),
            (16.2, 0.72, "water", 523.25, 0.016),
        ],
        "cinderwatch": [
            (2.2, 0.72, "forge", 196.0, 0.035), (6.4, 0.68, "forge", 220.0, 0.030),
            (10.8, 0.76, "forge", 164.81, 0.034), (15.4, 0.68, "forge", 196.0, 0.029),
        ],
        "blackpine": [
            (2.8, 1.15, "branch", 174.61, 0.020), (9.7, 1.35, "branch", 146.83, 0.017),
            (15.4, 1.08, "branch", 196.0, 0.018),
            (6.3, 1.5, "glass", 987.77, 0.006), (13.1, 1.7, "glass", 880.0, 0.005),
        ],
        "crownscar_gate": [
            (2.3, 3.1, "bell", 123.47, 0.040), (8.6, 3.4, "bell", 110.0, 0.034),
            (14.8, 3.0, "bell", 130.81, 0.036),
        ],
        "vesper_gate": [
            (1.6, 3.2, "glass", 392.0, 0.024), (7.4, 3.6, "glass", 493.88, 0.021),
            (13.3, 3.3, "glass", 659.25, 0.023),
        ],
    }
    for index, (at, duration, kind, frequency, gain) in enumerate(events[region]):
        add_event(signal, at, duration, kind, frequency, gain, seed + index * 137)

    signal = loop_crossfade(signal)
    peak = max(max(abs(sample) for sample in signal), 1e-9)
    gain = min(target_peak / peak, 2.6)
    return [sample * gain for sample in signal]


def write_wav(name: str, samples: list[float]) -> None:
    with wave.open(str(OUT / name), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(b"".join(
            struct.pack("<h", int(max(-1.0, min(1.0, sample)) * 32767))
            for sample in samples
        ))


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    cues = [
        ("ambience_valdris_ward.wav", "valdris", 113),
        ("ambience_greyfen_peatwater.wav", "greyfen", 229),
        ("ambience_cinderwatch_forge.wav", "cinderwatch", 347),
        ("ambience_blackpine_canopy.wav", "blackpine", 461),
        ("ambience_crownscar_gate.wav", "crownscar_gate", 587),
        ("ambience_vesper_gate.wav", "vesper_gate", 701),
    ]
    for filename, region, seed in cues:
        write_wav(filename, synth(region, seed))


if __name__ == "__main__":
    main()
