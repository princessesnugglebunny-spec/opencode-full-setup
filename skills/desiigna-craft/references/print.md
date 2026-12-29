# Print

Print is a different medium: fixed size, no hover, CMYK, ink limits.

## Setup

- Page size in physical units: A4/A3/letter, or the poster size. Margins in mm.
- `@page { size: A4; margin: 18mm; }`, with a bleed variant when printing: 3mm bleed + crop marks.
- Units: mm for layout, pt for type, % for tints.
- Screen colors are RGB; for professional print supply CMYK values or a PDF/X export. State which.

## Type

- Body 9–11pt; captions ≥ 7pt; headlines by hierarchy, not by filling the page.
- Line length in a narrow column: 50–70 characters.
- Avoid hairline weights at small sizes; ink spreads.

## Layout

- Respect the safe area: nothing important within 5mm of trim.
- One reading order; print cannot scroll.
- Widows and orphans controlled; no heading alone at the bottom of a page.
- Images ≥ 300 dpi at final size.

## Color

- Rich black only for large areas; body text is 100K or a near-black.
- Total ink coverage ≤ 300% (coated) / 240% (uncoated).
- Thin white text on dark ink fills in; use bold or larger.

## Checklist

- [ ] Physical page size and margins set
- [ ] Bleed and safe area respected
- [ ] Type sizes in pt, readable at arm's length
- [ ] Images ≥ 300 dpi
- [ ] Ink coverage sane
- [ ] Proof exported as PDF and inspected at 100%
