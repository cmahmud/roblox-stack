# 07 · Economy and ownership | offline contract lab

**14 December 2026 • proposed interfaces, not new decisions.** Inputs: [[DEC-003]], [[DEC-004]], [[DEC-005]], [[DEC-006]], [[DEC-007]], [[DEC-008]], [[DEC-009]], [[DEC-010]], [[DEC-012]], [[DEC-013]], [[DEC-014]], [[2026-12-13 Open Questions]], and Visual Contract v1.0 §1, §4. R1 digest `3f02f7d745f80e0ebc46059ddc42e1530ae2dd1e32fca98b3ff587cf24f94999`. No live economy, Roblox code, purchase path, catalogue art, Studio mutation or new approved pricing.

## The useful finding

**Equal expected value does not mean equal playability.** With a wallet worth three opens, one break-even mock pool let 46.11% fund twenty openings without clicking. Another let 100% do it. The difference is how much value lands in common drops. Evaluate uninterrupted collection length and time to recover after a low streak, not just average return or jackpot odds. Do not convert this into a paid loop.

A second problem: at full-RAP quicksell, a repeatable +30% change in the synthetic 50/200 pool's RAP moves its expected net from −20 to +4. Never keep a mutable live RAP feed and fixed prices coupled without a decision on stale/shocked valuations. Preserve 100% of the accepted, current RAP, not a silent haircut. If it is untrustworthy, offer no fresh quote and explain why. A 1% marketplace fee cannot fix issuance from opening and quickselling.

**Exact calculation, not sampled players.** `economy.py` uses rational probability mass with independent 80%/20% outcomes, cost index 100 and starting cash 300. Sell every award immediately at quoted RAP. No clicks, retained items, trade, grants, upgrades or top-ups. For each opening remove states lacking 100, move remaining mass to wallet − 100 + each payout, then sum surviving mass after opening 20. The fourth column is unconstrained, as if all 20 could be funded; the fifth includes early liquidity failure. These numbers are sensitivity probes, not suggested case balance.

| Synthetic low/high | Net/open | Expected gross/cost | Net positive, 20 fully funded | Can fund 20 with three opens' cash |
|---|---:|---:|---:|---:|
| 50/200 | −20 | 80% | 8.67% | 17.75% |
| 60/240 | −4 | 96% | 37.04% | 42.10% |
| 65/260 | +4 | 104% | 58.86% | 56.30% |
| 50/300 | 0 | 100% | 37.04% | 46.11% |
| 90/140 | 0 | 100% | 37.04% | 100% |

**Never ship the QA fixture.** D01 at 80 minus cost 25 mints 55 every scripted cycle. Gate it to offline fixtures. Profile and case-table namespaces must differ from any future production environment; missing live configuration fails closed, not to the test table.

## Common → inventory contract for the UI owner

1. Session A starts with 1,000 mock Case-Bux, 7 Tix, 12 definitions, 12 serials; D01#01 locked. Other item prices in the fixture are synthetic stand-ins for tests, not display values. Only Common opens in the visual test. All seven regular cases at launch is a separate R1 intent, not a six-case progression gate.
2. One explicit open commits a **single** debit and receipt with exact winning serials **before** presentation. D01#02 leaves 975, 12 stacks, 13 copies. The themed reel, skip, resize, late completion and Keep render the same receipt. Keep selects #02. Never send a new grant on settle.
3. Select the serial, not its stack. Equip/unequip, lock/unlock independently. Quicksell is secondary with no fee; confirm exact copy and current amount. Mock rule: explicitly unequip first. Cancellation makes no durable mutation. Recheck blocked/expired state and explain it rather than falling back to the locked sibling.
4. One confirmation pays 80. End at 1,055, 7 Tix, 12 stacks, 12 copies, #01 still locked. Replaying a receipt may display it but must never roll back a newer displayed balance. A QA ×2 uses one 50 debit and two distinct serials, no auto-next.

## Proposed service boundaries

A client supplies intent only. The server derives actor, session epoch, allowed request cadence, current inventory, entitlement and authoritative price/odds snapshots. Reject missing, extra or malformed fields and unknown feature versions. A receipt ID is scoped to authenticated actor and session; it is not permission to read anyone else's data.

| Request or view | Owner and response |
|---|---|
| `Issue(actor, requestId, expectedRevision, intent)` | Serialized account command. Fingerprint actor, operation, original revision and canonical body; same key and same body returns prior receipt even after a later revision. Same key and different body fails. New key and old revision fails. |
| `Click()` | Server determines payout, initially 10 Case-Bux. No client amount. Production needs cadence limits, accessible input tests and a durable batched click sequence, not one data-store write per tap. |
| `Open(caseId, quantity)` | Server validates eligibility, balance, inventory writability and table version. Reserve immutable award choices per operation outside any retryable callback. Receipt: ID, revision, wallet delta, totals, won serials, and eventually table version. Never grant to UI-only copies. |
| `GetReceipt(id)`, `ReadStack(definition, cursor)` | Actor-only projections. Rehydrate exact serials; sort deterministically and anchor selection by stable item ID. Ignore an older wallet revision. Do not relabel a different serial when a stack shrinks. |
| `Lock(serial,on)`, `Wear(serial,on)` | Separate bits. Refuse non-owned or reserved items. Lock prevents every disposal path, including proposed auto/bulk sale, trade and listing. Worn-item disposal policy remains open beyond QA. |
| `QuoteSale(serial) → ConfirmSale(token,serial)` | Server-generated, nonreusable token bound to actor, serial, item/price revision, amount, expiry. Confirm rechecks all terms. Cancel invalidates preview. A committed replay reads the original receipt. Price unavailable, sold, protected or changed? No mutation. |
| `PreviewRebirth()` | Return Case-Bux + unlocked inventory RAP, retained locked serials and locked worn subset, unused Tix. No threshold or Tix award inferred. Block while escrow unresolved. No rebirth commit in this lab. |
| `Offer → Counter → Accept(offerRevision)` | Same-server accessories only; both sides nonempty, eligible and present. One acceptance per actor. Counter clears both. No currency/gift path. Recheck item revisions, locks, policy and eligibility at reservation. Missing permission fails closed. |

**Presentation versus authority.** Group copies by definition in inventory; the real ID must be unique across users and sessions, e.g. server-generated stable operation ID plus winning index. The mock D01#02 label is deliberately not a production global ID. Record source/provenance per copy, price epoch per quote, reservation owner and monotonic item revision per transfer. Keep the full request key through reconnect; retain at least a durable high-water mark or fencing epoch after receipt compaction. Never silently accept an expired replay as a fresh grant.

**Production write plan, not implemented.** The oracle uses one profile revision and a full copy on each command. That would stale a quote every time the player clicks. Before integration split wallet, item and valuation revisions; only economically relevant changes invalidate a quote. Validate command IDs, account lease epoch and required balances at commit. Keep receipt and wallet delta in the same decisive change. Stage immutable inventory pages and advance a single versioned manifest only after every referenced page is verified. Never use the toy unbounded receipt dictionary, or player-facing inventory limits, as the storage plan. CAS losers orphan only unreferenced pages; collect them after a recovery grace period. Page sizes, lease parameters, retention and throughput need measured tests before use.

**Two-party settlement, not a claim of database atomicity.** Persist an offer snapshot and participant versions, reserve exact copies in stable account order, then durably decide commit or abort. An interruption before commitment may release only this transaction's holds. After commitment recover forward from durable receipts, not a speculative reverse transfer. Keep items unavailable during intermediate transfer and emit final notifications only when both sides are applied. A contradictory reservation is a quarantine condition, not a reason to grant another copy. A future backing store needs its own atomic per-key checks, fencing tokens, reconciliation after crash, and tests for two concurrently competing transactions. The sample Trade oracle has one ownership map and no real session authority.

**Marketplace and progression stay distinct.** One authoritative listing ID can appear in server and global views; both must point to one reservation and settlement record. Inventory lock, rebirth and a second listing must not consume reserved stock. The 1% marketplace fee must have an explicit payer and integer rounding rule before implementation. No direct-sale fee, environment scope or currency type is inferred. Earned Case-Bux fund click upgrades; Tix initially funds multi-open, not auto-open. Optional Journal rewards confer no economic advantages or one-time scarcity. No item, pass, ownership history or ranking policy is inferred for unresolved cases.

## Verification and remaining work

Run in this folder with standard Python: `python3 -B test_core_model.py`, then `python3 -B economy.py`. These fixtures do not write state or access remote systems. **19 offline tests passed** in an in-memory run. Includes replay/cancellation, serial protection and non-reuse, exact duplicate result after lost replies before/after commit, private receipt scope, two-serial commit, price shocks, preview-only rebirth, stale counteroffers, trade restrictions, 30 stage/interruption combinations with JSON reloads, and 120 permutations of presentation reads plus a repeated open. These presentation reads model the receipt contract, not actual UI animation or device behavior. See `results.txt`.

Not tested: Luau, mobile input, Roblox permissions, DataStore throttle/limits, actual server crashes, two-server contention, policy API responses, asset licensing, random draw quality, economy or progression in production. No independent review implied. Next high-value tests: (1) concurrent buy vs. lock vs. sale of a single serial, (2) page-write timeout followed by reconnect on another server, (3) stale receipts following compaction and session handoff, (4) a quote surviving a benign click but not a trade, and (5) a collector who keeps first finds vs. an immediate seller.

**Decisions to make before a real economy.** G02/G01: target time and spread to first useful upgrade and rebirth, desired collection cadence, Tix curve and verified era. C01/C08: valuation precedence and criteria for refusing stale or shocked RAP. C04/C06: fee payer, rounding and direct-sale boundaries. C03/C07: batch-size/pagination behavior and bulk serial selection. C05: non-item reset, escrow and journal persistence. G03/G05: minimum trade RAP, eligibility, rights and circulation definitions. C02/U02: leave paid/random and paid-item trade paths disabled pending policy review; eligibility must be per player, with verified outcome disclosures when applicable.

## Primary sources for integration boundaries

- [Roblox Data Stores](https://create.roblox.com/docs/cloud-services/data-stores) and [GlobalDataStore:UpdateAsync](https://create.roblox.com/docs/reference/engine/classes/GlobalDataStore#UpdateAsync): per-key transforms may rerun; no yielding or side effects in the callback.
- [Data store limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits): 4,194,304 per key for a data value. Measure actual encoded size with headroom. [Memory stores](https://create.roblox.com/docs/cloud-services/memory-stores) expire; use only as an auxiliary cache/index, never the durable owner record.
- [Roblox paid random items policy](https://create.roblox.com/docs/production/monetization/paid-random-items): relevant numerical odds and per-player restrictions are separate from trade permissions. No clearance of any proposed gamepass is implied.

