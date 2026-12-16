"""Generate original, dependency-free audio cues for The Ashen Crown."""
from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
OUT = Path(__file__).resolve().parents[1] / "audio"


def write_wav(name: str, samples: list[float]) -> None:
    peak = max(0.01, max(abs(s) for s in samples))
    gain = min(0.92 / peak, 1.8)
    path = OUT / name
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s * gain)) * 32767)) for s in samples))


def bell(name: str, length: float, notes: list[tuple[float, float, float, float]]) -> None:
    count = int(length * RATE)
    out = [0.0] * count
    for start, frequency, amplitude, decay in notes:
        begin = int(start * RATE)
        for i in range(max(0, count - begin)):
            t = i / RATE
            env = math.exp(-decay * t) * min(1.0, t * 30.0)
            fundamental = math.sin(2 * math.pi * frequency * t)
            partial = math.sin(2 * math.pi * frequency * 2.71 * t + 0.3) * 0.22
            partial += math.sin(2 * math.pi * frequency * 5.43 * t + 1.1) * 0.08
            out[begin + i] += amplitude * env * (fundamental + partial)
    write_wav(name, out)


def sweep(name: str, length: float, low: float, high: float, noise_level: float, impact_at: float | None = None, seed: int = 1) -> None:
    rng = random.Random(seed)
    count = int(length * RATE)
    out: list[float] = []
    phase = 0.0
    for i in range(count):
        t = i / RATE
        progress = t / length
        freq = low + (high - low) * progress
        phase += 2 * math.pi * freq / RATE
        attack = min(1.0, t * 16.0)
        release = min(1.0, max(0.0, (length - t) * 3.0))
        env = attack * release
        hiss = (rng.random() * 2.0 - 1.0) * noise_level * (0.25 + 0.75 * progress)
        tone = math.sin(phase) * 0.22 + math.sin(phase * 0.5) * 0.17
        impact = 0.0
        if impact_at is not None:
            dt = t - impact_at
            if dt >= 0:
                impact_env = math.exp(-dt * 12.0)
                impact = impact_env * (math.sin(2 * math.pi * 58 * dt) * 0.55 + (rng.random() * 2 - 1) * 0.25)
        out.append(env * (tone + hiss) + impact)
    write_wav(name, out)


def drone(name: str, length: float) -> None:
    count = int(length * RATE)
    out: list[float] = []
    rng = random.Random(52)
    for i in range(count):
        t = i / RATE
        edge = min(1.0, t / 1.4, (length - t) / 1.4)
        breathe = 0.76 + 0.24 * math.sin(2 * math.pi * t / 8.0)
        low = math.sin(2 * math.pi * 55.0 * t) * 0.34
        fifth = math.sin(2 * math.pi * 82.41 * t + 0.25) * 0.15
        bell_layer = math.sin(2 * math.pi * (164.81 + 0.55 * math.sin(t * 0.5)) * t) * 0.035
        choir = math.sin(2 * math.pi * 110.0 * t + math.sin(t * 0.7) * 0.4) * 0.08
        air = (rng.random() * 2 - 1) * 0.012
        out.append((low + fifth + bell_layer + choir + air) * edge * breathe)
    write_wav(name, out)


def regional_music(name: str, length: float, root: float, scale: list[int], color: str) -> None:
    """Generate a long, evolving folk score with a distinct biome palette."""
    count = int(length * RATE)
    out: list[float] = []
    rng = random.Random(int(root * 100))
    beat = {"ice": 1.08, "salt": 0.98, "sun": 0.78, "ember": 0.82, "fen": 1.12, "glass": 1.34,
            "pine": 1.02, "ash": 0.94, "crown": 1.18, "combat": 0.56, "prologue": 1.26}.get(color, 0.92)
    note_seconds = beat * 0.5
    note_count = int(length / note_seconds)
    phrases = {
        "ice": [0, 3, 2, 4, 1, 3, 0, 2, 4, 3, 1, 2, 0, 4, 2, 1],
        "salt": [0, 2, 4, 3, 1, 2, 0, 3, 4, 2, 1, 3, 0, 2, 4, 1],
        "sun": [0, 1, 3, 4, 2, 1, 0, 2, 4, 3, 1, 2, 3, 4, 2, 0],
        "ember": [0, 0, 2, 3, 1, 0, 4, 3, 2, 2, 4, 1, 3, 0, 1, 4],
        "fen": [0, 2, 1, 4, 3, 2, 0, 1, 4, 2, 3, 1, 0, 4, 2, 1],
        "pine": [0, 3, 1, 2, 4, 3, 0, 1, 2, 4, 1, 3, 0, 2, 4, 1],
        "ash": [0, 2, 1, 3, 2, 4, 3, 1, 0, 2, 4, 3, 1, 2, 0, 4],
        "crown": [0, 4, 1, 3, 0, 2, 4, 1, 3, 2, 0, 4, 1, 3, 2, 0],
        "glass": [0, 2, 4, 1, 3, 4, 2, 0, 3, 1, 4, 2, 3, 0, 1, 4],
        "combat": [0, 0, 3, 0, 4, 0, 2, 0, 3, 0, 1, 0, 4, 0, 2, 3],
        "prologue": [0, 0, 3, 1, 4, 2, 0, 1, 3, 4, 2, 1, 5, 3, 1, 0],
    }
    phrase = phrases.get(color, [0, 2, 1, 3, 2, 4, 3, 1, 0, 2, 4, 3, 1, 2, 0, 4])
    notes = [root * (2.0 ** (scale[i % len(scale)] / 12.0)) for i in range(6)]
    phases = [0.0] * 4
    last_noise = 0.0
    chord_roots = [root, root * 0.75, root * 0.89, root * 1.12]
    section_bars = max(1, int(length / (beat * 16)))
    for i in range(count):
        t = i / RATE
        step = int(t / note_seconds)
        local = t - step * note_seconds
        section = int(t / (beat * 16))
        step_in_phrase = step % len(phrase)
        motif_step = phrase[step_in_phrase]
        # Each sixteen-beat phrase changes one or two notes, then resolves to its opening.
        if section % 4 == 1 and step_in_phrase in (5, 13):
            motif_step = (motif_step + 1) % len(notes)
        elif section % 4 == 2 and step_in_phrase in (3, 10):
            motif_step = max(0, motif_step - 1)
        elif section % 4 == 3 and step_in_phrase in (7, 15):
            motif_step = (motif_step + 2) % len(notes)
        chosen = notes[motif_step % len(notes)]
        pluck_env = math.exp(-local * (4.0 if color in ("sun", "ember") else 2.3))
        pluck_phase = 2 * math.pi * chosen * local
        pluck = (math.sin(pluck_phase) + 0.34 * math.sin(pluck_phase * 2.003) + 0.12 * math.sin(pluck_phase * 3.01)) * pluck_env
        if color == "ice":
            pluck = (math.sin(pluck_phase) + 0.23 * math.sin(pluck_phase * 2.71)) * pluck_env
        elif color == "glass":
            pluck = (math.sin(pluck_phase) + 0.34 * math.sin(pluck_phase * 2.71 + 0.16) + 0.12 * math.sin(pluck_phase * 5.43)) * pluck_env
        elif color == "salt":
            pluck = (math.sin(pluck_phase) + 0.16 * math.sin(pluck_phase * 1.5)) * pluck_env
        chord = 0.0
        for k, interval in enumerate((0, 7, 12, 19)):
            chord_root = chord_roots[(section // 2) % len(chord_roots)]
            freq = chord_root * (2.0 ** (interval / 12.0))
            phases[k] += 2 * math.pi * freq / RATE
            chord += math.sin(phases[k] + k * 0.28) * (0.022 if k else 0.043)
        # Quiet pulse and region-specific air make these feel like places, not menu loops.
        beat_pos = t % beat
        drum = math.sin(2 * math.pi * (72.0 - 26.0 * beat_pos) * beat_pos) * math.exp(-beat_pos * 13.0) * 0.065
        drum *= {"ice": 0.18, "salt": 0.42, "sun": 0.50, "ember": 0.72, "fen": 0.2,
                 "pine": 0.28, "ash": 0.32, "crown": 0.12, "combat": 1.35, "prologue": 0.08}.get(color, 0.4)
        wind_scale = {"ice": 0.018, "salt": 0.016, "fen": 0.014, "pine": 0.009, "crown": 0.012}.get(color, 0.005)
        wind = (rng.random() * 2 - 1) * wind_scale
        last_noise = last_noise * 0.992 + wind * 0.008
        air = last_noise * (1.45 if color in ("ice", "fen") else 1.0)
        if color == "ice":
            voice = math.sin(2 * math.pi * (chosen * 2.0) * t) * 0.018
        elif color == "salt":
            voice = math.sin(2 * math.pi * (root * 0.5) * t + math.sin(t * 0.23) * 0.18) * 0.035
        elif color == "sun":
            voice = math.sin(2 * math.pi * (root * 1.5) * t) * 0.03
        elif color == "ember":
            voice = math.sin(2 * math.pi * (root * 0.5) * t + math.sin(t * 0.61) * 0.25) * 0.03
        elif color == "fen":
            voice = math.sin(2 * math.pi * (root * 0.5) * t + math.sin(t * 0.16) * 0.34) * 0.035
        elif color == "pine":
            voice = math.sin(2 * math.pi * (chosen * 0.5) * t) * 0.026
        elif color == "crown":
            voice = math.sin(2 * math.pi * (root * 0.5) * t + math.sin(t * 0.11) * 0.42) * 0.048
        elif color == "glass":
            voice = (math.sin(2 * math.pi * (root * 0.5) * t + math.sin(t * 0.18) * 0.24) * 0.026
                     + math.sin(2 * math.pi * (chosen * 2.0) * t + math.sin(t * 0.11)) * 0.012)
        elif color == "combat":
            voice = math.sin(2 * math.pi * (root * 0.5) * t) * 0.026
        else:
            voice = math.sin(2 * math.pi * (root * 0.75) * t) * 0.028
        pulse = 0.72 + 0.28 * math.sin(2 * math.pi * t / (beat * 8.0) + 0.3)
        sample = pluck * (0.13 if color in ("sun", "ember") else 0.10) + chord + drum + air + voice
        # Smooth, quiet loop seam without a hard click.
        edge = min(1.0, t / 1.2, (length - t) / 1.2)
        out.append(sample * pulse * max(0.0, edge))
    write_wav(name, out)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    bell("memory_echo.wav", 2.8, [(0.0, 523.25, 0.32, 1.6), (0.08, 783.99, 0.21, 2.0), (0.18, 1174.66, 0.12, 2.5)])
    bell("crown_gate.wav", 3.2, [(0.0, 73.42, 0.38, 0.8), (0.12, 110.0, 0.24, 0.65), (0.45, 293.66, 0.15, 1.25)])
    sweep("spell_heartfire.wav", 0.72, 260.0, 92.0, 0.20, 0.32, 5)
    bell("spell_winterbind.wav", 0.72, [(0.0, 659.25, 0.20, 4.2), (0.06, 987.77, 0.14, 4.8), (0.1, 1318.51, 0.07, 5.1)])
    bell("spell_heartward.wav", 1.25, [(0.0, 392.0, 0.19, 1.4), (0.16, 523.25, 0.16, 1.25), (0.38, 659.25, 0.13, 1.1), (0.72, 783.99, 0.08, 1.0)])
    sweep("spell_tidecall.wav", 1.1, 420.0, 82.0, 0.48, 0.64, 7)
    sweep("spell_starfall.wav", 1.35, 980.0, 61.0, 0.4, 0.82, 17)
    bell("spell_rootsnare.wav", 0.9, [(0.0, 146.83, 0.35, 3.2), (0.04, 220.0, 0.18, 3.5), (0.11, 392.0, 0.08, 4.0)])
    sweep("spell_cinderwake.wav", 0.92, 170.0, 720.0, 0.32, 0.48, 23)
    bell("spell_mirrorveil.wav", 1.05, [(0.0, 987.77, 0.12, 2.4), (0.03, 1318.51, 0.15, 2.8), (0.10, 1760.0, 0.09, 3.0), (0.48, 783.99, 0.05, 1.4)])
    sweep("spell_stonewake.wav", 0.95, 94.0, 56.0, 0.34, 0.38, 31)
    sweep("spell_ashenstep.wav", 0.64, 520.0, 230.0, 0.24, None, 37)
    bell("spell_threadmercy.wav", 1.15, [(0.0, 659.25, 0.14, 1.6), (0.18, 523.25, 0.16, 1.4), (0.36, 392.0, 0.13, 1.3), (0.64, 293.66, 0.08, 1.0)])
    bell("level_up.wav", 1.55, [(0.0, 523.25, 0.15, 1.3), (0.13, 659.25, 0.16, 1.4), (0.29, 783.99, 0.14, 1.45), (0.50, 1046.50, 0.10, 1.55)])
    bell("achievement_award.wav", 0.82, [(0.0, 783.99, 0.14, 2.4), (0.12, 1046.50, 0.10, 2.8), (0.32, 1318.51, 0.07, 3.0)])
    sweep("door_transition.wav", 0.54, 110.0, 62.0, 0.10, 0.19, 43)
    sweep("mount_wind.wav", 1.0, 210.0, 860.0, 0.38, None, 47)
    bell("vaelor_phase.wav", 1.8, [(0.0, 110.0, 0.34, 1.7), (0.0, 116.54, 0.22, 1.8), (0.16, 440.0, 0.18, 2.4), (0.4, 880.0, 0.09, 2.8)])
    bell("ending_resolve.wav", 4.2, [(0.0, 392.0, 0.22, 0.95), (0.28, 523.25, 0.2, 0.75), (0.62, 659.25, 0.17, 0.62), (1.05, 783.99, 0.12, 0.58)])
    regional_music("music_valdris.wav", 48.0, 123.47, [0, 2, 3, 7, 10], "ash")
    regional_music("music_greyfen.wav", 48.0, 116.54, [0, 1, 3, 7, 8], "fen")
    regional_music("music_cinderwatch.wav", 48.0, 98.00, [0, 2, 3, 7, 9], "ember")
    regional_music("music_blackpine.wav", 48.0, 110.00, [0, 2, 3, 7, 10], "pine")
    regional_music("music_highcrown.wav", 48.0, 146.83, [0, 2, 3, 7, 10], "ice")
    regional_music("music_westreach.wav", 48.0, 110.00, [0, 3, 5, 7, 10], "salt")
    regional_music("music_sunmere.wav", 48.0, 164.81, [0, 2, 4, 7, 9], "sun")
    regional_music("music_southwatch.wav", 48.0, 130.81, [0, 2, 5, 7, 10], "salt")
    regional_music("music_crownscar.wav", 56.0, 82.41, [0, 1, 5, 7, 10], "crown")
    regional_music("music_vesper.wav", 52.0, 98.00, [0, 2, 5, 7, 9], "glass")
    regional_music("music_heartfire.wav", 42.0, 55.0, [0, 1, 6, 7], "crown")
    regional_music("music_combat.wav", 30.0, 73.42, [0, 1, 7, 8], "combat")
    regional_music("music_prologue.wav", 40.0, 92.50, [0, 1, 5, 7, 10], "prologue")
    regional_music("music_veyron_cellar.wav", 36.0, 65.41, [0, 1, 5, 7, 10], "crown")


if __name__ == "__main__":
    main()
