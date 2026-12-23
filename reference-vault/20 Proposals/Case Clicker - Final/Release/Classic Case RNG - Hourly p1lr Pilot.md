# Classic Case RNG – hourly p1lr checkout pilot candidate

- Local candidate: `Studio Test Build/Classic Case RNG - Hourly p1lr Pilot.rbxlx`, SHA-256 `7e5624159335c1f9b79c30ec5769b65a29492ba83bb3fe870f7c80d46a4bc71b`.
- Byte-verified parent: `Backups/Hourly owner pilot OFF - verified before p1lr enable.rbxlx`, SHA-256 `6a31573c14d1a1963daa0850abf761477b8dddbe2a95e8563cde23ed7a0efd2a`.
- One Bootstrap source line enables the owner checkout pilot. The global timed offer and permanent offer remain false. Reversing the patch reproduces the exact backup; no unrelated UI, economy, reward or admin code was edited.

Roblox developer product 3749185044. In-experience checkout targets only immutable Roblox UserId 876031042 (p1lr), specifically on hosted launch universe 10791834547/root place 119592737653995. The candidate does not alter Roblox's product listing or sale state. The platform-managed SKU must remain Unlisted and return sale-on and **exactly 50 Robux** before a native prompt can open. Read-only native legacy entitlement blocks a redundant purchase. Every prompt requires a current profile/session lock, real current case odds, current Luck version and authoritative Roblox policy expressly allowing paid random items. No Studio, other experience, ordinary player or client name can use the pilot. A real hosted receipt is still required for durable 3,600-second credit, and duplicate receipt IDs never extend the timer again.

Local tests: existing lints, place-loading and all 92 compiled scripts, 35/35 headless suites, no new LSP unknown globals or syntax errors. Exact source Odds Details and purchase RemoteFunctions were exercised by the owner's account ID and a same-name nonowner with simulated Roblox services. Also tested wrong universe and Studio, existing native entitlement, changed/incorrect platform price, off-sale platform, denied and unavailable policy, stale Luck/invalid profile, cancel cooldown and authenticated receipt semantics in the test double. An unrestricted owner predicate mutation was rejected by the same actual game-entry test.

No publishing, product sale, hosted checkout, actual payment or Studio test was done during this build task. Confirmation through Roblox is still required for live price, Unlisted status, actual player-specific restrictions and native checkout/receipt behavior. This candidate does not provide permanent Skip. Public general sale cannot be inferred from an owner-only in-game pilot.

See `Evidence/Hourly p1lr Pilot/` and [[Classic Case RNG - Hourly Skip Checkout OFF]].

Independent review: exact SHA and source-only pilot flag flip confirmed; owner-only menu, policy, odds, price, receipt and platform-OFF behavior passed the review smoke. The report does not authorize enabling platform sales.

### Hosted staging, 2026-12-21 04:05 UTC

Classic Case RNG v10 is published to the existing public launch experience (universe 10791834547, place 119592737653995), verified in Studio and on the Creator Dashboard published-only view. All 92 scoped hosted scripts matched the reviewed manifest byte length and CRC32. Candidate SHA-256: `7e5624159335c1f9b79c30ec5769b65a29492ba83bb3fe870f7c80d46a4bc71b`. Hourly developer product 3749185044 reads 50 Robux, isForSale=false, and managed pricing off. Permanent Skip, global hourly rollout, and real transactions remain disabled. No experiment changed privacy, rating, unrelated passes, private test, or save data. Native eligibility, unlisted reach and completion/cancel with real Roblox checkout have not been verified; the app-side owner gate is not a platform-wide purchase allowlist. Published rollback is v7. Only p1lr can use the gated in-game pilot route if later configured correctly; even p1lr cannot buy while the product is off sale.
