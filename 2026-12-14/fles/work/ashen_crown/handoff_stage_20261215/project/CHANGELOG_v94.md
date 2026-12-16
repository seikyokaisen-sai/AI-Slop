# The Ashen Crown — v94

## Character animation and combat readability pass
- Hostile humanoid rigs now switch between idle, walk and run clips based on their actual AI movement speed.
- Hostile action clips keep priority until their recorded animation duration expires, preventing locomotion from interrupting attack and stagger reactions.
- Locomotion clip speed is scaled conservatively against movement speed to reduce foot sliding while preserving the existing low-cost rigid-pivot rig style.
- Added a dedicated Kael death/fall pose with arm spread, softened knees and a backward body lean before safe respawn.
- Player action timing now uses an explicit duration map for dodge, heavy attack, block, death, stagger, hit and cast actions.
- Kept the existing save format, scene structure, renderer and eight-region world unchanged.

## Scope notes
- This is an animation-system improvement using the existing procedural low-poly rigs. It does not claim that placeholder meshes have become finished authored production models.
- External authored GLB hero/creature assets, full skinning review and Godot animation-track QA remain future production-art work.

## Validation
- Source-level structural checks and package integrity checks are recorded in `data/static_review_v94.txt`.
- Godot 4.3 runtime/import testing remains pending because the engine is not installed in this environment.
