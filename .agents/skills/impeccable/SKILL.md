---
name: impeccable
description: "Use when designing, redesigning, critiquing, auditing, polishing, simplifying, hardening, animating, or improving frontend interfaces. Covers hierarchy, layout, typography, color, motion, accessibility, responsive behavior, and design systems."
metadata:
  version: 4.13.16
---

# Impeccable

Use the upstream Impeccable design vocabulary to produce distinctive, production-grade interfaces and remove generic AI-generated patterns.

## Project context
- Read the root `DESIGN.md` before UI work. Stylo's charcoal/champagne brand override is authoritative.
- Preserve all existing Spanish copy, the S. monogram, logo, product data, client/professional modes, and behavior unless the user explicitly authorizes changes.
- Refine the existing product rather than replacing it with a generic template.
- For a full visual review, inspect the source and rendered page at desktop and mobile sizes. Separate deterministic detector results from human visual judgment.

## Commands
Use the upstream command vocabulary where the local Impeccable engine is available:
- `init`: capture product context in PRODUCT.md.
- `document`: capture the visual system in DESIGN.md.
- `critique`: review hierarchy, usability, and design specificity.
- `audit`: inspect accessibility, performance, theming, and responsive behavior.
- `distill`: remove unnecessary visual complexity.
- `typeset`: improve typography and hierarchy.
- `layout`: improve spacing and composition.
- `polish`: final refinement and verification.

## Quality rules
- No purple-to-blue gradients or decorative glow.
- No nested cards or repeated icon-tile/heading/paragraph card grids as a default layout.
- Avoid interchangeable SaaS typography; choose a deliberate display/body pairing suited to the brand.
- Prefer photography, editorial hierarchy, purposeful negative space, and restrained surfaces.
- Use consistent tokens, visible focus states, accessible contrast, and responsive touch targets.
- Preserve every existing text string verbatim when the request says not to change copy.
- Never remove real functionality to simplify visuals.

## Verification
Run the project's production build after edits. If the Impeccable engine or browser automation is unavailable, say so and perform a clearly labeled manual source audit; do not claim that the deterministic detector or rendered browser review ran.
