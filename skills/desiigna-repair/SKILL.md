---
name: desiigna-repair
description: Repair an existing screen so it stops looking AI-generated. Use when the user asks to polish, clean up, redesign or "fix" a UI that already exists, works on React, Vue, Svelte, Tailwind, plain HTML/CSS or a live URL, and fixes in ordered passes (spacing, color, icons, copy, type, layout, details, visuals, motion) like a designer's redline review.
---

# desiigna-repair

The design exists. It is not bad, it is undifferentiated: the purple gradient, the glow, the emoji labels, the shouty copy, the uneven spacing. This skill finds the slop and sets a direction from the product itself, then fixes pass by pass.

## Method

1. **Find the slop first.** List every tell with its file and line: gradients, glows, gradient text, emoji labels, "New ✨" badges, glossy blobs, uppercase tracked labels, pulsing elements, uneven spacing, generic icons, filler copy.
2. **Set a direction from the product.** One sentence: what this product is, who uses it, and what the interface should feel like. Not a mood board: a reason.
3. **Fix in this order.** Each pass is complete before the next starts; earlier passes set the constraints for later ones.
   1. **Spacing** — one scale, equal gaps, rhythm.
   2. **Color** — neutral-first, one accent with meaning, kill gradients/glows.
   3. **Icons** — one family, one weight, aligned to the type.
   4. **Copy** — plain words, one voice, verbs on buttons.
   5. **Type** — fewer sizes, stronger hierarchy, tighter tracking as size grows.
   6. **Layout** — hierarchy, alignment, responsive reflow.
   7. **Details** — radii, borders, shadows, states.
   8. **Visuals** — imagery, illustration, empty states.
   9. **Motion** — entrance, feedback, reduced-motion, no loops.
4. **Re-check after each pass.** Contrast, overflow, focus order. A pass that breaks one of them is not done.
5. **Report** per pass: what changed, what remains, what was left deliberately.

## Reference index

| File | Use |
|---|---|
| `references/method.md` | The full direction-first method and pass definitions |
| `references/signs.md` | The tells of AI-looking UI, with the fix for each |
| `references/tokens.md` | Token structure for the repaired system |
| `references/effects.md` | Glows, gradients, glass, noise: keep or kill |
| `references/visuals.md` | Imagery and illustration decisions |
| `references/cjk.md` | CJK type and layout adjustments |
| `references/rtl.md` | Right-to-left adjustments |

## Rules

- Direction first. Never start a pass without the sentence.
- One pass at a time; do not mix a spacing fix into a motion pass.
- Preserve behavior: this is presentation repair, not a refactor.
- Accessibility wins over aesthetics: a pretty failure is a failure.
- If the screen has no product context, ask for one line, then proceed.

## Output contract

The repaired files, the per-pass report, and the slop-filter verdict. If a pass could not be completed (missing assets, live URL unreachable), say exactly which and why.
