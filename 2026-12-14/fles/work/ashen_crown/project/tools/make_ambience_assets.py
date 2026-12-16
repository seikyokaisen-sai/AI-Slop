"""Generate small, original looping atmosphere beds for The Ashen Crown."""
from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
DURATION = 18.0
OUT = Path(__file__).resolve().parents[1] / "audio"


def write_loop(name: str, left: list[float], right: list[float]) -> None:
    # Crossfade both channels together so the ambience stays wide and the loop
    # remains click-free when Godot repeats the imported stream.
    seam = int(RATE * 0.28)
    head_l, tail_l = left[:seam], left[-seam:]
    head_r, tail_r = right[:seam], right[-seam:]
    crossfade_l: list[float] = []
    crossfade_r: list[float] = []
    for i in range(seam):
        blend = i / max(1, seam - 1)
        crossfade_l.append(tail_l[i] * (1.0 - blend) + head_l[i] * blend)
        crossfade_r.append(tail_r[i] * (1.0 - blend) + head_r[i] * blend)
    left = left[seam:-seam] + crossfade_l
    right = right[seam:-seam] + crossfade_r
    peak = max(0.001, max(max(abs(sample) for sample in left), max(abs(sample) for sample in right)))
    scale = min(0.8 / peak, 1.0)
    with wave.open(str(OUT / name), "wb") as wav:
        wav.setnchannels(2)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        frames = bytearray()
        for l_sample, r_sample in zip(left, right):
            frames.extend(struct.pack("<hh",
                int(max(-1.0, min(1.0, l_sample * scale)) * 32767),
                int(max(-1.0, min(1.0, r_sample * scale)) * 32767)))
        wav.writeframes(frames)


def _events_for(biome: str, rng: random.Random) -> list[tuple[float, float, float, float, float, float, float]]:
    """Create sparse, panned regional details instead of a uniform noise bed."""
    profiles = {
        "valdris": (520.0, 392.0, 0.72, 0.010, 7.0, 10.0),  # distant bell rope
        "greyfen": (210.0, 125.0, 0.34, 0.022, 5.0, 8.0),   # bubbles beneath reeds
        "cinderwatch": (760.0, 340.0, 0.22, 0.022, 3.6, 6.0),  # far hammer at the forge
        "blackpine": (1550.0, 2280.0, 0.40, 0.018, 4.8, 7.4),  # high forest calls
        "highcrown": (720.0, 1090.0, 0.72, 0.014, 7.0, 11.0),  # ice glass
        "westreach": (580.0, 790.0, 0.58, 0.012, 6.0, 9.0),  # distant cliff birds
        "sunmere": (1280.0, 1740.0, 0.86, 0.012, 5.8, 8.7),  # field insects
        "southwatch": (640.0, 830.0, 0.70, 0.013, 6.4, 9.6),  # salt gulls
        "crownscar": (92.0, 68.0, 0.50, 0.015, 6.0, 9.0),  # low ash pulse
        "vesper": (920.0, 1380.0, 0.60, 0.012, 6.0, 9.5),  # saltglass shimmer
        "interior": (180.0, 520.0, 0.14, 0.013, 4.5, 7.0),  # hearth tick
    }
    if biome not in profiles:
        return []
    start_hz, end_hz, duration, amplitude, gap_min, gap_max = profiles[biome]
    events = []
    start = rng.uniform(1.0, 2.6)
    while start + duration < DURATION - 0.7:
        pan = rng.uniform(-0.78, 0.78)
        events.append((start, start_hz, end_hz, duration, amplitude, pan, rng.uniform(0.88, 1.12)))
        start += rng.uniform(gap_min, gap_max)
    return events


def make_bed(name: str, biome: str, seed: int) -> None:
    rng = random.Random(seed)
    total = int(RATE * DURATION)
    left: list[float] = []
    right: list[float] = []
    slow_noise_l = slow_noise_r = 0.0
    soft_noise_l = soft_noise_r = 0.0
    events = _events_for(biome, rng)
    for i in range(total):
        t = i / RATE
        noise_l = rng.uniform(-1.0, 1.0)
        noise_r = rng.uniform(-1.0, 1.0)
        slow_noise_l += (noise_l - slow_noise_l) * 0.0018
        slow_noise_r += (noise_r - slow_noise_r) * 0.0018
        soft_noise_l += (noise_l - soft_noise_l) * 0.032
        soft_noise_r += (noise_r - soft_noise_r) * 0.032
        gust = 0.45 + 0.24 * math.sin(2 * math.pi * t / 9.5 + seed) + 0.13 * math.sin(2 * math.pi * t / 5.1)
        wind_l = (slow_noise_l * 0.72 + soft_noise_l * 0.20) * max(0.1, gust)
        wind_r = (slow_noise_r * 0.72 + soft_noise_r * 0.20) * max(0.1, gust)
        tone = 0.0
        texture = 0.0
        if biome == "valdris":
            tone = 0.012 * math.sin(2 * math.pi * 196.0 * t + math.sin(t * 0.31) * 0.14)
            texture = 0.006 * math.sin(2 * math.pi * 392.0 * t) * (0.5 + 0.5 * math.sin(t * 0.17))
        elif biome == "greyfen":
            tone = 0.009 * math.sin(2 * math.pi * 73.4 * t + math.sin(t * 0.23) * 0.25)
            insect_gate = max(0.0, math.sin(2 * math.pi * t / 3.7)) ** 8
            texture = insect_gate * (0.014 * math.sin(2 * math.pi * 1540.0 * t) + 0.007 * math.sin(2 * math.pi * 1970.0 * t))
        elif biome == "cinderwatch":
            pulse = max(0.0, math.sin(2 * math.pi * t / 2.9 + 0.7)) ** 12
            tone = 0.012 * math.sin(2 * math.pi * (55.0 + 2.0 * math.sin(t * 0.4)) * t)
            texture = pulse * (0.035 * math.sin(2 * math.pi * 88.0 * t) + 0.012 * (soft_noise_l + soft_noise_r) * 0.5)
        elif biome == "blackpine":
            tone = 0.010 * math.sin(2 * math.pi * 110.0 * t + math.sin(t * 0.21) * 0.16)
            bird_gate = max(0.0, math.sin(2 * math.pi * t / 5.8 + 1.2)) ** 18
            chirp = math.sin(2 * math.pi * (1550.0 + 260.0 * math.sin(t * 0.7)) * t)
            texture = bird_gate * 0.022 * chirp
        elif biome == "highcrown":
            tone = 0.009 * math.sin(2 * math.pi * 55.0 * t + math.sin(t * 0.11) * 0.32)
            glass_gate = 0.45 + 0.55 * math.sin(2 * math.pi * t / 7.0) ** 2
            texture = glass_gate * (0.012 * math.sin(2 * math.pi * 659.3 * t) + 0.006 * math.sin(2 * math.pi * 987.8 * t))
        elif biome == "westreach":
            swell = 0.25 + max(0.0, math.sin(2 * math.pi * t / 6.2 + 0.5)) ** 3
            wind_l *= 0.45 + swell
            wind_r *= 0.45 + swell
            tone = 0.012 * math.sin(2 * math.pi * 82.4 * t + math.sin(t * 0.19) * 0.5)
            texture = swell * 0.017 * (soft_noise_l + soft_noise_r) * 0.5
        elif biome == "sunmere":
            tone = 0.010 * math.sin(2 * math.pi * 164.8 * t + math.sin(t * 0.18) * 0.08)
            insect_gate = max(0.0, math.sin(2 * math.pi * t / 4.9 + 2.0)) ** 10
            texture = insect_gate * 0.016 * math.sin(2 * math.pi * 1320.0 * t)
        elif biome == "southwatch":
            swell = 0.18 + max(0.0, math.sin(2 * math.pi * t / 7.3)) ** 2
            wind_l *= 0.36 + swell
            wind_r *= 0.36 + swell
            tone = 0.014 * math.sin(2 * math.pi * 65.4 * t + math.sin(t * 0.22) * 0.32)
            gull_gate = max(0.0, math.sin(2 * math.pi * t / 8.1 + 0.6)) ** 20
            texture = gull_gate * 0.013 * math.sin(2 * math.pi * (680.0 + 120.0 * math.sin(t * 0.6)) * t)
        elif biome == "crownscar":
            tone = 0.013 * math.sin(2 * math.pi * 77.8 * t + math.sin(t * 0.09) * 0.7)
            texture = 0.009 * math.sin(2 * math.pi * 311.1 * t + math.sin(t * 0.13) * 0.24)
        elif biome == "vesper":
            # A salt wind over warm water, with sparse glass harmonics. Keep
            # the high shimmer gentle so it reads as place ambience, not UI.
            spring = 0.5 + 0.5 * math.sin(2 * math.pi * t / 6.8 + 0.7)
            tone = 0.008 * math.sin(2 * math.pi * 65.4 * t + math.sin(t * 0.17) * 0.28)
            chime_gate = max(0.0, math.sin(2 * math.pi * t / 5.3 + 1.1)) ** 16
            texture = spring * 0.010 * (soft_noise_l + soft_noise_r) * 0.5 + chime_gate * 0.008 * math.sin(2 * math.pi * 1174.7 * t)
        elif biome == "interior":
            hearth_gate = 0.15 + max(0.0, math.sin(2 * math.pi * t / 3.6 + 0.9)) ** 10
            tone = 0.012 * math.sin(2 * math.pi * 55.0 * t + math.sin(t * 0.16) * 0.12)
            texture = hearth_gate * (0.020 * (soft_noise_l + soft_noise_r) * 0.5 + 0.009 * math.sin(2 * math.pi * 146.8 * t))

        # Sparse events add a place-specific, moving detail to the long wind
        # bed. Fade every event before either end so the loop crossfade is clean.
        event_l = event_r = 0.0
        for start, start_hz, end_hz, event_duration, amplitude, pan, variation in events:
            elapsed = t - start
            if elapsed < 0.0 or elapsed >= event_duration:
                continue
            progress = elapsed / event_duration
            envelope = math.sin(math.pi * progress) ** 1.35
            frequency_phase = 2.0 * math.pi * (start_hz * elapsed + (end_hz - start_hz) * elapsed * elapsed / (2.0 * event_duration))
            detail = amplitude * variation * envelope * (math.sin(frequency_phase) + 0.22 * math.sin(frequency_phase * 2.01 + 0.17))
            # Equal-power panning keeps distant details subtle without making
            # the whole ambience swing from one ear to the other.
            pan_angle = (pan + 1.0) * math.pi * 0.25
            event_l += detail * math.cos(pan_angle)
            event_r += detail * math.sin(pan_angle)

        texture_pan = math.sin(t * 0.19 + seed * 0.17) * 0.52
        centered = tone * 0.86
        left.append(wind_l * 0.19 + centered + texture * (0.84 - 0.14 * texture_pan) + event_l)
        right.append(wind_r * 0.19 + centered + texture * (0.84 + 0.14 * texture_pan) + event_r)
    write_loop(name, left, right)


def make_rain() -> None:
    rng = random.Random(20261215)
    total = RATE * 10
    left: list[float] = []
    right: list[float] = []
    low_l = low_r = 0.0
    mid_l = mid_r = 0.0
    for i in range(total):
        noise_l = rng.uniform(-1.0, 1.0)
        noise_r = rng.uniform(-1.0, 1.0)
        low_l += (noise_l - low_l) * 0.004
        low_r += (noise_r - low_r) * 0.004
        mid_l += (noise_l - mid_l) * 0.075
        mid_r += (noise_r - mid_r) * 0.075
        t = i / RATE
        gust = 0.75 + 0.18 * math.sin(2 * math.pi * t / 6.7) + 0.07 * math.sin(2 * math.pi * t / 2.3)
        left.append(gust * (low_l * 0.48 + mid_l * 0.42 + noise_l * 0.10) * 0.11)
        right.append(gust * (low_r * 0.48 + mid_r * 0.42 + noise_r * 0.10) * 0.11)
    write_loop("ambience_rain.wav", left, right)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    regions = ["valdris", "greyfen", "cinderwatch", "blackpine", "highcrown", "westreach", "sunmere", "southwatch", "crownscar", "vesper", "interior"]
    for index, region in enumerate(regions):
        make_bed("ambience_%s.wav" % region, region, 8201 + index * 97)
    make_rain()


if __name__ == "__main__":
    main()
