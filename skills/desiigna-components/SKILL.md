---
name: desiigna-components
description: Build UI with desiigna. Use when writing interface code: React/Next components, shadcn/ui on Radix, Tailwind utilities, motion recipes, component registries, or when choosing and integrating a component library.
---

# desiigna-components

Components are where taste becomes executable. This skill covers the vocabulary (shadcn/ui, Radix, Tailwind), the library (a Magic-style animated registry), motion, and the distilled UI playbook.

## Stack rules

- **shadcn/ui + Radix + Tailwind** is the default web stack: accessible primitives, owned source, utility styling.
- Own the component source: copy into the project, do not wrap a black box you cannot edit.
- Style with tokens (`desiigna-design-system`), not raw hex or arbitrary values. Tailwind arbitrary values are a last resort with a comment.
- Dark mode and reduced motion from the start, not as a later pass.
- Every component ships all states: default, hover, focus-visible, active, disabled, loading, error, empty.

## Workflow

1. Read the design tokens and the direction.
2. Inventory the components the screen needs; reuse before creating.
3. Build the smallest correct primitive first (button, input, dialog), then compose.
4. Add motion with meaning (`references/motion.md`).
5. Test keyboard, focus, contrast, and the edge states.
6. Run `desiigna-slop-filter`.

## Reference index

| File | Use |
|---|---|
| `references/ui-styling.md` | shadcn/ui, Tailwind, canvas design, theming, dark mode, accessibility |
| `references/component-library.md` | Component selection, registry install, integration, quality checks |
| `references/motion.md` | Motion recipes and principles |
| `references/playbook.md` | 47 distilled interface lessons, grouped by skill |

## Component checklist

- [ ] Semantic element or correct ARIA role
- [ ] Keyboard operable, visible focus, logical order
- [ ] Label, hint and error wired to the control
- [ ] 44×44 minimum target on touch
- [ ] Loading keeps focus; disabled is not used for busy
- [ ] Long content, empty content, error content handled
- [ ] Reduced motion honored
- [ ] Tokens only; no one-off values
- [ ] No dead props, no unwired variants

## Rules

- A component earns its file: if it is used once and has no variants, inline it.
- Never ship a component gallery with fake data as the deliverable.
- Animation is a component behavior, not a decoration layer.
- Keep files under 666 lines; split by responsibility.

## Output contract

The component files, the state matrix, and the verification line (what was keyboard-tested, what was contrast-checked, what remains unverified).
