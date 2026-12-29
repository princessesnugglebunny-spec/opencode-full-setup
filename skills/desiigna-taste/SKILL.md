---
name: desiigna-taste
description: Aesthetic canon for desiigna. Use when judging or producing visual quality: layout, typography, spacing, color, copy voice, motion, page sections, photography, effects and the finish gate. Load for any page, card, deck or poster that has to look designed.
---

# desiigna-taste

Taste is a set of decisions made consistently. This skill is the canon: the laws, the references, and the gate that tells you when a build is finished.

## The taste laws

1. **One system.** One type scale, one spacing scale, one radius set, one color logic. Every value comes from the system, never from the moment.
2. **Hierarchy before decoration.** If the eye does not know where to go first, no gradient will fix it. Size, weight, space and contrast, in that order.
3. **Space is a material.** Equal edges, consistent rhythm, generous margins. Uneven spacing reads as carelessness before anything else.
4. **Type does the heavy lifting.** Few sizes, strong contrast between them, line length 45–75 characters, tracking tightened as size grows.
5. **Color with intent.** One dominant surface, one ink, one accent that means something. Neutral-first; saturation is an event.
6. **Copy is design.** Plain words, a voice of its own, no emoji labels, no shouted caps, no "New ✨".
7. **Motion is meaning.** Entrance, one or two dealt moments, then stillness. Nothing loops for attention.
8. **Real content.** Real names, real numbers, real photographs or none. Placeholder text deletes the design.
9. **Each section earns its place.** A section that repeats the previous one is deleted, not restyled.
10. **The gate decides.** A build is not finished because it looks done; it is finished when the gate passes.

## Workflow

1. Read the brief; write the direction sentence ("This looks like X because Y").
2. Pick the kind of page and its sections (`sections.md`, `sections-library.md`).
3. Deploy the layout (`layout-v4.md`) and the type/space system (`system.md`).
4. Write the copy (`copy.md`, `copy-voice.md`, `copy-moves.md`, `copy-registers.md`, `copy-tells.md`).
5. Add motion and moments (`motion.md`, `moments.md`), effects only where they mean something (`effects-usage.md`, `effects-creative.md`, `effects-objects.md`).
6. Illustrate: cards, diagrams, icons, photos, scenes, backgrounds.
7. Run the finish gate (`gate.md`) and fix every FAIL.

## Reference index

| File | Use |
|---|---|
| `system.md` | Type scale, spacing, radii, grid, color logic |
| `layout-v4.md` | Page layouts by kind |
| `sections.md`, `sections-library.md` | Section patterns and their content |
| `cards.md` | Card anatomy and variants |
| `copy.md`, `copy-voice.md`, `copy-moves.md`, `copy-registers.md`, `copy-tells.md` | Copy system, voice, moves, registers, tells |
| `motion.md`, `moments.md` | Motion principles and dealt moments |
| `effects-usage.md`, `effects-creative.md`, `effects-objects.md` | Effect selection and recipes |
| `icons.md`, `diagrams.md`, `photos.md`, `scenes.md`, `backgrounds.md` | Visual assets |
| `perf.md` | Performance budget for a finished page |
| `gate.md` | Finish gate |
| `palettes.json`, `type.json` | Machine-readable palettes and type pairs |

## On tool references

The reference files describe an optional Node/headless-browser toolchain from the canon they were distilled from. desiigna ships the manual method: when a file names a helper that is not in this skill, apply the same check by hand (or with a browser's devtools), and treat the described criteria as the source of truth. Marker folders are named `.desiigna/`.

## Output contract

Deliver the artifact first. State the direction, the system used, and the gate result (PASS/FAIL with the remaining items). Never claim a check you did not run.
