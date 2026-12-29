---
name: desiigna-pixel
description: Reproduce a web UI 1:1 from a screenshot, live link or screen recording, or extract a measured design-system spec (design.md) from it. Use when fidelity to a reference matters, when rebuilding a page from an image, or when the user asks for a pixel-perfect clone or a design spec of a site.
---

# desiigna-pixel

Fidelity is a measurement problem before it is a coding problem. This skill turns a reference into numbers, then builds to the numbers, then proves the result against them.

## Two modes

- **Reference website** (default): rebuild the reference as working HTML/CSS (or the project's stack).
- **Design spec** (`design.md`): extract the measured system instead of rebuilding: type scale, spacing, colors, radii, shadows, grid, components, states.

## Workflow

1. **Preflight.** Inputs present and readable? Is the reference a screenshot, a live URL, or a recording? For a live URL, prefer fetching the real CSS over guessing from pixels.
2. **Capture.** Full page, every state that matters (default, hover, focus, empty, error, mobile). Long scrolls: capture in keyframes with overlap, not one squashed image.
3. **Measure.** Build the spec table: viewport widths, container widths, columns and gutters, type sizes/weights/line-heights/tracking, color values, radii, borders, shadows, spacing increments, image ratios, motion durations/easings if observable.
4. **Build.** Semantic HTML first, then layout, then type, then color, then details. Use the project's stack if it has one; otherwise plain HTML/CSS. Real content from the reference; never invent copy in a fidelity task.
5. **Compare.** Screenshot your build at the same widths, overlay against the reference (diff or side-by-side at 50%), and list deviations in pixels.
6. **Fix by deviation size.** Largest mismatch first: structure > spacing > type > color > radius/shadow > micro.
7. **Gates.** Structural gate (same sections, same order, same content), pixel gate (deviation list empty or explained), zoom gate (200% and 320px width still sane).

## Scripts

`scripts/snapshot.mjs` captures a page (DOM, CSS, assets inlined) for offline measurement. Requires Node; it is optional and the manual path above always applies. Usage:

```bash
node scripts/snapshot.mjs <url-or-file> <out-dir>
```

If Node or the browser dependency is unavailable, capture with the browser's devtools and continue.

## Debug artifacts

Keep intermediate captures and the deviation list in `.desiigna/pixel/` in the project. They are evidence, not deliverables.

## Rules

- Never eyeball when you can measure; never measure when you can fetch the CSS.
- Do not "improve" the reference in a fidelity task. Rebuild what is there.
- In spec mode, record what you measured, not what you assume.
- Report which gates passed and which deviations remain.

## Output contract

The rebuilt page or `design.md`, the spec table, the deviation list, and the gate verdict.
