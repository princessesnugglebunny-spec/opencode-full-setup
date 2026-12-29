---
name: desiigna-design-system
description: Build and maintain a design system and brand identity for desiigna. Use for token architecture (primitive → semantic → component), brand voice and messaging, design-system libraries, slide decks, banners, social art, posters, icons and artifact recipes.
---

# desiigna-design-system

A design system is a set of decisions written down once and reused everywhere. This skill covers the decisions (tokens, brand) and the artifacts that carry them (systems, slides, banners, social, posters, icons).

## Token architecture

Three layers, always:

1. **Primitive** — raw values: `--ink-900: #141311`, `--space-4: 16px`, `--font-display: ...`.
2. **Semantic** — meaning: `--color-text: var(--ink-900)`, `--surface-page: var(--paper-100)`, `--space-section: var(--space-12)`.
3. **Component** — usage: `--button-bg: var(--color-accent)`, `--card-pad: var(--space-6)`.

Rules: components consume only component tokens; semantic tokens consume primitives; no raw hex in component code. Export as CSS custom properties and, when asked, DTCG JSON (`desiigna-design-intel --tokens dtcg`).

## Brand

`references/brand.md` covers voice, visual identity, messaging frameworks, asset management and consistency. Keep a `brand.json` per project (see this profile's own for the shape): name, slug, tagline, palette, type, voice in three adjectives.

## Artifacts

| Artifact | Reference |
|---|---|
| Full identity, logo, CIP, social photos, icons | `references/design.md` |
| Design-system docs, component specs, slide generation | `references/design-system.md` |
| Brand voice and assets | `references/brand.md` |
| Banners (social, ads, hero, print) | `references/banner.md` |
| HTML presentations with charts | `references/slides.md` |

## Library

- `library/design-systems/` — 199 brand design systems (`DESIGN.md`, `tokens.css`, `manifest.json`).
- `library/design-md/` — 18 real product `DESIGN.md` references.
- `library/examples/` — 26 remixable example artifacts.
- `library/prompts/` — prompt recipes for common artifacts.

Every system in the library is an artifact of the `Artifact` type with a `style` field; meta systems (`application`, `artistic`, `agentic`, …) carry `meta: true` and are used as directions, not as brands.

## Workflow

1. Brief and direction sentence.
2. Tokens: primitives → semantics → components; write them to files.
3. Type and color decisions, with the reasoning from `desiigna-design-intel`.
4. Build one artifact that proves the system (a page, a slide, a card).
5. Run `desiigna-slop-filter`.
6. Document: a short `DESIGN.md` (principles, tokens, components, do/don't).

## Rules

- One system per project; variations are themes, not new systems.
- A token that is used once is not a token; inline it.
- Numbers are decisions: state the scale (4-based, 8-based) and keep it.
- Slides and banners are not posters: respect the medium's safe area and reading distance.

## Output contract

Token files, the artifact, and a `DESIGN.md` summary. State what is systemized and what is still ad hoc.
