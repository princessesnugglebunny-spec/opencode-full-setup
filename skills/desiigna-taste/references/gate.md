# The finish gate

A build is not finished while an honest check still finds a FAIL you could fix. This gate is manual: it lists what to check, in order, and what counts as a FAIL. Run it at the end of every build and fix every FAIL before delivering.

## Arm it

Before the first round, write down:

- **Page**: the file or URL under test.
- **Kind**: landing, product, dashboard, app, deck, poster, document.
- **What it sells**: one phrase.
- **Primary action**: the one thing the page wants the user to do.
- **Rounds**: three by default. Each round is: run the gate, fix, re-run.

Keep round notes in `.desiigna/gate.md` in the project folder (create it if absent): round number, open items, what changed. A round whose page did not change does not count.

## Round 1 — structure and content

- [ ] One `h1`; heading order has no skipped level.
- [ ] Landmarks: `header`, `main`, `footer`, `nav` with names.
- [ ] Every image has real `alt` (or empty `alt` when decorative).
- [ ] Every control has a label; every link has text that makes sense out of context.
- [ ] No placeholder content: no lorem ipsum, no "Your logo here", no fake numbers, no TODO.
- [ ] Language attribute set; title and description real.

## Round 2 — layout and typography

- [ ] No horizontal overflow at 390, 768, 1440 and 1920 px.
- [ ] No clipped or overlapped text at any of those widths.
- [ ] Tap targets ≥ 44×44 px on the phone width.
- [ ] Spacing follows one scale; equal gaps between equal things.
- [ ] Type scale has clear steps; body line length within 45–75 characters.
- [ ] No section over 35% empty inside its container (WARN) or over 50% (FAIL).
- [ ] Content reflows, never hides, at 320 px.

## Round 3 — interaction and honesty

- [ ] Keyboard walk: Tab through the whole page, focus visible at every stop, no trap, logical order.
- [ ] Hover, focus, active, disabled and loading states exist for every action.
- [ ] Busy actions keep focus and announce status (no focus loss on submit).
- [ ] Forms: validation messages next to the field, announced, never only red.
- [ ] Empty, loading, error and long-content states exist for every dynamic region.
- [ ] `prefers-reduced-motion` respected; no infinite attention loop.
- [ ] Contrast: 4.5:1 body text, 3:1 large text and UI boundaries (run `desiigna-slop-filter/scripts/contrast-check.py`).

## Round 4 — taste and slop

Run the full `desiigna-slop-filter` review. Every FAIL blocks. WARNs are recorded, not ignored.

## Copy check (manual)

- [ ] No emoji labels, no "New ✨", no shouted caps.
- [ ] Headlines say something specific; no "Empower your workflow".
- [ ] One voice throughout; no register whiplash.
- [ ] Buttons are verbs; links are nouns that say where they go.
- [ ] The tells list in `copy-tells.md` reviewed one by one.

## Waivers

A FAIL you judge false is written in `.desiigna/waivers.json` with the item id, the reason, and the evidence. A waiver without evidence is a fail.

## Exit

Deliver only when the open FAIL list is empty or every remaining item is waived with evidence. Report:

```text
GATE: PASS (rounds N) | FAIL (items)
Waived: <count>
Unverified: <what could not be checked here>
```
