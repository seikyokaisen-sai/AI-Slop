# Aether & Spellblade Combat — v43 Foundation

## Design intent
Magic is a tactical companion to swordplay, not a replacement for it. Kael's connection to the Heartfire is expressed through a small, readable set of combat abilities. Costs, cooldowns, and distinct effects make spell choice matter during encounters.

## Implemented attunements

| Attunement | Cost | Cooldown | Effect |
|---|---:|---:|---|
| Heartfire Bolt | 16 Aether | 0.9 s | Ranged projectile; deals 2 damage. |
| Winterbind | 12 Aether | 1.15 s | Ranged projectile; deals 1 damage and slows a struck hostile for 3.5 seconds. |
| Heartward | 18 Aether | 2.0 s | Restores up to 28 vitality and shows a brief golden aura. |

- Right mouse button casts the currently selected attunement.
- C cycles through the three attunements.
- The HUD displays the current attunement and the cycle key.
- Aether regenerates at the existing rate; Aether Vials remain usable.
- The selected attunement is persisted in save metadata version 12. Older saves default to Heartfire Bolt.

## Narrative connection
The names are provisional combat vocabulary, not a claim that Kael has mastered five formal schools. Heartfire Bolt is the raw ember left in the old royal power. Winterbind is a defensive counter-current drawn from the island's cold ward-lines. Heartward is a small act of restoration, echoing the fragments of ordinary lives that the Crown consumed.

The Heartfire's true origin, the Crown's memory-harvesting practice, and the Hollowborn's lost identities remain the central lore. Future story missions should teach or earn new techniques through people, places, and consequences rather than placing a generic spell vendor in every town.

## Balance and implementation limits
- Values are first-pass prototype tuning and require playtesting.
- Projectiles use a ray-hit result with a visible traveling orb; they are not yet full physics projectiles with collision along their travel path.
- Frost slows hostile pursuit movement; it does not yet interrupt an attack already winding up.
- Heartward is healing, not a damage-absorbing shield.
- No skill tree, spell crafting, elemental reactions, enemy resistances, or unlock quest chain is implemented in this milestone.
