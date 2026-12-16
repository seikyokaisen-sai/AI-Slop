# Project integrity check — v132

## Scope and limits

Checked the Godot project files, current startup logs, new fauna/model references, the Gullwatch city module, the house floor change, the launcher/validation scripts, and the visible Antigravity app state. The project folder has **no Git history** and there is no trusted v131 file snapshot to compare, so this cannot prove which editor authored earlier changes.

## Antigravity / Gemini check

- The desktop app inventory initially showed Antigravity installed with no visible window.
- Opening it led to the welcome/sign-in screen with no project workspace loaded. No account authentication was performed.
- The project scan found no `*antigravity*`, `*gemini*`, `.orig`, `.rej`, `.swp`, or obvious backup files.
- The scanned game scripts contained no new shell or HTTP execution calls. The PowerShell and batch references are the documented Godot validation tools.
- `project.godot` points to `res://scenes/main.tscn`; that scene's attached world/map scripts exist. The three new fauna asset paths resolve to files under `characters/quaternius/`.

## Confirmed regression and correction

Godot 4.8 first reported a parse error in `scripts/gullwatch_city.gd`: a loop-derived `lx` coordinate used inferred typing where the loop value was Variant. The parse failure prevented `GullwatchCity.initialize()` from loading. The variable now has an explicit float type. The next editor import/script scan passed, 300-frame startup passed, and the runtime integrity probe found `GullwatchCityDistrict` initialized.

## Current verification results

- `tools/validate_godot.ps1`: editor import/script scan **PASS**; 300-frame headless startup **PASS**.
- `tools/validate_wildlife_batch_v131.gd`: eight existing v131 wildlife assets and three selected Quaternius models import with rigs/locomotion clips; catalog count is 52 and all three selected actors attach **PASS**.
- `tools/qa_v132_integrity_probe_tmp.gd`: Tavin model import and clips, city builder initialization, sampled terrain alignment and floor ray hits for eight Greyfen/Cinderwatch homes **PASS**. This temporary probe is not included in the package.
- The climbing route's separate focused probe passed ascent/descent, rope clue targeting, preserved evidence count, XP/achievement, safe save/load and recovery.
- Headless Godot shutdown still logs four ObjectDB instances and two resources in use. These cleanup warnings remain unresolved.

## Confirmed gaps found during the check

- Some Gullwatch townhouse doors are visible surfaces on a solid collider; the nearby trigger may start the interior transition before the player reaches the wall. Enter/exit interaction needs a normal playthrough and may require a split wall opening.
- The Gullwatch quay near the edge of the terrain contour needs collision testing.
- House probes establish sampled height and a floor collider, not step height, furniture clipping, player traversal or every other building/interior. Decorative plinth overlap and raised thresholds remain unverified.
- Three Quaternius models use authored flat material color factors rather than image textures. They pass import/rig/clip checks; gameplay-distance visual quality is not yet verified.

## Packaging note

The raw selected source copies and license file in `work/quaternius_animals/` are ignored by Godot and now excluded from the player ZIP. Runtime models, the retained CC0 license notice, and the asset register remain included. The game archive does not need duplicate development files.
