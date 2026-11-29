# Review 1: blind UX review of master 286bf38

A fresh general-purpose subagent explored the app on the iPhone Duo simulator (iOS 27.2) with only TASTE.md, ui-lessons.md and the coordinator's brief. This is its full report, unedited. Its screenshots are in `review-1/reviewer/`. The clean state screenshots are in `review-1/shots/`.

---

UX review: Scheduled Texts, landscape side panel on the unfolded Duo

I spent about 90 interactions across unfolded landscape, unfolded portrait and folded, plus dark mode and accessibility-extra-large text. The app never crashed. All screenshots are in /Users/mdelmonaco/GitHub/scheduled-texts/build/review-1/reviewer/. At the end I left the simulator folded on the list, in light mode, with text size back to "large" (I checked it), and detached. One side effect: I saved a demo text to "Sam" while testing, and it is still in the list.

## Findings, most important first

**1. The panel calls a text you just removed "Already Handled" (must-fix)**
- What I did: opened Sam's text in the panel, then swiped Sam's row in the list to Don't Send.
- What I saw: the panel switched to a checkmark screen, "Already Handled / This text was already sent or deleted.", with a Done button. That wording fits a stale notification, not something I did a second ago. The "Won't send to Sam · Undo" message was good, and Undo brought the editor back.
- Screenshot: 31-landscape-swipe-open-text-panel-says-already-handled.png
- Rule broken: TASTE #4 "It explains itself" ("attention goes to the right thing at the right moment"). Apple's Mail and Notes simply clear the detail pane when you delete the open item.
- Fix: when the open text is removed from the list, go to the "No Text Selected" state. Keep "Already Handled" for the notification and deep-link path only.

**2. A white strip stays under the panel after the keyboard closes (must-fix)**
- What I did: started editing Taylor's text with the keyboard up, tapped Sarah Chen, and picked Discard.
- What I saw: a white rectangle about 50pt tall appeared below the panel, from the panel's left edge to the right edge of the screen, across the rail. The panel card also got shorter, ending at about 607pt instead of 622pt. Both stayed through Cancel and back to the empty "No Text Selected" state. It came back after unfolding mid-edit, that time with a floating "Done" capsule in it.
- This may be the simulator's hardware-keyboard bar, so please check on the phone. Even so, it should not survive once no field has focus.
- Screenshots: 06-landscape-after-discard-white-band.png, 07-landscape-white-band-persists.png, 08-landscape-white-band-empty-state.png, 18-landscape-after-unfold-draft-kept-done-band.png
- Rule broken: TASTE #7 ("nothing pops, jumps or jars"), and the panel's bottom edge moves.
- Fix: make sure the panel's keyboard inset resets when the keyboard or field goes away, and pin the panel's height.

**3. Folding mid-compose lost the last two letters once (must-fix, intermittent)**
- What I did: typed a new text in the landscape panel ending "...the order is under my name", waited over 5 seconds, then folded.
- What I saw: the sheet showed "...under my na". Unfolding again kept "na", so the text was really lost, not just drawn late. A second try with " thanks" survived folding. Every fold, unfold or rotate also moved the cursor from Message back to the To field.
- Screenshots: 16-landscape-new-text-draft.png (before), 17-folded-after-fold-draft-lost-last-chars.png (after), 20-folded-second-fold-draft-kept-focus-jumps-to-To.png
- Rule broken: the promise in this build that a half-written text survives folding, and TASTE #7.
- Fix: save the draft from the field's own text at the moment the layout changes, not from a delayed copy. Probably the last word was still an uncommitted autocorrect candidate. Also give focus back to the field that had it.

**4. At large text, the "Send this text?" screen barely shows the text (must-fix)**
- What I did: switched to accessibility-extra-large text and opened Taylor's due text.
- What I saw: the four big buttons fill about 70% of the panel. The message bubble is cut off after one line ("Happy..."), and only a strip about 150pt tall above the buttons scrolls. Folded is worse: one word shows and the button reads "Remind Me...".
- Screenshots: 25-landscape-axxl-due-text-message-clipped.png, 26-landscape-axxl-due-text-tiny-scroll-area.png, 27-folded-axxl-due-text-message-clipped.png
- Rule broken: TASTE #1 "The thing is the star". The message you are approving is the thing.
- Fix: put the buttons inside the same scroll view as the message, or give the message a minimum height. The panel is wide enough to put the actions two per row at large sizes.

**5. "This text repeats" doesn't say which text (must-fix)**
- What I did: with Jordan's editor open in the panel, I fully swiped Grandma's row.
- What I saw: the alert said "Every Week. Skip only this one, or stop sending it?" It sat right beside Jordan's highlighted row, over Jordan's editor showing "Every Month". Nothing in it names Grandma, so it reads as if it is about Jordan. "Every Week." as the opening sentence is also an odd fragment.
- Screenshots: 10-landscape-repeats-alert-from-editor.png, 11-landscape-swipe-grandma-alert-beside-jordan-editor.png
- Rule broken: ui-lessons "Destructive actions name their scope", and the "UI text is conventional" rule.
- Fix: name the person and the rhythm, for example a title "Grandma's text repeats weekly" with the message "Skip just this one, or stop repeating it?"

**6. Back from Birthdays goes to a Settings page you never opened (consider)**
- What I did: tapped the Birthdays row in the list. The panel showed Birthdays with a back chevron, and the chevron led to Settings. The Birthdays row also never gets the blue selected highlight that text rows get.
- Screenshots: 12-landscape-birthdays-from-list-row.png, 13-landscape-back-from-birthdays-lands-in-settings.png
- Rule broken: TASTE #7 (one object works the same everywhere), and Apple parity: a sidebar item opens as the root of the detail pane.
- Fix: when Birthdays is opened from the list, show it as the root with no back button, and highlight the row like other selections.

**7. In the panel, Settings has no way out and the gear never looks selected (consider)**
- What I saw: the portrait and folded sheets have a "Done" button. The landscape panel has none. Tapping the gear while Settings is open does nothing, and from Birthdays it pops back to Settings, which is fine. The only way to leave is to tap a text, and there is no path back to the empty state.
- Screenshots: 14-landscape-settings-gear-no-close-no-selected-state.png, 29-portrait-settings-sheet-has-done.png
- Rule broken: ui-lessons "Toggles need visible controls" and the "a button for state that's already set offers the inverse" rule.
- Fix: fill the gear while Settings is shown, and make a second tap close Settings back to "No Text Selected". Or add a Done button to match the sheet.

**8. The list and panel titles don't line up (consider)**
- What I saw: once the list scrolls, or after rotating with Settings open, the list's small "Scheduled Texts" title sits at about 48pt while the panel's title sits at about 60pt. The panel card also starts at about 12pt, far above the list's content. After rotation the list showed the small title even though it was scrolled to the top. Closing search brought the large title back.
- The panel's own layout also differs between screens. On "Send this text?", the buttons are inset about 30pt more than the "To" text and the message bubble above them. That screen is white while Edit, New Text and Settings are gray.
- Screenshots: 09-landscape-scrolled-title-baselines.png, 30-landscape-rotated-settings-moves-to-panel-titles-misaligned.png, 03-landscape-due-text-panel.png, 04-landscape-edit-due-text.png
- Rule broken: ui-lessons "Everything in a row is the same height" and "shares one inset", and TASTE #7.
- Fix: share one top bar height and title baseline between the two columns. Give the buttons on the send screen the same side insets as the content above them. Use one panel background for every screen.

**9. Alerts sit across the divider and cover what they ask about (consider)**
- What I saw: "Discard your changes?" and "This text repeats" are centered on the app area minus the rail, so they straddle the list and the panel. They cover the edited message and the selected row.
- Screenshots: 05-landscape-discard-alert-on-row-switch.png, 10-landscape-repeats-alert-from-editor.png
- Rule broken: ui-lessons "a note or comment box never covers what it's about", in spirit.
- Fix: center them on the panel, or on the whole screen as iPad does. Either beats straddling the split.

**10. Saving clears the panel (consider)**
- What I saw: after Save, the row is deselected and the panel goes back to "No Text Selected". Mail and Notes keep the item you just edited selected.
- Screenshot: 23-landscape-after-save-panel-empties.png
- Fix: keep the saved text selected, and show its editor or a read view.

**11. Copy and data nits (consider)**
- Phone numbers are never formatted. Rows show "+15553334444", and the birthday editor shows "mobile · 5550001111", which is a second, different style. Use one formatted style, such as "(555) 333-4444".
- The Birthdays page uses an all-caps "MESSAGE" label, while the editors use a "Message" section header.
- The New Text To field accepted a bare name, "Sam", with no number or contact, and saved it. Nothing warned me that the text can't be sent (21-folded-edit-sheet-name-only-recipient.png).
- At accessibility-extra-large text the list title cuts off to "Scheduled T..." (25).
- "Pick a text to send or change it." is fine. Apple's own empty panes just use the bold line ("No Text Selected"), so the sentence could go.

## What worked well
- Opening a text or Settings in the panel feels like iPad Mail. A due text gets its "Send this text?" screen, other texts open straight to the editor, and Cancel on a due text's editor returns to the send screen.
- The guards against losing edits work: switching rows and tapping the gear both ask "Discard your changes?", and Keep Editing works.
- Unfolding mid-edit of an existing text kept every change and highlighted the row. Rotating to portrait moved the draft into a sheet and back without loss. Rotating with the Settings sheet open moved Settings into the panel.
- The Birthday person editor's note, "Birthday text. Changes here are just for Ava.", is clear, and Cancel returns to Birthdays.
- The "Won't send to Sam · Undo" message after a swipe, with an Undo that reopens the editor.
- Dark mode looks right throughout. The folded editor stacks the date and time pills under "Remind me at" sensibly.

Not reached: the "Schedule for" draft (I couldn't find a way to open it), long names, and a truly empty list (I only saw the no-search-results state, which looks fine).
