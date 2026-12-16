"""Generate original, compact combat one-shots for The Ashen Crown.

Uses only Python's standard library. The sound palette is intentionally soft:
filtered air and cloth, close low impacts, and a few cracked-crown bell tones.
Run from anywhere with `python tools/compose_combat_sfx.py`.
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


def smooth_envelope(t: float, duration: float, attack: float, release: float) -> float:
    a = min(1.0, max(0.0, t / max(attack, 1e-4)))
    r = min(1.0, max(0.0, (duration - t) / max(release, 1e-4)))
    return (a * a * (3.0 - 2.0 * a)) * (r * r * (3.0 - 2.0 * r))


def filtered_noise(rng: random.Random, count: int, cutoff: float) -> list[float]:
    """A soft low-pass noise layer; smoothing keeps attacks from sounding brittle."""
    alpha = 1.0 - math.exp(-TAU * cutoff / RATE)
    state = 0.0
    values: list[float] = []
    for _ in range(count):
        state += alpha * (rng.uniform(-1.0, 1.0) - state)
        values.append(state)
    return values


def synth(name: str, duration: float, seed: int, target_peak: float) -> list[float]:
    count = int(duration * RATE)
    rng = random.Random(seed)
    low_noise = filtered_noise(rng, count, 850.0)
    bright_noise = filtered_noise(rng, count, 2_900.0)
    samples = [0.0] * count

    for i in range(count):
        t = i / RATE
        u = t / duration
        env = 0.0
        value = 0.0

        if name == "combat_dodge_swish":
            env = math.sin(math.pi * u) ** 1.35
            flutter = 0.84 + 0.16 * math.sin(TAU * 5.4 * t)
            sweep = 620.0 - 300.0 * u
            value = (low_noise[i] * 0.52 + bright_noise[i] * 0.08
                     + math.sin(TAU * sweep * t) * 0.12) * env * flutter
        elif name == "combat_blade_quick":
            env = smooth_envelope(t, duration, 0.012, 0.14) * math.exp(-t * 1.7)
            sweep = 1_080.0 - 560.0 * u
            value = (bright_noise[i] * 0.26 + low_noise[i] * 0.08
                     + math.sin(TAU * sweep * t) * 0.12) * env
        elif name == "combat_blade_heavy":
            env = math.sin(math.pi * u) ** 1.15
            sweep = 220.0 - 105.0 * u
            value = (low_noise[i] * 0.54 + bright_noise[i] * 0.05
                     + math.sin(TAU * sweep * t) * 0.23
                     + math.sin(TAU * 71.0 * t) * 0.12) * env
        elif name == "combat_arrow_release":
            env = math.exp(-t * 9.0) * smooth_envelope(t, duration, 0.002, 0.13)
            pluck = (math.sin(TAU * 410.0 * t) + 0.42 * math.sin(TAU * 617.0 * t)
                     + 0.16 * math.sin(TAU * 1_030.0 * t))
            value = pluck * env * 0.31 + bright_noise[i] * env * 0.055
        elif name == "combat_arrow_flight":
            env = math.sin(math.pi * u) ** 0.72
            whine = 980.0 - 360.0 * u + 8.0 * math.sin(TAU * 2.4 * t)
            value = (low_noise[i] * 0.20 + bright_noise[i] * 0.08
                     + math.sin(TAU * whine * t) * 0.065) * env
        elif name == "combat_parry_shard":
            # A small clash opens into a bent, ringing interval: steel and bell,
            # as if one shard of the broken crown answered another.
            env = math.exp(-t * 1.8) * smooth_envelope(t, duration, 0.003, 0.18)
            partials = (math.sin(TAU * 568.0 * t) * math.exp(-t * 3.2)
                        + 0.44 * math.sin(TAU * 757.0 * t + 0.08) * math.exp(-t * 4.7)
                        + 0.25 * math.sin(TAU * 1_137.0 * t + 0.2) * math.exp(-t * 6.1)
                        + 0.12 * math.sin(TAU * 1_534.0 * t) * math.exp(-t * 8.0))
            value = partials * env * 0.22 + bright_noise[i] * env * 0.045
        elif name == "combat_impact_flesh":
            env = math.exp(-t * 15.0) * smooth_envelope(t, duration, 0.002, 0.09)
            thud = math.sin(TAU * (112.0 - 48.0 * u) * t) * 0.45
            value = (thud + low_noise[i] * 0.32 + bright_noise[i] * 0.025) * env
        elif name == "combat_impact_armor":
            env = math.exp(-t * 8.4) * smooth_envelope(t, duration, 0.002, 0.13)
            metal = (math.sin(TAU * 214.0 * t) * 0.45
                     + math.sin(TAU * 487.0 * t + 0.1) * math.exp(-t * 4.0) * 0.28
                     + math.sin(TAU * 813.0 * t + 0.24) * math.exp(-t * 6.0) * 0.15)
            value = metal * env + bright_noise[i] * env * 0.06
        elif name == "combat_impact_stone":
            env = math.exp(-t * 10.5) * smooth_envelope(t, duration, 0.002, 0.16)
            stone = (math.sin(TAU * (146.0 - 36.0 * u) * t) * 0.48
                     + math.sin(TAU * 236.0 * t + 0.2) * math.exp(-t * 5.0) * 0.20)
            value = (stone + low_noise[i] * 0.34 + bright_noise[i] * 0.025) * env
        else:
            raise ValueError(f"Unknown sound: {name}")

        # A little soft knee prevents a transient from ever turning into a click.
        samples[i] = math.tanh(value * 1.2)

    peak = max(max(abs(value) for value in samples), 1e-9)
    gain = target_peak / peak
    samples = [sample * gain for sample in samples]

    # Keep the very first and last few milliseconds quiet for clean one-shots.
    fade_in = int(0.004 * RATE)
    fade_out = int(0.035 * RATE)
    for i in range(fade_in):
        samples[i] *= i / max(1, fade_in - 1)
    for i in range(fade_out):
        index = count - fade_out + i
        samples[index] *= (fade_out - 1 - i) / max(1, fade_out - 1)
    return samples


def write_wav(name: str, samples: list[float]) -> None:
    path = OUT / f"{name}.wav"
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(b"".join(
            struct.pack("<h", int(max(-1.0, min(1.0, value)) * 32767))
            for value in samples
        ))


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    cues = [
        ("combat_dodge_swish", 0.42, 121, 0.48),
        ("combat_blade_quick", 0.30, 223, 0.48),
        ("combat_blade_heavy", 0.56, 331, 0.52),
        ("combat_arrow_release", 0.25, 419, 0.46),
        ("combat_arrow_flight", 0.72, 523, 0.40),
        ("combat_parry_shard", 0.68, 617, 0.52),
        ("combat_impact_flesh", 0.22, 727, 0.44),
        ("combat_impact_armor", 0.38, 839, 0.50),
        ("combat_impact_stone", 0.42, 947, 0.50),
    ]
    for name, duration, seed, peak in cues:
        write_wav(name, synth(name, duration, seed, peak))


if __name__ == "__main__":
    main()
