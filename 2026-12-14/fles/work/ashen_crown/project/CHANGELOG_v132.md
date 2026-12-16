# v132 — Roads above the bell

This batch strengthens traversal, character and fauna assets, collision, accessibility, and project verification. It remains a laptop-friendly prototype pass; the full world, campaign, and final art are still ahead.

## Gameplay and world systems

- Added an authored **E-activated ladder route** to the Blackpine signal beacon. Kael climbs to a collision-backed lookout, examines the existing cut rope clue, and can descend at the upper ladder anchor. The route preserves the existing 3/3 evidence requirement in *The Last Watch* and its existing XP/achievement flow. A contextual tutorial and Field Manual page explain the route; safe saves and fall recovery are covered.
- The Greyfen and Cinderwatch house shells now sit at their sampled terrain height and their visible interior timber floors have collision. This is a targeted correction; threshold steps, furnishings, all other structures and rooms still need interactive collision review.
- Replaced the spherical field-pickup placeholders with distinct low-poly forms: health/mana phials, memory crystal, sword, mantle, and token fallback. Pickup collision and metadata remain unchanged. This does **not** finish the inventory/loadout system; selected gear pickups can still auto-equip as a temporary shortcut.
- Added a persisted **Reduce Menu / Loading Fades** setting in Calibration. It removes menu/loading transitions without changing camera or gameplay movement.
- Added a prioritized genre-mechanics audit in `data/mechanics_adaptation_v132.md`; it records status, Ashen Crown-specific use, performance/content cost, and next gates. It deliberately distinguishes future recommendations from implemented features and calls out the current pickup/equipment shortcut.

## Models and external asset use

- Integrated three selected, palette-adjusted animal models from Quaternius's 2021 Ultimate Animated Animal Pack: the existing Sunmere Longhorn now uses the Bull model, plus the new Dusk-Wool Alpaca and High Crown Wickrunner Husky records. Their imported rigs expose `idle`, `walk`, and `run` clips. The new catalog total is 52 named species; 19 now have bespoke skinned models. Nearby animated fauna remain capped to protect the laptop target.
- Only three animal files were copied from the pack. Its original CC0 license text, source links, file hashes, and transformation notes are in `data/asset_license_register_v132.md` and `data/licenses/`.
- Added Tavin's original rigged route-runner model and generation script, guided by the established story bible. It is an authored asset for his later story appearance, not a final model and not yet spawned into the playable quest chain. The story still keeps his voluntary absence unresolved at the start.
- Updated Nessa's coat palette for stronger story-character contrast. Revised pickup forms and cast-model captures live in `validation_logs/` during development and are not part of the player archive.

## Music and combat polish carried into this build

- Added the 56.67-second original opening score, composed from synthesized strings, bass, harp, and bell tones. It follows the current ensemble cinematic and crossfades back to Valdris when control returns. This is instrumental music, not performed voice acting.
- Burn and bleed now tick damage through the existing hostile defeat/loot path; weapon and skill descriptions match those effects more closely. Natural, varied cast performances are still not present.

## Integrity and validation

- Fixed the Gullwatch city builder's Godot parse failure by explicitly typing a loop-derived coordinate. The prior error stopped `GullwatchCity` from initializing; Godot 4.8 editor import/script scan now passes and the runtime startup no longer reports that initialization error.
- Updated the wildlife runtime validator for the current 52-record catalog. It passed all eight prior v131 wildlife models and all three selected external models, including rigs, locomotion clips, model materials, and actor attachment.
- A temporary integrity probe passed main scene startup, the Gullwatch city builder, Tavin model import/locomotion clips, and root/collider ray checks for all eight Greyfen/Cinderwatch houses. The temporary probe is excluded from the game archive.
- Godot 4.8 editor import/script scan and 300-frame headless startup both pass. A live 1280×720 game-window review showed the title and calibration screens fit. The calibration values and Reduced Menu / Loading Fades toggle were visible; the smaller laptop window makes fine text read small.
- Headless shutdown still reports four leaked ObjectDB instances and two resources in use. These are shutdown cleanup warnings, not parse/startup failures, and remain a cleanup investigation item.

## Known gaps

- The live title/calibration view is readable, but its background still shows a compact, sparse prototype with simple building and terrain forms. This is visibly below the requested authored 2000s-era art benchmark; v132 is not a visual finish pass for a full city.
- The project has no Git history, so existing edits cannot be attributed to Antigravity or any other editor. Antigravity opened to a sign-in welcome screen with no project workspace loaded. The filesystem scan found no Antigravity/Gemini-specific files or obvious backup artifacts.
- Gullwatch now initializes, but several visible townhouse doors are painted on a solid collider; their exterior interaction/door transition needs an in-game enter/exit check. The quay near the island contour also needs traversal review.
- The house ray probe verifies collidable floors and sampled house height, not every player movement/threshold case. Greyfen decorative plinth overlap, shoreline collision, quarry shelves, every interior, mounts, and all buildings still need hands-on review.
- The three selected Quaternius glTFs use authored material color factors rather than image textures. Their model/clip imports pass; normal-camera art review remains necessary before treating them as a final look.
- The current pickup auto-equip shortcut remains. Separate pickup, inventory ownership, comparison, class-compatible slots, armor/accessories, and loadout selection are planned.
- The land is still about 0.375 km² against the 40–42 km² planning target. No terrain streaming is implemented. The desired ~100 main and ~150 regional/side stories, a complete Tavin arc, 150 enemies, a final city vertical slice, natural recorded voice cast, and production-ready finishing remain future work.
