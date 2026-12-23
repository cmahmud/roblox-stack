# Case Clicker — Release Policy Review

## Owner decision 2026-12-20 17:41 EST: Fabergé count correction

The saved exclusion manifest contains 16, not 13. Owner selected all 16 as Unobtainable, still not obtainable in cases and retaining value. The other 57 branded exclusions and 74 owner-retained flagged records are unchanged. No slate constitutes blanket rights clearance.

- **Date accessed:** 2026-12-19
- **Scope:** Read-only policy review for launch readiness (earn-only Case-Bux default; paid paths to random items stay off sale until owner decides).
- **Note:** All case rewards are in-game items with in-game value only (not real Roblox inventory). Items can be sold back for Case-Bux.

---

## 1. Core Policy Rules

### Paid Random Items & Disclosures
- **Definition:** Under Roblox's paid random items policy ([Paid Random Items](https://create.roblox.com/docs/production/monetization/paid-random-items)), a paid random item is any virtual item with a randomized outcome acquired **directly with Robux** or **indirectly via in-game currencies/tickets that can be purchased with Robux** (including crate/case types, probability modifiers such as luck boosts/rate-up/re-rolls, and bundles containing a random item).
- **Disclosures (when paid):** Before purchase, you must show the actual **numerical probability percentages** of receiving every possible outcome, **summing to 100%**. Large tables may use a clickable pop-up with a clear label (e.g., "Info" or "Details" — a bare `(i)` icon is insufficient).
- **Hidden odds when no paid path exists:** If Case-Bux is **strictly earn-only** and no Robux-linked pass/product modifies random outcomes or sells currency/access to random pools, the random-item disclosures under the Paid Random Items policy are **not triggered** (hidden odds are allowed). If **any** paid path or paid pool/odds modifier is turned on, full odds disclosure + `PolicyService` restriction become mandatory before purchase.
- **Regional/Age Restrictions (`PolicyService`):** Call `PolicyService:GetPolicyInfoForPlayerAsync(player)` on the server (wrapped in `pcall`). When `policyInfo.ArePaidRandomItemsRestricted == true`, the player must be blocked from paid random item generators (hide UI or offer a non-random alternative). ([PolicyService](https://create.roblox.com/docs/reference/engine/classes/PolicyService#GetPolicyInfoForPlayerAsync))
- **Maturity & Compliance Questionnaire:** Paid random items are distinct from casino-style gambling under the questionnaire, **not** playable gambling (which is strictly prohibited). If you sell any paid random item or indirect paid path, you must accurately declare it in the Maturity & Compliance questionnaire and test `ArePaidRandomItemsRestricted` with Studio's Player Emulator.

---

## 2. Item-by-Item Launch Classification

| Item / Feature | Price | Robux-Linked Path to Random Items / Changes Odds? | Disclosures & Restriction Needed | Launch Recommendation |
| --- | --- | --- | --- | --- |
| **Skip Animation** | 1,499 R$ | **No** — skips the opening animation only; does not change odds, pool, or currency. | None | **OK to sell at launch** |
| **Unobtainables** | 499 R$ | **Yes** — adds/unlocks an "Unobtainable" rarity tier in case pools or rewards (changes the randomized outcome pool via Robux). | Yes: pre-purchase % odds summing to 100% + `ArePaidRandomItemsRestricted` check + questionnaire declaration. | **Keep off sale** (or sell only with full disclosures + `PolicyService` restriction) |
| **VIP** | 499 R$ | **No** — cosmetic/chat perks only. | None | **OK to sell at launch** |
| **Double Case-Bux** | 249 R$ | **Indirect risk (currency booster)** — doubles earned Case-Bux used to open random cases. Does not directly sell currency or change odds, **but** speeds up acquisition of the currency spent on random items. | Conservative: disclose odds + gate behind `ArePaidRandomItemsRestricted` if treated as indirect paid path. | **Keep off sale** until owner decides, **or** sell only with odds disclosure + `PolicyService` restriction |
| **Radio** | 249 R$ | **No** — plays audio only. | Audio permissions rules apply (see §4). | **OK to sell at launch** (with whitelisted/permitted audio) |
| **Custom Tag** (requires VIP) | 249 R$ | **No** — player-written overhead text only. | Server-side `TextService` filtering required (see §3). | **OK to sell at launch** (with server-side filtering) |
| **Case-Bux Packs** | TBD | **Yes (direct indirect-currency path)** — selling Case-Bux for Robux when Case-Bux opens random cases directly triggers the Paid Random Items policy. | Yes: pre-purchase % odds summing to 100% + `ArePaidRandomItemsRestricted` check + questionnaire declaration. | **Keep off sale** (owner default: earn-only Case-Bux) |
| **Paid Luck / Odds Boosts** | TBD | **Yes** — probability modifiers (luck boosts, rate-up, pity, re-roll) are explicitly classified as Paid Random Items. | Yes: exact modified % odds summing to 100% + `ArePaidRandomItemsRestricted` check + questionnaire declaration. | **Keep off sale** |
| **Codes** | Free | **No** (if strictly free, non-paid, no Robux required). *Note:* do not tie codes to off-platform purchases/paid bundles granting random items. | None for free earn-only codes. | **OK at launch** (keep strictly free) |

---

## 3. Custom Tag Filtering Requirements (`TextService`)
Per [TextService](https://create.roblox.com/docs/reference/engine/classes/TextService) and Roblox text filtering requirements:
1. Send the raw tag string from client to server via `RemoteEvent`; validate type and max length on the server.
2. Call `TextService:FilterStringAsync(rawText, player.UserId, Enum.TextFilterContext.PublicChat)` **on the server** inside `pcall`.
3. For public overhead tags visible to all players, use `GetNonChatStringForBroadcastAsync()` (or `GetChatForUserAsync(recipientUserId)` per viewer for strict age-group filtering).
4. **Fail closed:** If `FilterStringAsync` or result retrieval errors, **never** display raw text—drop the update or leave the tag blank.

---

## 4. Radio Pass Audio Requirements
Per [Audio Assets / Asset Privacy](https://create.roblox.com/docs/audio/assets) and [SoundService](https://create.roblox.com/docs/reference/engine/classes/SoundService):
- Audio assets are **private by default**. Players cannot arbitrarily play another user's private audio ID unless the experience has explicit permission or the asset is public/permitted (e.g., Creator Store audio).
- Restrict the Radio pass to a **curated whitelist** of permitted/Creator Store IDs or experience-authorized audio to avoid permission errors and moderation risk.

---

## 5. Server-Side Ownership Verification (`MarketplaceService`)
Per [Passes](https://create.roblox.com/docs/production/monetization/passes):
- Check ownership on join via `MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)` **on the server** wrapped in `pcall`. Note that results are cached per session; web purchases can take minutes to propagate.
- Listen to `MarketplaceService.PromptGamePassPurchaseFinished` **on the server only** (never trust client-side events). Check `wasPurchased == true` before granting perks; firing updates the internal `UserOwnsGamePassAsync` cache.
- For **Custom Tag**, verify ownership of **both** `VIP` and `Custom Tag` server-side before accepting tag updates.
- Never grant paid perks based on client claims.

---

## 6. Sources (accessed 2026-12-19)
- Paid Random Items: https://create.roblox.com/docs/production/monetization/paid-random-items
- Passes: https://create.roblox.com/docs/production/monetization/passes
- PolicyService (`GetPolicyInfoForPlayerAsync` / `ArePaidRandomItemsRestricted`): https://create.roblox.com/docs/reference/engine/classes/PolicyService#GetPolicyInfoForPlayerAsync
- TextService (`FilterStringAsync`): https://create.roblox.com/docs/reference/engine/classes/TextService
- Audio Assets & Permissions / SoundService: https://create.roblox.com/docs/audio/assets, https://create.roblox.com/docs/reference/engine/classes/SoundService
- Maturity & Compliance Questionnaire: https://create.roblox.com/docs/production/promotion/content-maturity

## Owner decision (2026-12-20)
- Keep OFF SALE at launch: Unobtainables, Double Case-Bux, Case-Bux packs, paid luck boosts, code redemption. Case-Bux stays earn-only; odds stay hidden (no Robux path into random rewards).
- Launch-eligible passes (pending real IDs + hosted verification): Skip Animation, VIP, Radio (curated permitted audio), Custom Tag (VIP + server text filtering).

## Owner decisions 2026-12-20 (RC5 pass wiring)
- **VIP:** gold VIP overhead tag + VIP chat tag + unlocks Custom Tag. No lounge, R15 or animation packs at launch.
- **Radio:** players enter their own Roblox audio IDs. Server validates (Audio asset type, playable in this experience) and fails closed with a clear message; per-listener radios volume/mute applies; no curated list.
- **Owned-path testing:** Studio-only entitlement override (active only when RunService:IsStudio()), removed in the release pass, like other QA hooks.

## Owner decision 2026-12-20: launch pass prices
Supersedes the earlier creation-time prices (VIP 499, Radio 249, Custom Tag 249) and Skip Animation 650 (release build) / 999 (Private Test r4).

| Pass | Test pass ID | Launch price (Robux) |
|---|---|---|
| Skip Animation | 2132254734 | **399** |
| VIP (gold tag + [VIP] chat + unlocks Custom Tag) | 2129926683 | **399** |
| Radio | 2130628928 | **149** |
| Custom Tag | 2130766771 | **99** |

- All passes stay **off sale** until the owner approves the exact launch build; prices may be adjusted after launch from sales data (Roblox price testing).
- No in-game Auto Open / Auto Click pass: external autoclickers are allowed for free (except the server-capped Case-Bux click income).
- Unchanged: no Robux path into Case-Bux, cases or luck. Boosts would require showing case odds and PolicyService paid-random-item restrictions — a later owner decision, not part of launch.
- To apply: update the four Roblox pass prices (still off sale) and the price shown in the game build, then verify both on Roblox.

## Owner decision 2026-12-20: v2.3 Multi-Open and daily rewards
- The v2.3 release line supersedes U3/Cases Quantity single-roll stacking: each purchased copy rolls independently at the current case/Luck odds, matching the existing expected payout per case. Duplicate outcomes are grouped. Quantity 1 keeps the single reward panel. Prior builds retain their rules.
- Daily login rewards are server-checked by UTC day and pay earn-only Case-Bux; no paid path, currency multiplier, free item/case, Tix or Luck. The seven-day amounts remain provisional pending owner approval.
- The four authorized Private Test prices were verified through Open Cloud with the experience PRIVATE and all sale flags false. This does not authorize sales or publication; hosted build unchanged.

## v2.3.1 branded-drop exclusions
- Excluded 73 confirmed branded/promotional IDs from new draws and reel decoration. The [complete removal list and evidence](../Evidence/v231%20catalogue/report.md) includes each ID and rationale; [74 uncertain cases](../Evidence/v231%20catalogue/owner-review.csv) are flagged without guessing. The 63 previous partner holds were already absent from the draw pools.
- Old item IDs and catalogue metadata, inventory, equipment, ownership and values remain intact; remaining eligibility is not a legal clearance statement. Same-rarity ticket redistribution preserves rarity odds and case prices. Expected post-change RTP 137.999–138.364% base, 156.164–194.628% max Luck.
- No price or sale changes, publication, uploads, or hosted data writes. Daily reward amounts unchanged and still pending owner approval.

## Owner decisions 2026-12-20 (v2.3.1 audit follow-up)
- **Fabergé eggs (13 of the 73 excluded IDs):** keep them out of all case drop pools; reclassify them as **Unobtainable** rarity (not obtainable from any case; the Unobtainables pass stays off sale at launch). Existing stacks keep their values. The other 60 branded exclusions stay excluded as in v2.3.1.
- **74 uncertain name/description matches:** keep all of them in the drop pools.
- **Daily rewards approved:** Day 1–7 Case-Bux 2,500 / 3,500 / 5,000 / 6,500 / 8,500 / 12,500 / 50,000 (7-day repeating cycle).

## Owner decision 2026-12-20: launch name
- **Launch name: "Classic Case RNG"** (replaces working title "Case Game (TBD)"; internal project/folder names stay "Case Clicker").
- Web check 2026-12-20: no existing game with the exact name "Classic Case RNG". "Case RNG" alone is an existing verified game (Skilled Studio LLC, place 17294747119) and a common genre label (e.g. "case rng x", "Brainrot Case RNG"), so search will be crowded; differentiate with the classic-hats theme in icon/thumbnails/description.
- Rejected for confusion with existing games: "Case Clicker …" variants, "Crate Clicker", "Crate RNG: Reborn/Classic".
- Owner should still confirm in Roblox's in-app search before the store page is set.
