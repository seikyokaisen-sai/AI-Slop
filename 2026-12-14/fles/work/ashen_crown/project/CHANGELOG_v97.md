# The Ashen Crown — v97

## Character continuity and visual identity
- Added Aldric's later confession after four regional testimonies: the purge order left village names blank, and he wrote the names into its margin. The event and his admission enter the Chronicle.
- Mira's reaction to Aldric reflects whether Kael exposed or guarded the first purge truth.
- Rook's and Marden's repeat dialogue now remembers the specific outcome of their respective choice quests.
- Consequential dispositions no longer get overwritten by the generic conversation counter. Mira's trust/wariness is applied to her actor immediately; Aldric's shame persists in the save.
- Added small low-poly costume and prop signatures for Aldric, Rook, Marden, Aster, and Halden to distinguish their silhouettes and make story history visible on the models.
- Added `data/story_canon_v97.md` with the established chronology, character voice anchors, dark-fantasy tone rules, current implementation notes, and future expansion boundaries. It explicitly preserves unresolved lore questions without making them continuity errors.

## Compatibility and limits
- Existing quest, world flag, and disposition save fields are reused. No save version bump or new asset dependency.
- This improves the current procedural models with story-specific attachments; it is not a replacement for the later authored character art and animation pass.
- Validate with Godot 4.8 editor parsing and bounded startup. Interactive dialogue, model silhouette, and save/load checks remain necessary.
