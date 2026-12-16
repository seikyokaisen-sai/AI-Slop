# The Ashen Crown — v48 visual production pass

## Character art and articulated rigs
- Replaced the capsule-and-box humanoid placeholder with a layered, stylized low-poly fantasy character kit: shaped heads, visible facial features, layered tunics, leather harnesses, metal pauldrons, greaves, boots, pouches, sheathes, crests, and character-specific headwear.
- Added four hand-painted seamless texture tiles for cloth weave, worn leather, scratched iron, and skin variation; these are tinted per character palette.
- Rebuilt arms and legs as named pivot hierarchies with upper/lower limb and armor details. Existing player locomotion and combat animation now rotate the complete articulated limbs rather than isolated floating primitives.
- Added subtle idle breathing and arm sway to world characters. Hostile models receive distinctive horns, luminous eyes, and an attack warning ring; guards receive helmet details.
- Attached the player sword to the right-arm pivot so it follows attack and casting poses.

## Settlement architecture
- Added visible stone foundations, exposed timber corner posts, roof trim, shutter slats, door straps and handle, and chimney crowns to the modular town-house builder.
- Retained the existing texture palette and GL Compatibility renderer; the art target is authored PS2-era stylization, not photorealism.

## Scope and validation
- This is an authored procedural mesh kit and pivot rig built from Godot mesh resources, not a full skinned Skeleton3D/AnimationPlayer production rig. It provides a stronger visual baseline and actual articulated transforms while leaving a future skinned animation pipeline as a distinct task.
- Godot runtime was not available in the build environment. Scene parsing, visual quality, animation behavior, collision, and performance still require in-engine validation.
