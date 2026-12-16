# Briar Route Sheet — v147

**Status:** verified spatial record for the existing Thatchmere causeway only. This is not a completed mainland placement sheet and does not authorize moving settlements or claiming the planned world acreage.

## Existing physical link

| Edge | Start → end | Length | Travel mode | Region sequence | Sectors |
|---|---|---:|---|---|---|
| Thatchmere causeway | Westreach shore `(-240,-180)` → Thatchmere `(-980,-300)` | 749.67 m | Continuous, collision-backed timber causeway; 94 deck sections | Westreach → Briar March | `eld_mainland/w01_n01` → `eld_mainland/w02_n01` |

Coordinates are X/Z world metres. The authored centerline is a straight, non-teleporting crossing:

```text
x(t) = -240 - 740t
z(t) = -180 - 120t
0 <= t <= 1
```

The regional boundary is the existing Briar March west edge at `x = -512`. The Westreach approach corridor around the causeway is classified before the broad High Crown latitude band, preventing an incorrect High Crown music/ecology transition. At `x = -512`, the approach is Westreach; immediately west of it, the route is Briar March. The physical route, Thatchmere, and the legacy shore approach are unchanged.

Automated coverage checks every deck's collision surface and region sequence, the two boundary sides, grounded player settling, and the maximum nine-sector terrain residency. A separate continuous-input harness exercises the traversal. First-time travel duration, camera-scale readability, audio quality, weather, and route feel still require human review on the target laptop.

## Remaining topology

- The Westreach shore approach to Greyfen's Sluice Ring / Drowned Causeway must be walked and mapped as a named edge; proximity alone is not proof of a designed route.
- The Greyfen-to-Blackpine trail and the Thatchmere winter path remain planned links. Their grades, hazards, landmarks, sector ownership, and travel-time targets are not yet verified.
- The streaming implementation remains terrain-only. Roads, props, NPC schedules, fauna, and persistent district state still need a bounded content-streaming design.
- No town center, island bound, or legacy save coordinate is moved by this route sheet.

## Expansion order

1. Manually review the present causeway and its audio/visual transition.
2. Walk and record the Greyfen and Blackpine connector routes, including grade, sector and region transitions.
3. Design content ownership/activation around measured routes and persistent world state.
4. Only then extend distant settlement districts or claim additional traversable acreage.
