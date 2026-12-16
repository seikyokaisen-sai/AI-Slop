# The Ashen Crown — Production Roadmap v85

## v85 — Kael hero silhouette and secondary cloth motion

### Implemented in source
- Tapered low-poly cloth mesh helper with generated normals.
- Pivoted scarf tail and folded secondary cloth strip.
- Split coat-tail panels with restrained silver hems.
- Locomotion/sprint-driven scarf lag and coat-tail sway.
- Existing named rig pivots and sword-hand attachment preserved.

### Acceptance still pending
- Godot 4.3 import and GDScript parser validation.
- Inspect front/back faces and lighting on the cloth meshes.
- Verify scarf and coat tails do not intersect legs or weapon during run, dodge, attack and block animations.
- Inspect at gameplay camera distance and low graphics preset.

## Next milestones

### v86 — Kael final hero asset integration
- Replace remaining primitive face/hair/hand/boot forms with authored, coherent meshes.
- Add proper deformation-friendly rig skinning and animation clips.
- Create consistent material maps and a gameplay-distance LOD.

### v87 — NPC and creature production
- Distinct faction silhouettes, clothing sets and props.
- Rig-specific creature locomotion, attack, hit and death animations.

### v88 — World art and navigation
- Region-specific terrain/vegetation kits, authored roads and navigation links for bridges, interiors and dungeons.

### v89 — Integration and QA
- Godot 4.3 import/parser/runtime tests, collision and traversal regression, performance profiling and save/load regression.

Milestones are not complete until their in-engine acceptance checks pass.
