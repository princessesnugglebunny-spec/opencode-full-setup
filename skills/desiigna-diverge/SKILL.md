---
name: desiigna-diverge
description: Escape the safe, average creative pick. Use when a creative choice is open (ideas, names, story, visual style, color, composition, poster or page layout, slogans, titles) or when the user says "too generic", "boring", "typical AI", "too safe" or "cliché". Not for code identifiers, bug fixes, or choices the user already made.
---

# desiigna-diverge

The first answer that comes to mind is the average of everything already made. It feels right because it is familiar. This skill makes you notice that pick, name why it is average, and move away from it for a reason that comes from the project.

## Method

1. **Name the average.** Write the first, most obvious answer in one line. Do not skip this: an unnamed default keeps pulling.
2. **Name why it is average.** "Because every SaaS landing page does it." "Because it is the stock festival poster." Specific, not self-flagellating.
3. **Pull a reason from the project.** What is true here that is not true elsewhere: the subject, the audience, the medium, the constraint, the story.
4. **Move.** Apply one or more moves until the answer is no longer the average, keeping the reason visible.
5. **Keep a spine.** Divergence without coherence is noise: keep one anchor (the product truth, the palette family, the reading order) and vary the rest.
6. **Seed and log.** Use the scripts to roll a seed and log what was kept, so later choices do not drift.

## Moves

`scripts/moves.py show` lists the move library; `scripts/moves.py add "<move>"` records a new one. Core moves:

- **Invert the assumption** the category takes for granted.
- **Change the scale** by an order of magnitude (tiny where others are huge).
- **Borrow the form** from an adjacent domain (a book, a map, a receipt, a museum label).
- **Collapse two ideas** into one image.
- **Remove the expected element** and see what the absence says.
- **Make the constraint the feature** (one color, one typeface, one square).
- **Shift the register** (technical → intimate, loud → quiet).

## Scripts

All are stdlib Python and deterministic with a seed:

```bash
python3 scripts/seed.py [visual|text|idea]  # roll a seed, logged to history
python3 scripts/moves.py show               # list moves
python3 scripts/rough.py                   # roughness/detail dial
python3 scripts/check.py <file>             # check an output against the method
python3 scripts/history.py                 # what was already used
```

Use them when stuck or when you need to prove you did not repeat yourself; do not let them decide for you.

## Rules

- Name the average before moving. Unnamed defaults win.
- The reason must come from the project, not from "it looks cooler".
- Offer 2–3 genuinely different directions when presenting options, each with its reason.
- Not for choices the user already made, code identifiers, or factual answers.

## Output contract

The chosen direction, the average you rejected, the reason, and (when several options are shown) the 2–3 directions with their trade-offs.
