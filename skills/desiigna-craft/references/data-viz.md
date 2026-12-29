# Data visualization

A chart is an argument: the title states the claim, the marks are the evidence, the axis is the honesty.

## Choose by question

| Question | Chart |
|---|---|
| Compare categories | Bar (horizontal for long labels) |
| Change over time | Line (many series) or area (one part-to-whole) |
| Distribution | Histogram, violin, strip |
| Relationship | Scatter, with a trend only if it is real |
| Part to whole | Stacked bar; pie only for ≤5 slices |
| Flow | Sankey |
| Ranking | Sorted bar, not a table of numbers |

## Rules

- Start bars at zero. Lines may not.
- One y-axis. Two axes are a lie unless labeled as two panels.
- Sort by value unless the category has an inherent order.
- Label directly instead of a legend when possible.
- Fewer colors than you think; one accent for the thing that matters.
- Gridlines light, axis text smaller than the smallest label, units stated.
- Annotate the one point that carries the story.
- No 3D, no shadows, no gradient fills on data marks.
- Missing data is shown, not interpolated silently.

## Accessibility

- Do not encode by color alone: direct labels, patterns, or shape.
- Contrast for marks ≥ 3:1 against background.
- A table alternative for every chart.

## Implementation

Use the project's chart library if any (Chart.js, Recharts, D3, matplotlib). Keep data separate from rendering, format numbers per locale, and make the chart responsive with a fixed aspect ratio to avoid layout shift.

## Checklist

- [ ] Claim in the title
- [ ] Correct chart for the question
- [ ] Zero baseline where required
- [ ] Direct labels, one accent
- [ ] Annotated story point
- [ ] Table alternative
- [ ] Responsive, no layout shift
