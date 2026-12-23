---
status: design review; not approved
project: Case Clicker
---
# Carbon Rail R3: Foundry × Concourse
Design-only review. No Roblox Studio or production UI changes.

| Option | Rail base transparency | Wallet base transparency | Construction |
|---|---:|---:|---|
| A · Slip Rail | 72% | 72% | Floating enamel keys, individual smoked type strips and a broad vertical plunger |
| B · Latchline | 57% | 57% | Matte shutter bodies, stout color paddles, straight DIN lettering and a separate moving jade trigger |
| C · Ticket Deck | 43% | 43% | Clean continuous spine with colored index rules, small saturated glyphs and a ticket-punch primary |

Opacity numbers are for the base paint, before overlays. Text backing is intentionally denser and no blur is used. Values are right-aligned in fixed-width lanes; color differentiates currencies, not state by itself. RAP is a value, not spendable currency. C borrows the small colored top rules in historical footage. B borrows the part separation of Foundry Latch while thinning the structure. A emphasizes color separated from type like a playable arcade control, without using Color Cartridge’s cream strip. All show eight destinations.

Recommended direction to evaluate first: B geometry with A’s lighter shell. Keep the local text backings and the more recognizable saturated pictograms. That blend is a recommendation, not an already rendered fourth variation.

## Review assets
- [[Carbon Rail Hybrid - Desktop.png]]
- [[Carbon Rail Hybrid - Portrait.png]]
- [[Carbon Rail Hybrid - Landscape.png]]
- [[Carbon Rail Hybrid - Closeup.png]]
- [[Carbon Rail Hybrid - Motion.gif]]
- 27 full-size JPEGs, nine draft SVG overlays, editable geometry JSON and the scratch renderer are next to this note. SVG text import fidelity varies; the local actual control layers and source geometry are retained.
- Every layout uses the same scene crop within its aspect + lighting row. Sources: Build 11 Release-Ridge.jpg (open daylight), Release-Moonhollow.jpg (crystal glare), Release-Reedglass.jpg (underwater shadow). These are different actual environments, not a controlled time-of-day run. Screenshot composition, not live Studio behavior.
- The archived proofs sample the proposed resting text glyph footprints against the true composited colors (minimum 9.31:1 for the tested captures; flat white stress composite 8.37:1). The audit checks rendered local font glyphs, not accessibility certification; it does not assert icon contrast, phone hardware, Studio font equivalence or all possible scenes. Mobile buttons have 55px high design boxes; phone movement/jump and native device insets still need testing.
- Early QA caught the green key’s desktop label escaping its face and a marketplace label reading below target on white; both were revised. Artist review notes recommended text-local backing, banking only confirmed credits, and true workload-appropriate parallelism.
- Related original references: [2017 top color rules](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=100s), [2017 colored navigation](https://www.youtube.com/watch?v=KLzD-mOMOC8&t=20s), [2020 inset dock](https://www.youtube.com/watch?v=qOP2v7PzVfI&t=470s), Concept A and Visual Contract v1.0. Applied critique/distill (one main action, no excess borders), layout (clear world area, 4×2 phone dock), typeset (steady digits and distinctive local outlines), and motion/readability audit. No original third-party art included.

## Motion fixture, not production
Hover lifts the face slightly. Slip Rail shifts the raised cap, Latchline retracts its puck into the shutter, Ticket Deck compresses into the notch. Rest hover press credit sequence rolls 10,000 → 10,004 → 10,007 → 10,009 → 10,010 in short samples, with a local +10 tag and a compact Cases menu rising undimmed from its anchor. RAP/Tix stay fixed. For a later implementation, keep hitboxes stable, coalesce fast confirmed totals, hide stale +10 popups, support reduced motion via immediate state, never speculate purchases or change production economy.

## Tools and limits
Native GPT Image explored three small mechanical key silhouettes before hand-authoring the geometry; image model version not exposed. Three native researchers: GPT-6.3 Astra was requested at Persistent for visibility and Ultra for motion and QA; backend model/effort not independently attested. The Starter Figma MCP surfaced its plan call limit on readback; no new Figma page or Figma AI credits were used. Existing private [R2 file](https://example.com/private-link-removed) stays unchanged. SVGs and geometry preserve a portable handoff without upgrading or switching workspaces.

Build 11 untouched. No uploads to Roblox, external paid calls or release.

