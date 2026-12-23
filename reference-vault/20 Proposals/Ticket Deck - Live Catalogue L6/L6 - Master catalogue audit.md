# L6 · Master catalogue audit

18–19 December 2026 UTC · CSV/data work only. No Studio, gameplay, price, Case-Bux or publication changes. Research reference, not a reward pool, ownership record or rights clearance.

## Files
- [[20 Proposals/Ticket Deck - Live Catalogue L6/Catalogue Audit/Case Clicker - Master Item Catalogue.csv|Master Item Catalogue]] · 2,644 rows: one per verified asset ID plus 71 unresolved historical rows (`HIST-###`, blank asset ID).
- [[20 Proposals/Ticket Deck - Live Catalogue L6/Catalogue Audit/Case Clicker - Catalogue Exceptions.csv|Catalogue Exceptions]] · 187 rows: blank-RAP Limiteds, unresolved historical items, class conflicts, baseline corrections, added family members.
- [[20 Proposals/Ticket Deck - Live Catalogue L6/Catalogue Audit/Audit Summary.md|Audit Summary]] · full counts, coverage table per query, spot checks and gaps.
- `Catalogue Audit/Input Backup/` · byte-verified copies of the 489-row L6 list (`b909f1f4…944d`), saved coverage CSV, RAP receipts and this deck's provenance note.
- `Catalogue Audit/_work/` · raw API responses with SHA-256, checkpoints, coverage queries, family check, historical roster, significance candidates, out-of-scope keyword hits and build scripts.

## Scope and identity
- Official items require creator type User and creator ID 1 from the raw API response, never the display name. All 2,573 asset rows pass.
- Included: every classic Limited (1,152) and Limited U (1,263) found; all 489 baseline rows (487 retained, 2 corrected, 0 merged); non-limited official items only when significant (off-sale classic, admin, staff program, contest prize, event) or evidenced in original Case Clicker footage. Bundles and 662 ordinary keyword hits were excluded.
- `official_roblox_origin`, `case_clicker_historical_evidence` and `current_build_access` are separate fields. 2,155 new rows are "Not in L6 build". A catalogue row or temporary wear option is not ownership or a case drop.
- Significance: 47 classic off-sale, 33 contest prize (incl. all 20 ROBLOX Tablets and Domino Crown, from official descriptions), 3 event prize, 3 discontinued/exclusive, 2 staff program, 1 admin (Ban Hammer).
- Name-only footage matches are marked "display-name match; identity link unconfirmed". Ban Hammer is visible as a ×28 tile in video 8 at 06:27.8/06:29 ([[20 Proposals/Ticket Deck - Inventory I1/I1 - Footage review/Inventory 8 scrolling and context.png|frame]]); its link to Gear 10468797 is name-based.
- Correction to [[20 Proposals/Ticket Deck - Live Catalogue L1/L2 - Official coverage and RAP|L2]]: Pal Face (86485810) and Blue Galaxy Gaze (440739518) now resolve as User/1 Classic Faces through the economy asset-details route.
- Dark Knight Helmet (76059498) and White Assassin Hood (76063110) conflict between search (Collectible) and details (Limited U); class Unknown, RAP withheld.

## RAP snapshot (Robux)
- One-time read of the documented Economy `resale-data` route, one request per Limited/Limited U, within published limits, zero 429s. No cookies, credentials, third-party sources or undocumented routes. Frozen; no ongoing feed.
- 2,320 verified positive values: 2,309 added, 11 identical to the older dated receipts (kept in separate `older_rap_*` columns), 0 updated.
- Blank, never zero: 156 not applicable, 79 unsupported (HTTP 400, mostly modern Limiteds), 71 unresolved asset ID, 16 null RAP, 2 conflicting data.
- The source exposes no quote-effective time; retrieval time does not prove freshness. Identical values for all 11 archived items suggest the endpoint can be stale. Robux RAP is not a Case-Bux value.

## Completeness gaps
- Default and popularity-sorted Hat searches hit Roblox's 1,000-result cursor cap. Nine price bands (none capped) returned 1,562 of the 1,574 known Hat Limiteds; 60 keyword partitions found nothing new. An off-sale, unpriced, no-reseller Limited matching none of the keywords, or a deleted/unindexed asset, cannot be ruled out.
- Most footage evidence comes from existing notes; the roster worker could not view images. `Catalogue Audit/_work/roster_notes.md` lists frames still needing human review.
- Prior guidance in [[30 References/Catalogue Terms|Catalogue Terms]] still applies: no redistribution or bulk-collection right was confirmed with Roblox.

## Verification
12 acceptance checks passed (baseline retention, no duplicate IDs, positive-or-blank RAP matching raw responses, receipt preservation, User/1 identity, no bundles, single-value significance, off-sale derivation, scope filter, unchanged input hashes). Independent review (Astra low, separate account) confirmed against raw evidence; its one finding (Tablet contest prizes) was fixed.

Related: [[L6 - Marketplace layout and price provenance]] · [[L6 - Saved price coverage.csv]] · [[L6 - Dated Roblox RAP receipts.json]]
