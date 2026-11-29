## Carried over from html-artifacts

- **Math is typeset with KaTeX**, never hand-rolled ASCII, `<sup>`/`<sub>` or unicode soup.  `[ui-math-is-typeset-with-katex]`
- **Nothing overflows its container.** Flex and grid children get `min-width: 0` (grid columns
  `minmax(0, 1fr)`), wide tables, `<pre>` and SVGs get `max-width: 100%` or their own
  `overflow-x: auto` scroller, and long unbroken strings get `overflow-wrap: anywhere`. Check at the
  narrowest column, including when a sidebar squeezes it.  `[ui-nothing-overflows-its-container]`
- **Open a page for him only when it's first created.** On later edits, say it's updated and to
  refresh; don't open another tab.  `[ui-open-a-page-for-him-only-when-it-s-first-created]`
- **Throwaway editors end with a copy-as-text export** written as a plain-language instruction
  someone could act on cold, listing only what changed from the defaults (numbers plus a short
  qualitative reading).  `[ui-throwaway-editors-end-with-a-copy-as-text-export]`

## Color

- **When color encodes a continuous quantity (speed, heat, density), map it through a continuous ramp, not a few buckets.** A thing changing speed should shift color smoothly along with it. (Traffic, 2026-11-29: cars colored in six speed steps. Mike: "coloring should be continuous as well.") Buckets are only for categories. The ramp still follows "Palettes": full vividness at the ends, and no confusable neighbors.  `[ui-20261129-quantity-colors-are-continuous]`

## Controls

- **A control's label says what its number means:** the unit, and whether it's absolute or a
  ratio of something ("× screen", "m"). If a newcomer would have to ask "the ratio or the size?",
  rename it. A control with no effect in the current mode says so next to it.  `[ui-a-control-s-label-says-what-its-number-means]`
- **A disabled control looks disabled:** gray, no fill, not-allowed cursor. A control looks like
  what it does. Don't style a full-screen gallery opener as a dropdown. Symmetric controls get
  symmetric styling. A disabled control says why, on or next to it ("$25 short", "Needs a paint
  machine"), not just gray.  `[ui-a-disabled-control-looks-disabled]`
- **An unselected item is the same item, dimmed** (lower brightness and saturation), not repainted
  gray or swapped to a placeholder look. Its colors stay recognizable.  `[ui-an-unselected-item-is-the-same-item-dimmed]`
- **Color follows meaning.** Two versions of the same action (a small and a big loan) share one
  style; the muted or outlined style is only for Cancel. A big option that looks like a cancel
  button reads as one.  `[ui-color-follows-meaning]`
- **Controls that appear never move the layout.** A control that shows up on select or hover (a
  count stepper under a picked card, a toolbar under a row) gets its space reserved, or sits on top
  of the thing it controls (a small pill on the card). Test it: measure the boxes of every item
  before and after toggling, and fail if anything moved. A count stepper is a small −/×N/+ pill,
  not a row of big separate buttons.  `[ui-controls-that-appear-never-move-the-layout]`
- **Cut toggles for things that should always be on**, and modes a gesture already covers
  (long-press or right-click instead of a flag-mode button). Don't gate an action behind a
  selection: give it a sensible default target. Don't gate a requested control behind a condition
  he didn't ask for.  `[ui-cut-toggles-for-things-that-should-always-be-on]`
- **Editing one parameter never silently changes another.** Clamp at the limit instead. A
  same-named parameter means the same thing on every sibling variant, and its name says exactly
  what it changes.  `[ui-editing-one-parameter-never-silently-changes-ano]`
- **Expose the parameter people think in** (size N), not raw internals that can produce broken
  states (cut depth, explode). Debug views and internal stats don't ship. Put them behind a URL
  flag or remove them.  `[ui-expose-the-parameter-people-think-in]`
- **Fewer controls, one smart button.** Fold buttons that serve the same goal into one stateful
  button. A button for state that's already set offers the inverse. Prefer a few direct action
  buttons over a configurable system.  `[ui-fewer-controls-one-smart-button]`
- **Icons** are real SVG icons (Lucide style), never unicode glyphs, which turn into emoji on iOS.
  The same concept uses the same icon everywhere. Undo always comes with redo.  `[ui-icons]`
- **Never auto-advance after a mark, pick or answer.** The control fills in and stays put; the
  user moves on with the arrows themselves. Auto-advance hides the confirmation and takes control
  away (a review page that jumped to the next picture on thumbs-up, 2026-11-19).  `[ui-never-auto-advance-after-a-mark-pick-or-answer]`
- **No arbitrary maximums.** Let numbers go as big as they want, and let degenerate values (0, 1)
  do their natural thing. If a limit is real, show it and say why. Once he says "no max" for one
  kind of input, apply it to every input of that kind.  `[ui-no-arbitrary-maximums]`
- **No info button or tooltip that repeats text already on screen.** An info button is only for
  items whose visible text doesn't explain them. Rules and help text only mention the things in
  play (a win condition for a role that isn't in this game doesn't show).  `[ui-no-info-button-or-tooltip-that-repeats-text-alre]`
- **Repeating an action compounds on the current state.** Never bundle a hidden reset into it.
  Operations preserve unrelated state, like the view mode.  `[ui-repeating-an-action-compounds-on-the-current-sta]`
- **Show only what applies.** Hide a control, menu or panel that is empty, blank, disabled or
  meaningless in the current mode. Graying it out isn't enough. Don't render a view dropdown with
  nothing in it, or stats that read 0.  `[ui-show-only-what-applies]`
- **Sliders go from none or least on the left to most on the right.** 0 means unchanged. They snap
  wherever the result's structure changes (piece count, a face becoming regular, a named shape).
  Find those snap values by measuring, and set snap thresholds in screen pixels. Two sizes that
  can match (a back plane and a screen) snap at 1:1, and the readout names that point.  `[ui-sliders-go-from-none-or-least-on-the-left-to-mos]`
- **Speed controls** are halve and double buttons plus skip-to-end. Live controls update on every
  input event, not on release.  `[ui-speed-controls]`
- **Toggles need visible controls.** No clickable readouts, and no core actions that only live in
  a right-click menu.  `[ui-toggles-need-visible-controls]`
- **Undo covers every state change**, including bulk generators, at the user's unit of progress
  (one cell of path, not one whole drag). Undo and redo replay the animation in reverse rather
  than jumping.  `[ui-undo-covers-every-state-change]`
- **A note or comment box is roomy and never covers what it's about.** Give it a field about three lines tall and its buttons as one row of equal, fixed-width buttons on the right that never wrap (Cancel, Save). In a list it opens in the flow under its picture instead of floating over it, and it takes focus when it opens. Skip hint text that wraps. A cramped popup over the picture, with "Save note" breaking onto two lines, was "pretty ugly" (Mike, 2026-11-21).  `[ui-20261124-a-note-box-is-roomy-and-never-covers-its-subject]`
- **When options carry a choice circle (radio style), the picked one's circle fills in**, on top of any highlight on the card. An outline or a color change alone doesn't read as "chosen". (Review page, 2026-11-19, Mike: "on choice, the selected thing should get its circle filled in".)  `[ui-20261124-a-picked-option-fills-its-circle]`
- **Any sim that advances in frames or steps copies the rock paper scissors automaton's bottom bar.** One centered row above the footer: pause/play, slower, the speed readout (`60/s`), faster, scramble, then about. Lucide-style SVG icons, halve and double with no slider, a blurred dark fill behind each control, every tooltip names its key, Space and R work. The full spec is DESIGN.md's "Bottom control bar". Mike, 2026-11-22: "This should be the gold standard for similar frame-based steppy simulations" (example 2026-11-22-rps-automaton-bottom-bar). Check every step-based sim against it in the parity pass.  `[ui-20261124-step-sims-use-the-bottom-control-bar]`
- **An agent sim opens slow enough to follow one agent with your eyes, but not so slow that it drags.** Traffic set the range: stepping at 8 steps/s was too fast ("also start at 1/s"), and smooth real time at 1× was too slow ("double all of the speeds because 2x should be what 1x is"). Aim for brisk but followable, and keep the readout saying 1× at that default. Field-like sims, where the pattern is the subject (the rock paper scissors automaton at 60/s), can open fast.  `[ui-20261129-sim-default-speed-feels-alive]`

## Copy and explanations

- **About-modal depth matches the idea.** A one-sentence idea gets a few lines and one picture. Cut
  the boring parts and lead with the interesting math.  `[ui-about-modal-depth-matches-the-idea]`
- **Diagrams demonstrate their claim:** they show the real method and real math, never a faked
  stand-in, and build up as the text introduces each part. In a comparison, hold everything else
  constant. An animation shows why, not just that. If it can't, use math.  `[ui-diagrams-demonstrate-their-claim]`
- **Docs:** realistic examples in mainstream languages, every output preceded by the exact code that
  made it, and structure described in general terms rather than file lists that go stale.  `[ui-docs]`
- **Explanations start from what the reader would naively assume**, show where that breaks, then
  show the real method. Never motivate with a question nobody asks. Use the most familiar example
  at the size where the effect is easiest to see. Use a static labeled table for a set the reader
  compares. Readability beats engine fidelity, so relabel freely.  `[ui-explanations-start-from-what-the-reader-would-na]`
- **Ground jargon before using it.** No name or symbol before its plain explanation.  `[ui-ground-jargon-before-using-it]`
- **Hint verbs match the device:** "click" and "hover" with a mouse, "tap" on touch screens,
  chosen at runtime (`matchMedia('(pointer: coarse)')`). Check hints at desktop and at phone size.  `[ui-hint-verbs-match-the-device]`
- **In chat:** answer the question actually asked, on the exact code he gave. Give tabular data as
  a markdown table. Describe concepts in domain terms, not input mechanics ("don't say clicks").
  Show UI options as HTML mocks, not text or ASCII.  `[ui-in-chat]`
- **Name things in the domain's words** (cubers say "algorithms"; it warps, so "Warp to"). Use plain
  words over jargon and the established real-world name for known objects. Keep one naming pattern
  across a family. Destructive actions name their scope ("Kick from table"). The same action gets
  the same label everywhere. When a term is renamed, rename it everywhere.  `[ui-name-things-in-the-domain-s-words]`
- **Plain voice** (see CLAUDE.md). First person on his projects, never "Mike's". The bot is "the
  AI". Title case for titles and headers. Don't reference his other projects or internal lineage
  that visitors don't know about. Drop self-attribution on pages that are already about him.  `[ui-plain-voice]`
- **UI text is conventional, not chatty.** Labels, buttons, placeholders and prompts use the
  stock wording apps and games use ("Enter your name", "Main Menu", "Play Again"), short and
  neutral. See `WRITING.md`, "Copy". Flag any control text that reads like conversation.  `[ui-ui-text-is-conventional-not-chatty]`

## Direct manipulation

- **3D objects you hold** (puzzles, models) use arcball/trackball rotation with no poles. Orbit with
  an up axis is only for scenes with a ground. View operations (camera, zoom, pan) never change
  state. Test them in scrambled states.  `[ui-3d-objects-you-hold]`
- **A carried item never hides where it will land.** It targets the nearest valid spot, and drop
  positions come from the same geometry that draws the row.  `[ui-a-carried-item-never-hides-where-it-will-land]`
- **Before a click, show what it will do:** a hover affordance (cursor plus highlight), and
  highlights only on actionable targets, with a not-allowed cursor elsewhere. Every interactive
  thing looks interactive at rest. Mark it by restyling the thing itself, in the project's
  "interactive" color, not by laying a widget over it. Hover and click precedence match what's
  visibly on top.  `[ui-before-a-click-show-what-it-will-do]`
- **Choose things by clicking them in the world**, not in a separate picker. Show choices on the
  object, not behind a toggle.  `[ui-choose-things-by-clicking-them-in-the-world]`
- **Free flight:** Q/E roll with no auto-level, space for up and ctrl for down, speeds in units per
  second, and a hint when you're not flying.  `[ui-free-flight]`
- **Keyboard shortcuts on the hovered thing** keep working without a new pointer move. Every input
  path (tap, key, click without hover) plays the same animations as the mouse.  `[ui-keyboard-shortcuts-on-the-hovered-thing]`
- **Small specific targets win over large ones** where they overlap (a dot over a line). Hit areas
  are separate from game-rule distances, and tap targets are finger-sized (about 42px) on phones.  `[ui-small-specific-targets-win-over-large-ones]`
- **The camera starts somewhere a person could stand.** No eye, lens or sensor inside the ground or
  an object on load or after a mode switch. When a view looks into something solid, fix where
  the camera is, not how the inside looks.  `[ui-the-camera-starts-somewhere-a-person-could-stand]`
- **The thing under the pointer is the thing that moves.** A drag stays bound to the object it
  started on. It never re-picks mid-gesture, jumps to a clone, or snaps to the nearest point.
  Dragged things move continuously along their constraint. A grabbed handle never jumps, including
  on state loaded from a link.  `[ui-the-thing-under-the-pointer-is-the-thing-that-mo]`
- **Toy-like direct control beats simulated physics.** No acceleration limits on drags. Basic game
  actions are instant unless the delay is the mechanic. When a target is blocked, move as far as
  allowed toward the pointer.  `[ui-toy-like-direct-control-beats-simulated-physics]`

## Games

- **A game's round or period ends with a summary that tallies the result line by line** (started with, each thing earned, each cost, what you have now, the result in green or red), shown before the shop or the next decision, like Balatro's post-round summary. The next screen keeps a quiet one-line reminder of it. Mid-round cards show plain counts, not projections. (Clanker Tycoon, 2026-11-17: Mike approved the quarter recap as a ledger, "like a post-round summary in Balatro before the shop".)  `[ui-20261124-a-round-ends-with-a-tallied-summary]`
- **When a game has a physical layout (the table, the board), show a change to it on that layout, not in a notice that describes it.** A tall grid is fine when it is the real thing, and it scales to more than one change at once. (onuw, 2026-11-26: a Revealer's face-up card. Pam picked a notice panel under the timer to keep the screen short; Mike picked the table of every player's card with the revealed one face up: "we need to be able to show 2 and i think this is a nice thing".)  `[ui-20261126-show-shared-state-on-the-thing-itself]`
- **A game card looks like the same card everywhere: every face-up card shows its full face (name, art and team or suit mark) in every view and at every size.** Never hide a part to make a small card fit; shrink the parts instead. A test must fail if any face-up card in any view is missing a part; a test that skips hidden parts lets this back in. A reviewer checks every part on every card, not only the new ones. (onuw, 2026-11-26: the V/W team letter was hidden on event pictures, the day table and spectator cards, and Pam called it consistent. Mike: "Every card should show the team letter. Idk how many times I've told you this".)  `[ui-20261126-every-card-face-shows-all-its-parts-at-every-size]`

## Layout

- **A lone picture is fullscreen**, never a floating panel. The footer always floats and is never
  inside a panel.  `[ui-a-lone-picture-is-fullscreen]`
- **Content gets the space.** On phone game layouts the play area and the main move buttons win.
  Landing pages skip gratuitous stats. A single-screen page doesn't scroll at any size. Avoid
  scrolling wherever it can be avoided: only inner lists scroll, and on desktop use the width
  (columns side by side) rather than a tall stack. Content is fit and centered with generous padding.  `[ui-content-gets-the-space]`
- **Corner-anchored UI shares one inset.** A side drawer shifts the whole layout over instead of
  overlapping it. The main play area stays fixed while side lists scroll. Split views stack
  vertically on portrait phones.  `[ui-corner-anchored-ui-shares-one-inset]`
- **Everything in a row is the same height.** His most repeated layout complaint, and the problem
  is big height differences, not pixels: "things have totally different heights ... when you have
  something in a row, all of the heights should be the same. Otherwise, it looks disgusting"
  (2026-11-21). Earlier: contracts "should all have the same height" and the contracts/Start row was
  "hideous" (2026-11-18 and 19), the review page's buttons moved with caption height (2026-11-19),
  and the Assembler row ("you keep fucking up vertical alignment", 2026-11-21).
  - **Every row:** all items the same height, always. Stretch them to the tallest, or give them one
    fixed height and fit the content inside.
  - **Within a section, a grid.** Items of one kind presented together (the contracts, the shop's
    cards, slots in a tray) share a cell size and line up in rows and columns.
  - **Sections don't need to share a grid with each other** (the contracts and the shop below them
    can differ). A one-off control beside a section (a Start button) may be the exception, but the
    section itself stays a grid.
  - Variable content never moves fixed parts: a caption gets a fixed slot (clamped lines), and each
    card's action sits in the same place in every card, so one long description doesn't push its
    button out of line. A primary action lines up with what it acts on.
  - Check it in the browser: read each row's `getBoundingClientRect()` heights and edges, in every
    frame of a sequence. Same-row heights that differ are a bug.  `[ui-everything-in-a-row-is-the-same-height]`
- **Group controls by role**, and give a new panel a real design pass (hierarchy, small secondary
  controls) before showing it, not a pile of equal buttons. When a new interaction replaces an
  old one, remove the old chrome. Visual weight follows the primary action, and only the one main
  action gets primary styling.  `[ui-group-controls-by-role]`
- **Labels never sit on other marks.** After any change, sweep every label for collisions, not just
  the reported one. Hand-placed fixes are fine. Never shorten Mike's content to make it fit: change
  the layout, or ask. Short-lived effects (a "+points" popup, a burst of confetti) may pass over a
  label for a moment; that's fine, though placing them clear of it is a little better.  `[ui-labels-never-sit-on-other-marks]`
- **No tabs when it fits.** On a wide screen, sections that fit side by side show all at once in
  columns, not behind tabs ("No tabs. All at once in columns.").  `[ui-no-tabs-when-it-fits]`
- **Show the full and overflowing state.** A row, tray or list that grows (items waiting, crew,
  contracts) gets screenshotted at its largest realistic count, not just the tidy example. Decide
  up front what happens when it runs out of room (a fixed number of cells plus "+3", a scroll, or
  smaller cells) and show that picture with the item; he will ask "what will it look like?"  `[ui-show-the-full-and-overflowing-state]`
- **Text never touches its container.** Text inside a band, badge, chip or button keeps visible
  padding from the edges and from any mark beside it (a card's team letter, an icon). Check the
  longest label at the smallest and the desktop size; shrink long labels rather than letting them
  crowd. "need a bit more padding. i should not have to tell you this" (onuw card name band,
  2026-11-21). Where a layout is generated, add a test that measures the gaps.  `[ui-text-never-touches-its-container]`
- **When stepping through pictures, the picture fills the window and its controls stay in the same spot on every picture.** No side panel that shrinks the picture, and give captions a fixed height so buttons under them never jump between pictures. Mike, 2026-11-19, on a review page's enlarged view: the side panel made the image small and the buttons shifted with the description's height.  `[ui-20261124-controls-on-a-picture-sequence-stay-put]`
- **A row of pictures (cards, icons, labels between them) is centered in its column, with the same gap on both sides of every connector label.** Left-aligned short rows leave ragged empty space on the right, and a 4px gap next to a 9px gap reads as sloppy. A row that wraps centers each line too. Measure the gaps in the browser. (onuw night-event mocks, 2026-11-26: rows hugged the left with up to 257px slack, labels like "saw" sat 4px from cards; Mike: "Spacing. Shit should be centered", "Padding issues on the action text between cards".)  `[ui-20261126-picture-rows-are-centered-with-even-gaps]`
- **Every card in one picture is the same size, and they line up on shared lines: card tops, card bottoms, name labels, and the middle of each connector icon.** A highlight (a ring, a glow, a "seen" frame) is drawn inside or around the card's box. It never makes the card bigger or pushes it out of line. This is the picture case of [[ui-everything-in-a-row-is-the-same-height]]. Measure it: read each card's getBoundingClientRect() in every row at every size. Widths and heights that differ, or tops, bottoms and label baselines that differ, are bugs. (onuw Your Night modal at 375: the ringed card was larger than its neighbors, and the tops, labels and verb icons sat on different lines. Mike: "Different card sizes and bad alignment". Pam had approved it after checking each card's content but never measuring the row.)  `[ui-20261126-cards-in-a-picture-are-one-size]`
- **On a phone, a grid of cards keeps a fixed number per row and lets the last row be short. It doesn't shrink the cards to fit more across.** Use 3 per row at phone widths, with a short last row centered. Wider screens can fit more (onuw: 5 + 5 from about 392px). Every word on a card stays at least 7px tall at every width, and badges (an eye, a count) sit inside the card's edge and never spill onto a neighbor. Test all three in the browser at 320, 375, 768 and 1440. (onuw day table with 10 players: 5 + 5 at 42px made "Troublemaker" 3px tall. Mike: "just do rows of 3 and let the last row be short", then approved it: "Looks good". Related: [[ui-20261126-cards-in-a-picture-are-one-size]], [[ui-everything-in-a-row-is-the-same-height]].)  `[ui-20261127-phone-card-grids-keep-cards-readable]`
- **Check every size, and on mobile test Chrome first, Safari second.** Mike browses on his phone in Chrome on iOS, whose tab strip and toolbars leave less height than Safari. Sizes: desktop, phone, wide screens up to 4K, and his iPhone Duo folded, unfolded portrait and unfolded landscape (the Chrome and Safari sizes are in the `ux-review` skill's table). The unfolded Duo is a wide touch screen: nothing may hide behind a width breakpoint or hover, every control must be on screen at Chrome's height, and the page re-lays out when it folds or unfolds without a reload. Mike, 2026-11-29: "we should always be testing Chrome primary and Safari secondary, because I use Chrome." On his Duo in Chrome, 2048 and Tetris lost their AI buttons when unfolded.  `[ui-20261129-check-every-size-chrome-first-on-mobile]`
- **A summary view shows the start and the end, and the step-by-step history stays in the log that already holds it.** Before approving a design that puts every step into each item of an overview (each player tile in a grid), look at the whole screen at desktop size with the busiest real case. If it reads as a wall of cards and sentences, or repeats a log that's already on the same page, keep the overview to before and after. (onuw spectator view: a step list of every swap and copy in each player tile. Mike: "This looks terrible." and "Let's just keep the spectator thing as it is now, only showing the start and now instead of every step. Just gets too cluttered." The night log under it already showed every step.)  `[ui-20261129-summary-views-stay-summaries]`
- **On a wide phone screen (iPhone Duo unfolded), use list-beside-detail only in landscape.** In portrait he wants the normal one-column layout, just wider: "let's not do dual column on unfolded portrait. make it like the current way but wide". In landscape he picked the list beside the selected item (iPad Mail style) over a stretched list or a narrow centered column.  `[ui-20261129-wide-screens-split-only-landscape]`
- **The main view shows the thing itself. Explanatory visualizations (a space-time plot, a chart, a debug view) go in the About, never in the middle of the subject.** A first-time visitor can't read an abstract diagram that the page hasn't explained, and it steals the screen from the real thing. (Traffic, 2026-11-29: a dark space-time plot filled the middle of the ring road. Mike: "wtf is that shit in the middle?") It's the same principle as TASTE.md 1, "The thing is the star".  `[ui-20261129-explanations-stay-out-of-the-main-view]`

## Motion

- **Animate only transform and opacity.** Measure CPU, not fps.  `[ui-animate-only-transform-and-opacity]`
- **Fade, don't pop or cut**, with timing tied to the motion it accompanies. No major cross-fades:
  fade fully out, then in. Things that persist across beats stay on screen instead of fading out
  and back in. Never leave a blank screen between blocks.  `[ui-fade-don-t-pop-or-cut]`
- **Nothing moves without a reason.** No idle motion on things the user manipulates, no
  auto-rotating demo cameras and no pulsing static markers. Camera moves need a reason. In a
  camera move, only the camera moves.  `[ui-nothing-moves-without-a-reason]`
- **Nothing teleports.** Position changes animate. Sizes are computed the same way mid-motion and
  at rest. Decorations move with their object, and moving things draw above still ones.  `[ui-nothing-teleports]`
- **Snappy beats simulated.** Tweak a feel before rebuilding it. Pace by total time and derive the
  rate. Drawing animations run at constant speed. Visual decay runs on wall-clock time. Automatic
  finishes play one move at a time so each one is felt.  `[ui-snappy-beats-simulated]`
- **When a sim's model advances in discrete steps, draw its things moving continuously and realistically:** interpolate positions between steps and ease speed changes, so braking and starting look like real braking and starting, not jumps or jitter. The model can stay discrete; what you see shouldn't be. (Traffic, 2026-11-29, a Nagel–Schreckenberg cell model drawn step by step. Mike: "braking looks very unnatural and jittery. make it more continuous and realistic.") This is about depicting a simulated subject. It doesn't overrule "Snappy beats simulated", which is about UI feedback and controls.  `[ui-20261129-sims-move-continuously]`

## Onboarding

- **Invite the first action right where it happens, once the scene is ready for it.** When the sim is in its calm opening state, show a short call to action in the empty space of the world itself (Traffic: "Tap a car to hit the brakes" in the middle of the ring), and fade it away after the first try. This is not an explanation in the main view: one short verb line, temporary, never a diagram or paragraph (those stay in About, per "explanations stay out of the main view"). Verbs match the device. (Traffic, 2026-11-29. Mike: "when all of the cars are nicely going around the loop at the start, put something on the screen in the middle of the loop saying to click on a car to make it hit the brakes.")  `[ui-20261129-first-use-hint-in-the-world]`

## Pictures of events

- **Every card in a picture of what happened shows whether it was seen, and by whom.** When a picture marks seen and unseen cards, every face-up card carries the mark, not only the obvious ones: a card swapped without looking gets the not-seen mark, a card revealed to everyone gets the eye plus "seen by everyone". Audit card by card, in every event type, before showing it. (onuw night-event mocks, 2026-11-26: the Troublemaker's two cards, the Alpha Wolf's cards and the Revealer's card had no mark; Mike: "Missing a not seen", "Missing sight indicator", "we need an eye and seen by everyone".)  `[ui-20261126-every-card-in-a-picture-shows-if-it-was-seen]`

## Simulation

- **When a hidden state of one agent explains what you see, mark it right on that agent with a small, readable cue.** For example, a "zzz" over a driver who isn't paying attention when they should pull away. Then cause and effect read without the About. (Traffic, 2026-11-29. Mike: "let's have a little indicator, like a little ZZZ sleeping thing or something when they're not paying attention and they are supposed to go.") It goes with "Constraints show up in the world".  `[ui-20261129-show-agent-state-in-the-world]`
- **Random quirks and delays in a sim's agents (dawdling, slow starts, reaction delays) default to mild values.** They should nudge the behavior, not dominate it: severe settings make the agents look broken instead of human. Anything that removes an agent or obstacle clears on a human timescale too. (Traffic, 2026-11-29. Mike: "bring back dawdling and slow start ... but make them less severe. Slow start was like super delayed before"; "The deer takes way too long to go away.")  `[ui-20261129-sim-randomness-is-mild]`
- **Draw a sim's world as the clean geometric shape of the idea: a ring road is a true circle, an open road is a straight line.** Don't use a stretched rounded rectangle fitted to the window, or a stylized loop. The shape should read as the concept at a glance. (Traffic, 2026-11-29. Mike: "Make the ring circular. Make the open road just a straight line.")  `[ui-20261129-sim-shapes-are-clean-geometry]`
- **Start a sim from a clean, neutral state, such as cars evenly spaced and moving at a steady speed, never already in the condition it demonstrates.** The point is watching the effect appear on its own; opening mid-jam gives that away and reads as broken. (Traffic, 2026-11-29: cars started from rest and bunched up. Mike: "Have all cars start not in a jam.")  `[ui-20261129-sims-start-clean]`
- **When agents could follow different strategies, offer them as one named choice (a dropdown or chips), and include a "mixed" option where the population is a blend.** Name each strategy by what the agent does in everyday words ("tailgate", "stay centered between the cars ahead and behind"), with a one-line tooltip. Mixed agents should be told apart in the world (a small mark or tint), so you can see who does what. (Traffic, 2026-11-29. Mike: "a behavior thing where it's like a drop down where we can have everybody be trying to stay between the next car and the previous car... tailgate or some other behaviors... let's also have a mixed option.")  `[ui-20261129-agent-strategies-as-a-dropdown-with-mixed]`
- **A sim shows two or three live stats, small in the top-left corner, that say how well the system is doing right now.** Pick the measures the field really uses (for traffic: average speed, throughput in cars per minute past a point), in plain words with units, updating smoothly. Not a dashboard: a few numbers that let you see your changes make things better or worse. (Traffic, 2026-11-29. Mike: "in the top left, let's have some kind of statistic or a few statistics that measure how well everything is going... Maybe average speed or just like throughput.")  `[ui-20261129-sims-show-live-health-stats]`
- **A sim of a real-world thing uses realistic, to-scale measurements, shown in US units (mph, feet, miles).** Mike is American. Car lengths, gaps, road lengths and speeds are true to life, and every readout and slider uses the units he thinks in. Metric only where the subject is metric by nature. (Traffic, 2026-11-29. Mike: "let's use all realistic measurements to scale and in terms of miles per hour and stuff like that, because I'm American.") It goes with TASTE principle 5, true to the real thing.  `[ui-20261129-sims-use-real-us-units]`

## UX and flow

- **A recap of events is a static list of small pictures, one per event.** Each picture shows only
  what that event touched (who acted, the cards or pieces involved, the change), laid out so the
  whole sequence scans at once. Don't redraw the whole state at every step, and don't hide the
  sequence behind Back/Next. (Mike rejected a step-through table for a game's night recap: "just go
  one by one on each event and visualize what happened... laid out all static.")  `[ui-a-recap-of-events-is-a-static-list-of-small-pict]`
- **Actors never start on top of each other.** Anything placed on spawn (robots, pieces, labels)
  gets its own spot, so names and carried items don't cover a neighbor.  `[ui-actors-never-start-on-top-of-each-other]`
- **Constraints show up in the world** (things stop where the track ends), not as text messages.
  Cause and effect is visible: wire controls to what they control, and show the zone a rule depends
  on. Any state that restricts the user gets a persistent visible explanation.  `[ui-constraints-show-up-in-the-world]`
- **Don't ask for setup that can be inferred** (player count from who joins). Defaults show the
  project at its best on first load. Optional subsystems start off, heavy or experimental views
  default off, and new elements start small.  `[ui-don-t-ask-for-setup-that-can-be-inferred]`
- **Editor basics:** standard verbs (Open, Save, Save As), a beforeunload guard on unsaved work, a
  file picker rather than a typed path, never overwriting shipped assets, lists that refresh after
  writes, and no intermediate dialog when there's only one meaningful choice. "New" opens straight
  into an editable default. Personal authoring tools save to real repo files through a small dev
  server.  `[ui-editor-basics]`
- **Editors make invalid states impossible** rather than warning later. Guardrails warn without
  blocking and offer undo. Warnings sit inline next to the bad value.  `[ui-editors-make-invalid-states-impossible]`
- **Games:** every ending gets an end card (won, lost, stuck) with next actions. Tell a newcomer the
  goal and the first action. The first level is the single simplest action. Tutorials teach one
  idea with the fewest pieces, and each mechanic gets a hands-on step before automated play.
  Puzzles are built around a trick that seems impossible until seen, with no precision or timing
  solutions, no busywork and no hidden extra win conditions. Check win state continuously,
  including the initial state. Scores the player earns exclude AI help. Games get game UI (see
  [[feedback-games-get-game-ui]]).  `[ui-games]`
- **Hints show moves you missed** using plain rules. They point only at things the player can act
  on and don't narrate the obvious.  `[ui-hints-show-moves-you-missed]`
- **Nothing waits without moving.** Anything that takes time shows progress. State changes show up
  immediately, with no stale objects that look usable. When several outcomes happen at once, show
  all of them. Say waiting in words ("thinking", "reading"): no filling meters for waits, no
  animated dots, and nothing shaped like a speech bubble, which reads as talking.  `[ui-nothing-waits-without-moving]`
- **Offer help where and when it's needed.** An option that only matters in one situation (a loan
  when something is unaffordable) shows up next to that thing at that moment ("need some money?"),
  rather than holding a fixed spot on the screen.  `[ui-offer-help-where-and-when-it-s-needed]`
- **One interface per object or action, everywhere in the app.** If players are renamed with a
  pencil button in one place, every rename is that pencil button. A card's details open the same way
  (the same ⓘ button) and a list of cards is the same component wherever it appears. Different
  controls for the same thing on different screens is a must-fix, even when each one works.  `[ui-one-interface-per-object-or-action-everywhere-in]`
- **Popups close on any outside click**, mobile included. Overlays never hide content you can't
  scroll to. When a capability (WebGL, camera) fails, show a plain on-page message with the likely
  fix.  `[ui-popups-close-on-any-outside-click]`
- **Share links** reproduce the exact state in one short parameter. Prefer readable URL params with
  the main choice first.  `[ui-share-links]`
- **Show what's true, not projections that assume how the user works.** A mid-run card says the
  plain counts ("6 of 20 shipped, 2 shifts left"). A pace projection ("about 18 of 20 at this
  rate") assumes the work goes evenly, which it often doesn't, so Mike dropped it in Clanker Tycoon
  (2026-11-17, replacing this line's old advice). A card that closes a period shows the period's
  totals; per-step numbers say so ("this shift"). Copy never points at an action that doesn't
  exist.  `[ui-show-what-s-true-not-projections-that-assume-how]`
- **Simple toys don't get an about modal.** Add one only when there's an idea worth explaining.  `[ui-simple-toys-don-t-get-an-about-modal]`
- **The UI follows the project's flow:** phases rather than toggles, a left tool rail for editors,
  and a guided first state. Whether a game needs a start screen depends on the game: one with
  level select may want it, while something like 2048 just opens on the saved board.  `[ui-the-ui-follows-the-project-s-flow]`
- **Nothing the user types or marks is ever lost, drafts included.** Save every unsent note, pick and half-typed box as they type, restore it on reload, and keep the text, focus and caret when the page re-renders underneath them. A republish of a review page wiped notes Mike hadn't sent yet (2026-11-21: "any comments I write, even drafts, should be persisted as data").  `[ui-20261124-nothing-typed-is-ever-lost]`
- **Where the player commits money, show the exact cost, what's left after, and whether that covers what's still ahead**, right beside the button that spends it. While they're still choosing, show the running total as a ceiling next to their funds, and keep forecasts to what's certain (income, not guesses). (Clanker Tycoon, 2026-11-17: the crew's cost a shift next to the funds plus the exact cost by Start. Mike: "I loved that".) The game-design side is game-design-money-is-a-planning-problem-never-a-surprise.  `[ui-20261124-show-the-cost-where-you-commit]`

## Visual

- **3D quality bar:** smooth analytic surfaces, analytic normals and crisp shader-drawn lines, not
  painted textures. Look up close and from every side. Check for slivers, seams, pop-in and
  textures blurry at real zoom. Render at device pixel ratio.  `[ui-3d-quality-bar]`
- **Asked for a small addition? Add only that.** Layer it onto the existing look. Don't restyle what
  was approved or redesign what works. A cleanup removes only what he named: deleting a nearby
  sentence or control he didn't mention is a regression ("I didn't say get rid of the 10% per
  contract sentence"). Color words in casual requests mean the nearest shade in
  the existing palette.  `[ui-asked-for-a-small-addition-add-only-that]`
- **Cameras: the viewer's eye never moves when the lens or mode changes.** Swapping projection
  (perspective, orthographic, any lens) or morphing between them keeps the eye at the same point
  and the same height: anything above eye height stays above the middle of the screen. Never
  offset, raise or pull back the view to dodge geometry (it reads as third-person, and he had to
  say it twice). Solve clipping some other way, such as treating rays that start inside a solid as
  hitting it. Add an automated test of the invariant across every mode and mid-morph.  `[ui-cameras-the-viewer-s-eye-never-moves-when-the-le]`
- **Contrast:** measure 4.5:1 on every label (3:1 for large text) with `ux-review`'s
  `contrast-check.mjs`, which reads the real pixels behind the text, and audit borders. Dark gray on black is the default
  failure. Judge each color against its neighbors in the palette as well as the background.  `[ui-contrast]`
- **Design before the first demo.** Never show unstyled default buttons. After a layout rebuild,
  critique the screenshot like a designer before reporting.  `[ui-design-before-the-first-demo]`
- **Don't over-theme:** a palette, a typeface and one motif. No flavor-text controls, invented
  "signature" chrome or in-joke messages. Keep themes simple and not on-the-nose. Diegetic HUD
  chrome is fine when it's real and proportionate.  `[ui-don-t-over-theme]`
- **Feature parity: the best of every variant, everywhere.** Whenever there are several versions
  of a thing (sibling projects, variants, modes, or kinds of item on one page), list what each one
  does well and give every one all of it: styling, icons, controls, shortcuts, the dev server. He
  calls this a key principle and has had to repeat it ("I shouldn't really have to tell you this",
  2026-11-21: on the review page a note on a pick counted as an answer, but a note on an approval
  still needed a thumbs up or down). Check it before showing, in both directions: what this variant
  lacks from its siblings, and what the siblings lack from it.  `[ui-feature-parity-the-best-of-every-variant-everywh]`
- **Glow means fading heat over a still-visible structure.** No neon, bloom or glow blobs.
  Pulsing is situational: good for drawing attention to the one thing that matters, or as a slow
  part of the look, and distracting when lots of things pulse. Prefer color pulses on existing
  parts, with no size change.  `[ui-glow-means-fading-heat-over-a-still-visible-stru]`
- **Highlight only what the point is about**, at the granularity of the meaningful unit (names, not
  regions). Recolor tokens rather than drawing boxes around them. Leave the surrounding text plain.  `[ui-highlight-only-what-the-point-is-about]`
- **In a redesign, keep what worked:** list every default and affordance of the old version and
  carry each over, or say which ones are dropped.  `[ui-in-a-redesign-keep-what-worked]`
- **Money is green, losses and costs red** (Mike, 2026-11-18: "Money amounts should generally be
  green ... Or red for losses"). Prices on buttons stay neutral.  `[ui-money-is-green-losses-and-costs-red]`
- **No colored stripe down the left edge** of rows, cards, quotes or callouts, for selection,
  status or emphasis (he asked why it keeps showing up). Mark the selected row by lighting the
  whole row, and show status with a chip or the thing's own color.  `[ui-no-colored-stripe-down-the-left-edge]`
- **One cue per distinction.** Don't stack a second channel that doesn't help, and don't propose a
  cue on a channel that already means something. Color picks one thing out of many or tells many
  apart. An entity's color carries to everything that represents it.  `[ui-one-cue-per-distinction]`
- **Palettes:** check every pair for confusability (white/beige, red/orange). Use real standard
  schemes for named objects (cube colors with their opposite pairs). Color ramps reach full
  vividness at one end, not muted everywhere. When colors could be confused, add per-color
  textures and use them everywhere that color appears.  `[ui-palettes]`
- **Real things look like the real thing:** curved rails, real planet colors, real logos, real icon
  sets, real puzzle cuts. When he sends a reference, match it detail for detail side by side, and
  use the real published formula. Visuals reflect actual state: no flame when the engine is off,
  and "fully cooked" looks fully cooked.  `[ui-real-things-look-like-the-real-thing]`
- **Several variants means genuinely different ones**, not one template with a single value
  swapped. Next to a big redesign, include a small-change option, since he often prefers tweaking.  `[ui-several-variants-means-genuinely-different-ones]`
- **Text over arbitrary colors needs protection:** white with a dark outline or shadow, drawn on
  top. Never encode state by fading text people need to read. Test against the brightest
  background. When the background varies (a random or live background, user images), screenshot
  every label over the brightest and busiest one, small and muted text included (counts, dates,
  links): muted gray with a light shadow vanishes over light gray. Protect text locally rather than
  dimming the whole background.  `[ui-text-over-arbitrary-colors-needs-protection]`
- **A number that a penalty or modifier reduced shows the full number struck through beside it, and hovering the struck number says why** ("$320 at full reputation. You have 2⅓ of 3, so clients pay 80%."). The player sees what they're missing and how to get it back without a separate explanation panel. When nothing is reduced, nothing is struck. (Clanker Tycoon, 2026-11-18, Mike on the contract cards: "i love the cross-out, that's good. show info on hover on the crossed out".)  `[ui-20261124-a-reduced-number-shows-the-full-one-struck-through]`

## Wording

- **Remove only what he named.** Cleaning up copy around a requested change doesn't delete other
  sentences ("I didn't say get rid of the 10% per contract sentence"). If another line looks
  redundant too, list it up front as a proposal and keep it until he agrees. Before sending,
  diff the copy against the last version he saw and account for every line that's gone.  `[ui-20261125-remove-only-what-he-named]`
- **A game's bot is "the AI".** In copy, a game's computer opponent is called "the AI".  `[ui-20261125-a-game-s-bot-is-the-ai]`
- **Descriptions only use words the screen shows or a newcomer already knows.** A control's
  tooltip or readout never leans on terms from the code or an explanation elsewhere ("reach 2",
  "threshold", "beating neighbor") or on history the user never saw ("the first version"). Say
  what it looks like and what happens in everyday words: rock paper scissors' rule buttons went
  from "A circle of reach 5" to "A few big, smooth spirals", and the readout to "A cell turns into
  the color that beats it when at least 3 of the 8 cells touching it have that color." Mike:
  "Use plain clear terminology that doesn't require context. Be considerate of the user."  `[ui-20261125-descriptions-only-use-words-the-screen-shows-or]`
- **Pick the plain word for the state** ("In storage", not "To place"), and once a term is chosen,
  use it everywhere and ban the old one with a test (`WORKING.md`, "One place, every place, a test").  `[ui-20261125-pick-the-plain-word-for-the-state]`
- **Say it once.** A popup has no subtitle restating its title, and no sentence that repeats what
  its buttons already say ("Borrow $100 · pay back $110" makes a fee sentence redundant).  `[ui-20261125-say-it-once]`
- **UI text uses the standard terms games and apps use: short, neutral, direct.** This is the
  default for every label, button, placeholder, prompt, heading, status line and error. Before
  writing one, ask what a typical shipped app or game says there, and say that. No chatty or
  conversational phrasing, no second-person musing, no cute rewording of a stock term. Prose
  is for explanations (about modals, rules text), not controls. Recurring complaint, 2026-11-22:
  - "What should people call you?" → "Enter your name"
  - "Back to the start" → "Main Menu"
  Buttons are a verb or the standard noun in Title Case, as in games ("Join", "Create Room",
  "Play Again", "Settings"); toggles use the stock pair ("Ready" / "Not Ready").
  Status lines state the fact ("Waiting for Ana"), never narrate ("Hang tight while...").  `[ui-20261125-ui-text-uses-the-standard-terms-games-and-apps-u]`
- **A sentence built from game state names exactly the actors and things that were involved, taken from the data, never from a fixed template for the common case.** If two cards were revealed, the sentence lists who revealed each one; a branch that says "the Revealer and the Doppelganger" whenever there are two is wrong the first time a Copycat (or anything else) does it. Test each branch with every actor that can reach it. (onuw, 2026-11-26: the day's table said "The Revealer and the Doppelganger turned these face up" for any two reveals; Mike: "make sure we don't say and doppelganger or and copycat when they weren't involved".)  `[ui-20261126-generated-sentences-name-only-who-was-involved]`
- **Name a project for what it is, in the plain word a visitor would use ("Traffic"), not a coined or punny title ("Phantom Jams").** A clever phrase can live in the About's first line if it helps explain. (Traffic, 2026-11-29. Mike: "just call it traffic.") Perspectiven't is his own pun and stays; this is about names we pick for him.  `[ui-20261129-project-names-are-plain]`
