# External asset register — v132

This register lists the selected external runtime assets added in v132. Only three individual animal files were used; the complete pack/archive was not copied into the project.

## Quaternius — Ultimate Animated Animal Pack (2021)

- Creator/source: [Quaternius, Ultimate Animated Animal Pack](https://quaternius.com/packs/ultimateanimatedanimals.html) (July 2021 release; official page lists glTF and CC0).
- Selected creator download: [public pack folder](https://drive.google.com/drive/folders/1uJ3N5HfB7jKTseJUNQr3N4YaN0UuEtHk?usp=sharing), [glTF folder](https://drive.google.com/drive/folders/1yJXdB1iSrI8Db7hG77zxZ66vKsqIt0ry?usp=sharing).
- License: **CC0 1.0 Universal**, public-domain dedication. The creator's `License.txt` is preserved unchanged at `data/licenses/quaternius_ultimate_animated_animals_2021_license.txt`; it identifies CC0 1.0 and links to [creativecommons.org/publicdomain/zero/1.0](https://creativecommons.org/publicdomain/zero/1.0/).
- Changes: selected individual glTFs were palette-tinted for the setting and use canonical `idle`, `walk`, `run` animation names. Their rigs and authored animation data are retained. The pack is not presented as original Ashen Crown modeling.

| Project asset | Game use | Imported source model | Current project SHA-256 |
| --- | --- | --- | --- |
| `characters/quaternius/sunmere_longhorn_bull.gltf` | Existing Sunmere Longhorn record; replaces its procedural display model without adding a duplicate species. | Bull | `79666118973ebf00bb4db117a09d75bd66aa624913e137b6d0b36fc0bc354d94` |
| `characters/quaternius/sunmere_dusk_wool_alpaca.gltf` | New Sunmere Dusk-Wool Alpaca ambient species. | Alpaca | `1e72f43329f1577561a01f868e4a219151020790d52ef4b70c7f62e92dd64159` |
| `characters/quaternius/highcrown_wickrunner_husky.gltf` | New High Crown Wickrunner Husky ambient species. | Husky | `6469329a7fecca966994191d747da7fa4db5b14b7846dc3f9a4a09f2dc395278` |

Integration uses the fauna catalog's existing placement, hunt collision, drops, bestiary discovery, and active-actor cap. The original animal interaction collider remains on the game-owned `Area3D`; the imported glTF is visual/animated content. The two new catalog records are designed as ambient wildlife. The current behavior remains lightweight flee/roam ecology and does not add predator combat or a pet system. These three glTFs use authored material color factors rather than image textures; their imported palette is present, but a normal-camera art review is still needed.

## Validation status

The three files were parsed as glTF JSON during integration. Each has one skinned mesh/skin and idle, walk, and run clips; current imported file sizes are approximately 0.91 MiB, 2.22 MiB, and 2.32 MiB respectively. `scripts/world.gd` maps all three fauna names to the matching `res://` asset paths. Godot 4.8 editor import and runtime validation passed: all three model nodes and their locomotion clips import, and all three actors attach to the 52-entry fauna catalog. This verifies import and connection, not final normal-camera visual quality.
