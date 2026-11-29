# Review 6: master 52d5554 (soft edges, 69b3277 reverted)

Duo simulator, unfolded landscape, seeded data, light mode except shot 5.

| Shot | Result |
|---|---|
| 1-edit-text-top | Soft fade under Cancel/Save. Nothing cuts through the Wi-Fi icon. The cards' right edge and Save sit exactly where they did in review 4 and review 5. |
| 2-settings-list-scrolled | No frosted band or edge line; the list title sits over a soft blur. |
| 3-both-scrolled | Both columns soft; the Birthdays title, gear and rail Back are readable. |
| 3b-settings-birthdays-scrolled-further | The Birthdays title bar goes blank once the list is scrolled further (see below). |
| 4-birthdays-rail-back | Same as review 4 shot 12. |
| 5-edit-text-dark-scrolled | Soft in both columns; the list title sits over the blurred blue selected row. |
| 6-review-panel | Clean, buttons clear of the clock column. |
| 7-nothing-selected | "No Text Selected" is centered in the panel again. |

## Birthdays title bar going blank (3b)

Not fixed; the cause is still unknown. What a probe UI test showed: after scrolling Birthdays in the side panel, its navigation bar is still there with the same frame, but it stops being hittable and its title and items drop out of the accessibility tree. In other words the bar's content is hidden, not moved.

- It happens with Birthdays pushed inside Settings and with Birthdays opened on its own from the list row.
- It doesn't happen on the iPhone 18 Pro (portrait sheet): the title stays after the same scroll.
- Ruled out, each by testing: the soft scroll edges (also happens with them off), 69b3277 (also happens without it), the keyboard Done toolbar group, List versus Form, a bar with no items (added a trailing item, still hides), and the hidden back button (shown, still hides).
- No app code hides navigation bars or watches scrolling.
