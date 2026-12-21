<!-- Local addition, not part of the vendored upstream: a re-sync of this skill keeps this file and the one line in SKILL.md that links it.
     Technique adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/three.md`, `references/perf.md`, `references/effects-creative.md`, `references/effects-usage.md`, `references/effects-objects.md`, MIT © 2026 Leonxlnx. Its kit budgets are carried as starting defaults with their reasons, not as rules. -->

# Putting a 3D scene into a page

The rest of this skill covers the renderer. This file covers the page around it: whether a scene belongs there at all, and how it loads, runs and stops so it costs next to nothing while nobody is looking at it. Core three.js and the framework wrapper (R3F, Threlte) come from Context7; `SOURCES.md` says which.

## Whether it belongs

- **Never as decoration**: a floating blob, a particle field, a spinning logo. A canvas costs battery and memory on every page view; spend that only where turning the thing shows something a photo can't.
- **Never for text.** Headings, labels and captions are HTML laid over the canvas. Text in a canvas can't be selected, searched, translated or read aloud.
- **The real object or nothing.** A render of a shape the product doesn't come in is a false claim. Handmade and natural goods (ceramics, food, textiles, plants) keep photographs: next to a material the eye knows, a render reads as computer graphics.
- **A product on a bare white ground gets a floor, a contact shadow and one light.** Without them it floats and reads as a demo, not a photograph.
- **Few live canvases per page**: one for each scene that actually moves, and a still scene holds none (below). Browsers cap live WebGL contexts per page and drop the oldest past the cap, and a laptop's integrated GPU shares its memory with everything else on screen.

## Lifecycle

- **Mount late.** Create the canvas, and import the 3D library, only as its section nears the screen (an `IntersectionObserver` with a root margin). The library alone is hundreds of kilobytes of script that a visitor who never scrolls there shouldn't pay for.
- **A poster sits under the canvas from first paint**, at the canvas's size. It stays when WebGPU and WebGL are both unavailable, when the context is lost, and under `prefers-reduced-motion` (then load the scene only when the visitor asks for it, from a *View in 3D* button, and play no turn or drift). The section never shows an empty box.
- **Draw frames only while the canvas is on screen and the tab is visible.** Pass `null` to `renderer.setAnimationLoop()` when the canvas leaves the viewport, and restart it on return. `requestAnimationFrame` already stops in a hidden tab, but it keeps firing for a canvas scrolled out of view, and that unseen loop still burns the battery.
- **A scene that doesn't move draws once.** Render one frame, copy it to an `<img>` with `canvas.toBlob()` in the same task as the render (a WebGL buffer is cleared once composited), then dispose the renderer and lose its context. A still scene holding a live context is the cost with none of the use.
- **Cap the pixel ratio**: `renderer.setPixelRatio(Math.min(devicePixelRatio, cap))`, with the cap at 2 at most and lower (around 1.5) for a large or full-bleed canvas. Noise, particles and ray-marched passes can run at half resolution. Shading cost grows with the square of the ratio, so a 3x screen shades nine times the pixels of 1x for detail few can see.
- **Dispose on unmount**: geometries, materials, textures, then `renderer.dispose()`. On a WebGL context (`WebGLRenderer`, or the WebGL fallback on a canvas you passed in) also lose the context: `renderer.forceContextLoss()`, or `WEBGL_lose_context`'s `loseContext()`. `dispose()` frees resources and leaves the context alive, and a context left behind counts against the page's cap.

## Budget

Measure the frame time on a mid laptop with integrated graphics, not on the dev machine. As a starting default to check against that measurement: a few dozen draw calls and about 100k triangles per frame, with no shadow maps or post passes unless the scene is the point of the page. When frames run long, lower the pixel ratio before cutting the model.

## Accessibility

- **Name it.** The canvas gets `role="img"` and an `aria-label` that says what it shows. Without one, a screen reader meets an unnamed box. Controls that turn or change the scene are HTML buttons, not hit-tests on the canvas.
- **Reduced motion shows the still.** No autoplay turn or drift; the poster, or one rendered frame, stands in.
