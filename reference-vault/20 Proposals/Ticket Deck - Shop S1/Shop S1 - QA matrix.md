# Shop S1 · Independent acceptance checklist

**Test plan, not a pass report.** Record each run separately with build hash, Studio mode, viewport, safe insets, UI scale, input, result and capture timestamp. Mark blocked, not passed, when a route is unavailable. Do not run real purchases.

## Catalog oracle

| Pass | Launch mock (Robux) | Proposed regular (Robux) | Key check |
|---|---:|---:|---|
| Skip Animation | 1,499 | 1,999 | Featured, describes immediate reveal; buying a preview must not mutate Cases |
| Unobtainables | 499 | 800 | Clear proposed benefit, no implied guarantee of a random drop |
| VIP | 499 | 800 | Distinct from Custom Tag |
| Double Case-Bux | 249 | 400 | Describes intended scope, no wallet change |
| Radio | 249 | 400 | No unapproved audio or actual unlock |
| Custom Tag | 249 | 400 | Requires VIP; preview shows how the two relate |

## Mock-only checks

| ID | Exercise | What must be true |
|---|---|---|
| S01 | Compare original, backup and candidate; inspect changed source | I4 and verified backup match; changes isolated to S1. No live purchase prompts, new entitlements, grants, persistent writes, analytics or remote redemption. |
| S02 | Repeatedly open Shop, switch through all four tabs, close via supported controls, reopen | One active panel, single response per press, no underlying click-through, stale modal or duplicate countdown. Cases and Inventory still work. No new interfaces. |
| S03 | Review six passes; cancel a preview, then confirm one twice rapidly | Exact catalog above, all mock prices clearly identified, no false previous prices, no charge. Only the confirmed local preview becomes owned; the owned state blocks repeat action. |
| S04 | Inspect Custom Tag before and after mock VIP; try text, color and chroma | Gate clearly stated before any mock confirm. Preview accepts safe text and color; empty, very long, Unicode and markup-like input don't escape bounds or affect other users. Chroma stops when closed. |
| S05 | Preview 15 min for 15 Robux, then 30 min for 25. Reopen while active and observe expiry where possible | Countdown near 45:00 less elapsed time, 2× not 4×. A canceled preview adds no time. Active indicator agrees across screens; timer never restarts or becomes negative. No real odds change. |
| S06 | Open each Case-Bux package; cancel and confirm | 19, 49, 99, 249 and 499 Robux; distinct artwork, matching mock amount and price in preview. Actual balance, RAP and items unchanged. |
| S07 | Try blank, invalid, sample valid, duplicate and rapid submissions | Accurate and distinct feedback; preview reward visible on success, no stacked notifications, no misleading actual grant. Do not enter real codes. |
| S08 | Validate visual and input hierarchy on each form factor | All four tabs accessible, readable prices and descriptions, complete scroll reach, dismissible modal and focused fields reachable with on-screen keyboard. No overlap with native top bar, notches, safe area or HUD. |
| S09 | Enable reduced motion and mute independently; close mid-transition | No runaway chroma or animations; muted mode quiet, ordinary audio audible without stacking; touch requires no hover. |
| S10 | Restart Play; inspect output, memory and UI lifecycle after repeated use | All mock state resets, no side effects, no new script errors, no continuing hidden animation loops or accumulating listeners. |

## Coverage and evidence

1. **Desktop:** 1280×720, 1920×1080, 2560×1440, 3840×2160 and ultrawide. Test supported minimum/default/maximum UI scale, especially low-height and wide layouts.
2. **Touch:** 375×667 and 390×844 phones, 768×1024 tablet, then rotate each. Test changing orientation with keyboard, purchase preview and scrolled list open. Distinguish emulated input from physical hardware.
3. **Record:** actual Studio Play desktop and touch-layout walkthroughs. Show VIP gating, a canceled preview, an owned state, tag editor, duration extension, currency pack and valid/invalid codes. Check exported streams for audible game/UI sounds and visible state changes, not just an audio track. No personal desktop content.
4. **Before production, separately:** test restricted-player behavior, paid odds and disclosure refresh, regional price mismatch, out-of-game purchase routes, duplicate receipt delivery, filtering failures and expired trials. See [[Shop S1 - Roblox policy and release gates]]. None should be simulated as successful production verification.
