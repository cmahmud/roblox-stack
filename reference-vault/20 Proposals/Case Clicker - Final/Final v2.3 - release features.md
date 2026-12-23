# Final v2.3 - release features

**NOT READY FOR LAUNCH.** v2.3 is a separate local validation candidate, not published. The QA-free v2.2.1 canonical file was not replaced while review and Studio gates remain open. No assets uploaded, no sales enabled, no T3 used.

## Exact builds

- Canonical base and byte-verified rollback SHA-256: `de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd`.
- Rollback: `Backups/Final v2.2.1 - verified before v2.3.rbxlx`.
- Reviewed local candidate: `Studio Test Build/Case Clicker - v2.3 validation candidate.rbxlx`.
- Candidate SHA-256: `d6a4337528809ae8598ed54438b5ee1a2f68bbcd15245769e082a836919e8930`.
- Builder: `Evidence/build_v23.py`; inputs in `Evidence/v23_support/`. Rebuild against the exact rollback using `--backup <rollback> --out <fresh directory under /private/tmp> --evidence <Evidence> --deps <Evidence/v23_support> --before-image <Evidence/Studio/v2.3-plaza-before.jpg> --removals <Evidence/v2.3-rotunda-removal-manifest.json>`. Source mirror is `Evidence/v2.3-candidate-place_sources.luau`. The canonical v2.2.1 mirror remains separate. Source diff, CRC/length manifest and SHA log are in Evidence.

## Implementation and measurements

- **Plaza:** Removed 139 named rotunda instances. The exact list and original photo precede removal. Two existing plaza disks and planters stayed, as did surrounding terrain, paths, trees, bridge and water. Added four white faceted freestanding boards: Case-Bux, inventory RAP, Rebirths and Tix. The server maps exact integer values (floors Tix) and refreshes top 50 per stat across servers when live, within OrderedDataStore budgets; local Studio displays local-session rankings and does not write them to Roblox.
- **R4 port:** Removed stale post-ack reward redraw and action-version invalidation from the old Open Again footer callback so only the receipt presenter renders a committed opening. No QA or Admin paths, test entitlements, or source from the private place were brought over.
- **Sell All:** Previous inventory UI awaited one Sell request per stack against a per-action rate bucket (burst 10, refill 4/s) and could report partial success. The replacement sends one inventory-versioned request; the server checks the current rows, keeps locked/equipped items, validates exact wallet headroom, updates wallet and inventory once and emits one payout delta. No eligible stack means zero credit. Headless: 1, 100 and stress-fixture 2,081 distinct rows; the latter sold 2,078 rows and paid 3,040,873,181 once. The 2,081-row fixture is not a claim that the current 1,949-slot gameplay catalogue can contain that many unique stacks.
- **Rapid input:** Removed action throttles on opens, sales, upgrades, equipment and rebirth, retained validation, deduplication, normal animation lock, and guardrails on settings, snapshots, radio and tag edits. Held upgrade repeats after 0.38 s and works through normal server intents. Skip queues 16 explicit repeats behind one in-flight request, re-quotes each and never auto-retries a failed request. Case-Bux tapping retains 4 starting tokens, 12/s refill, hard limit 16/s; headless accepted 123 of 1,000 attempts at 100/s over 10 simulated seconds. Fifty rapid sequential server actions of each tested category settled exactly. This is not a guarantee for mixed clicks while an earlier result action awaits acknowledgment.
- **Daily:** UTC-day, server-only one claim; next day adds one to the streak, missed date starts it over, seven-day repeating table. Safe additive defaults for legacy saves. Keep older writing servers out of future rollouts so they do not discard unknown profile fields. Provisional Day 1–7 Case-Bux: **2,500 / 3,500 / 5,000 / 6,500 / 8,500 / 12,500 / 50,000**. No paid route, items, Tix or luck. Owner approval of amounts still required.
- **Multi-Open:** One authoritative debit and atomic grant; independent distribution at the current Case Luck with duplicate grouping via a batched multinomial sampler. Highest tier then highest unit value breaks ties for the reel target. Quantity 1 preserves the single reward. Batch receipt includes a compact scrollable results list, total, Sell per item/Sell All Results, Equip, Keep All and Open Again. Receipt-specific checks prevent old actions from selling new arrivals; sales preserve locked/equipped stacks.
- **Economy:** 42 million simulated independent draws across all cases at zero/max Luck. Base observed **137.8193–138.0971%** against unchanged means **137.9987–138.0000%**. Max-Luck observed **155.6676–194.7037%** against unchanged means **155.7698–194.5971%**; each case within the test’s seeded tolerance. Maximum reachable sampled quote quantity **183,400,659**. Detached benchmark median incremental **9.336 ms per maximum-quantity open** (rbx-headless, including receipt generation and representative JSON serialization; not native FPS, Roblox wire timing, or a cold-network guarantee). Largest measured result was 836 groups.
- **Images:** Native thumbnail preloads for winner, reel art and grouped items; the mounted result shows a loading veil until the first visible art resolves, with failure fallback. Cold Skip and scrolling rows require further validation.

## Gates and review

- Existing project lints and retired-QA guard: PASS. `luau-lsp` 1.70.1: 0 new non-Roblox unknown globals and 0 syntax errors (existing standalone type diagnostics remain). rbx-headless 0.6.1: 92/92 compile, **18/18** suites with two jobs including deliberate failing controls. Full per-test evidence in `Evidence/v2.3-headless-gates.txt`.
- Independent review used GPT-6.2 Astra Ultra (two rounds; not a builder). GPT-6.3 launches rejected on this ChatGPT-account runtime, so implementation used GPT-6.2 Astra Ultra workers. No T3. Round 1 raised repeat input, result-sale protections, departure ranks, replay, artwork and sale disclosure. Candidate adds a Skip queue with backpressure, wear roster checks, captured quote version and Don't ask again, compact replay metadata/resync, bounded departure handling and explicit off-sale labels.
- **Round 2 did not clear release:** distinct reward-row presses can still disappear while a prior sale is pending; replay can show a false SOLD +0; an exhausted rank write can remain stale until the user rejoins, and a closing projection may precede a failed durable save; cold/newly scrolled artwork readiness is not proven. Unbounded 20/s across server round trips is not guaranteed. No live cross-server rank or two-account release test was run. Keep launch status blocked.

## Roblox Open Cloud

Universe **10791243107**, place **133744165255328** verified **PRIVATE** before and after. Verified off-sale defaults: Skip Animation (2132254734) **399**, VIP (2129926683) **399**, Radio (2130628928) **149**, Custom Tag (2130766771) **99** Robux. All four `isForSale=false` before and after. No place publication, uploads or ownership changes. The hosted version was not replaced. See `Evidence/v2.3-open-cloud-prices.txt`.

## Studio

- **PASS on prior staged revisions, not claimed as exact-final parity:** actual local Play showed all four boards constructed and local ranks populated, normal Common opened once (10,000 → 7,500), real reward thumbnail and actions, same reward visible in emulated iPhone 17 Pro portrait (401×778) and landscape (750×381). Desktop Shop showed all four target prices, with correct off-sale detail. Normal reel and reward photos in Evidence.
- **PASS on corrected Daily UI:** first live local Play made issue visible (Daily button hidden by false modal state), corrected in reviewed candidate. Repeated Claim paid exactly 2,500 once (10,000 → 12,500), displayed 1-day streak and countdown, and rendered in iPhone portrait. Recorded with a disposable, unpublished Studio profile, not live account data.
- **Unverified on the exact release candidate:** full high-rate mixed UI inputs across a delayed acknowledgment; all phone variants of multi-result/Shop and exact uncached network behavior; large ordinary-use inventory Sell All at 2,000+ (headless stress only); hosted OrderedDataStore and ownership/persistence. Do not substitute emulator/test-double claims for live evidence.

## Additional Studio evidence: isolated presentation fixture

This throwaway, unpublished Play copy used the reviewed v2.3 gameplay source and a separately seeded wallet, Multi-Open level and Skip entitlement for exercise only. It was never saved over the candidate or published. It does not prove paid entitlement handling or live DataStore writes.

| Check | Studio result |
| --- | --- |
| Normal 10-copy reel and summary | PASS on fixture. The actual reel led to a 10-item grouped receipt worth 31,274 Case-Bux. |
| Sell one and Sell All Results | PASS on fixture. The first result was sold, then the rest paid 20,075; sold state and the footer remained visible. |
| Skip MAX / 1,000 copies | PASS on fixture. No reel; 1,000 copies grouped into 358 entries, with a 3.68M abbreviated total. |
| Skip Open Again burst | PASS for this local run: ten UI click operations spaced with 50 ms waits produced ten distinct successful Open Again acknowledgments, each at quantity 1,000. The tool and rendering add overhead, so this is not a measured sustained 20/s. Round-two mixed-input defect remains. |
| Inventory Sell All | PASS on fixture: one UI activation and one successful acknowledgment sold 11,000 copies for exactly 39,021,842 Case-Bux. |
| Held Upgrade | PASS on fixture: a single 1.2-second press advanced Click Power from its default 0 to level 9, with the button still responding afterward. |
| Phone reward layout | PASS visually for the 1,000-copy receipt in iPhone 17 Pro portrait and landscape; art and controls visible after assets loaded. |
| Cold thumbnails | FAIL immediate display in this fixture: both normal batch and Skip batch captures initially showed “Loading artwork…” before settled art. Fallback and transition were truthful; the latency target is not satisfied. |
| Studio play errors | No error entries in the client log read after the fixture tests. Other Studio/editor warnings are not covered by this check. |
| Shop and Daily across all phone layouts; live top-50 and account persistence | Not fully verified. Daily rendered in portrait; desktop prices verified; do not credit mobile screens missing from the evidence. |

Screenshots and acknowledgment counts are in Evidence. Release rights review remains open: the existing Common pool can select a branded item (a Burberry Lola Bag was observed in the fixture). That is a release review concern, not a finding that the item is unauthorized.
