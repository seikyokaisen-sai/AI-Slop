# v134 — Sectors, witnesses, and living sound

This batch connects three systems that need to work together before the world can grow safely: terrain ownership, story-state reactions, and fast regional audio transitions.

## World foundation

- Split the existing mainland terrain mesh and heightfield collider into four stable 512 m catalog sectors. Each sector owns a mesh and matching collider; shared-edge normals and height samples keep the x=0 and z=0 seams aligned.
- The coastline mask, height formula, UV scale, safety floor, starting apron, and current map footprint remain intact. All four sectors load together today. This is sectorized terrain, **not runtime streaming** and not the requested 40–42 km² map expansion.

## Story and atmosphere

- Four regional guardian aftermaths now respond to the outcomes the player chose: Greyfen's Bride and consent/publication/shelter; Cinderwatch's Kiln Warden and wage/lift/guild; Blackpine's Root-Eater and the beacon signal; Westreach's Drowned Admiral and census exposure/shelter. Their branch-specific lines are added to the Chronicle.
- Rapid travel across several region bands could leave an old ambience fade callback stopping the current audio player. Starting a newer region fade now cancels the prior transition before reusing either player.

## Validation

- Godot 4.8 editor import/script parse and 300-frame headless startup: pass.
- Terrain QA: four named sector nodes with matching mesh/collider pairs; height ray samples remain continuous across sector seams.
- Guardian QA: eight checks covering branch outcomes, defaults, Chronicle recording, and unknown guardian handling.
- Ambience QA: rapid Valdris → Greyfen → Cinderwatch → Westreach → Vesper transitions leave the final Vesper bed playing.
- Normal startup still reports four ObjectDB instances and two resources in use at shutdown; both validation stages exit successfully.

## Limits and next work

- Current ground remains about 0.375 km², far short of the 40–42 km² design target. Four sectors load at once; distant terrain, content streaming, LODs, region-owned prop/actor persistence, and a first long-distance authored corridor remain necessary.
- Seam QA checks center axes, not every coast, road grade, raised structure, or future loaded-sector edge. Keep testing ground contact and collisions as new regions are authored.
- Guardian dialogue now mirrors key outcomes, but still needs performed voices and cinematic/animation polish.
