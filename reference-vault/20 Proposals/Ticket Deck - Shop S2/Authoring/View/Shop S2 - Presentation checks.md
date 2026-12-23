# Shop S2 · presentation checks

**Status:** Local mock-only revision. This note covers Shop presentation and detached layout checks only. The integrated Studio footage, Custom Tag color controls, art readback and sold-receipt checks are separate evidence.

## Changes and intent

- The S1 desktop reference ([[Shop S1 - Independent design review]]) made six equal green price boxes look like live purchase actions. S2 treats the price as text, uses a compact **Preview** link with a drawn chevron, and gives only the lead ticket a mint Preview button. Any point on a product opens its local preview. No price is described as a past charge. The proposed regular amount appears on the confirmation, not as a crossed-out sale claim.
- Keep the four tabs, pastel index and white I4 paper. Skip Animation uses a pale blue perforated stub beside the dimensional fast-forward ticket. The near-black stock uses light graphite facets, leaving the violet gemstone distinct. VIP gets a warm gold print and a timed foil pass. Source Sans handles dense price/benefit copy; Oswald carries the title. The active tab has a short printed marker in addition to its color.
- A 7.2-second cycle offsets the three reflections rather than flashing the whole panel. Off-screen and reduced-motion effects are hidden. Buttons lift only content on hover and retain their stationary hit target. The Shop stops its single animation listener on close. Scroll position survives a preview/back round trip.
- The old S1 portrait layout spent two lines saying the same thing. A shared title/status strip now frees that area for icons. Short landscape can use two product columns or side-by-side boosts; tighter sizes use full-width rows. The mock checkout shrinks the outside sheet itself (up to 498 logical units wide), not just the controls. The two bottom actions stay accessible together. The top-right player-list lane remains reserved in short landscape.
- A local **Owned** check replaces the mock price, with **View pass** or **Edit tag** underneath. Boosts show one live timer while on the page, instead of freezing an outdated copy in the confirmation hint. Redeem Codes uses in-place reward art, color and text for valid, previewed, previously tried, and invalid states. Partial matches to PIER and BLOOM do not flash errors. The user never receives cosmetics, currency, purchase prompts or real odds from these controls.

## Detached evidence

The test runs the S2 view with the S1 mock model and the original tag editor, synthetic event/instance/art doubles and a deliberately broken dock mutation. This isolates the presentation transform before other workers’ integrations. Run `python3 -B test.py` in the original scratch layout using the S1 model/spec and pinned empty simulator. The original S1 UI source, logic and controller fixture are read, never changed.

- 38 safe canvas sizes, including 320×462, 480×264, 749×331, 389×704, 1223×559 and 3840×2100, at 90%, 100% and 115%: 114 combinations. 6,498 synthetic actions; 6,612 layout traversals; 373,747 assertions. All passed. The broken dock mutation failed as expected.
- 570 inspected pass confirmation layouts needed no body scroll. All 114 code views also fit their logical viewports. The fixture checked 1,482 product/price pairs, the Preview labels and all six ownership states. It verified independent highlight timing and reduced motion, no stale extension time, invalid/redeemed/used demo codes, drag guard, local ownership gating, cancel, double-confirm, expiry and close cleanup.
- These counts are not device or frame-rate results. Headless tests do not establish raster fidelity, actual typography, physical touch, native overlays, keyboard occlusion or sound. Use Studio captures to assess those separately.

This does not change R1, the Visual Contract or the existing policy gates. Product perks remain illustrative.

