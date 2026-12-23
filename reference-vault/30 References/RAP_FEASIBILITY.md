# RAP feasibility · 13 December 2026

**Do not promise catalogue-wide one-minute RAP.** The documented feed was incomplete and often stale. The fresher comparison route lacks verified production support. Even a perfectly current single-item feed at the observed quota would need more than 42 minutes per sweep. [DEC-006](../10%20Decisions/DEC-006.md) keeps one minute as an aspiration. [Catalogue scope](CATALOGUE_RESEARCH.md) · [Sample](ACCESSORY_SAMPLE.csv) · [Requests](API_OBSERVATIONS.csv) · [Terms](Catalogue%20Terms.md)

## Observations

Private metadata study, 13 December 2026, approximately 23:55–23:59 UTC. 71 logged Roblox endpoint GETs, 61 HTTP 200, nine 400 and one 404. No credentials, purchase actions, 429s or saturation tests. Observed header values are not guaranteed throughput. No in-game calls. The log excludes documentation and third-party public pages.

- **Economy** — [Roblox documentation](https://create.roblox.com/docs/cloud/reference/domains/economy) and [OpenAPI](https://create.roblox.com/docs/cloud/openapi.json) list experimental GET `economy.roblox.com/v1/assets/{assetId}/resale-data` for resellable assets. Of 15 Limited/Limited U rows, nine returned positive RAP, two returned null and four returned HTTP 400 code 5 despite valid detail records. Three non-limited off-sale controls and a free item also returned 400. A bad resale response cannot delete an asset.
- **Market** — The comparison GET on `apis.roblox.com/marketplace-sales/v1/item/{collectibleItemId}/resale-data` uses the item UUID, distinct from an ownership instance. [Forum discussion](https://devforum.roblox.com/t/economyv1assetsidresale-data-returns-recentaverageprice-null-for-collectibleitem-system-limiteds/4651514) describes the migration issue. This route was not found in the reviewed OpenAPI contract. Thirteen of 15 limiteds had positive RAP. Two off-sale Limited U rows returned zero with empty histories. All four tested non-limited controls returned null. Two additional off-sale catalogue controls were deliberately left untested.
- **Support boundary** — Some diagnostic requests used observed public routes before their documentation status was settled. Do not infer authorization from HTTP 200 or a forum reference. No further use of unconfirmed paths is recommended without explicit clarification. The tests did not establish that Roblox permits an external mirror or grants a freshness SLA.

### Accuracy checks in Robux

| Item and secondary check | Economy | Market | Public RAP |
|---|---:|---:|---:|
| [Classic ROBLOX Fedora](https://www.rolimons.com/item/1029025) | 402,448 | 471,797 | 471,797 |
| [Valkyrie Helm](https://www.rolimons.com/item/1365767) | 276,828 | 281,704 | 281,704 |
| [Shaggy](https://www.rolimons.com/item/20573078) | 2,550 | 1,858 | 1,858 |
| [Dominus Empyreus](https://www.rolimons.com/item/21070012) | 13,577,229 | 13,577,229 | 13,577,229 |
| [Catrina mask](https://www.rolimons.com/item/2528067691) | 122 | 305 | 302 |

Seven of nine pairs with positive RAP disagreed. Market matched four of five Rolimon’s displays and Economy matched one. The third-party pages may share an upstream source and were not time-aligned. The mask difference remains unexplained. No authoritative tick-by-tick accuracy, RAP formula or minute-level latency was established. Three repeat Economy reads after 139–200 seconds were byte-identical. This does not prove caching or the absence of sales.

### History is not a RAP time series

The Economy schema describes 180 days of price and volume points. Observed Fedora data covered 472 distinct dates from 25 November 2022 to 30 January 2025. Market had 881 dates through 11 December 2026. Its final price point was 484,248 at volume two, distinct from RAP 471,797. Of 4,120 shared asset/date price pairs, 4,117 matched. The three exceptions are listed below.

| Asset | UTC chart date | Economy price | Market price |
|---|---|---:|---:|
| 1365767 · Valkyrie Helm | 2025-01-31 | 279,999 | 285,000 |
| 1028606 · Red Baseball Cap | 2025-01-31 | 1,800 | 1,999 |
| 20573078 · Shaggy | 2025-02-03 | 1,855 | 1,748 |

Do not splice sources or infer a complete window. Neither response supplied chart pagination or a RAP effective timestamp.

Dominus Infernus had positive RAP and no price points on either route. An empty chart cannot establish zero value. Missing dates are unknown. Preserve raw null, zero, HTTP error and untested states separately. For real historical RAP, obtain a licensed timestamped series or begin prospective authorized observations. Do not reconstruct it from asks, chart averages or listing prices.

## Capacity model

The search header was 12/minute and observed details 1,000/minute. Each resale route advertised 50/60 seconds. Do not combine budgets. [Roblox rate-limit guidance](https://create.roblox.com/docs/cloud/reference/rate-limits) distinguishes authentication scopes and warns of additional constraints. No API-key quota was tested. Game-server HTTP limits cannot increase an upstream allowance.

For approximately 2,103 limited candidates at one item per call, one-minute polling means 2,103 calls/minute or **3,028,320 per day** before retries. That is 42.06 times 50/minute. At a proposed 80% utilization budget of 40/minute, a full pass needs 52.575 minutes, or 53 discrete windows. A batch would need at least 53 usable quotes per call at that budget. No such documented RAP endpoint was found. Exclude non-limited stock from real RAP polling.

Illustrative capacity only, assuming a permitted, fresh source with the same quota:

| Working set | Cadence | Average requests/min |
|---|---:|---:|
| 10 priority IDs | 1 min | 10 |
| 100 recently relevant IDs | 10 min | 10 |
| Remaining 1,993 IDs | 120 min | 16.61 |

Staggered total 36.61/minute, or 52,716/day. Reserve the remaining budget for retries and change detection. A one-minute poll interval does not guarantee one-minute data age. Large games may exhaust the priority set immediately. No traffic mix or operational cost was measured.

## Proposed centralized synchronization

1. **Authorize first.** Require documented source rights, coverage, retention, approved request budget and update semantics. If absent, keep live valuation unavailable. Consider an authorized batch or change feed before single-item polling.
2. **Schedule once per identity.** A central coordinator deduplicates demand across servers, checks the current asset-to-collectible mapping, staggers due work and uses one shared rate budget. Honor remaining/reset and Retry-After, back off with jitter on throttling, pause on access loss and avoid retry storms.
3. **Validate before publishing.** Capture observation time separately from provider time. Check identity, sale class, missing states, age, source disagreements and anomalous changes. Quarantine doubtful quotes for review. Never accept client prices or silently substitute another source.
4. **Distribute a versioned snapshot.** If authorized, servers read shared deltas and cache the same revision. Pin a quote revision per economic action. Show source and last checked time. Proposed fail-closed behavior holds price-dependent actions on invalid or expired quotes, with a labeled last-known value for display only if permitted. The owner has not selected this behavior.
5. **Measure before adoption.** Monitor positive coverage by class, age percentiles, queue delay, error/429 rates, disagreement and stale-action holds. Require an authorized comparison against visible Roblox RAP through actual price changes, across quiet and active items. Stop and purge as required on revocation.

## Open decisions and evidence needed

- **C01/C08** — Which rule takes precedence for an Unobtainable with real RAP? What stale age, shock review and fallback rules protect full-RAP quick-sell, rebirth and eligibility? No silent zero, invented RAP or automatic fallback to simulated valuation.
- **G05** — Confirm eligible eras and categories, rights evidence and how to treat Collectible-only flags, unavailable listings and withdrawn items. Keep simulated ownership separate.
- **C02/U02** — Resolve paid-item access and transfer restrictions independently of prices. No opening, trading or monetization clearance follows from these tests.
- **Source approval** — Confirm a permitted RAP route, current API terms, history semantics, capacity and display rights with Roblox before a live pilot. No pilot, deployment or simulation was performed.
