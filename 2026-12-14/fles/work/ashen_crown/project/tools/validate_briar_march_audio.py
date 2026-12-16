"""Fail-fast checks for the original Briar March runtime WAV assets."""
from __future__ import annotations

import math
import struct
import sys
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSETS = {
    "music_briar_march.wav": (36.0, 60.0, True),
    "ambience_briar_march.wav": (20.0, 60.0, True),
    "sfx_briar_ferry_chain.wav": (1.0, 5.0, False),
}


def fail(message: str) -> None:
    print("BRIAR_AUDIO_CHECK_FAILED:", message, file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    reports: list[str] = []
    for filename, (min_seconds, max_seconds, is_loop) in ASSETS.items():
        path = ROOT / "audio" / filename
        if not path.is_file():
            fail(f"missing generated asset: {path}")
        try:
            with wave.open(str(path), "rb") as wav:
                channels = wav.getnchannels()
                width = wav.getsampwidth()
                rate = wav.getframerate()
                frames = wav.getnframes()
                if channels != 1 or width != 2 or rate != 22_050:
                    fail(f"{filename}: expected mono 16-bit PCM at 22050 Hz; got {channels}ch/{width * 8}bit/{rate}Hz")
                duration = frames / float(rate)
                if not min_seconds <= duration <= max_seconds:
                    fail(f"{filename}: duration {duration:.3f}s outside {min_seconds:.1f}–{max_seconds:.1f}s")
                raw = wav.readframes(frames)
        except (wave.Error, EOFError) as exc:
            fail(f"{filename}: invalid PCM WAV ({exc})")

        samples = [sample[0] / 32768.0 for sample in struct.iter_unpack("<h", raw)]
        if len(samples) != frames or not samples:
            fail(f"{filename}: incomplete or empty sample data")
        peak = max(abs(sample) for sample in samples)
        rms = math.sqrt(sum(sample * sample for sample in samples) / len(samples))
        if peak > 0.75:
            fail(f"{filename}: peak {peak:.4f} exceeds the -2.5 dBFS headroom target")
        if rms < 0.002:
            fail(f"{filename}: RMS {rms:.5f} is unexpectedly silent")
        seam = abs(samples[0] - samples[-1])
        slope_seam = abs((samples[1] - samples[0]) - (samples[-1] - samples[-2])) if len(samples) >= 3 else 0.0
        if is_loop and (seam > 0.0045 or slope_seam > 0.0045):
            fail(f"{filename}: loop seam {seam:.5f}, derivative seam {slope_seam:.5f}")
        reports.append(
            f"{filename}: {duration:.2f}s mono PCM, peak={peak:.3f}, rms={rms:.3f}, seam={seam:.5f}, slope={slope_seam:.5f}, {path.stat().st_size} bytes"
        )

    for report in reports:
        print("BRIAR_AUDIO_OK", report)
    print("BRIAR_MARCH_AUDIO_V143_PASS")


if __name__ == "__main__":
    main()
