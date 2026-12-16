# The Ashen Crown — v46 Combat & Targeting Pass

## Implemented
- Added toggleable hostile target lock with a 20 m acquisition radius, a forward-facing filter, periodic validity checks, and automatic release when a target dies or moves too far away.
- Kael turns toward a locked hostile while moving and fighting, making melee orientation more consistent.
- Replaced the single-pixel melee ray with a short-range spherical overlap query. This makes close-range sword hits less dependent on exact centerline alignment while retaining a forward-facing filter.
- Expanded the sword chain to 1 / 2 / 3 base damage across its three steps; weapon bonuses remain additive.
- Added Tab target-lock input. Existing save data is unchanged; save schema remains version 12.

## Validation limits
- Source review and archive integrity checks only. Godot 4.3+ editor import, parser, physics-query behavior, and hands-on combat tests remain required.
- This is an incremental combat prototype pass, not a finished AAA combat system or a claim of zero bugs.
