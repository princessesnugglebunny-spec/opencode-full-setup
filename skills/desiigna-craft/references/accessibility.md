# Accessibility

Not a phase, not a checklist at the end: a construction constraint.

## Structure

- Landmarks: `header`, `nav`, `main`, `footer`, each named when repeated.
- Headings in order, one `h1` per page, no skipped levels for styling.
- Lists for lists, `table` for tabular data with a caption, `button` for actions, `a` for navigation.
- Language attribute set; `dir` for RTL.

## Keyboard

- Everything operable by keyboard, in a logical order.
- Visible focus at every stop; never `outline: none` without a replacement.
- No traps except intentional ones (dialog) with a documented escape.
- Skip link to main content.
- Modals: focus moves in, is trapped, returns to the trigger on close.

## Names and states

- Every control has an accessible name (label, `aria-label`, or text).
- Errors are announced and tied to the field (`aria-describedby`), never color-only.
- Busy actions use `aria-disabled` + live status, not `disabled` (which loses focus).
- Dynamic regions: `role="status"` polite; `alert` only for urgent errors.

## Visual

- Contrast 4.5:1 / 3:1; test both themes.
- Text survives 200% zoom and 320px width without loss.
- `prefers-reduced-motion` honored.
- No flashing > 3 times per second.

## Forms

Labels above fields, hints before errors, one error per field, submit feedback announced. Autofill attributes set (`autocomplete="email"` etc.).

## Testing

Manual keyboard walk + contrast script + zoom + screen-reader spot check (voiceover/nvda/orca) when available. Report what was tested and what was not.
