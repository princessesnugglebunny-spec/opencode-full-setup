# Color

Color is meaning before it is decoration.

## Structure

- **Neutral base**: one warm/cool family of grays, 8–12 steps. It carries most of the interface.
- **Ink**: the text color(s), usually a near-black or near-white from the neutral family, not pure #000/#fff.
- **Accent**: one hue that means "the thing to act on". Saturation is an event; use it sparingly.
- **Semantic**: success, warning, danger, info. Distinct from the accent, never borrowed from it.
- **Surface**: page, raised, sunken, overlay. Differences of 2–5% lightness, not arbitrary colors.

## Derivation

1. Pick the neutral temperature from the product's mood.
2. Pick one accent hue from the brand or the subject; derive hover/active by lightness, not new hues.
3. Derive semantic colors; check they are distinguishable from each other and from the accent.
4. Generate the scale in OKLCH (or a perceptual space) so steps are even.
5. Name by role, not by value: `--color-text`, `--surface-raised`, `--accent`.

## Contrast

- Body text 4.5:1; large text (≥24px or ≥19px bold) 3:1; UI boundaries and icons 3:1.
- Check every pair, including text on hover, focus rings, disabled states, and text over images.
- Disabled controls are exempt from WCAG but must still be readable.
- Run `desiigna-slop-filter/scripts/contrast-check.py <fg> <bg>`.

## Dark mode

Not an inversion. Reduce saturation (5–20%), raise surfaces instead of pure black, keep the accent recognizable but less neon, re-check every pair. Shadows become borders.

## Tells of slop

Purple-to-blue gradient on everything, glow behind cards, gradient text, random neon on dark, five accent colors, pastel without structure.

## Checklist

- [ ] Roles named, not values
- [ ] One accent with meaning
- [ ] Semantic colors distinct
- [ ] Every pair contrast-checked, both themes
- [ ] Color never the only signal
