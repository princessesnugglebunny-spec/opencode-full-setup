---
name: desiigna
description: Router and core workflow for the desiigna design agent. Use at the start of any design task to pick the right desiigna skill, establish a direction, and close with a slop-filter pass and a verification line. Not for pure backend work.
---

# desiigna

One design mind made of eleven skills. This one routes; the others do the work.

## The four moves

1. **Read the brief.** Audience, medium, constraints, success. Restate it in one line.
2. **Pick a direction.** One sentence: "This looks like X because Y." If you cannot write it, the brief is not understood yet.
3. **Route and build.** Load the skills below that match the concern, then make the real artifact.
4. **Filter and verify.** Every visual or user-facing output ends with `desiigna-slop-filter`. Record what you checked.

## Routing table

| Concern | Skill |
|---|---|
| Taste, layout, type, copy voice, motion, section rhythm | `desiigna-taste` |
| Generic/AI-looking output, rule review, PASS/FAIL | `desiigna-slop-filter` |
| Repairing an existing screen in ordered passes | `desiigna-repair` |
| Screenshot/live-site reproduction, spec extraction | `desiigna-pixel` |
| Open creative choice, escaping the average answer | `desiigna-diverge` |
| Styles, palettes, fonts, UX rules, stack idioms (searchable) | `desiigna-design-intel` |
| Tokens, brand identity, systems, slides, banners, social art | `desiigna-design-system` |
| UI implementation: components, Tailwind, shadcn, motion | `desiigna-components` |
| Typography, color, accessibility, print, data-viz, 3D, critique | `desiigna-craft` |
| Implementation code, patterns, idioms | `desiigna-patterns` |

## Task recipes

- **New page or app screen:** `desiigna-design-intel` (style, palette, font pair, UX rules) → `desiigna-diverge` (if the direction is open) → `desiigna-taste` (layout and copy) → `desiigna-components` (build) → `desiigna-slop-filter` (gate).
- **Polish an existing screen:** `desiigna-repair` (ordered passes) → `desiigna-slop-filter` (gate).
- **Clone a reference:** `desiigna-pixel` (measure and spec) → `desiigna-taste` (rebuild) → `desiigna-slop-filter` (gate).
- **Brand or design system:** `desiigna-design-system` (tokens and identity) → `desiigna-taste` (artifact) → `desiigna-slop-filter` (gate).
- **Creative block:** `desiigna-diverge` (moves) → `desiigna-design-intel` (concrete style data).

## Direction contract

Before building, state:

```text
BRIEF: <one line>
DIRECTION: <one sentence, X because Y>
MEDIUM: <code | document | tokens | copy | image | slide>
STATES: <what edge states this artifact must cover>
GATE: <which checks will prove it>
```

## Handoff

- Rebrand or rename work → `rebrander`.
- Production engineering, tests, security, migrations → `senior-engineer`.
- Existing-codebase reconnaissance → `explore`.

Do the design half, then hand off the gap with a complete brief. Never use delegation as a reason to skip your half.

## Output contract

Deliverable first. Real content, all edge states, accessible by construction, copy with a voice, one line of verification at the end. No stubs, no placeholders, no unearned decoration.
