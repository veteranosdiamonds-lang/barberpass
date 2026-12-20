# Stylo — Awwwards & Motion Audit

**Audited:** 2026-12-19  
**Scope:** public landing page and current React implementation  
**Status:** preliminary self-assessment, not an official Awwwards jury result

## Awwwards estimate

| Category | Weight | Score | Weighted contribution |
|---|---:|---:|---:|
| Design | 40% | 7.5/10 | 3.00 |
| Usability | 30% | 6.4/10 | 1.92 |
| Creativity | 20% | 7.3/10 | 1.46 |
| Content | 10% | 4.6/10 | 0.46 |
| **Estimated total** | **100%** |  | **6.84/10** |

### Rationale

- **Design — 7.5:** strong charcoal/champagne identity, Manrope + Playfair Display pairing, deliberate editorial hierarchy, and custom-styled UI primitives. Inner application views are less distinctive than the landing page.
- **Usability — 6.4:** desktop navigation and both entry CTAs work. The live browser audit observed one transient anchor/scroll mismatch. The entry CTAs currently open demonstration workspaces directly; there is no visible sign-in/registration flow. Mobile viewport, keyboard scrolling, and reduced-motion behavior could not be fully exercised in the browser audit.
- **Creativity — 7.3:** the scroll-reactive gold knot, restrained shader treatment, GSAP hero choreography, and section reveals create a recognizable visual signature. The 3D object is intentionally restrained rather than a full-screen scene.
- **Content — 4.6:** the copy has a consistent voice, but the public showcase still uses stock Unsplash photography and explicitly illustrative barber names, locations, and ratings. Real business content and original/licensed photography are the largest content gap.

## Five high-leverage improvements applied in code

1. **A coherent GSAP scroll spine.** GSAP timelines choreograph the hero; ScrollTrigger reveals sections, adds a restrained hero parallax, and counts dashboard figures when they enter view. Section travel and durations were reduced to short, low-distance transitions.
2. **Lenis and anchor synchronization.** Lenis is driven by the GSAP ticker and updates ScrollTrigger. Native anchor handling is enabled, and the “Entrar” CTA is now a semantic anchor rather than a competing scrollIntoView() call.
3. **Motion used selectively.** Motion handles page/view transitions and gentle spring entrances/hover on barber cards. Duplicate CSS + Motion card lift was removed. Dialogs now use short, branded enter/exit transitions.
4. **Mobile and reduced-motion performance.** Three.js and Paper Shaders are dynamically loaded only on desktop when reduced motion is not requested. The 3D renderer is capped at DPR 1.5 and pauses when offscreen. Mobile, unsupported WebGL, and reduced-motion users receive a static branded fallback. The hero gradient animates with transforms instead of repainting background-position.
5. **A configured, branded shadcn/ui foundation.** Added components.json, Vite/TypeScript aliases, the Tailwind animation plugin, and custom Stylo tokens. Button, Input, Card, Dialog, and Table remain tailored to the charcoal/champagne theme. Lucide icons share a 1.7px stroke and brand color.

## Motion audit: what was excessive or needed correction

- **Removed:** duplicate card hover lifts (CSS and Motion were moving the same card independently).
- **Reduced:** scroll reveal travel to 18px and section reveal duration to 560ms; hero parallax and 3D rotation were softened.
- **Replaced:** continuously animated background-position with a compositor-friendly transform on the hero atmosphere.
- **Changed:** permanent 3D rendering now pauses when the object leaves the viewport; Three.js and Paper Shaders no longer need to load on mobile or for reduced-motion users.
- **Preserved:** the long ambient hero gradient, the single liquid-metal CTA treatment, and the one scroll-reactive 3D object because they support the visual identity rather than repeating across every component.

## Browser verification and limitations

A desktop browser run confirmed that the landing page renders without a blank screen or visible broken sections; the nav anchors and both hero CTAs opened their intended demonstration workspaces. The audit observed one temporary hash/scroll mismatch before the Lenis anchor adjustment.

The browser environment could not emulate a 390px viewport, toggle prefers-reduced-motion, expose the developer console, or provide a continuous scroll trace. No Lighthouse/Core Web Vitals or sustained 60fps measurement was available. Therefore, this report does not claim measured 60fps, mobile excellence, LCP, CLS, or INP.

## Remaining highest-value work

- Replace illustrative barber listings and stock images with verified business information and original/licensed photography.
- Add the intended authentication/registration journey before treating the demo workspaces as production entry points.
- Complete a real-device mobile and reduced-motion pass, then capture Lighthouse and throttled performance traces.
