# L6 · Marketplace layout and price provenance

## Scope
A separate unpublished Case Clicker catalogue review, derived from the byte-verified L5 Review 3 place (SHA-256 `6ad6af063c2b5f9a84a80eef74fdcf9ca289dce1a73abc7f091f9e5aac88c089`). No ownership, transactions, game values, roll tables, or equipment authorization changes.

## Visual references
- [Roblox Marketplace layout and filters](https://en.help.roblox.com/hc/en-us/articles/203313300-The-Marketplace)
- [Roblox Marketplace screenshot](https://en.help.roblox.com/hc/article_attachments/14471759042196)
- [Item details, lowest asking price, and price chart](https://en.help.roblox.com/hc/en-us/articles/206142306-Understanding-an-item-s-details-page)

## Price semantics
- Recorded RAP (Robux) is an official source observation, not a listing or a Case-Bux payout. Keep the observation date separate from a quote-effective time; these legacy receipts do not expose the latter. Never update archived RAP implicitly.
- Any price returned during ordinary browsing by Roblox is a separate reference and not an offer to buy through Case Clicker. Positive lowest resale asks and explicitly confirmed free items have different states. Zero by itself does not prove Free, and Off Sale may coexist with resale and a Limited badge.
- Unknown or unsupported values stay blank/unavailable. Do not infer RAP from asking prices, turn Robux into Case-Bux implicitly, or publish this review. [AvatarEditorService fields](https://create.roblox.com/docs/reference/engine/classes/AvatarEditorService.md#pricing-and-sale-information) and [official Economy resale-data API](https://create.roblox.com/docs/cloud/reference/domains/economy).

## Fixed snapshot coverage

- 489 saved catalogue entries; 336 are verified in the saved catalogue as classic Limited or Limited U. 11 exact catalogue identities have qualifying positive, dated, archived first-party Roblox receipts (Dec 13–18 UTC). This was a merge of existing observations, not a new collection, complete price refresh, or change to approved game values.
- 325 eligible classic entries remain without an accepted receipt: 318 missing qualifying receipts, 4 legacy HTTP 400s, 2 null values, and one missing response hash. No classic Limited class was established for the remaining 153 saved entries; one archived receipt disagreed with the saved name and classification.
- Neither an off-sale badge nor an administrative-history badge proves there is a tradable RAP value. No provider was contacted. No scraping or new feed was added.
- Evidence: [[L6 - Saved price coverage.csv]] and [[L6 - Dated Roblox RAP receipts.json]].

## Ready Review delivery

The separate Studio Test Build ZIP contains L6 Ready Review, exact place SHA-256 `bc2cc9a0f67e83ac27a17cca1a679ff2b940826c2b02fcfe8d8f89c0a0914e03`. It adds desktop category and sales controls, compact mobile filters, larger art-first tiles, and item-detail pricing with timestamps. Independent QA checked all 11 source matches, unchanged 489 item references/roles, responsive geometry, price-state handling, and exact restoration of the L5 bytes by reverting only one client script. Stale listing and resale asks are suppressed when exact verification says unavailable. Official Studio playtesting was not performed; the existing Studio session was not switched.

Release Review 2 supersedes the earlier Ready Review. Place SHA-256: 00f18537e268230c81e629713a90b0f89ea7659aa79ad7059b9f52dc23527979. Item details require their own exact native price result and never reuse a search price. Category and sort changes use distinct scroll keys.

## Master catalogue audit

[[L6 - Master catalogue audit]] (19 Dec 2026 UTC) supersedes the 489-entry list as the catalogue reference: 2,644 rows (1,152 Limited, 1,263 Limited U, significant off-sale/admin/staff/prize items and 71 unresolved historical rows) with a frozen one-time Roblox RAP snapshot for 2,320 assets. The build above was not changed. Files: [[20 Proposals/Ticket Deck - Live Catalogue L6/Catalogue Audit/Case Clicker - Master Item Catalogue.csv|Master Item Catalogue]] · [[20 Proposals/Ticket Deck - Live Catalogue L6/Catalogue Audit/Case Clicker - Catalogue Exceptions.csv|Exceptions]].
