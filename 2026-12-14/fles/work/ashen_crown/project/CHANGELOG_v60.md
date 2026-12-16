# Changelog — v60

## Focus: readable guardian combat and spell counterplay
- Regional guardians now begin a clearly telegraphed committed lunge from a longer distance, rather than behaving like ordinary melee enemies.
- Guardian attacks resolve only when the player remains inside the strike radius after the lunge; lateral dodging and spacing are meaningful defensive answers.
- Guardian second phases increase lunge distance and strike pressure while retaining a readable wind-up.
- Winterbind now interrupts a guardian's active wind-up, visibly hides its attack warning and applies its existing movement slow. This gives the frost spell a defined tactical role beyond slowing pursuit.
- Ordinary hostiles retain their existing short-range wind-up and attack behavior.
- Existing save fields and defeated guardian persistence remain unchanged.

## Validation
- Static source review and archive integrity check performed.
- Godot 4.3 editor/runtime validation remains outstanding because no Godot executable is available in this environment. This is not a verified release candidate.
