# Browser preview

How to see a design while building it, and what to check in a real browser.

## Open it

- Static: `python3 -m http.server 8000` in the project root, then `http://localhost:8000`.
- Framework: the project's dev server (`npm run dev`, etc.); note the URL.
- Single file: open the file directly or serve it if it uses modules/fetch.

## What to check in the browser

- Devtools responsive widths: 320, 390, 768, 1024, 1440, 1920.
- Overflow: `document.documentElement.scrollWidth > innerWidth` at each width.
- Contrast: inspect computed colors per element, or use the contrast script on the pairs.
- Focus: Tab through; `:focus-visible` visible at each stop.
- Console: zero errors, zero 404s.
- Network: font and image weights, layout shift (CLS).
- Reduced motion: emulate `prefers-reduced-motion: reduce`.
- Dark mode: emulate both schemes.

## Screenshots

Full-page capture at 1440 and 390 for the record, in `.desiigna/shots/`. Use the browser's device emulation; do not fake a phone by resizing text only.

## Notes

Browser automation is optional in desiigna. If no headless browser is available, use devtools manually and report what was checked. Never claim a browser check that was not run.
