# Shop S1 · visual and interaction review brief

**Scope:** This is a design review of the historical and Inventory I4 evidence plus an acceptance plan for Shop S1. It is not a Studio test result, a release decision or a monetization approval. All prices, perks, ownership, clocks, balances and code responses here are local examples.

## What to carry through

- [[06a Rebirth information - 8 - 06m54p000.png]] shows a readable center panel without obscuring the wallet, dock or map. It also tries to explain too much in a single paragraph. Give each product one plain-language benefit and move exceptions into the preview next to that product, not into fine print.
- [[06b Odds and amount controls - 8 - 09m04p500.png]] shows a compact white folded sheet, a color index, an emphasized amount and one green action. Keep that hierarchy; do not trace the assets or make six green checkout buttons compete for attention. [[V7 05m17.000s Sell amount.png]] and [[V8 08m35.522s Direct sale.png]] keep the previous selection visible behind a local action.
- The owner’s primary references are videos 6–9. The inspected frames do **not** establish an exact historical Shop layout. The comparison is about composition and interaction, not a claim that historical passes or prices matched S1.
- [[Inventory I4 - Review]] and its Studio evidence (desktop 23.800–28.067s; portrait 282.233–284.100s; landscape 376.800–378.700s) show compact rows of recognizable silhouettes, small colored controls, a warm geometric surface, dark condensed titles, and room for the world. The I4 client uses Oswald for heads, Source Sans for dense labels, dark ink #08141E, green #88E5A6 and muted copy #465765. Reuse that scale and edge treatment. One identifying pastel area per product is enough. Keep light ink on the black Unobtainables motif only.
- [DEC-004](../../10%20Decisions/DEC-004.md) distinguishes a chance from a guarantee. [DEC-011](../../10%20Decisions/DEC-011.md) is the source for VIP benefits. S1 previews the newer six-pass lineup as requested; it does not rewrite R1 or add a seventh profile product.

## Composition and copy

Organize the view around one decision at a time. Put “Preview only · No Robux spent” within sight of the action. Use “Launch concept” beside the price and “Proposed regular” beside the estimate. No crossed-out price, timer for a supposed deal, fake urgency, inferred discount, sales ranking or fake native payment prompt. Only a real elapsed **boost duration** counts down.

| Pass | Launch concept / proposed regular, Robux | Copy target | Art read at small size |
|---|---:|---|---|
| Skip Animation | 1,499 / 1,999 | Go straight to your reward. Open again without the reel. | Broad ticket with a cut-through fast-forward silhouette; make this the one featured illustration. |
| Unobtainables | 499 / 800 | Eligible cases can drop Unobtainables. No guaranteed drop. | Silver glint against faceted near-black stock. |
| VIP | 499 / 800 | Get the [VIP] tag, lounge access, R15 and animation packs. | A solid gold pass, not a second “sale” treatment. |
| Double Case-Bux | 249 / 400 | Preview twice the Case-Bux per click. | Two offset green notes. The click-only scope is a mock assumption. |
| Radio | 249 / 400 | Preview an in-game radio with selectable stations. | Recognizable speaker and tuned dial. No live audio library implied. |
| Custom Tag | 249 / 400 | Requires VIP. Change your tag text, color or chroma. | A tag sample, not a second VIP crest. Allow preview before ownership; applying the local sample needs both. |

For Boosts, put the time and price on the same row: “15 min · 15 Robux” and “30 min · 25 Robux”. Explain “Adds time, not another multiplier.” For Case-Bux, use five distinct silhouettes at 19, 49, 99, 249 and 499 Robux. Mark sample amounts as examples before preview; the wallet should never move. In Redeem Codes, keep the demo code, input, reward, and inline error or success in one reading column. A successful preview should say what was previewed, not “added to inventory.”

## Responsive behavior to verify

- Wide: leave the centered Case-Bux and Tix wallet and bottom navigation visible where they fit. Make the selected product and benefit primary and the price secondary. Do not use a full-width store banner. A small selected marker plus text is better than color alone.
- Portrait: show one catalog or detail surface at a time if two columns would squeeze the benefit, with a clear way back that retains the selected row and scroll. “Passes / Boosts / Case-Bux / Codes” can replace long tab names when the full section title is still accessible.
- Short landscape: reserve native insets and touch corners before sizing the shop. Let content scroll instead of squeezing type. The current section, dialog close, cancellation and primary action must remain reachable with the keyboard open. Aim for 44–48 px touch targets; ignore taps on drag release.
- Match I4 button feedback: slight press, a single short success cue, no cover-all glow or constantly spinning hero. Reduced motion keeps the sample color legible, stops chroma cycling and any looping shine, and does not hide state. No hidden-page audio or continuing effects.
- Inspect 1223×559, 389×704 and 749×331 **safe** areas to compare against I4, plus a smaller phone, tablet and a wide desktop; test 90%, 100% and 115% scale and rotations while input or preview is open. Distinguish computed fit, emulator interaction and physical-device results.

## Interaction checks before sign-off

1. Select each pass. Confirm price, benefit and art stay paired. Cancel without change. Double-tap a confirm; one sample ownership change, no re-prompt. Reopen the Shop: owned state lasts this session only. Verify a normal pass preview has no effect on actual Cases, RAP, tags, click income or audio permissions.
2. Go to Custom Tag before VIP. The requirement is visible, preview is harmless and applying is blocked. Simulate VIP only, then both. Try 1 and 12 characters, 13, spaces, brackets, markup, and color selection. Chroma stays inside the sample. Cancel changes and reopen.
3. Confirm +15 minutes, close the tab, wait ten seconds, then add +30. Expect about **44:50**, still **2×**, not 4× or a restored 45:00. Preview and cancel another extension. Check the one-hour display crossing 59:59 and the expired state. Never count wall time spent in a confirmation twice.
4. Check all five packs and the unchanged wallet. Try a blank code, invalid text, the spaced lowercase “ pier ”, repeat in uppercase, then BLOOM. Confirm each feedback message stays by its field, only one success occurs per sample, and the result names the right example.
5. Dismiss an in-flight dialog, change tabs, reopen and rotate. Never commit a stale receipt or send taps through to the world, wallet or dock. Check sound off and reduced motion independently. Capture desktop and both mobile orientations with actual Play-mode interaction; audio-track presence alone does not prove audible button cues.

**Highest-risk failures:** A mock being mistaken for a real charge, a guaranteed drop claim, a prerequisite visible only after the player tries to confirm, a partially obscured confirmation, or a receipt that survives a product change. Correct these before adding any polish.
