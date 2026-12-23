# Cases · S2 reward continuity

**Mock-only.** Same reward, close button, title, item, quantity and footprint after selling. Green +payout replaces the quote; the red stamp remains. Sold controls stay in place, desaturated and disconnected: Sell/Equip/Keep cannot act on a spent receipt. Open Again and X remain live; no delayed return to Select. Skip replaces the item in place with no wait, no reel and no trailing receipt sound. Normal repeat still opens physically. Closing or rotating cannot reactivate stale sale callbacks. Wallet and Tix do not change.

**Studio check:** Cases → Legendary → enable Skip animation → PreviewOpen → Quicksell → Don't ask again → allow ≥0.32s arming → ConfirmSale. Frostband Visor ×1 should stay visibly stamped SOLD and show +375 CASE-BUX for more than 1.2s. The button strip should stay put. Click OpenAgain immediately after another sale. The receipt increments once, payout clears and the strip re-arms. Repeat rapidly. X closes, Settings → SaleConfirmation restores prompting. Inside CaseStudio.CasePanel: SoldStamp.SoldLabel, OpeningTitle.Payout, Result.{OpenAgain,Quicksell,Equip,Keep}, CloseCases. Receipt attributes on ScreenGui: CaseState, CaseReceipt, MockDisposition, MockPayout, MockReopenFrom.

**Detached results, not Studio evidence:** S1 client + Cases patch only; rbx-headless uses the existing I4 mock GUI/time adapter (user controls fired by synthetic signals, no actual Roblox rendering, input, audio, world, avatars or Studio-only Shop code).
- CasesS2Casepay.json: 78 preference configurations, 468 stale/replayed controls rejected, 78 opt-out sales and 78 opt-back-ins.
- CasesS2Sold-1.json: 21 physical sale/reopen/second sale/hold 3s/close paths; all seven tiers on desktop and both phone orientations. 42 natural reveals over 3,727 simulated frames.
- CasesS2Sold-2.json: 546 Skip sell/reopen cycles, 13 viewports × 3 scales × 2 wallet positions; 4s sold hold and reflow per layout. No reel or physical opening visits. Includes screen bounds and mobile target checks. Fixed and reran after identifying payout label bounds extending under close hit region.
- No back-end, real payment, inventory mutations or changed sale protection. These tests are for the patch in isolation; verify in the integrated Studio build separately.

S1 SHA-256: f3441c8c9672cf4b76ee95ba7982d486540bc9bd22264f228ec0d9498b45141d  
S1 plus Cases delta SHA-256: d13b1fddf76d624d88b5016af772c6de51eb876756068d32177217fb8dad965d
