# Review 4: full-height side panel (9887d08), rail Back (0f63836 + 586dede)

Checked on the iPhone Duo simulator (iOS 27.2, landscape unless noted, light mode except 9, 10 and 13). All three commits built with no fixes.

## Full-height panel
- The panel reaches the top and bottom edges, and the hairline divider runs the full height (shots 1, 3).
- Send Now and Don't Send are not clipped when the editor is scrolled to the bottom (shot 3). The empty state is centered and not clipped (shot 1).
- The rail gear sits where it did.
- In dark mode the panel and page are both black, so only the faint divider separates them (shots 9, 10).

## Titles and bars
- **Same baseline.** The list's inline "Scheduled Texts" and the panel's title sit at the same height (about y=117 px in the 2853×2007 shots). See shots 11 and 14.
- **Frosted bars.** When only the list is scrolled (shot 11, Settings open), the list has a frosted bar band about 65 pt tall with an edge line, and the panel has none, so the bars don't read as one strip. When the panel is scrolled too (shot 14, editor), both have the band and it reads as one strip split by the divider.
- **Title alignment.** Panel titles are now leading-aligned on every panel screen (Edit Text, New Text, Settings, Birthdays, Send this text?), next to Cancel where there is one. In the review-3 shots at the same width they were centered between the buttons (review-3 shots 3, 5, 6, 19). The portrait sheets still center them.

## Rail Back
- 0f63836: no Back appeared on the rail (the root Form's onDisappear reset the flag). Fixed in 586dede.
- 586dede passes. Settings > Birthdays shows a round Back under the gear (shots 12, 13). It pops to the Settings root and then disappears.
- The gear goes from Birthdays to the root, and closes from the root.
- Birthdays opened from the list row shows no back button anywhere (shot 6).
- Portrait sheet Birthdays has its normal back button.
- New, minor: rotating while Birthdays is pushed (either way) comes back on the Settings root, so the pushed page is lost.

## Also checked
- B (2c60f67) now passes with the on-screen keyboard really up. Typing in New Text in landscape, then rotating to portrait, goes straight to the sheet and keeps the text and focus (`verify/B-pass-...png`).
