# The Ashen Crown — v99

## Greyfen: The Drowned Ledger
- Expanded the quest beyond retrieving its three pages. Once the ledger is recovered, Kael must hear from Pella and Old Fen, two people whose families appear in the record.
- Added three persistent resolutions: speak names with each family's consent; publish all names beside the Crown's altered roll; or shelter names while publishing evidence of the erasure.
- Lysa, Pella, Old Fen, the Greyfen board, and the drowned chapel now respond to the selected outcome. The Journal tracks pages and family testimonies, and the objective updates between beats.
- The Reedweaver Mantle reward now unlocks the actual armor catalog item. The quest also grants experience; it no longer silently changes armor defense without recording item ownership.
- The story keeps the outcomes morally complex: public proof can expose families, shelter protects them while withholding names from public history, and consent takes time while accepting that some names remain private.

## Validation and limits
- Godot 4.8 headless editor scan and bounded startup completed with no script parse or startup errors.
- Godot could not write `user://` logs in this sandbox. Forced shutdown reports four leaked ObjectDB instances and two resources still in use; these warnings predate this quest change.
- Dialogue-choice presentation, all three outcomes, save/load persistence, and their visual/audio aftermath still need interactive playtesting.
