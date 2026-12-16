# UI hierarchy and scaling review — v140

## Reference lessons

- Bandai Namco's official [Elden Ring starter guide](https://en.bandainamcoent.eu/elden-ring/news/elden-ring-starter-guide-tips-know-playing-the-game) describes an Auto HUD that keeps only the compass visible until the player asks to see the rest. Ashen Crown does not copy that behavior wholesale, but it reinforces the value of preserving the scene and showing only information needed at the moment. The HUD now limits itself to the main objective and one side-story thread, directing the rest to the Field Journal.
- Larian's product manager describes how the [Baldur's Gate 3 controller interface groups essential RPG tools in a radial menu](https://blog.playstation.com/?p=383943&sf268739969=1). Ashen Crown remains keyboard/mouse-first and keeps its named journal tabs; the transferable lesson is grouping related tools and letting optional material sit one level deeper instead of placing every item on the play screen.
- Godot's current [size and anchor guidance](https://docs.godotengine.org/en/stable/tutorials/ui/size_and_anchors.html) and [container guidance](https://docs.godotengine.org/en/stable/tutorials/ui/gui_containers.html) explain responsive edge placement and container-driven layouts. This pass uses viewport-aware panel dimensions and scrollable content areas for dense screens.

## Implemented in this pass

- The gameplay HUD now keeps left and right top plates separated on a 640×360 view. Their widths shrink with the viewport, and compact text sizes reduce pressure on small displays.
- The objective panel shows the main objective, one side-story progress line, and a count of other active stories in the Journal. It no longer prints every running side quest into the play view.
- Supplies and equipment summaries use shorter lines to reduce the persistent stack height.
- The Journal/Compendium now fits inside the viewport at small sizes, reduces margins and tab height, and gives the page text its own scrollable area.
- Pause actions and Calibration controls scroll within fixed panels, keeping the heading and return action available even when the viewport is short.
- The pause-menu text-scale control now actually scales explicit font overrides by 18%, then returns to the saved baseline. It changes no game timing or world content.
- The Help lesson now describes fauna protection accurately: the current 52-record catalog has no quest-protected animal flags. Future story content can mark protected animals deliberately.
- All new frames, colors, title lettering, and marks remain based on Ashen Crown's broken-crown / ink / brass vocabulary. No reference game's artwork, icons, typography, or layout has been copied.

## Layout verification

A temporary headless geometry harness instantiated the game and checked the main panel bounds, right-side location plate, HUD overlap, pause action scroll area, and calibration scroll area at both 1280×720 and 640×360. All inspected panels were inside the viewport; no horizontal overlap occurred between the HUD and location plate. The harness is kept in the project's excluded `work/` folder. The checks do not replace an in-game visual/readability review on the laptop.
