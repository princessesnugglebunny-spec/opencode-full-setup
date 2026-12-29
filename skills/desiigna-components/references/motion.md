# Motion

Motion explains change. If a movement does not tell the user what happened or where it came from, delete it.

## Principles

- **Entrance, not attention.** Content arrives once; nothing loops to demand attention.
- **Cause and effect.** A click that opens a panel animates from the trigger, not from the center of the screen.
- **Continuity.** Elements that persist between states move instead of disappearing and reappearing.
- **Weight.** Duration grows with distance and size: micro feedback 100–150ms, transitions 200–300ms, page-level 300–500ms.
- **Easing.** `ease-out` for entrances, `ease-in` for exits, a spring for interactive elements, linear only for progress.
- **One focal motion** per view. Everything else stays quiet.

## Recipes

| Moment | Recipe |
|---|---|
| Button press | scale 0.98, 120ms ease-out |
| Dialog | backdrop fade 150ms + panel 200ms ease-out from 8px below |
| Drawer | slide from edge, 250ms ease-out, content stagger 20ms |
| List item enter | opacity + 4px rise, stagger 30ms, cap 10 items |
| Page transition | crossfade 200ms; never a full-screen wipe on every navigation |
| Number change | tabular digits, count only when the value is the story |
| Loading | skeleton with a slow shimmer or a spinner; never both |
| Success | one short check draw, then stillness |

## Technical

- Animate `transform` and `opacity`; avoid layout-triggering properties.
- Respect `prefers-reduced-motion: reduce`: replace movement with a fade or an instant change.
- Prefer CSS transitions; use JS only for orchestration or physics.
- Use `will-change` sparingly and remove it after.
- Stagger with `transition-delay`, capped so the last item is not late.

## Checklist

- [ ] Every motion has a reason
- [ ] Nothing loops for attention
- [ ] Durations and easing consistent
- [ ] Reduced motion honored
- [ ] Transform/opacity only
- [ ] No motion blocks interaction
