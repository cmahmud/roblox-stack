# Classic Case RNG — final owner-admin candidate, revision 2

Candidate SHA-256: 608180bb580248c2d5bba2cb8db0d8192f4ef1203ce76c13ccf4f7025d1effdd.
Byte-verified prior candidate and independent backup: 0aaebbadbf92a4cc890e3061140882627128bbc5d314d7da7a7186fd173acf6b.
v2.3.6 original baseline: 8769fb5e082a29151f0a651e133c81391d4f0081923958185e1058f98e4dba14.
Private Test and prior project files remain untouched by this build worker. Target Classic Case RNG: universe 10791834547, root place 119592737653995.

Delta from revision 1: only TicketDeckV4 and PassConfig. Shop availability copy is neutral at the section level; individual cards report their real applicable availability. Settings explains Skip requires the pass, without falsely saying the perk is unavailable to owners. Only Skip's in-game offer flag is now false. No changes to reel, economy, item, or reward pacing. The Admin code is unchanged from revision 1.

Native IDs: Skip Animation 2129963654 (mapped, buy prompt off pending rights and paid-random-items review); VIP 2132591154, Radio 2129035517, Custom Tag 2132009742 (offered only when Roblox reports the exact pass is for sale). Actual prices are read from Roblox rather than hardcoded. The in-game Tag purchase prompt requires native VIP; Roblox's listing page does not have this in-game cross-pass check. Native gamepass ownership remains independent of a pass's current sale status.

The Admin panel is restricted server-side to p1lr (immutable UserId 876031042), exact launch universe and root on regular servers; separate CCLaunchAdminGrantsV1 store, no Studio override, no Private Test data migration. It can grant game-local temporary perks, never actual Roblox gamepass ownership.
 
Passed: current and cumulative exact diffs, reverse-patch equality, 92/92 place scripts compiled, 27/27 rbx-headless 0.6.1 suites, existing lints plus new config-specific checks, and no new unknown globals or syntax errors in the comparative luau-lsp run. Headless tests used adapters for players, MarketplaceService and DataStore; these did not prove hosted ownership/sales or persistence. The existing Studio/mobile checks were not repeated. No hosted actions by the build worker.

Evidence: changes.diff (revision 1 → 2); cumulative.diff (v2.3.6 → revision 2); manifest.json (script lengths and CRCs); run/ (suite logs).

## Private launch deployment and storefront

Classic Case RNG universe 10791834547, root 119592737653995, published version **5**. Read-back verified all 92 script lengths and CRCs on exact SHA `608180bb580248c2d5bba2cb8db0d8192f4ef1203ce76c13ccf4f7025d1effdd`. Privacy stayed PRIVATE; separate Case Clicker (Private Test) was untouched. Canonical Final.rbxlx unchanged.

- New pass icons and four pass records were uploaded to Classic Case RNG only. Open Cloud read-back: **VIP 399**, **Radio 149**, **Custom Tag 99** on sale; Custom Tag explicitly requires VIP, enforced for the game Shop prompt. **Skip Animation off sale**. Skip still works for eligible users and admin test grants; paid Skip increases throughput of random rewards and needs a separate policy/design decision. No purchases made.
- Updated rating questionnaire for in-game purchases, no paid random items for these three deterministic offers, no money-funded player trading. Global rating remains **Mild — Violence (Repeated/Mild)**.
- Hat Reaction icon and First Unbox thumbnail submitted; First Unbox on Home and Experience Detail placement. Roblox moderation status may affect display. No Dominus Collector upload while storefront rights are unverified. The old Multi-Open promo was held because it shows an outdated seeded example.
- Two independent review rounds passed on the final exact candidate; 27/27 local headless tests and compilation 92/92. No mobile checks per owner request. Hosted read-back does not prove real purchase delivery; no one completed a paid purchase in this pass. Public release remains gated and was not attempted.


## Paid Skip sale check (2026-12-20)

No hosted changes. The owner approved selling instant Skip. Creator Dashboard explicitly asks about purchases that improve the rate of earning random items. Selecting Yes in preview produced separate questionnaire versions with Paid Random Items Off and On by age/location; the draft was canceled because the feature is not yet on sale and the build cannot enforce that distinction. Existing published Mild rating is unchanged.

The exact v5 code has no live PolicyService check for paid Skip and no item-level odds screen. Roblox's [Shop documentation](https://create.roblox.com/docs/production/monetization/shop) says passes cannot be unlisted and [passes can surface outside the game](https://create.roblox.com/docs/production/monetization/passes#outside-your-game). A game-only purchase screen can't control those platform purchase surfaces. Do not sell existing Skip 2129963654 until a supported purchase path and applicable requirements are verified. A distinct option is an unlisted developer product with sandboxed eligibility verification before purchase, accurate disclosures, and a durable one-time entitlement; this is not the existing Game Pass and requires a product decision. No loss of current Skip behavior and no mobile work.

Public launch still needs exact hosted desktop verification (including non-owner Admin denial, pass delivery and persistence), launch catalogue rights review, and approval to make only Classic Case RNG public. The two held thumbnails need not block launch if the owner ships with existing art.
