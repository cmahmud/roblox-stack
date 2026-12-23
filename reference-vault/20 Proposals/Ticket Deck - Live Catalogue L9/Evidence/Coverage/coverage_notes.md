# L9 coverage reconciliation — notes

**Status:** evidence only. Nothing here is merged into the master index, the L4/L5/L8
places, or any wear list. Owner review decides what, if anything, becomes an index row.

**Working set:** `Project Knowledge/20 Proposals/Ticket Deck - Live Catalogue L9/Evidence/Coverage/`
**Index read (unmodified):** `Ticket Deck - Live Catalogue L6/Catalogue Audit/Case Clicker - Master Item Catalogue.csv`
(2,644 rows = 2,573 `verified_official` + 71 `unresolved_historical`; all 2,573 IDs unique).

**Endpoints used (documented, unauthenticated, single-threaded):**
- `GET https://catalog.roblox.com/v1/search/items/details` — `CreatorType=User`,
  `CreatorTargetId=1`, `IncludeNotForSale=true`, `Limit=30`, cursor paging.
- `GET https://economy.roblox.com/v2/assets/{id}/details` — creator confirmation.
No cookies, credentials, XSRF, third-party or paid services. Generic User-Agent.

## Request budget and throttling
| Phase | Requests | 429 retries | 5xx retries | rate-limit sleeps |
|---|---|---|---|---|
| step1 iconic sweep (15 keywords) | 35 | 0 | 0 | 0 |
| step2 unresolved-name search (70 names) | 163 | 0 | 0 | 0 |
| step6 candidate details | 114 | 0 | 0 | 0 |
| step7 unresolved-twin details | 13 | 0 | 0 | 0 |
| **total** | **325** | **0** | **0** | **0** |

Pacing: ≥6.5 s between searches, ≥3.2 s between asset-details calls, both inside the
stated ceilings (≤10/min, ≤20/min). Every response was appended to a `raw/*.jsonl`
checkpoint with endpoint, params, status, UTC timestamp and response sha256, so any
phase resumes without repeating work.

## Artifacts
- `raw/search_pages.jsonl` (35) — iconic-sweep search pages.
- `raw/unresolved_search_pages.jsonl` (163) — unresolved-name search pages.
- `raw/asset_details.jsonl` (114) — details for every proposed candidate.
- `raw/unresolved_name_details.jsonl` (13) — details for exact-name twins that are not candidates.
- `raw/iconic_missing.json`, `raw/iconic_diff.txt` — per-keyword sweep diff vs the index.
- `raw/unresolved_classified.json` — per-row classification.
- `raw/probe_pages.jsonl` — bounded probe of the server cursor cap (see limits).

## 1. Iconic-family sweep result
15 keywords, 775 distinct User/1 items, 304 already in the index, 471 absent.
Only **one** absent item carries a Limited/Limited U restriction, and it is a **Bundle**
(`273052457652316`), which is out of scope for an asset-level catalogue.
Per keyword (swept / in index / absent): dominus 96/30/66, valkyrie 31/21/10,
domino 21/14/7, sparkle_time 132/54/78, federation 31/25/6, antlers 59/51/8,
clockwork 20/19/1, fedora 233/59/174, korblox 84/14/70, ban_hammer 20/4/16,
tablet 22/20/2, intern 36/5/31, admin 6/1/5, bloxy 19/2/17, eggmin 10/1/9.

Cross-check over everything collected (sweep + unresolved searches):
**0 Limited/Limited U User/1 *assets* are missing from the index.** The Dominus family
in particular is complete at the asset level (all 30 in-index dominus hits are the
classic pedestal hats; the absent ones are newer variants, bundles and non-hats).

## 2. New in-scope candidates — `coverage_candidates.csv` (114 rows)
All 114 are `creator_type=User`, `creator_id=1`, `details_verified_utc` + sha256 present
(each confirmed through economy details, not just search), all off sale, all with
pre-2013 ID space, asset types 8 (hat) ×113 and 19 (gear) ×1.
- **Limited / Limited U: 0.**
- Off-sale classic / Collectible: 114 — 21 from the iconic sweep (13 korblox, 4 sparkle time,
  3 domino, 1 dominus+fedora pair), 93 recovered while resolving historical names
  (fedoras, bowlers, bluesteel/bombastic/sparkle-time series, Headstack, Ares,
  Dragon Ninja Mask, Fake Chartreuse Periastron Gamma).
These are *curated* ("collector-plausible classical stock absent from the index"), not a
claim of completeness: the fedora/bowler searches alone returned far more off-sale
variants than a curated list should carry. The `why_in_scope` column carries the per-row
argument, and the theme/brand exclusions are in `scripts/step5_build_candidates.py`
and `scripts/step5b_unresolved_candidates.py`.

## 3. Unresolved reconciliation — `unresolved_review.csv` (71 rows)
| Classification | Rows |
|---|---|
| `exact_name_user1_match` | 15 |
| `multiple_matches` | 1 |
| `bundle_only` | 3 |
| `no_user1_match` | 52 |
| **Total** | **71** |

Reading of the 15 exact matches (all confirmed with economy details):
- **9 already indexed** — the historical name is an alias of an existing verified row:
  Dominus Infernus 31101391, Archduchess of the Federation 878889105,
  Neon Rainbow Phoenix 261827192, Bluesteel Fedora 98346834,
  Neon Lights Bowler and Mustache 187845483, Peppermint Top Hat 332746408,
  Dedrick Edmond Darcy V 54933878, Warthulu 17449580.
  Recommendation: alias link only, no new row.
- **2 proposed as candidates** — Ares 58261078 and Dragon Ninja Mask 74175019, both
  official `Collectible` (not Limited), off sale.
- **4 confirmed twins but not proposed** — Bombastic Top Hat 2705871022 (off sale, but
  neither Limited nor a classic pedestal hat), Panda 27369187, 8-Bit Jack O' Lantern
  1117743018 and Gourdphones 2463694214 (all still purchasable). A name matches, but a
  tile label does not prove the historical inventory tile was that asset and the row
  notes say identity is unverified — so those rows stay unresolved.
- **1 more twin not proposed** — Bandana 1369338 (off sale, not Limited). A dozen other
  generic off-sale `Bandana`-prefixed BLOXcon/year variants exist; forcing one would be a
  guess, so HIST-100 stays unresolved.
- `multiple_matches`: HIST-081 Headstack → 1080950 and 1080942, both off-sale hats.
  Both are listed as candidates; an owner must decide which (if either) the tile shows.
- `bundle_only`: Epic Face, Nibbles Devourer of Worlds, Clown School Dropout — exact name
  exists only as a User/1 Bundle, which is out of scope. Leave as bundle-only reference.
- `no_user1_match` (52): 48 return User/1 results but none with the exact name; 4 return
  no printable result at all (HIST-050 "Pathos [partial read]", HIST-056 "c:" — under the
  3-character minimum, HIST-070 "Ghosdeer", HIST-102 "Headache"). Recommendation for all
  52: keep unresolved. Renamed/removed records, game-only tile labels and truncated
  readings all look like this — no near-match was forced.

## 4. Limits and non-claims
- Search is keyword/category scoped, not exhaustive. L6 already recorded a
  `roblox_1000_result_server_cap` on broad hat partitions; `raw/probe_pages.jsonl`
  documents the same cursor wall here, so absence from these results is **not** proof
  an item does not exist.
- Bundle rows and off-sale non-Limited items are excluded from the candidate rule by
  design; that is a scope decision, not a finding.
- Every "exact name" hit is a *name* match. Only the two Collectible rows are argued as
  identity candidates, and even they need owner sign-off.
- Nothing was written outside the owned folder; the place files, index and wear lists
  are untouched. No Studio session, no network source other than the two endpoints above.

## Reproduce
```
cd ".../Ticket Deck - Live Catalogue L9/Evidence/Coverage"
python3 -u scripts/step1_iconic_sweep.py         # resumes from raw/search_pages.jsonl
python3 -u scripts/step1b_iconic_diff.py
python3 -u scripts/step2_unresolved_search.py    # resumes from raw/unresolved_search_pages.jsonl
python3 -u scripts/step5_build_candidates.py     # -> 21 curated iconic candidates
python3 -u scripts/step5b_unresolved_candidates.py
python3 -u scripts/step6_verify_details.py       # details confirm + sha256
python3 -u scripts/step4_classify_unresolved.py
python3 -u scripts/step7_write_unresolved_review.py
```
Each phase is idempotent and honours `Evidence/SIGNAL_hard_stop` if present.
