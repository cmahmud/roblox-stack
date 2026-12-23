# L2 · Official catalogue coverage and RAP
18 December 2026 · Marketplace and Trading paused. No production changes.

## Item discovery and use

Live results are Roblox records, not copies of models or entries in a player's Roblox inventory. Use AvatarEditorService catalogue pages with CreatorType User, CreatorId 1 and IncludeOffSale; bind pagination to the original search. Distinguish classic Limited and Limited U from a generic Collectible. Distinguish explicitly off-sale from free, no active resellers, and unknown. Use exact IDs and historically verified references for obscured/retired items. Never substitute a modern bundle for a historical face.

The API does not provide a canonical list of every staff or rare historical item, including hidden/deleted records. The native result set is discoverable, not proof of exhaustive coverage. Off-sale alone is not evidence of rarity. “Unobtainables” is our project rarity, not a Roblox item permission or marketplace status. Official creation does not establish rights to award an item in a simulated economy. Gear such as Ban Hammer remains catalogue reference only; do not execute legacy Tool scripts or treat gear as avatar attachments.

Verified directly at 22:24 UTC through Roblox's official item-details API:
- Ban Hammer (10468797): User 1, Gear, Off Sale, no classic Limited flag.
- Plad's ROBLOX Tablet (98253569): User 1, Gear, Off Sale, LimitedUnique. Off Sale and Limited U can both be true.
- Eggmin Bunny Ears (383223827): User 1, Hat, Off Sale, no classic Limited flag.
- Video 7 at 04:45.407 identifies Blue Galaxy Gaze. Legacy face 440739518 now returns HTTP 404 in the item-details API; do not replace automatically with the modern bundle.

## RAP options

| Source | What checked out | What blocks use |
| --- | --- | --- |
| Roblox Economy resale-data | Official, experimental, keyless single-asset read | Not on supported in-experience HTTP endpoint list; effective time missing and legacy data can be old or unavailable |
| RoUtility | Keyless item RAP and dated daily history documented; about 120 requests per minute/IP advertised, lower for heavier routes | No verified data freshness SLA or commercial in-game display grant; no dataset mirroring; prominent attribution required. Direct documentation access returned 403 from the Mac; no retry or circumvention |
| BloxForge | Keyed, 1,000 calls/day free advertised | Up to a day of lag; the example pairs a wrong item name and ID; commercial game usage is not confirmed |
| Rolimon’s | Public lookup exists | Terms restrict automated collection and public/commercial redistribution; no use as fallback |
| RoValra | Free API terms published | Noncommercial scope; not a production fallback |

Roblox returned 4,871,499 Robux for Limited U Red Sparkle Time Fedora (72082328) on 18 December 2026 at 22:23:43 UTC, but its newest returned sale chart point is 2023-08-08 and there is no quote-effective time. This is an observed upstream number, not verified live RAP. Earlier direct reads for Valkyrie Helm and Domino Crown also omitted the quote-effective time. Lowest resale listing, inferred values, and observed historical numbers are not current RAP. No publisher key, external relay, HttpService permission change, public release or game feed was configured.

Recommended production decision: clear supported data source, commercial display and refresh semantics before connecting one bounded server-side shared cache. A quote's effective time and fetch time are separate; missing/stale observations stay unavailable. Do not use external Robux RAP as a Case-Bux payout without a separately approved rule.

Sources: [Roblox search](https://create.roblox.com/docs/reference/engine/datatypes/CatalogSearchParams), [Roblox asset API](https://create.roblox.com/docs/projects/assets/api), [Roblox terms](https://en.help.roblox.com/hc/en-us/articles/115004647846-Roblox-Terms-of-Use), [character appearance](https://create.roblox.com/docs/characters/appearance), [Roblox resale API](https://create.roblox.com/docs/cloud/reference/domains/economy#v1-assets-assetId-resale-data), [in-game HTTP support](https://create.roblox.com/docs/cloud-services/http-service#supported-open-cloud-endpoints), [RoUtility API](https://routility.io/api/docs), [BloxForge API](https://bloxforge-opal.vercel.app/developers), [Rolimon’s terms](https://www.rolimons.com/termsandprivacy), [RoValra API terms](https://bogdan-glitchm.github.io/RoValra-CD/tos/api-tos/).

## Historical footage matches

Use the local Video Examples archive, not fuzzy name substitutions or UGC lookalikes. Five historical accessory metadata records in this group verified directly through Roblox's official asset details API at 22:25 UTC, all creator User/1.

| Source frame | Exact name | Asset ID | Current API classification on check |
| --- | --- | --- | --- |
| Video 7 · 10:10.000 | Silverthorn Antlers | 9255011 | Hat · Limited |
| Video 7 · 10:10.000 | Bombastic Antlers | 147144571 | Hat · Limited |
| Video 7 · 10:10.000 | Adurite Bowler | 628769409 | Hat · Limited U |
| Video 7 · 10:10.000 | Dark Knight Helmet | 76059498 | Hat · Collectible, off-sale; not confirmed classic Limited |
| Video 7 · 13:53.000 | Frenemy | 17173720 | Shoulder · off-sale |
| Video 7 · 10:10.000 | Workclock Headphones | 172309919 | Previously verified official hat |
| Video 6 · 01:15.000 | Dominus Frigidus | 48545806 | Previously verified official Limited U |

Pal Face (Video 7 · 13:53.000, 86485810) is historical evidence only: official legacy asset details returned 404. Several verified video titles are bundles (Korblox Deathspeaker, Crimson Claw: The Vengeful, Magnabot); their bundle IDs are not accessory asset IDs. Where game-only names or visual lookalikes cannot be matched exactly, do not add an official asset record.

## Additional verified classic references

Four more exact matches through the official Roblox item API at 22:25:56 UTC (User/1):

| Source frame | Name | Asset ID | Roblox classification |
| --- | --- | --- | --- |
| Video 6 · 01:44.000 | Dominus Astra | 162067148 | Hat, Limited U, off-sale, no resellers reported |
| Video 6 · 04:19.200 | Eerie Pumpkin Head | 1158416 | Hat, Limited |
| Video 6 · 04:26.100 | Venomshank | 68603324 | Gear, Limited U; reference only |
| Video 7 · 10:10.000 | White Assassin Hood | 76063110 | Hat, Collectible, off-sale; not confirmed classic Limited |

Video 6 at 01:44.000 also shows Dominus Empyreus, Dominus Frigidus, Dominus Infernus, Domino Crown and Red Sparkle Time Fedora, all already in our reference records. A gear title in the original game is not proof that our build can re-use it as a Tool or award.

## Local build

- [Live Catalogue L2 Final Review](Studio%20Test%20Build/Ticket%20Deck%20v4%20-%20Live%20Catalogue%20L2%20Final%20Review.rbxlx), SHA-256 `21176a0f3c5dce8a13a251c0ec06a7891583030209e6201d831f0f6cd3b7ee43`.
- L1 Review 4 rollback SHA-256 `941b110d6f9897716bc19b91da2d5ff0879bd71e112def6f5f81fe3b35c1b4b8`; local backup byte comparison passed. Exactly one client Source changed. Server wear policy and world unchanged.
- 52 distinct reference records; nine new footage-backed official items. Tests compile all 46 scripts. This place was not opened or handed off in Studio this turn.
