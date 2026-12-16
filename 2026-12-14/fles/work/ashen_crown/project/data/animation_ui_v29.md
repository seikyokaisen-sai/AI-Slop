# v29 animation and interface notes

Character motion is procedural and intentionally lightweight. The player uses a sine-based stride tied to planar speed, blended arm/leg rotations, small body bob, camera breathing, and a restrained sword idle sway. NPC limb motion is driven only while their existing low-frequency schedule/AI update runs.

The HUD adds a regional title and heading indicator, plus current day phase. The location label follows the same x-axis region boundaries as regional music: Greyfen west of -48, Cinderwatch east of 48, and Valdris between them.

Models remain primitive-mesh based to preserve the project's no-external-asset and GL Compatibility approach.
