# Typography

Type is the interface. These rules are the ones that survive scrutiny.

## Scale

Use a modular scale with intent: 1.125 (subtle), 1.25 (editorial), 1.333 (dramatic). Pick one and derive every size from it. A 5-step scale covers most UIs: caption, body, lead, h2, h1. Display sizes can leave the scale but must be justified.

## Pairing

- One family can be enough: vary weight, size and tracking first.
- Two families: contrast by structure (serif display + sans body, grotesk display + mono data), never two similar sans.
- Never more than two families plus a mono for code and numbers.

## Measure and rhythm

- Body line length: 45–75 characters (60–66 ideal). Constrain with `max-width: 65ch`.
- Body line-height: 1.4–1.6; headings 1.0–1.2; tighten as size grows.
- One vertical rhythm unit; margins in multiples of it.
- Paragraph spacing > line spacing, or paragraphs blur together.

## Detail

- Tracking: negative for display (−1% to −3%), zero for body, positive for small caps and uppercase labels (5–10%).
- Use real quotes, en/em dashes, ellipsis, non-breaking spaces before units.
- `font-variant-numeric: tabular-nums` for tables and ticking numbers; `proportional-nums` elsewhere.
- `text-wrap: balance` on headings, `pretty` on body.
- Loading: `font-display: swap`; subset; preload the one file used above the fold.

## Accessibility

- Body text ≥ 16px; never below 12px for anything meaningful.
- Line-height and spacing must survive 200% zoom.
- Contrast is color's job: 4.5:1 body, 3:1 large text.
- Never communicate with weight alone: pair with size, color or position.

## Checklist

- [ ] One scale, derived
- [ ] ≤ 2 families + mono
- [ ] Measure 45–75ch
- [ ] Tracking adjusted by size
- [ ] Numerals set for their context
- [ ] Zoom and reflow tested
