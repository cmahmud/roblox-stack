# Case Clicker · Catalogue Audit Summary (Round 1 Fixes Applied)

Generated from verified official Roblox catalog search, single-asset v2 details, and one-time `economy.roblox.com/v1/assets/{id}/resale-data` RAP snapshot. No Roblox Studio files, `.rbxlx`, gameplay code, or `Input Backup/` files were modified.

## Parallel Worker Inputs
- `_work/historical_roster.csv`: PRESENT (115 rows)
- `_work/significance_candidates.csv`: PRESENT (60 rows)

## Before / After Totals
- **Baseline (`Case Clicker - L6 Complete Item List.csv`):** 489 unique asset IDs
- **Master Item Catalogue total rows:** 2644
  - `retained`: 487
  - `retained_corrected`: 2
  - `new`: 2155
  - `merged_duplicate`: 0
- **Out-of-scope keyword hits (`_work/out_of_scope_keyword_hits.csv`):** 662 ({'bundle_not_asset': 121, 'non_limited_not_baseline_sig_hist': 527, 'modern_collectible_not_baseline_sig_hist': 14})
- **Catalogue Exceptions total rows:** 187
- **Unresolved historical / custom rows:** 71

## Counts by `limited_class`
| Class | Count |
| --- | ---: |
| Limited U | 1263 |
| Limited | 1152 |
| Not limited | 155 |
| Unknown | 73 |
| Modern collectible | 1 |

## Counts by `category`
| Category | Count |
| --- | ---: |
| Hat | 1706 |
| Gear | 319 |
| Face accessory | 174 |
| Back | 121 |
| Neck | 100 |
| (blank) | 71 |
| Shoulder | 57 |
| Hair | 49 |
| Front | 24 |
| Waist | 15 |
| JacketAccessory | 3 |
| Classic Face | 2 |
| DressSkirtAccessory | 2 |
| SweaterAccessory | 1 |

## Counts by `row_type`
| Row type | Count |
| --- | ---: |
| verified_official | 2573 |
| unresolved_historical | 71 |

## RAP Snapshot Coverage & Change vs. 11 Archived Receipts
- `snapshot_quote_effective_utc` is intentionally blank on all rows because Roblox's `resale-data` endpoint does not expose a quote-effective timestamp.

| `rap_change` | Count |
| --- | ---: |
| added | 2309 |
| none | 324 |
| unchanged | 11 |

| `snapshot_rap_status` | Count |
| --- | ---: |
| verified_positive | 2320 |
| not_applicable | 156 |
| unsupported | 79 |
| unresolved_asset_id | 71 |
| no_rap_returned | 16 |
| conflicting_data | 2 |

## Exceptions Summary
| Exception type | Count |
| --- | ---: |
| rap_blank | 95 |
| unresolved_historical | 71 |
| family_member_missing_added | 16 |
| class_conflict | 3 |
| baseline_correction | 2 |

## Search Coverage Table
| Query key | Pages | Items returned | Unique User/1 IDs | Hit cap | Stop reason |
| --- | ---: | ---: | ---: | --- | --- |
| `cat11_sub22_neck_st2` | 4 | 101 | 101 | no | completed_end_of_cursor |
| `cat11_sub23_shoulder_st2` | 2 | 56 | 56 | no | completed_end_of_cursor |
| `cat11_sub24_front_st2` | 1 | 23 | 23 | no | completed_end_of_cursor |
| `cat11_sub25_back_st2` | 4 | 112 | 112 | no | completed_end_of_cursor |
| `cat11_sub26_waist_st2` | 1 | 15 | 15 | no | completed_end_of_cursor |
| `cat11_sub21_faceacc_st2` | 6 | 165 | 165 | no | completed_end_of_cursor |
| `cat18_sub20_hair_st2` | 2 | 49 | 49 | no | completed_end_of_cursor |
| `cat18_sub10_faces_st2` | 1 | 0 | 0 | no | completed_end_of_cursor |
| `cat11_sub5_gear_st2` | 11 | 320 | 320 | no | completed_end_of_cursor |
| `cat11_sub54_head_st2_default` | 34 | 1000 | 1000 | yes | roblox_1000_result_server_cap (1000 items at p34) |
| `cat11_sub54_head_st2_sort3` | 34 | 1000 | 1000 | yes | roblox_1000_result_server_cap (1000 items at p34) |
| `cat1_all_st2_sort3` | 34 | 995 | 995 | yes | roblox_1000_result_server_cap (995 items at p34) |
| `kw_dominus` | 4 | 96 | 96 | no | completed_end_of_cursor |
| `kw_valkyrie` | 2 | 31 | 31 | no | completed_end_of_cursor |
| `kw_domino` | 1 | 21 | 21 | no | completed_end_of_cursor |
| `kw_sparkle_time` | 5 | 132 | 132 | no | completed_end_of_cursor |
| `kw_federation` | 2 | 31 | 31 | no | completed_end_of_cursor |
| `kw_antlers` | 2 | 59 | 59 | no | completed_end_of_cursor |
| `kw_clockwork` | 1 | 20 | 20 | no | completed_end_of_cursor |
| `kw_workclock` | 1 | 2 | 2 | no | completed_end_of_cursor |
| `kw_fedora` | 8 | 233 | 233 | no | completed_end_of_cursor |
| `kw_crown` | 11 | 305 | 305 | no | completed_end_of_cursor |
| `cat11_sub54_head_st2_sort1_fav` | 34 | 1000 | 1000 | yes | roblox_1000_result_server_cap (1000 items at p34) |
| `cat11_sub54_head_st2_sort2_best` | 34 | 1000 | 1000 | yes | roblox_1000_result_server_cap (1000 items at p34) |
| `cat11_sub54_head_st2_sort4_pasc` | 34 | 1000 | 1000 | yes | roblox_1000_result_server_cap (1000 items at p34) |
| `cat11_sub54_head_st2_sort5_pdesc` | 34 | 1000 | 1000 | yes | roblox_1000_result_server_cap (1000 items at p34) |
| `cat11_sub54_head_st2_sort0_rel` | 34 | 1000 | 1000 | yes | roblox_1000_result_server_cap (1000 items at p34) |
| `price_hat_0_1000` | 7 | 198 | 198 | no | completed_end_of_cursor |
| `price_hat_1001_2500` | 7 | 207 | 207 | no | completed_end_of_cursor |
| `price_hat_2501_5000` | 8 | 237 | 237 | no | completed_end_of_cursor |
| `price_hat_5001_10000` | 8 | 212 | 212 | no | completed_end_of_cursor |
| `price_hat_10001_25000` | 7 | 191 | 191 | no | completed_end_of_cursor |
| `price_hat_25001_50000` | 5 | 125 | 125 | no | completed_end_of_cursor |
| `price_hat_50001_150000` | 5 | 127 | 127 | no | completed_end_of_cursor |
| `price_hat_150001_1000000` | 5 | 133 | 133 | no | completed_end_of_cursor |
| `price_hat_1000001_999999999` | 5 | 132 | 132 | no | completed_end_of_cursor |
| `kw_hat_r1_egg` | 4 | 114 | 114 | no | completed_end_of_cursor |
| `kw_hat_r1_crown` | 3 | 61 | 61 | no | completed_end_of_cursor |
| `kw_hat_r1_fedora` | 7 | 196 | 196 | no | completed_end_of_cursor |
| `kw_hat_r1_noob` | 2 | 36 | 36 | no | completed_end_of_cursor |
| `kw_hat_r1_time` | 2 | 33 | 33 | no | completed_end_of_cursor |
| `kw_hat_r1_headphones` | 2 | 31 | 31 | no | completed_end_of_cursor |
| `kw_hat_r1_dark` | 2 | 32 | 32 | no | completed_end_of_cursor |
| `kw_hat_r1_blue` | 1 | 25 | 25 | no | completed_end_of_cursor |
| `kw_hat_r1_attack` | 1 | 25 | 25 | no | completed_end_of_cursor |
| `kw_hat_r1_santa` | 1 | 25 | 25 | no | completed_end_of_cursor |
| `kw_hat_r1_king` | 1 | 26 | 26 | no | completed_end_of_cursor |
| `kw_hat_r1_sparkle` | 1 | 24 | 24 | no | completed_end_of_cursor |
| `kw_hat_r1_red` | 1 | 23 | 23 | no | completed_end_of_cursor |
| `kw_hat_r1_steampunk` | 1 | 20 | 20 | no | completed_end_of_cursor |
| `kw_hat_r1_black` | 1 | 19 | 19 | no | completed_end_of_cursor |
| `kw_hat_r1_winter` | 1 | 18 | 18 | no | completed_end_of_cursor |
| `kw_hat_r1_ice` | 1 | 18 | 18 | no | completed_end_of_cursor |
| `kw_hat_r1_warrior` | 1 | 18 | 18 | no | completed_end_of_cursor |
| `kw_hat_r1_bowler` | 1 | 18 | 18 | no | completed_end_of_cursor |
| `kw_hat_r1_lord` | 1 | 17 | 17 | no | completed_end_of_cursor |
| `kw_hat_r1_golden` | 1 | 17 | 17 | no | completed_end_of_cursor |
| `kw_hat_r1_knight` | 1 | 19 | 19 | no | completed_end_of_cursor |
| `kw_hat_r1_gold` | 1 | 16 | 16 | no | completed_end_of_cursor |
| `kw_hat_r1_white` | 1 | 17 | 17 | no | completed_end_of_cursor |
| `kw_hat_r1_horns` | 1 | 20 | 20 | no | completed_end_of_cursor |
| `kw_hat_r1_federation` | 1 | 16 | 16 | no | completed_end_of_cursor |
| `kw_hat_r1_faberg` | 1 | 16 | 16 | no | completed_end_of_cursor |
| `kw_hat_r1_bit` | 1 | 15 | 15 | no | completed_end_of_cursor |
| `kw_hat_r1_pink` | 1 | 15 | 15 | no | completed_end_of_cursor |
| `kw_hat_r1_ninja` | 1 | 16 | 16 | no | completed_end_of_cursor |
| `kw_hat_r1_green` | 1 | 15 | 15 | no | completed_end_of_cursor |
| `kw_hat_r1_halloween` | 1 | 15 | 15 | no | completed_end_of_cursor |
| `kw_hat_r1_purple` | 1 | 15 | 15 | no | completed_end_of_cursor |
| `kw_hat_r1_assist` | 1 | 0 | 0 | no | completed_end_of_cursor |
| `kw_hat_r1_night` | 1 | 14 | 14 | no | completed_end_of_cursor |
| `kw_hat_r1_roblox` | 1 | 13 | 13 | no | completed_end_of_cursor |
| `kw_hat_r1_fire` | 1 | 13 | 13 | no | completed_end_of_cursor |
| `kw_hat_r1_day` | 1 | 14 | 14 | no | completed_end_of_cursor |
| `kw_hat_r1_bucket` | 1 | 13 | 13 | no | completed_end_of_cursor |
| `kw_hat_r1_beanie` | 1 | 13 | 13 | no | completed_end_of_cursor |
| `kw_hat_r1_monster` | 1 | 13 | 13 | no | completed_end_of_cursor |
| `kw_hat_r1_robot` | 1 | 13 | 13 | no | completed_end_of_cursor |
| `kw_hat_r1_bunny` | 1 | 15 | 15 | no | completed_end_of_cursor |
| `kw_hat_r1_dragon` | 1 | 13 | 13 | no | completed_end_of_cursor |
| `kw_hat_r1_star` | 1 | 13 | 13 | no | completed_end_of_cursor |
| `kw_hat_r1_wizard` | 1 | 12 | 12 | no | completed_end_of_cursor |
| `kw_hat_r1_dominus` | 1 | 12 | 12 | no | completed_end_of_cursor |
| `kw_hat_r1_iron` | 1 | 11 | 11 | no | completed_end_of_cursor |
| `kw_hat_r1_ultimate` | 1 | 17 | 17 | no | completed_end_of_cursor |
| `kw_hat_r1_baseball` | 1 | 12 | 12 | no | completed_end_of_cursor |
| `kw_hat_r1_rainbow` | 1 | 11 | 11 | no | completed_end_of_cursor |
| `kw_hat_r1_soldier` | 1 | 11 | 11 | no | completed_end_of_cursor |
| `kw_hat_r1_antlers` | 1 | 10 | 10 | no | completed_end_of_cursor |
| `kw_hat_r1_eye` | 1 | 14 | 14 | no | completed_end_of_cursor |
| `kw_hat_r1_frozen` | 1 | 10 | 10 | no | completed_end_of_cursor |
| `kw_hat_r1_skull` | 1 | 9 | 9 | no | completed_end_of_cursor |
| `kw_hat_r1_pumpkin` | 1 | 9 | 9 | no | completed_end_of_cursor |
| `kw_hat_r1_crystal` | 1 | 10 | 10 | no | completed_end_of_cursor |
| `kw_hat_r1_circlet` | 1 | 9 | 9 | no | completed_end_of_cursor |
| `kw_hat_r1_visor` | 1 | 9 | 9 | no | completed_end_of_cursor |

## Completeness Gaps (Completeness Is NOT Provable)
- **Completeness is not provable via public catalog search.** Roblox's `catalog.roblox.com/v1/search/items/details` enforces a server-side 1,000-result cursor cap per query/sort order and may omit deleted/legacy assets, non-indexed items, and unpriced off-sale items with no resellers whose names contain none of the 60 queried tokens.
- **Round 2 coverage closure (C1–C3):**
  - **Extra Hat `SortType` partitions (`sort0,1,2,4,5`):** **+221** raw Limited/Limited U IDs (all 5 hit the 1,000-result cap; 220 newly snapshotted via `resale-data`).
  - **C1 Hat price bands (`0..999,999,999`, 9 bands):** **0** new IDs; **0/9** hit the 1,000 cap (every priced band completed cleanly to end of cursor).
  - **C2 Hat keyword tokens (Round 1, 60 tokens):** **0** new IDs; **0/60** hit the 1,000 cap. Round 2 skipped per `<5` stop rule.
  - **C3 Other subcategories (`neck`, `shoulder`, `front`, `back`, `waist`, `faceacc`, `hair`, `faces`, `gear`):** **0** hit the 1,000 cap.
  - **Partitions that still hit the 1,000 cap:** `cat11_sub54_head_st2_default`, `cat11_sub54_head_st2_sort3`, `cat11_sub54_head_st2_sort1_fav`, `cat11_sub54_head_st2_sort2_best`, `cat11_sub54_head_st2_sort4_pasc`, `cat11_sub54_head_st2_sort5_pdesc`, `cat11_sub54_head_st2_sort0_rel`, `cat1_all_st2_sort3`.
- **Search vs. details reconciliation:** 461/489 baseline IDs confirmed by search; 28 missing from search verified HTTP 200 (`User/1`) via `economy.roblox.com/v2/assets/{id}/details` (1 baseline Limited `1158416` Eerie Pumpkin Head missed by search cap, logged as `search_coverage_gap`). Total verified `details` calls: 72/72 HTTP 200 (`User/1`).
- **Remaining gap:** Only unpriced, off-sale, no-reseller Limited/Limited U hats whose names lack all 60 queried tokens (plus any deleted/non-indexed legacy assets) could still sit outside this enumeration.
- Bundles (`itemType=Bundle`) are excluded from the asset namespace and logged in `_work/out_of_scope_keyword_hits.csv`.
- `resale-data` does not expose a quote-effective timestamp.

## Spot Checks
| Asset ID | Item name | Class | Off-sale | Resellers | Snapshot RAP | Status | Older RAP | Change |
| --- | --- | --- | --- | --- | ---: | --- | ---: | --- |
| `21070012` | Dominus Empyreus | Limited U | yes | yes | 13577229 | `verified_positive` | 13577229 | `unchanged` |
| `48545806` | Dominus Frigidus | Limited U | yes | yes | 28059680 | `verified_positive` | (blank) | `added` |
| `162067148` | Dominus Astra | Limited U | yes | no | 14321557 | `verified_positive` | (blank) | `added` |
| `16598440` | Red Bow Tie | Limited U | yes | yes | 32459 | `verified_positive` | (blank) | `added` |
| `72082328` | Red Sparkle Time Fedora | Limited U | yes | yes | 4871499 | `verified_positive` | (blank) | `added` |
| `76059498` | Dark Knight Helmet | Unknown | yes | no | (blank) | `conflicting_data` | (blank) | `none` |
| `10468797` | Ban Hammer | Not limited | yes | unknown | (blank) | `not_applicable` | (blank) | `none` |
| `86485810` | Pal Face | Not limited | yes | unknown | (blank) | `not_applicable` | (blank) | `none` |
| `(blank)` | Hood of the Ancient Frost Mage | Unknown | unknown | unknown | (blank) | `unresolved_asset_id` | (blank) | `none` |

## Acceptance Checks (1–11)
1. **All 489 baseline IDs present:** PASS
2. **No duplicate `roblox_asset_id` in master:** PASS
3. **All `snapshot_rap_robux` blank or positive integers:** PASS
4. **Every non-blank snapshot has `verified_positive`, URL, UTC, SHA:** PASS
5. **`older_rap` columns match the 11 receipts:** PASS
6. **Every Limited/Limited U row has `creator_id=1` / `creator_type=User`:** PASS
7. **Input Backup SHA-256 unchanged:** PASS
8. **No Bundle / non-asset rows in master:** PASS
9. **`significance_class` ∈ enum or blank:** PASS
10. **Count `primary_off_sale=no` among non-Live Limited/Limited U == 0:** PASS
11. **Master rows not satisfying F1 == 0:** PASS
12. **Every "ROBLOX Tablet" with winner/prize description has `contest_prize`:** PASS
