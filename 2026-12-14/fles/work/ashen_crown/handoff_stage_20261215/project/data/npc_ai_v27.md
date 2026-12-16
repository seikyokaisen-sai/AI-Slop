# NPC AI v27

NPCs use a small utility-style state model: routine, attentive, wary, watchful, and terrified. Decisions are made on the world AI's throttled update rather than every rendered frame. Hostile proximity overrides schedules and selects a bounded flee destination. Player proximity suppresses wandering and turns the body/head toward the player. Work routines are anchored to authored points and do not use expensive global navigation.

Current limitation: this is local awareness and schedule movement, not a full dialogue memory, faction simulation, or navmesh-based pathfinding system.
