---
name: desiigna-design-intel
description: Searchable design intelligence for desiigna. Use when choosing a visual style, product palette, font pairing, UX rule, icon set, GSAP motion preset, chart type or stack idiom, or when generating a complete design system (tokens in DTCG or CSS) for a new project.
---

# desiigna-design-intel

A local, offline knowledge base with a BM25 search engine. No network, no key, Python stdlib only.

## Data

| Domain | File | Contents |
|---|---|---|
| `style` | `data/styles.csv` | 80 searchable UI styles (51 active), with when to use, avoid, and keywords |
| `product` | `data/products.csv` | 194 product palettes and exact reasoning profiles |
| `color` | `data/colors.csv` | Palette families with hex values and use cases |
| `typography` | `data/typography.csv` | 74 font pairings with mood and scale guidance |
| `google-fonts` | `data/google-fonts.csv` | Font metadata and licenses |
| `ux` | `data/ux-guidelines.csv` | 141 UX guidelines |
| `icons` | `data/icons.csv` | 105 curated icons |
| `gsap` | `data/motion.csv` | 20 GSAP motion presets |
| `chart` | `data/charts.csv` | 25 chart types and when to use them |
| `landing` | `data/landing.csv` | Landing page patterns |
| `app-interface` | `data/app-interface.csv` | App screen patterns |
| `react` | `data/react-performance.csv` | React performance guidance |
| stacks | `data/stacks/` | 23 technology stack idioms |

## Search

```bash
python3 scripts/search.py "fintech dashboard"                 # auto-detect domain
python3 scripts/search.py "editorial serif" --domain typography --max-results 5
python3 scripts/search.py "form validation" --domain ux
python3 scripts/search.py "animation" --stack nextjs           # stack-specific idioms
```

Read `references/pro-rules.md` for how to interpret the results and `references/quick-reference.md` for a cheat sheet.

## Generate a design system

```bash
python3 scripts/search.py "wellness studio" --design-system -p "Studio"
python3 scripts/search.py "wellness studio" --design-system --tokens dtcg
python3 scripts/search.py "wellness studio" --design-system --tokens css
python3 scripts/search.py "wellness studio" --design-system --variance 8 --motion 9 --density 7
python3 scripts/search.py "wellness studio" --design-system --persist --output-dir "<project>" --page dashboard
```

Dials: `variance` (1 centered/minimal → 10 bold/asymmetric), `motion` (1 subtle → 10 complex, attaches a GSAP snippet), `density` (1 spacious → 10 dashboard-dense). `--persist` writes `design-system/<project>/MASTER.md` (plus page overrides), and token files with `--tokens`.

## Workflow

1. Search the product type and the style first; read the top 2–3 results, not just the first.
2. Search typography and color next; commit to one pair and one palette family.
3. Pull the UX guidelines for the specific screens you are building.
4. If the project has no system yet, generate one (`--design-system`) and persist it.
5. Hand the tokens to `desiigna-design-system` for the full identity, and to `desiigna-components` for implementation.

## Rules

- Cite the data you used: "style: <name>, palette: <name>, type: <pair>".
- Search data is a starting point, not a decision. The brief wins over the database.
- Do not edit the CSVs to make a query return what you wanted; query better.
- `scripts/validate_data.py` checks the data files; run it after any data change.

## Output contract

The chosen style/palette/type with their source rows, the UX rules that apply, and the generated tokens if any.
