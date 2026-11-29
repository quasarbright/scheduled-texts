# Review 3: verification of a137559 (plus 3f48e75)

Checked on the iPhone Duo simulator (iOS 27.2), reseeded with the usual demo data. Evidence screenshots are in `review-3/verify/`. The 23 clean shots are in `review-3/shots/`.

**Build.** a137559 didn't compile: `App/Router.swift` had an extra `}` after `openAsking` ("Extraneous '}' at top level"). I removed it and pushed 3f48e75. Nothing else changed.

## Fixes from review 2

| Fix | Result |
|---|---|
| B: rotate to portrait with the keyboard up | **Fail.** Edited Sarah's text in the landscape panel with the on-screen keyboard up, then rotated to portrait. It stayed side by side, with the rail gear over the To field's clear button (`B-fail-...png`, shot 23). The `Color.clear.ignoresSafeArea(.keyboard)` background still measures landscape. The text survived. Later the simulator stuck its on-screen keyboard to "hidden" (even across a reboot), so I couldn't re-test it with the keyboard up. With only the hardware keyboard bar showing, rotation went straight to the sheet. |
| Discard prompts | **Pass.** In the landscape panel, Cancel on an edited text gives a centered alert, "Discard your changes?", with Keep Editing and Discard (shot 22). Cancel on a typed New Text says "Discard this text?". Picking another row with a typed New Text also says "Discard this text?". Folded Cancel still shows the action sheet. |
| A: stray prompt after fold/unfold | **Pass.** Edit Sarah, fold, unfold, Done, Cancel, Discard, then Compose: New Text opened with no prompt. |
| C: row tap while the sheet slides up | **Pass.** With a typed New Text in the panel, I rotated to portrait and tapped two rows right away. The draft stayed. |
| Empty panel | **Pass.** It's gray now. With an empty list it shows only "No Text Selected" (`empty-list-...png`). |
| Birthdays row while Ava's editor is open | **Pass.** It stays blue (shot 4). |
| Gear at accessibility-extra-large | **Pass.** It stays inside its circle (`gear-axxl-...png`). |

## Round-1 fixes, re-checked

1. Don't Send on the open text: Dad goes to "No Text Selected" with Undo. Pass.
2. White strip under the panel: not seen with the on-screen keyboard. With only the hardware keyboard bar, a white block still shows under the list column, the same thing the round-2 reviewer called out in its finding 3.
3. Fold and unfold mid-typing keep the text and the focus in Message. Pass.
4. "Send this text?" at accessibility-extra-large scrolls the buttons along with the message, in the landscape panel and folded (shots 20 and 21). Pass.
5. "Grandma's text repeats" title (shot 18). Pass.
6. The Birthdays row opens on its own and is highlighted, Ava opens in the panel, and Cancel returns to Birthdays (shot 16). Pass.
7. The gear is filled while Settings is open, goes to the root from Birthdays, and closes from the root. Pass.
8. The review panel is gray and its buttons are full width (shot 19). Pass.

Not fixed and not claimed: the floating keyboard Done still sits over the time pill after an unfold ("5:09" covered).

## Tests

See the end of this file.

- Core unit tests: 86 passed, 0 failed.
- UI tests on the iPhone 18 Pro after a clean install: Compose, Repeat, and StopRepeating `testCancelKeepsTheRow`, `testStopRepeatingFromSwipe` and `testStopRepeatingSecondOfTwo` passed. `testStopRepeatingDueFromSwipe` skipped itself ("No seeded due text"), the same as in review 2. 0 failed.
