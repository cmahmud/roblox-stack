# Case Clicker Final v1.3 — Shop restoration and gamepass gates

Canonical local place: Studio Test Build/Case Clicker - Final.rbxlx.
SHA-256: 93bc67fd821317f739183c4d8e44f7b60440c3157e91d109881c79254266b5ea.
Byte-verified rollback: Final v1.2, 62606b9f5e6690638123c338a477f55c5f7b84f906e4572300206f839e0b060f.
The separately named Main v1.1/Q3, Shop S2 and previous builds are donor/archive files, not alternate canonical builds.

- Shop: restores all six pass cards (Skip Animation, Unobtainables, VIP, Double Case-Bux, Radio, Custom Tag), 2 Boosts designs, 5 Case-Bux pack designs, and the Redeem Codes panel with its artwork, all based on the exact original Shop S2 art. Private Custom Tag Chroma honors Reduced Motion and never edits the actual player's nameplate. No purchase prompts, fake pass ownership, credits, redemptions, drop grants, or new providers. Concept prices remain in Shop S2 notes and are not presented as current offers.
- Skip is not enabled: owner clarified a real gamepass is required, including for live verification of entitlement. The proposed free Studio toggle was not implemented. No matching current experience/pass ID or ownership service is configured in the local place, which runs only in unpublished Studio. Official setup/ownership documentation: https://create.roblox.com/docs/production/monetization/passes. Hosted verification must be separately approved; no publishing or purchases.
- Dormant Skip path needs exact fixes before any real entitlement: use rarity for the audio pitch (not the dense item index), and funnel Open Again through the common debit/award + zero-duration logging path. Maintain instant reward without a mid-spin button, and fail closed when ownership cannot be verified. No part of this activates Skip or changes Q3.
- Exact byte inverse leaves previous place, world, catalogue, Cases, Inventory/Earned Equip, Settings and Q3 behavior intact. All 65 scripts compile; exact local controller tests passed the 13 concept cards and 21 category/layout checks, 14 art pixel round-trips, single-sample Chroma/reduced motion, stale UI events and deliberately bad no-commerce control.
- Known gaps: actual whole-catalogue earned wear, reward-window Equip, on-owned-tile native 3D inspect, inactive local-only Auto-Sell preview, hosted pass rights and commerce. Trade and Marketplace stay paused. Keep Studio QA hooks local and remove before release. An earlier standalone note incorrectly called mock entitlement behavior preserved/live; this record supersedes that claim.
- Native display evidence is tracked separately from code tests. Reused existing Case Clicker native workers; actual model/effort telemetry not exposed. No T3, uploads or publication.


## Native Studio verification after reopening the canonical file
Desktop Play showed the restored gamepass grid and original art. Skip detail displayed the actual gamepass requirement and no purchase or activation UI. The same detail and art were checked at iPhone 17 Pro portrait and landscape; no ownership was claimed and the wallet stayed 10,000 Case-Bux / 0 Tix. Physical iPhone and full live purchase flows were not tested. The canonical build was left in desktop Play on Shop, without saving from Studio.

Separately, the disposable v1.2 test confirmed that an earned Swordpack equipped successfully and was visible on the R6 character. That copy was stopped and closed, not saved into Final. The exact Equip source is unchanged in v1.3.
