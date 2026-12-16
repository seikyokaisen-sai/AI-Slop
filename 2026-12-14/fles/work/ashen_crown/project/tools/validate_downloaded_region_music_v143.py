"""Validate the nine user-provided regional music WAVs staged for v143."""
from __future__ import annotations

import math
import struct
import sys
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TRACKS = {
    "music_blackpine_download.wav": (70.0, 80.0),
    "music_cinderwatch_download.wav": (70.0, 80.0),
    "music_crownscar_download.wav": (70.0, 80.0),
    "music_greyfen_download.wav": (70.0, 80.0),
    "music_highcrown_download.wav": (70.0, 80.0),
    "music_southwatch_download.wav": (70.0, 80.0),
    "music_sunmere_download.wav": (70.0, 80.0),
    "music_vesper_download.wav": (70.0, 80.0),
    "music_westreach_download.wav": (70.0, 80.0),
}


def fail(message: str) -> None:
    print("REGION_MUSIC_CHECK_FAILED:", message, file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    reports: list[str] = []
    for filename, expected_duration in TRACKS.items():
        path = ROOT / "audio" / filename
        if not path.is_file():
            fail(f"missing staged track {path}")
        try:
            with wave.open(str(path), "rb") as wav:
                channels, width, rate, frames = wav.getnchannels(), wav.getsampwidth(), wav.getframerate(), wav.getnframes()
                duration = frames / float(rate)
                if channels != 2 or width != 2 or rate != 48_000:
                    fail(f"{filename}: expected stereo 16-bit PCM at 48000 Hz; got {channels}ch/{width * 8}bit/{rate}Hz")
                if not expected_duration[0] <= duration <= expected_duration[1]:
                    fail(f"{filename}: duration {duration:.3f}s outside {expected_duration[0]:.1f}–{expected_duration[1]:.1f}s")
                raw = wav.readframes(frames)
        except (wave.Error, EOFError) as exc:
            fail(f"{filename}: invalid WAV ({exc})")

        if len(raw) != frames * channels * width:
            fail(f"{filename}: incomplete PCM payload")
        samples = (sample[0] / 32768.0 for sample in struct.iter_unpack("<h", raw))
        peak = 0.0
        square_sum = 0.0
        sample_count = 0
        full_scale_count = 0
        first_samples: list[float] = []
        last_samples: list[float] = []
        for sample in samples:
            sample_count += 1
            magnitude = abs(sample)
            peak = max(peak, magnitude)
            square_sum += sample * sample
            if magnitude >= 0.9999:
                full_scale_count += 1
            if len(first_samples) < 4:
                first_samples.append(sample)
            last_samples.append(sample)
            if len(last_samples) > 4:
                last_samples.pop(0)
        rms = math.sqrt(square_sum / sample_count)
        if peak > 1.0001 or rms < 0.002:
            fail(f"{filename}: invalid peak/RMS ({peak:.5f}/{rms:.5f})")
        seam = abs(first_samples[0] - last_samples[-1])
        slope = abs((first_samples[1] - first_samples[0]) - (last_samples[-1] - last_samples[-2]))
        reports.append(
            f"{filename}: {duration:.2f}s stereo PCM, peak={peak:.3f}, rms={20.0 * math.log10(rms):.2f} dBFS, "
            f"full_scale_samples={full_scale_count}, seam={seam:.6f}, slope={slope:.6f}, {path.stat().st_size} bytes"
        )

    for report in reports:
        print("REGION_MUSIC_OK", report)
    print("DOWNLOADED_REGION_MUSIC_V143_PASS")


if __name__ == "__main__":
    main()
