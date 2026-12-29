# UI playbook

Distilled interface lessons: one rule per line, grouped by the skill that owns it.

## apple-design
- **Fade the edges of scrollable lists** — Use a mask-image fade to show where a scrollable list continues. (`fade-scroll-edges`)
- **Use matching enter and exit animations** — Use matching enter and exit animations so a surface feels connected. (`enter-and-exit-on-the-same-path`)

## baseline-ui
- **Balance heading text for easier reading** — Use text-balance for headings and text-pretty for body copy. (`use-text-balance`)
- **Align numbers with tabular-nums** — Use tabular-nums to align numbers in tables and data-heavy UI. (`use-tabular-nums-for-data`)
- **Match loading skeletons to real content** — Match loading skeletons to the content they replace, and skip spinners when possible. (`use-structural-skeletons`)
- **Limit each view to one accent color** — Use one accent per view. Keep secondary actions neutral. (`limit-accent-color-usage`)
- **Show form errors next to each field** — Put each validation error directly below its field. (`show-errors-beside-fields`)
- **Give empty states one clear action** — Give an empty state one clear action, not just an explanation. (`give-empty-states-one-action`)
- **Avoid glow effects on primary buttons** — Avoid glow effects on primary buttons; use contrast and spacing instead. (`avoid-glow-primary-actions`)
- **Confirm destructive actions before they run** — Ask for confirmation before deleting data or taking an irreversible action. (`confirm-destructive-actions`)

## better-accessibility
- **Use 44px touch targets for accessibility** — Give buttons and controls a touch target of at least 44 by 44px. (`use-large-touch-targets`)
- **Improve contrast for muted text** — Give muted text enough color contrast to stay easy to read. (`keep-secondary-text-readable`)
- **Add visible keyboard focus rings** — Use :focus-visible to keep keyboard focus clear and visible. (`show-visible-focus-rings`)
- **Never use color alone for status** — Add text or an icon so status is never shown by color alone. (`pair-status-with-labels`)

## better-colors
- **Reserve brand colors for links and actions** — Keep headings neutral. Use the brand color for links and actions. (`reserve-brand-color-for-links`)

## better-layout
- **Prevent layout shifts with aspect ratio** — Set aspect-ratio so nearby content does not jump while an image loads. (`reserve-space-with-aspect-ratio`)
- **Group content with spacing, not dividers** — Use spacing to group related content before adding divider lines. (`group-with-space-not-lines`)
- **Preview the next item in scroll lists** — Show 16 to 32px of the next item to make horizontal scrolling clear. (`peek-the-next-scroll-item`)
- **Add space between nearby controls** — Leave about 12px between nearby bordered controls. (`give-targets-breathing-room`)
- **Keep full-width buttons inside page margins** — Keep full-width buttons inside the page margins, not edge to edge. (`inset-primary-actions`)

## better-typography
- **Truncate long titles in small spaces** — Use line-clamp or truncate when space is tight. (`clamp-overflowing-titles`)
- **Keep body text lines easy to read** — Keep text lines between 60 and 75 characters for easier reading. (`cap-line-length`)
- **Use sentence case for UI labels** — Write labels in sentence case, not all caps. (`use-sentence-case-labels`)
- **Use tighter line height for headings** — Use a line height near 1.1 for short headings. (`tighten-heading-line-height`)
- **Adjust letter spacing for large text** — Large display text often needs slightly tighter letter spacing. (`tune-tracking-by-size`)
- **Fade overflowing text instead of clipping it** — Fade long labels instead of cutting them off with a hard ellipsis. (`fade-truncated-text`)

## better-ui
- **Match border radius on nested elements** — Set the nested element's radius to the parent's radius minus its padding.  Formula: inner radius = outer radius - padding (`use-concentric-border-radius`)
- **Use neutral borders around images** — Use a thin neutral outline instead of a tinted ring. (`outline-images-neutrally`)
- **Use shadows to show visual depth** — Use shadows to show depth. Use borders to show structure. (`use-shadow-for-elevation`)
- **Align icons by eye for better balance** — Nudge icons when geometric centering does not look visually balanced. (`align-icons-optically`)
- **Match icon stroke weight to text** — Use a 2px stroke beside semibold text and a 1.5px stroke beside regular text. (`match-icon-stroke-weight`)
- **Use outline icons for default states** — Use outline icons by default. Use a fill for the active state. (`use-outline-icons-by-default`)
- **Animate icon state changes smoothly** — Cross-fade changing icons with opacity, scale, and blur for smoother feedback. (`animate-icon-state-changes`)
- **Stagger hero animations on first load** — Stagger hero animations by about 100ms on first load, not during routine interactions. (`stagger-infrequent-entrances`)
- **Keep exit animations short and subtle** — Keep exit animations short with a small translateY movement. (`keep-exits-subtle`)
- **Use interruptible CSS transitions** — Use CSS transitions for interactive open and close states. (`use-interruptible-transitions`)
- **Avoid repeated animations in routine UI** — Animate first-load entrances, but keep repeated actions like tab switches instant. (`restrain-high-frequency-motion`)

## emil-design-eng
- **Add scale feedback to pressed buttons** — Add subtle press feedback with :active and a scale near 0.96. (`add-scale-on-press`)
- **Animate popovers from their trigger** — Animate each popover from the control that opened it. (`anchor-popovers-to-triggers`)
- **Avoid scale-zero entrance animations** — Start entrance animations near 95% size instead of scaling up from zero. (`avoid-entering-from-scale-zero`)
- **Use ease-out for entrance animations** — Use ease-out for entrances. ease-in feels slow when something opens. (`use-ease-out-on-enter`)
- **Show nearby tooltips faster** — Show nearby tooltips faster after the first tooltip opens. (`warm-toolbar-tooltips`)
- **Use ease-out instead of springs for feedback** — Use ease-out for toggles and toasts because springs can wobble. (`use-ease-not-spring-for-feedback`)
- **Fade menus out when they close** — Close menus with a short fade. Do not move them far off screen. (`fade-menus-out`)
- **Soften label changes with a short blur** — Add a short blur when labels change to avoid a distracting visual flash. (`blur-imperfect-label-morphs`)

## fixing-accessibility
- **Add visible labels to every form field** — Use a visible label. Do not use placeholder text as the only label. (`label-every-form-field`)

## fixing-motion-performance
- **Use solid modal backdrops instead of blur** — Use a solid modal backdrop instead of blur to avoid expensive full-screen rendering. (`use-solid-modal-scrims`)
