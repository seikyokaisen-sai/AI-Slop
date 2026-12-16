# Ashen Crown voice audition — blocked on local synthesis

This is a disposable audition setup only. It is outside the game project and contains no production/runtime assets. No voice audio was generated: Windows shell HTTPS requests failed with `No such host is known`, and this machine has no Piper CLI/package, `onnxruntime`, `ffmpeg`, or `espeak-ng` available. I did not use Windows SAPI.

## Candidate voices and licensing evidence

The current upstream model cards were read from the Hugging Face `resolve/main` URLs below and preserved in the adjacent `*.MODEL_CARD` files. Both card copies byte-match the MD5 entries in the current official `voices.json`. The weight files themselves were not downloaded or checksum-verified, so no model is cleared for integration yet.

| Role audition | Voice | Model-card evidence | Official voice-registry checksums |
| --- | --- | --- | --- |
| Mira / memory voice | `en_US-kristin-medium` | Dataset is LibriVox, public domain; trained from scratch. Card MD5 `9bfb8192299b34cddf76455f04cb8cd2` (479 bytes). | ONNX MD5 `5fed42d2296baca042e2bf74785db725` (63,531,379 bytes); config MD5 `70bc97d350c796c64ea5e4d08241afac` |
| Kael | `en_US-john-medium` | Dataset is LibriVox, public domain; fine-tuned from Kristin. This inherits Kristin's public-domain chain. Card MD5 `4ef938585cf2cc8da4ada9b6d2c579ec` (498 bytes). | ONNX MD5 `70480857f21f2560f3a232722023b36d` (63,531,379 bytes); config MD5 `f2d04611b498e14d394385d1ec8a2d2d` |

The Piper project lists both as public domain, and explicitly notes John's fine-tune relationship to Kristin, in its [commercial-use voice list](https://github.com/OHF-Voice/piper1-gpl/blob/main/docs/COMMERCIAL_USE.md). Piper itself is GPL-3.0-or-later; it does not grant a license over voice models, and derivative-work status is unsettled. See [official Piper licensing guidance](https://github.com/OHF-Voice/piper1-gpl/blob/main/docs/LICENSING.md). If auditioning later, use the card shipped with the exact model download and verify its checksum; do not use this note as a substitute.

## Opening lines to audition

These are original draft lines with acting direction. They have **not** been synthesized or reviewed by listening.

1. **Mira — controlled alarm, low voice, speaking quickly only on the last phrase:** “Kael, don't touch the ash. It remembers every hand that made it.”
2. **Kael — dry deflection, with fear slipping through on the final word:** “Then it remembers the wrong one.”
3. **The memory voice — intimate, old grief, a deliberate pause after “twice”:** “When the bell rings twice… don't answer in your own voice.”

## To make this an actual audition

1. From an approved online environment, download each official `.onnx`, matching `.onnx.json`, and `MODEL_CARD` from `https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/{john,kristin}/medium`.
2. Verify the exact model card and the ONNX MD5 values in the official [`voices.json`](https://huggingface.co/rhasspy/piper-voices/blob/main/voices.json); retain the matching cards beside any temporary model copies.
3. Install the official [Piper project](https://github.com/OHF-Voice/piper1-gpl) only into a disposable local environment, synthesize the lines to WAV, and listen-review the emotional direction before any production decision. Do not add Piper as a runtime dependency or copy these audition assets into the release.
