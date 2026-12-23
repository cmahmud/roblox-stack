# Classic Case RNG – Hourly Skip Checkout OFF

Local candidate only. Hosted **Classic Case RNG v7 is public** in launch universe 10791834547, root place 119592737653995. The separate Private Test experience and local historical/canonical files were not edited. No publishing, sales change, native checkout, payment or mobile play was performed. The release operator separately completed detached desktop Studio verification below.

- Verified v7 backup: `Backups/Private staged Skip OFF - verified before hourly checkout.rbxlx`, SHA-256 `5a117e747e0488f262906d450ad2e7e05c615822ae59fcbbc030a7bb7e593a29`.
- Candidate: `Studio Test Build/Classic Case RNG - Hourly Skip Checkout OFF.rbxlx`, SHA-256 `b1b9d6b061822c7e620ef63e7098f5fde464ae27c6c835627fe2c4725f46f7d5`. Only Bootstrap, EntitlementService and TicketDeckV4 script bodies changed; reversing the XML patch yields the exact backup. All economy, reel timings and odds tables are unchanged.
- The owner dashboard provided developer product **3749185044** scoped to this experience. Read-back reported OFF-sale and Managed Pricing OFF, with null published price information. The build recognizes this SKU for its own durable receipt, but **it does not expose or permit new checkout**. There is no permanent product ID or enabled native Skip pass sale. The absence of a published price and verified account eligibility remains explicit; the product ID alone proves neither.

## Hourly behavior when separately approved

The displayed quote, client recheck, and server's current Product listing must all agree on **50 Robux**. A fresh server Roblox policy result must explicitly say `ArePaidRandomItemsRestricted == false`, actual case/rarity probabilities must have been available to the player, the disclosure version must still match their Luck, and they must have an active loaded player session. If eligibility is unavailable or a previous tune expires, a case can still open once through the ordinary Case-Bux reel; payout and normal timing are unchanged. A valid, owned, policy-approved and disclosed Skip stays instant. Existing Skip settings can clear the toggle while eligibility is unknown during join; timer credit survives; the reconnect UX should be verified in the hosted pilot.

A server-side 30-second cooldown is stored before an hourly prompt. One live session may not overlap Roblox prompts. A native closure reports presentation only; it does not grant anything and never clears a timed receipt, even if it reports true. When no close event reaches the server, reconnecting after the 30-second cooldown clears the old local latch and allows a fresh explicit attempt. No automatic reprompt occurs. Previously cancelled or unconfirmed prompt reservations cannot permanently lock this repeatable offer.

A distinct, authentic paid receipt adds exactly 3,600 wall-clock seconds from the later of the durable commit time or current expiry, independent of the local prompt, app-session or temporary provider outage. It never releases a newer reservation. Replayed receipts grant no time. DataStore write failure returns Roblox's unprocessed decision and never claims a refund. Offer suspension does not forget already-paid seconds or late receipts.

## Hosted gates still open

1. Creator Hub must confirm the **50 Robux** quote, fixed pricing, exact SKU/experience and **Unlisted** status (not available on the external Store), with paid-random collection and maturity disclosures reconciled. The initial off-sale API response omitted the price; the credential scope would not authorize a pricing write. There was no 50 Robux hosted quote.
2. A real eligible desktop prompt then cancellation/retry, a legitimate durable native receipt, repeat receipt/rejoin, cross-server expiry and a restricted account must be verified before calling it available. Do not use a real paid transaction in a test without separate authorization.
3. Permanent remains blocked: native gamepasses are always listed outside this pre-charge eligibility/odds path. An Unlisted developer product is repeatable; this architecture has no documented pre-charge once-per-player guarantee or automatic refund, so do not sell it as lifetime ownership.

References: [Roblox Shop listing rules](https://create.roblox.com/docs/production/monetization/shop); [developer product purchases](https://create.roblox.com/docs/production/monetization/developer-products); [MarketplaceService receipt and prompt event](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService); [Roblox paid random items and odds](https://create.roblox.com/docs/production/monetization/paid-random-items).

See `Evidence/Hourly Skip Checkout OFF/` for exact source/hash manifest, deterministic builder, regression scripts, local logs and source diff. Local Roblox interfaces use test doubles; tests do not certify Roblox checkout or payment behavior.

### Local gate results

Existing lints and retired QA checks passed, and rbx-headless loaded the exact place and compiled all 92 scripts. The actual-source suite passed 34/34, with a deliberately disabled cooldown mutation rejected; LSP found no new unknown globals or syntax errors. The independent read-only review verified the exact SHA, three changed scripts, the hourly SKU route, price and offer guard. The detached GUI exercise ran the same in-game Odds Details and Skip purchase control with simulated platform signals: all seven real tables accessible, non-50 quote denied without server purchase request, pending retries blocked, and no buy in the actual OFF configuration. Exact detached desktop Studio check by the release operator: Play on b1b9d6b6…; open the Shop by native click; 0 errors, no visible purchase/Buy control; stopped without saving. This was not hosted checkout. No hosted client, mobile or native charge was tested.

### Hosted pricing follow-up

On 2026-12-21 03:59 UTC, after the owner granted the Developer Products write scope, Open Cloud returned PATCH 204 for hourly product 3749185044 in universe 10791834547. Requested default price 50, sale false, regional price false, external store page false. A fresh creator GET returned 200, defaultPriceInRobux=50, isForSale=false, isManagedPricingEnabled=false and enabledFeatures=[]. The GET did not expose storefront status; verify Unlisted independently before any hosted pilot. No native checkout, charge, rating change, or publish. This supersedes the earlier pending-price entry.
