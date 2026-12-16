# The Ashen Crown — v20: The Remembered Road

## World presentation
- Replaced capsule-only NPC/player silhouettes with lightweight assembled humanoid models: torso, head, cloak, arms, legs and character-specific headwear.
- Added timber framing, shuttered windows, chimneys and road flagstones to improve architectural identity and location readability.
- Added restrained fog, contrast/saturation tuning, low-density CPU ashfall and a subtle day/night ambience shift.
- Added warm lantern fixtures with shadowless OmniLights; restored lanterns flicker gently.

## Story and world simulation
- Added the side quest **Lanterns for the Lost**, offered by Nessa. Relight the west, road and mill lanterns, then return to Nessa.
- Added a nameless grave and a follow-up memory scene that only becomes available after the lanterns are restored.
- Added a broken cart inspection clue and reactive dialogue from Bram after the lantern quest.
- Added subtle low-cost NPC idle motion and character mood metadata.
- Added voice/performance direction and a first recording-ready dialogue pass in `data/voice_direction.md`.

## Audio
- Added a looping generated wind ambience, a resonant bell cue and a short sword-swing sound. These are original placeholder sound assets, not recorded voice acting.

## Persistence
- Save format advanced to v7. Older v5/v6 saves remain loadable; new lantern quest state and world flags persist.

## Performance intent
- Keeps Compatibility renderer, primitive meshes, no real-time shadows, no volumetric fog, no navigation meshes, and low-count CPU particles. Visual improvements rely on silhouette, composition, fog, color and restrained local lights rather than expensive rendering features.

## Validation
- ZIP structure and source-level consistency checked. Godot runtime/editor validation was not available in this environment; import and playtest in Godot 4.3+ before release.
- Added small tileable plaster, timber, roof, earth and cobblestone textures to give the modular environment more material variation without high-resolution assets.
- Replaced generic interaction markers with distinct low-poly silhouettes for the noticeboard, bell, grave, cart, shrine, memorial and cellar hatch.
