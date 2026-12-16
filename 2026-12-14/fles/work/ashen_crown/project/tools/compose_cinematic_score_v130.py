"""Generate an original, laptop-friendly cinematic score batch for The Ashen Crown.

Standard-library only. The cues use a shared original six-note story leitmotif,
then change harmony, orchestration, register, and rhythm for each scene. No
external samples or copied game themes are used. Output is 22.05 kHz mono PCM.
"""
from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path

RATE = 22_050
TAU = math.tau
OUT = Path(__file__).resolve().parents[1] / "audio"


def midi_hz(root_hz: float, semitones: int) -> float:
    return root_hz * (2.0 ** (semitones / 12.0))


def _partials(kind: str, phase: float, vibrato: float, t: float, seed_phase: float) -> float:
    if kind == "strings":
        p = phase + 0.014 * math.sin(TAU * 4.9 * t + seed_phase)
        return (0.72 * math.sin(p) + 0.28 * math.sin(p * 2.006 + 0.08)
                + 0.14 * math.sin(p * 3.01 + 0.22) + 0.035 * math.sin(p * 5.02))
    if kind == "horn":
        p = phase + 0.022 * math.sin(TAU * 5.2 * t + seed_phase)
        return (0.76 * math.sin(p) + 0.42 * math.sin(p * 2.0 + 0.13)
                + 0.22 * math.sin(p * 3.0 + 0.29) + 0.10 * math.sin(p * 4.01 + 0.2)
                + 0.035 * math.sin(p * 6.01 + 0.6))
    if kind == "choir":
        p = phase + 0.009 * math.sin(TAU * 0.33 * t + seed_phase)
        vowel = 0.5 + 0.5 * math.sin(TAU * 0.12 * t + seed_phase)
        return (0.66 * math.sin(p) + (0.20 + 0.07 * vowel) * math.sin(p * 2.0)
                + (0.11 + 0.08 * (1.0 - vowel)) * math.sin(p * 3.0 + 0.16)
                + 0.025 * math.sin(p * 5.0 + 0.31))
    if kind == "bell":
        return (math.sin(phase) + 0.30 * math.sin(phase * 2.71 + 0.17)
                + 0.10 * math.sin(phase * 5.43 + 0.7))
    if kind == "harp":
        return math.sin(phase) + 0.24 * math.sin(phase * 2.0 + 0.07) + 0.08 * math.sin(phase * 3.01 + 0.2)
    raise ValueError(kind)


def add_note(buf: list[float], start: float, duration: float, hz: float,
             gain: float, kind: str, seed_phase: float = 0.0,
             crescendo: float = 0.0) -> None:
    begin = max(0, int(start * RATE))
    count = min(int(duration * RATE), len(buf) - begin)
    if count <= 0:
        return
    attack = {"strings":0.20, "horn":0.12, "choir":0.72, "bell":0.004, "harp":0.006}[kind]
    release = {"strings":0.27, "horn":0.24, "choir":0.65, "bell":0.60, "harp":0.12}[kind]
    vibrato_depth = 0.0018 if kind in ("strings", "horn") else 0.0007
    phase = 0.0
    for i in range(count):
        t = i / RATE
        remaining = duration - t
        env = min(1.0, t / attack) * min(1.0, max(0.0, remaining / release))
        if kind in ("bell", "harp"):
            env *= math.exp(-t * (1.9 if kind == "bell" else 2.7))
        if crescendo > 0.0:
            env *= 1.0 + crescendo * min(1.0, t / duration)
        vibrato = 1.0 + vibrato_depth * math.sin(TAU * 5.1 * t + seed_phase)
        phase += TAU * hz * vibrato / RATE
        buf[begin + i] += gain * env * _partials(kind, phase, vibrato, t, seed_phase)


def add_timpani(buf: list[float], start: float, beat: float, root_hz: float,
                gain: float, seed: int) -> None:
    rng = random.Random(seed)
    begin = max(0, int(start * RATE))
    count = min(int(beat * 0.92 * RATE), len(buf) - begin)
    phase = 0.0
    noise_state = 0.0
    for i in range(count):
        t = i / RATE
        env = math.exp(-t * 5.2) * min(1.0, t * 95.0)
        hz = root_hz * (1.55 - 0.32 * min(1.0, t * 2.0))
        phase += TAU * hz / RATE
        noise_state = 0.72 * noise_state + 0.28 * rng.uniform(-1.0, 1.0)
        value = math.sin(phase) + 0.23 * math.sin(phase * 2.01) + 0.10 * noise_state
        buf[begin + i] += gain * env * value


def add_swell(buf: list[float], start: float, duration: float, root_hz: float, gain: float, seed: int) -> None:
    """Soft, non-vocal low orchestral swell to set up a cinematic downbeat."""
    begin = max(0, int(start * RATE))
    count = min(int(duration * RATE), len(buf) - begin)
    rng = random.Random(seed)
    p1 = p2 = 0.0
    state = 0.0
    for i in range(count):
        t = i / RATE
        progress = t / max(duration, 0.001)
        env = math.sin(math.pi * progress) ** 1.7
        state = 0.996 * state + 0.004 * rng.uniform(-1.0, 1.0)
        p1 += TAU * root_hz / RATE
        p2 += TAU * root_hz * 1.505 / RATE
        buf[begin + i] += gain * env * (0.68 * math.sin(p1) + 0.31 * math.sin(p2 + 0.16) + 0.03 * state)


def score_track(style: str, bpm: float, bars: int, root_hz: float, seed: int) -> list[float]:
    beat = 60.0 / bpm
    bar = beat * 4.0
    length = bars * bar
    out = [0.0] * int(length * RATE)
    # The harmonic turns are authored for this world: the same minor witness
    # color can become warmth, threat, or resolve depending on voicing.
    if style == "opening":
        progression = [0, 5, 3, 4, 0, 5, 3, 4, 0, 3, 5, 4, 0, 5, 3, 0]
        lead = [0, 2, 4, 3, 2, 0]
        strings_gain, choir_gain, horn_gain = 0.092, 0.046, 0.0
        percussive = False
    elif style == "vaelor":
        progression = [0, 3, 5, 4, 0, 3, 1, 4, 0, 5, 3, 4, 0, 3, 5, 0]
        lead = [0, 1, 5, 4, 3, 1]
        strings_gain, choir_gain, horn_gain = 0.076, 0.068, 0.042
        percussive = False
    elif style == "combat":
        progression = [0, 0, 5, 3, 0, 4, 5, 3, 0, 0, 5, 4, 0, 3, 5, 0]
        lead = [0, 0, 3, 4, 5, 3, 2, 0]
        strings_gain, choir_gain, horn_gain = 0.072, 0.026, 0.074
        percussive = True
    else:
        raise ValueError(style)
    scale = [0, 2, 3, 5, 7, 8, 10]

    # Sustained string and wordless choir voicings give weight without a large
    # asset footprint. Their slow attacks support reaction/dialogue space.
    for b in range(bars):
        chord = progression[b]
        at = b * bar
        chord_degrees = [chord, (chord + 2) % 7, (chord + 4) % 7]
        for lane, degree in enumerate(chord_degrees):
            semitone = scale[degree]
            octave = -1 if lane < 2 else 0
            hz = midi_hz(root_hz, semitone + 12 * octave)
            add_note(out, at, bar * 1.08, hz, strings_gain * (1.0 if lane == 0 else 0.68), "strings", lane * 0.7, 0.15)
            if lane != 0:
                add_note(out, at + beat * 0.05, bar * 1.04, hz * 2.0,
                         choir_gain * (0.72 if style == "opening" else 0.54), "choir", lane * 1.1, 0.22)
        # Long bass bows keep a physical pulse under the harmony.
        bass_degree = chord
        bass_hz = midi_hz(root_hz, scale[bass_degree] - 24)
        add_note(out, at, bar * 0.96, bass_hz, 0.058 if style != "combat" else 0.079,
                 "strings", b * 0.23, 0.06)
        if style == "combat":
            # Distinct low hit on downbeats and a lifted answer at bar four.
            if b % 2 == 0:
                add_timpani(out, at, beat, bass_hz, 0.11 if b % 4 == 0 else 0.075, seed + b)
            if b % 4 == 3:
                add_timpani(out, at + beat * 2.0, beat, bass_hz * 1.5, 0.045, seed + 900 + b)
        elif style == "opening" and b in (0, 4, 8, 12):
            add_timpani(out, at, beat, bass_hz, 0.04 + b * 0.003, seed + b)

    # Six-note leitmotif; the opening states it plainly, the villain fragments
    # and lowers it, and combat lets the brass carry it over an active pulse.
    motif = lead
    for phrase in range(4):
        phrase_bar = phrase * 4
        if style == "combat":
            event_beats = [0.0, 0.5, 1.5, 2.0, 3.0, 3.5]
            degrees = motif
        else:
            event_beats = [0.0, 1.0, 2.0, 3.0, 4.0, 6.0]
            degrees = motif
        if phrase >= 2:
            degrees = list(motif)
            degrees[2] = (degrees[2] + (1 if style == "vaelor" else 2)) % 7
            degrees[-1] = 0
        for index, (beat_offset, degree) in enumerate(zip(event_beats, degrees)):
            at = phrase_bar * bar + beat_offset * beat
            if at >= length:
                continue
            semitone = scale[degree]
            if style == "vaelor":
                semitone -= 12
            elif style == "combat":
                semitone += 12
            hz = midi_hz(root_hz, semitone)
            note_duration = beat * (0.62 if style == "combat" else 0.88)
            if style == "opening":
                add_note(out, at, note_duration * 1.75, hz * 2.0, 0.073 if phrase < 2 else 0.088,
                         "bell" if phrase == 0 else "harp", index * 0.37, 0.12)
                if phrase in (2, 3):
                    add_note(out, at + 0.025, note_duration * 2.0, hz, 0.040, "strings", index * 0.6, 0.26)
            elif style == "vaelor":
                add_note(out, at, note_duration * 2.4, hz, 0.076, "horn" if phrase >= 2 else "strings", index * 0.6, 0.12)
                if phrase == 3 and index in (0, 2, 4):
                    add_note(out, at, note_duration * 2.0, hz * 2.0, 0.028, "bell", index * 0.3)
            else:
                add_note(out, at, note_duration, hz, 0.062, "horn", index * 0.55, 0.16)
                if phrase in (1, 3) and index in (0, 3):
                    add_note(out, at, note_duration * 0.65, hz * 0.5, 0.025, "horn", index * 0.9)

    if style == "opening":
        # A slow filtered crescendo into the chapter hand-off and human breath.
        add_swell(out, bar * 7.2, bar * 1.4, root_hz * 0.5, 0.105, seed + 4)
        add_swell(out, bar * 11.2, bar * 1.5, root_hz * 0.75, 0.13, seed + 8)
    elif style == "vaelor":
        # Low undulating pulses suggest a calm speaker carrying a threat.
        for b in range(0, bars, 2):
            at = b * bar + beat * 2.0
            add_note(out, at, beat * 1.55, midi_hz(root_hz, -12), 0.047, "choir", b * 0.3)
            if b in (6, 10, 14):
                add_swell(out, at, beat * 2.0, root_hz * 0.75, 0.052, seed + b)
    elif percussive:
        # Sparse moving ostinato: the combat bed lifts every fourth bar, leaving
        # space for parries, enemy wind-ups, and player effects.
        for b in range(bars):
            at = b * bar
            for halfbeat in (1, 3):
                hit = at + halfbeat * beat
                add_note(out, hit, beat * 0.32, midi_hz(root_hz, -12), 0.041, "harp", b * 0.27 + halfbeat)
            if b % 4 == 3:
                add_swell(out, at + beat * 2.2, beat * 1.7, root_hz, 0.048, seed + b)

    # Gentle circular delays add hall depth without a long reverb tail.
    dry = out.copy()
    for i in range(len(out)):
        out[i] = dry[i] + dry[(i - int(0.19 * RATE)) % len(dry)] * 0.13
        out[i] += dry[(i - int(0.31 * RATE)) % len(dry)] * 0.055
    return _crossfade_loop(out, int(0.32 * RATE))


def _crossfade_loop(signal: list[float], overlap: int) -> list[float]:
    result = signal[overlap:len(signal)-overlap]
    for i in range(overlap):
        mix = i / max(1, overlap - 1)
        result.append(signal[len(signal)-overlap+i] * (1.0 - mix) + signal[i] * mix)
    # Move the file seam to the quietest local zero crossing.
    seam = min(range(1,len(result)-1), key=lambda i: abs(result[i]-result[i-1]) + 0.20*(abs(result[i])+abs(result[i-1])))
    return result[seam:] + result[:seam]


def write_wav(filename: str, samples: list[float], target_peak: float = 0.80) -> tuple[float,float,float]:
    peak = max(max(abs(value) for value in samples),1e-9)
    gain = min(target_peak / peak, 2.2)
    normalized = [value * gain for value in samples]
    path = OUT / filename
    with wave.open(str(path),"wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(b"".join(struct.pack("<h",int(max(-1.0,min(1.0,value))*32767)) for value in normalized))
    rms = math.sqrt(sum(value*value for value in normalized) / len(normalized))
    seam_delta = abs(normalized[0] - normalized[-1])
    return peak * gain, rms, seam_delta


def main() -> None:
    OUT.mkdir(parents=True,exist_ok=True)
    cues = [
        ("music_opening_cinematic.wav","opening",78.0,16,110.0,1301),
        ("music_vaelor_theme.wav","vaelor",72.0,16,82.41,2137),
        ("music_combat_orchestral.wav","combat",104.0,16,73.42,3907),
    ]
    for filename,style,bpm,bars,root,seed in cues:
        samples = score_track(style,bpm,bars,root,seed)
        peak,rms,seam = write_wav(filename,samples)
        print(f"{filename}: {len(samples)/RATE:.2f}s peak={peak:.3f} rms={rms:.3f} end-start={seam:.5f}")


if __name__ == "__main__":
    main()
