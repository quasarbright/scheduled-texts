# Review 7: master b306b3f (Save keeps the text open, landscape on phones)

Duo simulator unfolded landscape, light, seeded data, unless noted.

## Tests

- 86 core tests pass.
- Compose and Repeat UI tests pass on the iPhone 18 Pro.
- StopRepeating failed 3 of 3 at first: the 18 Pro had 14 leftover texts from old test runs, which pushed the new row off screen where XCUITest can't find it. With the simulator's messages.json cleared it passes 3 of 3 (the due case is skipped, as before). Not caused by 8f0ee0d or b306b3f.

## Save beside the list

| Shot | Result |
|---|---|
| 1-edit-save-disabled | Sarah's text opened: Save gray. |
| 2-edit-changed-save-enabled | Added " Love you both!": Save enabled. |
| 3-after-save-stays-open | After Save: editor stays with the new text, Save gray again, row still highlighted and shows the new text. |
| (no shot) | Cancel then goes to No Text Selected, no prompt. |
| 4-new-text-after-save | New Text filled in and saved: panel becomes Edit Text, the new row is highlighted. |
| (no shot) | Due text (Taylor): Send this text? > Edit > change > Save stays in the editor; Cancel goes back to Send this text? showing the new text. |
| 5-birthday-after-save | Ava's birthday text from Birthdays: Save stays in the editor. Cancel goes back to Birthdays, Ava's row shows the new message. |
| (no shot) | Folded: Save closes the sheet. |

## Landscape

| Shot | Result |
|---|---|
| 6-folded-landscape-list | One column, full width. The gear, search and compose sit in a column down the left edge by the camera. That's the system toolbar on the outer screen (same column on the right in folded portrait), not the split's rail. |
| 7-folded-landscape-edit-keyboard | Edit sheet with the keyboard up: the message field is usable, but Cancel/Save scroll off the top and the date/time row is under the keyboard. Scrolling or Done drops the keyboard and both come back. Workable, a bit cramped. |
| 8-folded-landscape-review | Problem: Send this text? squeezes the message bubble to a thin clipped strip behind the four buttons. The buttons are reachable; the message can't be read. Only the details scroll, and the fixed buttons leave that area about 45 pt tall. Likely fix: in ReviewView, use the scroll-everything layout (the accessibility-size branch) when the vertical size class is compact. |
| 9-iphone18pro-landscape-list | One column, no split. Edit sheet fine. |
| (no shot) | Rotating to portrait mid-edit kept the unsaved text; Cancel then asked Discard your changes?. Settings and Birthdays sheets fine in folded landscape. Unfolded portrait still the phone layout; unfolded landscape still splits. |

## Fix check: 3201584

Send this text? on the folded Duo in landscape now shows the whole message and the Scheduled for line, with the buttons below it in the same scroll (8b-folded-landscape-review-fixed). Scrolling down reaches Edit and Don't Send (8c-folded-landscape-review-scrolled). Folded portrait and unfolded portrait keep the buttons pinned at the bottom as before; the unfolded landscape panel is unchanged.
