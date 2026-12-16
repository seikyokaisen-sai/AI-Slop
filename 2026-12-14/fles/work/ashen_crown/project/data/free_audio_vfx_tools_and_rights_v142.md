# Free Audio, Voice, and VFX Tools — Ashen Crown (v142)

**Status:** Researched production options; no assets generated or integrated. Tool access being free does not automatically mean its outputs are licensed for a commercial release. Re-check the linked terms when generating each asset and retain a dated copy with the asset record.

## Recommended starting set

| Need | Candidate | Free path and useful fit | Rights / limitations to track | Recommendation |
|---|---|---|---|---|
| SFX generation | [Adobe Firefly Sound Effect Generator](https://www.adobe.com/products/firefly/features/sound-effect-generator.html) | Free with an Adobe account; prompt-based effects, useful for spell layers, doors, weather, creatures and cinematic accents. | Adobe says commercial use is allowed for output generated with the commercially released Firefly version, subject to its guidelines. Check the exact model/product mode selected and save its terms/version with each batch. | Best first web generator for bespoke SFX; audition and edit every result. |
| SFX generation | [jsfxr](https://sfxr.me/) | Free browser tool; quick UI clicks, pickups, magic blips, menu feedback and placeholder effects. | It is deliberately 8-bit/synthetic. Verify the current project's generator license before release; do not mistake this sound for the game's final organic/orchestral sound palette. | Good for prototypes/UI or heavily layered stylized sounds, not a full soundscape. |
| SFX library | [Freesound](https://freesound.org/) | Large user-contributed source library; useful for raw field recordings to transform into game sounds. | License is per recording: CC0 is easiest; CC BY requires attribution; CC BY-NC is unsuitable for a commercial game. Verify source recording rights and preserve the credit/URL. | Source sparingly, then edit/layer to create a distinct Ashen Crown sound. |
| VO scratch / prototype | [TTSMaker](https://ttsmaker.app/) | Free web TTS; browser voices run locally in the browser and can be used for timing/storyboard prototypes. | Current terms distinguish browser voices from cloud voices: browser voices use Supertonic 3 under OpenRAIL-M; commercial use is permitted with use restrictions, including labeling published audio as machine-generated. Cloud voices belong to third parties and are not licensed by TTSMaker for commercial use. No impersonation; service forbids automation. Terms can change. | Use browser voices for temporary timing and accessibility checks. Do not use cloud voices in a commercial build without a separate license. |
| VO prototype / local pipeline | [Kokoro TTS model](https://huggingface.co/hexgrad/Kokoro-82M) and [original CC0 Kokoro voices](https://github.com/n33kos/kokoro-voices) | Free local generation; can test distinct fictional voice palettes without uploading scripts. | Code/model/voice licenses are separate. The cited Kokoro model declares Apache-2.0; the linked voice repository declares CC0 for its included original voice packs. Check model card, phonemizer/runtime dependencies, and voice source individually before redistribution. Output quality may not convey nuanced acting consistently. | Promising for scratch lines and stylized incidental barks. Keep human performance/recording as the target for key scenes unless listening review shows acceptable acting. |
| Full VO / emotional performance | Original actors, or a licensed actor-directed service | A genuinely free, reliable option for a large cast with nuanced emotion was not verified. TTS tools can stage lines, but tone, subtext, breath, continuity and character identity need performance review. | Do not clone or imitate a real actor/celebrity. Secure written performer consent, usage scope, credits, and voice/model rights for every final line. | Use synthetic scratch VO first; reserve important cast moments for an actor-directed recording pass if release quality demands it. |
| In-game VFX authoring | [Godot 3D particles](https://docs.godotengine.org/en/stable/tutorials/3d/particles/index.html) | Built in, no extra tool cost; author spells, embers, fog wisps, impacts, weather and boss tells directly in scenes. | Engine is MIT-licensed; game assets remain separately owned/licensed. Use measured particle limits and lower-cost settings for laptop support. | Primary runtime VFX pipeline. Build lightweight original effects rather than importing video effects. |
| VFX modeling / flipbooks | [Blender](https://www.blender.org/about/license/) | Free/open source; create meshes, rig/animation, hand-authored flipbook textures and rendered cinematic elements. | Blender can be used commercially; keep third-party add-ons/assets/models under their own licenses. | Primary offline art tool; focus on low-poly readable effects and controlled texture sizes. |
| Cinematic/look tests | [Adobe Firefly video effects](https://www.adobe.com/products/firefly/features/ai-video-editor/video-effects.html) | Free account includes a daily generation for short (5–20 second, under 200 MB) uploaded MP4 clips; useful for testing grading, bloom, grain, or teaser treatments. | This is an effect-on-video workflow, not an in-engine VFX generator. It may not provide transparent sprites or reusable Godot particle resources. Treat it as look development unless output terms and technical form suit a specific shot. | Optional for cinematic mood tests; actual gameplay effects remain in Godot/Blender. |
| Music scratch | [Flow Music](https://www.flowmusic.app/) | User previously authorized exploring this web workflow; useful to audition biome/motif ideas alongside the v142 prompt pack. | Product privacy/terms and output rights should be checked in the active account before any release use. Do not treat generated music as cleared solely because the page is accessible. | Use only after the user reviews the biome roster/prompts and a license check is recorded. |

## Practical pipeline for this game

1. Write a cue card before prompting: scene/biome, listener emotion, source/action, duration, loop/one-shot, gameplay function, and neighboring cues.
2. Generate two or three rough choices. Keep only the one that fits the character/region and leaves room for dialogue and combat tells.
3. Edit and layer source audio so repeated abilities do not sound like the same stock output. Keep source, prompt, date, model, downloaded file, edit history and license in the asset ledger.
4. For VFX, describe gameplay readability first: cast tell, travel path, impact, linger, and safe/unsafe color. Author the effect in Godot/Blender; test at the actual camera distance and laptop settings.
5. For dialogue, write for breath and playable scene timing. Generate scratch lines only from original scripts. Ask a human listener to review pronunciation, emotional read, pacing, subtitle fit, and mix before treating a line as final.

## Rights checklist before a release build

- Record the exact site/tool, account/tier, generation date, model, input prompt, output filename, terms URL/version, license, attribution and restrictions.
- Check model weights, voice pack, runtime, phonemizer, plug-in, sample and generated output separately; one permissive code license does not clear all bundled components.
- Reject NC assets and any material with unclear ownership or a noncommercial/research-only restriction.
- Do not submit private user material, unlicensed recordings, or real-person voice references to online generators.
- Keep a clean original project source and record every edit to generated audio/assets.

## Source checks

- [Adobe Firefly SFX pricing and commercial-use guidance](https://www.adobe.com/products/firefly/features/sound-effect-generator.html)
- [Adobe Firefly video effects and daily free generation details](https://www.adobe.com/products/firefly/features/ai-video-editor/video-effects.html)
- [TTSMaker current terms](https://ttsmaker.app/terms/)
- [Kokoro model card](https://huggingface.co/hexgrad/Kokoro-82M)
- [Original CC0 Kokoro voice repository and separate-license note](https://github.com/n33kos/kokoro-voices)
- [Godot 3D particle documentation](https://docs.godotengine.org/en/stable/tutorials/3d/particles/index.html)
- [Godot license](https://godotengine.org/license/)
- [Blender license and commercial-use FAQ](https://www.blender.org/about/license/)
- [Freesound license FAQ](https://freesound.org/help/faq/)
- [Flow Music](https://www.flowmusic.app/)

