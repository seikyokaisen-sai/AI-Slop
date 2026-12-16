# v153 — Gullwatch story, streaming optimizations, and UI

## Changed

- Added Gullwatch's Last Signal, an evidence-led side story with three records, public and sheltered outcomes, Chronicle/Journal aftermath, save-compatible flags, and once-only coin/experience rewards.
- Cached fallback interaction targets through weak references, pruning stale or hidden candidates during use.
- Cached legacy terrain collision bodies and avoid repeated visibility/collision writes until the player crosses the streaming boundary.
- Updated the regional map marker immediately on open and at a 250 ms cadence while open.
- Added a compact, parchment-style responsive legend to the regional chart.
- Added a persistent, default-off high-contrast subtitle setting; evidence clues now display an EXAMINE prompt.

## Verification

- `git diff --check` and focused static contract checks passed.
- Godot QA harnesses for the new story, interaction cache, map legend, subtitle setting, map marker, and the updated terrain-streaming checks were not run: available memory was too low to safely start another Godot process. Runtime behavior remains unverified for this batch.
- No target-laptop performance or visual-acceptance claims are made.
