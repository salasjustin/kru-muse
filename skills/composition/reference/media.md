<!-- the *looping clip* entry is technique adapted from `vercel-labs/web-interface-guidelines` (main, sha 434b7f91364665f2f733b310ec54809bf8f37937) → `README.md`, MIT © 2025 Vercel Labs. *A picture shows what its section claims*, *A product mock shows this product, readably*, *A crop is set for its subject*, every entry from *Each picture is shown once* to the end, and the calm-area and local-gradient steps in *Text over a photo* are technique adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → `references/photos.md`, `sections.md`, `craft.md`, `cards.md`, `mockups.md`, `compose.md`, `scene.md`, `effects-usage.md`, `effects-creative.md`, `diagrams.md`, `gate.md` and `CHANGELOG.md`, MIT © 2026 Leonxlnx. Its kit values and gate thresholds are left out. -->
# Media

## An image the design depends on is real before the design is judged

**Default it corrects:** a grey box or a stock stand-in drawn with the plan to swap in a phone photo later — the design is judged on the stand-in, and the swap never looks like it.
**Rule:** an image slot is filled with the real asset or one made for it, and its path lands in the build spec. On any screen, settle who makes its pictures, symbols and diagrams before you draw one: `../../landing-page/reference/drawing-the-deck.md` → *Who makes the graphics*. Until the art arrives, the slot holds a sketch or is drawn empty, and is named in the return.

## A picture shows what its section claims

**Default it corrects:** a picture picked for a word in the heading rather than for what the heading says (latte art for "roasted on Tuesdays", another maker's model on a product page, a stock face captioned as the team), so it could sit on any page and argues nothing, or makes a false claim.
**Rule:** the first thing seen in a picture proves what its heading says (`../../landing-page/SKILL.md` step 4, *The picture proves what its heading says*); when it doesn't, change the picture, never the heading. Never another business's product, room or work, unless this product works inside it or connects it, and never stock faces standing for the team or the customers; hands at work or the place itself can stand in until the real portraits arrive. With nothing real that proves the claim, use a diagram where the claim is how something works, or let the section stand on type; a symbol comes last (below).
**Check:** swap the picture for another of its kind in your head; if the text needn't change, the picture proves nothing.

## The kind of product sets the kind of picture

**Default it corrects:** software dressed up as things: a key for "it's yours", an envelope for a payment, a bound ledger for its records, a wooden tray of papers for its features. The page looks like a stationer's, and nobody has seen the product.
**Rule:** show what the visitor gets, in the form they'll meet it.

| what the visitor gets | its pictures are made of |
|---|---|
| software: an app, a site people work in, a tool for developers | its own interface at work, and the system behind it (next entry). With no screen of its own, the command or the call, and what comes back |
| goods, food, a device | the thing itself, photographed whole, close and in use |
| a place or an event | the place itself, whole and in use, and what people come there to see |
| somebody's work or care | the people at it, their tools and their room, and what they finish |
| something to read, watch or learn | a page, a frame or a lesson of it, large enough to follow |
| something with nothing to see: insurance, a pension | a photograph of the people or the home it is for, else one symbol |

**Two kinds at once** (a lock with an app, dinner ordered on a phone, a service that posts real letters): each picture takes the kind its own claim is about. So does a picture of something real beside the product: the problem as it looks today, the customer who is quoted, the card that comes in the post.
**Software is drawn clean:** crisp edges, flat fills, thin even lines, the interface's own type, real words and figures. Drawing it adds no paper, leather, wood or metal that its real screen lacks, and no object stands for it or for one of its parts. A real document it reads, or makes to be printed or sent (a scanned receipt, an invoice, a CV), is shown as it is.
**Check:** cover the page's words and shrink all its pictures together until no word in them reads. Someone who hasn't seen the page still names the right kind of product (for software, they name its screens, its code or its system); the pictures that suggest another kind are made again. An about page and a product with nothing to see skip this.

## The system behind a screen

**Default it corrects:** a lone form or table, so that all the product does after the press goes untold; or boxes and arrows with no product in sight.
**Rule:** the screen stands in front, in use, whole and readable. Behind or beside it, joined to it by lines, stands what that use sets off or draws on: the records it writes, the parts it passes through, the sources it reads, the place it runs. Take five at most (on a phone two or three, under the screen), in the order they happen. Each has the product's own name for it and the one line or figure that shows it did its share: a receipt for the same amount, an entry whose two sides match. They are flatter and quieter than the screen, in pale steps of the brand color, and never cross its words. A part that could go with nothing lost goes: this is a picture of one system, not a backdrop.
**Check:** for each part you can say what the product does there, and with the picture made small the screen is still seen first.

## Text over a photo gets its contrast from the image, not the text

**Default it corrects:** hunting for a text colour that reads over every part of a busy photo — white is lost in the highlights, black in the shadows.
**Rule:** first set the words on the picture's calm area (a sky, a wall, a shade) and break the lines so they end before the subject; with no calm area, recrop or move the words beside the picture onto the page ground. Where the words must still cross a busy part, tame the image, in one of four ways: a translucent gradient from the nearest edge, under those words alone and never a veil over the whole picture (dark under light text, light under dark text); lower the image's own contrast and re-balance its brightness; colourise it (lower contrast, desaturate, then a single-colour fill in `multiply`), which also ties it to the palette; or a soft glow `text-shadow` — large blur, no offset — combined with a smaller contrast reduction. The pair is judged in APCA like any other (`color.md`).

## Everything is drawn at its intended size

**Default it corrects:** a 24px icon scaled to 96px for a feature grid (chunky, detail-free); a full-app screenshot shrunk until its text is 4px; a 128px logo shrunk to a favicon that turns to mush.
**Rule:** a small icon filling a large slot sits inside a shape with a background, at close to its drawn size. A screenshot is taken at a narrower viewport, cropped to the part that matters, or redrawn as a simplified sketch with lines for text. A favicon is a redrawn, simplified mark at its target size.

## A product mock shows this product, readably

**Default it corrects:** a mock that could be any app (a generic dashboard or chat standing in for the product), more words than the real screen, or text too small to read at the size it is shown. Then the wrong dress: flat on a marketing page in the page's own colors, so a visitor tries to press it, or in a glow, window dots and chips stuck to its edge, so it reads as a picture of "an app", not this one.
**Rule:** show what this product works on, as its users see it (a diff for a review tool, an invoice for an invoicing app), in one state with real-looking data. Carry fewer words than the real screen: labels, names, numbers, one sentence at most. Every word reads at its drawn size (its size times the scale the mock is shown at) and never falls below the system's smallest UI size; the interface's own face in three or four sizes and two weights, no display face. Show the product whole and large once. A smaller picture shows one part, with enough around it (its title, its neighbours) that a user would know the screen.
**On a marketing page it looks like a picture, never like a part of the page to press.** Four things do that together:
- It sits inside something only a picture has: a plain screen edge. A product that lives on a customer's site is shown on a page of that site, inside the edge.
- It is turned a little and casts a shadow. Turn the one or two that matter most, at one angle, and leave a smaller one straight in its edge. All pictured screens on a page share one light and one shadow.
- Its buttons don't have the color of the page's own buttons. They take a neutral, or the color of the customer's site.
- Nothing in it reacts to a pointer or takes focus: `role="img"` with its `alt` as the label on the outside (`aria-hidden` where the `alt` is empty), `inert` on the inside.

Keep the turn slight enough that the words still read easily; a steep view from above loses them. Nothing floats beside it, glows behind it or holds it: what a chip would say goes on the screen or into the page's text. Three things may share the picture: the system it sets off (*The system behind a screen*), a real thing that comes with it or that it makes, such as a bank's card or a printed CV, and what a person says to the product, because the request is half of what happens. The last floats beside the result as a speech bubble, and has to read as speech: a whole sentence somebody would say, in a bubble with a tail or a corner that points at the speaker, in neither the shape nor the color of the page's buttons. A form the visitor really works is no picture and gets none of this. Values to start from, judged by eye after that:

```css
.stage  { perspective: 1900px; }  /* 1100px on a phone */
.screen { transform: rotateX(6deg) rotateY(-16deg) rotateZ(1.5deg);
          padding: 9px; border-radius: 12px; background: var(--brand-darkest);
          box-shadow: 4px 4px 0 var(--brand-darker-still), 44px 54px 80px -22px rgb(0 0 0 / .3); }
```

**Check:** for the smallest word in each mock, multiply its size by the mock's scale; under the system's smallest UI size is the defect. Then look at the whole page small: a screen you would try to press is a defect too.

## A symbol comes last

**Default it corrects:** an idea ("it's yours", "it grows") handed to an object while the product itself could show it, or a scene with so many parts that it has to be worked out.
**Rule:** first look for where the idea shows in the product or in what it leads to: the visitor's own address in the bar, what a stranger would see of it, this year beside last, a regular's tenth visit. Where nothing there shows it, one symbol may, once on a page: the one familiar thing that already means the idea, from this product's own world. For "your family keeps the house" from a life insurer with no photograph to use, that is a front door, not an umbrella. Two kinds fail. One only draws a word of the heading, such as a clock beside "in an hour": that is filler, so find what the hour means to this visitor or leave it to type. The other also says something against the claim, such as a padlock on files that are yours to take away: before you keep any symbol, name what else it could mean. A symbol is one object: a second thing beside it, an invented figure or a setting makes it a drawn scene, and that stays out. It is drawn in a few plain shapes and in the page's colors, by default the brand color in its shades (`color.md` → *A system is ramps, not colors*), with the line, corners and amount of detail of the page's other pictures. It sits beside its words on a wide page, large enough that the two fill the section, never small in a band of its own, with no label, legend or arrow to explain it, and any words on it real: a scribble standing in for writing looks like a cartoon.
**Check:** with the words covered and the picture small, someone who hasn't seen the page names the idea in a word or two, and moving the picture to another company's page would lose something.

## User-supplied images sit in fixed frames

**Default it corrects:** avatars and thumbnails rendered at their intrinsic aspect ratio, so every row is a different height; an uploaded image whose background matches the page and loses its edge.
**Rule:** a fixed-ratio frame with `object-fit: cover`, centred. An edge that may bleed into the page takes a faint inner shadow or a translucent inner ring — a solid border clashes with the image's own colours.

## A crop is set for its subject

**Default it corrects:** `object-fit: cover` left to crop from the centre, which cuts heads and products off at narrow widths.
**Rule:** name the subject, then set `object-position` so it sits on a third and stays whole at every width; a frame holding an upload whose subject isn't known stays centred (above). Where the narrow crop still loses the subject, serve a phone crop through `<picture>` with its own position.
**Check:** at every artboard width, the subject is whole and no text sits on it.

## Overlapping images keep a gap

**Default it corrects:** stacked avatars or overlapping photos whose edges collide.
**Rule:** give each a ring in the page's background colour, so the layers read without clashing.

## A looping clip is a video, never a GIF

**Default it corrects:** a GIF for a product demo or a looping animation, many times the bytes of the same clip as video, with no way to pause it.
**Rule:** `<video muted loop playsinline>` with a still poster, played from script only under `prefers-reduced-motion: no-preference`. A clip that carries content gets `controls`; any other loop that runs past 5 seconds gets a visible pause button (2.2.2, `accessibility-review` → `reference/motion-and-zoom.md`).

## Each picture is shown once

**Default it corrects:** the hero photo coming back in the close, or one product shot carrying every section; a repeated file reads as a broken build, and one object in every frame flattens the page.
**Rule:** no image file appears twice on a page, in any crop. Show the whole product in the hero and at most two more sections; elsewhere show it in use, a part of it, its output or its setting, so neighbouring pictures differ in view (whole, detail, in use).

## A page's photographs read as one shoot

**Default it corrects:** pictures from several sources side by side, each with its own light, grade, ratio and corner, so the page reads as a collage.
**Rule:** grade the set to one light and check side by side that the whites and darkest tones agree; one that still differs gets the smallest frame, or goes. Give each kind of subject one steady ratio (portrait for people and objects, landscape for rooms and places), let two pictures side by side share one, and give every photograph the same step of the system's radius scale (inside a padded card, the concentric inner radius, `ui-polish`). Equal boxes are for goods the reader compares; elsewhere the sizes vary. Beside a whole view, set one detail seen much closer.

## A caption on a picture is type only

**Default it corrects:** a caption in a filled, bordered or rounded box over a photo, which turns it into a UI chip on top of the picture.
**Rule:** set it as type on the picture's calm area or a local gradient, or beside the picture on the page ground. It states facts (name, place, size, year, price) in one short line, never explaining or apologising for the picture.

## A picture's edge keeps clear ground or is clearly cut

**Default it corrects:** a screenshot or fragment that stops a few pixels short of its card's edge, which reads as a misalignment, not a crop; a fade laid over the very row the card is about.
**Rule:** each edge either keeps at least the card's own padding of ground or runs past the edge by at least as much. A product screen cut by its section's edge reads as a page that failed to load, so it stops clear of that edge, on one of its own (a finished row, its border). Inside its own frame, on a phone too, it may be cropped. A fade goes only on an edge that cuts, and covers only context (later rows, an input, the rest of a list); the thing the card is about sits clear of it.

## A label on an object sits on its part

**Default it corrects:** part names in a column beside the picture, so the reader matches each label to its part by guesswork.
**Rule:** set each callout on the part it names or right beside it; where it can't sit close, join it to a dot on the part with a thin leader line.

## A photograph of the product or place carries no print effect

**Default it corrects:** a halftone, dither, duotone grade or filter laid over the photo that is there to prove the product or the place, hiding the very thing it shows.
**Rule:** show it as photographed. Colourising a picture that serves only as a ground behind text (*Text over a photo*) is the one exception.

## A diagram is for connections

**Default it corrects:** a diagram drawn for a list or a screen, with jargon nodes ("Orchestration layer", "AI engine"): a list that is harder to read.
**Rule:** draw one only when the point is how something works: what connects, how many there are, where they are, or when they come (sources into one place, three copies in three cities, a delivery every second Tuesday). Each node is a few words, named as the product names it. Past about eight spokes or a dozen nodes, it is a list. What the user sees or does is shown as the interface, never as a diagram of a screen; *The system behind a screen* joins the two in one picture.
