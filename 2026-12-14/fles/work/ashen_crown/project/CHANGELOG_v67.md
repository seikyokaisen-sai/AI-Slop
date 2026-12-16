# The Ashen Crown — v67

## The Eightfold Witness — regional exploration chain

### Implemented
- Added eight optional, region-specific Echo Shrines across Valdris, Greyfen, Cinderwatch, Blackpine, High Crown, Westreach, Sunmere and Southwatch.
- Each shrine uses a bespoke regional emissive color, a low-poly stone silhouette and a slowly floating memory-stone; no external assets or plugins are required.
- Interacting with a shrine records its witness in the existing `world_flags` array, adds a codex entry and Chronicle event, and awards 15 coins.
- Completing all eight witnesses grants a further 120 coins and a one-time health/Aether restoration, then records the Eightfold Witness conclusion in the codex.
- All discoveries and reward flags are saved through the existing save pipeline. Older saves remain compatible because the feature adds flags rather than changing the save schema.
- Shrine placements were checked against the island edge function and moved inward where needed to avoid the coastline mesh boundary.

### Story intent
The shrines connect the island's regional tragedies into one optional mystery: the Crown's first act was the erasure of the people who made it possible. This content reinforces the seven guardian revelations without making the optional chain mandatory for the main campaign.

### Validation performed
- Source-level checks for balanced delimiters, duplicate top-level functions and explicit `res://` references.
- Confirmed all eight shrine coordinates fall within the authored island boundary.
- Confirmed new progression uses the existing `world_flags`, codex, Chronicle and save routines.
- ZIP integrity checked after packaging.

### Validation not performed
Godot 4.3 is not installed in this environment. Engine parsing, import, headless startup, in-engine interaction, save/load and visual inspection remain pending. This build is not represented as engine-verified.
