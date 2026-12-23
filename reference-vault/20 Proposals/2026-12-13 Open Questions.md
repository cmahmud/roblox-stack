# 2026-12-13 Open Questions — Intake R1 Conflict & Gaps Register

- **Date** 2026-12-13
- **Status:** Open for owner resolution (research and pre-production only; no development authorized)
- **Intake source:** [2026-12-13 Intake.md](2026-12-13%20Intake.md) (compiled from `Case_Clicker_Design_Intake.md`)

---

## 1. Conflicts and dependencies

Only C01 presents competing valuation rules for the same potential item. C05 has an explicit exception and remaining ambiguity. Other entries identify compatibility questions, feasibility or policy checks. No owner choice is inferred. L numbers refer to the unchanged master. Examples below are prompts only. Record resolution, owner, date and evidence before closing an issue.

### C01 — Unobtainable valuation vs. real Limited RAP and off-sale formula
- **Source context**
  - Special valuation formula for Unobtainables: L82, L117 ("precedence between special Unobtainable valuation and real Limited RAP").
  - Real Limited RAP follows real Roblox economy; inventory value is RAP: L112; off-sale RAP evolves by circulation, sales, and demand: L83; rarity combines RAP, scarcity, and desirability: L24.
- **Impact:** Determines inventory RAP, leaderboard ranking, trade/pro-server eligibility, and 100% quick-sell payouts (L20) whenever an Unobtainable is also a real Roblox Limited.
- **Actionable question:** When an Unobtainable has a real Roblox Limited RAP, does real Limited RAP or the special Unobtainable formula take precedence, and what inputs define the special formula?
- **Owner**
- **Date**
- **Resolution and evidence**

### C02 — Paid random item compliance vs. monetized Gamepasses & trading
- **Source context**
  - Compliance treatment explicitly undecided: L48; no monetized random rewards may ship until eligibility, odds, alternative treatment, and transfer paths are resolved: L123.
  - Planned passes include `Skip Animation`, `Unobtainables`, and `Double Case-Bux`: L49; only pass holders can open Unobtainables, while non-holders may receive them via trading subject to platform eligibility: L15, L51, L113.
- **Impact:** Blocks monetization design and launch eligibility for three core gamepasses and determines whether paid passes can gate/boost random case outcomes or require free earnable paths / regional or age gating.
- **Actionable question:** Which compliance model will govern `Unobtainables`, `Double Case-Bux`, and `Skip Animation` under Roblox Paid Random Items rules (e.g., age/regional gating, non-paid alternative unlock, or pass/odds redesign)?
- **Owner**
- **Date**
- **Resolution and evidence**

### C03 — Unlimited gameplay capacity vs. technical storage & batch bounds
- **Source context**
  - No fixed gameplay cap on simultaneous opening (L81), unlimited lock slots (L35), unlimited inventory capacity (L97), plus bulk sell/lock/open (L109).
  - Unlimited gameplay capacity does not remove technical storage, serial-assignment, or transaction limits; bounded multi-open processing is required: L121.
- **Impact:** Unbounded bulk operations and inventory growth risk Roblox DataStore size/rate-limit failures, transaction timeouts, and server lag during serial assignment.
- **Actionable question:** What per-action batch limits (for multi-open, bulk sell, bulk lock) and technical storage/pagination guards are acceptable while keeping no fixed gameplay cap?
- **Owner**
- **Date**
- **Resolution and evidence**

### C04 — 100% quick-sell return (0% fee) vs. 1% marketplace fee & economy balance
- **Source context**
  - Quick-sell returns 100% of RAP (L20) with fees on Marketplace only (L69) at 1% (L84).
  - Uncapped natural progression (L23) + Case-Bux click upgrades (L77–L78) vs. preserving 100% quick-sell while preventing runaway inflation before proposing prices (L88, L119).
- **Impact** · If sellers pay the fee, a listing at RAP could yield less than quick-selling. The fee payer and rounding remain open. These channels can coexist.
- **Question** · Who pays the marketplace fee, how is it rounded, and what liquidity and inflation criteria should be tested while preserving both rates?
- **Owner**
- **Date**
- **Resolution and evidence**

### C05 — Rebirth "resets everything besides locked items" vs. durable state & pending listings
- **Source context**
  - Rebirthing resets everything besides locked items (L29); rebirth value is unlocked inventory RAP + Case-Bux (L34); equipped items stay only if locked (L47).
  - Unused Tix stay permanently (L38); achievements are cosmetic (L106); player/item histories exist (L109); reset behavior for achievements, histories, permanent/Tix upgrades, click upgrades, listings, and pending trades is unresolved (L120).
- **Impact:** Risk of wiping player-earned Tix upgrades, achievements, histories, or breaking active marketplace listings and trade offers on rebirth.
- **Actionable question:** Confirm which non-item states persist on rebirth (Tix upgrades, click upgrades, achievements, personal/unboxing histories, active marketplace listings, and pending trade offers)?
- **Owner**
- **Date**
- **Resolution and evidence**

### C06 — Marketplace listings vs. Direct sales mechanics and fee scope
- **Source context**
  - Player selling supports both marketplace listings and direct sales: L45.
  - Marketplace has global and server views (L67) and a 1% fee (L84); fees apply to Marketplace only (L69); trades are same-server only (L65); distinction remains unconfirmed (L122).
- **Impact:** Direct sales could bypass the 1% marketplace fee or conflict with the accessory-only trade rule (L46) if Case-Bux is exchanged directly.
- **Actionable question:** How do direct sales work—are they same-server only, Case-Bux-for-item, and exempt from the 1% marketplace fee?
- **Owner**
- **Date**
- **Resolution and evidence**

### C07 — Duplicate stacking vs. per-item serial numbers & ownership history
- **Source context**
  - Duplicates stack by quantity: L62.
  - All items have serial numbers (L63) and individual item ownership history (L109).
- **Impact:** Pure quantity stacking erases individual serials and ownership histories needed for trading, marketplace listings, and inspection.
- **Actionable question:** Should duplicate stacking be UI-only grouping (expanding to individual serials for locking, trading, listing, and inspection), and how should quick-sell/bulk-sell pick which serial to consume?
- **Owner**
- **Date**
- **Resolution and evidence**

### C08 — 1-minute RAP refresh target vs. official API limits & missing/shock data
- **Source context**
  - Refresh real Roblox RAP every minute if supported: L44.
  - Real-time is a 1-minute target, not a guarantee (L112); official catalogue/resale access, rate limits, missing RAP, and price shocks remain unverified (L117).
- **Impact:** Rate-limit exhaustion, stale valuations, or sudden real-world RAP spikes can distort quick-sell, auto-sell, rebirth value, and trade eligibility.
- **Actionable question:** If API quotas prevent 1-minute updates across all tracked accessories, what tiered/cached refresh cadence and missing-RAP / price-shock guardrails are acceptable?
- **Owner**
- **Date**
- **Resolution and evidence**

---

## 2. Explicitly undecided

### U01 — Project name
- **Source:** L4 ("The project name remains undecided.")
- **Impact:** Blocks branding, store/experience naming, and canonical vault/codebase naming.
- **Actionable question:** What working or final title should be used for the project?
- **Owner**
- **Date**
- **Resolution and evidence**

### U02 — Paid random item restrictions
- **Source:** L48 ("Undecided; owner clarifies intended pass/trading mechanics, not compliance treatment") — cross-ref **C02**.
- **Impact:** Blocks monetization and regional/age eligibility rules for `Unobtainables`, `Double Case-Bux`, and `Skip Animation`.
- **Actionable question:** See **C02**.
- **Owner**
- **Date**
- **Resolution and evidence**

### U03 — Dynamic rarity
- **Source:** L103 ("Dynamic rarity | Undecided").
- **Impact:** Affects whether item rarity tiers are static per item or recalculate dynamically as RAP, circulation, and desirability (L24) change, impacting auto-sell rarity filters (L95) and announcement rules.
- **Actionable question:** Should item rarity tiers remain static after release or update dynamically with RAP/circulation/desirability?
- **Owner**
- **Date**
- **Resolution and evidence**

### U04 — Daily login rewards
- **Source:** L105 ("Daily login rewards | Undecided"), L122.
- **Impact:** Affects retention loop and non-click Case-Bux/case/Tix inflows in the economy simulation.
- **Actionable question:** Should daily login rewards be included at launch, and if so, what reward types (Case-Bux, free cases, or cosmetics) are allowed?
- **Owner**
- **Date**
- **Resolution and evidence**

---

## 3. Material gaps

### G01 — First rebirth threshold & Tix conversion formula
- **Source:** L79, L80, L118.
- **Impact:** Without a verified first-rebirth threshold (1B is only an unapproved historical anchor) and Tix formula, rebirth progression and multi-open upgrades remain uncalibrated.
- **Question** · Which historical period should research verify before selecting the first threshold? What Tix conversion factor and rounding should be tested?
- **Owner**
- **Date**
- **Resolution and evidence**

### G02 — Case prices, rarity odds, click upgrades & multi-open costs
- **Source:** L41, L76, L119, L122.
- **Impact:** Core economy numbers are intentionally deferred to simulation, but simulation acceptance criteria (target time-to-rebirth, drop-rate bands, inflation bounds) are not yet defined.
- **Actionable question:** What target progression pacing (e.g., time to first rebirth, rarity drop-rate bands, and Tix multi-open cost curve) should the offline economy simulation optimize for?
- **Owner**
- **Date**
- **Resolution and evidence**

### G03 — Numeric thresholds (trade eligibility, pro servers, global announcements)
- **Source:** L70, L86, L93, L98, L122.
- **Impact:** Cannot gate trading, pro servers, or global unboxing broadcasts without concrete RAP, rebirth, and rarity cutoffs.
- **Actionable question:** What exact minimum RAP for trading, minimum RAP + rebirth count for pro servers, and rarity/RAP threshold for global unboxing announcements should be set?
- **Owner**
- **Date**
- **Resolution and evidence**

### G04 — Gamepass pricing & cosmetic entitlement specifications
- **Source:** L49, L104, L106, L122.
- **Impact:** Monetization and cosmetic systems (`Custom Profile Cosmetics`, `VIP` cosmetic customization, `Achievements`) lack Robux prices and concrete item/feature lists.
- **Actionable question:** What Robux prices are targeted for the five gamepasses, and what specific cosmetic entitlements belong to `Custom Profile Cosmetics`, `VIP`, and `Achievements`?
- **Owner**
- **Date**
- **Resolution and evidence**

### G05 — Accessory catalogue scope, asset rights & metric definitions
- **Source:** L8, L51, L121, L124.
- **Impact:** Unclear which Roblox-created accessories are included at launch, how rights/moderation checks are enforced, and whether "circulation" counts total ever opened or net surviving after rebirths.
- **Actionable question:** Which Roblox-created accessory eras/categories are in launch scope, and how are "circulation" (net surviving vs. total opened) and "ownership" (unique owners vs. total copies) defined?
- **Owner**
- **Date**
- **Resolution and evidence**

### G06 — UI layout, map zones & production toolchain approval
- **Source:** L56–L60, L104, L108, L122, L125.
- **Impact:** World assembly, UI wireframes, physical catalogue/VIP lounge placement, and external tool usage (Blender, Roblox Studio) lack explicit sign-off.
- **Actionable question:** What exact UI layout, map zones (including physical catalogue and VIP lounge), and production toolchain (Blender + Roblox Studio) are approved for pre-production?
- **Owner**
- **Date**
- **Resolution and evidence**

---

### G07 — Release scope and public history

- **Source** · L70, L101, L109 and L120 describe features and histories without a release sequence or visibility rules.
- **Impact** · A public statistics profile does not establish that personal or serial-level histories are public.
- **Question** · Which features belong at launch, and who may see each history?
- **Owner**
- **Date**
- **Evidence**

## 4. Resolved refinements

| ID | Topic | Earlier state | Resolved state | Source lines |
|---|---|---|---|---|
| **R01** | Regular case count & lineup | 5–7 cases | Seven named cases: Common, Uncommon, Rare, Epic, Legendary, Mythical, Ultimate | L40, L75 |
| **R02** | Off-sale RAP evolution | Manually assigned RAP (R1) -> circulation & total supply (R2) | Initial fixed value, then evolves by circulation, total supply, sales, and demand | L21, L43, L83 |
| **R03** | Avatar style & VIP gating | Initially undecided (R3) | R6 default; R15 and animation packs included in VIP | L61, L87, L104 |
| **R04** | Tix persistence & initial use | Rebirth reset notes (R1) | Unused Tix kept permanently; initial Tix purchases are multi-opening only (expand later) | L29, L36–L38 |
