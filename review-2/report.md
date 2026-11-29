# Review 2: verification and blind UX review of master aebc13d

First, my check of the 8 fixes from review 1, plus new problems I found along the way. After that is the full report from a new blind reviewer, reflowed but not changed in content: a fresh general-purpose subagent that got the same brief and brief files as round 1 and was told nothing about round 1. Its screenshots are in `review-2/reviewer/`, the clean state shots in `review-2/shots/`, and my evidence in `review-2/verify/`.

## My verification of the 8 fixes (aebc13d, iPhone Duo simulator, iOS 27.2)

Built clean with no changes. The reviewer's "Sam" demo text from round 1 was deleted first. Evidence screenshots are in `review-2/verify/`.

| # | Fix | Result |
|---|---|---|
| 1 | Don't Send on the open text clears the panel | Pass. One-off (Dad) and repeating (Grandma, both Skip and Stop Repeating) go to "No Text Selected". Undo still works. |
| 2 | No white strip under the panel | Pass. No strip after Discard with the keyboard up, or after unfolding mid-edit and tapping Done. The panel stays full height (`2-after-discard-no-strip.png`). |
| 3 | Fold/unfold/rotate keeps text and focus | Pass for fold and unfold (existing text and new text, several tries, with and without waiting, including an uncommitted autocorrect word). Lost letters did not reproduce. Rotate has problems, see B and C below. |
| 4 | "Send this text?" at accessibility-extra-large | Pass. The whole message shows, and the buttons scroll with it, in the landscape panel and folded (`4a`, `4b`, shots 20 and 21). |
| 5 | Repeats prompt names the person | Pass. "Grandma's text repeats" / "Repeat: Every Week" / "Skip just this one, or stop repeating it?" (shot 18). |
| 6 | Birthdays row opens Birthdays on its own | Pass. No back button, row highlighted blue (shot 16). Ava opens in the panel, Cancel returns to Birthdays. Rotating to portrait turns it into a sheet with Done (`6-rotate-...png`). |
| 7 | Rail gear | Pass. Filled with the accent color while Settings is open (shot 17). From Settings > Birthdays it goes to the Settings root. From the root it closes to "No Text Selected". |
| 8 | "Send this text?" panel look | Pass. Gray background, buttons as wide as the content above (shot 19). |

Tests: 86 core unit tests pass. UI test results are below.

### New problems I found

**A. "Discard your changes?" with nothing open (seen once).** I edited Sarah's text, folded and unfolded mid-edit, tapped Done, then Cancel and Discard. The panel showed "No Text Selected". Tapping Compose then asked "Discard your changes?" again. Discard went on to open New Text. A plain edit, Cancel, Discard, Compose later did not repeat it, so the fold/unfold step is probably needed. Likely cause: `router.unsavedEdit` survives the fold/unfold path and isn't cleared on Discard.

**B. Rotating to portrait with the keyboard up keeps the landscape layout.** Typing in New Text in the landscape panel, I rotated to portrait. The app stayed side by side: the list on the left, the editor on the right, the rail gear drawn over the To field, and a white block under the list (`3c-rotate-portrait-2_5s.png`). It only became the portrait sheet once I tapped the keyboard's Done (`3d`). Cause: `isLandscape` in ContentView.swift is `width > height` of a view inside the keyboard's safe area. With the keyboard up, the portrait screen measures about 669×550, so it still counts as landscape. Measuring outside the keyboard area (`.ignoresSafeArea(.keyboard)` on the measured view, or adding the keyboard inset back) should fix it. The text survived.

**C. A row tap during the sheet animation drops an unsaved draft without asking.** After rotating to portrait, the New Text sheet slid up. The simulator's animations had slowed down by then, so the slide took several seconds. Before it finished, I tapped where the Message field would be. That hit Mom's row in the list behind it, and Mom's editor replaced the unsaved New Text draft ("Pick up the cake, the order is under my name at the front desk, ask for Jen") with no "Discard your changes?" prompt. The draft was gone for good (`3f`, `3g`). On a real phone the window is only the length of the animation, but the guard should hold whenever a draft has changes. My earlier "lost tomorrow morning" was this same tap landing nowhere, not lost letters.

**Smaller things.** At accessibility-extra-large the rail gear grows past its circle. The empty "No Text Selected" panel is white while every other panel screen is gray. While Ava's birthday editor is open from the Birthdays row, the Birthdays row loses its highlight (it comes back on Cancel).

UI tests: see the end of this file.

---

## Blind reviewer's report (reflowed into paragraphs, content unchanged)

**How it left the simulator.** I used Don't Send on all 8 texts and on a new John Appleseed text I'd made, and chose Stop Repeating on Jordan and Grandma, to reach the empty-list state. Only the Birthdays row is left. The app is on the folded list, light mode, default text size, detached. The simulator also reported its on-screen keyboard was set to "stay hidden"; I left that alone.

### Findings, most important first

**1. Rotating to portrait while typing leaves a broken split layout (must-fix).** In unfolded landscape I was in New Text with the keyboard up, then rotated to portrait. The app stayed in list-plus-panel, squeezed into portrait. The gear sat on top of the To: field and covered its clear (x) button. The recipient's number wrapped badly ("mobile · / 888-555-5512"). It only switched to the phone layout with a sheet after I dismissed the keyboard. The same rotation with the keyboard hidden worked. Screenshots: 16-portrait-rotate-mid-edit-stays-split-gear-on-field.png, 17-portrait-after-keyboard-dismiss-becomes-sheet.png. Rules: ui-lessons "On a wide phone screen (iPhone Duo unfolded), use list-beside-detail only in landscape", "Labels never sit on other marks", TASTE 7. Fix: switch layouts on the size change even while a field has focus, keeping the draft and caret.

**2. The same "discard?" question has two looks and two wordings (must-fix).** Cancel shows a small popover anchored to Cancel, with only a Discard button, saying "Discard this text?" for a new text; it covers Cancel and the top of the To: field. Switching rows or tapping the gear with unsaved work shows a centered alert with Keep Editing and Discard, saying "Discard your changes?" even for a brand-new text. Screenshots: 06-landscape-cancel-discard-popover.png, 25-landscape-new-text-cancel-popover-this-text.png, 04-landscape-discard-alert-on-row-switch.png, 18-landscape-new-text-row-switch-says-your-changes.png, 19-portrait-new-text-cancel-says-this-text.png. Rules: ui-lessons "One interface per object or action, everywhere in the app", "Pick the plain word for the state… use it everywhere". Fix: one prompt for every exit path with the same buttons, worded by state.

**3. The keyboard's floating Done covers content after an unfold (must-fix).** After folding and unfolding mid-edit, Done sat on the Repeat row and cut "Never" to "Nev". Elsewhere Done floats outside the panel on the bare background. There's also a stray white band behind the list's bottom edge while the keyboard is up. Screenshots: 15-landscape-after-unfold-done-covers-repeat-value.png, 05-landscape-keyboard-done-outside-panel-white-band.png. Rules: "Labels never sit on other marks", "Overlays never hide content". Fix: pin Done inside the panel's bottom inset or drop it; find what draws the white strip.

**4. A birthday person's editor replaces Birthdays with no way back (consider).** Ava Chen's editor shows "Edit Text" with Cancel and Save, no back chevron, and the Birthdays list row loses its highlight. Cancel does return to Birthdays, but nothing says so. Birthdays also shows two ways: from the list row with no back button and the row highlighted; from Settings with a back chevron and the gear highlighted. Screenshots: 12-landscape-birthday-person-editor-no-back.png, 11-landscape-birthdays-from-list-row.png. Rule: TASTE 7. Fix: push the person editor onto the Birthdays stack, or at least keep the row highlighted; show Birthdays the same way from both entry points.

**5. Settings is a whole panel holding one row (consider).** Only "Birthday Texts › Birthdays · All 7" in a big empty panel, the same page the list's Birthdays row opens, with a different summary ("All 7" vs "7 people · Ava next, Dec 4"). Screenshot: 13-landscape-settings-root.png. Rules: TASTE 1, "Say it once", "Fewer controls, one smart button". Fix: let the gear open Birthdays directly until Settings has a second item; one summary everywhere.

**6. The two column titles don't line up (consider).** Once the list scrolls, or after any rotation, its small inline title sits at a different height from the panel's title. After rotating back to landscape the list never returned to its large title, even at the top. Screenshots: 08-landscape-edit-repeating-titles-misaligned.png, 27-landscape-empty-list-panel-says-pick-a-text.png. Rule: "Everything in a row is the same height". Fix: align the inline title with the panel's title row and restore the large title after rotation.

**7. The empty and just-saved panel says the wrong thing (consider).** With no texts left the panel still says "No Text Selected. Pick a text to send or change it." After saving a new text the panel goes blank instead of selecting the new text, as Mail and Notes would. Screenshots: 27-landscape-empty-list-panel-says-pick-a-text.png, 20-landscape-after-save-new-text-panel-empties.png. Rules: TASTE 4, "Show what's true". Fix: "No Scheduled Texts" with a New Text button when empty; select the new row after Save.

**8. Dark mode: the panel is black on black (consider).** Panel and page are both pure black with a faint outline. Screenshot: 22-landscape-dark-review-panel-black-on-black.png. Fix: secondary grouped background for the panel, like iPad Mail.

**9. Accessibility XL: the rail and the title break (consider).** The gear glyph grows to fill its circle; in dark mode on one screen the circle disappears. The list title truncates to "Scheduled T…". Panel content does scroll to Send and Don't Send. Screenshots: 23-landscape-ax-xl-title-truncated-gear-overflows.png, 24-landscape-ax-xl-dark-gear-loses-circle.png. Rule: "Text never touches its container". Fix: cap the gear's symbol size, keep its circle, let the large title wrap or shrink.

**10. Copy (consider).** Raw phone numbers ("+15553334444", "mobile · 5550001111") while new recipients get "888-555-5512": format all the same way. "What do you want to say?" is chatty; "Message" would do. The editor uses "Message" headers above cards while Birthdays uses an uppercase "MESSAGE" label inside the card. In the repeats alert, "Repeat: Every Month" restates the title and buttons ("Say it once"), and the body wraps early.

**11. Minor (consider).** Folded sheets put the title next to Cancel instead of centered (14-folded-new-text-draft-survived.png). A full swipe on Grandma while Jordan's editor was open raised "Grandma's text repeats" while Jordan stayed highlighted; nothing in the list marks which row it's about (10-landscape-swipe-grandma-while-jordan-open.png).

### What worked well
- Drafts survive: a half-typed new text and an edited existing text both survived fold, unfold and rotation (keyboard down).
- The gear fills blue while Settings is open, pops back from Birthdays, and closes on another tap.
- Unsaved work is caught when switching rows or tapping the gear; Keep Editing restores the keyboard and caret.
- The Undo toast sits neatly in the list column above search.
- The review panel and editors match their folded sheets in content and order; the folded rail mirrors the landscape rail.
- Selection looks right, a filled blue row like Messages, and rows without unsaved changes swap instantly.

---

## Tests

- Core unit tests (`swift test` in ScheduledTextsCore): 86 passed, 0 failed.
- UI tests on the iPhone 18 Pro simulator after a clean install: 5 passed, 0 failed, 1 skipped. `ComposeDemoTests.testComposeButtonAndUndo`, `RepeatDemoTests.testWeeklyRepeat`, and `StopRepeatingTests` `testCancelKeepsTheRow`, `testStopRepeatingFromSwipe` and `testStopRepeatingSecondOfTwo` passed. `testStopRepeatingDueFromSwipe` skipped itself ("No seeded due text"): the test needs a due repeating text that the fresh install doesn't have.
