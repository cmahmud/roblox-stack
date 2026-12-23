# L4 · Official Limited and iconic-item coverage
18 December 2026 · Private local build · Catalogue references, not avatar ownership or Case Clicker drops.

Mahmud noticed that Local Index L3 contained only four Dominus entries: Astra, Empyreus, Frigidus and Infernus. L3's 335 items came from an incremental snapshot, not a full inventory of all first-party releases. Preserve the exact L3 rollback SHA-256 `c87255449c274239abe86410bd2e4afa0f9942bebecfea7b396df002a43eaba6`.

Eight targeted public Roblox searches scoped to CreatorType User / CreatorTargetId 1, explicit category and IncludeNotForSale yielded 177 distinct exact family-title matches. 23 already existed and 154 are new (29 Limited, 31 Limited U, 80 off-sale without a classic Limited flag, 14 other catalogue references). Expected merged index: 489 distinct items. Generic Collectible and off-sale remain separate from classic Limited/U; arbitrary third-party items are excluded. No automatic reward, equip, distribution or ownership changes.

| Family | Exact official matches in response | New in L4 | More Roblox pages? |
| --- | ---: | ---: | --- |
| Dominus | 19 | 15 | No, for this exact scoped search |
| Sparkle Time | 32 | 30 | No |
| Valkyrie | 21 | 18 | No |
| Domino Crown | 13 | 10 | Yes |
| Antlers | 51 | 44 | No |
| Clockwork | 19 | 15 | No |
| Federation | 18 | 17 | No |
| Sword Pack | 5 | 5 | Yes |

Dominus includes Messor #64444871, Vespertilio #96103379, Aureus #138932314, Rex #250395631, Deadly Dark Dominus #3154654707, and two official DIY titles. These are exact names, not manually translated names from the original game. “No more pages” proves traversal completion of that public query only, not that Roblox lists every hidden/delisted release. Full collectible coverage, legacy gear, and a canonical definition of all “iconic” items remain separate. The saved evidence includes item IDs, exact labels, typed category, family, observation UTC and response hash. Keep native paging as an explicit supported way to browse beyond the snapshot; never promise that a keyword closes every variant.

References: [official catalogue search](https://create.roblox.com/docs/cloud/reference/domains/catalog#catalog_get_v2_search_items_details), [native scope and filters](https://create.roblox.com/docs/reference/engine/datatypes/CatalogSearchParams), [Roblox Terms](https://en.help.roblox.com/hc/en-us/articles/115004647846-Roblox-Terms-of-Use).

## Test place
[Open L4 Final Review in Roblox Studio](Studio%20Test%20Build/Ticket%20Deck%20v4%20-%20Live%20Catalogue%20L4%20Final%20Review.rbxlx). SHA-256 `68dfe5daadfdeb9bde7e753f21e6b2e52d28efcfb5c74bc7db9dc682328b91bc`. Exact binary reversal proves only the catalogue client changed; the server is identical. All 46 scripts compiled. Local Index has 489 IDs, 251 with Limited and 85 with Limited U flags; the 25 old Legacy tags remain unchanged. Case-insensitive title search includes literal variants and multi-family names; enter Iconic to filter the tagged family slice. Use the explicit Search Roblox action from an empty local result, or the Live Roblox tab for further discovery. L4 still needs a native Studio playtest; the running L3 was left untouched.
