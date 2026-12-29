# Critique

A critique is evidence, not opinion. It answers: does this artifact do its job, and where does it fail?

## Method

1. **Brief**: restate what the artifact is for, in one line. If the brief is missing, say so and critique against the inferred one.
2. **First ten seconds**: where did the eye go? Where should it have gone? The gap is the first finding.
3. **Layers**, each scored 1–5 with one sentence of evidence:
   - hierarchy · typography · space · color · content/copy · states · accessibility · originality · craft
4. **Defects** in severity order, with `file:line` when code is available. Each defect: what, why it matters, smallest fix.
5. **Strengths**: what works and must survive the fix. A critique with no strengths is a rant.
6. **Verdict**: ship · revise · redirect (with the new direction sentence).

## Rules

- Look at the artifact before speaking. No artifact, no critique.
- Specific beats general: "h1 32/700 and h2 30/700 make neither win" beats "hierarchy weak".
- Accessibility outranks aesthetics in severity.
- Judge against the brief, not your taste. State when you switch.
- Offer the fix only when asked to fix; a critique can stand alone.
- Never inflate: a 3 is a 3.

## Template

```text
CRITIQUE: <artifact> · <date>
BRIEF: <one line>
FIRST LOOK: eye went to <x>, should be <y>
SCORES: hierarchy 4 · type 3 · space 4 · color 3 · content 4 · states 2 · a11y 3 · originality 3 · craft 4
DEFECTS:
 1. <severity> <file:line> <what> -> <fix>
STRENGTHS: <list>
VERDICT: ship | revise | redirect (direction)
```
