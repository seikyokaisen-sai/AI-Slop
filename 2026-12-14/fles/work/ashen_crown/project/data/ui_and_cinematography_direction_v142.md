# UI and Cinematography Direction — The Ashen Crown (v142)

**Status:** Production direction and acceptance criteria, not an implementation claim. The current title menu, HUD, and opening scene exist in the prototype, but the requested final quality has not been established through a full visual and usability review.

## Design promise

The interface and camera should make Ashen Crown feel authored, legible, and emotionally present. The player should see the world first, understand the next useful action quickly, and feel that menus, codex pages, scenes, and gameplay belong to the same place. A dark-fantasy frame is not permission to make type tiny, put decoration over information, or hide interaction states.

Learn from strong games at the level of design decisions, not surface copying: contextual labeling and predictable navigation from accessibility guidance; a HUD whose prominence reflects gameplay importance; environmental staging that directs attention; and camera choices motivated by player agency and character relationships. The Xbox UI-context guideline emphasizes that a player should understand which screen they are on, what a control does, and what will happen when selected. HUD guidelines recommend glanceable status, scalable elements, and avoiding visual prominence for secondary information. Rockstar North's spatial-cinematography talk describes using environment design to guide a player-controlled camera; Santa Monica developers describe the cross-discipline work required to sustain God of War's no-cut camera. These are lessons, not requirements to reproduce those games' layouts or gimmicks. [Xbox UI context guideline](https://learn.microsoft.com/en-in/xbox/accessibility/xbox-accessibility-guidelines/114), [HUD guidelines](https://accessiblegamedesign.com/guidelines/HUD.html), [GDC: spatial cinematography](https://www.gdcvault.com/play/1025736/Game-Development-Pipeline-A-Guide), [Santa Monica Studio: no-cut camera process](https://blog.playstation.com/?p=220456).

## Visual identity and information hierarchy

- **Identity:** continue the existing broken-crown / bell idea through ink-black, warm parchment, tarnished brass, ash, and selective regional color. Use one strong display face for headings and a highly readable companion face for body text, numbers, and buttons. Fonts carry hierarchy and location flavor; never use a novelty face for long reading or small controls.
- **Hierarchy:** each screen has one clear title, one dominant task, visible selection/focus, short action labels, and nearby feedback. Decoration supports the reading path instead of competing with it.
- **Texture:** use restrained paper grain, etched linework, and brass rules at panel edges. Keep the underlying game visible where the player benefits from context. Avoid noisy backplates and repeated ornaments around every row.
- **Motion:** short, calm transitions with clear focus movement; no looping decorative animation that competes with combat or reading. Respect reduced-motion settings.
- **Regional expression:** use a shared component system and change a few controlled accents (wax, metal, ink or region sigil) for maps, records, shops and chapter artifacts. Do not re-theme every screen into a separate UI.

## Title and loading screens

The start screen should read like an invitation into this particular story, not a generic list placed over a random landscape. Compose a stable view of a recognizable Ashen Crown landmark or a small story tableau; use a meaningful, slow environmental motion and a distinct title mark. Keep the visual center clear and the menu text in a calm, high-contrast zone. The selected action has a visible focus and a one-line explanation when its consequences are not obvious.

Required title actions: **Continue Chronicle** (choose a save when more than one exists), **Begin**, **Load Chronicle**, **Settings**, **Help / Field Manual**, **Credits**, and **Quit**. A disabled or unavailable option explains why. First-run launch must clearly distinguish Begin from Continue. Loading has a world-appropriate image or animated detail, one concise tip drawn from the Help system, and an obvious transition to control; never present loading as an indefinite static failure screen.

## Player HUD

The HUD must be redesigned and then checked in the actual running game; the present poor HUD is not acceptable as a final state.

- Preserve a clear view around Kael and the center of combat. Limit persistent elements to information the player needs while moving: health, stamina, Aether/magic, selected spell or weapon, interaction cue, immediate objective/compass, and essential condition feedback.
- Use a consistent, readable shape language. Give resource bars both a stable visual fill and a short numeric/context label in the pause/inventory view; do not require color alone to distinguish states. Use restrained animation when a value changes.
- Keep objective title and immediate instruction distinct from optional clue text. Let the Field Chronicle offer more detail without pinning a paragraph to the screen.
- Interaction prompts should say what action is available and display the current input binding. The prompt must disappear when out of range or blocked, and give feedback when an interaction succeeds or fails.
- Group status ailments and temporary buffs, cap simultaneous HUD noise, and put longer explanations in the Field Manual.
- Support HUD scale, HUD opacity, subtitle scale, high-contrast option, and reduced motion. Provide a compact mode that hides nonessential elements outside combat.
- Check at the laptop's actual resolution and common window sizes, including a small 16:9 window, while verifying safe margins, readable font size, focus states and no overlap with subtitles, prompts or boss telegraphs.

HUD guidance recommends scaling/custom placement where feasible and designing for glanceability; for this project, first offer reliable global scale/opacity and a compact toggle because a full drag-and-drop layout editor would add cost without resolving hierarchy. [HUD design guidance](https://accessiblegamedesign.com/guidelines/HUD.html).

## Menu, inventory, journal, settings, and help

- **Pause menu:** resume, Chronicle/save, equipment, inventory, map, quests/Chronicle, skills, bestiary, settings, help and return to title. The current screen and back destination are always visible; cancel/back never drops the player into an unrelated page.
- **Inventory/equipment:** separate owned, equipped, quest, and consumable items. Show comparison and effect in plain language; pickup does not silently replace the equipped item. Filters and sort order remain consistent across pages.
- **Chronicle:** separate evidence, objective steps, discovered regions, testimony, character relationships, and theories. Mark confirmed fact versus conflicting witness account without spoiling an unresolved interpretation.
- **Settings/calibration:** master/music/ambience/SFX/voice sliders; subtitles and speaker labels; text size; UI scale/opacity; key rebinding; controller sensitivity/dead zones; camera sensitivity and FOV; graphics presets and display mode; reduced motion; brightness calibration; and Relaxed/Standard survival pressure. Every setting previews or states its effect and persists after restart.
- **Help:** searchable Field Manual with mechanics learned, controls, tutorials, status effects, class/spell fundamentals, save behavior, and accessibility options. Tutorials can be replayed after discovery. Tips should explain decisions, not interrupt every action.
- **Navigation:** keyboard, mouse, and controller focus paths; visible focus ring; no hover-only action; consistent accept/back keys; meaningful confirmation for overwrite/delete/return-to-title; no modal without a clear exit. Labels stay next to their slider/toggle and selection explains the expected result. [Xbox UI-context guideline](https://learn.microsoft.com/en-in/xbox/accessibility/xbox-accessibility-guidelines/114).

## Cinematic language and camera plan

Ashen Crown should use a **hybrid camera grammar**. Continuous or nearly continuous camera movement can preserve presence for a handoff from play to dialogue or an intimate walk-and-talk. Composed cuts are better for clear geography, reveal, cross-cutting, ensemble reactions, combat scale, and moments where the player needs to see information outside Kael's gaze. The production does not adopt a no-cut camera as a prestige checklist: the God of War team describes it as a large collaboration across camera, cinematic art and engineering, so it is appropriate only where it improves this story and remains feasible.

Every authored scene gets a compact scene card:

1. **Dramatic turn:** what changes because this scene happens? Who owns the decision?
2. **Space and screen direction:** where are the characters, exits, important props, light source and player return point?
3. **Shot intent:** establish geography, show a clue, let two people disagree, isolate a reaction, or release control. Use a close-up only when the face or hand action contains story information.
4. **Blocking:** assign each character an intention and action; avoid a row of stationary speakers. Use listening behavior, interrupted tasks, distance, eyelines and movement to reveal relationships.
5. **Camera:** define height, distance, lens/FOV, movement, focus target and transition back to gameplay. Keep the camera out of walls and readable at laptop aspect ratios.
6. **Sound and light:** scene-specific motif/ambience, intentional silence, dialogue mix, subtitle timing, important prop sound, and change to lighting/weather only when story-motivated.
7. **Player experience:** skip input, optional replay/Chronicle recap, audio/subtitle behavior, input lock and reliable restoration of player/camera/HUD/control.

Use a varied rhythm: wide compositions for scale and isolation, medium two-shots to let relationships breathe, selective close views for confession/evidence, and environmental inserts that invite the player to interpret. Don't shoot every exchange as shot/reverse-shot, and don't use black bars or slow motion as substitutes for staging. Establish and preserve screen direction during action; create deliberate stillness before a major reveal. Strong environmental storytelling lets props, lighting, composition and responsive world systems carry evidence, so avoid explaining everything in dialogue. [GDC: environmental storytelling](https://www.gdcvault.com/play/1012647).

The world itself should stage discovery: a tower interrupts the skyline before its story is explained; a road or gate frames a settlement; an empty place shows what changed after a choice. Spatial composition should support exploration and player-controlled view, following the ideas in Rockstar North's spatial-cinematography session without reusing any specific mission scene. [GDC: spatial cinematography](https://www.gdcvault.com/play/1025736/Game-Development-Pipeline-A-Guide).

## Atmosphere, music, and scene transitions

- The scene's acoustic space changes with place: indoor voice reflections and close prop sounds, outdoor wind/water/foliage, settlement work rhythms, and carefully placed silence. Avoid constant music under every line.
- Let regional themes modulate, thin, or fall away during testimony and confrontation. Reintroduce a motif after the scene when it can carry changed meaning. Boss music must leave transient space for attack tells and dialogue.
- Crossfades and ambience transitions should be tied to geography, door thresholds, mood, and story state. Do not hard-cut the region mix because a scene begins unless the cut is intentional.
- Cinematic lighting is allowed to guide focus, but the character must remain legible and match the return-to-play lighting. Keep effects and lights within laptop budgets.

## Acceptance gates before calling UI / cinematics complete

1. **Visual pass:** capture the title screen, HUD in exploration/combat/dialogue, pause, inventory, Chronicle, settings, Help, save/load and loading screen at native laptop size and small-window size. No clipped text, overlaps, unclear selection, hidden controls, or dominant clutter.
2. **Usability pass:** a new player can identify Begin/Continue, pause, current objective, interact, equip, save/load, change audio/subtitles, and find skipped tutorials without coaching. Check keyboard/mouse and controller focus paths.
3. **Accessibility pass:** verify text scaling, contrast, non-color status distinction, subtitles/speaker labels, reduced motion, HUD scale, audio controls and input remapping.
4. **Cinematic pass:** for every main-story scene, verify story turn, ensemble agency, clear camera marks, body performance, lighting, voice/music/ambience mix, subtitle sync, skip/replay behavior, and exact restoration of gameplay state.
5. **World-to-camera pass:** landmark silhouettes and traversal routes guide attention without obstructing free view; the player can see important threats, signs, stairs, doors and route edges at intended camera distance.
6. **Performance pass:** profile menu fades, dialogue portraits, particles, post effects and active scene lights using the player's laptop. Keep the visual language even when reduced settings are active.
7. **Human review:** perform the scene and UI review with a fresh save and no developer narration. Record issues by severity, fix blockers first, then repeat captures.

## References and application notes

- [Xbox Accessibility Guideline 114 — UI context](https://learn.microsoft.com/en-in/xbox/accessibility/xbox-accessibility-guidelines/114): predictable screen hierarchy, descriptive controls, clear effects, and nearby labels.
- [Accessible Game Design — HUD](https://accessiblegamedesign.com/guidelines/HUD.html): importance-weighted prominence, glanceability, scale and multimodal feedback.
- [GDC — Environment Design as Spatial Cinematography](https://www.gdcvault.com/play/1025736/Game-Development-Pipeline-A-Guide): guide attention with authored space while the player controls the camera.
- [GDC — What Happened Here? Environmental Storytelling](https://www.gdcvault.com/play/1012647): build history through props, lighting, composition and system response.
- [PlayStation Blog — God of War's no-cut camera](https://blog.playstation.com/?p=220456): example of the multidisciplinary production cost and deliberate camera ambition of a continuous-shot approach.

