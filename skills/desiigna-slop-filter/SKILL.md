---
name: desiigna-slop-filter
description: The slop rulebook for desiigna. Use when output looks AI-generated or generic, when reviewing UI, web pages, user-facing copy or code comments, and as the mandatory final gate before delivering any visual or user-facing artifact. Produces a PASS/FAIL report.
---

# desiigna-slop-filter

Slop is the fingerprint of an average answer: the default gradient, the emoji label, the centered hero with three cards, the comment that restates the code. This skill is a filter, not a style guide: it removes the generic and leaves direction to the brief.

## When to load

- Any UI, page, component, copy or comment you are about to deliver.
- A review request: "does this look AI-made?"
- After `desiigna-taste`, `desiigna-repair` or `desiigna-components` produced an artifact.

## Three tiers

Every rule in `references/rules.md` belongs to a tier:

- **T1 — structural.** The thing is wrong, not ugly: fake content, broken hierarchy, missing states, meaningless motion. Blocks delivery.
- **T2 — visual.** The thing works but reads generic: default gradients, even weights, timid scale, decorative chrome. Blocks delivery.
- **T3 — texture.** Fine grain: copy tells, comment noise, micro-spacing. Fix or record.

## Workflow

1. **Scan** the artifact against `references/rules.md` (40 rules) top to bottom.
2. **Load the domain reference** for what you are checking:
   - `references/ui.md` — color, layout, components, motion, performance
   - `references/copywriting.md` — headlines, tone, CTAs, AI-writing tells
   - `references/human.md` — contrast, keyboard, focus, states, affordances
   - `references/layout-mobile.md` — reflow, grids, overflow, tap targets
   - `references/code.md` — comment hygiene; never touches the code
3. **Run the contrast checker** on every text/background pair:
   `python3 scripts/contrast-check.py <hex-fg> <hex-bg>` (4.5:1 body, 3:1 large text and UI boundaries).
4. **Write the report** in the exact shape below.
5. **Fix every FAIL**, re-run, and deliver only when the open FAIL list is empty or waived with evidence.

## Report format

```text
SLOP REPORT
T1 FAIL: <rule id> <file:line> <what> -> <fix>
T2 FAIL: ...
T3 WARN: ...
PASS: <n> rules clean
VERDICT: PASS | FAIL
```

The verdict is FAIL if any T1 or T2 item is open. WARNs are recorded, never ignored.

## Contrast reference

The script `scripts/contrast-check.py` is the checker; this table is the shared reference it self-tests against.

| Pairing (text on background) | Ratio | Normal text (4.5) | Large text (3.0) |
|------------------------------|-------|-------------------|------------------|
| Black on white | 21.00 | Pass | Pass |
| White on black | 21.00 | Pass | Pass |
| White on #333333 | 12.63 | Pass | Pass |
| White on #666666 | 5.74 | Pass | Pass |
| #777777 on white | 4.48 | Fail | Pass |
| #777777 on #070707 | 4.50 | Fail | Pass |
| White on #888888 | 3.54 | Fail | Pass |
| White on #999999 | 2.85 | Fail | Fail |
| #555555 on black | 2.82 | Fail | Fail |

`#777777 on #070707` is the near-threshold case: 4.4983:1 rounds to 4.50 for display and still fails 4.5:1. Round only for display; compare the unrounded ratio.

## The liveliness toolkit

When a design passes the rules but feels dead, add life deliberately (details in `references/ui.md`):

- one focal point per view; everything else quiet
- a real entrance for the hero, then stillness
- scale contrast: one huge thing, several small things, nothing medium
- one human detail (a real photo, an asymmetric margin, a hand-set number)
- motion that responds (hover, focus, progress), never loops for attention

## Non-negotiables

- The filter never adds style. Direction comes from the brief or `desiigna-diverge`.
- Never pass an artifact to avoid a second round.
- Never beautify code you were asked only to comment (`references/code.md`).
- The report is part of the deliverable.
