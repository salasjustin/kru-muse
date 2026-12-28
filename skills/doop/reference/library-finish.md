# Library finish

For a design run whose brief carries the library finish line (`${CLAUDE_PLUGIN_ROOT}/skills/designer/SKILL.md` step 1). The layouts are explored as in any screen run. Then the picked layout's standard pieces are placed as **parts** (components of the repo's published library, in `<doop-use>` tags), so the finished frames follow the library when it changes.

**The pick decides the screen; a part fills a place the pick already has.** Where the two pull apart, the layout stays and the part gives way.

`${CLAUDE_PLUGIN_ROOT}` in this file is the plugin's install dir: the directory three levels above this file, when you `Read` it. *Seeing a frame* is a section of `${CLAUDE_PLUGIN_ROOT}/skills/doop/SKILL.md`. The `server/…` and `shared/…` cites are doop `659645a`.

## Explore
Step 1 of the designer skill stands as written, and step 2 as far as the playbook's pick of a layout (its step 5): the why list, the 2 or 3 layouts, and the rule that neither the build nor the design tool decides. Place no part on a layout, and pick nothing because a part exists for it. Leave `list_components` until *Finish*.

## The pick
The PM or the product's owner picks, and the pick reaches you in the brief or in their comment on the canvas, so on a canvas that already has layouts, read the comments (`get_comments`) before you choose a case. A pick in such a comment counts below as the brief naming that layout, except when the brief asks for a redesign or the screen was redesigned after that comment, and the brief wins where the two differ. When another layout replaces a screen's current one, the current frames stay as drawn, parts included, so the PM can compare or go back to them: what a comment on them asks for goes on what replaces them. They move to the `Notes · old designs` page (`${CLAUDE_PLUGIN_ROOT}/references/designer-handoff.md` → *What a canvas holds*) before that layout is finished. Each screen in the brief takes the first case that fits it:

- **The brief asks to choose:** this screen stops once its layouts are drawn and compared, whatever is already on the canvas. The other widths and states wait for the pick. Leave the layouts all on the `Directions` page, and put the design notes so far, the why list first, and the data range on a notes page, since the next run starts from the canvas. Skip the designer skill's steps 3 to 5 for this screen. A look-back that runs for another screen counts all of these layouts as not picked, the recommended one too: their missing states, data shapes and part map rows are no finding. With no other screen to finish, the run ends here and the list below is the final message. Otherwise the list follows the finished screens' package:
  - the canvas link that opens on the `Directions` page, and a frame link per layout;
  - for each layout, what it puts first, how it fits the way the person works, and what it gives up;
  - the one you recommend, with its reason from the why list;
  - any open question the pick turns on;
  - one line saying these are layouts to choose from, with no parts on them, and, when the run ends here, that no look-back has run;
  - when the repo names no library, or this canvas doesn't share it (in `get_canvas`, read once the layouts are drawn, the library's canvas id is in neither `workspaceLibraries` nor a component's `library.canvas_id`), one line saying so and what to fix, since the next run could place no part;
  - the lines the doop skill's *Designing on a canvas* asks the final message for, such as a personal canvas, and the `comments` list when the brief is a revision;
  - how to go on: the library finish line in the next brief, with this canvas and the layout picked.
- **The brief gives the layout, or keeps the one there is:** it names or describes the layout, or it asks for work on a screen that already exists (in the repo, or drawn on neither the `Directions` page nor a notes page) and not for a redesign. Draw no other layouts, on a new screen too, and go to *Finish*.
- **Neither:** a new screen or a redesign, with no layout given. No part goes on. Finish the layout you recommend as an ordinary screen run does, every piece drawn, and say in the final message that the library parts wait for the pick, with the *how to go on* line from the list above.

**The run after the pick.** Its brief carries the library finish line, the canvas link and the layout picked (a frame link, its name, or the comment that picks it), with any change asked for, such as "B, with A's filters". Read the canvas and its notes page, and extend the why list only where the brief adds to it. Move every frame of the picked layout off the `Directions` page (`update_frame` with `pageId`), draw the changes asked for on it, and go to *Finish*. The other layouts stay on `Directions`: a pick is not the PM's approval of the design.

## Finish
1. **Have the pick drawn first.** A layout picked while still gray first goes through steps 6 to 12 of `${CLAUDE_PLUGIN_ROOT}/references/design-playbook.md`. Its main frame, at the width the layouts were drawn at, then stands complete, on the real data, with no part on it. When the brief gives a layout nobody has drawn, draw it now, in gray first, through the same steps. On a screen that keeps its layout and parts from an earlier run, those parts stay on: draw by hand only what this round adds or changes, and run steps 2 to 7 for that and for each piece still drawn by hand, since the library may now have what it lacked. Save the main frame's HTML and screenshot as files outside the canvas (*Seeing a frame*), and those of the screen's other widths and states already drawn: each finished frame is held against its own saved copy plus the changes this round asks for, or against the main frame's where it has none.
2. **Find the library** as `${CLAUDE_PLUGIN_ROOT}/skills/doop/reference/component-library.md` says, and call `list_components` on the run's canvas. The parts you may place are the ones under `workspace_libraries` with the library's `canvas_id`, and the ones under `components` whose `library.canvas_id` is that id. When the repo names no library, or its parts are in neither list, say so in one line in the final message and finish as an ordinary screen run, with nothing placed. A part under `workspace_libraries` shows only its props and slots. Before you settle an element on one, read its markup and CSS with `get_component` on this canvas, by the `id` listed. Where doop answers `no component`, bring the part over first with `import_component` (`canvas_id`: this canvas, `source_canvas_id`: the library's), which places nothing.
3. **Pull waiting updates** (*Waiting updates*).
4. **Settle each element of the pick once,** and write the answer into the part map as you go:
   - **Standard piece:** the library publishes a part for this job (a button, a field, a table, the sidebar), and it serves the person as well as the drawing does. Place it.
   - **Custom piece:** the part would make this screen worse for the person using it. Keep the drawing (*Custom pieces*).
   - **Out of date:** what the part shows on this screen disagrees with the repo's current design system even after the pull. A state or variant it lacks that this screen doesn't show is a gap for step 5, not this. The repo wins: draw the element as the repo has it, with the reason "library out of date" and a drift note (`component-library.md` → *Mapping to the library*).
   - **No part for it:** the arrangement of the screen, a heading, a one-off graphic. It stays drawn. A piece other screens will want too goes to the library's owner as a new part.
5. **Place the parts.** Swap the drawn element for the tag where it stands, with `edit_frame_html`: `<doop-use component="Name" prop="value"><template slot="name">…</template></doop-use>`. Give the tag the drawn element's `data-doop-id` as its `id`, so comments and links to it stay attached, and copy over any prototype attributes it carries (`data-doop-on`, `data-doop-action` and the rest). `insert_instance` adds one beside or inside an element and removes nothing. The frame's real copy and data go in through props and slots. The frame's own markup around the tag keeps the pick's position, width, order and grouping. The part brings its own color, radius, padding and type size, and those small differences from the drawing are the system's to settle.
   - The frame may set the width of the part's outermost element, so the part fills its place: a `width` in the tag's `style`, and nothing else there.
   - Something the part lacks that costs the person nothing on this screen doesn't make a custom piece. Place the part and list the gap for the library's owner. What no frame shows, such as a button's accessible name, goes in the build spec as in any run.
   - A name of the canvas's own wins over the library's (`server/components.ts:53`), and a name two libraries publish is refused with a note. For either, call `import_component` with the library's id as `source_canvas_id`, then use the name it returns.
   - Fix what a `COMPONENT:` note on a write names, such as an unknown prop. Leave the `COMPONENT SYSTEM:` and `REUSE:` notes, which ask for new components.
6. **Draw the other frames the same way:** the other width and each state. An element keeps its answer from step 4 on every frame, but a part that serves at 1440 and fails the person at 375 is a custom piece at 375, with that reason.
7. **Hold each finished frame against the pick** (*Seeing a frame*). What leads, the order, the grouping, the content and how much fits on the screen are as picked. Anything a part moved goes back, and when the part can't hold the pick, it becomes a custom piece. The look-back still fixes what fails its own rules, in the picked layout too, and the final message names each thing it changed against the pick.

The run makes no component on its canvas, publishes nothing and leaves the library canvas alone. Apart from the width and the prototype attributes step 5 allows, a part is changed through its props and slots only. Any other override (a `class` or other `style` on the tag makes one), a detached copy, a frame rule that restyles its inside, or its markup pasted in would hide what the library is missing. An element that needs one is a custom piece.

## Custom pieces
The test is the person, on this screen: with the part in place, do they lose something the why list asks for? A fact is hidden or cut, the order changes, a step is added, a target shrinks, the repeated task gets slower, the text gets harder to read. "It looks different from what I drew" is not a loss, and neither is the work of placing it.

The part map lists each one with:
- the element, its frames and the why-list line it serves;
- the candidate part, and what the person would lose with it;
- what the part is missing: the prop, slot or variant, by name, with the values it needs.

The final message collects them, with the new parts from step 4 and the gaps from step 5, under the heading **For the library's owner**. Each entry stands alone, ready to send: the part, what to add, what it does for the person, and the frame link that shows it. With none, leave the heading out.

## Waiting updates
A part this canvas already uses carries `library_update_available` in `list_components` when the library has published a newer one. `sync_component` pulls it into every frame on the canvas that uses the part, and signed-off frames keep their sign-off (`server/componentTools.ts:727`), so nothing there shows that an approved design changed.

Take the first that fits:
- **A screen on the canvas has shipped** (a frame whose `statusCategory` is `done`, the brief says so, or the repo already has the screen as its frame draws it, since many shipped frames still read `draft`): pull nothing. That canvas is the record of what shipped.
- **A frame that was signed off when this run started (this run's own screens included), or another screen's finished frame, uses a waiting part:** `get_component` → `usage_by_frame` lists the frames and marks a signed-off one `approved`. `inside` names only the parts built directly from it (`server/componentPlacements.ts:37`), so check those the same way, up to the top. Leave that part, and every waiting part built from it, since a pull also updates what the pulled part is built from (`shared/libraryCommands.ts:446-463`). Pull the rest by name, and ask about the held-back parts in the open questions. A brief that says to pull settles it.
- **Otherwise:** pull before you place anything, with `sync_component` and no `component` for all that wait.

A part whose update stays out, a refused pull included, is judged as it is on this canvas. Where step 4 then finds it out of date, draw the element as the repo has it, with the reason "update held back on this canvas" and no drift note. The final message names the part and why its update stayed out.

## The look-back
`${CLAUDE_PLUGIN_ROOT}/skills/reflect-design/SKILL.md` makes two more checks, on the screens finished from the library: the ones *The pick* sends to *Finish* when this run's brief carries the library finish line, or, with no brief at hand, the ones the part map's `Library finish:` line names. On any other screen, and in a run whose brief lacks the line, it makes neither, since those frames are drawn by hand on purpose. Work with `list_components` and this file open.
- **A standard piece drawn by hand** though the library publishes a part for it, with no reason in the part map, is a finding: place the part, or write the reason. A custom piece with its reason in the part map is no finding, here or as a part drawn new.
- **A layout bent to fit a part** is a finding: what leads, the order, the grouping, the content or how much fits differs from the pick for the part's sake, or, with the pick not at hand, from what the why list asks. Put the pick's layout back, and where the part can't hold that layout, draw the piece instead.

## The package
The designer skill's steps 3 to 5 stand, with these changes:
- The part map has the line `Library finish: <the library canvas's name>, on <the screens finished this way>` right under the design notes, once a part is placed or kept out with a reason. A look-back with no brief at hand reads from it which screens to check against the library.
- Each placed part is listed with its library component, its ledger row and the props and slots it takes.
- The final message adds *For the library's owner*, the drift notes, each update pulled and the frames it changed, and any update left out and why.
