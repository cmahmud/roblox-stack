# Rivetline R5 · Register evidence

**UI-only selector.** No charge, inventory, saving, publishing, or entitlement logic. The register reads the mock wallet and shows either an explicit Case-Bux price or shortfall. The selected model remains a locally authored 3D preview. Authored screenshots remain the authority on appearance, not these measurements.

## What changed and why

- [[01 HUD, typography and case selection]]: source 1 at 02:05 and source 5 at 02:49 use a light, narrow list above Cases with a miniature container, a colored name and its price. The R5 flyout anchors its **list** over the Cases key, not the whole list-plus-art rectangle. Names stay in Antique, prices regain parentheses, warm paper uses seven deeper chromatic inks, and a narrow selection bar gives a non-color cue. The selected case's name shares the header with the list title to recover space for the actual model.
- Source 8 at 09:04.5 shows the relation between price, odds and one strong action. Here the mock balance stays beside the price, with a compact two-line Open control where horizontal space runs out. The seven-item sample odds remain one step away. No historical image or script was used as game content.
- [[07 Rivetline R4 critique]]: the R4 mobile resting examples cut through Mythical and Epic. The R5 register chooses whole visible rows, shifts the selected row into view after rotation and waits for finger release and native inertia before snapping. The top inset on short touch layouts leaves room for the upper-right player list. Normal landscape now fits simultaneous browsing and a 3D case. Only the shortest narrow sizes need a Preview/List switch.
- On a cold model switch, even when the 3D viewport is absent (Odds or compact list), Open remains disabled with a preparation label until matching model data or an explicit rejection. A stale model for another tier is never enough. A failed load can still use the existing labeled native fallback.

## Measured selector fixture

| Safe canvas, 100% setting | Panel | Resting rows | Layout |
|---|---:|---:|---|
| 1279×662 desktop and larger | 580×398 | 7 × 42 | Side by side |
| 1094×559 desktop | 580×398 | 7 × 42 | Side by side |
| 767×964 / 1023×709 tablet | 580×440 | 7 × 48 | Side by side |
| 389×704 phone portrait | 373×528 | 7 × 48 | Stacked |
| 749×331 phone landscape | 537×248 | 3 × 48 | Side by side |
| 319×428 compact portrait | 303×248 | 3 × 48 | Tabbed |
| 473×261 compact landscape | 261×192 | 2 × 48 | Tabbed |

R5 desktop geometry is 580×398 at the default scale instead of the prior 725×546 maximum. This is **41.7% less bounding area at full size**, not a reduction in the live rendered model by that percentage. R4 clipped its panel on shorter screens, so this comparison is only against its full-size design.

The detached, empty-model Luau fixture used the register code, seven mock prizes and loading scheduler with controlled geometry, clock, input and signals. It passed 84 combinations (11 saved safe-canvas profiles plus 3 extra edges × 90/100/115% × two wallet placements), 588 tier selections, 4,116 simulated affordability checks (0 through the safe integer maximum), six portrait/landscape round trips, 30 drag-release checks, a rejected mesh and rapid cold-switch checks. A deliberately injected nine-pixel row offset failed the alignment check as intended. No duplicate balance or readiness listener remained. The independent contrast review calculated the least favorable colored-name state at 4.86:1.

A separate font metric estimate used 213 unique text/style/slot combinations against installed RomanAntique and SourceSans fonts. At nominal English length, estimated minimum one-line sizes were 23 px for case names, 25 px selected title, 17 px prices, 15 px wallet and action labels, and 13 px scripted odds note. Expanding widths by 25% predicted 19/25/14/15/12/10 px respectively; a longer localized note is the first place to shorten copy. This is not a Studio font-rasterization or translation test. The synthetic checks do not validate actual touch drag physics, render quality, network behavior, gameplay economy, or device audio. Use the attached Studio Play capture for visual review.

