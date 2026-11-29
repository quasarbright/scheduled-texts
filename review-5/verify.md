# Review 5: landscape headers on master 632f516 (with 69b3277)

Duo simulator, unfolded landscape, seeded data. All shots use the soft scroll edge (`-soft`); I didn't shoot a `-hidden` variant because soft showed no band or edge line anywhere.

| Shot | What it shows | Result |
|---|---|---|
| 1-edit-text-top-soft | Sarah's text in the panel, scrolled a little | The bar fades softly under Cancel/Save and runs to the screen edge. Nothing cuts through the Wi-Fi icon. Save, the To card and the clear button stay clear of the clock column. |
| 2-settings-list-scrolled-soft | Settings open, list scrolled (old shot 11) | No frosted band and no edge line. The list title sits over a soft blur of the row under it. |
| 3-both-scrolled-soft | List scrolled, Settings > Birthdays scrolled a little | Both columns soft, title and rail gear/Back readable. |
| 3b-birthdays-scrolled-further-title-gone-soft | Birthdays scrolled further | The panel's "Birthdays" title bar disappears and the content runs sharp to the top. This happens before 69b3277 and 632f516 too (checked by building with both off), so it isn't new. |
| 4-birthdays-rail-back-soft | Settings > Birthdays, unscrolled (old 12) | Unchanged from review 4. |
| 5-edit-text-dark-scrolled-soft | Dark, editor open, list scrolled | Soft blur in both columns. The list title sits over the blurred blue selected row. |
| 6-review-panel-soft | "Send this text?" for Taylor | Clean, buttons clear of the clock column. |

Side effect of 69b3277: "No Text Selected" now centers on the panel plus the clock column, so it sits about 40 points right of the panel's middle.
