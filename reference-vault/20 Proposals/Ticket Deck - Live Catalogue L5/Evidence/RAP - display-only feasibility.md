# RAP display-only feasibility · 18 December 2026
Decision: no live RAP connection verified. L5 and its current playtest are unchanged. Roblox market RAP in Robux is separate from Case-Bux, payout/price, in-game inventory RAP, and actual ownership.

Two bounded credential-free reads of Roblox's documented experimental per-asset legacy resale route:
| Exact official item | Roblox reported RAP, Robux | Fetched UTC | Newest returned chart point (not quote effective time) |
| --- | ---: | --- | --- |
| Dominus Messor #64444871 | 3,313,959 | 2026-12-18 23:48:31.753 | 2024-08-23 |
| Dominus Vespertilio #96103379 | 1,159,733 | 2026-12-18 23:48:32.025 | 2025-01-29 |

Both exact asset responses verified Creator User/1, Hat, classic Limited. Neither quote had an effective date. Response hashes Messor `e46f2ee4b4e93fe4ebbdd465538f1adb9d6c3451bef7b280c5a57d1df2ac5155`, Vespertilio `4d3fc29800b6bfd55fd37cf38ba63b754e559be86ee7ab5455cd2d11f1304325`. A historical chart cutoff is not proof of how recently the actual average changed. Do not call either current, or replace RAP with lowest reseller ask.

- [Roblox resale API](https://create.roblox.com/docs/cloud/reference/domains/economy#v1-assets-assetId-resale-data) is experimental and not listed under [supported in-game HTTP endpoints](https://create.roblox.com/docs/cloud-services/http-service#supported-open-cloud-endpoints). No official production API or scope was verified for the newer Marketplace Sales route. In-game DataStore/MemoryStore can cache already-authorized data, not source it.
- [RoUtility](https://routility.io/api/docs) is a free candidate; commercial in-experience display rights and effective quote times remain unverified. BloxForge can lag a day, Rolimon's restricts automated collection and reuse, and RoValra restricts API usage to noncommercial purposes.
- A private display-only test, if requested, can distinguish “Roblox reported (not live), checked [UTC date]” from unknown freshness. This is not cleared for a public game feed and must not be wired into sales or wealth eligibility. No proxy, purchases, account inventory, paid loop, settings, credentials or publication added.
- Production next dependency is an explicitly permitted item RAP feed with per-quote update semantics. Ask source owner about coverage for Roblox User 1 assets, licensed in-experience display, freshness and caching/limits. Obtain approval for any new service/deployment or universe-scoped credential.
