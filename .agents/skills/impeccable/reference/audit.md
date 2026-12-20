# Stylo visual and implementation audit

This is an existing React/Vite booking product. Treat the root DESIGN.md Stylo override as authoritative.

## Audit targets
- Entry and mode selection: `website/src/App.tsx` / `ModeGate`.
- Client discovery, booking, favorites, and appointment list.
- Professional overview, agenda, customer list, and services.
- Shared surfaces: `website/src/index.css`, Card, BentoGrid, Dialog, Button, and form controls.

## Product-specific invariants
- Preserve all Spanish text exactly.
- Preserve the S. monogram, Stylo name, charcoal canvas, champagne accent, client/professional mode split, and logout-only mode switching.
- Preserve every existing interaction, responsive navigation, booking dialog, tables, and demo-data labels.
- Do not add dependencies for decorative effects.

## AI-pattern checks
Flag and remove unearned purple/blue gradients, decorative glow, glass blur, generic font stacks, nested cards, repeated icon-tile cards, gratuitous badges, fake metrics, and uniform card grids. Do not flag a pattern merely because it is familiar; verify whether it serves the task.

## Required verification
- Build with `npm run build` from `website/`.
- Inspect 390px and desktop layouts.
- Check keyboard focus, contrast, touch targets, reduced motion, and console errors.
- If the Impeccable detector or a real browser is unavailable, explicitly label the scan as manual/source-only.
