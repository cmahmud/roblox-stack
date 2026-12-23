# I3 · Controls and type

## What stayed
[[V8 06m25.000s Collection.png]] shows square rare-color wells, fine gutters, a dark centered name, a large item, then value and quantity. Preserve that order, the faceted paper, and the blue / charcoal / coral footer. Keep the owner's 9–10 columns on desktop rather than copying the six on this 640 × 360 video. Item selection must not reassign those footer controls. [[V7 05m16.000s Local actions.png]] and [[V8 06m29.000s Contextual actions.png]] support that decision.

## What changed
- **Type.** I2 could clip the second word of several long names. I3 measures the actual Source Sans Bold string at each gallery size, first attempting one readable line, then wrapping on whitespace. The result is cached by name for the current layout. The remaining well is for the preview; the lower value and count keep fixed baselines.
- **Chrome.** Square art wells remain square. Search, focus indication, compact keys and menu edges use 4–6 px radii and lighter outlines. A three-layer local shadow places only the inventory and active popup above their surroundings. No external textures. Studio A/B identified an intermittent blank-thumbnail regression with shape/stroke decorators attached to the paper content host. Moving edge and rounding onto a separate shell below the content keeps viewport ancestors rectangular; the live A/B restored every preview immediately.
- **Filter.** One checked state, eight stock-color samples and a thin separator replace the wall of solid buttons. On wide panels, show status choices left and rarities right. On narrower panels, stack the groups with a vertically scrolling body. The search field, active filter and overall RAP stay distinct.
- **Footer.** Keep six desktop sorts visible, with explicit drawn price arrows, an unmistakable current sort and separate selection shortcuts. On compact screens, sort choices live in a picker. Header and footer hit boxes are larger than the visible controls on touch.
- **Interaction.** Tap feedback begins at 55 ms, hover at 100 ms and release at 150 ms. Both platform and in-app reduced motion remove travel and tweening while preserving the state change.
- **Scope.** No production items, economy, persistence, purchase logic, uploads, or Trading. All transaction checks are local mock interactions.

## Additional detached control evidence
Integrated client SHA-256: `c3da9ffb060575b2bca428326e24b0eaa9947a3224418675451bbcbbb53a7eb1`. In 31 touch sizes × 90%, 100% and 115%, the extended checks covered 930 control-response sequences and 3,328 visible name/preview bindings. All checked search, clear, filter, close and footer touch targets had a minimum dimension of 48 px. All eight rarity swatches and one current state were present; the last option remained reachable. These are detached geometry and event checks only. The detached harness lacks TextService, so de-duplicated name binding and box fit do not prove rendered text fit or legibility. Inspect rendered labels, clipping and sound in Studio independently.

Replay: use the matching I3 detached QA runner with the supplied `extended.luau` beside its test inputs and named cases `Extended-1 Extended-2 Extended-3`. Results: `I3Extended-1.json`, `I3Extended-2.json`, `I3Extended-3.json`.
