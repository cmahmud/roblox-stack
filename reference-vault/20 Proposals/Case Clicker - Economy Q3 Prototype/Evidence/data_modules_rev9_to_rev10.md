# Data-module diff summary (rev 9 → rev 10)

Applied offline on 2026-12-19 from approved L6b outputs (`Case Clicker - Luck L1 Proposal/Evidence/L5 Rolimons RAP refresh/L6b Per-tier values/`).

- Rev 9 backup SHA-256: `8b13c7934a354c3d647902247aa8f071d6460a65d0916b9d828e3c469afe0ed7`
- Rev 10 place SHA-256: `aaaada5734df0f1e3a436a8621a3f8747bb5f2237710258875cbeabb819de329`

## Item values (`CCOfficialCopyData01..08`)

Updated field 5 (`unitValue`) matched by `assetId` against `values_by_item.csv`. All 1,949 items matched (0 unmatched). Asset IDs, item names (including official Roblox item names containing "Ultimate"), weights/tiers (field 4), and field 3 are unchanged.

| Module | Items | Changed |
| --- | ---: | ---: |
| `CCOfficialCopyData01` | 255 | 255 |
| `CCOfficialCopyData02` | 255 | 255 |
| `CCOfficialCopyData03` | 255 | 255 |
| `CCOfficialCopyData04` | 255 | 255 |
| `CCOfficialCopyData05` | 255 | 255 |
| `CCOfficialCopyData06` | 255 | 255 |
| `CCOfficialCopyData07` | 255 | 255 |
| `CCOfficialCopyData08` | 164 | 164 |
| **Total** | **1,949** | **1,949** |

## Case prices (`CCOfficialCopyCaseConfig`)

Updated field 1 of each of the 7 case entries. Weights and total (`7756200`) are unchanged.

| Case | Rev 9 price | Rev 10 price |
| --- | ---: | ---: |
| Common | 8 | 2,500 |
| Uncommon | 17 | 5,000 |
| Rare | 34 | 17,500 |
| Epic | 61 | 50,000 |
| Legendary | 125 | 125,000 |
| Mythical | 825 | 250,000 |
| Divine (was Ultimate) | 6,489 | 1,000,000 |

## Case 7 rename (`TicketDeckV4` only)

| Line (rev 9) | Original | Rev 10 | Reason |
| ---: | --- | --- | --- |
| 626 | `-- Ultimate` | `-- Divine` | Comment |
| 1991 | `names` entry `"Ultimate"` | `"Divine"` | Player-visible case name |
| 2657 | `profiles.Ultimate` | `profiles.Divine` | Motion profile key, matched by `order[tier]` and case name |
| 2659 | `order` entry `"Ultimate"` | `"Divine"` | Motion profile lookup order |
| 5006 | `ownNames` entry `"Ultimate"` | `"Divine"` | Inventory rarity label |
| 8353 | `tiers` entry `"Ultimate"` | `"Divine"` | Auto-Sell rarity label |

No non-item `"Ultimate"` strings remain in `TicketDeckV4`. Official Roblox item names in `CCOfficialCopyData*` and `L7CatalogueData*` were left untouched.
