---
name: cinetic
description: Directing a film, video or moving type made as a file, such as a launch or feature film, explainer, title or kinetic type. Covers the idea, words that act, joins, reading time, phone-size type and review. Use when planning, storyboarding, making or reviewing one. Motion on a page is `motion`'s.
user-invocable: false
---

<!-- adapted from `Leonxlnx/cinetic` (main, sha 07e41b240ad41e3831732b2257e491882b6c4ef3, v3.1.0) → `skills/cinetic-studio/`, MIT © 2026 Leonxlnx
     (`LICENSE` in this directory, verbatim). Sources: `SKILL.md`, `references/motion-design.md`, `references/directing.md`.
     TEAM-ADAPTED, not verbatim. The choices rest on one brief made into two films, with and without upstream's guides. Eight AI readers
     who weren't told which was which read silent still frames at phone width, two of them both films; nobody judged movement or sound.
     - Carried: the idea as a visible change, words inside the action, what survives a cut, two clocks, cutting the repeat, the caption
       test, the weak passage. Several features is carried too, untested: the films had one feature.
     - Added from that comparison: consequences acted out, limits on how late the product is named, the answer shown where the question
       was. The phone-width floors are the team's starting values, set above the sizes those readers couldn't read. So are the reading
       times, near upstream's 0.9 to 1.6 s for a short phrase.
     - Settled against upstream: the product's own type over one centred regular sans; a hard cut kept for a turn in the story; sound made
       for the film before a licensed track; no default frame rate.
     - Left out: every script (the film made with upstream's guides ran none, since the trial allowed no extra tools; the pace checker
       missed two of the spots readers minded most), the study page, `launch.md` (physical and photographic ads), `type-and-vfx.md`, `effects.md`, `graphic-tools.md`, `tools.md`, and the
       repo's older Remotion skill `cinetic`.
     re-sync: read the diff of the three source files from this sha; fold a change only where it betters a rule here. -->

# Cinetic

How to direct a short film, or a piece of moving type, so a stranger who sees it once, muted, knows what happened and wants to see it again. It works with any renderer. Building, scoring, rendering and delivering a film in code is the `motion-designer` seat's (`agents/motion-designer.md`).

Work through the sections in order for a film about a product. A title card or a piece of lettering has no product to explain. Its idea is one thing its subject does, seen happening. Write the table in *Plan the story*, skip the rest of that section, and go on from *Put the words inside the action*.

**What wins.** The brief first, then the product's own identity (its typeface, colors, marks and any film style it has), then the values here.

**What is on screen is true.** Names, figures, screens and claims come from the product or the brief. A missing fact is a gap to report, and an example made up for the film is reported as one. Sound is made for the film, or carries a license that covers this use and is saved with the source. Paid sound, footage or models are the requester's decision.

## Find the idea

Finish this in plain words, from what the product's own sources say: "I used to have to …, now I can …". The idea is the **change** between the halves, given a form you can watch. For a tool that fills a missing shift, that is a hole in a week closing.

Then swap in an unrelated product. If the film still works, the form is decoration: look for one only this subject could have.

Done when one sentence retells the film, and it describes something that happens on screen.

## Plan the story

- **The first two seconds are a small story.** Something happens to something, and the viewer can ask what comes next. A logo, a mood or a row of nice pictures could open any film.
- **Act out what goes wrong.** Show the consequence the viewer would dread, happening to someone, at a size and length they can take in. That is what makes them want the answer.
- **Name the product early:** within the first third, and by about 10 seconds in a longer film. What it does is clear in the next shot. Trim the setup to get there, because until then the viewer is guessing what they're watching.
- **Give the decisive action the whole frame.** When the product chooses, sorts or refuses something, show what it went on. An unexplained choice looks like luck.
- **Put the answer where the question was.** The result lands large, in the same spot and form as the thing that was missing.
- **Come back to the opening.** The first picture or sentence returns with the answer in it, and that is the proof.

**Several features.** Find the one reason to care about all of them, then carry one real piece of content through each: the word that was searched for becomes the clip, the clip becomes the caption. Features that won't chain share one fixed thing instead, such as a place on screen or a repeated question. A feature that fits neither is better as a separate film. If the brief needs it in, give it one short shot under the shared thing and say so in your report. Hold longest on the feature that best shows the reason to care.

**A tutorial** keeps every step the viewer has to repeat, in order, and each instruction stays until its step is done. The timings in this skill bend to that.

Write the storyboard as a table with these columns: time · what is on screen · the exact words · what the viewer learns here for the first time · what survives into the next shot. Done when every shot but the last has its *learns* and *survives* cells filled.

## Put the words inside the action

**The caption test:** hide the words and watch the action. If the same line could be laid over any other shot, it is a caption, and it needs a part in the action or it goes. A picture that explains itself keeps its silence.

Parts a line can play:

| The line | When it fits |
|---|---|
| **Changes one word in place.** The rest of the sentence holds perfectly still. | A question becomes its answer, a before becomes an after |
| **Opens a gap.** A word leaves and the hole becomes the space where the picture happens. | Something is missing, chosen or filled in |
| **Takes a second job.** What was just read becomes a heading, a button, a row or a file name. | Moving from the idea into the product |
| **Breaks out.** One letter, dot or stroke grows into the next picture. | A change of scale or place |
| **Follows the subject.** The words arrive along the path or edge the subject moves on. | A route, a queue, a timeline |

- Lay out the finished line first, with its final spacing and baseline, then animate toward it. Letters stop moving once the change lands.
- One phrase has the viewer's eye at a time, and the strongest word gets the one expressive move. The same trick on every word flattens all of them.
- The words add what the picture can't say as quickly. Read the script aloud and cut every word the picture already finishes.

## Decide what survives each cut

Before drawing a join, name the one thing the eye keeps: a word, an outline, a position, a direction of travel, a color. Hold it exactly, with the same place, size and speed on both sides, and let everything else change.

- **Carry it across** by default: the shape or word goes on living in the next shot, for a reason the viewer can see.
- **Cut hard** at a turn in the story, where the ground or the place changes completely and the surviving line stays where it was, to the pixel. Its force comes from being rare.
- Read the three frames on either side of every join. The survivor doesn't jump, nothing crosses the words being read, and no frame is empty or blends two shots across a hard cut.

## Run two clocks

Reading and movement run at different speeds. **The reading clock** starts at the first frame where the whole line can be read and stops at the first frame where it starts to leave. Starting values, for a line that arrives whole in front of someone who has never seen it:

- about 1 second for up to four words, even for two;
- about a quarter of a second more for each word after that;
- about half a second more for each name, number or term they have to remember;
- nothing for words they have already read, so a sentence that changed one word is timed on that word.

A line that arrives word by word, slowly enough to read along (about four words a second), needs only about 1 second more after its last word, plus the time for names, numbers and terms.

**The movement clock** runs as fast as the action wants, around the line and never through it. Once the reading time is up, the line leaves, or the picture beside it shows something new. A finished line over a still picture drags. The closing line, and an opening line that returns, hold for at least a second even when every word is known. A shot without words ends where *Cut the repeat* says.

Log both frames for every line and compare the difference with its reading time. Done when every line has its time and none sits over a still picture past it.

## Cut the repeat

Stop each action at the **first frame that proves it**. Then ask what the next two seconds teach. Time to read, compare or look forward to something is worth keeping. Another angle, another example or the same event told by someone else is a repeat, even when it is well drawn.

A second showing earns its place with a different consequence: the rule that moved the drawing now moves the words.

## Size it for a phone

Judge the film at **390 px wide**, a phone held upright. When the brief names one other place it plays, such as a wall screen, judge it as small as it looks from where people stand there. Starting floors:

| | At 390 px wide | On a 1920-wide frame | On a 1080-wide frame |
|---|---|---|---|
| Any words the viewer has to read | 15 px | 74 px | 42 px |
| The line that carries the shot | 24 px or more | 120 px or more | 68 px or more |
| A stroke that carries meaning | 1 px | 5 px | 3 px |

- At the larger size a row holds about five words. A longer line takes two rows, or loses words.
- Thin weights and low contrast need more.
- A product screen is cropped closer until the part that matters clears the floor, with just enough around it to show where you are. The rest is texture.
- Several small copies of a screen side by side can't be read. Show the change once, large, and let the copies be texture behind it.

## Review the weak passage

Render frames at the width you judge at, four for each second, in order and without sound. Give them to a reader who hasn't seen the plan, and ask:

1. What is this, and what does it do? At which second did you know?
2. Where did it drag, or tell you something you already knew?
3. What couldn't you read?
4. What was the best moment, and the weakest?

With nobody else to ask, answer them from the frames alone, before looking at the storyboard again.

Rework the weakest passage against the best one, by its largest cause:

| It feels | Try first |
|---|---|
| Slow | Start the next action under the line still being read. Take out the reset between shots. |
| Frantic | Hold one answer still through several movements. Remove a word or an effect before adding time. |
| Like slides | Find what survives each cut. Join two lines with a verb and show the verb. |
| All words | Remove a line and act out what it said. |
| All screens | Take the result out of the interface for one shot, still meaning the same thing. |
| Like any product | Go back to *Find the idea*. |
| Like it started again | Cut the repeat, or carry something over the join. |

Then ask the four questions again on the new frames. Done when a reader names the product (or the piece's subject) and what it does without help, and no passage is named as dragging or unreadable that you haven't fixed or reported.

Still frames show clarity, reading time and size. They don't show how the movement feels or how the sound lands, so say in your report whether anyone has watched and heard the film play.
