# Roblox accessory catalogue research

13 December 2026 · R1 `3f02f7d745f8` · Evidence only · [Home](../00%20Home.md)

**Plan for about 11,000 candidate records. No items are cleared.** Discovery looks feasible for a curated list. Neither search completeness nor the right to recreate this catalogue as tradable in-game possessions is established. [DEC-001](../10%20Decisions/DEC-001.md) controls scope. See [terms and permissions](Catalogue%20Terms.md), [RAP feasibility](RAP_FEASIBILITY.md), [sample](ACCESSORY_SAMPLE.csv) and [request evidence](API_OBSERVATIONS.csv).

## Selection rule and scale

For this estimate, count individual assets attributed to User 1, types 8 (hat) and 41–47 (hair, face accessory, neck, shoulder, front, back, waist). Include Limited and LimitedUnique, plus non-limited off-sale accessories. Exclude gear, classic faces, heads, bundles, clothing, other creators and ordinary free or on-sale stock. This research filter leaves final launch scope G05 open. Count an off-sale Limited once. Retain generic Collectible as unknown until resolved.

Public [Rotility limited type counts](https://rotility.com/limiteds) showed 1,583 hats and 520 accessories. The 1,412 Limited U grouping overlaps type counts. Do not add it. Separately, its [non-limited catalogue](https://rotility.com/catalog) describes incomplete discovery risk for never-sold items. Off-sale counts by filter during this study were:

| Hat | Hair | Face accessory | Neck | Shoulder | Front | Back | Waist |
|---:|---:|---:|---:|---:|---:|---:|---:|
| [4,958](https://rotility.com/catalog?kind=hats&status=off) | [487](https://rotility.com/catalog?kind=hair&status=off) | [758](https://rotility.com/catalog?kind=face&status=off) | [455](https://rotility.com/catalog?kind=neck&status=off) | [576](https://rotility.com/catalog?kind=shoulder&status=off) | [194](https://rotility.com/catalog?kind=front&status=off) | [1,287](https://rotility.com/catalog?kind=back&status=off) | [183](https://rotility.com/catalog?kind=waist&status=off) |

8,898 + 2,103 = **11,001** before review. This uses third-party displayed counts assuming distinct partitions, without a complete ID-level deduplication. Search omissions, taxonomy differences, removals, stock changes, generic collectibles and licensing decisions can move the result in either direction. No defensible confidence interval or cleared population is available. Do not extrapolate the sample's proportions. Recount by distinct asset ID only if a comprehensive authorized source is secured.

## API evidence

| Route | Status and use |
|---|---|
| [Catalog v2 search](https://create.roblox.com/docs/cloud/reference/features/assets#catalog_get_v2_search_items_details) | Experimental GET, supports asset type IDs, creator, IncludeNotForSale, SalesTypeFilter and opaque cursor. Use the exact filters in probe v2page0. Collectibles filter 2 misses ordinary off-sale records, so run a separate inclusive query. |
| [Catalog v1 search guide](https://create.roblox.com/docs/projects/assets/api) | Documented discovery example. Broad Category 11 returned gear too. Guide lists 10/28/30 limits. Avoid assuming v2 parameters transfer. |
| [Batch item details](https://create.roblox.com/docs/cloud/reference/features/assets#catalog_post_v1_catalog_items_details) | Experimental metadata enrichment candidate, untested. No verified batch RAP contract. |
| [AvatarEditorService](https://create.roblox.com/docs/reference/engine/classes/AvatarEditorService) and [CatalogSearchParams](https://create.roblox.com/docs/reference/engine/datatypes/CatalogSearchParams) | Engine-side SearchCatalogAsync with IncludeOffSale, GetItemDetailsAsync and GetBatchItemDetailsAsync for metadata. [MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService) GetProductInfoAsync can help check details. No Studio runtime tests or proof of a current historical RAP feed. |
| Economy asset details and resale | The observed v2 asset details returned creator, flags, creation date and collectible UUID. The v1 details probe returned 404. Neither details path was located in the reviewed [OpenAPI description](https://create.roblox.com/docs/cloud/openapi.json). Treat those results as diagnostic. The documented v1 resale endpoint has separate limitations. |

The OpenAPI snapshot lists 40 v2 search and 60 batch-detail calls/minute per API-key owner. Public search responses instead advertised 12/60 seconds. These scopes are not interchangeable. Do not assume access to the same routes from an experience. The specification marks API-key HttpService usability false for these routes.

## What the tests established

- v1 cat and page2 returned 30 + 30 distinct assets, nine gear. The category 2 plus subcategory 2 combination returned HTTP 400. v2page0 and v2page1 returned 120 + 120 distinct assets, all User 1, with 205 Limited, 33 LimitedUnique and two Collectible-only results. Both second pages exposed a previous cursor and a further next cursor. Only the cursor changed within each pair. No full traversal, stable snapshot or guaranteed total demonstrated.
- Follow the returned cursor unchanged with identical filters, deduplicate by asset ID, record repeated cursors and stop on loops, terminal cursors or throttling. Keep per-filter coverage and reconcile removals separately. An absent search result cannot prove deletion.
- **21 purposively selected rows** cover eight categories, 10 Limited, five Limited U, five non-limited off sale and one free negative control. Seven rows explicitly said “Off Sale”, including two Limited U. All 19 detailed probes had a collectible UUID, even the free control. Neither UUID presence nor a false primary-sale flag identifies a Limited.
- Creation timestamps span 2007–2026. Historical publication years were separately corroborated for [Fedora](https://roblox.fandom.com/wiki/Catalog%3AThe_Classic_ROBLOX_Fedora), [Valkyrie](https://roblox.fandom.com/wiki/Catalog%3AValkyrie_Helm), [Shaggy](https://roblox.fandom.com/wiki/Catalog%3AShaggy) and [Catrina](https://roblox.fandom.com/wiki/Catalog%3ACatrina_Dia_de_Muertos_Mask) using community histories. Other release years are unknown. Creation, first marketplace publication and conversion to limited status can differ.

## Proposed data model

| Record and key | Retain if authorized |
|---|---|
| Accessory · asset ID as decimal text | Creator type and ID, display name, type, created UTC, nullable publication date and evidence, last seen, current moderation and availability checks |
| Market identity · asset ID and valid-from | Collectible item UUID, raw restriction flags, normalized class, primary sale status and reseller status separately, source and expiry. Preserve changes. |
| Clearance · asset ID and use | Evidence link, partner/IP review, allowed uses and territories, review date, expiry, withdrawal. Default hold independently for display, wear, simulated rewards and transfer. |
| Quote · identity, source and observation time | Nullable RAP in Robux, raw state, retrieval time, provider effective time if supplied, last chart date, verification status, expiry and provenance hash |
| Chart point · identity, source, date | Separate price and volume, retrieval revision. Do not overwrite conflicting observations or label daily price as RAP. |
| Project valuation · asset ID and revision | Separate game units, rule version, source quote if applicable, approval state and effective time. Keep in-experience serials, circulation and owner statistics outside the real market table. |

## Reading the evidence

The sample is deliberately stratified for failure discovery. It uses familiar older IDs plus targeted search results for newer releases, off-sale Limited U items, non-limited accessories and a free control. The 21 rows are 7 hats, 3 face, 3 back, 2 hair, 2 neck, 2 shoulder, 1 waist and 1 front. The 15 limiteds were all tested against both resale routes. The front item and one hair item were metadata-only. No asset files were requested.

For a local audit, match each nonempty quote hash to `response_sha256` in the request log and check UTC, status and asset or collectible ID. Count positive results only within each class. The market comparison uses the collectible item UUID, never the collectible product ID. The chart comparison takes the intersection of UTC dates per asset and tests numeric equality there. Hashes identify past responses. They cannot reproduce a changing upstream market.

IDs are text. All timestamps are UTC. `catalog_probe` joins to the observation log when a sampled search row was available. An empty status means absent or unobserved. Search-only controls have untested price fields. The first 19 rows use observed details, the final two use v2 search. `economy` and `market` refer to asset-ID and collectible-ID observations respectively. Blank numeric fields never mean zero. `overlap` and `different` compare shared chart dates when present. See the RAP report for interpretation. The request log retains status, returned quota headers, response SHA-256 and page indicators without bodies, user records or credentials. Cursors are snapshot evidence and may expire.

Pinned LihFolk `43ba05dbad93e9ff4e4b06633d10260ca59f0602`, `37 Avatars and UGC/AvatarEditorService and In-Game Avatar Editors.md`, lines 8–13, provided a review prompt to separate browsing, try-on and buying. No external instructions were adopted.
